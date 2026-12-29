module CyberbaneCorpo

// The Asset (corpo.md 23): V as a corporate hitman, on Cyberbane's API level 6 (2.9.0).
//
// Bianca V, the corporations' middleman, pitches a contract in her own thread; the client's own line asks the question
// (take it, take it with the intel package, give it to the crew, pass), since answerable threads stay with the
// corporation (expansions.md 5.3). The same choice is on Partner Net and the Hub.
//
// A contract has a client, a target with guards at a place on the street, a window, and terms the client reads off
// Cyberbane's kill report: unseen or seen, the method, killed or put down. Six kinds: a Quiet One (unseen, sometimes a
// method forbidden), a Message (seen, filed as a headline), an Accident (unseen, blunt, fists or explosive), a Lift (put
// down, then walked to a car), a Sweep (a competitor's post cleared) and a Proxy (Cyberbane's own corporate contract).
// Without the intel package the target's hour is unknown until V leans on, stands over or scans one of the client's or
// the target's people.
//
// Pay comes through Cyberbane's reward scale. A kill costs V with the target's corporation (file, standing and a few days
// of heat), and the heat fades faster on home ground (Ledger). A target who gets away becomes one of Cyberbane's Rivals,
// still wanted at half the fee, and at rank 3 holds a black site. A Message may bring another corporation's Asset after V.
// Bianca's trust rises with clean work and falls with messy work; four messy contracts in five, or killing a client's own
// people during its contract, gets V burned: no work for a week, the client's price on V's head and its Asset after V,
// unless V pays to be forgotten or kills the Asset. Corporations also try to poach V's crew; with Bianca's trust high V
// hears of it a day ahead.

public func CCContractPitchKey(kind: Int32) -> CName {
  switch kind {
    case 1: return n"CyberbaneCorpo-Contract-PitchQuiet";
    case 2: return n"CyberbaneCorpo-Contract-PitchMessage";
    case 3: return n"CyberbaneCorpo-Contract-PitchAccident";
    case 4: return n"CyberbaneCorpo-Contract-PitchLift";
    case 5: return n"CyberbaneCorpo-Contract-PitchSweep";
    default: return n"CyberbaneCorpo-Contract-PitchProxy";
  }
}

public func CCContractNameKey(kind: Int32) -> CName {
  switch kind {
    case 1: return n"CyberbaneCorpo-Contract-Quiet";
    case 2: return n"CyberbaneCorpo-Contract-Message";
    case 3: return n"CyberbaneCorpo-Contract-Accident";
    case 4: return n"CyberbaneCorpo-Contract-Lift";
    case 5: return n"CyberbaneCorpo-Contract-Sweep";
    default: return n"CyberbaneCorpo-Contract-Proxy";
  }
}

// The pin's line under its name: what the client wants.
public func CCContractLineKey(kind: Int32) -> CName {
  switch kind {
    case 1: return n"CyberbaneCorpo-Pin-ContractQuiet";
    case 2: return n"CyberbaneCorpo-Pin-ContractMessage";
    case 3: return n"CyberbaneCorpo-Pin-ContractAccident";
    case 4: return n"CyberbaneCorpo-Pin-ContractLift";
    default: return n"CyberbaneCorpo-Pin-ContractSweep";
  }
}

public func CCContractPay(kind: Int32) -> Int32 {
  switch kind {
    case 1: return CCConfig.PayQuiet();
    case 2: return CCConfig.PayMessage();
    case 3: return CCConfig.PayAccident();
    case 4: return CCConfig.PayLift();
    case 5: return CCConfig.SweepPerHead() * CCConfig.SweepPeople();
    default: return 0;
  }
}

// How likely the crew brings it off.
public func CCContractCrewOdds(kind: Int32) -> Float {
  switch kind {
    case 1: return 0.7;
    case 2: return 0.55;
    case 3: return 0.65;
    case 4: return 0.5;
    default: return 0.6;
  }
}

// The method the client forbids on a Quiet One, by Cyberbane's method bits: guns, explosives or quickhacks.
public func CCForbidKey(bits: Int32) -> CName {
  if bits == 8 { return n"CyberbaneCorpo-Contract-NoGuns"; }
  if bits == 32 { return n"CyberbaneCorpo-Contract-NoExplosives"; }
  if bits == 16 { return n"CyberbaneCorpo-Contract-NoHacks"; }
  return n"CyberbaneCorpo-Contract-AnyMethod";
}

// The target of a contract: a person of the target corporation's own records (corpo.md S-3 keeps suits out until they
// are proven), the researchers being the corporations' netrunner and tech.
public func CCTargetRecord(corp: Int32, kind: Int32) -> TweakDBID {
  if kind == CCContractLift() || kind == CCContractQuiet() {
    if corp == CCCorpArasaka() {
      return kind == CCContractLift() ? t"Character.arasaka_netrunner_netrunner2_yukimura_wa_rare"
                                      : t"Character.arasaka_netrunner_netrunner2_yukimura_ma_rare";
    }
    if corp == CCCorpMilitech() {
      return kind == CCContractLift() ? t"Character.militech_tech_grenadier2_omaha_ma_rare"
                                      : t"Character.militech_tech_franged2_omaha_ma_rare";
    }
    return t"Character.kangtao_officer_grenadier3_mah_elite";
  }
  if kind == CCContractAccident() {
    return CCOfficer();
  }
  return CCElite(corp);
}

// Kang Tao has no researcher of its own in the game's records: Lifts are of Arasaka's and Militech's people.
public func CCLiftable(corp: Int32) -> Bool {
  return corp == CCCorpArasaka() || corp == CCCorpMilitech();
}

// V's Aldecaldo and Wraith kin are MADMAX's to tempt (its N7): Corpo never makes them an offer.
public func CCNomadKin(faction: CName) -> Bool {
  return Equals(faction, n"Aldecaldos") || Equals(faction, n"Wraiths");
}

// Where a target Rival at rank 3 holds a black site: one of its corporation's places (corpo.md 4.2), always in the city,
// since the Badlands' strongholds are MADMAX's (its N9).
public func CCHoldPlace(corp: Int32) -> CName {
  return corp == CCCorpArasaka() ? n"ArasakaWaterfront" : n"Downtown";
}

// The site/Hub buttons.
public func CCActContractIntel() -> Int32 = 13
public func CCActContract() -> Int32 = 14
public func CCActContractCrew() -> Int32 = 15
public func CCActContractPass() -> Int32 = 16
public func CCActForget() -> Int32 = 17
public func CCActCounter() -> Int32 = 18

@if(ModuleExists("Cyberbane.Api2"))
public class CCAsset {
  public let core: wref<CCCore>;
  // This session: the contract's people, the target's body, and how it is going.
  private let m_target: Int32;
  private let m_guards: Int32;
  private let m_post: Int32;
  private let m_escort: Int32;
  private let m_body: EntityID;
  private let m_bodyKnown: Bool;
  private let m_placed: Bool;
  private let m_seen: Bool;
  private let m_engaged: Bool;
  private let m_walking: Bool;
  private let m_marked: Bool;            // the target has their marker and the bar
  private let m_liftWait: Int32;         // ticks a Lift's target has been with nobody
  private let m_liftWalked: Int32;       // ticks they have walked with V
  private let m_liftTries: Int32;        // how often they have been sent after V
  private let m_sweep: Int32;            // how many a Sweep's post was given
  private let m_slain: array<Int32>;     // Rivals dead since the last tick, V's kill or not
  private let m_away: Int32;
  private let m_placeTries: Int32;       // ticks spent trying to put them there
  private let m_hereTicks: Int32;        // ticks V has waited at the place before they came
  private let m_toldEarly: Bool;
  private let m_lateWaits: Int32;        // how often the contract was held open for V
  private let m_placedAge: Int32;
  private let m_pin: Int32;
  private let m_carPin: Int32;
  private let m_pinned: Bool;
  // The offer's answers in the order the client's question listed them.
  private let m_offerActs: array<Int32>;
  // City Center held for the corporations this session.
  private let m_ground: Bool;
  // Intel from Cyberbane's own reaction, acted on at the tick: 1 the target's hour, 2 the partner code.
  private let m_noteIntel: Int32;
  private let m_noteCorp: Int32;
  private let m_notePerson: EntityID;

  // ---- The session ----------------------------------------------------------------------------------------------

