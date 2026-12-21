module CyberbaneCorpo

// The half of Corpo that talks to Cyberbane (extension API level 2, module Cyberbane.Api2).
//
// Every declaration here and in Ledger/, Response/, Programs/, Market/Board.reds, Desks/, City/ and Hub/ is guarded:
// without Cyberbane's API level 2 in the build none of it exists and Core/Bridge.reds hands the session no core.
// Everything Cyberbane does for Corpo goes through CyberbaneAPI, never Cyberbane's internals; what level 3 adds goes
// through the one object in Core/Level3.reds. Calls arrive on Cyberbane's settled tick, never inside a game event.
//
// The core owns the session: the corporations Corpo registers, the phone lines, the listeners and the books'
// playthrough. Its parts each keep one side of the corporations: the ledger (the files), the response (what they send),
// the programs (working for them), the board (owning them), the desks (their phone lines), the city's events and the Hub.

@if(ModuleExists("Cyberbane.Api2"))
public class CCListener extends CBListener {
  public let core: wref<CCCore>;

  // On level 3 the same death comes again with who it was (OnNpcKilledBy), and that one is counted instead.
  public func OnNpcKilled(game: GameInstance, faction: CName, byV: Bool) -> Void {
    let c = this.core;
    if byV && IsDefined(c) && !c.l3.Present() {
      c.NoteKill(game, faction, CCRarityNormal());
    }
  }

  // API level 3. On an older Cyberbane nothing calls it.
  public func OnNpcKilledBy(game: GameInstance, faction: CName, byV: Bool, record: TweakDBID, rarity: Int32) -> Void {
    let c = this.core;
    if byV && IsDefined(c) {
      c.NoteKill(game, faction, rarity);
    }
  }

  // A Rival changed (Cyberbane's own life): the Asset's targets who got away, and other corporations' Assets.
  public func OnRivalEvent(game: GameInstance, rivalId: Int32, kind: CName) -> Void {
    let c = this.core;
    if IsDefined(c) {
      c.asset.NoteRival(game, rivalId, kind);
    }
  }

  public func OnPlaythroughReset(game: GameInstance, epoch: Int32) -> Void {
    let c = this.core;
    if IsDefined(c) {
      c.NoteReset(game, epoch);
    }
  }

  public func OnPlaythroughBorn(game: GameInstance, lifepath: Int32) -> Void {
    let c = this.core;
    if IsDefined(c) {
      c.ledger.ApplyHeadStart(game, lifepath);
    }
  }

  public func OnTick(game: GameInstance) -> Void {
    let c = this.core;
    if IsDefined(c) {
      c.Tick(game);
    }
  }

  // API level 3. On an older Cyberbane nothing calls it.
  public func OnSignal(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
    let c = this.core;
    if IsDefined(c) {
      c.NoteSignal(game, name, faction, value);
    }
  }
}

@if(ModuleExists("Cyberbane.Api2"))
public class CCAnswers extends CBApiAnswerListener {
  public let core: wref<CCCore>;

  public func OnAnswer(game: GameInstance, token: Int32, choice: Int32, paid: Bool) -> Void {
    let c = this.core;
    if IsDefined(c) {
      c.OnAnswer(game, token, choice, paid);
    }
  }
}

@if(ModuleExists("Cyberbane.Api2"))
public class CCHubActions extends CBHubActionListener {
  public let core: wref<CCCore>;

  public func OnHubAction(game: GameInstance, cardId: CName, action: Int32) -> Void {
    let c = this.core;
    if IsDefined(c) {
      c.desks.OnHubAction(game, cardId, action);
    }
  }
}

// Tokens for questions by text: a job's own serial (below these), then one range per kind, each plus the corporation.
public func CCTokenMenu() -> Int32 = 800000
public func CCTokenBrief() -> Int32 = 810000
public func CCTokenProgram() -> Int32 = 820000
public func CCTokenSellFiles() -> Int32 = 830000
public func CCTokenReturnFiles() -> Int32 = 840000
public func CCTokenMeeting() -> Int32 = 850000
public func CCTokenContract() -> Int32 = 860000
public func CCTokenBurn() -> Int32 = 870000
public func CCTokenReport() -> Int32 = 880000

