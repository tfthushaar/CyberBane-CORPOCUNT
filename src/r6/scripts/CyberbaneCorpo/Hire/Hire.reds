module CyberbaneCorpo

// A security contract (Cyberbane's API level 8): a corporation that counts V a friend sends a few of its own people to
// meet V, and whoever V pays for leaves it for V's crew.
//
// Asked for on the corporation's card or on Partner Net, one contract at a time. Its people wait at a place near V, neutral
// to V, put there by Cyberbane once V is close; the pin stands from the start. In street talk V asks one of them what it
// would take, hears the price, and says yes or leaves it. The money is taken on the next tick, then Cyberbane hires that very
// person and they walk off. V may hire all of them. The hours never close on V standing with them. Shooting at them ends the
// contract, and they fight back.

public func CCTopicHire() -> Int32 = 5
public func CCTopicDeal() -> Int32 = 6

public func CCTopicIsHire(token: Int32) -> Bool {
  return token == CCTopicHire() || token == CCTopicDeal();
}

@if(ModuleExists("Cyberbane.Api2"))
public class CCHire {
  public let core: wref<CCCore>;
  // The people out now: their group, how long, whether they were ever seen standing, and their bodies as counted on the
  // last tick, so street talk knows them.
  private let m_group: Int32;
  private let m_age: Int32;
  private let m_seen: Bool;
  private let m_bodies: array<EntityID>;
  private let m_pin: Int32;
  private let m_lateWaits: Int32;
  // V shot at them: the contract is off the books, and its people stay out until the fight is over.
  private let m_broken: Bool;
  // For street talk, worked out on the tick.
  private let m_price: Int32;
  private let m_funds: Bool;
  private let m_room: Bool;
  // Who has named V their price, and the deal V made, to settle on the next tick.
  private let m_asked: Bool;
  private let m_askedBody: EntityID;
  private let m_deal: Bool;

  // Street talk's lines last a session, so they are added each one.
  public func Start(game: GameInstance) -> Void {
    let c = this.core;
    if !c.l3.Level8() {
      return;
    }
    c.l3.Topic(game, n"CyberbaneCorpo-Talk-Hire", CCTopicHire(), this);
    c.l3.Topic(game, n"CyberbaneCorpo-Talk-HireDeal", CCTopicDeal(), this);
  }

  // The people go, the safe way, and so does the pin. The contract itself is the book's.
  public func ReleaseWorld(game: GameInstance) -> Void {
    this.ReleaseGroup(game);
    if this.m_pin > 0 {
      CyberbaneAPI.Unpin(game, this.m_pin);
    }
    this.m_pin = 0;
    this.m_lateWaits = 0;
    this.m_broken = false;
  }

