module CyberbaneCorpo

// Stock in the corporations, read from NCSE (Night City Stock Exchange and Wire) when it is installed.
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