  public func Start(game: GameInstance) -> Void {
    let c = this.core;
    this.m_ground = false;
    this.m_pinned = false;
    if !c.l3.Level6() {
      return;
    }
    let i = 0;
    while i < CCCorpCount() {
      if CCCorpHasPeople(i) {
        c.l3.Intel(game, CCCorpFaction(i), this);
      }
      i += 1;
    }
  }

  public func Reset() -> Void {
    this.m_noteIntel = 0;
    ArrayClear(this.m_offerActs);
  }

  // Everything of the contract in the world goes, the safe way; the book keeps the contract.
  public func ReleaseWorld(game: GameInstance) -> Void {
    let c = this.core;
    if this.m_target > 0 { CyberbaneAPI.ReleaseGroup(game, this.m_target); }
    if this.m_guards > 0 { CyberbaneAPI.ReleaseGroup(game, this.m_guards); }
    if this.m_post > 0 { c.l3.ReleasePost(game, this.m_post); }
    if this.m_escort > 0 { c.l3.ReleaseEscort(game, this.m_escort); }
    if this.m_pin > 0 { CyberbaneAPI.Unpin(game, this.m_pin); }
    if this.m_carPin > 0 { CyberbaneAPI.Unpin(game, this.m_carPin); }
    c.l3.WithdrawSkipTime(game, n"Corpo/Contract");
    this.m_target = 0;
    this.m_guards = 0;
    this.m_post = 0;
    this.m_escort = 0;
    this.m_pin = 0;
    this.m_carPin = 0;
    this.m_bodyKnown = false;
    this.m_placed = false;
    this.m_seen = false;
    this.m_engaged = false;
    this.m_walking = false;
    this.m_marked = false;
    this.m_liftWait = 0;
    this.m_liftWalked = 0;
    this.m_liftTries = 0;
    this.m_sweep = 0;
    this.m_away = 0;
    this.m_placeTries = 0;
    this.m_hereTicks = 0;
    this.m_toldEarly = false;
    this.m_lateWaits = 0;
    this.m_placedAge = 0;
    this.m_pinned = false;
  }

  // Corpo switched off: City Center goes back to the street as well.
  public func CallOff(game: GameInstance) -> Void {
    // A contract under way is let go as nobody's fault, as the city's job is: its window ran out while Corpo was off.
    let open = CCAssetBook.Get(game);
    if IsDefined(open) && open.State() != CCContractNone() {
      this.Finish(game, open, false);
    }
    this.ReleaseWorld(game);
    if this.m_ground {
      this.core.l3.ClearHolder(game, n"CityCenter");
      this.m_ground = false;
    }
  }

  public func Tick(game: GameInstance, ticks: Int32) -> Void {
    this.SlainByOthers(game);
    let c = this.core;
    let book = CCAssetBook.Get(game);
    if !c.l3.Level6() || !IsDefined(book) {
      return;
    }
    let now = CCGameSeconds(game);
    this.ActIntel(game, book);
    if ticks % CCConfig.WatchEveryTicks() == 1 {
      this.KeepGround(game);
      this.WatchBurn(game, book, now);
      this.WatchPoach(game, book, now);
      this.WatchHeat(game, book, now);
    }
    if book.State() == CCContractOn() {
      this.Run(game, book, now);
      return;
    }
    if book.State() == CCContractOffered() {
      if now - book.OfferedAt() > CCConfig.ContractAnswerWait() {
        c.Withdraw(game, book.Client(), CCAskContract());
        c.DoneAsking(book.Client(), CCAskContract());
        c.l3.FromHandler(game, CCT(n"CyberbaneCorpo-Contract-Withdrawn"));
        this.Finish(game, book, false);
      }
      return;
    }
    if ticks % CCConfig.ContractLookEveryTicks() == 0 {
      this.MaybeOffer(game, book, now);
    }
  }

  // ---- City Center, corp ground (corpo.md 23.9) ------------------------------------------------------------------

  private func KeepGround(game: GameInstance) -> Void {
    let c = this.core;
    let want = CCS(game).corpGround;
    // Asked of Cyberbane every time rather than remembered: Cyberbane lets go of a fixed holder whenever a save loads
    // (whatever the order its systems and Corpo's come back in), and a flag of Corpo's own then said City Center was held
    // while the Streets page said nobody held it. A fixed holder is the whole of a district's share.
    if want {
      let held = c.l3.TurfShareOf(game, n"CityCenter", CCCorpFaction(CCCorpArasaka())) >= 0.99;
      this.m_ground = held || c.l3.SetHolder(game, n"CityCenter", CCCorpFaction(CCCorpArasaka()), n"CyberbaneCorpo-Turf-Corporations");
    }
    if !want && this.m_ground {
      c.l3.ClearHolder(game, n"CityCenter");
      this.m_ground = false;
    }
  }

  // ---- Offers ---------------------------------------------------------------------------------------------------

  // V asked for work and none was to be had: the next look is now, not hours away.
  public func LookSoon(game: GameInstance) -> Void {
    let book = CCAssetBook.Get(game);
    if IsDefined(book) && book.State() == CCContractNone() {
      book.SetNextAt(CCGameSeconds(game));
    }
  }

  private func MaybeOffer(game: GameInstance, book: ref<CCAssetBook>, now: Float) -> Void {
    let c = this.core;
    let s = CCS(game);
    // A job handed to the crew holds the next offer until Cyberbane says how it went, or for half a day past its hours
    // if that word never comes (a load in between).
    if book.CrewClient() >= 0 && now > book.NextAt() + CCConfig.CrewJobHours() * 3600.0 * 2.0 {
      book.SetCrewClient(-1);
    }
    let job = CCEventBook.Get(game);
    // Never over a city job, and within Corpo's one unasked-for offer an hour (expansions.md 5.3).
    if !s.asset || !c.VKnown(game) || c.l3.ClockHeld(game) || book.Burned(now) || book.CrewClient() >= 0
       || Equals(CyberbaneAPI.CurrentDistrict(game), n"Badlands") || !IsNameValid(CyberbaneAPI.CurrentDistrict(game))
       || !c.MayOffer(game) || (IsDefined(job) && job.Kind() != CCJobNone()) {
      return;
    }
    if book.NextAt() <= 0.0 {
      book.SetNextAt(now + CCConfig.ContractFirstDelay());
      return;
    }
    if now < book.NextAt() {
      return;
    }
    if RandF() >= CCConfig.ContractChance() {
      book.SetNextAt(now + CCConfig.ContractLookGap());
      return;
    }
    let clients: array<Int32>;
    let i = 0;
    while i < CCCorpCount() {
      if CCCorpHasPeople(i) && c.WillWork(game, i) {
        ArrayPush(clients, i);
      }
      i += 1;
    }
    if ArraySize(clients) == 0 {
      book.SetNextAt(now + CCConfig.ContractLookGap());
      return;
    }
    let client = clients[RandRange(0, ArraySize(clients))];
    let targets: array<Int32>;
    let rivals = CCCorpRivals(client);
    for r in rivals {
      if CCCorpHasPeople(r) && c.CorpOn(game, r) && !c.Inside(r) {
        ArrayPush(targets, r);
      }
    }
    if ArraySize(targets) == 0 {
      book.SetNextAt(now + CCConfig.ContractLookGap());
      return;
    }
    let target = targets[RandRange(0, ArraySize(targets))];
    let kind = this.PickKind(book.Trust(), target);
    let positions: array<Vector4>;
    let names: array<String>;
    let n = Min(CyberbaneAPI.FindPlaces(game, n"", CCConfig.ContractPlaceMin(), CCConfig.ContractPlaceMax(), positions, names),
                Min(ArraySize(positions), ArraySize(names)));
    if n <= 0 && kind != CCContractProxy() {
      book.SetNextAt(now + CCConfig.ContractLookGap());
      return;
    }
    let at = new Vector4(0.0, 0.0, 0.0, 1.0);
    let name = "";
    if n > 0 {
      let k = RandRange(0, n);
      let ground: Vector4;
      at = c.l3.OnStreet(game, positions[k], ground) ? ground : positions[k];
      name = names[k];
    }
    let lead = RandRangeF(CCConfig.ContractLeadMin(), CCConfig.ContractLeadMax());
    let from = now + lead;
    let until = from + CCConfig.ContractWindow();
    let arrive = from + RandRangeF(0.0, CCConfig.ContractWindow() - CCConfig.ContractLastHour());
    let pay = CCContractPay(kind);
    if this.m_ground && Equals(c.l3.DistrictAt(game, at), n"CityCenter") {
      pay = RoundF(Cast<Float>(pay) * CCConfig.CityCenterPay());
    }
    let forbid = 0;
    if kind == CCContractQuiet() {
      let pick = RandRange(0, 3);
      forbid = pick == 0 ? 8 : (pick == 1 ? 32 : 16);
    }
    book.Begin(kind, client, target, forbid, at, now, from, until, arrive, pay);
    if kind == CCContractLift() {
      let cars: array<Vector4>;
      let carNames: array<String>;
      let m = Min(CyberbaneAPI.FindPlaces(game, n"", CCConfig.LiftCarMin(), CCConfig.LiftCarMax(), cars, carNames), ArraySize(cars));
      let j = 0;
      while j < m && Vector4.Distance(cars[j], at) < CCConfig.LiftCarMin() {
        j += 1;
      }
      if j >= m {
        book.End();
        book.SetNextAt(now + CCConfig.ContractLookGap());
        return;
      }
      book.SetCar(cars[j]);
    }
    this.Pitch(game, book, name);
    c.Offered(game);
    c.hub.Refresh(game);
    CCLog.Info(s"Bianca offered a contract: kind \(kind) for \(NameToString(CCCorpFaction(client))) on \(NameToString(CCCorpFaction(target))).");
  }

