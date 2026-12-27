module CyberbaneCorpo

// What the corporations send back (corpo.md 6.3 and 7), on Cyberbane's API level 3.
//
// - Prices: from Noticed, City Center's shops charge V more for each corporation's file (a price factor of Cyberbane's).
// - Legal: from Flagged, the corporation puts a price on V's head through Cyberbane's own bounty, and takes it down when
//   the file drops below Flagged or V becomes a shareholder of note.
// - Asset Recovery and Special Projects: from Liability, the corporation takes its hunting over from Cyberbane
//   (ClaimFaction) and sends its own people: security under an elite at Liability, a team built like an apex squad at
//   Termination, and at Black budget the heavy asset with them. They come near V out of V's sight, give up once V is
//   long gone, and stand down when the story has the stage. Teams V beats at Termination bring an executive to the table.
// - The Insurance Policy: an intern hunted by anybody gets one of the corporation's elites at their side, and an owner
//   gets the company's security.
// Biotechnica and Petrochem have no people of their own: their files bring prices and Legal's price, never a team. A seat
// on a corporation's board stops all of it from that corporation.

@if(ModuleExists("Cyberbane.Api2"))
public class CCResponse {
  public let core: wref<CCCore>;
  // This session: the one team out, whose it is, its tier, where V was when it came, and how it is going.
  private let m_team: Int32;
  private let m_teamCorp: Int32;
  private let m_teamTier: Int32;
  private let m_teamFrom: Vector4;
  private let m_teamSeen: Bool;
  private let m_teamAway: Int32;
  private let m_teamAge: Int32;
  // When the last cleanup crew was sent, this session.
  private let m_cleanupAt: Float;
  // The one officer standing with V: an Insurance Policy officer, or an owner's security.
  private let m_guard: Int32;
  private let m_guardCorp: Int32;
  private let m_guardAge: Int32;
  private let m_guardSeen: Bool;
  private let m_guardForIntern: Bool;
  // On level 5 the officer is one of Cyberbane's bodyguards: who is hunting V, and whether they walked off (not fell).
  private let m_guardEscort: Bool;
  private let m_guardHunter: CName;
  private let m_guardLeft: Bool;

  // ---- The session ----------------------------------------------------------------------------------------------

