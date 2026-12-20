module CyberbaneCorpo

// Stock in the corporations, read from NCSE (Night City Stock Exchange and Wire) or Night City Exchange, whichever is
// installed; with both, the higher rung counts.
//
// Found by reflection, as Cyberbane finds the mods it works alongside, so nothing here depends on NCSE being there or
// on any name of its staying the same: if the portfolio query below is missing or changes shape, every stake reads as
// none and the log says why once. Only NCSE's own text query is asked (GetPortfolioData, the one its console uses), so
// no object of NCSE's is ever held. Nothing is written to NCSE.

public func CCShareNone() -> Int32 = 0
public func CCShareRetail() -> Int32 = 1
public func CCShareMinor() -> Int32 = 2
public func CCShareSignificant() -> Int32 = 3
public func CCShareBoard() -> Int32 = 4
public func CCShareControl() -> Int32 = 5

// NCSE's own tiers by stake: any, 1%, 5%, 20% for a seat on the board, 50% for control. The least stake of each rung;
// a retail holding is any at all.
public func CCShareFloor(tier: Int32) -> Float {
  switch tier {
    case 2: return 0.01;
    case 3: return 0.05;
    case 4: return 0.2;
    case 5: return 0.5;
    default: return 0.0;
  }
}

public func CCShareTierOf(stake: Float) -> Int32 {
  let tier = CCShareControl();
  while tier > CCShareRetail() {
    if stake >= CCShareFloor(tier) {
      return tier;
    }
    tier -= 1;
  }
  return stake > 0.0 ? CCShareRetail() : CCShareNone();
}

// What a rung brings, in Investor Relations' words. Each line says only what the code does at that rung: Ledger.Change
// and SettlePrice (minor), Ledger.FadeTick, WatchCodes and Response's bounty (significant), Board.KeepLayer,
// Response.ResponseTier and Board.Directive (board), Ledger.WriteOff and Response.Insure (control).
public func CCSharePerkKey(tier: Int32) -> CName {
  switch tier {
    case 2: return n"CyberbaneCorpo-Site-Perk-Minor";
    case 3: return n"CyberbaneCorpo-Site-Perk-Significant";
    case 4: return n"CyberbaneCorpo-Site-Perk-Board";
    case 5: return n"CyberbaneCorpo-Site-Perk-Control";
    default: return n"CyberbaneCorpo-Site-Perk-Retail";
  }
}

public func CCShareTierKey(tier: Int32) -> CName {
  switch tier {
    case 1: return n"CyberbaneCorpo-Share-Retail";
    case 2: return n"CyberbaneCorpo-Share-Minor";
    case 3: return n"CyberbaneCorpo-Share-Significant";
    case 4: return n"CyberbaneCorpo-Share-Board";
    case 5: return n"CyberbaneCorpo-Share-Control";
    default: return n"CyberbaneCorpo-Share-None";
  }
}

// NCSE's ticker for each corporation (its CompanyDefs).
public func CCTicker(corp: Int32) -> String {
  switch corp {
    case 0: return "ARSK";
    case 1: return "MLTC";
    case 2: return "KTAO";
    case 3: return "BTCH";
    case 4: return "PTRC";
    default: return "";
  }
}

public func CCNcseSystem() -> CName = n"NCSE.Core.NCSESystem"

public class CCSharesProbe {
  public let state: Int32;   // 0 not looked yet, 1 readable, 2 not installed or not the shape read here
  public let portfolio: ref<ReflectionMemberFunc>;
  public let ready: ref<ReflectionMemberFunc>;
}

// A member function that takes nothing and gives back the type named, or nothing.
func CCReflectNoArgs(f: ref<ReflectionMemberFunc>, returns: CName) -> ref<ReflectionMemberFunc> {
  if !IsDefined(f) {
    return null;
  }
  let params = f.GetParameters();
  let back = f.GetReturnType();
  if ArraySize(params) != 0 || !IsDefined(back) || NotEquals(back.GetName(), returns) {
    return null;
  }
  return f;
}

// Looked for once a launch.
func CCSharesResolve() -> ref<CCSharesProbe> {
  let launch = CCLaunch.Get();
  if !IsDefined(launch) {
    return null;
  }
  if !IsDefined(launch.shares) {
    launch.shares = new CCSharesProbe();
  }
  let probe = launch.shares;
  if probe.state != 0 {
    return probe;
  }
  probe.state = 2;
  let type = Reflection.GetClass(CCNcseSystem());
  if !IsDefined(type) {
    return probe;
  }
  probe.portfolio = CCReflectNoArgs(type.GetFunction(n"GetPortfolioData"), n"String");
  probe.ready = CCReflectNoArgs(type.GetFunction(n"IsReady"), n"Bool");
  if IsDefined(probe.portfolio) {
    probe.state = 1;
    CCLog.Info("NCSE found: stakes in Arasaka, Militech, Kang Tao, Biotechnica and Petrochem count with the corporations.");
  } else {
    CCLog.Info("NCSE found, but its portfolio could not be read (GetPortfolioData is missing or changed), so stakes count for nothing here.");
  }
  return probe;
}

