module CyberbaneCorpo

// The Liability ledger (corpo.md 6): what V costs each corporation right now, 0 to 100, in six tiers.
//
// It rises with what V does to a corporation: its people lost to V (Cyberbane's kill reports, by the dead person's
// affiliation, so the Badlands law units the game files as NCPD never count as Militech staff; on level 3 an elite costs
// more than a guard), a courier stopped, a site taken, files leaked, and what MADMAX reports from the Badlands. It falls
// with time, settling, work done for it, and a board that writes the file off. Standing is Cyberbane's and moves on its
// own; the two are separate numbers, and the Hub shows both.
//
// Every change goes through Change, which holds the rules in one place: a corporation switched off keeps its file as it
// is; with Freeze reputation on nothing moves but what V pays for; before Street Cred 30 nothing V does takes a file past
// Noticed (corpo.md 6.5); a shareholder's file grows slower, and an owner's not at all. Nothing is said before
// Cyberbane's Before you're known lets go, or while the story has the stage, and a file does not fade then either.

@if(ModuleExists("Cyberbane.Api2"))
public class CCLedger {
  public let core: wref<CCCore>;
  // Ticks since the last loss that counts; the file changes once the fight has gone quiet.
  private let m_quiet: Int32;
  // When the files last faded (game seconds), this session.
  private let m_fadeAt: Float;
  // The tier each file was last signalled at (Corpo/Tier), this session; -1 not yet, so a load sends them all again.
  private let m_sentTier: array<Int32>;

  public func Reset() -> Void {
    this.m_quiet = 0;
    this.m_fadeAt = 0.0;
    ArrayClear(this.m_sentTier);
  }

  // ---- Losses ----------------------------------------------------------------------------------------------------

  // Written down as it happens, where it happened, weighed by who it was; turned into a change of file once the fight is
  // over, so a fight is one piece of news.
  public func NoteKill(game: GameInstance, faction: CName, rarity: Int32) -> Void {
    let c = this.core;
    let book = CCLiabilityBook.Get(game);
    let corp = CCCorpIndex(faction);
    if !IsDefined(c) || !IsDefined(book) || !CCCorpHasPeople(corp) || !c.CorpOn(game, corp) {
      return;
    }
    book.AddPending(corp, CyberbaneAPI.CurrentDistrict(game), RoundF(CCStaffWeight(rarity) * 10.0));
    this.m_quiet = 0;
  }

  public func Tick(game: GameInstance, ticks: Int32) -> Void {
    let c = this.core;
    let book = CCLiabilityBook.Get(game);
    if !IsDefined(c) || !IsDefined(book) {
      return;
    }
    if book.AnyPending() {
      this.m_quiet += 1;
      if this.m_quiet >= CCConfig.SettleQuietTicks() {
        this.SettleLosses(game, book);
      }
    }
    this.FadeTick(game, book);
    if ticks % CCConfig.WatchEveryTicks() == 0 {
      if c.VKnown(game) {
        this.WatchCodes(game, book);
        this.WatchTiers(game, book);
      }
      this.SignalTiers(game, book);
    }
  }

  private func SettleLosses(game: GameInstance, book: ref<CCLiabilityBook>) -> Void {
    this.m_quiet = 0;
    let i = 0;
    while i < CCCorpCount() {
      let weight = book.Pending(i);
      let heads = book.PendingHeads(i);
      if weight > 0 {
        let up = MinF(Cast<Float>(weight) / 10.0 * CCConfig.LiabilityPerStaff(), CCConfig.LiabilityFightCap());
        if this.Change(game, i, up, CCIncidentStaffLost(), heads, book.PendingAt(i), true) {
          book.AddStaffLost(i, heads);
          CCLog.Info(s"\(NameToString(CCCorpFaction(i))) lost \(heads) people to V: its file on V is now \(book.Liability(i)).");
        }
        book.ClearPending(i);
      }
      i += 1;
    }
  }

  // ---- Signals (API level 3; CyberBane's expansions.md 6) ---------------------------------------------------------

