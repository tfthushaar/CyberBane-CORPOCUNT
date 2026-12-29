module CyberbaneCorpo

// City events (corpo.md 10): one job at a time, nothing before Cyberbane's Before you're known lets go, nothing offered
// while the story has the stage, and only inside the city: never while V is in the Badlands (MADMAX's ground), except
// the executive meeting, which is held there by design.
//
// - Data Courier (10.3): a corporation wants a rival's courier stopped, asked by text or given when V asks for work. The
//   courier is a convoy of Cyberbane's from a place near V to one in another district.
// - Hostile Takeover (10.4): two corporations' security face off at a place near V (City/Takeover.reds).
// - Whistleblower Run (10.1): a corporation V holds the code of tips V off to a rival's officer walking out with files
//   (City/Whistle.reds). Take the files, and sell them to the tipper or back to the owner; let the officer walk, and
//   MADMAX hears somebody needs out of the city.
// - Black Site (10.5): a corporation with V at Termination guards a site; a rival tips V off (City/BlackSite.reds).
// - Bad for Business (10.6): after V beats enough of a corporation's teams, an executive asks to meet in the Badlands
//   (City/Meeting.reds).
//
// Everything in the world is asked of Cyberbane, which places it out of V's sight, keeps it under its 18-spawn ceiling,
// holds it for the story and removes it the safe way. The job's book is saved; Cyberbane's registries are not, so after
// a load a job that had not started is asked for again and one under way is let go, nobody's fault.

public func CCEventTakeover() -> CName = n"CorpoHostileTakeover"
public func CCEventWhistle() -> CName = n"CorpoWhistleblower"
public func CCEventMeeting() -> CName = n"CorpoBadForBusiness"
public func CCEventBlackSite() -> CName = n"CorpoBlackSite"
public func CCEventAudit() -> CName = n"CorpoAudit"

// How a job ended.
public func CCEndKept() -> Int32 = 1          // done: the courier stopped, the site held, the files taken, the site raided
public func CCEndFailed() -> Int32 = 2        // V got into it and it went wrong
public func CCEndLapsed() -> Int32 = 3        // V never got to it
public func CCEndDeclined() -> Int32 = 4      // V said no, or never answered
public func CCEndLost() -> Int32 = 5          // the world moved on: a load, a refusal, a handle gone; nobody's fault
public func CCEndFinished() -> Int32 = 6      // the site's people fell, and V finished the other side off
public func CCEndHeldWithout() -> Int32 = 7   // V never came, and the side that asked held the site
public func CCEndLostWithout() -> Int32 = 8   // V never came, and the site was lost
public func CCEndAccepted() -> Int32 = 9      // V took the executive's settlement
public func CCEndSurvived() -> Int32 = 10     // V refused it, and lived through what came

// What asking for work came to.
// Where a convoy can be put down (1.0.1). Cyberbane puts a convoy's cars on the person-sized navmesh points within 60 m
// of where it is on paper, and the game's scripts have no road query to tell a road from a walkway. So a start whose
// ground runs over more than one level (a footbridge, an overpass, a raised concourse, stairs) would put cars on it.
// This looks at the same points Cyberbane will (the game's own FindPursuitPointsRange, read only, on Corpo's tick) round
// the start and a little way along the route, and takes the start only if they are enough and all on its own level.
// Every route Corpo hands Cyberbane's convoys passes through here (PickRoute, PickFreightRoute).
// Cyberbane 2.9.1 gives a convoy's cars its own car-spot test as well (on the floor, within 2 m of the route's height
// there, room for a car), and asks for route points on the road; this check is how Corpo keeps to that, and still
// guards a Cyberbane before 2.9.1 (expansions.md 10, the 1.0.1 fix).
public func CCConvoyGround(game: GameInstance, start: Vector4, toward: Vector4) -> Bool {
  let dir = new Vector4(toward.X - start.X, toward.Y - start.Y, 0.0, 0.0);
  let len = Vector4.Length(dir);
  if len < 1.0 {
    return false;
  }
  let unit = Vector4.Normalize(dir);
  let ahead = new Vector4(start.X + unit.X * CCConfig.ConvoyGroundAhead(), start.Y + unit.Y * CCConfig.ConvoyGroundAhead(), start.Z, 1.0);
  return CCLevelGround(game, start, unit, start.Z) && CCLevelGround(game, ahead, unit, start.Z);
}

// Does Cyberbane look for a car's spot itself when it puts a convoy on the road?
@if(ModuleExists("Cyberbane.Api6"))
func CCGroundCheckedLater() -> Bool = true
@if(!ModuleExists("Cyberbane.Api6"))
func CCGroundCheckedLater() -> Bool = false

func CCLevelGround(game: GameInstance, at: Vector4, dir: Vector4, level: Float) -> Bool {
  let nav = GameInstance.GetNavigationSystem(game);
  if !IsDefined(nav) {
    return false;
  }
  let results: array<Vector4>;
  let fallback: array<Vector4>;
  nav.FindPursuitPointsRange(at, at, dir, CCConfig.ConvoyGroundNear(), CCConfig.ConvoyGroundFar(), CCConfig.ConvoyGroundPoints(),
                             false, NavGenAgentSize.Human, results, fallback);
  // Nothing at all: that far from V the ground is not loaded yet, and Cyberbane looks for a car's spot itself when it
  // puts the convoy on the road. Read as no road, hardly any courier was ever offered.
  if ArraySize(results) == 0 && CCGroundCheckedLater() {
    return true;
  }
  if ArraySize(results) < CCConfig.ConvoyGroundLeast() {
    return false;
  }
  for p in results {
    if AbsF(p.Z - level) > CCConfig.ConvoyGroundStep() {
      return false;
    }
  }
  return true;
}

public func CCWorkOk() -> Int32 = 0
public func CCWorkBusy() -> Int32 = 1
public func CCWorkNone() -> Int32 = 2

// Loot a job left, waiting to be laid. `byV`: at V's feet, wherever V is by then.
public class CCLootOwed {
  public let at: Vector4;
  public let tier: Int32;
  public let tries: Int32;
  public let byV: Bool;
}

@if(ModuleExists("Cyberbane.Api2"))
public class CCCity {
  public let core: wref<CCCore>;
  // An event's start as Cyberbane set it (on the quarter hour), handed back by a handler's Announce.
  public let eventFrom: Float;
  private let m_takeover: ref<CCTakeoverHandler>;
  private let m_whistle: ref<CCWhistleHandler>;
  private let m_meeting: ref<CCMeetingHandler>;
  private let m_blackSite: ref<CCBlackSiteHandler>;
  private let m_audit: ref<CCAuditHandler>;
  private let m_ticks: Int32;
  // This session's part of the current job: whether its world part was asked for, and the handles Cyberbane gave.
  private let m_started: Bool;
  private let m_convoy: Int32;
  private let m_pin: Int32;
  // A courier's: seen on the road, how often its window was held open for V, and the tick it may be asked for again.
  private let m_onRoad: Bool;
  private let m_lateWaits: Int32;
  private let m_askTick: Int32;
  // Loot waiting for V to be near enough for Cyberbane to lay it.
  private let m_loot: array<ref<CCLootOwed>>;
  private let m_whyAt: Float;

  // ---- The session -----------------------------------------------------------------------------------------------

  public func Start(game: GameInstance) -> Void {
    if !IsDefined(this.m_takeover) {
      this.m_takeover = new CCTakeoverHandler();
      this.m_takeover.city = this;
      this.m_whistle = new CCWhistleHandler();
      this.m_whistle.city = this;
      this.m_meeting = new CCMeetingHandler();
      this.m_meeting.city = this;
      this.m_blackSite = new CCBlackSiteHandler();
      this.m_blackSite.city = this;
      this.m_audit = new CCAuditHandler();
      this.m_audit.city = this;
    }
    CyberbaneAPI.RegisterEventKind(game, CCEventTakeover(), this.m_takeover, n"CyberbaneCorpo-Event-Takeover");
    CyberbaneAPI.RegisterEventKind(game, CCEventWhistle(), this.m_whistle, n"CyberbaneCorpo-Event-Whistle");
    CyberbaneAPI.RegisterEventKind(game, CCEventMeeting(), this.m_meeting, n"CyberbaneCorpo-Event-Meeting");
    CyberbaneAPI.RegisterEventKind(game, CCEventBlackSite(), this.m_blackSite, n"CyberbaneCorpo-Event-BlackSite");
    CyberbaneAPI.RegisterEventKind(game, CCEventAudit(), this.m_audit, n"CyberbaneCorpo-Event-Audit");
  }

  // Every tick, on or off: a kind switched off is ended by Cyberbane the safe way if it is running.
  public func KeepKindsOn(game: GameInstance, s: ref<CCSettings>) -> Void {
    let on = s.enabled && s.events && CyberbaneAPI.IsEnabled();
    CyberbaneAPI.SetEventKindOn(game, CCEventTakeover(), on && s.takeovers);
    CyberbaneAPI.SetEventKindOn(game, CCEventWhistle(), on && s.whistles);
    CyberbaneAPI.SetEventKindOn(game, CCEventMeeting(), s.enabled && s.meetings && CyberbaneAPI.IsEnabled());
    CyberbaneAPI.SetEventKindOn(game, CCEventBlackSite(), on && s.blackSites);
    CyberbaneAPI.SetEventKindOn(game, CCEventAudit(), on && s.audits);
  }