  // Clean Assets get the full range; below the trust mark, only the dirty work.
  private func PickKind(trust: Int32, target: Int32) -> Int32 {
    let kinds: array<Int32>;
    ArrayPush(kinds, CCContractMessage());
    ArrayPush(kinds, CCContractAccident());
    ArrayPush(kinds, CCContractSweep());
    ArrayPush(kinds, CCContractProxy());
    if trust >= CCConfig.TrustDirtyBelow() {
      ArrayPush(kinds, CCContractQuiet());
      ArrayPush(kinds, CCContractQuiet());
      if CCLiftable(target) {
        ArrayPush(kinds, CCContractLift());
      }
    }
    return kinds[RandRange(0, ArraySize(kinds))];
  }

  private func IntelPrice(trust: Int32) -> Int32 {
    return trust >= CCConfig.TrustHigh() ? CCConfig.IntelPrice() / 2 : CCConfig.IntelPrice();
  }

  private func CrewCanGo(game: GameInstance) -> Bool {
    let c = this.core;
    if !c.l3.CrewOn() {
      return false;
    }
    let ids = c.l3.CrewIds(game);
    for id in ids {
      if c.l3.CrewFree(game, id) {
        return true;
      }
    }
    return false;
  }

  // Bianca's pitch, then the client's own line asks.
  private func Pitch(game: GameInstance, book: ref<CCAssetBook>, placeName: String) -> Void {
    let c = this.core;
    let client = book.Client();
    let terms = book.Kind() == CCContractQuiet() ? CCT(CCForbidKey(book.Forbid())) : "";
    c.l3.FromHandler(game, CCTf(CCContractPitchKey(book.Kind()),
      [CCCorpName(client), CCCorpName(book.Target()), placeName, CyberbaneAPI.ClockWord(book.From()),
       CyberbaneAPI.ClockWord(book.Until()), CCMoney(book.Pay()), terms]));
    let labels: array<String>;
    this.OfferActs(game, book, labels, this.m_offerActs);
    if c.CanAsk() {
      // Only the first answer costs, and only when it is the intel: a Proxy's first answer is plain "take it".
      let price = ArraySize(this.m_offerActs) > 0 && this.m_offerActs[0] == CCActContractIntel() ? this.IntelPrice(book.Trust()) : 0;
      c.Ask(game, client, CCAskContract(), CCDeskLine(CCDeskExecutive(), CCTf(n"CyberbaneCorpo-Contract-Ask", [CCCorpName(client)])),
            labels, price, CCTokenContract() + client);
    }
  }

  private func OfferActs(game: GameInstance, book: ref<CCAssetBook>, out labels: array<String>, out acts: array<Int32>) -> Void {
    ArrayClear(labels);
    ArrayClear(acts);
    if book.Kind() != CCContractProxy() {
      ArrayPush(labels, CCTf(n"CyberbaneCorpo-Contract-TakeIntel", [CCMoney(this.IntelPrice(book.Trust()))]));
      ArrayPush(acts, CCActContractIntel());
    }
    ArrayPush(labels, CCT(n"CyberbaneCorpo-Contract-Take"));
    ArrayPush(acts, CCActContract());
    if book.Kind() != CCContractProxy() && this.CrewCanGo(game) {
      ArrayPush(labels, CCT(n"CyberbaneCorpo-Contract-Crew"));
      ArrayPush(acts, CCActContractCrew());
    }
    ArrayPush(labels, CCT(n"CyberbaneCorpo-Contract-Pass"));
    ArrayPush(acts, CCActContractPass());
  }

  // ---- Answers: the phone, or a button on Partner Net or the Hub ------------------------------------------------

  // The client's question answered. A priced answer V couldn't pay leaves the question open.
  public func Answered(game: GameInstance, corp: Int32, choice: Int32, paid: Bool) -> Void {
    let book = CCAssetBook.Get(game);
    if !IsDefined(book) || book.State() != CCContractOffered() || book.Client() != corp
       || choice < 0 || choice >= ArraySize(this.m_offerActs) {
      return;
    }
    let act = this.m_offerActs[choice];
    if act == CCActContractIntel() && !paid {
      return;
    }
    this.Do(game, book, act, true);
  }

  // A button: the phone's question is taken back first, so its price can't be taken too.
  public func Act(game: GameInstance, corp: Int32, act: Int32) -> Void {
    let c = this.core;
    let book = CCAssetBook.Get(game);
    if !IsDefined(book) {
      return;
    }
    if act == CCActForget() {
      if book.BurnCorp() == corp {
        c.Withdraw(game, corp, CCAskBurn());
        this.Forget(game, book, false);
      }
      return;
    }
    if act == CCActCounter() {
      if book.PoachCorp() == corp && book.PoachMember() > 0 {
        this.Counter(game, book);
      }
      return;
    }
    if book.State() != CCContractOffered() || book.Client() != corp {
      return;
    }
    c.Withdraw(game, corp, CCAskContract());
    c.DoneAsking(corp, CCAskContract());
    this.Do(game, book, act, false);
  }

  private func Do(game: GameInstance, book: ref<CCAssetBook>, act: Int32, paid: Bool) -> Void {
    let c = this.core;
    if act == CCActContractIntel() {
      if !paid && !c.l3.ChargeV(game, this.IntelPrice(book.Trust())) {
        c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Contract-CantPay", [CCMoney(this.IntelPrice(book.Trust()))]));
        return;
      }
      this.Accept(game, book, true);
    }
    if act == CCActContract() {
      this.Accept(game, book, false);
    }
    if act == CCActContractCrew() {
      this.ToCrew(game, book);
    }
    if act == CCActContractPass() {
      c.l3.FromHandler(game, CCT(n"CyberbaneCorpo-Contract-Passed"));
      this.Finish(game, book, false);
    }
    c.hub.Refresh(game);
  }

  // The buttons a corporation's portal shows for the Asset: its contract on offer, being burned by it, its offer for one
  // of V's people.
  public func Acts(game: GameInstance, corp: Int32, out labels: array<String>, out acts: array<Int32>) -> Void {
    let c = this.core;
    let book = CCAssetBook.Get(game);
    ArrayClear(labels);
    ArrayClear(acts);
    if !c.l3.Level6() || !IsDefined(book) {
      return;
    }
    if book.State() == CCContractOffered() && book.Client() == corp {
      this.OfferActs(game, book, labels, acts);
    }
    if book.Burned(CCGameSeconds(game)) && book.BurnCorp() == corp {
      ArrayPush(labels, CCTf(n"CyberbaneCorpo-Burn-ForgetButton", [CCMoney(this.ForgetPrice(book))]));
      ArrayPush(acts, CCActForget());
    }
    if book.PoachMember() > 0 && book.PoachCorp() == corp {
      ArrayPush(labels, CCTf(n"CyberbaneCorpo-Poach-CounterButton", [c.l3.CrewName(game, book.PoachMember()), CCMoney(CCConfig.CounterPrice())]));
      ArrayPush(acts, CCActCounter());
    }
  }