  // Corpo/Tier: a file's own tier, whenever it changes, and each one once a session.
  private func SignalTiers(game: GameInstance, book: ref<CCLiabilityBook>) -> Void {
    let c = this.core;
    while ArraySize(this.m_sentTier) < CCCorpCount() {
      ArrayPush(this.m_sentTier, -1);
    }
    let i = 0;
    while i < CCCorpCount() {
      let tier = c.CorpOn(game, i) ? book.Tier(i) : 0;
      if tier != this.m_sentTier[i] {
        this.m_sentTier[i] = tier;
        c.l3.Emit(game, n"Corpo/Tier", CCCorpFaction(i), tier);
      }
      i += 1;
    }
  }

  // What MADMAX did to a corporation in the Badlands. Its convoy crews' deaths already count through Cyberbane's kill
  // reports, so a broken convoy adds its cargo only.
  public func FromSignal(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
    let corp = CCCorpIndex(faction);
    if corp < 0 {
      return;
    }
    let where = CyberbaneAPI.CurrentDistrict(game);
    let delta = 0.0;
    let history = n"";
    if Equals(name, n"Madmax/ConvoyBroken") {
      delta = Cast<Float>(Max(value, 0)) / 1000.0 * CCConfig.LiabilityPerCargoK();
      history = CCKeyFor("CyberbaneCorpo-History-Convoy", corp);
    }
    if Equals(name, n"Madmax/BlackBox") {
      if value == 1 || value == 3 {
        delta = value == 1 ? CCConfig.LiabilityBoxSold() : CCConfig.LiabilityBoxClans();
        history = CCKeyFor("CyberbaneCorpo-History-BoxLost", corp);
      }
      if value == 2 {
        delta = -CCConfig.LiabilityBoxReturned();
        history = CCKeyFor("CyberbaneCorpo-History-BoxBack", corp);
      }
    }
    if Equals(name, n"Madmax/BorderRun") {
      delta = CCConfig.LiabilityBorderRun();
      history = CCKeyFor("CyberbaneCorpo-History-Border", corp);
    }
    if Equals(name, n"Madmax/FieldsBurned") {
      delta = Cast<Float>(Max(value, 0)) * CCConfig.LiabilityPerFieldTen();
      history = CCKeyFor("CyberbaneCorpo-History-Fields", corp);
    }
    if AbsF(delta) < 0.01 || !this.Change(game, corp, delta, 0, 0, where, delta > 0.0) {
      return;
    }
    if IsNameValid(history) {
      CyberbaneAPI.FileHistory(game, faction, history);
    }
    let book = CCLiabilityBook.Get(game);
    let now = IsDefined(book) ? book.Liability(corp) : 0.0;
    CCLog.Info(s"\(NameToString(name)) moved \(NameToString(faction))'s file on V by \(delta): now \(now).");
  }

  // ---- The one door for every change of file ------------------------------------------------------------------------

  // `capped`: a rise from something V did, which before Street Cred 30 stops at Noticed. The head start is not capped.
  // `kind` 0 files no incident. What V paid for (a settlement) moves even with Freeze reputation on.
  public func Change(game: GameInstance, corp: Int32, delta: Float, kind: Int32, count: Int32, district: CName,
                     capped: Bool) -> Bool {
    let c = this.core;
    let book = CCLiabilityBook.Get(game);
    if !IsDefined(c) || !IsDefined(book) || !c.CorpOn(game, corp) {
      return false;
    }
    if c.l3.Frozen() && kind != CCIncidentSettled() && kind != CCIncidentMeetingAccepted() {
      return false;
    }
    let share = c.board.Tier(corp);
    let step = delta;
    if step > 0.0 && share >= CCShareControl() {
      return false;   // an owner's file stays closed
    }
    if step > 0.0 && share >= CCShareMinor() {
      step *= CCConfig.ShareRiseScale();
    }
    let now = CCGameSeconds(game);
    let before = book.Liability(corp);
    let after = ClampF(before + step, 0.0, CCConfig.LiabilityMax());
    if step > 0.0 && capped && CCStreetCred(game) < CCConfig.DeskStreetCred() {
      after = MinF(after, MaxF(before, CCConfig.TierFlagged() - 0.5));
    }
    book.SetLiability(corp, after, now);
    if kind > 0 {
      book.AddIncident(corp, kind, count, district, now);
    }
    return true;
  }