  // Everything of the response in the world, the safe way. Claims are Cyberbane's for a session and need no letting go.
  public func ReleaseWorld(game: GameInstance) -> Void {
    if this.m_team > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_team);
    }
    this.DropGuard(game);
    this.m_team = 0;
  }

  private func DropGuard(game: GameInstance) -> Void {
    if this.m_guard > 0 {
      if this.m_guardEscort {
        this.core.l3.ReleaseEscort(game, this.m_guard);
      } else {
        CyberbaneAPI.ReleaseGroup(game, this.m_guard);
      }
    }
    this.m_guard = 0;
    this.m_guardEscort = false;
  }

  // Corpo switched off: nobody out, and every claim let go so Cyberbane hunts as it did before.
  public func CallOff(game: GameInstance) -> Void {
    let c = this.core;
    this.ReleaseWorld(game);
    let book = CCResponseBook.Get(game);
    let i = 0;
    while i < CCCorpCount() {
      // Their price on V and the dearer City Center go too; both come back with Corpo.
      this.CancelBounty(game, i);
      if IsDefined(book) && book.PriceHandle(i) > 0 {
        c.l3.RemovePriceFactor(game, book.PriceHandle(i));
        book.SetPrice(i, 0, 0, 0.0);
      }
      c.l3.Release(game, CCCorpFaction(i));
      i += 1;
    }
  }

  public func Tick(game: GameInstance, ticks: Int32) -> Void {
    let c = this.core;
    if !c.l3.Present() {
      return;
    }
    this.WatchTeam(game);
    this.WatchGuard(game);
    if ticks % CCConfig.WatchEveryTicks() == 2 {
      this.Claims(game);
      this.Prices(game);
      if c.VKnown(game) && !c.l3.ClockHeld(game) {
        this.Legal(game);
      }
    }
    if ticks % CCConfig.TeamLookEveryTicks() == 4 && c.VKnown(game) && !c.l3.ClockHeld(game) {
      this.MaybeSendTeam(game);
    }
  }

  // Cyberbane says somebody is hunting V: an intern's Insurance Policy, or an owner's security, stands with V; and
  // since 2.8.3, when that hunt ends the officer leaves.
  public func FromSignal(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
    if Equals(name, n"Cyberbane/HuntStarted") {
      this.Insure(game, faction);
    }
    if Equals(name, n"Cyberbane/HuntEnded") && this.m_guard > 0 && Equals(faction, this.m_guardHunter) {
      this.m_guardLeft = true;
      this.DropGuard(game);
    }
  }

  // ---- Who the corporation hunts V as ---------------------------------------------------------------------------

  // The tier the corporation's own response answers to: what V is dealt with at, nothing with a seat on its board.
  private func ResponseTier(game: GameInstance, corp: Int32) -> Int32 {
    let c = this.core;
    if !c.CorpOn(game, corp) || c.Inside(corp) {
      return CCTierNobody();
    }
    return c.DealtTier(game, corp);
  }

  // From Liability the corporation's hunting is Corpo's, and Cyberbane sends none of its crews for it. A claim lasts a
  // session, so it is made again every look; Cyberbane keeps one.
  private func Claims(game: GameInstance) -> Void {
    let c = this.core;
    let s = CCS(game);
    let i = 0;
    while i < CCCorpCount() {
      if CCCorpHasPeople(i) {
        // A corporation V is inside of (board, staff, a program) sends nobody, Cyberbane's crews included: released, it
        // was Cyberbane's to hunt V for again.
        if (c.CorpOn(game, i) && c.Inside(i)) || (s.teams && this.ResponseTier(game, i) >= CCTierLiability()) {
          c.l3.Claim(game, CCCorpFaction(i));
        } else {
          c.l3.Release(game, CCCorpFaction(i));
        }
      }
      i += 1;
    }
  }

  // ---- Prices in their places -------------------------------------------------------------------------------------

  // City Center is the corporations' ground: each file makes its shops dearer for V, renewed while it stands.
  private func Prices(game: GameInstance) -> Void {
    let c = this.core;
    let book = CCResponseBook.Get(game);
    if !IsDefined(book) {
      return;
    }
    let now = CCGameSeconds(game);
    let on = CCS(game).prices;
    let i = 0;
    while i < CCCorpCount() {
      let tier = on && CCCorpHasPeople(i) && c.board.Tier(i) < CCShareBoard() ? this.ResponseTier(game, i) : CCTierNobody();
      let handle = book.PriceHandle(i);
      let stale = handle > 0 && (book.PriceTier(i) != tier || book.PriceUntil(i) - now < CCConfig.SecondsPerDay());
      if stale || (handle > 0 && tier == CCTierNobody()) {
        c.l3.RemovePriceFactor(game, handle);
        book.SetPrice(i, 0, 0, 0.0);
        handle = 0;
      }
      if handle == 0 && tier > CCTierNobody() {
        let until = now + CCConfig.PriceDays() * CCConfig.SecondsPerDay();
        let factor = 1.0 + CCConfig.PricePerTier() * Cast<Float>(tier);
        let fresh = c.l3.AddPriceFactor(game, n"CityCenter", factor, until);
        book.SetPrice(i, fresh, fresh > 0 ? tier : 0, fresh > 0 ? until : 0.0);
      }
      i += 1;
    }
  }

  // ---- Legal --------------------------------------------------------------------------------------------------------

  // Legal's price on V: up from Flagged, raised as the file climbs, taken down below Flagged or for a shareholder of
  // note. Cyberbane carries one price at a time; while somebody else's stands, Legal waits its turn.
  private func Legal(game: GameInstance) -> Void {
    let c = this.core;
    let book = CCResponseBook.Get(game);
    if !IsDefined(book) {
      return;
    }
    let on = CCS(game).legal;
    let holder = c.l3.BountyBy(game);
    let i = 0;
    while i < CCCorpCount() {
      let faction = CCCorpFaction(i);
      let posted = book.Bounty(i);
      // Somebody took it down meanwhile (its term ran out, or Cyberbane's own price replaced it).
      if posted > 0 && NotEquals(holder, faction) {
        book.SetBounty(i, 0);
        posted = 0;
      }
      let tier = this.ResponseTier(game, i);
      let wanted = on && c.board.Tier(i) < CCShareSignificant() ? CCConfig.BountyFor(tier) : 0;
      // A corporation that burned V (the Asset) wants its own price on V's head while the burn lasts.
      wanted = Max(wanted, on ? c.asset.BurnBounty(game, i) : 0);
      // Down as well as up: a burn paid off, or a file brought down, left the old price on V's head.
      if wanted > 0 && wanted != posted && (!IsNameValid(holder) || Equals(holder, faction)) {
        if c.l3.PostBounty(game, faction, wanted, n"CyberbaneCorpo-History-Bounty") {
          book.SetBounty(i, wanted);
          holder = faction;
          c.Say(game, i, CCDeskLine(CCDeskLegal(), CCTf(n"CyberbaneCorpo-Legal-Posted", [CCCorpName(i), CCMoney(wanted)])));
          CCLog.Info(s"\(NameToString(faction))'s Legal put \(wanted) on V's head.");
          return;   // one a look
        }
      }
      if wanted == 0 && posted > 0 {
        this.CancelBounty(game, i);
        holder = n"";
      }
      i += 1;
    }
  }

  public func CancelBounty(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let book = CCResponseBook.Get(game);
    if !IsDefined(book) || book.Bounty(corp) <= 0 {
      return;
    }
    book.SetBounty(corp, 0);
    if c.l3.CancelBounty(game, CCCorpFaction(corp)) {
      c.Say(game, corp, CCDeskLine(CCDeskLegal(), CCT(n"CyberbaneCorpo-Legal-Withdrawn")));
      CCLog.Info(s"\(NameToString(CCCorpFaction(corp)))'s Legal took its price on V down.");
    }
  }

  // ---- Teams ----------------------------------------------------------------------------------------------------

  // One team out at a time, from the corporation whose file is worst and whose turn has come.
  private func MaybeSendTeam(game: GameInstance) -> Void {
    let c = this.core;
    let book = CCResponseBook.Get(game);
    let programs = CCProgramBook.Get(game);
    let s = CCS(game);
    if !IsDefined(book) || this.m_team > 0 {
      return;
    }
    // V is in a fight V took a side in (Cyberbane's API level 9): its kills are that fight's, and no team is sent on top of
    // it. A sit-down's other side got team after team while V's side got nobody.
    if c.l3.InSidedFight(game) {
      return;
    }
    let now = CCGameSeconds(game);
    // Severance's exit interview, owed by the day V resigned, comes first and whatever the file says.
    if IsDefined(programs) && programs.ExitCorp() >= 0 && now >= programs.ExitAt() {
      let leaver = programs.ExitCorp();
      programs.SetExit(-1, 0.0);
      if c.CorpOn(game, leaver) && CCCorpHasPeople(leaver) && !c.Inside(leaver) && this.SendTeam(game, leaver, CCTierLiability(), CCTeamExit()) {
        return;
      }
    }
    if !s.teams {
      return;
    }
    let best = -1;
    let bestTier = CCTierLiability() - 1;
    let i = 0;
    while i < CCCorpCount() {
      let tier = this.ResponseTier(game, i);
      if CCCorpHasPeople(i) && tier > bestTier && now - book.TeamAt(i) >= CCConfig.TeamGap(tier) && !this.InternFor(game, i) {
        best = i;
        bestTier = tier;
      }
      i += 1;
    }
    if best >= 0 {
      this.SendTeam(game, best, bestTier, CCTeamFile());
    }
  }

  // An intern is the corporation's own while the program runs: it sends nobody after them (CCCore.Inside, the same test).
  private func InternFor(game: GameInstance, corp: Int32) -> Bool {
    return CCOnProgramWith(game, corp);
  }

  private func SendTeam(game: GameInstance, corp: Int32, tier: Int32, why: Int32) -> Bool {
    let exit = why == CCTeamExit();
    let c = this.core;
    let book = CCResponseBook.Get(game);
    let s = CCS(game);
    let spec = new CBSpawnSpec();
    spec.faction = CCCorpFaction(corp);
    spec.place = CBApiPlaceNearV();
    spec.onVsSide = false;
    if tier >= CCTierTermination() {
      let records = CCSpecialTeam(corp);
      let count = CCConfig.TeamSpecialCount();
      if tier >= CCTierBlack() && s.heavy {
        // The heavy asset leads, so it is placed first and the team fills in behind.
        let team: array<TweakDBID>;
        let heavy = CCHeavyAsset(corp);
        for h in heavy {
          ArrayPush(team, h);
        }
        for r in records {
          ArrayPush(team, r);
        }
        records = team;
        count += CCConfig.TeamHeavyCount();
      }
      spec.records = records;
      spec.count = count;
      spec.grade = CBApiGradeApex();
    } else {
      spec.records = CCRecoveryTeam(corp);
      spec.count = CCConfig.TeamRecoveryCount();
      spec.grade = CBApiGradeCrew();
    }
    let handle = CyberbaneAPI.RequestGroup(game, spec);
    if handle <= 0 {
      CCLog.Info(s"\(NameToString(CCCorpFaction(corp))) could not send its people yet: \(CyberbaneAPI.GroupWhyNot(game, handle)).");
      return false;
    }
    this.m_team = handle;
    this.m_teamCorp = corp;
    this.m_teamTier = tier;
    this.m_teamFrom = CCVPos(game);
    this.m_teamSeen = false;
    this.m_teamAway = 0;
    this.m_teamAge = 0;
    if IsDefined(book) {
      book.SetTeamAt(corp, CCGameSeconds(game));
    }
    let line = exit ? n"CyberbaneCorpo-Team-Exit" : (why == CCTeamCleanup() ? n"CyberbaneCorpo-Team-Cleanup" : CCTeamLineKey(tier, s.heavy));
    c.Say(game, corp, CCDeskLine(exit ? CCDeskHumanResources() : CCDeskOfTier(tier), CCTf(line, [CCCorpName(corp)])));
    CyberbaneAPI.FileHistory(game, CCCorpFaction(corp), n"CyberbaneCorpo-History-Team");
    this.Insure(game, CCCorpFaction(corp));
    CCLog.Info(s"\(NameToString(CCCorpFaction(corp))) sent a team after V (tier \(tier), group \(handle)).");
    return true;
  }

  private func WatchTeam(game: GameInstance) -> Void {
    let c = this.core;
    if this.m_team <= 0 {
      return;
    }
    let corp = this.m_teamCorp;
    // The story on stage, or V down: they stand down the way Cyberbane's own do.
    if c.l3.ClockHeld(game) {
      this.EndTeam(game, false, false);
      return;
    }
    this.m_teamAge += 1;
    let alive = CyberbaneAPI.GroupAlive(game, this.m_team);
    if alive > 0 {
      this.m_teamSeen = true;
    }
    if this.m_teamSeen && alive == 0 {
      let book = CCResponseBook.Get(game);
      if IsDefined(book) {
        book.AddBeaten(corp, this.m_teamTier >= CCTierTermination());
      }
      let ledger = CCLiabilityBook.Get(game);
      if IsDefined(ledger) {
        ledger.AddIncident(corp, CCIncidentTeamLost(), 1, CyberbaneAPI.CurrentDistrict(game), CCGameSeconds(game));
      }
      this.EndTeam(game, true, false);
      return;
    }
    if Vector4.Distance(CCVPos(game), this.m_teamFrom) > CCConfig.TeamLostDistance() {
      this.m_teamAway += 1;
    } else {
      this.m_teamAway = 0;
    }
    if this.m_teamAway >= CCConfig.TeamLostTicks() || this.m_teamAge >= CCConfig.TeamMaxTicks() {
      this.EndTeam(game, false, true);
    }
  }

  private func EndTeam(game: GameInstance, beaten: Bool, lost: Bool) -> Void {
    let c = this.core;
    let corp = this.m_teamCorp;
    let tier = this.m_teamTier;
    CyberbaneAPI.ReleaseGroup(game, this.m_team);
    this.m_team = 0;
    if beaten {
      c.Say(game, corp, CCDeskLine(CCDeskOfTier(tier), CCT(tier >= CCTierTermination() ? n"CyberbaneCorpo-Team-BeatenSpecial"
                                                                                        : n"CyberbaneCorpo-Team-Beaten")));
      c.city.MaybeMeeting(game, corp);
    }
    if lost {
      c.Say(game, corp, CCDeskLine(CCDeskOfTier(tier), CCT(n"CyberbaneCorpo-Team-Lost")));
    }
    c.hub.Refresh(game);
    CCLog.Info(s"\(NameToString(CCCorpFaction(corp)))'s team is done (beaten \(beaten), lost V \(lost)).");
  }

  // Cleanup (corpo.md 10.9, redesigned): V killed a corporation's staff on its own ground, in front of its people, and it
  // sends a crew to the scene, whatever its file on V says. Not while one of its teams is out, not from a corporation
  // whose board V sits on, and not twice inside the cleanup's own gap.
  public func Cleanup(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let now = CCGameSeconds(game);
    if !c.l3.Present() || !CCS(game).teams || !CCCorpHasPeople(corp) || !c.CorpOn(game, corp) || c.Inside(corp)
       || this.m_team > 0 || c.l3.ClockHeld(game) || (this.m_cleanupAt > 0.0 && now - this.m_cleanupAt < CCConfig.CleanupGap()) {
      return;
    }
    if this.SendTeam(game, corp, CCTierLiability(), CCTeamCleanup()) {
      this.m_cleanupAt = now;
    }
  }

  public func TeamOut(corp: Int32) -> Bool {
    return this.m_team > 0 && this.m_teamCorp == corp;
  }

  // ---- The Insurance Policy, and an owner's security --------------------------------------------------------------

  // Somebody of `hunter`'s is after V. One officer at a time, never from the corporation doing the hunting.
  private func Insure(game: GameInstance, hunter: CName) -> Void {
    let c = this.core;
    let programs = CCProgramBook.Get(game);
    if this.m_guard > 0 || !c.l3.Present() {
      return;
    }
    let corp = -1;
    let intern = false;
    if IsDefined(programs) && programs.Kind() == CCProgramInternship() && CCCorpHasPeople(programs.Corp()) {
      corp = programs.Corp();
      intern = true;
    } else {
      let i = 0;
      while i < CCCorpCount() {
        if CCCorpHasPeople(i) && c.CorpOn(game, i) && c.board.Tier(i) >= CCShareControl() {
          corp = i;
        }
        i += 1;
      }
    }
    if corp < 0 || Equals(CCCorpFaction(corp), hunter) || !c.CorpOn(game, corp) {
      return;
    }
    this.m_guardHunter = hunter;
    this.m_guardLeft = false;
    this.m_guardSeen = false;
    this.m_guardAge = 0;
    this.m_guardCorp = corp;
    this.m_guardForIntern = intern;
    // Level 5: one of Cyberbane's own bodyguards, who follows V and leaves once the fight is over.
    let escort = c.l3.Escort(game, CCElite(corp), true);
    if escort > 0 {
      this.m_guard = escort;
      this.m_guardEscort = true;
      this.SayInsured(game, corp, intern);
      return;
    }
    let spec = new CBSpawnSpec();
    spec.faction = CCCorpFaction(corp);
    let records: array<TweakDBID>;
    ArrayPush(records, CCElite(corp));
    spec.records = records;
    spec.count = 1;
    spec.place = CBApiPlaceNearV();
    spec.onVsSide = true;
    spec.grade = CBApiGradeCrew();
    let handle = CyberbaneAPI.RequestGroup(game, spec);
    if handle <= 0 {
      return;
    }
    this.m_guard = handle;
    this.m_guardEscort = false;
    this.SayInsured(game, corp, intern);
  }

  private func SayInsured(game: GameInstance, corp: Int32, intern: Bool) -> Void {
    this.core.Say(game, corp, CCDeskLine(intern ? CCDeskHumanResources() : CCDeskInvestorRelations(),
                                         CCT(intern ? n"CyberbaneCorpo-Insurance-Sent" : n"CyberbaneCorpo-Insurance-Owner")));
    CCLog.Info(s"\(NameToString(CCCorpFaction(corp))) sent an officer to stand with V.");
  }

  private func WatchGuard(game: GameInstance) -> Void {
    let c = this.core;
    if this.m_guard <= 0 {
      return;
    }
    this.m_guardAge += 1;
    let alive = CyberbaneAPI.GroupAlive(game, this.m_guard);
    if alive > 0 {
      this.m_guardSeen = true;
    }
    // A bodyguard walking off (the fight over, V too far, V shot them) is no loss in the line of duty.
    if this.m_guardEscort && alive > 0 && !c.l3.EscortActive(game, this.m_guard) {
      this.m_guardLeft = true;
    }
    if this.m_guardEscort && !this.m_guardSeen && !c.l3.EscortActive(game, this.m_guard) && this.m_guardAge > 3 {
      this.m_guard = 0;
      this.m_guardEscort = false;
      return;
    }
    if this.m_guardSeen && alive == 0 {
      if this.m_guardForIntern && !this.m_guardLeft {
        let programs = CCProgramBook.Get(game);
        if IsDefined(programs) && programs.Kind() == CCProgramInternship() {
          programs.Dock(CCConfig.GuardDocked());
          c.Say(game, this.m_guardCorp, CCDeskLine(CCDeskHumanResources(), CCTf(n"CyberbaneCorpo-Insurance-Lost",
                                                                                [CCMoney(CCConfig.GuardDocked())])));
        }
      }
      this.DropGuard(game);
      return;
    }
    // Before level 5 nothing tells Corpo the fight is over: the officer goes after a while, or with the story on stage.
    if !this.m_guardEscort && (this.m_guardAge >= CCConfig.GuardTicks() || c.l3.ClockHeld(game)) {
      this.DropGuard(game);
    }
    if this.m_guardEscort && this.m_guardAge >= CCConfig.GuardTicks() * 2 {
      this.DropGuard(game);
    }
  }
}

// Why a team is sent: the file, an exit interview after a resignation, or a cleanup on the corporation's own ground.
public func CCTeamFile() -> Int32 = 0
public func CCTeamExit() -> Int32 = 1
public func CCTeamCleanup() -> Int32 = 2

// What the desk that sends a team says. {0} the corporation
public func CCTeamLineKey(tier: Int32, heavy: Bool) -> CName {
  if tier >= CCTierBlack() && heavy {
    return n"CyberbaneCorpo-Team-Black";
  }
  if tier >= CCTierTermination() {
    return n"CyberbaneCorpo-Team-Special";
  }
  return n"CyberbaneCorpo-Team-Recovery";
}