  private func Accept(game: GameInstance, book: ref<CCAssetBook>, intel: Bool) -> Void {
    let c = this.core;
    let client = book.Client();
    if book.Kind() == CCContractProxy() {
      let given = c.l3.OfferCorpWork(game, CCCorpFaction(client));
      c.l3.FromHandler(game, CCT(given ? n"CyberbaneCorpo-Contract-ProxyOn" : n"CyberbaneCorpo-Contract-ProxyNone"));
      this.Finish(game, book, false);
      return;
    }
    book.SetState(CCContractOn());
    if intel {
      book.SetIntel();
    }
    // The contract's hours were set when it was offered, and the offer stays open for a while (ContractAnswerWait): taken
    // late, its start, and with the package the hour the target arrives, could be the very minute V said yes, or already
    // gone. They move later so V always has the lead a fresh offer gives to get there.
    let late = CCGameSeconds(game) + CCConfig.ContractLeadMin() - book.From();
    if late > 0.0 {
      book.PushBack(late);
      CCLog.Info(s"Contract \(book.Serial()) taken late: its hours moved \(RoundF(late / 60.0)) game minutes later.");
    }
    this.ReleaseWorld(game);
    this.Pins(game, book);
    c.l3.FromHandler(game, intel ? CCTf(n"CyberbaneCorpo-Contract-OnIntel", [CyberbaneAPI.ClockWord(book.Arrive())])
                                 : CCTf(n"CyberbaneCorpo-Contract-OnBlind", [CyberbaneAPI.ClockWord(book.From()), CyberbaneAPI.ClockWord(book.Until())]));
    if book.Kind() == CCContractMessage() && RandF() < CCConfig.OtherAssetChance() {
      this.SendOtherAsset(game, book);
    }
    CCLog.Info(s"V took contract \(book.Serial()) (kind \(book.Kind()), intel \(intel)).");
  }

  // Clients hedge: the corporation that is neither the client nor the target sends its own Asset after V.
  private func SendOtherAsset(game: GameInstance, book: ref<CCAssetBook>) -> Void {
    let c = this.core;
    let i = 0;
    while i < CCCorpCount() {
      if CCCorpHasPeople(i) && i != book.Client() && i != book.Target() && c.CorpOn(game, i) && !c.Inside(i) {
        let id = c.l3.MakeRival(game, CCCorpFaction(i), CCElite(i), CCConfig.OtherAssetRank());
        if id > 0 {
          book.AddAsset(id, i);
          c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Asset-Other", [CCCorpName(i), CyberbaneAPI.RivalName(game, id)]));
        }
        return;
      }
      i += 1;
    }
  }

  private func ToCrew(game: GameInstance, book: ref<CCAssetBook>) -> Void {
    let c = this.core;
    let client = book.Client();
    let member = c.l3.CrewJob(game, CCCorpFaction(client), CCConfig.CrewJobHours(), book.Pay() / 2, CCContractCrewOdds(book.Kind()));
    if member <= 0 {
      c.l3.FromHandler(game, CCT(n"CyberbaneCorpo-Crew-None"));
      return;
    }
    book.SetCrewClient(client);
    c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Crew-Sent", [c.l3.CrewName(game, member)]));
    this.Finish(game, book, false);
  }

  // ---- A contract under way -------------------------------------------------------------------------------------

  // The place, and the car once a lifted target is walking. A pin Cyberbane turned down (map markers off) is asked for
  // again next tick: it used to count as made, so the contract stayed off the map until a reload.
  private func Pins(game: GameInstance, book: ref<CCAssetBook>) -> Void {
    let c = this.core;
    if this.m_pin <= 0 {
      this.m_pin = c.l3.PinWith(game, n"CyberbaneCorpo-Pin-Contract", CCContractLineKey(book.Kind()), book.Place(), 0.0);   // it goes with the contract
    }
    let car = this.m_walking && book.HasCar();
    if car && this.m_carPin <= 0 {
      this.m_carPin = c.l3.PinWith(game, n"CyberbaneCorpo-Pin-LiftCar", n"CyberbaneCorpo-Pin-LiftCarLine", book.Car(), 0.0);   // as long as the walk takes (ReleaseWorld)
    }
    this.m_pinned = this.m_pin > 0 && (!car || this.m_carPin > 0);
  }

  private func Run(game: GameInstance, book: ref<CCAssetBook>, now: Float) -> Void {
    let c = this.core;
    if !this.m_pinned {
      this.Pins(game, book);
    }
    if !this.m_placed {
      this.Await(game, book, now);
      return;
    }
    this.m_placedAge += 1;
    if book.Kind() == CCContractSweep() {
      this.WatchSweep(game, book, now);
    } else {
      this.WatchTarget(game, book, now);
    }
  }

  // Nobody there yet. V at the place is told so, and on a blind contract they come once V has waited a while: the hour is
  // anywhere in the window, and V stood at the pin for most of it with nothing to say why (1.0.12). V there when the
  // hours run out is not turned away either: skipping the time to the hour could skip the whole window.
  private func Await(game: GameInstance, book: ref<CCAssetBook>, now: Float) -> Void {
    let c = this.core;
    let here = this.VHere(game, book);
    if this.Overdue(book, now, here) {
      if here && this.m_placeTries > 0 {
        this.Close(game, book, 0, 0, n"CyberbaneCorpo-Contract-Gone");   // V was there and they could not be: nobody's fault
      } else {
        this.Close(game, book, CCLedgerFailed(), 0, n"CyberbaneCorpo-Contract-Lapsed");
      }
      return;
    }
    if !here || c.l3.ClockHeld(game) {
      return;
    }
    if now < book.Arrive() {
      this.m_hereTicks += 1;
      if !this.m_toldEarly && this.m_hereTicks >= CCConfig.ContractEarlyTicks() {
        this.m_toldEarly = true;
        c.l3.FromHandler(game, book.Intel() ? CCTf(n"CyberbaneCorpo-Contract-EarlyIntel", [CyberbaneAPI.ClockWord(book.Arrive())])
                                            : CCT(n"CyberbaneCorpo-Contract-EarlyBlind"));
        // With the hour known V waits for it: Cyberbane's Skip Time is offered to it, while V stays at the place.
        if book.Intel() {
          c.l3.OfferSkipTime(game, n"Corpo/Contract", book.Arrive(), CCT(n"CyberbaneCorpo-Contract-SkipWhy"), book.Place(),
                             CCConfig.ContractPlaceDistance());
        }
      }
      if !book.Intel() && this.m_hereTicks >= CCConfig.ContractHereTicks() {
        book.SetArrive(now);
        CCLog.Info(s"V waited at contract \(book.Serial())'s place, so its target comes now.");
      }
      return;
    }
    this.m_placeTries += 1;
    if this.m_placeTries == CCConfig.ContractStallTicks() {
      c.l3.FromHandler(game, CCT(n"CyberbaneCorpo-Contract-Stalled"));
    }
    if this.m_placeTries % CCConfig.ContractPlaceEveryTicks() == 1 {
      this.Place(game, book);
      if this.m_placed {
        // However late V came, there is time to do it the way the client asked.
        book.HoldOpen(MaxF(book.Until(), now + CCConfig.ContractStaySeconds()));
      }
    }
  }

  private func VHere(game: GameInstance, book: ref<CCAssetBook>) -> Bool {
    return Vector4.Distance(CCVPos(game), book.Place()) <= CCConfig.ContractPlaceDistance();
  }

  // The contract's hours are out at `now`. With V at the place they are held open a little longer, a few times at most.
  private func Overdue(book: ref<CCAssetBook>, now: Float, here: Bool) -> Bool {
    if now <= book.Until() {
      return false;
    }
    if here && this.m_lateWaits < CCConfig.ContractLateWaits() {
      this.m_lateWaits += 1;
      book.HoldOpen(now + CCConfig.ContractStaySeconds());
      return false;
    }
    return true;
  }