// What waits for an answer in a corporation's thread this session. Cyberbane keeps one question per thread and a new
// one takes the old one's place, so a question is only put over by one that matters as much or more.
public func CCAskNone() -> Int32 = 0
public func CCAskMenu() -> Int32 = 1
public func CCAskBrief() -> Int32 = 2
public func CCAskFiles() -> Int32 = 3
public func CCAskProgram() -> Int32 = 4
public func CCAskJob() -> Int32 = 5
public func CCAskMeeting() -> Int32 = 6
public func CCAskContract() -> Int32 = 7
public func CCAskBurn() -> Int32 = 8
public func CCAskReport() -> Int32 = 9

// The rarity a kill reported without a record (level 2) counts as.
public func CCRarityNormal() -> Int32 {
  return EnumInt(gamedataNPCRarity.Normal);
}

@if(ModuleExists("Cyberbane.Api2"))
public class CCCore extends CCCoreBase {
  public let l3: ref<CCLevel3Base>;
  public let ledger: ref<CCLedger>;
  public let response: ref<CCResponse>;
  public let programs: ref<CCPrograms>;
  public let board: ref<CCBoard>;
  public let office: ref<CCOfficeJob>;
  public let desks: ref<CCDesks>;
  public let city: ref<CCCity>;
  public let hub: ref<CCHub>;
  public let posts: ref<CCPosts>;
  public let asset: ref<CCAsset>;
  public let hire: ref<CCHire>;
  public let answers: ref<CCAnswers>;
  private let m_listener: ref<CCListener>;
  private let m_actions: ref<CCHubActions>;
  private let m_ticks: Int32;
  private let m_wasOn: Bool;
  // Per corporation, this session: what is waiting for V's answer in its thread, and the tick it last texted on its own.
  private let m_asking: array<Int32>;
  // The token of that question, to take it back (level 5's WithdrawAsk).
  private let m_askToken: array<Int32>;
  private let m_textTick: Int32;
  // When Corpo last made V an offer V didn't ask for, this session (game seconds).
  private let m_offerAt: Float;

  // ---- The session ----------------------------------------------------------------------------------------------

  public func Start(game: GameInstance) -> Void {
    if !IsDefined(this.m_listener) {
      this.l3 = CCMakeLevel3();
      this.m_listener = new CCListener();
      this.m_listener.core = this;
      this.answers = new CCAnswers();
      this.answers.core = this;
      this.m_actions = new CCHubActions();
      this.m_actions.core = this;
      this.ledger = new CCLedger();
      this.ledger.core = this;
      this.response = new CCResponse();
      this.response.core = this;
      this.programs = new CCPrograms();
      this.programs.core = this;
      this.board = new CCBoard();
      this.board.core = this;
      this.office = new CCOfficeJob();
      this.office.core = this;
      this.desks = new CCDesks();
      this.desks.core = this;
      this.city = new CCCity();
      this.city.core = this;
      this.hub = new CCHub();
      this.hub.core = this;
      this.posts = new CCPosts();
      this.posts.core = this;
      this.asset = new CCAsset();
      this.asset.core = this;
      this.hire = new CCHire();
      this.hire.core = this;
    }
    this.RegisterCorps();
    this.RegisterLines(game);
    this.l3.RegisterTitles(game);
    // Cyberbane's registries live for a session, so everything is registered again each one. The city's part first:
    // a playthrough that started over without Corpo clears the city's books too.
    CyberbaneAPI.RegisterListener(game, this.m_listener);
    this.city.Start(game);
    this.CheckPlaythrough(game);
    this.hub.Start(game, this.m_actions);
    this.posts.Start(game);
    this.asset.Start(game);
    this.hire.Start(game);
    CCGuide(game, this.l3);
    this.m_wasOn = true;
    CCLog.Info(s"Corpo \(CCVersion()) started on Cyberbane's extension API level \(CyberbaneAPI.ApiLevel()) (built for \(CCApiLevelBuiltFor()))."
             + (this.l3.Present() ? "" : " Without level 3 (Cyberbane 2.8.1) the corporations send nobody of their own, put no price on V and run no programs."));
  }