  // Start over: anything of the job in the world goes; the book is cleared by the core.
  public func Reset(game: GameInstance) -> Void {
    this.ReleaseWorld(game);
    if IsDefined(this.m_takeover) {
      this.m_takeover.ReleaseAll(game);
      this.m_whistle.ReleaseAll(game);
      this.m_meeting.ReleaseAll(game);
    }
    ArrayClear(this.m_loot);
  }

  // Corpo switched off: the job is let go and forgotten, quietly.
  public func CallOff(game: GameInstance) -> Void {
    this.ReleaseWorld(game);
    ArrayClear(this.m_loot);
    let book = CCEventBook.Get(game);
    if IsDefined(book) && book.Kind() != CCJobNone() {
      if book.Kind() == CCJobMeeting() {
        this.core.l3.Emit(game, n"Corpo/Meeting", CCCorpFaction(book.Offerer()), 0);
      }
      book.End();
    }
  }

  public func Tick(game: GameInstance, s: ref<CCSettings>, ticks: Int32) -> Void {
    let book = CCEventBook.Get(game);
    if !IsDefined(book) {
      return;
    }
    this.m_ticks = ticks;
    this.LootTick(game);
    if book.Kind() == CCJobNone() {
      this.MaybeOffer(game, book, s);
    } else {
      this.Run(game, book);
    }
  }

  private func InBadlands(game: GameInstance) -> Bool {
    return Equals(CyberbaneAPI.CurrentDistrict(game), n"Badlands");
  }

  // An event into Cyberbane's one slot: with a window of its own on level 3, Cyberbane's usual one before.
  private func StartEvent(game: GameInstance, kind: CName, side: Int32, at: Vector4, lead: Float, window: Float) -> Bool {
    let c = this.core;
    if c.l3.Present() {
      return !c.l3.SlotBusy(game)
          && c.l3.StartEventFor(game, kind, CCCorpFaction(side), at, lead, CCCorpSender(side), window);
    }
    return CyberbaneAPI.StartEventFrom(game, kind, CCCorpFaction(side), at, lead, CCCorpSender(side));
  }

  // Fast-travel points near V in V's district, where somebody can stand. False when there are none.
  private func PickPlace(game: GameInstance, district: CName, near: Float, far: Float, out at: Vector4, out name: String) -> Bool {
    let positions: array<Vector4>;
    let names: array<String>;
    let n = Min(CyberbaneAPI.FindPlaces(game, district, near, far, positions, names), Min(ArraySize(positions), ArraySize(names)));
    if n <= 0 {
      return false;
    }
    let k = RandRange(0, n);
    at = positions[k];
    name = names[k];
    return true;
  }

  // ---- Offering a job unasked ---------------------------------------------------------------------------------------

  private func MaybeOffer(game: GameInstance, book: ref<CCEventBook>, s: ref<CCSettings>) -> Void {
    let c = this.core;
    let asset = CCAssetBook.Get(game);
    // Never over a contract of the Asset's, and within Corpo's one unasked-for offer an hour.
    if !s.events || !c.VKnown(game) || c.l3.ClockHeld(game) || this.InBadlands(game) || !IsNameValid(CyberbaneAPI.CurrentDistrict(game))
       || !c.MayOffer(game) || (IsDefined(asset) && asset.State() != 0) {
      return;
    }
    let now = CCGameSeconds(game);
    let often = MaxF(s.eventsOften, 0.25);
    if book.NextAt() <= 0.0 {
      book.SetNextAt(now + CCConfig.JobFirstDelay() / often);
      return;
    }
    if now < book.NextAt() || this.m_ticks % CCConfig.JobLookEveryTicks() != 0 {
      return;
    }
    // An unasked courier is offered by a question, so it needs the phone.
    let couriers = s.couriers && s.texts && c.CanAsk();
    let ccBook = CCBook.Get(game);
    if couriers && IsDefined(ccBook) && ccBook.AnyCurious() {
      let curious: array<Int32>;
      let i = 0;
      while i < CCCorpCount() {
        if ccBook.Curious(i) && c.WillWork(game, i) {
          ArrayPush(curious, i);
        }
        i += 1;
      }
      if ArraySize(curious) > 0 && this.OfferCourier(game, book, curious[RandRange(0, ArraySize(curious))], false) {
        ccBook.ClearCurious();
        c.Offered(game);
        return;
      }
    }
    let kinds: array<Int32>;
    if couriers {
      ArrayPush(kinds, CCJobCourier());
      ArrayPush(kinds, CCJobCourier());
    }
    if s.takeovers {
      ArrayPush(kinds, CCJobTakeover());
    }
    if s.whistles && c.l3.Present() {
      ArrayPush(kinds, CCJobWhistle());
    }
    if s.blackSites {
      ArrayPush(kinds, CCJobBlackSite());
    }
    if couriers && s.freight && CCStreetCred(game) >= CCConfig.FreightStreetCred() {
      ArrayPush(kinds, CCJobFreight());
    }
    if s.audits && c.l3.Level6() {
      ArrayPush(kinds, CCJobAudit());
    }
    // Each kind tried once, in a random order weighted by how often it is listed.
    while ArraySize(kinds) > 0 {
      let kind = kinds[RandRange(0, ArraySize(kinds))];
      if this.OfferKind(game, book, kind) {
        c.Offered(game);
        return;
      }
      let k = ArraySize(kinds) - 1;
      while k >= 0 {
        if kinds[k] == kind {
          ArrayErase(kinds, k);
        }
        k -= 1;
      }
    }
    book.SetNextAt(now + CCConfig.JobRetryGap());
    this.Why(game, "no job fits right now (no corporation that will work with V, no place, or the event slot is taken)");
  }

  private func OfferKind(game: GameInstance, book: ref<CCEventBook>, kind: Int32) -> Bool {
    if kind == CCJobCourier() { return this.OfferAnyCourier(game, book); }
    if kind == CCJobTakeover() { return this.OfferTakeover(game, book); }
    if kind == CCJobWhistle() { return this.OfferWhistle(game, book); }
    if kind == CCJobBlackSite() { return this.OfferBlackSite(game, book); }
    if kind == CCJobFreight() { return this.OfferAnyFreight(game, book); }
    if kind == CCJobAudit() { return this.OfferAudit(game, book); }
    return false;
  }

  private func OfferAnyCourier(game: GameInstance, book: ref<CCEventBook>) -> Bool {
    let c = this.core;
    let offerers: array<Int32>;
    let i = 0;
    while i < CCCorpCount() {
      if c.WillWork(game, i) {
        ArrayPush(offerers, i);
      }
      i += 1;
    }
    while ArraySize(offerers) > 0 {
      let k = RandRange(0, ArraySize(offerers));
      if this.OfferCourier(game, book, offerers[k], false) {
        return true;
      }
      ArrayErase(offerers, k);
    }
    return false;
  }

  // City Freight (corpo.md 10.10): a rival's armoured van between two corporate places, offered once V is infamous.
  private func OfferAnyFreight(game: GameInstance, book: ref<CCEventBook>) -> Bool {
    let c = this.core;
    let offerers: array<Int32>;
    let i = 0;
    while i < CCCorpCount() {
      if c.WillWork(game, i) {
        ArrayPush(offerers, i);
      }
      i += 1;
    }
    while ArraySize(offerers) > 0 {
      let k = RandRange(0, ArraySize(offerers));
      if this.OfferFreight(game, book, offerers[k]) {
        return true;
      }
      ArrayErase(offerers, k);
    }
    return false;
  }

  private func OfferFreight(game: GameInstance, book: ref<CCEventBook>, offerer: Int32) -> Bool {
    let c = this.core;
    let targets: array<Int32>;
    let rivals = CCCorpRivals(offerer);
    for r in rivals {
      if c.CorpOn(game, r) && CyberbaneAPI.FactionOn(CCSecurityFaction(r)) && !c.Inside(r) {
        ArrayPush(targets, r);
      }
    }
    if ArraySize(targets) == 0 {
      return false;
    }
    let target = targets[RandRange(0, ArraySize(targets))];
    let start: Vector4;
    let end: Vector4;
    let startName: String;
    let endName: String;
    if !this.PickFreightRoute(game, start, startName, end, endName) && !this.PickRoute(game, start, startName, end, endName) {
      return false;
    }
    let now = CCGameSeconds(game);
    let from = now + CCConfig.CourierLeadSeconds();
    let serial = book.Begin(CCJobFreight(), offerer, target, false, now, from, from + CCConfig.CourierWindowSeconds());
    book.AddPoint(start);
    book.AddPoint(end);
    let text = CCDeskLine(CCDeskRiskAssessment(), CCTf(n"CyberbaneCorpo-Offer-Freight",
      [CCCorpName(target), startName, CyberbaneAPI.ClockWord(from), endName, CCMoney(CCRewardFor(CCConfig.FreightPay()))]));
    let options: array<String>;
    ArrayPush(options, CCT(n"CyberbaneCorpo-Answer-Take"));
    ArrayPush(options, CCT(n"CyberbaneCorpo-Answer-Pass"));
    if !c.Ask(game, offerer, CCAskJob(), text, options, 0, serial) {
      book.End();
      return false;
    }
    c.hub.Refresh(game);
    CCLog.Info(s"Offered a freight job (\(NameToString(CCCorpFaction(offerer))) against \(NameToString(CCCorpFaction(target)))).");
    return true;
  }