  // The file closed: a board's directive, an owner's company, an executive's settlement. Not capped and not frozen.
  public func WriteOff(game: GameInstance, corp: Int32, kind: Int32) -> Void {
    let c = this.core;
    let book = CCLiabilityBook.Get(game);
    if !IsDefined(book) || !c.CorpOn(game, corp) || (book.Liability(corp) <= 0.0 && kind == 0) {
      return;
    }
    let now = CCGameSeconds(game);
    book.SetLiability(corp, 0.0, now);
    book.SetToldTier(corp, CCTierNobody());
    if kind > 0 {
      book.AddIncident(corp, kind, 1, CyberbaneAPI.CurrentDistrict(game), now);
    }
  }

  // A breach of contract: the file goes straight to Termination, whatever it was.
  public func Breach(game: GameInstance, corp: Int32) -> Void {
    let book = CCLiabilityBook.Get(game);
    if !IsDefined(book) || !this.core.CorpOn(game, corp) {
      return;
    }
    let now = CCGameSeconds(game);
    book.SetLiability(corp, MaxF(book.Liability(corp), CCConfig.TierTermination() + 2.0), now);
    book.AddIncident(corp, CCIncidentBreach(), 1, CyberbaneAPI.CurrentDistrict(game), now);
  }

  // Settling drops the file one tier, to the middle of the one below (corpo.md 9.1). The tier it is at now, or -1 when
  // there was nothing to settle. V is told by the desk that took the payment, so the tier needs no text of its own.
  public func Settle(game: GameInstance, corp: Int32) -> Int32 {
    let book = CCLiabilityBook.Get(game);
    let tier = IsDefined(book) ? book.Tier(corp) : 0;
    if tier <= CCTierNobody() {
      return -1;
    }
    let lower = tier - 1;
    let to = (CCTierFloor(lower) + CCTierCeiling(lower)) / 2.0;
    if !this.Change(game, corp, to - book.Liability(corp), CCIncidentSettled(), 1, CyberbaneAPI.CurrentDistrict(game), false) {
      return -1;
    }
    book.SetToldTier(corp, Min(lower, this.core.DealtTier(game, corp)));
    this.core.l3.Emit(game, n"Corpo/Settled", CCCorpFaction(corp), 1);
    return lower;
  }

  // ---- Time ------------------------------------------------------------------------------------------------------

  private func FadeTick(game: GameInstance, book: ref<CCLiabilityBook>) -> Void {
    let c = this.core;
    let now = CCGameSeconds(game);
    if this.m_fadeAt <= 0.0 || now < this.m_fadeAt {
      this.m_fadeAt = now;
      return;
    }
    let elapsed = MinF(now - this.m_fadeAt, CCConfig.FadeMaxStep());
    this.m_fadeAt = now;
    if elapsed <= 0.0 || !c.VKnown(game) || c.l3.ClockHeld(game) || c.l3.Frozen() {
      return;
    }
    let amount = CCConfig.FadePerDay() * MaxF(CCS(game).fadeRate, 0.1) * elapsed / CCConfig.SecondsPerDay();
    if c.l3.HomeGround(game) {
      amount *= 2.0;
    }
    let i = 0;
    while i < CCCorpCount() {
      if c.CorpOn(game, i) && book.Liability(i) > 0.0 {
        book.Fade(i, c.board.Tier(i) >= CCShareSignificant() ? amount * CCConfig.ShareFadeScale() : amount);
      }
      i += 1;
    }
  }

  // ---- What V is told as a file moves -----------------------------------------------------------------------------