  private func ReleaseGroup(game: GameInstance) -> Void {
    if this.m_group > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_group);
    }
    this.m_group = 0;
    this.m_age = 0;
    this.m_seen = false;
    this.m_asked = false;
    this.m_deal = false;
    ArrayClear(this.m_bodies);
  }

  // Corpo switched off: the contract is forgotten with everything else out in the world.
  public func CallOff(game: GameInstance) -> Void {
    let book = CCServiceBook.Get(game);
    if IsDefined(book) && book.HireOpen() {
      book.CloseHire(0.0);
    }
    this.ReleaseWorld(game);
  }

  // ---- Asking for one ---------------------------------------------------------------------------------------------

  public func Allied(game: GameInstance, corp: Int32) -> Bool {
    return this.core.Posture(game, corp) == 0;
  }

  // The corporation would send people now: Friendly or better, with soldiers of its own, and no contract running.
  public func Offered(game: GameInstance, corp: Int32) -> Bool {
    let c = this.core;
    let book = CCServiceBook.Get(game);
    return IsDefined(book) && c.l3.Level8() && c.l3.CrewOn() && c.CorpOn(game, corp) && CCCorpHasPeople(corp)
        && c.Posture(game, corp) <= 1 && !book.HireOpen() && this.m_group <= 0 && CCGameSeconds(game) >= book.HireNextAt();
  }

  public func Order(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let book = CCServiceBook.Get(game);
    if !IsDefined(book) || !this.Offered(game, corp) {
      return;
    }
    let why = c.l3.CrewNoRoomWhy(game);
    if StrLen(why) > 0 {
      this.Tell(game, corp, CCTf(n"CyberbaneCorpo-Hire-NoRoom", [why]));
      return;
    }
    let district = CyberbaneAPI.CurrentDistrict(game);
    let positions: array<Vector4>;
    let names: array<String>;
    let n = 0;
    // In the city only: the Badlands are the Nomads' ground, and none of Corpo's people wait there.
    if IsNameValid(district) && NotEquals(district, n"Badlands") {
      n = CyberbaneAPI.FindPlaces(game, n"", CCConfig.HirePlaceMin(), CCConfig.HirePlaceMax(), positions, names);
      n = Min(n, Min(ArraySize(positions), ArraySize(names)));
    }
    if n <= 0 {
      this.Tell(game, corp, CCT(n"CyberbaneCorpo-Hire-NoPlace"));
      return;
    }
    let vpos = CCVPos(game);
    let best = 0;
    let i = 1;
    while i < n {
      if Vector4.Distance(positions[i], vpos) < Vector4.Distance(positions[best], vpos) {
        best = i;
      }
      i += 1;
    }
    let until = CCGameSeconds(game) + CCConfig.HireWindow();
    this.ReleaseWorld(game);
    book.OpenHire(corp, positions[best], until);
    this.Pin(game, book);
    this.Tell(game, corp, CCTf(n"CyberbaneCorpo-Hire-Ordered", [IntToString(CCConfig.HirePeople()), names[best], CyberbaneAPI.ClockWord(until),
                                                                CCMoney(CCConfig.HirePrice(this.Allied(game, corp)))]));
    CCLog.Info(s"\(NameToString(CCCorpFaction(corp))) wrote V a security contract.");
  }

  // Its line for the corporation's file, "" when it has none open.
  public func FileLine(game: GameInstance, corp: Int32) -> String {
    let book = CCServiceBook.Get(game);
    return IsDefined(book) && book.HireOpen() && book.HireCorp() == corp
             ? CCTf(n"CyberbaneCorpo-File-Hire", [CyberbaneAPI.ClockWord(book.HireUntil())]) : "";
  }

  private func Tell(game: GameInstance, corp: Int32, text: String) -> Void {
    this.core.Say(game, corp, CCDeskLine(CCDeskHumanResources(), text));
  }

  private func Pin(game: GameInstance, book: ref<CCServiceBook>) -> Void {
    if this.m_pin <= 0 {
      this.m_pin = this.core.l3.PinWith(game, n"CyberbaneCorpo-Pin-Hire", n"CyberbaneCorpo-Pin-HireLine", book.HirePlace(), 0.0);
    }
  }

  // ---- Running it -------------------------------------------------------------------------------------------------

  public func Tick(game: GameInstance, ticks: Int32) -> Void {
    let c = this.core;
    let book = CCServiceBook.Get(game);
    if this.m_broken {
      this.WatchBroken(game);
      return;
    }
    if !IsDefined(book) || !book.HireOpen() {
      if this.m_group > 0 || this.m_pin > 0 {
        this.ReleaseWorld(game);
      }
      return;
    }
    let corp = book.HireCorp();
    if this.m_deal {
      this.Settle(game, book, corp);
    }
    if ticks % CCConfig.WatchEveryTicks() == 0 {
      this.Pin(game, book);   // after a load, or the map's markers switched back on
      if !c.CorpOn(game, corp) || !c.l3.CrewOn() || c.Posture(game, corp) > 2 {
        this.Close(game, book, n"CyberbaneCorpo-Hire-Cancelled");
        return;
      }
    }
    let now = CCGameSeconds(game);
    let away = Vector4.Distance(CCVPos(game), book.HirePlace());
    if this.m_group > 0 {
      this.Watch(game, book, corp, now, away);
      return;
    }
    let near = away <= CCConfig.ContractPlaceDistance();
    if now > book.HireUntil() {
      // V got there as the hours ran out: they come all the same, a few times at most.
      if !near || this.m_lateWaits >= CCConfig.ContractLateWaits() {
        this.Over(game, book);
        return;
      }
      this.m_lateWaits += 1;
      book.HoldHire(now + CCConfig.ContractStaySeconds());
    }
    if near && ticks % CCConfig.ContractPlaceEveryTicks() == 0 && !c.l3.ClockHeld(game) {
      this.Place(game, book, corp);
    }
  }

  private func Place(game: GameInstance, book: ref<CCServiceBook>, corp: Int32) -> Void {
    let spec = new CBSpawnSpec();
    spec.faction = CCCorpFaction(corp);
    spec.records = CCRecoveryTeam(corp);
    spec.count = Max(CCConfig.HirePeople() - book.HireTaken(), 1);
    spec.place = CBApiPlaceAt();
    spec.at = book.HirePlace();
    spec.grade = CBApiGradeCrew();
    if !this.core.l3.MakeNeutral(spec) {
      return;
    }
    let group = CyberbaneAPI.RequestGroup(game, spec);
    if group <= 0 {
      CCLog.Info(s"The security contract's people could not be placed yet: \(CyberbaneAPI.GroupWhyNot(game, 0)).");
      return;
    }
    this.m_group = group;
    this.m_age = 0;
    this.m_seen = false;
    CCLog.Info(s"The security contract's people are in place (group \(group)).");
  }

  private func Watch(game: GameInstance, book: ref<CCServiceBook>, corp: Int32, now: Float, away: Float) -> Void {
    let c = this.core;
    this.m_age += 1;
    if c.l3.SideTaken(game, this.m_group) == 2 {
      this.Break(game, book, corp);
      return;
    }
    let alive = CyberbaneAPI.GroupAlive(game, this.m_group);
    if alive > 0 {
      this.m_seen = true;
    }
    // Everybody hired, or lost to somebody else's fight; or the hours are out and V has left them.
    if (this.m_seen && alive == 0) || (now > book.HireUntil() && away > CCConfig.HireHereDistance()) {
      this.Over(game, book);
      return;
    }
    // Never stood after all, or V left: they come again when V does, while the contract runs.
    if (!this.m_seen && this.m_age >= CCConfig.PostPlaceTicks()) || away > CCConfig.PostLeaveDistance() {
      this.ReleaseGroup(game);
      return;
    }
    let bodies: array<EntityID>;
    CyberbaneAPI.GroupBodies(game, this.m_group, bodies);
    this.m_bodies = bodies;
    this.m_price = CCConfig.HirePrice(this.Allied(game, corp));
    this.m_funds = CCCanPay(game, this.m_price);
    this.m_room = StrLen(c.l3.CrewNoRoomWhy(game)) == 0;
  }

  // V turned on them: the contract is over, and they fight until it is done or V is gone.
  private func Break(game: GameInstance, book: ref<CCServiceBook>, corp: Int32) -> Void {
    book.CloseHire(CCGameSeconds(game) + CCConfig.HireGap());
    if this.m_pin > 0 {
      CyberbaneAPI.Unpin(game, this.m_pin);
    }
    this.m_pin = 0;
    this.m_age = 0;
    this.m_asked = false;
    this.m_deal = false;
    ArrayClear(this.m_bodies);
    this.m_broken = true;
    this.Tell(game, corp, CCT(n"CyberbaneCorpo-Hire-Broken"));
    this.core.hub.Refresh(game);
  }

  private func WatchBroken(game: GameInstance) -> Void {
    this.m_age += 1;
    if this.m_group <= 0 || CyberbaneAPI.GroupAlive(game, this.m_group) == 0 || this.m_age >= CCConfig.TeamMaxTicks() {
      this.ReleaseWorld(game);
    }
  }

  private func Over(game: GameInstance, book: ref<CCServiceBook>) -> Void {
    this.Close(game, book, book.HireTaken() > 0 ? n"CyberbaneCorpo-Hire-Done" : n"CyberbaneCorpo-Hire-Lapsed");
  }

  private func Close(game: GameInstance, book: ref<CCServiceBook>, key: CName) -> Void {
    let corp = book.HireCorp();
    book.CloseHire(CCGameSeconds(game) + (book.HireTaken() > 0 ? CCConfig.HireGap() : CCConfig.HireGapNone()));
    this.ReleaseWorld(game);
    this.Tell(game, corp, CCT(key));
    this.core.hub.Refresh(game);
  }

  // The deal V made a tick ago: the money first, then the person, and the money back when Cyberbane can't take them.
  private func Settle(game: GameInstance, book: ref<CCServiceBook>, corp: Int32) -> Void {
    let c = this.core;
    this.m_deal = false;
    this.m_asked = false;
    if this.m_group <= 0 {
      return;
    }
    let price = this.m_price;
    let allied = this.Allied(game, corp);
    if !c.l3.ChargeV(game, price) {
      c.Say(game, corp, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Settle-Short", [CCMoney(price)])));
      return;
    }
    if c.l3.Hire(game, this.m_group, this.m_askedBody, CCConfig.HireLoyalty(allied), CCConfig.HireWins(allied)) <= 0 {
      CCPay(game, price);
      this.Tell(game, corp, CCT(n"CyberbaneCorpo-Hire-Refunded"));
      return;
    }
    book.AddHired();
    CyberbaneAPI.FileHistory(game, CCCorpFaction(corp), CCKeyFor("CyberbaneCorpo-History-Hired", corp));
    c.hub.Refresh(game);
    CCLog.Info(s"V hired one of \(NameToString(CCCorpFaction(corp)))'s people for \(price).");
  }

  // ---- Street talk ------------------------------------------------------------------------------------------------

  // Asked while the talk is on screen: only what the tick worked out.
  public func Shown(token: Int32, speaker: EntityID) -> Bool {
    if this.m_group <= 0 || this.m_broken || this.m_deal || !ArrayContains(this.m_bodies, speaker) {
      return false;
    }
    let asked = this.m_asked && Equals(this.m_askedBody, speaker);
    return token == CCTopicDeal() ? asked : !asked;
  }

  // V said it: the answer now, and a deal written down for the next tick.
  public func Said(token: Int32, speaker: EntityID) -> String {
    if !this.Shown(token, speaker) {
      return "";
    }
    if !this.m_room {
      return CCT(n"CyberbaneCorpo-Talk-HireNoRoom");
    }
    if token == CCTopicHire() {
      this.m_asked = true;
      this.m_askedBody = speaker;
      return CCTf(n"CyberbaneCorpo-Talk-HirePrice", [CCMoney(this.m_price)]);
    }
    if !this.m_funds {
      return CCTf(n"CyberbaneCorpo-Talk-HireShort", [CCMoney(this.m_price)]);
    }
    this.m_deal = true;
    return CCT(n"CyberbaneCorpo-Talk-HireTaken");
  }
}