  // From a corporate place near V to another across the city (corpo.md 4.2), on level 3; false to fall back on the
  // courier's route.
  private func PickFreightRoute(game: GameInstance, out start: Vector4, out startName: String, out end: Vector4,
                                out endName: String) -> Bool {
    let c = this.core;
    let places = CCPostPlaces();
    for p in places {
      let positions: array<Vector4>;
      let names: array<String>;
      let n = Min(c.l3.FindPlacesIn(game, p, CCConfig.CourierStartMin(), CCConfig.CourierStartMax(), positions, names),
                  Min(ArraySize(positions), ArraySize(names)));
      let i = 0;
      while i < n {
        if this.FreightEnd(game, positions[i], end, endName) && CCConvoyGround(game, positions[i], end) {
          start = positions[i];
          startName = names[i];
          return true;
        }
        i += 1;
      }
    }
    return false;
  }

  private func FreightEnd(game: GameInstance, start: Vector4, out end: Vector4, out endName: String) -> Bool {
    let c = this.core;
    let places = CCPostPlaces();
    for p in places {
      let far: array<Vector4>;
      let farNames: array<String>;
      let m = Min(c.l3.FindPlacesIn(game, p, CCConfig.CourierEndMin(), CCConfig.CourierEndMax(), far, farNames),
                  Min(ArraySize(far), ArraySize(farNames)));
      let j = 0;
      while j < m {
        if Vector4.Distance(start, far[j]) >= CCConfig.CourierEndFromStart() {
          end = far[j];
          endName = farNames[j];
          return true;
        }
        j += 1;
      }
    }
    return false;
  }

  // ---- The Audit (corpo.md 10.7; level 6) ---------------------------------------------------------------------------

  // A district the crew holds with a corporate place in it: the corporation audits the crew's corners there.
  private func OfferAudit(game: GameInstance, book: ref<CCEventBook>) -> Bool {
    let c = this.core;
    let ground = CCGroundBook.Get(game);
    let now = CCGameSeconds(game);
    if !IsDefined(ground) || now < ground.AuditNextAt() || !c.l3.CrewOn() {
      return false;
    }
    let districts = CCAuditDistricts();
    for d in districts {
      let corp = CCAuditCorp(d);
      if Equals(c.l3.TurfHolder(game, d), CCCrewTurf()) && c.CorpOn(game, corp) && !c.Inside(corp) {
        let at: Vector4;
        let name: String;
        if this.PickPlace(game, d, 0.0, CCConfig.AuditPlaceFar(), at, name)
           && this.SetEvent(game, book, CCJobAudit(), corp, corp, at, CCConfig.AuditLeadSeconds()) {
          ground.SetAuditNextAt(now + CCConfig.AuditGap());
          c.Say(game, corp, CCDeskLine(CCDeskLegal(), CCTf(n"CyberbaneCorpo-Offer-Audit",
            [CCT(CCDistrictKey(d)), name, CyberbaneAPI.ClockWord(book.From())])));
          c.hub.Refresh(game);
          CCLog.Info(s"\(NameToString(CCCorpFaction(corp))) is auditing the crew in \(NameToString(d)).");
          return true;
        }
      }
    }
    return false;
  }

  public func AuditEnded(game: GameInstance, placed: Bool, beaten: Bool) -> Void {
    let c = this.core;
    let book = CCEventBook.Get(game);
    if !IsDefined(book) || book.Kind() != CCJobAudit() {
      return;
    }
    this.m_started = false;
    let corp = book.Offerer();
    let ids = c.l3.CrewIds(game);
    if beaten {
      book.AddDone(CCJobAudit());
      for id in ids {
        c.l3.CrewLoyaltyBy(game, id, CCConfig.AuditLoyalty());
      }
      c.ledger.Change(game, corp, CCConfig.AuditLiability(), CCIncidentStaffLost(), CCConfig.AuditPeople(),
                      CyberbaneAPI.CurrentDistrict(game), true);
      c.Say(game, corp, CCDeskLine(CCDeskLegal(), CCT(n"CyberbaneCorpo-Audit-Resisted")));
      this.Wrap(game, book, CCEndKept());
      return;
    }
    // Nobody stood in their way: the audit fines the crew what the crew fund holds, up to the fine, and the crew takes it
    // badly. Cyberbane takes all or nothing, so asking for more than the fund held took nothing and said it took it all.
    let fine = Min(CCConfig.AuditFine(), c.l3.CrewFund(game));
    let taken = fine > 0 && c.l3.CrewFundAdd(game, -fine);
    for id in ids {
      c.l3.CrewLoyaltyBy(game, id, -CCConfig.AuditLoyalty());
    }
    let said = taken ? CCTf(n"CyberbaneCorpo-Audit-Concluded", [CCMoney(fine)]) : CCT(n"CyberbaneCorpo-Audit-ConcludedEmpty");
    c.Say(game, corp, CCDeskLine(CCDeskLegal(), said));
    this.Wrap(game, book, placed ? CCEndFailed() : CCEndLapsed());
  }

  // A corporation V holds the code of, and one of its rivals: who tips V off, and about whom. -1 for none.
  private func Tipper(game: GameInstance, needsPeople: Bool, minRivalTier: Int32, out rival: Int32) -> Int32 {
    let c = this.core;
    let desk = CCDeskBook.Get(game);
    let pairs: array<Int32>;
    let i = 0;
    while i < CCCorpCount() {
      if IsDefined(desk) && desk.HasCode(i) && c.WillWork(game, i) {
        let rivals = CCCorpRivals(i);
        for r in rivals {
          if c.CorpOn(game, r) && !c.Inside(r) && (!needsPeople || CCCorpHasPeople(r)) && c.Tier(game, r) >= minRivalTier {
            ArrayPush(pairs, i * 10 + r);
          }
        }
      }
      i += 1;
    }
    if ArraySize(pairs) == 0 {
      rival = -1;
      return -1;
    }
    let pick = pairs[RandRange(0, ArraySize(pairs))];
    rival = pick % 10;
    return pick / 10;
  }

  // ---- Data Courier (corpo.md 10.3) ---------------------------------------------------------------------------------

  // Work V asked a corporation for: a courier of one of its rivals, given straight away.
  public func OfferWork(game: GameInstance, corp: Int32) -> Int32 {
    let book = CCEventBook.Get(game);
    if !IsDefined(book) {
      return CCWorkNone();
    }
    if book.Kind() != CCJobNone() {
      return CCWorkBusy();
    }
    if !CCS(game).couriers || this.InBadlands(game) {
      return CCWorkNone();
    }
    return this.OfferCourier(game, book, corp, true) ? CCWorkOk() : CCWorkNone();
  }

  // A retained corporation's job: a courier asked by text, which V has to answer.
  public func OfferRetainerJob(game: GameInstance, corp: Int32) -> Bool {
    let book = CCEventBook.Get(game);
    return IsDefined(book) && book.Kind() == CCJobNone() && !this.InBadlands(game) && this.core.CanAsk()
        && this.OfferCourier(game, book, corp, false);
  }

  private func OfferCourier(game: GameInstance, book: ref<CCEventBook>, offerer: Int32, asked: Bool) -> Bool {
    let c = this.core;
    let targets: array<Int32>;
    let rivals = CCCorpRivals(offerer);
    for r in rivals {
      if c.CorpOn(game, r) && CyberbaneAPI.FactionOn(CCSecurityFaction(r)) && !c.Inside(r) {
        ArrayPush(targets, r);
      }
    }
    if ArraySize(targets) == 0 {
      return false;
    }
    let target = targets[RandRange(0, ArraySize(targets))];
    let start: Vector4;
    let end: Vector4;
    let startName: String;
    let endName: String;
    if !this.PickRoute(game, start, startName, end, endName) {
      return false;
    }
    let now = CCGameSeconds(game);
    let from = now + CCConfig.CourierLeadSeconds();
    let serial = book.Begin(CCJobCourier(), offerer, target, asked, now, from, from + CCConfig.CourierWindowSeconds());
    book.AddPoint(start);
    book.AddPoint(end);
    let text = CCDeskLine(CCDeskClientRelations(), CCTf(n"CyberbaneCorpo-Offer-Courier",
      [CCCorpName(target), startName, CyberbaneAPI.ClockWord(from), endName, CCMoney(CCRewardFor(CCConfig.CourierPay()))]));
    if asked {
      book.SetState(CCJobOn());
      if !this.StartCourier(game, book) {
        return false;
      }
      c.Say(game, offerer, text);
      c.hub.Refresh(game);
      CCLog.Info(s"Gave V a courier job on request (\(NameToString(CCCorpFaction(offerer))) against \(NameToString(CCCorpFaction(target)))).");
      return true;
    }
    let options: array<String>;
    ArrayPush(options, CCT(n"CyberbaneCorpo-Answer-Take"));
    ArrayPush(options, CCT(n"CyberbaneCorpo-Answer-Pass"));
    if !c.Ask(game, offerer, CCAskJob(), text, options, 0, serial) {
      book.End();
      return false;
    }
    c.hub.Refresh(game);
    CCLog.Info(s"Offered a courier job (\(NameToString(CCCorpFaction(offerer))) against \(NameToString(CCCorpFaction(target)))).");
    return true;
  }