  // The session is ending (the system's detach, on a load or a quit to the menu): only forget. Nothing is taken out of
  // the world or ordered anywhere while the game tears it down, as Cyberbane's own detach does; what was out was never
  // saved, and Cyberbane clears its people at the next session's start.
  public func Stop(game: GameInstance) -> Void {
    if IsDefined(this.m_listener) {
      CyberbaneAPI.UnregisterListener(game, this.m_listener);
    }
  }

  public func Tick(game: GameInstance) -> Void {
    let s = CCS(game);
    this.city.KeepKindsOn(game, s);
    let on = s.enabled && CyberbaneAPI.IsEnabled();
    if !on {
      // Switched off: anything of Corpo's in the world goes, the safe way, and the city's job is forgotten.
      if this.m_wasOn {
        this.city.CallOff(game);
        this.response.CallOff(game);
        this.posts.ReleaseWorld(game);
        this.asset.CallOff(game);
        this.hire.CallOff(game);
        this.desks.DropQueue();
        CCLog.Info("Corpo is switched off: it keeps its books and does nothing until switched on again.");
      }
      this.m_wasOn = false;
      return;
    }
    this.m_wasOn = true;
    this.m_ticks += 1;
    // What V asked for on the Partner Net site since the last tick, first, so the pages built below show it done.
    this.desks.DrainQueue(game);
    let book = CCBook.Get(game);
    // A playthrough with no head start on record: Corpo installed on a save Cyberbane already knew, or the birth call
    // came before Corpo was listening. After Cyberbane's own first ticks, which may start the playthrough over.
    if IsDefined(book) && !book.BornApplied() && this.m_ticks >= CCConfig.HeadStartWaitTicks() {
      this.ledger.ApplyHeadStart(game, CCLifePath(game));
    }
    this.board.Tick(game, this.m_ticks);
    this.office.Tick(game, this.m_ticks);
    this.ledger.Tick(game, this.m_ticks);
    this.response.Tick(game, this.m_ticks);
    this.programs.Tick(game, this.m_ticks);
    this.city.Tick(game, s, this.m_ticks);
    this.posts.Tick(game, this.m_ticks);
    this.asset.Tick(game, this.m_ticks);
    this.hire.Tick(game, this.m_ticks);
    if this.m_ticks % CCConfig.WatchEveryTicks() == 0 {
      this.l3.RegisterTitles(game);   // once a launch; again only while the game's text was not there yet
      this.hub.Refresh(game);
    }
  }

  // ---- The Partner Net site (Site/) -------------------------------------------------------------------------------

  // The pages as the Hub last built them, on a tick. Nothing while Corpo is switched off.
  public func SiteData(game: GameInstance) -> ref<CCSiteData> {
    return this.m_wasOn && IsDefined(this.hub) ? this.hub.Site() : null;
  }

  public func SiteAct(game: GameInstance, corp: Int32, act: Int32) -> Void {
    if this.m_wasOn && IsDefined(this.desks) {
      this.desks.Queue(corp, act);
    }
  }

  public func SiteQueued(corp: Int32, act: Int32) -> Bool {
    return IsDefined(this.desks) && this.desks.Queued(corp, act);
  }

  // A death that counts, from either listener call.
  public func NoteKill(game: GameInstance, faction: CName, rarity: Int32) -> Void {
    this.ledger.NoteKill(game, faction, rarity);
    this.programs.NoteKill(game, faction);
    this.asset.NoteKill(game, faction);
    let corp = CCCorpIndex(faction);
    if corp >= 0 && this.OnCorpGround(game, corp) {
      this.response.Cleanup(game, corp);
    }
  }

