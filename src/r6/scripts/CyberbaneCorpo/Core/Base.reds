module CyberbaneCorpo

// CyberBane - Corpo Expansion: the part that always compiles.
//
// Corpo talks to Cyberbane only through its extension API, and redscript compiles every installed mod together, so a
// reference to Cyberbane on an install without it would stop every script mod from loading. Everything that names a
// Cyberbane type lives in classes guarded by @if(ModuleExists("Cyberbane.Api2")); what is here names none of them.
// Without Cyberbane 2.7.5 or later, CCMakeCore hands back nothing (Core/Bridge.reds) and Corpo does nothing at all.

// What the guarded core does with a session. The base does nothing, so a build without Cyberbane has nothing to run.
// There is no tick here: the core runs on Cyberbane's settled tick, which already stands down for loads, scenes, menus
// and Cyberbane being switched off.
public abstract class CCCoreBase extends IScriptable {
  public func Start(game: GameInstance) -> Void {}
  public func Stop(game: GameInstance) -> Void {}
  // What the Partner Net site shows (Site/), as plain data built on the last tick; nothing without Cyberbane, or with
  // Corpo switched off.
  public func SiteData(game: GameInstance) -> ref<CCSiteData> { return null; }
  // A button pressed on the site: queued, and done on the next tick.
  public func SiteAct(game: GameInstance, corp: Int32, act: Int32) -> Void {}
  // A button pressed on the site and not yet done.
  public func SiteQueued(corp: Int32, act: Int32) -> Bool { return false; }
}

// Log lines reach bin\x64\plugins\cyber_engine_tweaks\gamelog.log wherever Cyber Engine Tweaks is installed, beside
// Cyberbane's own. English only: they are for bug reports.
public abstract class CCLog {
  public static func Info(message: String) -> Void {
    FTLog(s"[CORPO] \(message)");
  }
}

// A line the player reads, by its key (Localization/en-us/English.reds), through the game's own lookup.
public func CCT(key: CName) -> String {
  let s = GetLocalizedTextByKey(key);
  if StrLen(s) > 0 {
    return s;
  }
  if CCTextsDown() {
    let own = CCOwnText(key);
    if StrLen(own) > 0 {
      return own;
    }
  }
  return NameToString(key);
}

public func CCTf(key: CName, slots: array<String>) -> String {
  let out = CCT(key);
  let i = 0;
  let n = ArraySize(slots);
  while i < n {
    out = StrReplaceAll(out, "{" + IntToString(i) + "}", slots[i]);
    i += 1;
  }
  return out;
}

// One of several lines, by a roll.
public func CCPick(keys: array<CName>) -> String {
  let n = ArraySize(keys);
  return n > 0 ? CCT(keys[RandRange(0, n)]) : "";
}

// A key with a corporation's suffix on it ("CyberbaneCorpo-History-StaffLost-Arasaka"), for the lines that have to name
// the corporation themselves. tools/check_loc.py checks every prefix used here has a line for every corporation.
public func CCKeyFor(prefix: String, corp: Int32) -> CName {
  return StringToName(prefix + "-" + CCCorpSuffix(corp));
}

// An amount of eddies as the player's language writes one: 4,000 (the separator is a line of English.reds).
public func CCMoney(amount: Int32) -> String {
  let digits = IntToString(Max(amount, 0));
  let sep = CCT(n"CyberbaneCorpo-Format-Thousands");
  let out = "";
  let n = StrLen(digits);
  let i = 0;
  while i < n {
    if i > 0 && (n - i) % 3 == 0 {
      out += sep;
    }
    out += StrMid(digits, i, 1);
    i += 1;
  }
  return out;
}

// One bit per position, for the small per-corporation sets kept in the save.
public func CCBit(i: Int32) -> Int32 {
  let bit = 1;
  let k = 0;
  while k < i {
    bit = bit * 2;
    k += 1;
  }
  return i >= 0 ? bit : 0;
}

public func CCGameSeconds(game: GameInstance) -> Float {
  let ts = GameInstance.GetTimeSystem(game);
  return IsDefined(ts) ? ts.GetGameTimeStamp() : 0.0;
}

// The game day a moment falls on, counted from the start of the game's clock.
public func CCGameDay(seconds: Float) -> Int32 {
  return FloorF(seconds / CCConfig.SecondsPerDay());
}