  // Where it sets off: a place in V's district V can reach by the time. Where it is going: a place in another district of
  // the city, well away from the start. Fast-travel points where somebody can stand (CyberbaneAPI.FindPlaces).
  private func PickRoute(game: GameInstance, out start: Vector4, out startName: String, out end: Vector4,
                         out endName: String) -> Bool {
    let here = CyberbaneAPI.CurrentDistrict(game);
    let v = CCVPos(game);
    let positions: array<Vector4>;
    let names: array<String>;
    let n = Min(CyberbaneAPI.FindPlaces(game, n"", CCConfig.CourierStartMin(), CCConfig.CourierStartMax(), positions, names),
                Min(ArraySize(positions), ArraySize(names)));
    let mid = (CCConfig.CourierStartMin() + CCConfig.CourierStartMax()) / 2.0;
    // Starts in order of how near they are to the middle distance; the first whose ground a convoy can stand on wins.
    let tried: array<Int32>;
    while ArraySize(tried) < n {
      let best = -1;
      let bestGap = 100000.0;
      let i = 0;
      while i < n {
        let gap = AbsF(Vector4.Distance(v, positions[i]) - mid);
        if !ArrayContains(tried, i) && gap < bestGap {
          best = i;
          bestGap = gap;
        }
        i += 1;
      }
      if best < 0 {
        return false;
      }
      ArrayPush(tried, best);
      if this.EndFor(game, here, positions[best], end, endName) && CCConvoyGround(game, positions[best], end) {
        start = positions[best];
        startName = names[best];
        return true;
      }
    }
    return false;
  }

  // Where a convoy from `start` is going: a place in another district of the city, well away from it.
  private func EndFor(game: GameInstance, here: CName, start: Vector4, out end: Vector4, out endName: String) -> Bool {
    let v = CCVPos(game);
    let found = false;
    let endGap = 100000.0;
    let aim = (CCConfig.CourierEndMin() + CCConfig.CourierEndMax()) / 2.0;
    let districts = CCCityDistricts();
    for d in districts {
      if NotEquals(d, here) {
        let far: array<Vector4>;
        let farNames: array<String>;
        let m = Min(CyberbaneAPI.FindPlaces(game, d, CCConfig.CourierEndMin(), CCConfig.CourierEndMax(), far, farNames),
                    Min(ArraySize(far), ArraySize(farNames)));
        let j = 0;
        while j < m {
          let gap = AbsF(Vector4.Distance(v, far[j]) - aim);
          if Vector4.Distance(start, far[j]) >= CCConfig.CourierEndFromStart() && gap < endGap {
            end = far[j];
            endName = farNames[j];
            endGap = gap;
            found = true;
          }
          j += 1;
        }
      }
    }
    return found;
  }

  // A courier waits where it leaves from through the job's window, and Cyberbane is asked for its convoy once V is near
  // (RunCourier): it sets off with V there to see it. Asked for with V's yes, it left on the hour with V still on the
  // way, and within a minute of that the job was over (1.0.12). The pin has no end of its own: it goes with the job.
  private func StartCourier(game: GameInstance, book: ref<CCEventBook>) -> Bool {
    if book.PointCount() < 2 || !CyberbaneAPI.FactionOn(CCSecurityFaction(book.Target())) {
      this.Finish(game, book, CCEndLost());
      return false;
    }
    this.m_started = true;
    this.m_convoy = 0;
    this.m_onRoad = false;
    this.m_lateWaits = 0;
    this.m_askTick = 0;
    this.m_pin = CyberbaneAPI.PinPlace(game, book.Kind() == CCJobFreight() ? n"CyberbaneCorpo-Pin-Freight" : n"CyberbaneCorpo-Pin-Courier",
                                       book.Point(0), 0.0);
    return true;
  }

  // V is near its start: Cyberbane's convoy, to set off on the hour, or now when the hour has come.
  private func SendCourier(game: GameInstance, book: ref<CCEventBook>, now: Float) -> Bool {
    let target = book.Target();
    let route: array<Vector4>;
    ArrayPush(route, book.Point(0));
    ArrayPush(route, book.Point(1));
    let freight = book.Kind() == CCJobFreight();
    let spec = new CBConvoySpec();
    spec.faction = CCSecurityFaction(target);
    spec.vehicles = freight ? CCFreightCars(target) : CCCourierCars(target);
    spec.crew = CCSecurity(target);
    spec.route = route;
    spec.startsIn = MaxF(book.From() - now, 0.0);
    spec.speed = CCConfig.CourierSpeed();
    spec.hostile = true;
    // A courier runs for it; freight's escorts ram and its van carries on.
    spec.rams = freight;
    spec.leadFlees = !freight;
    this.m_convoy = CyberbaneAPI.RequestConvoy(game, spec);
    return this.m_convoy > 0;
  }

  // Where a courier or freight run stands, for the Hub's job line: waiting at its start for V until the window closes, or
  // what Cyberbane says of its convoy once it has one. "" for other jobs, and before its hour.
  public func CourierStateLine(game: GameInstance, book: ref<CCEventBook>) -> String {
    if !IsDefined(book) || book.State() != CCJobOn() || !this.m_started
       || (book.Kind() != CCJobCourier() && book.Kind() != CCJobFreight()) {
      return "";
    }
    if this.m_convoy > 0 {
      return this.core.l3.ConvoyStateLine(game, this.m_convoy);
    }
    return CCGameSeconds(game) >= book.From() ? CCTf(n"CyberbaneCorpo-Hub-JobDue", [CyberbaneAPI.ClockWord(book.Until())]) : "";
  }

  // The window has closed on a courier that has not set off. V at its start is given longer, so skipping time there, or
  // the street being held, does not cost V the job.
  private func CourierOverdue(book: ref<CCEventBook>, now: Float, near: Bool) -> Bool {
    if now <= book.Until() {
      return false;
    }
    if near && this.m_lateWaits < CCConfig.CourierLateWaits() {
      this.m_lateWaits += 1;
      book.SetUntil(now + CCConfig.CourierLateSeconds());
      return false;
    }
    return true;
  }

  // Cyberbane's convoy is no longer at its start, and V never met it: back to waiting for V there.
  private func CourierWaits(game: GameInstance) -> Void {
    if CyberbaneAPI.ConvoyOutcome(game, this.m_convoy) == CBConvoyOutcomeRunning() {
      CyberbaneAPI.ReleaseConvoy(game, this.m_convoy);
    }
    this.m_convoy = 0;
    this.m_askTick = this.m_ticks + CCConfig.CourierAskAgainTicks();
  }

  private func RunCourier(game: GameInstance, book: ref<CCEventBook>, now: Float) -> Void {
    if !this.m_started {
      // After a load: Cyberbane's convoy is gone. One V was already fighting is let go; any other waits at its start.
      if book.Engaged() || now > book.Until() {
        this.Finish(game, book, CCEndLost());
      } else {
        this.StartCourier(game, book);
      }
      return;
    }
    let near = Vector4.Distance(CCVPos(game), book.Point(0)) <= CCConfig.CourierAskReach();
    if this.m_convoy <= 0 {
      if this.CourierOverdue(book, now, near) {
        this.Finish(game, book, CCEndLapsed());
        return;
      }
      if near && this.m_ticks >= this.m_askTick && !this.SendCourier(game, book, now) {
        CCLog.Info(s"Cyberbane would not take the courier: \(CyberbaneAPI.ConvoyWhyNot(game)).");
        let cancelled = CCT(book.Kind() == CCJobFreight() ? n"CyberbaneCorpo-Freight-Cancelled" : n"CyberbaneCorpo-Courier-Cancelled");
        this.core.Say(game, book.Offerer(), CCDeskLine(CCDeskClientRelations(), cancelled));
        this.Finish(game, book, CCEndLost());
      }
      return;
    }
    let h = this.m_convoy;
    let state = CyberbaneAPI.ConvoyState(game, h);
    let outcome = CyberbaneAPI.ConvoyOutcome(game, h);
    let where = CyberbaneAPI.ConvoyWhere(game, h);
    if state == CBConvoyContact() {
      book.SetEngaged();
    }
    if outcome == CBConvoyOutcomeBroken() {
      this.QueueLoot(where, book.Kind() == CCJobFreight() ? CCConfig.FreightLootTier() : CCConfig.CourierLootTier());
      this.Finish(game, book, CCEndKept());
      return;
    }
    if outcome == CBConvoyOutcomeRunning() && state >= CBConvoyBoarding() {
      // On the road: V has a fair time to catch it, however late in the window it set off.
      if !this.m_onRoad {
        this.m_onRoad = true;
        book.SetUntil(MaxF(book.Until(), now + CCConfig.CourierChaseSeconds()));
      }
      if this.m_pin > 0 {
        CyberbaneAPI.MovePin(game, this.m_pin, where);
      }
      if now > book.Until() {
        CyberbaneAPI.ReleaseConvoy(game, h);
        this.Finish(game, book, book.Engaged() ? CCEndFailed() : CCEndLapsed());
      }
      return;
    }
    if !this.m_onRoad {
      // Still on paper. On paper its height runs straight from point to point, so its cars could be put on a walkway
      // halfway along: past the ground Corpo checked at its start (CCConvoyGround) it goes back there, and is asked for
      // again while V is near.
      if outcome != CBConvoyOutcomeRunning() || Vector4.Distance(where, book.Point(0)) > CCConfig.ConvoyStartSlack() {
        this.CourierWaits(game);
        return;
      }
      if this.CourierOverdue(book, now, near) {
        this.Finish(game, book, CCEndLapsed());   // ReleaseWorld lets its convoy go
      }
      return;
    }
    if outcome == CBConvoyOutcomeArrived() || outcome == CBConvoyOutcomeGotAway() {
      this.Finish(game, book, book.Engaged() ? CCEndFailed() : CCEndLapsed());
      return;
    }
    // Released, or a handle Cyberbane no longer knows.
    this.Finish(game, book, CCEndLost());
  }

  // ---- Answers -----------------------------------------------------------------------------------------------------