  public func NoteSignal(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
    this.ledger.FromSignal(game, name, faction, value);
    this.programs.FromSignal(game, name, faction, value);
    this.response.FromSignal(game, name, faction, value);
    this.asset.FromSignal(game, name, faction, value);
  }

  // ---- The corporations Corpo registers, and every corporation's line -----------------------------------------

  // Standing-only: standing, decay and a posture with V, and nobody ever sent (CyberbaneAPI.MakeFactionProfile). Once a
  // launch: Cyberbane's content outlives a session, and RegisterFaction refuses an id it already has.
  private func RegisterCorps() -> Void {
    let i = 0;
    while i < CCCorpCount() {
      if CCCorpRegisteredHere(i) {
        let p = CyberbaneAPI.MakeFactionProfile(CCCorpFaction(i), NameToString(CCCorpNameKey(i)), false, true);
        if IsDefined(p) {
          p.nounKey = n"CyberbaneCorpo-Faction-NounCorporation";
          p.cardLabelKey = n"CyberbaneCorpo-Faction-CardCorporation";
          p.nameKey = CCCorpNameKey(i);
          p.labelKey = CCCorpNameKey(i);
          if IsDefined(p.code) {
            p.code.respectKey = CCCorpRespectKey(i);
          }
        }
        if CyberbaneAPI.RegisterFaction(p) {
          CCLog.Info(s"Registered the corporation \(NameToString(CCCorpFaction(i))) with Cyberbane.");
        }
      }
      i += 1;
    }
  }

  private func RegisterLines(game: GameInstance) -> Void {
    let i = 0;
    while i < CCCorpCount() {
      CyberbaneAPI.RegisterSender(game, CCCorpSender(i), CCCorpLineKey(i));
      i += 1;
    }
  }

  // ---- Which playthrough this is ------------------------------------------------------------------------------

  // Corpo's books belong to the playthrough they were written in. A book written before a Start over Corpo did not
  // hear about (it was not installed, or not listening) starts over too.
  private func CheckPlaythrough(game: GameInstance) -> Void {
    let book = CCBook.Get(game);
    if !IsDefined(book) {
      return;
    }
    let epoch = CyberbaneAPI.PlaythroughEpoch(game);
    if book.Seen() && book.Epoch() != epoch {
      this.ClearBooks(game, epoch);
      CCLog.Info("Cyberbane was started over while Corpo was not listening: Corpo's books start over with it.");
      return;
    }
    book.MarkSeen(epoch);
  }

  public func NoteReset(game: GameInstance, epoch: Int32) -> Void {
    this.ClearBooks(game, epoch);
    CCLog.Info(s"Cyberbane started over (epoch \(epoch)): Corpo's books start over with it.");
  }

  // Cyberbane takes what add-ons set for the old playthrough with it (layers, price factors, the price on V), so only
  // Corpo's own books and what it has in the world are cleared here.
  private func ClearBooks(game: GameInstance, epoch: Int32) -> Void {
    let book = CCBook.Get(game);
    let ledger = CCLiabilityBook.Get(game);
    let desks = CCDeskBook.Get(game);
    let events = CCEventBook.Get(game);
    let response = CCResponseBook.Get(game);
    let programs = CCProgramBook.Get(game);
    let deals = CCDealBook.Get(game);
    this.city.Reset(game);
    this.response.ReleaseWorld(game);
    this.posts.ReleaseWorld(game);
    this.asset.ReleaseWorld(game);
    this.hire.ReleaseWorld(game);
    let service = CCServiceBook.Get(game);
    if IsDefined(service) { service.Clear(); }
    let asset = CCAssetBook.Get(game);
    if IsDefined(asset) { asset.Clear(); }
    let ground = CCGroundBook.Get(game);
    if IsDefined(ground) { ground.Clear(); }
    let office = CCOfficeBook.Get(game);
    if IsDefined(office) { office.Clear(); }
    if IsDefined(book) { book.ResetFor(epoch); }
    if IsDefined(ledger) { ledger.Clear(); }
    if IsDefined(desks) { desks.Clear(); }
    if IsDefined(events) { events.Clear(); }
    if IsDefined(response) { response.Clear(); }
    if IsDefined(programs) { programs.Clear(); }
    if IsDefined(deals) { deals.Clear(); }
    this.ledger.Reset();
    this.desks.Reset();
    this.board.Reset();
    this.programs.Reset();
    this.posts.Reset();
    this.asset.Reset();
    ArrayClear(this.m_asking);
    ArrayClear(this.m_askToken);
  }