  // A tier V has not been told of: the desk that now deals with the file says so. One corporation at a time. Before
  // Street Cred 30 that is never a desk above Client Relations (CCCore.DealtTier); the rest is said once V's name carries.
  private func WatchTiers(game: GameInstance, book: ref<CCLiabilityBook>) -> Void {
    let c = this.core;
    if !c.MayTextNow(game) {
      return;
    }
    let i = 0;
    while i < CCCorpCount() {
      if c.CorpOn(game, i) {
        let tier = c.DealtTier(game, i);
        let told = book.ToldTier(i);
        if tier != told {
          book.SetToldTier(i, tier);
          c.TextedNow();
          if tier > told {
            this.Rose(game, i, tier);
          } else {
            this.Fell(game, i, tier);
          }
          c.hub.Refresh(game);
          return;
        }
      }
      i += 1;
    }
  }

  private func Rose(game: GameInstance, corp: Int32, tier: Int32) -> Void {
    let c = this.core;
    CyberbaneAPI.FileHistory(game, CCCorpFaction(corp), CCKeyFor("CyberbaneCorpo-History-Rose", corp));
    // A file opened by V's past alone (the head start) has no losses in it to speak of.
    let book = CCLiabilityBook.Get(game);
    let line = IsDefined(book) && !book.HasLoss(corp) && tier <= CCTierFlagged() ? n"CyberbaneCorpo-Tier-LineFile" : CCTierLineKey(tier);
    // Termination means teams of their own only where they can send them (level 3, a corporation with people).
    if tier >= CCTierTermination() && (!c.l3.Present() || !CCCorpHasPeople(corp) || !CCS(game).teams) {
      line = tier >= CCTierBlack() ? n"CyberbaneCorpo-Tier-Line5Quiet" : n"CyberbaneCorpo-Tier-Line4Quiet";
    }
    let body = CCDeskLine(CCDeskOfTier(tier), CCTf(line, [CCCorpName(corp)]));
    c.desks.Offer(game, corp, body);
    if tier >= CCTierTermination() {
      c.l3.UnlockTitle(game, CCTitleId(CCTitleNonGrata()));
    }
    CCLog.Info(s"\(NameToString(CCCorpFaction(corp))) moved V's file up to tier \(tier).");
  }

  private func Fell(game: GameInstance, corp: Int32, tier: Int32) -> Void {
    let c = this.core;
    CyberbaneAPI.FileHistory(game, CCCorpFaction(corp), CCKeyFor("CyberbaneCorpo-History-Fell", corp));
    // With less chatter, a file going quieter is only texted when it is closed.
    if tier != CCTierNobody() && CyberbaneAPI.HowMuchYouHear() > 0 {
      return;
    }
    let text = tier == CCTierNobody() ? CCT(n"CyberbaneCorpo-Tier-Clear")
                                      : CCTf(n"CyberbaneCorpo-Tier-Lowered", [CCT(CCTierNameKey(tier))]);
    c.Say(game, corp, CCDeskLine(CCDeskClientRelations(), text));
    CCLog.Info(s"\(NameToString(CCCorpFaction(corp))) let V's file down to tier \(tier).");
  }

  // The partner code (corpo.md 9.2): issued once V is Friendly with the corporation, or holds a significant stake in it,
  // and rotated once V's file reaches Liability. Squeezing it out of a guard waits for Cyberbane's intel hooks.
  private func WatchCodes(game: GameInstance, book: ref<CCLiabilityBook>) -> Void {
    let c = this.core;
    let desk = CCDeskBook.Get(game);
    if !IsDefined(desk) || !c.MayTextNow(game) {
      return;
    }
    let now = CCGameSeconds(game);
    let district = CyberbaneAPI.CurrentDistrict(game);
    let i = 0;
    while i < CCCorpCount() {
      if c.CorpOn(game, i) {
        let tier = book.Tier(i);
        let held = desk.HasCode(i);
        // Friendly by what V earned: a stance set by hand issues no code that outlives it.
        let earned = CCPostureOf(c.Earned(game, i)) <= 1 || c.board.Tier(i) >= CCShareSignificant();
        if !held && tier < CCConfig.CodeRotateTier() && earned {
          desk.SetCode(i, true);
          book.AddIncident(i, CCIncidentCodeIssued(), 1, district, now);
          CyberbaneAPI.FileHistory(game, CCCorpFaction(i), CCKeyFor("CyberbaneCorpo-History-Code", i));
          c.TextedNow();
          c.desks.Offer(game, i, CCDeskLine(CCDeskClientRelations(), CCTf(n"CyberbaneCorpo-Code-Issued", [CCCorpName(i)])));
          c.hub.Refresh(game);
          CCLog.Info(s"\(NameToString(CCCorpFaction(i))) issued V a partner code.");
          return;
        }
        if held && tier >= CCConfig.CodeRotateTier() {
          desk.SetCode(i, false);
          book.AddIncident(i, CCIncidentCodeRotated(), 1, district, now);
          CyberbaneAPI.FileHistory(game, CCCorpFaction(i), CCKeyFor("CyberbaneCorpo-History-Rotated", i));
          c.TextedNow();
          c.Say(game, i, CCDeskLine(c.DeskOf(game, i), CCT(n"CyberbaneCorpo-Code-Rotated")));
          c.hub.Refresh(game);
          CCLog.Info(s"\(NameToString(CCCorpFaction(i))) rotated V's partner code.");
          return;
        }
      }
      i += 1;
    }
  }