  public func OnAnswer(game: GameInstance, token: Int32, choice: Int32) -> Void {
    let c = this.core;
    let book = CCEventBook.Get(game);
    if !IsDefined(book) || token != book.Serial() || book.State() != CCJobOffered() {
      return;   // an old question, for a job already over
    }
    c.DoneAsking(book.Offerer(), CCAskJob());
    if choice != 0 {
      this.Finish(game, book, CCEndDeclined());
      return;
    }
    // A yes that comes after the job could still be made (the answer waits on Cyberbane's tick, and on V): the offer had
    // run out, and V is told so instead of a job that sets off before V can get there.
    if this.AnswerTooLate(book, CCGameSeconds(game)) {
      c.Say(game, book.Offerer(), CCDeskLine(CCDeskClientRelations(), CCT(n"CyberbaneCorpo-Offer-TooLate")));
      this.Finish(game, book, CCEndDeclined());
      return;
    }
    this.PushBack(game, book);
    book.SetState(CCJobOn());
    let offerer = book.Offerer();
    let freight = book.Kind() == CCJobFreight();
    if this.StartCourier(game, book) {
      c.Say(game, offerer, CCDeskLine(CCDeskClientRelations(), CCT(freight ? n"CyberbaneCorpo-Freight-Confirmed" : n"CyberbaneCorpo-Courier-Confirmed")));
    } else {
      c.Say(game, offerer, CCDeskLine(CCDeskClientRelations(), CCT(freight ? n"CyberbaneCorpo-Freight-Cancelled" : n"CyberbaneCorpo-Courier-Cancelled")));
    }
    c.hub.Refresh(game);
  }

  // An offer by text closes when it has waited its time: a courier sets off a while after V's yes, not after the offer
  // (PushBack), or every one of them closed a minute after it was sent.
  private func AnswerTooLate(book: ref<CCEventBook>, now: Float) -> Bool {
    return now - book.OfferedAt() > CCConfig.JobAnswerWait();
  }

  private func PushBack(game: GameInstance, book: ref<CCEventBook>) -> Void {
    let late = CCGameSeconds(game) + CCConfig.JobAnswerLead() - book.From();
    if late > 0.0 {
      book.SetFrom(book.From() + late);
      book.SetUntil(book.Until() + late);
    }
  }

  // ---- Running the job ---------------------------------------------------------------------------------------------

  private func Run(game: GameInstance, book: ref<CCEventBook>) -> Void {
    let now = CCGameSeconds(game);
    if book.State() == CCJobOffered() {
      // Its question went with a load, or something that matters more took its place: lost, and nobody's miss.
      if this.core.Asking(book.Offerer()) != CCAskJob() {
        this.Finish(game, book, CCEndLost());
        return;
      }
      if this.AnswerTooLate(book, now) {
        this.core.Withdraw(game, book.Offerer(), CCAskJob());   // the question closes on V's phone too
        this.Finish(game, book, CCEndDeclined());
      }
      return;
    }
    if book.Kind() == CCJobCourier() || book.Kind() == CCJobFreight() {
      this.RunCourier(game, book, now);
      return;
    }
    this.RunEvent(game, book, now);
  }

  // After a load Cyberbane's event is gone: until its hours are over it is asked for again, and again a little later when
  // Cyberbane has another event on just then. One already under way starts afresh where it was.
  private func RunEvent(game: GameInstance, book: ref<CCEventBook>, now: Float) -> Void {
    if this.m_started {
      return;   // its handler says how it ends
    }
    if now < book.Until() && book.PointCount() > 0 {
      if this.m_ticks < this.m_askTick {
        return;
      }
      let kind = book.Kind();
      let side = book.Offerer();
      this.ArmHandler(book);
      this.eventFrom = 0.0;
      let window = this.WindowOf(kind) > 0.0 ? MaxF(MinF(this.WindowOf(kind), book.Until() - now), CCConfig.EventWindowLeast()) : 0.0;
      if !this.StartEvent(game, this.EventKindOf(kind), side, book.Point(0), MaxF(book.From() - now, 0.0), window) {
        this.m_askTick = this.m_ticks + CCConfig.EventAskAgainTicks();
        return;
      }
      this.m_started = true;
      if this.eventFrom > 0.0 {
        book.SetFrom(this.eventFrom);
      }
      // MADMAX keeps the road clear for a meeting it was told of this session.
      if kind == CCJobMeeting() {
        this.core.l3.Emit(game, n"Corpo/Meeting", CCCorpFaction(side), 1);
      }
      return;
    }
    this.Finish(game, book, CCEndLost());
  }

  private func EventKindOf(kind: Int32) -> CName {
    if kind == CCJobWhistle() { return CCEventWhistle(); }
    if kind == CCJobMeeting() { return CCEventMeeting(); }
    if kind == CCJobBlackSite() { return CCEventBlackSite(); }
    if kind == CCJobAudit() { return CCEventAudit(); }
    return CCEventTakeover();
  }

  private func WindowOf(kind: Int32) -> Float {
    if kind == CCJobWhistle() { return CCConfig.WhistleWindowSeconds(); }
    if kind == CCJobMeeting() { return CCConfig.MeetingWindowSeconds(); }
    if kind == CCJobBlackSite() { return CCConfig.BlackSiteWindowSeconds(); }
    if kind == CCJobAudit() { return CCConfig.AuditWindowSeconds(); }
    return 0.0;
  }

  // The handler of the book's job, told whose it is before its event starts.
  private func ArmHandler(book: ref<CCEventBook>) -> Void {
    let kind = book.Kind();
    if kind == CCJobTakeover() {
      this.m_takeover.holder = book.Offerer();
      this.m_takeover.raider = book.Target();
    }
    if kind == CCJobWhistle() {
      this.m_whistle.buyer = book.Offerer();
      this.m_whistle.owner = book.Target();
    }
    if kind == CCJobMeeting() {
      this.m_meeting.corp = book.Offerer();
    }
    if kind == CCJobAudit() {
      this.m_audit.corp = book.Offerer();
    }
    if kind == CCJobBlackSite() {
      this.m_blackSite.owner = book.Target();
    }
  }

  // An event job set up the same way for every kind: its book, its event, and the text from whoever asks.
  private func SetEvent(game: GameInstance, book: ref<CCEventBook>, kind: Int32, side: Int32, target: Int32, at: Vector4,
                        lead: Float) -> Bool {
    let now = CCGameSeconds(game);
    book.Begin(kind, side, target, false, now, now + lead, now + lead + MaxF(this.WindowOf(kind), 5400.0));
    book.AddPoint(at);
    this.ArmHandler(book);
    this.eventFrom = 0.0;
    if !this.StartEvent(game, this.EventKindOf(kind), side, at, lead, this.WindowOf(kind)) {
      book.End();
      return false;
    }
    let from = this.eventFrom > 0.0 ? this.eventFrom : now + lead;
    book.SetFrom(from);
    book.SetState(CCJobOn());
    this.m_started = true;
    return true;
  }

  // ---- Hostile Takeover (corpo.md 10.4) -------------------------------------------------------------------------

  // Arasaka against Militech or Kang Tao. The side V stands better with asks V to come, if it will work with V at all.
  private func OfferTakeover(game: GameInstance, book: ref<CCEventBook>) -> Bool {
    let c = this.core;
    let a = CCCorpArasaka();
    let b = RandF() < 0.5 ? CCCorpMilitech() : CCCorpKangTao();
    if !c.CorpOn(game, a) || !c.CorpOn(game, b) {
      return false;
    }
    let holder = c.Standing(game, a) >= c.Standing(game, b) ? a : b;
    let raider = holder == a ? b : a;
    let at: Vector4;
    let name: String;
    if !c.WillWork(game, holder) || !this.PickPlace(game, n"", CCConfig.TakeoverPlaceMin(), CCConfig.TakeoverPlaceMax(), at, name) {
      return false;
    }
    if !this.SetEvent(game, book, CCJobTakeover(), holder, raider, at, CCConfig.TakeoverLeadSeconds()) {
      return false;
    }
    let key = c.l3.Present() ? n"CyberbaneCorpo-Offer-TakeoverChoose" : n"CyberbaneCorpo-Offer-Takeover";
    c.Say(game, holder, CCDeskLine(CCDeskClientRelations(), CCTf(key,
      [CCCorpName(holder), name, CyberbaneAPI.ClockWord(book.From()), CCCorpName(raider)])));
    c.hub.Refresh(game);
    CCLog.Info(s"A hostile takeover is set: \(NameToString(CCCorpFaction(holder))) holds, \(NameToString(CCCorpFaction(raider))) comes.");
    return true;
  }

  // The handler's word on how it went (City/Takeover.reds). `placed` false: V never came. `helped`: 1 V stood with the
  // holders, 2 with the raiders, 0 neither.
  public func TakeoverEnded(game: GameInstance, placed: Bool, outcome: Int32, vThere: Bool, helped: Int32, at: Vector4) -> Void {
    let book = CCEventBook.Get(game);
    if !IsDefined(book) || book.Kind() != CCJobTakeover() {
      return;
    }
    this.m_started = false;
    let end = CCEndLostWithout();
    if !placed {
      end = RandF() < CCConfig.TakeoverHeldChance() ? CCEndHeldWithout() : CCEndLostWithout();
    } else {
      if helped == 2 {
        // V stood with the raiders: the job turns round, and the raiders thank V.
        this.TakeoverForRaiders(game, book, outcome == CCTakeoverFell(), at);
        return;
      }
      if outcome == CCTakeoverHeld() {
        end = vThere && helped != 2 ? CCEndKept() : CCEndHeldWithout();
      } else {
        if outcome == CCTakeoverFinished() {
          end = CCEndFinished();
        } else {
          end = vThere ? CCEndFailed() : CCEndLostWithout();
        }
      }
    }
    if end == CCEndKept() || end == CCEndFinished() {
      this.QueueLoot(at, CCConfig.TakeoverLootTier());
    }
    this.Finish(game, book, end);
  }