  // ---- Who is on, and how a corporation stands with V ----------------------------------------------------------

  // A corporation Corpo keeps a file for right now: Corpo on, the corporation switched on under Cyberbane's Factions,
  // and for Biotechnica and Petrochem, Corpo's own switch.
  public func CorpOn(game: GameInstance, corp: Int32) -> Bool {
    let s = CCS(game);
    if !s.enabled || corp < 0 || corp >= CCCorpCount() {
      return false;
    }
    if CCCorpRegisteredHere(corp) {
      return s.smallCorps;
    }
    return CyberbaneAPI.FactionOn(CCCorpFaction(corp));
  }

  public func Standing(game: GameInstance, corp: Int32) -> Float {
    return CyberbaneAPI.GetStanding(game, CCCorpFaction(corp));
  }

  // What V earned with the corporation, not the stance the player may set by hand (CCEarnedStanding). Read for anything
  // kept for good or worked out from what V owes: a settlement, a partner code.
  public func Earned(game: GameInstance, corp: Int32) -> Float {
    return CCEarnedStanding(game, CCCorpFaction(corp), this.Standing(game, corp));
  }

  // Cyberbane's posture, layers included (level 3), or worked out from standing by Cyberbane's marks: 0 Allied,
  // 1 Friendly, 2 Neutral, 3 Hostile, 4 Vendetta.
  public func Posture(game: GameInstance, corp: Int32) -> Int32 {
    let asked = this.l3.Posture(game, CCCorpFaction(corp));
    return asked >= 0 ? asked : CCPostureOf(this.Standing(game, corp));
  }

  public func Tier(game: GameInstance, corp: Int32) -> Int32 {
    let book = CCLiabilityBook.Get(game);
    return IsDefined(book) ? book.Tier(corp) : 0;
  }

  // The tier V is dealt with at: the file's own, except that before Street Cred 30 no department above Client
  // Relations takes an interest (corpo.md 6.5), whatever the file says. Texts and the desk on the Hub follow this.
  public func DealtTier(game: GameInstance, corp: Int32) -> Int32 {
    let tier = this.Tier(game, corp);
    return CCStreetCred(game) < CCConfig.DeskStreetCred() ? Min(tier, CCTierNoticed()) : tier;
  }

  public func DeskOf(game: GameInstance, corp: Int32) -> Int32 {
    return CCDeskOfTier(this.DealtTier(game, corp));
  }

  // V is known on the street: Cyberbane's Before you're known has let go (corpo.md 6.5).
  public func VKnown(game: GameInstance) -> Bool {
    return !CyberbaneAPI.BeforeYoureKnownHolds(game);
  }

  // A corporation that will put work V's way: its file on V not too far gone, and not hostile.
  public func WillWork(game: GameInstance, corp: Int32) -> Bool {
    return this.CorpOn(game, corp) && this.Tier(game, corp) <= CCConfig.WorkMaxTier() && this.Posture(game, corp) < 3;
  }

  // A seat on its board: the corporation handles V's file inside the building, and sends nobody (NCSE).
  public func OnBoard(corp: Int32) -> Bool {
    return this.board.Tier(corp) >= CCShareBoard();
  }

  // V is on the inside: a seat on its board, on its payroll (Arasaka Office Job), or on one of its programs (an
  // internship, a retainer). Nothing of its is sent against V, and V is offered no work against it. The programs were
  // only kept out of the response teams: "Kang Tao sent crews after me after I accepted their internship."
  public func Inside(corp: Int32) -> Bool {
    return this.OnBoard(corp) || this.Staff(corp) || CCOnProgramWith(GetGameInstance(), corp);
  }