// NCSE is installed, in the shape read here. Its market can still be loading: CCReadStakes is false until it is up.
public func CCNcseFound() -> Bool {
  let probe = CCSharesResolve();
  return IsDefined(probe) && probe.state == 1;
}

// What NCSE says V holds this moment, per corporation: the stake as a fraction, and the shares. False with no NCSE, or
// before its market is ready.
public func CCReadStakes(game: GameInstance, out stakes: array<Float>, out shares: array<Int32>) -> Bool {
  ArrayClear(stakes);
  ArrayClear(shares);
  let i = 0;
  while i < CCCorpCount() {
    ArrayPush(stakes, 0.0);
    ArrayPush(shares, 0);
    i += 1;
  }
  let probe = CCSharesResolve();
  let container = GameInstance.GetScriptableSystemsContainer(game);
  if !IsDefined(probe) || probe.state != 1 || !IsDefined(container) {
    return false;
  }
  let system = container.Get(CCNcseSystem());
  if !IsDefined(system) {
    return false;
  }
  let none: array<Variant>;
  if IsDefined(probe.ready) && !FromVariant<Bool>(probe.ready.Call(system, none)) {
    return false;
  }
  // One line a holding: ticker|name|shares|average|price|value|unrealised|realised|stake percent.
  let text = FromVariant<String>(probe.portfolio.Call(system, none));
  let lines = StrSplit(text, "\n");
  for line in lines {
    let fields = StrSplit(line, "|");
    if ArraySize(fields) >= 9 {
      let corp = 0;
      while corp < CCCorpCount() {
        if Equals(fields[0], CCTicker(corp)) {
          shares[corp] = Max(StringToInt(fields[2]), 0);
          stakes[corp] = ClampF(StringToFloat(fields[8]) / 100.0, 0.0, 1.0);
        }
        corp += 1;
      }
    }
  }
  return true;
}

// ---- Night City Exchange ---------------------------------------------------------------------------------------------
//
// Read the same way as NCSE: its system by name and its own read functions by reflection, nothing written, no object of
// it kept past the call. Its share counts are a market's, so the most V can hold is a sliver of any megacorp and a stake
// measures nothing there: its rungs go by what V's holding is worth (CCShareValueFloor). Each row is asked only below
// the exchange's own Count() and only where its own HasPosition says V holds something, which is the one of its read
// functions that checks its index.

public func CCNcxSystem() -> CName = n"NightCityExchange.NCXSystem"
public func CCNcxCompany() -> CName = n"NightCityExchange.NCXCompany"

// Night City Exchange's ticker for each corporation (its NCXData).
public func CCNcxTicker(corp: Int32) -> String {
  switch corp {
    case 0: return "ARA";
    case 1: return "MIL";
    case 2: return "KTO";
    case 3: return "BTC";
    case 4: return "PTC";
    default: return "";
  }
}

// The least a holding there is worth for each rung, in eurodollars: any for retail, then a hundred thousand, half a
// million, two and a half million, ten million.
public func CCShareValueFloor(tier: Int32) -> Float {
  switch tier {
    case 2: return 100000.0;
    case 3: return 500000.0;
    case 4: return 2500000.0;
    case 5: return 10000000.0;
    default: return 0.0;
  }
}

public func CCShareTierOfValue(value: Float) -> Int32 {
  let tier = CCShareControl();
  while tier > CCShareRetail() {
    if value >= CCShareValueFloor(tier) {
      return tier;
    }
    tier -= 1;
  }
  return value > 0.0 ? CCShareRetail() : CCShareNone();
}

public class CCNcxProbe {
  public let state: Int32;   // 0 not looked yet, 1 readable, 2 not installed or not the shape read here
  public let ready: ref<ReflectionMemberFunc>;
  public let count: ref<ReflectionMemberFunc>;
  public let company: ref<ReflectionMemberFunc>;
  public let position: ref<ReflectionMemberFunc>;
  public let owned: ref<ReflectionMemberFunc>;
  public let price: ref<ReflectionMemberFunc>;
  public let ticker: ref<ReflectionProp>;
  // Each corporation's row on the exchange, found once for the Count() they were found at; -1 not listed.
  public let rows: array<Int32>;
  public let rowsAt: Int32;
}

// A member function that takes one Int32 and gives back the type named (any, with n""), or nothing.
func CCReflectOneInt(f: ref<ReflectionMemberFunc>, returns: CName) -> ref<ReflectionMemberFunc> {
  if !IsDefined(f) {
    return null;
  }
  let params = f.GetParameters();
  let back = f.GetReturnType();
  if ArraySize(params) != 1 || !IsDefined(back) || (IsNameValid(returns) && NotEquals(back.GetName(), returns)) {
    return null;
  }
  let takes = params[0].GetType();
  return IsDefined(takes) && Equals(takes.GetName(), n"Int32") ? f : null;
}