  // V took the raiders' side. If the site fell to them, the raiders' corporation is grateful and the holders count it.
  private func TakeoverForRaiders(game: GameInstance, book: ref<CCEventBook>, fell: Bool, at: Vector4) -> Void {
    let c = this.core;
    let holder = book.Offerer();
    let raider = book.Target();
    let district = CyberbaneAPI.CurrentDistrict(game);
    if fell {
      book.AddDone(CCJobTakeover());
      CyberbaneAPI.AdjustStanding(game, CCCorpFaction(raider), CCConfig.TakeoverStanding(), CCKeyFor("CyberbaneCorpo-History-Site", raider));
      c.ledger.Change(game, holder, CCConfig.TakeoverLiability(), CCIncidentSiteDispute(), 1, district, true);
      this.QueueLoot(at, CCConfig.TakeoverLootTier());
      c.Say(game, raider, CCDeskLine(CCDeskClientRelations(), CCTf(n"CyberbaneCorpo-Takeover-TurnedKept", [CCCorpName(holder)])));
    }
    c.Say(game, holder, CCDeskLine(CCDeskClientRelations(), CCTf(n"CyberbaneCorpo-Takeover-Turned", [CCCorpName(raider)])));
    this.Wrap(game, book, CCEndKept());
  }

  // ---- Whistleblower Run (corpo.md 10.1) ----------------------------------------------------------------------------

  private func OfferWhistle(game: GameInstance, book: ref<CCEventBook>) -> Bool {
    let owner = -1;
    let buyer = this.Tipper(game, false, CCTierNobody(), owner);
    return buyer >= 0 && this.OfferWhistleFor(game, book, buyer, owner);
  }

  // A tip from a Mandated Break (Posts/Posts.reds): the intern's corporation on one of its rivals, no code needed.
  public func TipWhistle(game: GameInstance, buyer: Int32) -> Bool {
    let c = this.core;
    let book = CCEventBook.Get(game);
    let deals = CCDealBook.Get(game);
    let s = CCS(game);
    if !IsDefined(book) || !IsDefined(deals) || book.Kind() != CCJobNone() || !s.events || !s.whistles || this.InBadlands(game) {
      return false;
    }
    let rivals = CCCorpRivals(buyer);
    for r in rivals {
      if c.CorpOn(game, r) && !c.Inside(r) && !deals.HasFiles(r) {
        return this.OfferWhistleFor(game, book, buyer, r);
      }
    }
    return false;
  }

  private func OfferWhistleFor(game: GameInstance, book: ref<CCEventBook>, buyer: Int32, owner: Int32) -> Bool {
    let c = this.core;
    let deals = CCDealBook.Get(game);
    let at: Vector4;
    let name: String;
    if buyer < 0 || owner < 0 || !IsDefined(deals) || deals.HasFiles(owner)
       || !this.PickPlace(game, n"", CCConfig.TakeoverPlaceMin(), CCConfig.TakeoverPlaceMax(), at, name) {
      return false;
    }
    if !this.SetEvent(game, book, CCJobWhistle(), buyer, owner, at, CCConfig.WhistleLeadSeconds()) {
      return false;
    }
    c.Say(game, buyer, CCDeskLine(CCDeskRiskAssessment(), CCTf(n"CyberbaneCorpo-Offer-Whistle",
      [CCCorpName(owner), name, CyberbaneAPI.ClockWord(book.From())])));
    c.hub.Refresh(game);
    CCLog.Info(s"A whistleblower walks: \(NameToString(CCCorpFaction(owner)))'s files, tipped by \(NameToString(CCCorpFaction(buyer))).");
    return true;
  }

  public func WhistleEnded(game: GameInstance, placed: Bool, taken: Bool, spared: Bool) -> Void {
    let c = this.core;
    let book = CCEventBook.Get(game);
    let deals = CCDealBook.Get(game);
    if !IsDefined(book) || book.Kind() != CCJobWhistle() {
      return;
    }
    this.m_started = false;
    let owner = book.Target();
    let buyer = book.Offerer();
    if !taken {
      c.Say(game, buyer, CCDeskLine(CCDeskRiskAssessment(), CCT(placed ? n"CyberbaneCorpo-Whistle-Lost" : n"CyberbaneCorpo-Whistle-Lapsed")));
      this.Wrap(game, book, placed ? CCEndFailed() : CCEndLapsed());
      return;
    }
    book.AddDone(CCJobWhistle());
    if IsDefined(deals) {
      deals.TakeFiles(owner, buyer);
      if spared {
        deals.AddSpared();
        c.l3.Emit(game, n"Corpo/Exodus", CCCorpFaction(owner), 1);
        // Level 6: half the time the officer V let walk comes back as one of the owner's Rivals (corpo.md 12).
        if RandF() < 0.5 {
          c.l3.MakeRival(game, CCCorpFaction(owner), CCOfficer(), 1);
        }
        if deals.Spared() >= CCSparedForTitle() {
          c.l3.UnlockTitle(game, CCTitleId(CCTitleWhistle()));
        }
      }
    }
    c.Say(game, buyer, CCDeskLine(CCDeskRiskAssessment(), CCT(spared ? n"CyberbaneCorpo-Whistle-TakenSpared" : n"CyberbaneCorpo-Whistle-Taken")));
    this.AskFiles(game, owner);
    this.Wrap(game, book, CCEndKept());
  }

  // The files, offered to both: the corporation that tipped V off buys, the owner buys them back.
  // The files are gone, sold or sent back: both threads' questions about them are taken back (or end, before level 5).
  private func EndFilesQuestions(game: GameInstance, owner: Int32, buyer: Int32) -> Void {
    let c = this.core;
    c.Withdraw(game, owner, CCAskFiles());
    c.DoneAsking(owner, CCAskFiles());
    if buyer >= 0 {
      c.Withdraw(game, buyer, CCAskFiles());
      c.DoneAsking(buyer, CCAskFiles());
    }
  }

  private func AskFiles(game: GameInstance, owner: Int32) -> Void {
    let c = this.core;
    let deals = CCDealBook.Get(game);
    let buyer = IsDefined(deals) ? deals.FilesFor(owner) : -1;
    if buyer >= 0 {
      let sell: array<String>;
      ArrayPush(sell, CCT(n"CyberbaneCorpo-Files-Sell"));
      ArrayPush(sell, CCT(n"CyberbaneCorpo-Files-NotYet"));
      c.Ask(game, buyer, CCAskFiles(), CCDeskLine(CCDeskRiskAssessment(), CCTf(n"CyberbaneCorpo-Files-BuyerAsks",
            [CCMoney(this.FilesPrice(game, buyer)), CCCorpName(owner)])), sell, 0, CCTokenSellFiles() + buyer);
    }
    let back: array<String>;
    ArrayPush(back, CCT(n"CyberbaneCorpo-Files-Return"));
    ArrayPush(back, CCT(n"CyberbaneCorpo-Files-NotYet"));
    c.Ask(game, owner, CCAskFiles(), CCDeskLine(CCDeskLegal(), CCTf(n"CyberbaneCorpo-Files-OwnerAsks",
          [CCMoney(CCConfig.FilesToOwner())])), back, 0, CCTokenReturnFiles() + owner);
  }

  // What the rival pays: more the better it thinks of V, between 2,000 and 9,000 eddies.
  public func FilesPrice(game: GameInstance, buyer: Int32) -> Int32 {
    let price = Cast<Float>(CCConfig.FilesToRival()) + this.core.Standing(game, buyer) * CCConfig.FilesToRivalPerStanding();
    return Clamp(RoundF(price / 100.0) * 100, 2000, 9000);
  }

  // `sell`: the answer came from a buyer's thread (`corp` the buyer), else from the owner's (`corp` the owner).
  public func FilesAnswered(game: GameInstance, corp: Int32, sell: Bool, choice: Int32) -> Void {
    if choice != 0 {
      return;
    }
    if sell {
      let deals = CCDealBook.Get(game);
      let i = 0;
      while i < CCCorpCount() {
        if IsDefined(deals) && deals.HasFiles(i) && deals.FilesFor(i) == corp {
          this.SellFiles(game, i);
          return;
        }
        i += 1;
      }
      return;
    }
    this.ReturnFiles(game, corp);
  }