  // On its payroll through Arasaka Office Job.
  public func Staff(corp: Int32) -> Bool {
    return corp == CCCorpArasaka() && this.office.Held();
  }

  // V stands on the corporation's own ground: City Center, or one of its places (corpo.md 4.2).
  public func OnCorpGround(game: GameInstance, corp: Int32) -> Bool {
    if Equals(CyberbaneAPI.CurrentDistrict(game), n"CityCenter") {
      return true;
    }
    let place = CCPostPlaceOf(this.l3.PlaceId(game));
    return IsNameValid(place) && CCPostCorp(place, CCGameDay(CCGameSeconds(game))) == corp;
  }

  // ---- Texts ----------------------------------------------------------------------------------------------------

  // The corporation's first word, the first time it texts V at all: it opens the line. "" once it is open. The caller
  // puts it before whatever it sends, so the two arrive in order.
  public func OpenLine(game: GameInstance, corp: Int32) -> String {
    let book = CCBook.Get(game);
    if !IsDefined(book) || book.Known(corp) {
      return "";
    }
    book.SetKnown(corp);
    return CCDeskLine(CCDeskClientRelations(), CCT(CCKeyFor("CyberbaneCorpo-Opening", corp))) + " ";
  }

  // A text that asks nothing, through Cyberbane's message settings and Corpo's own.
  public func Say(game: GameInstance, corp: Int32, text: String) -> Bool {
    if !CCS(game).texts || StrLen(text) == 0 {
      return false;
    }
    let open = this.OpenLine(game, corp);
    return CyberbaneAPI.SendAside(game, CCCorpSender(corp), open + text);
  }

  // A real question in the corporation's thread; false when messages do not go to the phone, or a question that matters
  // more is waiting there.
  public func Ask(game: GameInstance, corp: Int32, kind: Int32, text: String, options: array<String>, price: Int32,
                  token: Int32) -> Bool {
    if !CCS(game).texts || kind < this.Asking(corp) {
      return false;
    }
    let open = this.OpenLine(game, corp);
    if !CyberbaneAPI.AskPriced(game, CCCorpSender(corp), open + text, options, price, token, this.answers) {
      return false;
    }
    this.SetAsking(corp, kind);
    while ArraySize(this.m_askToken) < CCCorpCount() {
      ArrayPush(this.m_askToken, 0);
    }
    this.m_askToken[corp] = token;
    return true;
  }

  // The matter a waiting question of this kind asks about was settled some other way (the Hub, Partner Net, another
  // thread): the question is taken back, so its answers neither show nor cost anything (expansions.md 5.4). False when
  // it can't be (no such question waiting, or a Cyberbane before 2.8.3); the caller's own refund covers that.
  public func Withdraw(game: GameInstance, corp: Int32, kind: Int32) -> Bool {
    if corp < 0 || corp >= ArraySize(this.m_askToken) || this.Asking(corp) != kind {
      return false;
    }
    if !this.l3.Withdraw(game, CCCorpSender(corp), this.m_askToken[corp]) {
      return false;
    }
    this.DoneAsking(corp, kind);
    return true;
  }

  public func CanAsk() -> Bool {
    return CyberbaneAPI.MessagesMode() == 0;
  }

  public func Asking(corp: Int32) -> Int32 {
    return corp >= 0 && corp < ArraySize(this.m_asking) ? this.m_asking[corp] : CCAskNone();
  }

  public func SetAsking(corp: Int32, kind: Int32) -> Void {
    while ArraySize(this.m_asking) < CCCorpCount() {
      ArrayPush(this.m_asking, CCAskNone());
    }
    if corp >= 0 && corp < ArraySize(this.m_asking) {
      this.m_asking[corp] = kind;
    }
  }

  // The question of this kind is no longer waiting (answered, withdrawn, or over).
  public func DoneAsking(corp: Int32, kind: Int32) -> Void {
    if this.Asking(corp) == kind {
      this.SetAsking(corp, CCAskNone());
    }
  }