  private func Place(game: GameInstance, book: ref<CCAssetBook>) -> Void {
    let c = this.core;
    let target = book.Target();
    if book.Kind() == CCContractSweep() {
      this.m_post = c.l3.Post(game, CCCorpFaction(target), book.Place(), CCConfig.SweepPeople(), CCSecurity(target));
      this.m_placed = this.m_post > 0;
      return;
    }
    let spec = new CBSpawnSpec();
    spec.faction = CCCorpFaction(target);
    let records: array<TweakDBID>;
    ArrayPush(records, CCTargetRecord(target, book.Kind()));
    spec.records = records;
    spec.count = 1;
    spec.place = CBApiPlaceAt();
    spec.at = book.Place();
    spec.onVsSide = false;
    spec.grade = CBApiGradeApex();
    this.m_target = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_target <= 0 {
      CCLog.Info(s"The contract's target could not be placed yet: \(CyberbaneAPI.GroupWhyNot(game, 0)).");
      return;
    }
    let guards = new CBSpawnSpec();
    guards.faction = CCCorpFaction(target);
    guards.records = CCBodyguards(target);
    guards.count = book.Kind() == CCContractMessage() ? CCConfig.ContractGuards() + 1 : CCConfig.ContractGuards();
    guards.place = CBApiPlaceAt();
    let at = book.Place();
    guards.at = new Vector4(at.X + 4.0, at.Y + 3.0, at.Z, 1.0);
    guards.onVsSide = false;
    guards.grade = CBApiGradeCrew();
    this.m_guards = CyberbaneAPI.RequestGroup(game, guards);
    this.m_placed = true;
    this.m_placedAge = 0;
    CCLog.Info(s"Contract \(book.Serial())'s target is in place (group \(this.m_target)).");
  }

  private func WatchTarget(game: GameInstance, book: ref<CCAssetBook>, now: Float) -> Void {
    let c = this.core;
    if this.m_walking {
      this.WatchLift(game, book);
      return;
    }
    if !this.m_bodyKnown {
      let bodies: array<EntityID>;
      CyberbaneAPI.GroupBodies(game, this.m_target, bodies);
      if ArraySize(bodies) > 0 {
        this.m_body = bodies[0];
        this.m_bodyKnown = true;
      }
    }
    // Asked until it takes: Cyberbane reads nobody in their first moments in the world, and asked once, then, the target
    // never got a name and looked like any of the guards.
    if this.m_bodyKnown && !this.m_marked {
      this.m_marked = c.l3.OnBar(game, this.m_body, n"CyberbaneCorpo-Contract-Target");
    }
    let alive = CyberbaneAPI.GroupAlive(game, this.m_target);
    if alive > 0 {
      this.m_seen = true;
    }
    let dist = Vector4.Distance(CCVPos(game), book.Place());
    if dist <= CCConfig.ContractEngageDistance() {
      this.m_engaged = true;
    }
    if this.m_seen && alive == 0 {
      this.Downed(game, book);
      return;
    }
    if !this.m_seen && this.m_placedAge >= CCConfig.ContractSeenTicks() {
      // Cyberbane could not put them down in the world after all: asked again while the window lasts.
      CyberbaneAPI.ReleaseGroup(game, this.m_target);
      if this.m_guards > 0 { CyberbaneAPI.ReleaseGroup(game, this.m_guards); }
      this.m_target = 0;
      this.m_guards = 0;
      this.m_placed = false;
      return;
    }
    this.m_away = this.m_engaged && dist > CCConfig.ContractEscapeDistance() ? this.m_away + 1 : 0;
    if this.m_away >= CCConfig.ContractEscapeTicks() || this.Overdue(book, now - CCConfig.ContractGrace(), this.VHere(game, book)) {
      if this.m_engaged {
        this.Escaped(game, book);
      } else {
        this.Close(game, book, CCLedgerFailed(), 0, n"CyberbaneCorpo-Contract-Lapsed");
      }
    }
  }

  // The target is down: what the kill report says, against the client's terms.
  private func Downed(game: GameInstance, book: ref<CCAssetBook>) -> Void {
    let c = this.core;
    let witnessed = false;
    let stealth = false;
    let lethal = true;
    let method = 0;
    if !this.m_bodyKnown || !c.l3.KillReport(game, this.m_body, witnessed, stealth, lethal, method) {
      // Not V's doing: somebody else got there first, and the client pays nobody.
      this.Close(game, book, 0, 0, n"CyberbaneCorpo-Contract-Beaten");
      return;
    }
    let kind = book.Kind();
    let target = book.Target();
    let full = book.Pay();
    if kind == CCContractLift() {
      if lethal {
        this.Heat(game, book, target, false);
        this.Close(game, book, CCLedgerMessy(), 0, n"CyberbaneCorpo-Contract-LiftDead");
        return;
      }
      // V brings them to the car, carried or on their feet (WatchLift), with time to get there however late it is.
      this.m_walking = true;
      book.HoldOpen(MaxF(book.Until(), CCGameSeconds(game) + CCConfig.ContractStaySeconds()));
      this.Pins(game, book);
      c.l3.FromHandler(game, CCT(n"CyberbaneCorpo-Contract-LiftWalk"));
      return;
    }
    let clean = false;
    let pay = full / 2;
    if kind == CCContractQuiet() {
      clean = !witnessed && (method & book.Forbid()) == 0;
    }
    if kind == CCContractAccident() {
      let allowed = 2 | 4 | 32;
      let banned = 1 | 8 | 16;
      clean = !witnessed && (method & allowed) != 0 && (method & banned) == 0;
      if clean {
        pay = full + CCConfig.AccidentBonus();
      }
    }
    if kind == CCContractMessage() {
      clean = witnessed;
      if clean {
        c.l3.Headline(game, n"CyberbaneCorpo-Headline-Message", CCCorpFaction(target));
        let rivals = CCCorpRivals(book.Client());
        for r in rivals {
          CyberbaneAPI.AdjustStanding(game, CCCorpFaction(r), -CCConfig.MessageRivalCool(), n"CyberbaneCorpo-History-Message");
        }
        if RandF() < CCConfig.AvengerChance() {
          let id = c.l3.MakeRival(game, CCCorpFaction(target), CCElite(target), 2);
          if id > 0 {
            c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Asset-Avenger", [CCCorpName(target), CyberbaneAPI.RivalName(game, id)]));
          }
        }
      }
    }
    if clean && kind != CCContractAccident() {
      pay = full;
    }
    this.Heat(game, book, target, kind == CCContractMessage() && witnessed);
    this.Close(game, book, clean ? CCLedgerClean() : CCLedgerMessy(), pay,
               clean ? n"CyberbaneCorpo-Contract-PaidClean" : n"CyberbaneCorpo-Contract-PaidMessy");
  }

  // A Lift brought to the car: carried there, or walking with V. They come round once V has walked on without them: the one
  // on the ground goes first and only then does the one who follows V come, so V never sees two of them. Lost when somebody
  // who was walking with V is gone, when nobody can bring them round, or when the time is out.
  private func WatchLift(game: GameInstance, book: ref<CCAssetBook>) -> Void {
    let c = this.core;
    let walking = c.l3.EscortActive(game, this.m_escort);
    let at: Vector4;
    let state = c.l3.BodyState(game, this.m_body, at);
    if state == 3 && !walking {
      this.Heat(game, book, book.Target(), false);
      this.Close(game, book, CCLedgerMessy(), 0, n"CyberbaneCorpo-Contract-LiftDead");
      return;
    }
    let carried = (state == 1 || state == 2) && Vector4.Distance(at, CCVPos(game)) <= CCConfig.LiftCarryReach();
    if !walking && !carried {
      this.m_liftWait += 1;
      let walked = this.m_liftWalked >= CCConfig.LiftWalkedTicks();
      let due = this.m_liftWait % CCConfig.LiftAskEveryTicks() == 3;
      if CCGameSeconds(game) > book.Until() + CCConfig.ContractGrace()
         || (walked && this.m_liftWait >= CCConfig.ContractEscapeTicks())
         || (due && this.m_liftTries >= CCConfig.LiftTries()) {
        this.Close(game, book, CCLedgerFailed(), 0, n"CyberbaneCorpo-Contract-LiftLost");
        return;
      }
      // Not while V is near them, nor when nobody can come this moment (the police on V, no room): asked again.
      if !walked && due && c.l3.LetBodyGo(game, this.m_body) {
        this.m_escort = c.l3.Escort(game, CCTargetRecord(book.Target(), CCContractLift()), false);
        if this.m_escort > 0 {
          this.m_liftTries += 1;
        }
      }
      return;
    }
    this.m_liftWait = 0;
    if walking {
      this.m_liftWalked += 1;
    }
    if book.HasCar() && Vector4.Distance(CCVPos(game), book.Car()) <= CCConfig.LiftReach() {
      c.l3.ReleaseEscort(game, this.m_escort);
      this.m_escort = 0;
      this.Close(game, book, CCLedgerClean(), book.Pay(), n"CyberbaneCorpo-Contract-LiftDone");
    }
  }

