module CyberbaneCorpo

// The programs (corpo.md 11): working for a corporation, on Cyberbane's API level 3.
//
// - The Internship: offered now and then by Human Resources once V is infamous, from a corporation at Neutral or better
//   with V's file no worse than Noticed. Seven game days of service, counted only while Cyberbane's clocks run, so a story
//   hold pauses it. While it lasts every gang cools on V (a posture layer of Cyberbane's, never touching what V earned),
//   HR sends a request every day or two, the Insurance Policy puts one of the corporation's elites at V's side when V is
//   hunted, and killing the corporation's people breaches the contract: the file goes to Termination and V is never
//   offered a program by it again. Seven days served pays 25,000 eddies and something from the corporation's armoury.
// - The Retainer: offered by a corporation that counts V as Allied. A week on call, paid up front; the corporation texts a
//   job now and then, and two left unanswered end the retainer with a mark on V's file.
// - Severance: resigning from either through HR is no breach, but an exit interview team comes a day later.
// Arasaka never offers a program to a Corpo V, nor does a corporation whose board V sits on, nor one the Nomad nation that
// took V in hates most (MADMAX's Madmax/Adopted). Corpo/Internship tells MADMAX when an internship starts and ends, and
// once a session while one runs, since MADMAX keeps no saved copy of it.

@if(ModuleExists("Cyberbane.Api2"))
public class CCPrograms {
  public let core: wref<CCCore>;
  // When the program last counted service (game seconds), this session.
  private let m_servedAt: Float;
  private let m_lookAt: Float;
  // Corpo/Internship has been sent for the running internship this session.
  private let m_toldInternship: Bool;

  public func Reset() -> Void {
    this.m_servedAt = 0.0;
    this.m_lookAt = 0.0;
    this.m_toldInternship = false;
  }

  public func Tick(game: GameInstance, ticks: Int32) -> Void {
    let c = this.core;
    let book = CCProgramBook.Get(game);
    if !c.l3.Present() || !IsDefined(book) || ticks % CCConfig.WatchEveryTicks() != 3 {
      return;
    }
    let now = CCGameSeconds(game);
    if book.Kind() == CCProgramInternship() && !this.m_toldInternship {
      c.l3.Emit(game, n"Corpo/Internship", CCCorpFaction(book.Corp()), 1);
      this.m_toldInternship = true;
    }
    if book.Kind() != CCProgramNone() {
      if !CCS(game).programs || !c.CorpOn(game, book.Corp()) {
        this.Finish(game, book, false, false);
        return;
      }
      this.Serve(game, book, now);
      return;
    }
    this.m_servedAt = now;
    if book.OfferCorp() >= 0 {
      if now - book.OfferAt() > CCConfig.ProgramOfferWait() {
        this.Withdraw(game, book);
      }
      return;
    }
    this.MaybeOffer(game, book, now);
  }

  // ---- Offers -----------------------------------------------------------------------------------------------------

  // Who may be offered what is Verdict's, the gates Careers and a guard asked for work go by too. What is left here is
  // the clock: a look every few hours, the first offer within a game day of the gates being met, and the next ones a
  // gap after the last ended or went unanswered. The gap carries the randomness a roll at every look used to: the first
  // offer came two days and a 30% roll every six hours after V was known, "Allied with Arasaka and never hired".
  private func MaybeOffer(game: GameInstance, book: ref<CCProgramBook>, now: Float) -> Void {
    let c = this.core;
    if c.l3.ClockHeld(game) || !c.MayOffer(game) || now - this.m_lookAt < CCConfig.ProgramLookSeconds() {
      return;
    }
    this.m_lookAt = now;
    let retainers: array<Int32>;
    let internships: array<Int32>;
    let i = 0;
    while i < CCCorpCount() {
      let kind = CCProgramNone();
      if this.Verdict(game, i, kind) == CCWhyOpen() {
        if kind == CCProgramRetainer() {
          ArrayPush(retainers, i);
        } else {
          ArrayPush(internships, i);
        }
      }
      i += 1;
    }
    if ArraySize(retainers) == 0 && ArraySize(internships) == 0 {
      return;
    }
    if book.NextOfferAt() <= 0.0 {
      book.SetNextOfferAt(now + CCConfig.ProgramFirstDelay() * RandRangeF(0.1, 0.4));
      return;
    }
    if now < book.NextOfferAt() {
      return;
    }
    if ArraySize(retainers) > 0 {
      this.Offer(game, book, retainers[RandRange(0, ArraySize(retainers))], CCProgramRetainer(), false);
      return;
    }
    if ArraySize(internships) > 0 {
      this.Offer(game, book, internships[RandRange(0, ArraySize(internships))], CCProgramInternship(), false);
    }
  }