// Looked for once a launch.
func CCNcxResolve() -> ref<CCNcxProbe> {
  let launch = CCLaunch.Get();
  if !IsDefined(launch) {
    return null;
  }
  if !IsDefined(launch.ncx) {
    launch.ncx = new CCNcxProbe();
  }
  let probe = launch.ncx;
  if probe.state != 0 {
    return probe;
  }
  probe.state = 2;
  let type = Reflection.GetClass(CCNcxSystem());
  if !IsDefined(type) {
    return probe;
  }
  let company = Reflection.GetClass(CCNcxCompany());
  probe.ready = CCReflectNoArgs(type.GetFunction(n"IsReadyNow"), n"Bool");
  probe.count = CCReflectNoArgs(type.GetFunction(n"Count"), n"Int32");
  probe.company = CCReflectOneInt(type.GetFunction(n"Company"), n"");
  probe.position = CCReflectOneInt(type.GetFunction(n"HasPosition"), n"Bool");
  probe.owned = CCReflectOneInt(type.GetFunction(n"Owned"), n"Int32");
  probe.price = CCReflectOneInt(type.GetFunction(n"Price"), n"Float");
  probe.ticker = IsDefined(company) ? company.GetProperty(n"ticker") : null;
  let tickerType = IsDefined(probe.ticker) ? probe.ticker.GetType() : null;
  if IsDefined(probe.ready) && IsDefined(probe.count) && IsDefined(probe.company) && IsDefined(probe.position)
     && IsDefined(probe.owned) && IsDefined(probe.price) && IsDefined(tickerType) && Equals(tickerType.GetName(), n"String") {
    probe.state = 1;
    probe.rowsAt = -1;
    CCLog.Info("Night City Exchange found: holdings in Arasaka, Militech, Kang Tao, Biotechnica and Petrochem count with the corporations, by what they are worth.");
  } else {
    CCLog.Info("Night City Exchange found, but its holdings could not be read (a read function is missing or changed), so they count for nothing here.");
  }
  return probe;
}

// Night City Exchange is installed, in the shape read here. Its market can still be loading: CCReadNcx is false until
// it is up.
public func CCNcxFound() -> Bool {
  let probe = CCNcxResolve();
  return IsDefined(probe) && probe.state == 1;
}

// One of its row functions asked about `row`; `ok` false when the call did not go through, and then the answer is
// never read.
func CCNcxAsk(f: ref<ReflectionMemberFunc>, system: ref<IScriptable>, row: Int32, out ok: Bool) -> Variant {
  let args: array<Variant>;
  ArrayPush(args, ToVariant(row));
  let called = false;
  let answer = f.Call(system, args, called);
  ok = called;
  return answer;
}

// The rows of the five corporations, found by ticker once for each length of the exchange's list.
func CCNcxRows(probe: ref<CCNcxProbe>, system: ref<IScriptable>, count: Int32) -> Void {
  if probe.rowsAt == count && ArraySize(probe.rows) == CCCorpCount() {
    return;
  }
  ArrayClear(probe.rows);
  let corp = 0;
  while corp < CCCorpCount() {
    ArrayPush(probe.rows, -1);
    corp += 1;
  }
  let left = CCCorpCount();
  let row = 0;
  while row < count && left > 0 {
    let ok = false;
    let co = CCNcxAsk(probe.company, system, row, ok);
    let ticker = ok ? FromVariant<String>(probe.ticker.GetValue(co)) : "";
    corp = 0;
    while corp < CCCorpCount() {
      if probe.rows[corp] < 0 && Equals(ticker, CCNcxTicker(corp)) {
        probe.rows[corp] = row;
        left -= 1;
      }
      corp += 1;
    }
    row += 1;
  }
  probe.rowsAt = count;
}

// What Night City Exchange says V holds this moment, per corporation: the shares, and what they are worth. False
// without it, or before its market is up.
public func CCReadNcx(game: GameInstance, out shares: array<Int32>, out values: array<Float>) -> Bool {
  ArrayClear(shares);
  ArrayClear(values);
  let i = 0;
  while i < CCCorpCount() {
    ArrayPush(shares, 0);
    ArrayPush(values, 0.0);
    i += 1;
  }
  let probe = CCNcxResolve();
  let container = GameInstance.GetScriptableSystemsContainer(game);
  if !IsDefined(probe) || probe.state != 1 || !IsDefined(container) {
    return false;
  }
  let system = container.Get(CCNcxSystem());
  if !IsDefined(system) {
    return false;
  }
  let none: array<Variant>;
  if !FromVariant<Bool>(probe.ready.Call(system, none)) {
    return false;
  }
  let count = FromVariant<Int32>(probe.count.Call(system, none));
  CCNcxRows(probe, system, count);
  let corp = 0;
  while corp < CCCorpCount() {
    let row = probe.rows[corp];
    let ok = false;
    let holds = row >= 0 && row < count ? FromVariant<Bool>(CCNcxAsk(probe.position, system, row, ok)) : false;
    if ok && holds {
      let held = FromVariant<Int32>(CCNcxAsk(probe.owned, system, row, ok));
      let priced = ok;
      let price = FromVariant<Float>(CCNcxAsk(probe.price, system, row, ok));
      if priced && ok {
        shares[corp] = Max(held, 0);
        values[corp] = Cast<Float>(Max(held, 0)) * MaxF(price, 0.0);
      }
    }
    corp += 1;
  }
  return true;
}