  private func WatchSweep(game: GameInstance, book: ref<CCAssetBook>, now: Float) -> Void {
    let alive = CyberbaneAPI.GroupAlive(game, this.m_post);
    if alive > 0 {
      this.m_seen = true;
    }
    if !this.m_seen && this.m_placedAge >= CCConfig.ContractSeenTicks() {
      this.core.l3.ReleasePost(game, this.m_post);
      this.m_post = 0;
      this.m_placed = false;
      return;
    }
    // As many as were put there: Cyberbane may have had room for fewer.
    let bodies: array<EntityID>;
    this.m_sweep = Max(this.m_sweep, CyberbaneAPI.GroupBodies(game, this.m_post, bodies));
    let people = this.m_sweep > 0 ? Min(this.m_sweep, CCConfig.SweepPeople()) : CCConfig.SweepPeople();
    let away = Vector4.Distance(CCVPos(game), book.Place()) > CCConfig.ContractEscapeDistance();
    this.m_away = this.m_seen && away ? this.m_away + 1 : 0;
    let over = this.m_away >= CCConfig.ContractEscapeTicks() || this.Overdue(book, now - CCConfig.ContractGrace(), this.VHere(game, book));
    if this.m_seen && (alive == 0 || over) {
      let down = Clamp(people - alive, 0, people);
      if down > 0 {
        this.Heat(game, book, book.Target(), false);
      }
      let outcome = alive == 0 ? CCLedgerClean() : (down > 0 ? CCLedgerMessy() : CCLedgerFailed());
      this.Close(game, book, outcome, down * CCConfig.SweepPerHead(), down > 0 ? n"CyberbaneCorpo-Contract-SweepPaid" : n"CyberbaneCorpo-Contract-Lapsed");
      return;
    }
    if !this.m_seen && over {
      this.Close(game, book, CCLedgerFailed(), 0, n"CyberbaneCorpo-Contract-Lapsed");
    }
  }

  // Got away: one of Cyberbane's Rivals now, and the contract stays open on them at half the fee.
  private func Escaped(game: GameInstance, book: ref<CCAssetBook>) -> Void {
    let c = this.core;
    let id = c.l3.MakeRival(game, CCCorpFaction(book.Target()), CCTargetRecord(book.Target(), book.Kind()), 2);
    if id > 0 {
      book.AddOpen(id, book.Client(), book.Pay() / 2);
      c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Contract-Escaped", [CyberbaneAPI.RivalName(game, id), CCMoney(book.Pay() / 2)]));
    }
    this.Close(game, book, CCLedgerFailed(), 0, id > 0 ? n"" : n"CyberbaneCorpo-Contract-Gone");
  }

  // What a kill costs V with the target's corporation: the file, standing, and a few days of heat. A seen Message counts
  // double: it was meant to be loud.
  private func Heat(game: GameInstance, book: ref<CCAssetBook>, corp: Int32, loud: Bool) -> Void {
    let c = this.core;
    let mult = loud ? 2.0 : 1.0;
    let faction = CCCorpFaction(corp);
    c.ledger.Change(game, corp, CCConfig.HeatLiability() * mult, CCIncidentContract(), 1, CyberbaneAPI.CurrentDistrict(game), true);
    CyberbaneAPI.AdjustStanding(game, faction, -CCConfig.HeatStanding() * mult, n"CyberbaneCorpo-History-Contract");
    let old = book.HeatLayer(corp);
    if old > 0 {
      c.l3.RemoveLayer(game, old);
    }
    let until = CCGameSeconds(game) + CCConfig.HeatDays() * CCConfig.SecondsPerDay();
    book.SetHeat(corp, c.l3.AddLayer(game, faction, -CCConfig.HeatLayer() * mult, until, n"CyberbaneCorpo-Layer-Heat"), until);
  }

  // However a contract ends: pay, the ledger and Bianca's trust, her word, and the next one's wait.
  private func Close(game: GameInstance, book: ref<CCAssetBook>, outcome: Int32, pay: Int32, key: CName) -> Void {
    let c = this.core;
    let client = book.Client();
    let paid = pay > 0 ? c.l3.PayV(game, pay) : 0;
    if outcome != 0 {
      book.Record(outcome, client);
      let delta = outcome == CCLedgerClean() ? CCConfig.TrustClean() : (outcome == CCLedgerMessy() ? -CCConfig.TrustMessy() : -CCConfig.TrustFailed());
      book.AddTrust(delta);
    }
    if IsNameValid(key) {
      c.l3.FromHandler(game, CCTf(key, [CCMoney(paid), CCCorpName(client)]));
    }
    CCLog.Info(s"Contract \(book.Serial()) ended: outcome \(outcome), paid \(paid).");
    this.Titles(game, book);
    if outcome == CCLedgerMessy() {
      this.CheckBurn(game, book, client);
    }
    this.Finish(game, book, true);
  }

  private func Finish(game: GameInstance, book: ref<CCAssetBook>, ran: Bool) -> Void {
    let c = this.core;
    this.ReleaseWorld(game);
    ArrayClear(this.m_offerActs);
    book.End();
    let gap = ran ? CCConfig.ContractGap() : CCConfig.ContractLookGap();
    book.SetNextAt(CCGameSeconds(game) + gap / MaxF(CCS(game).eventsOften, 0.25));
    c.hub.Refresh(game);
  }

  // ---- Titles (corpo.md 23.6) -----------------------------------------------------------------------------------

  private func Titles(game: GameInstance, book: ref<CCAssetBook>) -> Void {
    let c = this.core;
    if book.CleanRun() >= CCConfig.CleanForTitle() {
      c.l3.UnlockTitle(game, CCTitleId(CCTitleQuiet()));
    }
    if book.Messy() >= CCConfig.MessyForTitle() {
      c.l3.UnlockTitle(game, CCTitleId(CCTitleWetWork()));
    }
    let all = true;
    let i = 0;
    while i < CCCorpCount() {
      if book.ByClient(i) >= CCConfig.ClientForTitle() {
        c.l3.UnlockTitle(game, CCTitleId(CCTitleCompanyMan()));
      }
      if CCCorpHasPeople(i) && !book.WorkedFor(i) {
        all = false;
      }
      i += 1;
    }
    if all {
      c.l3.UnlockTitle(game, CCTitleId(CCTitleFreelance()));
    }
    if book.AssetsKilled() > 0 {
      c.l3.UnlockTitle(game, CCTitleId(CCTitleOtherAsset()));
    }
  }

  // ---- The burn notice (corpo.md 23.11) -------------------------------------------------------------------------

  // Four messy contracts in the last five.
  private func CheckBurn(game: GameInstance, book: ref<CCAssetBook>, client: Int32) -> Void {
    let outcomes = book.Outcomes();
    let n = ArraySize(outcomes);
    let messy = 0;
    let i = Max(n - 5, 0);
    while i < n {
      if outcomes[i] == CCLedgerMessy() {
        messy += 1;
      }
      i += 1;
    }
    if messy >= 4 {
      this.Burn(game, book, client);
    }
  }

  // Killing the client's own people while its contract is on burns V on the spot.
  public func NoteKill(game: GameInstance, faction: CName) -> Void {
    let book = CCAssetBook.Get(game);
    if IsDefined(book) && book.State() == CCContractOn() && CCCorpIndex(faction) == book.Client() {
      this.Burn(game, book, book.Client());
    }
  }

  private func Burn(game: GameInstance, book: ref<CCAssetBook>, corp: Int32) -> Void {
    let c = this.core;
    let now = CCGameSeconds(game);
    if corp < 0 || book.Burned(now) || c.Inside(corp) {
      return;
    }
    let asset = c.l3.MakeRival(game, CCCorpFaction(corp), CCElite(corp), CCConfig.OtherAssetRank());
    if book.State() != 0 {
      c.Withdraw(game, book.Client(), CCAskContract());
      this.ReleaseWorld(game);
      book.End();
    }
    book.Burn(corp, now + CCConfig.BurnDays() * CCConfig.SecondsPerDay(), asset);
    if asset > 0 {
      book.AddAsset(asset, corp);
    }
    c.l3.RelayFrom(game, CCCorpFaction(corp), CCTf(n"CyberbaneCorpo-Burn-Notice", [CCCorpName(corp)]));
    c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Burn-Bianca", [CCCorpName(corp)]));
    let options: array<String>;
    ArrayPush(options, CCTf(n"CyberbaneCorpo-Burn-Pay", [CCMoney(this.ForgetPrice(book))]));
    ArrayPush(options, CCT(n"CyberbaneCorpo-Burn-Refuse"));
    if c.CanAsk() {
      c.Ask(game, corp, CCAskBurn(), CCDeskLine(CCDeskExecutive(), CCT(n"CyberbaneCorpo-Burn-Ask")), options, this.ForgetPrice(book),
            CCTokenBurn() + corp);
    }
    c.hub.Refresh(game);
    CCLog.Info(s"\(NameToString(CCCorpFaction(corp))) burned V.");
  }