  private func MayOffer(game: GameInstance, book: ref<CCProgramBook>, corp: Int32) -> Bool {
    let c = this.core;
    if !CCCorpHasPeople(corp) || !c.CorpOn(game, corp) || book.Barred(corp) || c.Inside(corp) {
      return false;
    }
    return corp != CCCorpArasaka() || CCLifePath(game) != EnumInt(gamedataLifePath.Corporate);
  }

  // An offer by text, with the same choice on the corporation's card in Your File for V without the phone.
  private func Offer(game: GameInstance, book: ref<CCProgramBook>, corp: Int32, kind: Int32, again: Bool) -> Void {
    let c = this.core;
    book.SetOffer(corp, kind, CCGameSeconds(game));
    c.Offered(game);
    let options: array<String>;
    ArrayPush(options, CCT(kind == CCProgramRetainer() ? n"CyberbaneCorpo-Program-TakeRetainer" : n"CyberbaneCorpo-Program-TakeInternship"));
    ArrayPush(options, CCT(n"CyberbaneCorpo-Program-Decline"));
    let key = kind == CCProgramRetainer() ? n"CyberbaneCorpo-Program-OfferRetainer"
            : (again ? n"CyberbaneCorpo-Program-OfferAgain" : n"CyberbaneCorpo-Program-OfferInternship");
    let text = CCDeskLine(CCDeskHumanResources(), CCTf(key, [CCCorpName(corp), CCMoney(kind == CCProgramRetainer()
                                                                                       ? CCConfig.RetainerPay() : CCConfig.InternshipPay())]));
    if !c.Ask(game, corp, CCAskProgram(), text, options, 0, CCTokenProgram() + corp) {
      c.Say(game, corp, text);
    }
    c.hub.Refresh(game);
    CCLog.Info(s"\(NameToString(CCCorpFaction(corp))) offered V a program (kind \(kind)).");
  }

  private func Withdraw(game: GameInstance, book: ref<CCProgramBook>) -> Void {
    let c = this.core;
    let corp = book.OfferCorp();
    book.ClearOffer();
    book.SetNextOfferAt(CCGameSeconds(game) + CCProgramGap());
    if !c.Withdraw(game, corp, CCAskProgram()) {   // its answers go from the phone as well
      c.DoneAsking(corp, CCAskProgram());
    }
    c.hub.Refresh(game);
  }

  public func OfferPending(game: GameInstance, corp: Int32) -> Bool {
    let book = CCProgramBook.Get(game);
    return IsDefined(book) && book.Kind() == CCProgramNone() && book.OfferCorp() == corp;
  }

  public func OfferKind(game: GameInstance) -> Int32 {
    let book = CCProgramBook.Get(game);
    return IsDefined(book) ? book.OfferKind() : CCProgramNone();
  }

  // V's answer, from the thread or the card: 0 takes it, anything else turns it down.
  public func OfferAnswered(game: GameInstance, corp: Int32, choice: Int32) -> Void {
    let c = this.core;
    let book = CCProgramBook.Get(game);
    if !IsDefined(book) || book.OfferCorp() != corp || book.Kind() != CCProgramNone() {
      return;
    }
    let kind = book.OfferKind();
    if choice != 0 {
      this.Withdraw(game, book);
      c.Say(game, corp, CCDeskLine(CCDeskHumanResources(), CCT(n"CyberbaneCorpo-Program-Declined")));
      return;
    }
    book.ClearOffer();
    c.DoneAsking(corp, CCAskProgram());
    this.Begin(game, book, corp, kind);
  }

  // ---- Running a program ---------------------------------------------------------------------------------------