  public func SellFiles(game: GameInstance, owner: Int32) -> Void {
    let c = this.core;
    let deals = CCDealBook.Get(game);
    if !IsDefined(deals) || !deals.HasFiles(owner) {
      return;
    }
    let buyer = deals.FilesFor(owner);
    let price = this.FilesPrice(game, buyer);
    deals.DropFiles(owner, true);
    let got = this.core.l3.PayV(game, price);
    CyberbaneAPI.AdjustStanding(game, CCCorpFaction(buyer), CCConfig.FilesStanding(), CCKeyFor("CyberbaneCorpo-History-WorkDone", buyer));
    c.ledger.Change(game, owner, CCConfig.FilesLeakedLiability(), CCIncidentFilesLeaked(), 1, CyberbaneAPI.CurrentDistrict(game), true);
    this.EndFilesQuestions(game, owner, buyer);
    c.Say(game, buyer, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Files-Sold", [CCMoney(got), CCCorpName(buyer)])));
    c.hub.Refresh(game);
  }

  public func ReturnFiles(game: GameInstance, owner: Int32) -> Void {
    let c = this.core;
    let deals = CCDealBook.Get(game);
    if !IsDefined(deals) || !deals.HasFiles(owner) {
      return;
    }
    let buyer = deals.FilesFor(owner);
    deals.DropFiles(owner, true);
    let got = this.core.l3.PayV(game, CCConfig.FilesToOwner());
    c.ledger.Change(game, owner, -CCConfig.FilesReturnedLiability(), CCIncidentFilesReturned(), 1, CyberbaneAPI.CurrentDistrict(game), false);
    this.EndFilesQuestions(game, owner, buyer);
    c.Say(game, owner, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Files-Returned", [CCMoney(got), CCCorpName(owner)])));
    c.hub.Refresh(game);
  }

  // ---- Black Site (corpo.md 10.5) ----------------------------------------------------------------------------------

  private func OfferBlackSite(game: GameInstance, book: ref<CCEventBook>) -> Bool {
    let c = this.core;
    let owner = -1;
    let tipper = this.Tipper(game, true, CCConfig.BlackSiteTier(), owner);
    let at: Vector4;
    let name: String;
    if tipper < 0 || !this.PickPlace(game, n"", CCConfig.TakeoverPlaceMin(), CCConfig.TakeoverPlaceMax() * 1.5, at, name) {
      return false;
    }
    if !this.SetEvent(game, book, CCJobBlackSite(), tipper, owner, at, CCConfig.BlackSiteLeadSeconds()) {
      return false;
    }
    c.Say(game, tipper, CCDeskLine(CCDeskRiskAssessment(), CCTf(n"CyberbaneCorpo-Offer-BlackSite",
      [CCCorpName(owner), name, CyberbaneAPI.ClockWord(book.From())])));
    c.hub.Refresh(game);
    CCLog.Info(s"A black site of \(NameToString(CCCorpFaction(owner))) is tipped by \(NameToString(CCCorpFaction(tipper))).");
    return true;
  }

  public func BlackSiteEnded(game: GameInstance, placed: Bool, cleared: Bool, at: Vector4) -> Void {
    let c = this.core;
    let book = CCEventBook.Get(game);
    if !IsDefined(book) || book.Kind() != CCJobBlackSite() {
      return;
    }
    this.m_started = false;
    let owner = book.Target();
    let tipper = book.Offerer();
    if !cleared {
      c.Say(game, tipper, CCDeskLine(CCDeskRiskAssessment(), CCT(placed ? n"CyberbaneCorpo-BlackSite-Failed" : n"CyberbaneCorpo-BlackSite-Lapsed")));
      this.Wrap(game, book, placed ? CCEndFailed() : CCEndLapsed());
      return;
    }
    book.AddDone(CCJobBlackSite());
    let district = CyberbaneAPI.CurrentDistrict(game);
    this.QueueLoot(at, CCConfig.BlackSiteLootTier());
    c.ledger.Change(game, owner, CCConfig.BlackSiteOwnerLiability(), CCIncidentBlackSite(), 1, district, true);
    let rivals = CCCorpRivals(owner);
    for r in rivals {
      c.ledger.Change(game, r, -CCConfig.BlackSiteRivalLiability(), CCIncidentWorkDone(), 1, district, false);
    }
    CyberbaneAPI.AdjustStanding(game, CCCorpFaction(tipper), CCConfig.CourierStanding(), CCKeyFor("CyberbaneCorpo-History-WorkDone", tipper));
    c.Say(game, tipper, CCDeskLine(CCDeskRiskAssessment(), CCTf(n"CyberbaneCorpo-BlackSite-Cleared", [CCCorpName(owner)])));
    c.l3.Headline(game, n"CyberbaneCorpo-Headline-BlackSite", CCCorpFaction(owner));
    this.Wrap(game, book, CCEndKept());
  }

  // ---- Bad for Business (corpo.md 10.6) -----------------------------------------------------------------------------

  // After a team is beaten: enough of a corporation's teams beaten at Termination, and its executive asks to meet.
  public func MaybeMeeting(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let book = CCEventBook.Get(game);
    let response = CCResponseBook.Get(game);
    let deals = CCDealBook.Get(game);
    let s = CCS(game);
    let asset = CCAssetBook.Get(game);
    // Nothing unasked while the story holds Cyberbane's clocks, nor over one of the Asset's contracts; the next team V
    // beats asks again.
    if !IsDefined(book) || !IsDefined(response) || !IsDefined(deals) || !s.meetings || !c.l3.Present() || book.Kind() != CCJobNone()
       || deals.Met(corp) || !CCCorpHasPeople(corp) || c.DealtTier(game, corp) < CCTierTermination()
       || response.BeatenAtTop(corp) < CCConfig.MeetingAfterTeams() || c.l3.ClockHeld(game) || (IsDefined(asset) && asset.State() != 0) {
      return;
    }
    // The nearest fast-travel point of the Badlands, wherever V is.
    let positions: array<Vector4>;
    let names: array<String>;
    let n = Min(CyberbaneAPI.FindPlaces(game, n"Badlands", 0.0, 30000.0, positions, names), Min(ArraySize(positions), ArraySize(names)));
    let v = CCVPos(game);
    let best = -1;
    let bestD = 1000000.0;
    let i = 0;
    while i < n {
      let d = Vector4.Distance(v, positions[i]);
      if d < bestD {
        best = i;
        bestD = d;
      }
      i += 1;
    }
    if best < 0 || !this.SetEvent(game, book, CCJobMeeting(), corp, corp, positions[best], CCConfig.MeetingLeadSeconds()) {
      return;
    }
    c.l3.Emit(game, n"Corpo/Meeting", CCCorpFaction(corp), 1);
    c.Offered(game);
    c.Say(game, corp, CCDeskLine(CCDeskExecutive(), CCTf(n"CyberbaneCorpo-Offer-Meeting",
      [CCCorpName(corp), names[best], CyberbaneAPI.ClockWord(book.From())])));
    c.hub.Refresh(game);
    CCLog.Info(s"\(NameToString(CCCorpFaction(corp)))'s executive asked to meet V in the Badlands.");
  }

  // V is at the meeting: the executive makes the offer, in the thread or on the card.
  public func AskMeeting(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let options: array<String>;
    ArrayPush(options, CCT(n"CyberbaneCorpo-Meeting-Accept"));
    ArrayPush(options, CCT(n"CyberbaneCorpo-Meeting-Refuse"));
    let text = CCDeskLine(CCDeskExecutive(), CCTf(n"CyberbaneCorpo-Meeting-Offer", [CCCorpName(corp), CCMoney(CCRewardFor(CCConfig.MeetingPay()))]));
    if !c.Ask(game, corp, CCAskMeeting(), text, options, 0, CCTokenMeeting() + corp) {
      c.Say(game, corp, text);
    }
    c.hub.Refresh(game);
  }

  public func MeetingWaiting(game: GameInstance, corp: Int32) -> Bool {
    let book = CCEventBook.Get(game);
    return IsDefined(book) && book.Kind() == CCJobMeeting() && book.Offerer() == corp && this.m_meeting.Asked();
  }

  public func MeetingAnswered(game: GameInstance, corp: Int32, choice: Int32) -> Void {
    let book = CCEventBook.Get(game);
    if IsDefined(book) && book.Kind() == CCJobMeeting() && book.Offerer() == corp {
      this.m_meeting.Answer(choice);
    }
  }

  public func MeetingEnded(game: GameInstance, placed: Bool, outcome: Int32, at: Vector4, spared: Bool) -> Void {
    let c = this.core;
    let book = CCEventBook.Get(game);
    let deals = CCDealBook.Get(game);
    let response = CCResponseBook.Get(game);
    if !IsDefined(book) || book.Kind() != CCJobMeeting() {
      return;
    }
    this.m_started = false;
    let corp = book.Offerer();
    let faction = CCCorpFaction(corp);
    c.l3.Emit(game, n"Corpo/Meeting", faction, 0);
    c.DoneAsking(corp, CCAskMeeting());
    if !placed || outcome == CCMeetingNone() {
      // V never came, or walked away: the offer lapses, and another few teams bring it round again.
      if IsDefined(response) {
        response.ClearBeatenAtTop(corp);
        let k = 0;
        while k < CCConfig.MeetingAfterTeams() - CCConfig.MeetingRetryTeams() {
          response.AddBeaten(corp, true);
          k += 1;
        }
      }
      c.Say(game, corp, CCDeskLine(CCDeskExecutive(), CCT(n"CyberbaneCorpo-Meeting-Lapsed")));
      this.Wrap(game, book, CCEndLapsed());
      return;
    }
    if IsDefined(deals) {
      deals.SetMet(corp);
    }
    if outcome == CCMeetingAccepted() {
      c.ledger.WriteOff(game, corp, CCIncidentMeetingAccepted());
      c.response.CancelBounty(game, corp);
      let got = this.core.l3.PayV(game, CCConfig.MeetingPay());
      this.QueueLootByV(CCConfig.MeetingLootTier());
      // What V owes them by what V earned: a stance set by hand added on top made V their ally for life.
      let standing = c.Earned(game, corp);
      if standing < 0.0 {
        CyberbaneAPI.AdjustStanding(game, faction, -standing, n"");
      }
      c.l3.Emit(game, n"Corpo/Settled", faction, 1);
      CyberbaneAPI.FileHistory(game, faction, n"CyberbaneCorpo-History-MeetingAccepted");
      c.Say(game, corp, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Meeting-Paid", [CCMoney(got), CCCorpName(corp)])));
      this.Wrap(game, book, CCEndAccepted());
      return;
    }
    let ledger = CCLiabilityBook.Get(game);
    if IsDefined(ledger) {
      ledger.AddIncident(corp, CCIncidentMeetingRefused(), 1, n"Badlands", CCGameSeconds(game));
    }
    CyberbaneAPI.FileHistory(game, faction, n"CyberbaneCorpo-History-MeetingRefused");
    if outcome == CCMeetingSurvived() {
      this.QueueLoot(at, CCConfig.MeetingLootTier());
      c.l3.UnlockTitle(game, CCTitleId(CCTitleBadBusiness()));
      c.Say(game, corp, CCDeskLine(CCDeskSpecialProjects(), CCT(n"CyberbaneCorpo-Meeting-Survived")));
      // Level 6: an executive V let live after refusing comes back as one of the corporation's Rivals (corpo.md 10.6, 12).
      if spared {
        let rival = c.l3.MakeRival(game, faction, CCOfficer(), 2);
        if rival > 0 {
          c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Meeting-Spared", [CCCorpName(corp), CyberbaneAPI.RivalName(game, rival)]));
        }
      }
      this.Wrap(game, book, CCEndSurvived());
      return;
    }
    this.Wrap(game, book, CCEndFailed());
  }

  // ---- How a job ends ---------------------------------------------------------------------------------------------

  // The courier's and the takeover's endings, which move the books; the other kinds settle their own and wrap.
  private func Finish(game: GameInstance, book: ref<CCEventBook>, end: Int32) -> Void {
    let c = this.core;
    let kind = book.Kind();
    let offerer = book.Offerer();
    let target = book.Target();
    let district = CyberbaneAPI.CurrentDistrict(game);
    if kind == CCJobCourier() {
      if end == CCEndKept() {
        book.AddDone(kind);
        let got = this.core.l3.PayV(game, CCConfig.CourierPay());
        this.WorkDone(game, offerer, CCConfig.CourierStanding(), district);
        c.ledger.Change(game, target, CCConfig.CourierLiability(), CCIncidentCourierLost(), 1, district, true);
        c.Say(game, offerer, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Courier-Kept",
                                                                 [CCMoney(got), CCCorpName(offerer)])));
        if book.Done(kind) >= CCCouriersForTitle() {
          c.l3.UnlockTitle(game, CCTitleId(CCTitleCouriers()));
        }
      }
      if end == CCEndFailed() {
        c.Say(game, offerer, CCDeskLine(CCDeskClientRelations(), CCT(n"CyberbaneCorpo-Courier-Failed")));
      }
      if end == CCEndLapsed() {
        c.Say(game, offerer, CCDeskLine(CCDeskClientRelations(), CCT(n"CyberbaneCorpo-Courier-Lapsed")));
      }
      if end == CCEndDeclined() || end == CCEndLapsed() {
        c.programs.RetainerMissed(game, offerer);
      }
    }
    if kind == CCJobFreight() {
      if end == CCEndKept() {
        book.AddDone(kind);
        let got = this.core.l3.PayV(game, CCConfig.FreightPay());
        this.WorkDone(game, offerer, CCConfig.CourierStanding(), district);
        c.ledger.Change(game, target, CCConfig.FreightLiability(), CCIncidentCourierLost(), 1, district, true);
        // Level 6: the cargo is V's to sell through the street's own talk (the owner's enemies pay more).
        c.l3.Goods(game, CCCorpFaction(target), CCConfig.FreightGoods());
        c.Say(game, offerer, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Freight-Kept",
                                                                 [CCMoney(got), CCCorpName(offerer)])));
      }
      if end == CCEndFailed() || end == CCEndLapsed() {
        c.Say(game, offerer, CCDeskLine(CCDeskRiskAssessment(), CCT(n"CyberbaneCorpo-Freight-Missed")));
      }
    }
    if kind == CCJobTakeover() {
      if end == CCEndKept() || end == CCEndFinished() {
        book.AddDone(kind);
        c.ledger.Change(game, target, CCConfig.TakeoverLiability(), CCIncidentSiteDispute(), 1, district, true);
      }
      if end == CCEndKept() {
        this.WorkDone(game, offerer, CCConfig.TakeoverStanding(), district);
        c.Say(game, offerer, CCDeskLine(CCDeskClientRelations(), CCTf(n"CyberbaneCorpo-Takeover-Kept", [CCCorpName(target)])));
      }
      if end == CCEndFinished() {
        CyberbaneAPI.AdjustStanding(game, CCCorpFaction(offerer), CCConfig.TakeoverFinishedStanding(),
                                    CCKeyFor("CyberbaneCorpo-History-Site", offerer));
        c.Say(game, offerer, CCDeskLine(CCDeskClientRelations(), CCTf(n"CyberbaneCorpo-Takeover-Finished", [CCCorpName(target)])));
      }
      if end == CCEndFailed() {
        c.Say(game, offerer, CCDeskLine(CCDeskClientRelations(), CCTf(n"CyberbaneCorpo-Takeover-Failed", [CCCorpName(target)])));
      }
      if end == CCEndHeldWithout() {
        c.Say(game, offerer, CCDeskLine(CCDeskClientRelations(), CCTf(n"CyberbaneCorpo-Takeover-HeldWithout", [CCCorpName(target)])));
      }
      if end == CCEndLostWithout() {
        c.Say(game, offerer, CCDeskLine(CCDeskClientRelations(), CCTf(n"CyberbaneCorpo-Takeover-LostWithout", [CCCorpName(target)])));
      }
    }
    if kind == CCJobMeeting() {
      c.l3.Emit(game, n"Corpo/Meeting", CCCorpFaction(offerer), 0);
    }
    this.Wrap(game, book, end);
  }

  // What every ending does: the world part let go, the next offer's time, the book cleared.
  private func Wrap(game: GameInstance, book: ref<CCEventBook>, end: Int32) -> Void {
    let c = this.core;
    CCLog.Info(s"Job \(book.Serial()) (kind \(book.Kind())) ended: \(end).");
    c.DoneAsking(book.Offerer(), CCAskJob());
    this.ReleaseWorld(game);
    let gap = end == CCEndDeclined() ? CCConfig.JobDeclinedGap() : CCConfig.JobGapSeconds();
    book.SetNextAt(CCGameSeconds(game) + gap / MaxF(CCS(game).eventsOften, 0.25));
    book.End();
    c.hub.Refresh(game);
  }

  // Work done for a corporation: it thinks better of V, and its file on V eases (corpo.md 6.2).
  private func WorkDone(game: GameInstance, corp: Int32, standing: Float, district: CName) -> Void {
    let c = this.core;
    CyberbaneAPI.AdjustStanding(game, CCCorpFaction(corp), standing, CCKeyFor("CyberbaneCorpo-History-WorkDone", corp));
    c.ledger.Change(game, corp, -CCConfig.WorkDoneLiability(), CCIncidentWorkDone(), 1, district, false);
  }

  // Anything of the job still in the world, the safe way, and the pin. A courier that has ended is left to Cyberbane,
  // which takes it off the road once V is well away, so the car V just stopped does not vanish the moment V looks away.
  public func ReleaseWorld(game: GameInstance) -> Void {
    if this.m_convoy > 0 && CyberbaneAPI.ConvoyOutcome(game, this.m_convoy) == CBConvoyOutcomeRunning() {
      CyberbaneAPI.ReleaseConvoy(game, this.m_convoy);
    }
    if this.m_pin > 0 {
      CyberbaneAPI.Unpin(game, this.m_pin);
    }
    this.m_convoy = 0;
    this.m_pin = 0;
    this.m_started = false;
    this.m_onRoad = false;
    this.m_lateWaits = 0;
    this.m_askTick = 0;
  }

  // ---- Loot ------------------------------------------------------------------------------------------------------

  private func QueueLoot(at: Vector4, tier: Int32) -> Void {
    let loot = new CCLootOwed();
    loot.at = at;
    loot.tier = tier;
    this.OweLoot(loot);
  }

  // What V is handed on the spot. Asked once, it was lost whenever that moment was not settled (a load, a story moment).
  public func QueueLootByV(tier: Int32) -> Void {
    let loot = new CCLootOwed();
    loot.byV = true;
    loot.tier = tier;
    this.OweLoot(loot);
  }

  // The newest few are kept, each until it is laid. Cyberbane lays loot only near V, in a settled world.
  private func OweLoot(loot: ref<CCLootOwed>) -> Void {
    loot.tries = CCConfig.LootRetryTicks();
    ArrayPush(this.m_loot, loot);
    if ArraySize(this.m_loot) > CCConfig.LootOwedMost() {
      ArrayErase(this.m_loot, 0);
    }
  }

  private func LootTick(game: GameInstance) -> Void {
    // From API level 11 a false means nothing was given, so it is asked for as long as it takes. Before it a false could
    // also mean V had it and the game laid no bag: there the asking has an end.
    let counted = CyberbaneAPI.ApiLevel() < 11;
    let i = ArraySize(this.m_loot) - 1;
    while i >= 0 {
      let loot = this.m_loot[i];
      if CyberbaneAPI.DropLoot(game, loot.byV ? CCVPos(game) : loot.at, loot.tier) {
        ArrayErase(this.m_loot, i);
        CCLog.Info("What the job left is on the ground.");
      } else {
        loot.tries -= 1;
        if counted && loot.tries <= 0 {
          ArrayErase(this.m_loot, i);
        }
      }
      i -= 1;
    }
  }

  // Why nothing was offered, once a game hour at most (for bug reports; the log is English).
  private func Why(game: GameInstance, why: String) -> Void {
    let now = CCGameSeconds(game);
    if this.m_whyAt <= 0.0 || now - this.m_whyAt >= CCConfig.SecondsPerHour() {
      this.m_whyAt = now;
      CCLog.Info(s"No city event this time: \(why).");
    }
  }
}