  // The price of being forgotten, which Bianca talks down with trust.
  public func ForgetPrice(book: ref<CCAssetBook>) -> Int32 {
    let scale = ClampF(1.5 - Cast<Float>(book.Trust()) / 100.0, 0.5, 1.5);
    return RoundF(Cast<Float>(CCConfig.BurnForget()) * scale / 500.0) * 500;
  }

  // What the burning corporation wants on V's head while the burn lasts (Response.Legal posts it).
  public func BurnBounty(game: GameInstance, corp: Int32) -> Int32 {
    let book = CCAssetBook.Get(game);
    return IsDefined(book) && book.Burned(CCGameSeconds(game)) && book.BurnCorp() == corp ? CCConfig.BurnBounty() : 0;
  }

  public func BurnAnswered(game: GameInstance, corp: Int32, choice: Int32, paid: Bool) -> Void {
    let book = CCAssetBook.Get(game);
    if !IsDefined(book) || choice != 0 || !paid {
      return;
    }
    if book.BurnCorp() == corp && book.Burned(CCGameSeconds(game)) {
      this.Forget(game, book, true);
    } else {
      CCPay(game, this.ForgetPrice(book));   // the burn was over before the answer came
    }
  }

  private func Forget(game: GameInstance, book: ref<CCAssetBook>, paid: Bool) -> Void {
    let c = this.core;
    let corp = book.BurnCorp();
    if corp < 0 || !book.Burned(CCGameSeconds(game)) {
      return;
    }
    if !paid && !c.l3.ChargeV(game, this.ForgetPrice(book)) {
      c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Contract-CantPay", [CCMoney(this.ForgetPrice(book))]));
      return;
    }
    this.EndBurn(game, book, n"CyberbaneCorpo-Burn-Forgotten");
  }

  private func EndBurn(game: GameInstance, book: ref<CCAssetBook>, key: CName) -> Void {
    let c = this.core;
    let corp = book.BurnCorp();
    let asset = book.BurnAsset();
    if asset > 0 {
      let i = book.AssetIndex(asset);
      c.l3.RetireRival(game, asset);
      book.DropAsset(i);
    }
    book.Unburn();
    // Paying to be forgotten is no question any more, and it held back everything else they had to say.
    if corp >= 0 && !c.Withdraw(game, corp, CCAskBurn()) {
      c.DoneAsking(corp, CCAskBurn());
    }
    c.l3.FromHandler(game, CCTf(key, [CCCorpName(corp)]));
    c.hub.Refresh(game);
  }

  private func WatchBurn(game: GameInstance, book: ref<CCAssetBook>, now: Float) -> Void {
    if book.BurnCorp() >= 0 && now >= book.BurnUntil() {
      this.EndBurn(game, book, n"CyberbaneCorpo-Burn-Over");
    }
  }

  // ---- Heat and the crew ----------------------------------------------------------------------------------------

  private func WatchHeat(game: GameInstance, book: ref<CCAssetBook>, now: Float) -> Void {
    let i = 0;
    while i < CCCorpCount() {
      if book.HeatLayer(i) > 0 && now >= book.HeatUntil(i) {
        book.SetHeat(i, 0, 0.0);
      }
      i += 1;
    }
  }

  // A corporation's offer for one of V's best (corpo.md 23.8). With Bianca's trust high, V hears of it a day ahead.
  private func WatchPoach(game: GameInstance, book: ref<CCAssetBook>, now: Float) -> Void {
    let c = this.core;
    if !CCS(game).asset || !c.l3.CrewOn() || !c.VKnown(game) || c.l3.ClockHeld(game) {
      return;
    }
    if book.PoachMember() > 0 {
      if now >= book.PoachAt() {
        this.Headhunt(game, book, book.PoachMember(), book.PoachCorp());
      }
      return;
    }
    if book.NextPoachAt() <= 0.0 {
      book.SetNextPoachAt(now + CCConfig.PoachGap());
      return;
    }
    if now < book.NextPoachAt() {
      return;
    }
    book.SetNextPoachAt(now + CCConfig.PoachGap());
    let member = 0;
    let ids = c.l3.CrewIds(game);
    for id in ids {
      if member == 0 && c.l3.CrewRank(game, id) >= CCConfig.PoachRank() && c.l3.CrewLoyalty(game, id) <= CCConfig.PoachLoyalty()
         && !CCNomadKin(c.l3.CrewFaction(game, id)) {
        member = id;
      }
    }
    let corps: array<Int32>;
    let i = 0;
    while i < CCCorpCount() {
      if CCCorpHasPeople(i) && c.CorpOn(game, i) {
        ArrayPush(corps, i);
      }
      i += 1;
    }
    if member == 0 || ArraySize(corps) == 0 {
      return;
    }
    let corp = corps[RandRange(0, ArraySize(corps))];
    if book.Trust() >= CCConfig.TrustHigh() {
      book.Poach(member, corp, now + CCConfig.SecondsPerDay());
      c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Poach-Warn", [CCCorpName(corp), c.l3.CrewName(game, member), CCMoney(CCConfig.CounterPrice())]));
      c.hub.Refresh(game);
      return;
    }
    this.Headhunt(game, book, member, corp);
  }

  private func Headhunt(game: GameInstance, book: ref<CCAssetBook>, member: Int32, corp: Int32) -> Void {
    let c = this.core;
    let name = c.l3.CrewName(game, member);
    let took = c.l3.Headhunt(game, member, CCCorpFaction(corp), CCConfig.PoachPrice());
    book.Poach(0, 0, 0.0);
    if took == 1 {
      c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Poach-Took", [name, CCCorpName(corp)]));
    }
    if took == 0 {
      c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Poach-Refused", [name, CCCorpName(corp)]));
    }
    c.hub.Refresh(game);
  }

  private func Counter(game: GameInstance, book: ref<CCAssetBook>) -> Void {
    let c = this.core;
    if !c.l3.ChargeV(game, CCConfig.CounterPrice()) {
      c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Contract-CantPay", [CCMoney(CCConfig.CounterPrice())]));
      return;
    }
    let member = book.PoachMember();
    c.l3.CrewLoyaltyBy(game, member, CCConfig.CounterLoyalty());
    c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Poach-Kept", [c.l3.CrewName(game, member)]));
    book.Poach(0, 0, 0.0);
    c.hub.Refresh(game);
  }

  // ---- Cyberbane's word: Rivals, signals --------------------------------------------------------------------------

  // A Rival on the books killed by somebody else: their entries go, and nobody is paid or thanked.
  private func SlainByOthers(game: GameInstance) -> Void {
    let book = CCAssetBook.Get(game);
    if ArraySize(this.m_slain) == 0 || !IsDefined(book) {
      return;
    }
    for id in this.m_slain {
      let open = book.OpenIndex(id);
      if open >= 0 {
        book.DropOpen(open);
      }
      let asset = book.AssetIndex(id);
      if asset >= 0 {
        book.DropAsset(asset);
      }
    }
    ArrayClear(this.m_slain);
  }

  public func NoteRival(game: GameInstance, id: Int32, kind: CName) -> Void {
    let c = this.core;
    let book = CCAssetBook.Get(game);
    if !c.l3.Level6() || !IsDefined(book) || id <= 0 {
      return;
    }
    let open = book.OpenIndex(id);
    let asset = book.AssetIndex(id);
    // Dead, whoever did it. V's kill is told of straight after (SlainByV); what is left on the next tick was somebody else's.
    if Equals(kind, n"Slain") {
      ArrayPush(this.m_slain, id);
      return;
    }
    if Equals(kind, n"SlainByV") {
      if open >= 0 {
        let client = book.OpenClient(open);
        let paid = c.l3.PayV(game, book.OpenPay(open));
        book.Record(CCLedgerClean(), client);
        book.AddTrust(CCConfig.TrustClean() / 2);
        book.DropOpen(open);
        c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Contract-OpenClosed", [CCMoney(paid), CCCorpName(client)]));
        this.Titles(game, book);
      }
      if asset >= 0 {
        let corp = book.AssetCorp(asset);
        book.AddAssetKilled();
        book.DropAsset(asset);
        c.l3.AddLayer(game, CCCorpFaction(corp), -CCConfig.AssetKillLayer(), CCGameSeconds(game) + 3.0 * CCConfig.SecondsPerDay(),
                      n"CyberbaneCorpo-Layer-AssetKilled");
        this.Titles(game, book);
        if id == book.BurnAsset() && book.BurnCorp() >= 0 {
          this.EndBurn(game, book, n"CyberbaneCorpo-Burn-AssetDown");
        } else {
          c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Asset-Down", [CCCorpName(corp)]));
        }
      }
      return;
    }
    if Equals(kind, n"Retired") {
      book.DropOpen(open);
      book.DropAsset(asset);
      return;
    }
    if open >= 0 && Equals(kind, n"Escaped") {
      c.l3.PromoteRival(game, id);
    }
    if open >= 0 && (Equals(kind, n"Escaped") || Equals(kind, n"Climbed")) && CyberbaneAPI.RivalRank(game, id) >= 3 && !c.l3.HoldActive(game, id) {
      this.Hold(game, id);
    }
  }