  private func Begin(game: GameInstance, book: ref<CCProgramBook>, corp: Int32, kind: Int32) -> Void {
    let c = this.core;
    let now = CCGameSeconds(game);
    let days = kind == CCProgramRetainer() ? CCConfig.RetainerDays() : CCConfig.InternshipDays();
    book.Begin(kind, corp, days * CCConfig.SecondsPerDay(), now);
    book.SetRequestAt(now + CCConfig.SecondsPerDay() * 0.5);
    this.m_servedAt = now;
    if kind == CCProgramInternship() {
      this.ColdShoulder(game, book, now);
      c.l3.Emit(game, n"Corpo/Internship", CCCorpFaction(corp), 1);
      this.m_toldInternship = true;
      c.Say(game, corp, CCDeskLine(CCDeskHumanResources(), CCTf(n"CyberbaneCorpo-Program-InternshipRules", [CCCorpName(corp)])));
    } else {
      let got = this.core.l3.PayV(game, CCConfig.RetainerPay());
      c.Say(game, corp, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Program-RetainerPaid",
                                                           [CCMoney(got), CCCorpName(corp)])));
    }
    CyberbaneAPI.FileHistory(game, CCCorpFaction(corp), kind == CCProgramRetainer() ? n"CyberbaneCorpo-History-RetainerOn"
                                                                                    : n"CyberbaneCorpo-History-InternshipOn");
    c.hub.Refresh(game);
    CCLog.Info(s"V started a program with \(NameToString(CCCorpFaction(corp))) (kind \(kind)).");
  }

  // Every gang V's name is known to sits a little colder while V wears a corporation's badge. Friendly gangs still send
  // nobody, hostile ones carry on; nothing V earned moves.
  private func ColdShoulder(game: GameInstance, book: ref<CCProgramBook>, now: Float) -> Void {
    let c = this.core;
    let until = now + book.Term() + 2.0 * CCConfig.SecondsPerDay();
    let gangs = CCTrackedFactions();
    for g in gangs {
      if CCCorpIndex(g) < 0 && CyberbaneAPI.FactionOn(g) {
        book.AddLayer(c.l3.AddLayer(game, g, CCConfig.InternshipLayer(), until, n"CyberbaneCorpo-Layer-Intern"));
      }
    }
  }

  private func LiftShoulder(game: GameInstance, book: ref<CCProgramBook>) -> Void {
    let c = this.core;
    let layers = book.Layers();
    for h in layers {
      c.l3.RemoveLayer(game, h);
    }
  }

  private func Serve(game: GameInstance, book: ref<CCProgramBook>, now: Float) -> Void {
    let c = this.core;
    let held = c.l3.ClockHeld(game);
    if this.m_servedAt > 0.0 && now > this.m_servedAt && !held {
      book.Serve(MinF(now - this.m_servedAt, CCConfig.FadeMaxStep()));
    }
    this.m_servedAt = now;
    if held {
      return;
    }
    if book.Served() >= book.Term() {
      this.Finish(game, book, true, false);
      return;
    }
    if now >= book.RequestAt() {
      this.Request(game, book, now);
    }
  }

  // HR asks something of an intern now and then; a retained corporation texts a job.
  private func Request(game: GameInstance, book: ref<CCProgramBook>, now: Float) -> Void {
    let c = this.core;
    let corp = book.Corp();
    let retainer = book.Kind() == CCProgramRetainer();
    book.SetRequestAt(now + (retainer ? CCConfig.RetainerJobGap() : CCConfig.InternshipRequestGap()));
    if retainer {
      // A job V has to answer. Cyberbane's own contract is texted by Cyberbane; a courier is asked by the corporation.
      if !c.city.OfferRetainerJob(game, corp) {
        CCLog.Info("The retainer's job could not be offered this time.");
      }
      return;
    }
    let given = c.city.OfferWork(game, corp) == CCWorkOk();
    if !given {
      given = c.l3.OfferCorpWork(game, CCCorpFaction(corp));
    }
    if given {
      c.Say(game, corp, CCDeskLine(CCDeskHumanResources(), CCT(n"CyberbaneCorpo-Program-Request")));
    }
  }

  // A retainer job V left unanswered or turned down. Two of them end it, with a mark on V's file.
  public func RetainerMissed(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let book = CCProgramBook.Get(game);
    if !IsDefined(book) || book.Kind() != CCProgramRetainer() || book.Corp() != corp {
      return;
    }
    book.AddMiss();
    if book.Misses() >= CCConfig.RetainerMissesAllowed() {
      c.ledger.Change(game, corp, CCConfig.RetainerBreakLiability(), CCIncidentRetainerBroken(), 1, n"", false);
      c.Say(game, corp, CCDeskLine(CCDeskHumanResources(), CCT(n"CyberbaneCorpo-Program-RetainerBroken")));
      this.Finish(game, book, false, false);
    }
  }

  // Killing the corporation's people while working for it breaches the contract.
  public func NoteKill(game: GameInstance, faction: CName) -> Void {
    let c = this.core;
    let book = CCProgramBook.Get(game);
    let corp = CCCorpIndex(faction);
    if !IsDefined(book) || book.Kind() == CCProgramNone() || corp < 0 || book.Corp() != corp {
      return;
    }
    book.Bar(corp);
    c.ledger.Breach(game, corp);
    c.Say(game, corp, CCDeskLine(CCDeskHumanResources(), CCT(n"CyberbaneCorpo-Program-Breached")));
    CyberbaneAPI.FileHistory(game, faction, n"CyberbaneCorpo-History-Breach");
    this.Finish(game, book, false, false);
    CCLog.Info(s"V breached a program with \(NameToString(faction)).");
  }

  // Resigning through HR (the card's button): no breach, but the exit interview comes the next day.
  public func Resign(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let book = CCProgramBook.Get(game);
    if !IsDefined(book) || book.Kind() == CCProgramNone() || book.Corp() != corp {
      return;
    }
    book.SetExit(corp, CCGameSeconds(game) + CCConfig.SeveranceDelay());
    c.Say(game, corp, CCDeskLine(CCDeskHumanResources(), CCT(n"CyberbaneCorpo-Program-Resigned")));
    this.Finish(game, book, false, true);
  }

  public func Running(game: GameInstance, corp: Int32) -> Int32 {
    let book = CCProgramBook.Get(game);
    return IsDefined(book) && book.Corp() == corp ? book.Kind() : CCProgramNone();
  }

  // However it ended. `served`: the whole term, paid; `quit`: resigned (the Severance team is already booked).
  private func Finish(game: GameInstance, book: ref<CCProgramBook>, served: Bool, quit: Bool) -> Void {
    let c = this.core;
    let corp = book.Corp();
    let kind = book.Kind();
    if kind == CCProgramInternship() {
      this.LiftShoulder(game, book);
      c.l3.Emit(game, n"Corpo/Internship", CCCorpFaction(corp), 0);
      this.m_toldInternship = false;
    }
    if served && kind == CCProgramInternship() {
      let pay = Max(CCConfig.InternshipPay() - book.Docked(), 0);
      let got = this.core.l3.PayV(game, pay);
      CyberbaneAPI.DropLoot(game, CCVPos(game), CCConfig.MeetingLootTier());
      CyberbaneAPI.AdjustStanding(game, CCCorpFaction(corp), CCConfig.InternshipStanding(), n"CyberbaneCorpo-History-Internship");
      let ledger = CCLiabilityBook.Get(game);
      if IsDefined(ledger) {
        ledger.AddIncident(corp, CCIncidentServed(), 1, n"", CCGameSeconds(game));
      }
      book.AddInternship();
      c.l3.UnlockTitle(game, CCTitleId(CCTitleRat()));
      c.Say(game, corp, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Program-InternshipPaid", [CCMoney(got), CCCorpName(corp)])));
      // The gangs that were hostile before hold it against V a little more.
      let gangs = CCTrackedFactions();
      for g in gangs {
        if CCCorpIndex(g) < 0 && CyberbaneAPI.FactionOn(g) && CyberbaneAPI.GetStanding(game, g) <= CCConfig.PostureHostile() {
          CyberbaneAPI.AdjustStanding(game, g, -CCConfig.InternshipLeftHostile(), n"");
        }
      }
    }
    if served && kind == CCProgramRetainer() {
      c.Say(game, corp, CCDeskLine(CCDeskHumanResources(), CCT(n"CyberbaneCorpo-Program-RetainerDone")));
    }
    book.End();
    book.SetNextOfferAt(CCGameSeconds(game) + CCProgramGap());
    c.hub.Refresh(game);
    CCLog.Info(s"V's program with \(NameToString(CCCorpFaction(corp))) ended (served \(served), resigned \(quit)).");
    // A finished internship is offered again straight away, as the extension.
    if served && kind == CCProgramInternship() && this.MayOffer(game, book, corp) {
      this.Offer(game, book, corp, CCProgramInternship(), true);
    }
  }

  // ---- Why, or why not ----------------------------------------------------------------------------------------

  // Would this corporation offer V a program now, and which: the gates, the first that holds first. MaybeOffer, Careers
  // (on the Hub's card and on Partner Net) and a guard asked for work all read this, so what V is told and what happens
  // never disagree. The clocks are not gates (MaybeOffer's): V asking skips them.
  public func Verdict(game: GameInstance, corp: Int32, out kind: Int32) -> Int32 {
    let c = this.core;
    let book = CCProgramBook.Get(game);
    kind = CCProgramNone();
    if !c.l3.Present() || !CCS(game).programs || !IsDefined(book) {
      return CCWhyClosed();
    }
    if !CCCorpHasPeople(corp) || !c.CorpOn(game, corp) {
      return CCWhyNoPeople();
    }
    if book.Kind() != CCProgramNone() {
      return book.Corp() == corp ? CCWhyRunning() : CCWhyElsewhere();
    }
    if book.OfferCorp() >= 0 {
      return book.OfferCorp() == corp ? CCWhyOffer() : CCWhyOfferElsewhere();
    }
    if book.Barred(corp) {
      return CCWhyBarred();
    }
    if c.OnBoard(corp) {
      return CCWhyBoard();
    }
    if c.Staff(corp) {
      return CCWhyStaff();
    }
    if corp == CCCorpArasaka() && CCLifePath(game) == EnumInt(gamedataLifePath.Corporate) {
      return CCWhyNoRehire();
    }
    if !c.VKnown(game) {
      return CCWhyUnknown();
    }
    if CCStreetCred(game) < CCConfig.ProgramStreetCred() {
      return CCWhyCred();
    }
    let posture = c.Posture(game, corp);
    let tier = c.Tier(game, corp);
    if posture == 0 && tier == CCTierNobody() {
      kind = CCProgramRetainer();
      return CCWhyOpen();
    }
    if posture <= 2 && tier <= CCTierNoticed() {
      kind = CCProgramInternship();
      return CCWhyOpen();
    }
    return posture > 2 ? CCWhyStanding() : CCWhyFile();
  }

  // The verdict in Human Resources' words, a whole sentence.
  public func WhyLine(game: GameInstance, corp: Int32, why: Int32, kind: Int32) -> String {
    let c = this.core;
    let book = CCProgramBook.Get(game);
    if why == CCWhyOpen() {
      return CCT(kind == CCProgramRetainer() ? n"CyberbaneCorpo-Careers-OpenRetainer" : n"CyberbaneCorpo-Careers-OpenInternship");
    }
    if why == CCWhyNoPeople() { return CCTf(n"CyberbaneCorpo-Site-CareersNone", [CCCorpName(corp)]); }
    if why == CCWhyRunning() { return CCT(n"CyberbaneCorpo-Careers-Running"); }
    if why == CCWhyElsewhere() && IsDefined(book) { return CCTf(n"CyberbaneCorpo-Site-CareersElsewhere", [CCCorpName(book.Corp())]); }
    if why == CCWhyOffer() { return CCT(n"CyberbaneCorpo-Site-CareersOffer"); }
    if why == CCWhyOfferElsewhere() && IsDefined(book) { return CCTf(n"CyberbaneCorpo-Careers-OfferElsewhere", [CCCorpName(book.OfferCorp())]); }
    if why == CCWhyBarred() { return CCT(n"CyberbaneCorpo-Site-CareersBarred"); }
    if why == CCWhyBoard() { return CCT(n"CyberbaneCorpo-Site-CareersBoard"); }
    if why == CCWhyStaff() { return CCT(n"CyberbaneCorpo-Site-CareersStaffNoOffers"); }
    if why == CCWhyNoRehire() { return CCT(n"CyberbaneCorpo-Site-CareersNoRehire"); }
    if why == CCWhyUnknown() { return CCT(n"CyberbaneCorpo-Careers-Unknown"); }
    if why == CCWhyCred() {
      return CCTf(n"CyberbaneCorpo-Careers-Cred", [IntToString(RoundF(CCConfig.ProgramStreetCred())), IntToString(RoundF(CCStreetCred(game)))]);
    }
    if why == CCWhyStanding() { return CCTf(n"CyberbaneCorpo-Careers-Standing", [CCT(CCPostureKey(c.Posture(game, corp)))]); }
    if why == CCWhyFile() {
      return CCTf(n"CyberbaneCorpo-Careers-File", [CCT(CCTierNameKey(c.Tier(game, corp))), CCT(CCTierNameKey(CCTierNoticed()))]);
    }
    return CCT(n"CyberbaneCorpo-Site-CareersClosed");
  }

  // Every gate, met or not, for Partner Net's Careers.
  public func GateLines(game: GameInstance, corp: Int32, out lines: array<String>) -> Void {
    let c = this.core;
    let posture = CCT(CCPostureKey(c.Posture(game, corp)));
    let tier = CCT(CCTierNameKey(c.Tier(game, corp)));
    let cred = CCStreetCred(game) >= CCConfig.ProgramStreetCred();
    ArrayPush(lines, CCTf(n"CyberbaneCorpo-Careers-GateKnown", [this.MetWord(c.VKnown(game))]));
    ArrayPush(lines, CCTf(n"CyberbaneCorpo-Careers-GateCred", [IntToString(RoundF(CCConfig.ProgramStreetCred())),
                                                               IntToString(RoundF(CCStreetCred(game))), this.MetWord(cred)]));
    ArrayPush(lines, CCTf(n"CyberbaneCorpo-Careers-GateRetainer", [posture, tier,
                          this.MetWord(c.Posture(game, corp) == 0 && c.Tier(game, corp) == CCTierNobody())]));
    ArrayPush(lines, CCTf(n"CyberbaneCorpo-Careers-GateInternship", [posture, tier,
                          this.MetWord(c.Posture(game, corp) <= 2 && c.Tier(game, corp) <= CCTierNoticed())]));
  }

  private func MetWord(met: Bool) -> String {
    return CCT(met ? n"CyberbaneCorpo-Careers-Met" : n"CyberbaneCorpo-Careers-NotYet");
  }

  // V asked one of their people for work (Posts/Posts.reds): an offer at once if the gates are met. What V asks for is
  // never held back by the clocks. True when one was made.
  public func AskedForWork(game: GameInstance, corp: Int32) -> Bool {
    let book = CCProgramBook.Get(game);
    let kind = CCProgramNone();
    if !IsDefined(book) || this.Verdict(game, corp, kind) != CCWhyOpen() {
      return false;
    }
    this.Offer(game, book, corp, kind, false);
    return true;
  }

  // Madmax/Adopted: a Nomad nation took V in, and the corporation it hates most stops offering programs.
  public func FromSignal(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
    let book = CCProgramBook.Get(game);
    if !Equals(name, n"Madmax/Adopted") || !IsDefined(book) {
      return;
    }
    let hated = CCNationHates(faction);
    if hated >= 0 {
      book.Bar(hated);
      CCLog.Info(s"A nation took V in (\(NameToString(faction))): \(NameToString(CCCorpFaction(hated))) offers V no more programs.");
    }
  }
}