  // ---- The head start (corpo.md 6.4) ---------------------------------------------------------------------------------

  // Once a playthrough. A Corpo V is Flagged with Arasaka, and Militech and Kang Tao each owe one early contract; a
  // Nomad V is Noticed by every corporation; a Street Kid starts with no file anywhere. Nothing is said until V is
  // known, when each file's desk speaks in turn.
  public func ApplyHeadStart(game: GameInstance, lifepath: Int32) -> Void {
    let book = CCBook.Get(game);
    if !IsDefined(book) || book.BornApplied() || lifepath < 0 {
      return;
    }
    book.SetBornApplied();
    if lifepath == EnumInt(gamedataLifePath.Corporate) {
      this.HeadStart(game, CCCorpArasaka(), CCConfig.HeadStartCorpoArasaka(), CCIncidentFormerStaff());
      book.SetCurious(CCCorpMilitech());
      book.SetCurious(CCCorpKangTao());
      CCLog.Info("Head start: a Corpo. Arasaka has a file on V, and Militech and Kang Tao are curious.");
      return;
    }
    if lifepath == EnumInt(gamedataLifePath.Nomad) {
      let i = 0;
      while i < CCCorpCount() {
        this.HeadStart(game, i, CCConfig.HeadStartNomad(), CCIncidentNomad());
        i += 1;
      }
      CCLog.Info("Head start: a Nomad. Every corporation has V noticed.");
      return;
    }
    CCLog.Info("Head start: none for this lifepath; no corporation has a file on V yet.");
  }

  private func HeadStart(game: GameInstance, corp: Int32, to: Float, kind: Int32) -> Void {
    let book = CCLiabilityBook.Get(game);
    if IsDefined(book) && book.Liability(corp) < to {
      this.Change(game, corp, to - book.Liability(corp), kind, 1, n"", false);
    }
  }
}

// What a death weighs on a file, by the game's rarity of the dead: officers and rares more than a guard, elites and
// bosses more again.
public func CCStaffWeight(rarity: Int32) -> Float {
  if rarity == EnumInt(gamedataNPCRarity.Elite) || rarity == EnumInt(gamedataNPCRarity.Boss) {
    return CCConfig.StaffWeightElite();
  }
  if rarity == EnumInt(gamedataNPCRarity.Rare) || rarity == EnumInt(gamedataNPCRarity.Officer) {
    return CCConfig.StaffWeightRare();
  }
  return 1.0;
}

// What the desk now holding a file says, by tier. {0} the corporation
public func CCTierLineKey(tier: Int32) -> CName {
  switch tier {
    case 1: return n"CyberbaneCorpo-Tier-Line1";
    case 2: return n"CyberbaneCorpo-Tier-Line2";
    case 3: return n"CyberbaneCorpo-Tier-Line3";
    case 4: return n"CyberbaneCorpo-Tier-Line4";
    default: return n"CyberbaneCorpo-Tier-Line5";
  }
}