// V's lifepath, the game's gamedataLifePath value, or -1 before V is in the world (PlayerDevelopmentSystem.GetLifePath).
public func CCLifePath(game: GameInstance) -> Int32 {
  let player = GetPlayer(game);
  let c = GameInstance.GetScriptableSystemsContainer(game);
  if !IsDefined(player) || !IsDefined(c) {
    return -1;
  }
  let pds = c.Get(n"PlayerDevelopmentSystem") as PlayerDevelopmentSystem;
  if !IsDefined(pds) {
    return -1;
  }
  return EnumInt(pds.GetLifePath(player));
}

// V's Street Cred, the game's own stat.
public func CCStreetCred(game: GameInstance) -> Float {
  let player = GetPlayer(game);
  let stats = GameInstance.GetStatsSystem(game);
  if !IsDefined(player) || !IsDefined(stats) {
    return 0.0;
  }
  return stats.GetStatValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatType.StreetCred);
}

public func CCVPos(game: GameInstance) -> Vector4 {
  let player = GetPlayer(game);
  return IsDefined(player) ? player.GetWorldPosition() : new Vector4(0.0, 0.0, 0.0, 1.0);
}

// Eddies to V and from V, through the game's transaction system, the way Cyberbane pays a tribute or takes a toll.
public func CCPay(game: GameInstance, amount: Int32) -> Void {
  let player = GetPlayer(game);
  let ts = GameInstance.GetTransactionSystem(game);
  if IsDefined(player) && IsDefined(ts) && amount > 0 {
    ts.GiveItem(player, ItemID.FromTDBID(t"Items.money"), amount);
  }
}

public func CCCanPay(game: GameInstance, amount: Int32) -> Bool {
  let player = GetPlayer(game);
  let ts = GameInstance.GetTransactionSystem(game);
  return IsDefined(player) && IsDefined(ts) && amount > 0
      && ts.GetItemQuantity(player, ItemID.FromTDBID(t"Items.money")) >= amount;
}

public func CCTake(game: GameInstance, amount: Int32) -> Bool {
  if !CCCanPay(game, amount) {
    return false;
  }
  let ts = GameInstance.GetTransactionSystem(game);
  ts.RemoveItem(GetPlayer(game), ItemID.FromTDBID(t"Items.money"), amount);
  return true;
}

// The session: settings and the core. V can be attached more than once in a session (a scene's replacer, Johnny); the
// session starts once.
public class CCSystem extends ScriptableSystem {
  private let m_core: ref<CCCoreBase>;
  private let m_settings: ref<CCSettings>;
  private let m_playerCb: Uint32;
  private let m_started: Bool;

  public static func Get(game: GameInstance) -> ref<CCSystem> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneCorpo.CCSystem") as CCSystem : null;
  }

  // The running core, for the browser site; null without Cyberbane.
  public func Core() -> ref<CCCoreBase> {
    return this.m_core;
  }

  public func Settings() -> ref<CCSettings> {
    if !IsDefined(this.m_settings) {
      this.m_settings = new CCSettings();
    }
    return this.m_settings;
  }

  private func OnAttach() -> Void {
    this.m_settings = new CCSettings();
    CCSettingsListen(this.m_settings);
    let ps = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(ps) {
      this.m_playerCb = ps.RegisterPlayerPuppetAttachedCallback(this, n"OnCCPlayerAttached");
    }
  }

  private func OnDetach() -> Void {
    let game = this.GetGameInstance();
    if IsDefined(this.m_core) {
      this.m_core.Stop(game);
    }
    this.m_core = null;
    this.m_started = false;
    CCSettingsUnlisten(this.m_settings);
    let ps = GameInstance.GetPlayerSystem(game);
    if IsDefined(ps) && this.m_playerCb != 0u {
      ps.UnregisterPlayerPuppetAttachedCallback(this.m_playerCb);
    }
    this.m_playerCb = 0u;
  }

  private func OnCCPlayerAttached(player: ref<GameObject>) -> Void {
    if this.m_started {
      return;
    }
    this.m_core = CCMakeCore();
    if !IsDefined(this.m_core) {
      CCLog.Info(s"Corpo \(CCVersion()): Cyberbane's extension API level 2 (Cyberbane 2.7.5 or later) is not installed, so Corpo does nothing.");
      return;
    }
    this.m_started = true;
    this.m_core.Start(this.GetGameInstance());
  }
}

// The settings in force: the session's, or the defaults when there is no session yet.
public func CCS(game: GameInstance) -> ref<CCSettings> {
  let sys = CCSystem.Get(game);
  return IsDefined(sys) ? sys.Settings() : new CCSettings();
}