  // A target Rival at rank 3 takes a black site at one of its corporation's places (corpo.md 23.4, 23.9).
  private func Hold(game: GameInstance, id: Int32) -> Void {
    let c = this.core;
    let corp = CCCorpIndex(CyberbaneAPI.RivalFaction(game, id));
    let positions: array<Vector4>;
    let names: array<String>;
    let n = Min(c.l3.FindPlacesIn(game, CCHoldPlace(Max(corp, 0)), 0.0, 30000.0, positions, names), ArraySize(positions));
    if n <= 0 {
      return;
    }
    if c.l3.HoldPlace(game, id, positions[RandRange(0, n)], n"CyberbaneCorpo-Hold-BlackSite", CCConfig.HoldDays()) {
      c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Asset-Hold", [CyberbaneAPI.RivalName(game, id)]));
    }
  }

  public func FromSignal(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
    let c = this.core;
    let book = CCAssetBook.Get(game);
    if !c.l3.Level6() || !IsDefined(book) {
      return;
    }
    if Equals(name, n"Cyberbane/CrewJobDone") && book.CrewClient() >= 0 && CCCorpIndex(faction) == book.CrewClient() {
      let client = book.CrewClient();
      book.Record(value == 1 ? CCLedgerClean() : CCLedgerFailed(), client);
      book.AddTrust(value == 1 ? CCConfig.TrustClean() / 2 : -CCConfig.TrustFailed() / 2);
      book.SetCrewClient(-1);
      c.l3.FromHandler(game, CCTf(value == 1 ? n"CyberbaneCorpo-Crew-Done" : n"CyberbaneCorpo-Crew-Missed", [CCCorpName(client)]));
      c.hub.Refresh(game);
      return;
    }
    if Equals(name, n"Cyberbane/StrongholdCleared") {
      let corp = CCCorpIndex(faction);
      if corp >= 0 {
        let rivals = CCCorpRivals(corp);
        for r in rivals {
          c.ledger.Change(game, r, -CCConfig.BlackSiteRivalLiability(), CCIncidentWorkDone(), 1, CyberbaneAPI.CurrentDistrict(game), false);
        }
        c.l3.Headline(game, n"CyberbaneCorpo-Headline-BlackSite", faction);
      }
    }
  }

  // ---- Intel (corpo.md 23.10, 9.2): asked inside Cyberbane's own reaction, acted on at the tick ----------------------

  public func Intel(game: GameInstance, faction: CName, person: EntityID) -> Bool {
    let c = this.core;
    let corp = CCCorpIndex(faction);
    let book = CCAssetBook.Get(game);
    let desk = CCDeskBook.Get(game);
    if corp < 0 || !IsDefined(book) || this.m_noteIntel != 0 {
      return false;
    }
    if book.State() == CCContractOn() && !book.Intel() && !this.m_placed && (corp == book.Target() || corp == book.Client()) {
      this.m_noteIntel = 1;
      this.m_noteCorp = corp;
      this.m_notePerson = person;
      return true;
    }
    if IsDefined(desk) && !desk.HasCode(corp) && c.Tier(game, corp) < CCConfig.CodeRotateTier() && c.Posture(game, corp) < 3
       && RandF() < ClampF(CCConfig.SqueezeBase() + CCStreetCred(game) * CCConfig.SqueezePerCred(), 0.0, CCConfig.SqueezeMost()) {
      this.m_noteIntel = 2;
      this.m_noteCorp = corp;
      this.m_notePerson = person;
      return true;
    }
    return false;
  }

  private func ActIntel(game: GameInstance, book: ref<CCAssetBook>) -> Void {
    let c = this.core;
    let note = this.m_noteIntel;
    if note == 0 {
      return;
    }
    this.m_noteIntel = 0;
    if note == 1 && book.State() == CCContractOn() {
      book.SetIntel();
      // An hour already gone is no hour to give: the target is put there whenever V arrives (Run), so that is what is
      // said.
      if book.Arrive() > CCGameSeconds(game) {
        let hour = CyberbaneAPI.ClockWord(book.Arrive());
        c.l3.SayAloud(game, this.m_notePerson, CCTf(n"CyberbaneCorpo-Intel-HourSaid", [hour]));
        c.l3.FromHandler(game, CCTf(n"CyberbaneCorpo-Intel-Hour", [hour]));
      } else {
        c.l3.SayAloud(game, this.m_notePerson, CCT(n"CyberbaneCorpo-Intel-HourPassedSaid"));
        c.l3.FromHandler(game, CCT(n"CyberbaneCorpo-Intel-HourPassed"));
      }
    }
    if note == 2 {
      let desk = CCDeskBook.Get(game);
      if IsDefined(desk) && !desk.HasCode(this.m_noteCorp) {
        desk.SetCode(this.m_noteCorp, true);
        CyberbaneAPI.FileHistory(game, CCCorpFaction(this.m_noteCorp), n"CyberbaneCorpo-History-Squeezed");
        c.l3.SayAloud(game, this.m_notePerson, CCT(n"CyberbaneCorpo-Intel-CodeSaid"));
      }
    }
    c.hub.Refresh(game);
  }

  // ---- What Partner Net and the Hub show ------------------------------------------------------------------------

  public func Lines(game: GameInstance, out lines: array<String>) -> Void {
    let c = this.core;
    let book = CCAssetBook.Get(game);
    if !c.l3.Level6() || !IsDefined(book) || !CCS(game).asset {
      return;
    }
    let now = CCGameSeconds(game);
    let kind = CCT(CCContractNameKey(book.Kind()));
    if book.State() == CCContractOffered() {
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Asset-LineOffered", [kind, CCCorpName(book.Client()), CCCorpName(book.Target()), CCMoney(book.Pay())]));
    }
    if book.State() == CCContractOn() {
      let when = book.Intel() ? CCTf(n"CyberbaneCorpo-Asset-At", [CyberbaneAPI.ClockWord(book.Arrive())])
                              : CCTf(n"CyberbaneCorpo-Asset-Between", [CyberbaneAPI.ClockWord(book.From()), CyberbaneAPI.ClockWord(book.Until())]);
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Asset-LineOn", [kind, CCCorpName(book.Client()), CCCorpName(book.Target()), when]));
      // Where it stands: the target there, or held off the street (the handler's Stalled text, as a line).
      if this.m_placed {
        ArrayPush(lines, CCT(n"CyberbaneCorpo-Asset-LineThere"));
      } else {
        if this.m_placeTries >= CCConfig.ContractStallTicks() {
          ArrayPush(lines, CCT(n"CyberbaneCorpo-Asset-LineHeld"));
        }
      }
    }
    let outcomes = book.Outcomes();
    let clean = 0;
    for o in outcomes {
      if o == CCLedgerClean() {
        clean += 1;
      }
    }
    ArrayPush(lines, CCTf(n"CyberbaneCorpo-Asset-LineTrust", [IntToString(book.Trust()), IntToString(clean), IntToString(ArraySize(outcomes))]));
    if book.OpenCount() > 0 {
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Asset-LineOpen", [IntToString(book.OpenCount())]));
    }
    if book.Burned(now) {
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Asset-LineBurned", [CCCorpName(book.BurnCorp()), CyberbaneAPI.ClockWord(book.BurnUntil())]));
    }
    if book.PoachMember() > 0 {
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Asset-LinePoach", [CCCorpName(book.PoachCorp()), c.l3.CrewName(game, book.PoachMember())]));
    }
  }
}
