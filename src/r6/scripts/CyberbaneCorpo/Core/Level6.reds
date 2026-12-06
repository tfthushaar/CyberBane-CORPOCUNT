module CyberbaneCorpo

// What Corpo asks of Cyberbane's extension API level 6 (Cyberbane 2.9.0, the last level), on the same object as levels 3
// and 5. CCLevel3Base (Core/Level3.reds) answers as an older Cyberbane would; this class makes the real calls when module
// Cyberbane.Api6 is in the build, and Core/Bridge.reds hands the core the deepest one that exists.

@if(ModuleExists("Cyberbane.Api6"))
public class CCLevel6 extends CCLevel5 {
  // The one listener Corpo's intel goes through, for the session.
  private let m_intel: ref<CCIntel>;

  public func Level6() -> Bool { return true; }

  public func MakeRival(game: GameInstance, faction: CName, record: TweakDBID, rank: Int32) -> Int32 {
    return CyberbaneAPI.MakeRival(game, faction, record, rank);
  }

  public func PromoteRival(game: GameInstance, id: Int32) -> Bool {
    return id > 0 && CyberbaneAPI.PromoteRival(game, id);
  }

  public func RetireRival(game: GameInstance, id: Int32) -> Bool {
    return id > 0 && CyberbaneAPI.RetireRival(game, id);
  }

  public func HoldPlace(game: GameInstance, rivalId: Int32, at: Vector4, nameKey: CName, days: Float) -> Bool {
    return rivalId > 0 && CyberbaneAPI.HoldPlace(game, rivalId, at, nameKey, days);
  }

  public func ReleaseHold(game: GameInstance, rivalId: Int32) -> Bool {
    return rivalId > 0 && CyberbaneAPI.ReleaseHold(game, rivalId);
  }

  public func HoldActive(game: GameInstance, rivalId: Int32) -> Bool {
    return rivalId > 0 && CyberbaneAPI.HoldActive(game, rivalId);
  }

  public func OnStreet(game: GameInstance, at: Vector4, out ground: Vector4) -> Bool {
    return CyberbaneAPI.PlaceOnStreet(game, at, ground);
  }

  public func DistrictAt(game: GameInstance, at: Vector4) -> CName {
    return CyberbaneAPI.DistrictAt(game, at);
  }

  public func SetHolder(game: GameInstance, district: CName, holder: CName, labelKey: CName) -> Bool {
    return CyberbaneAPI.SetDistrictHolder(game, district, holder, labelKey);
  }

  public func ClearHolder(game: GameInstance, district: CName) -> Bool {
    return CyberbaneAPI.ClearDistrictHolder(game, district);
  }

  public func TurfHolder(game: GameInstance, district: CName) -> CName {
    return CyberbaneAPI.TurfHolder(game, district);
  }

  public func TurfShareOf(game: GameInstance, district: CName, faction: CName) -> Float {
    return CyberbaneAPI.TurfShareOf(game, district, faction);
  }

  public func CrewOn() -> Bool {
    return CyberbaneAPI.CrewOn();
  }

  public func CrewIds(game: GameInstance) -> array<Int32> {
    return CyberbaneAPI.CrewMemberIds(game);
  }

  public func CrewName(game: GameInstance, id: Int32) -> String {
    return CyberbaneAPI.CrewMemberName(game, id);
  }

  public func CrewRank(game: GameInstance, id: Int32) -> Int32 {
    return CyberbaneAPI.CrewMemberRank(game, id);
  }

  public func CrewLoyalty(game: GameInstance, id: Int32) -> Int32 {
    return CyberbaneAPI.CrewMemberLoyalty(game, id);
  }

  public func CrewFaction(game: GameInstance, id: Int32) -> CName {
    return CyberbaneAPI.CrewMemberFaction(game, id);
  }

  public func CrewFree(game: GameInstance, id: Int32) -> Bool {
    return CyberbaneAPI.CrewMemberFree(game, id);
  }