  // At most one corporation texts about its file on its own every so often, so a load or a rush of news never lands
  // five texts at once. Nothing at all while Cyberbane's clocks stand still (the story on stage).
  public func MayTextNow(game: GameInstance) -> Bool {
    return !this.l3.ClockHeld(game) && (this.m_textTick == 0 || this.m_ticks - this.m_textTick >= CCConfig.TextGapTicks());
  }

  // One unasked-for offer from all of Corpo per in-game hour (expansions.md 5.3), whichever part makes it: a city job, a
  // program, an executive's meeting or one of Bianca's contracts. What V asks for is never held back.
  public func MayOffer(game: GameInstance) -> Bool {
    return this.m_offerAt <= 0.0 || CCGameSeconds(game) - this.m_offerAt >= CCConfig.OfferGapSeconds();
  }

  public func Offered(game: GameInstance) -> Void {
    this.m_offerAt = CCGameSeconds(game);
  }

  public func TextedNow() -> Void {
    this.m_textTick = this.m_ticks;
  }

  // ---- Answers --------------------------------------------------------------------------------------------------

  public func OnAnswer(game: GameInstance, token: Int32, choice: Int32, paid: Bool) -> Void {
    let range = token >= CCTokenMenu() ? (token - CCTokenMenu()) / 10000 : -1;
    let corp = token >= CCTokenMenu() ? (token - CCTokenMenu()) % 10000 : -1;
    if corp >= CCCorpCount() {
      return;
    }
    if range == 0 {
      this.DoneAsking(corp, CCAskMenu());
      this.desks.MenuAnswered(game, corp, choice, paid);
      return;
    }
    if range == 1 {
      this.DoneAsking(corp, CCAskBrief());
      this.desks.BriefAnswered(game, corp, choice, paid);
      return;
    }
    if range == 2 {
      this.DoneAsking(corp, CCAskProgram());
      this.programs.OfferAnswered(game, corp, choice);
      return;
    }
    if range == 3 || range == 4 {
      this.DoneAsking(corp, CCAskFiles());
      this.city.FilesAnswered(game, corp, range == 3, choice);
      return;
    }
    if range == 5 {
      this.DoneAsking(corp, CCAskMeeting());
      this.city.MeetingAnswered(game, corp, choice);
      return;
    }
    if range == 6 {
      this.DoneAsking(corp, CCAskContract());
      this.asset.Answered(game, corp, choice, paid);
      return;
    }
    if range == 7 {
      this.DoneAsking(corp, CCAskBurn());
      this.asset.BurnAnswered(game, corp, choice, paid);
      return;
    }
    if range == 8 {
      this.DoneAsking(corp, CCAskReport());
      this.desks.ReportAnswered(game, corp, choice, paid);
      return;
    }
    if range < 0 {
      this.city.OnAnswer(game, token, choice);
    }
  }
}

// Cyberbane's posture for a standing, by the same marks Cyberbane uses: 0 Allied, 1 Friendly, 2 Neutral, 3 Hostile,
// 4 Vendetta. Only for a Cyberbane without level 3, which can't be asked.
public func CCPostureOf(standing: Float) -> Int32 {
  if standing >= CCConfig.PostureAllied() { return 0; }
  if standing >= CCConfig.PostureFriendly() { return 1; }
  if standing <= CCConfig.PostureVendetta() { return 4; }
  if standing <= CCConfig.PostureHostile() { return 3; }
  return 2;
}

public func CCPostureKey(posture: Int32) -> CName {
  switch posture {
    case 0: return n"CyberbaneCorpo-Posture-Allied";
    case 1: return n"CyberbaneCorpo-Posture-Friendly";
    case 3: return n"CyberbaneCorpo-Posture-Hostile";
    case 4: return n"CyberbaneCorpo-Posture-Vendetta";
    default: return n"CyberbaneCorpo-Posture-Neutral";
  }
}