// The wait before the next offer after one ended or went unanswered: four to five and a half days.
public func CCProgramGap() -> Float {
  return CCConfig.ProgramOfferGap() * RandRangeF(1.0, 1.4);
}

// Why a corporation would or wouldn't offer V a program now (CCPrograms.Verdict).
public func CCWhyOpen() -> Int32 = 0
public func CCWhyClosed() -> Int32 = 1
public func CCWhyNoPeople() -> Int32 = 2
public func CCWhyRunning() -> Int32 = 3
public func CCWhyElsewhere() -> Int32 = 4
public func CCWhyOffer() -> Int32 = 5
public func CCWhyOfferElsewhere() -> Int32 = 6
public func CCWhyBarred() -> Int32 = 7
public func CCWhyBoard() -> Int32 = 8
public func CCWhyStaff() -> Int32 = 9
public func CCWhyNoRehire() -> Int32 = 10
public func CCWhyUnknown() -> Int32 = 11
public func CCWhyCred() -> Int32 = 12
public func CCWhyStanding() -> Int32 = 13
public func CCWhyFile() -> Int32 = 14

// The corporation each Nomad nation hates most, as MADMAX sees it: the Snake Nation, the Jodes and the Aldecaldos,
// Militech (the law and the checkpoints on their roads); MetaCorp, Arasaka (salvage it fights over); Thelas, Biotechnica.
public func CCNationHates(nation: CName) -> Int32 {
  if Equals(nation, n"SnakeNation") || Equals(nation, n"Jodes") || Equals(nation, n"Aldecaldos") { return CCCorpMilitech(); }
  if Equals(nation, n"MetaCorp") { return CCCorpArasaka(); }
  if Equals(nation, n"Thelas") { return CCCorpBiotechnica(); }
  return -1;
}