  public func CrewLoyaltyBy(game: GameInstance, id: Int32, delta: Int32) -> Bool {
    return CyberbaneAPI.AdjustCrewLoyalty(game, id, delta);
  }

  public func CrewJob(game: GameInstance, client: CName, hours: Float, pay: Int32, odds: Float) -> Int32 {
    return CyberbaneAPI.SendCrewOnJob(game, 0, client, hours, pay, odds);
  }

  public func Headhunt(game: GameInstance, id: Int32, faction: CName, price: Int32) -> Int32 {
    return CyberbaneAPI.HeadhuntCrewMember(game, id, faction, price);
  }

  public func CrewFundAdd(game: GameInstance, amount: Int32) -> Bool {
    return CyberbaneAPI.AddToCrewFund(game, amount);
  }

  public func CrewFund(game: GameInstance) -> Int32 {
    return CyberbaneAPI.CrewFund(game);
  }

  public func PayV(game: GameInstance, amount: Int32) -> Int32 {
    return CyberbaneAPI.PayV(game, amount);
  }

  public func ChargeV(game: GameInstance, amount: Int32) -> Bool {
    return CyberbaneAPI.ChargeV(game, amount);
  }

  public func KillReport(game: GameInstance, body: EntityID, out witnessed: Bool, out stealth: Bool, out lethal: Bool,
                         out method: Int32) -> Bool {
    return CyberbaneAPI.KillReport(game, body, witnessed, stealth, lethal, method);
  }

  public func Intel(game: GameInstance, faction: CName, asset: ref<IScriptable>) -> Bool {
    let target = asset as CCAsset;
    if !IsDefined(target) {
      return false;
    }
    if !IsDefined(this.m_intel) {
      this.m_intel = new CCIntel();
    }
    this.m_intel.asset = target;
    return CyberbaneAPI.RegisterIntel(game, faction, this.m_intel);
  }

  public func Headline(game: GameInstance, key: CName, faction: CName) -> Bool {
    return CyberbaneAPI.FileHeadline(game, key, faction);
  }

  public func Goods(game: GameInstance, owner: CName, worth: Int32) -> Bool {
    return worth > 0 && CyberbaneAPI.GiveGoods(game, owner, worth);
  }

  public func SayAloud(game: GameInstance, speaker: EntityID, text: String) -> Bool {
    return CyberbaneAPI.SayAloud(game, speaker, text);
  }

  public func FromHandler(game: GameInstance, text: String) -> Bool {
    return CyberbaneAPI.SendFromCorpHandler(game, text);
  }

  public func RelayFrom(game: GameInstance, corp: CName, text: String) -> Bool {
    return CyberbaneAPI.RelayFromCorp(game, corp, text);
  }

  public func PinWith(game: GameInstance, captionKey: CName, lineKey: CName, pos: Vector4, until: Float) -> Int32 {
    return CyberbaneAPI.PinPlaceWith(game, captionKey, lineKey, pos, until);
  }

  public func OnBar(game: GameInstance, body: EntityID, labelKey: CName) -> Bool {
    return CyberbaneAPI.TrackOnBar(game, body, labelKey);
  }

  public func HomeGround(game: GameInstance) -> Bool {
    return CyberbaneAPI.OnHomeGround(game);
  }
}

// Asked by Cyberbane before its own intel, when V leans on, stands over or scans one of a corporation's people. True when
// Corpo gave V something instead (Cyberbane then says nothing of its own); what it is, and the person's words, come on
// Corpo's next tick (Asset/Asset.reds, Intel).
@if(ModuleExists("Cyberbane.Api6"))
public class CCIntel extends CBIntelListener {
  public let asset: wref<CCAsset>;

  public func OnIntel(game: GameInstance, faction: CName, how: Int32, person: EntityID) -> Bool {
    let a = this.asset;
    return IsDefined(a) && a.Intel(game, faction, person);
  }
}
