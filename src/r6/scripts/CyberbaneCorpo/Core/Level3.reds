module CyberbaneCorpo

// What Corpo asks of Cyberbane's extension API level 3 (Cyberbane 2.8.1), behind one object.
//
// The base answers as an older Cyberbane would: nothing held, nothing frozen, no claim, no price on V, no layers. The
// guarded class below it makes the real calls when module Cyberbane.Api3 is in the build, and Core/Bridge.reds hands the
// core whichever one exists. The base names no Cyberbane type, so it compiles on any install; where a call needs one of
// Cyberbane's objects it is passed as IScriptable and cast inside the guarded class.

public class CCLevel3Base {
  public func Present() -> Bool { return false; }
  // Signals to the rest of the family (expansions.md 6).
  public func Emit(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {}
  // Cyberbane's own clocks stand still: the story on stage, a load or menu, V down.
  public func ClockHeld(game: GameInstance) -> Bool { return false; }
  // Cyberbane's posture for a faction, layers included; -1 when it can't be asked.
  public func Posture(game: GameInstance, faction: CName) -> Int32 { return -1; }
  public func Frozen() -> Bool { return false; }
  public func SetCardOrder(card: ref<IScriptable>, order: Int32) -> Void {}
  // A group spec made to wait for V to pick a side. False when that can't be done.
  public func MakeNeutral(spec: ref<IScriptable>) -> Bool { return false; }
  // 0 no side yet, 1 V stood with the group, 2 V fought it.
  public func SideTaken(game: GameInstance, group: Int32) -> Int32 { return 0; }
  public func Claim(game: GameInstance, faction: CName) -> Bool { return false; }
  public func Release(game: GameInstance, faction: CName) -> Void {}
  public func PostBounty(game: GameInstance, payer: CName, amount: Int32, reasonKey: CName) -> Bool { return false; }
  public func CancelBounty(game: GameInstance, payer: CName) -> Bool { return false; }
  // Who has a price on V now (n"" for nobody), and how much.
  public func BountyBy(game: GameInstance) -> CName { return n""; }
  public func BountyAmount(game: GameInstance) -> Int32 { return 0; }
  public func AddPriceFactor(game: GameInstance, key: CName, factor: Float, until: Float) -> Int32 { return 0; }
  public func RemovePriceFactor(game: GameInstance, handle: Int32) -> Void {}
  public func AddLayer(game: GameInstance, faction: CName, delta: Float, until: Float, reasonKey: CName) -> Int32 { return 0; }
  public func RemoveLayer(game: GameInstance, handle: Int32) -> Void {}
  public func OfferCorpWork(game: GameInstance, faction: CName) -> Bool { return false; }
  public func SlotBusy(game: GameInstance) -> Bool { return false; }
  // An event with a window of its own. Only asked when Present(); the core falls back to level 2's StartEventFrom.
  public func StartEventFor(game: GameInstance, kind: CName, side: CName, at: Vector4, inSeconds: Float, sender: CName,
                            window: Float) -> Bool { return false; }
  public func EndEvent(game: GameInstance, kind: CName) -> Bool { return false; }
  public func RegisterTitles(game: GameInstance) -> Void {}
  public func UnlockTitle(game: GameInstance, id: CName) -> Bool { return false; }
}

@if(ModuleExists("Cyberbane.Api3"))
public class CCLevel3 extends CCLevel3Base {
  public func Present() -> Bool { return true; }

  public func Emit(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
    CyberbaneAPI.Emit(game, name, faction, value);
  }

  public func ClockHeld(game: GameInstance) -> Bool {
    return CyberbaneAPI.ClockHeld(game);
  }

  public func Posture(game: GameInstance, faction: CName) -> Int32 {
    return CyberbaneAPI.PostureOf(game, faction);
  }

  public func Frozen() -> Bool {
    return CyberbaneAPI.ReputationFrozen();
  }

  public func SetCardOrder(card: ref<IScriptable>, order: Int32) -> Void {
    let spec = card as CBHubCardSpec;
    if IsDefined(spec) {
      spec.order = order;
    }
  }

  public func MakeNeutral(spec: ref<IScriptable>) -> Bool {
    let s = spec as CBSpawnSpec;
    if !IsDefined(s) {
      return false;
    }
    s.onVsSide = false;
    s.neutralToV = true;
    return true;
  }

  public func SideTaken(game: GameInstance, group: Int32) -> Int32 {
    return CyberbaneAPI.GroupSideTaken(game, group);
  }

  public func Claim(game: GameInstance, faction: CName) -> Bool {
    return CyberbaneAPI.ClaimFaction(game, faction);
  }

  public func Release(game: GameInstance, faction: CName) -> Void {
    CyberbaneAPI.ReleaseFaction(game, faction);
  }

  public func PostBounty(game: GameInstance, payer: CName, amount: Int32, reasonKey: CName) -> Bool {
    return CyberbaneAPI.PostBounty(game, payer, amount, reasonKey);
  }

  public func CancelBounty(game: GameInstance, payer: CName) -> Bool {
    return CyberbaneAPI.CancelBounty(game, payer);
  }

  public func BountyBy(game: GameInstance) -> CName {
    let payers: array<CName>;
    let amounts: array<Int32>;
    let n = CyberbaneAPI.BountyOn(game, payers, amounts);
    return n > 0 && ArraySize(payers) > 0 ? payers[0] : n"";
  }

  public func BountyAmount(game: GameInstance) -> Int32 {
    let payers: array<CName>;
    let amounts: array<Int32>;
    let n = CyberbaneAPI.BountyOn(game, payers, amounts);
    return n > 0 && ArraySize(amounts) > 0 ? amounts[0] : 0;
  }

  public func AddPriceFactor(game: GameInstance, key: CName, factor: Float, until: Float) -> Int32 {
    return CyberbaneAPI.AddPriceFactor(game, key, factor, until);
  }

  public func RemovePriceFactor(game: GameInstance, handle: Int32) -> Void {
    CyberbaneAPI.RemovePriceFactor(game, handle);
  }

  public func AddLayer(game: GameInstance, faction: CName, delta: Float, until: Float, reasonKey: CName) -> Int32 {
    return CyberbaneAPI.AddPostureLayer(game, faction, delta, until, reasonKey);
  }

  public func RemoveLayer(game: GameInstance, handle: Int32) -> Void {
    CyberbaneAPI.RemovePostureLayer(game, handle);
  }

  public func OfferCorpWork(game: GameInstance, faction: CName) -> Bool {
    return CyberbaneAPI.OfferCorpWork(game, faction);
  }

  public func SlotBusy(game: GameInstance) -> Bool {
    return CyberbaneAPI.EventSlotBusy(game);
  }

  public func StartEventFor(game: GameInstance, kind: CName, side: CName, at: Vector4, inSeconds: Float, sender: CName,
                            window: Float) -> Bool {
    return CyberbaneAPI.StartEventFromFor(game, kind, side, at, inSeconds, sender, window);
  }

  public func EndEvent(game: GameInstance, kind: CName) -> Bool {
    return CyberbaneAPI.EndEvent(game, kind);
  }

  // Once a launch: Cyberbane's titles outlive a session, and adding one twice would list it twice.
  public func RegisterTitles(game: GameInstance) -> Void {
    let launch = CCLaunch.Get();
    if !IsDefined(launch) || launch.titlesRegistered {
      return;
    }
    launch.titlesRegistered = true;
    let i = 0;
    while i < CCTitleCount() {
      let def = new CBTitleDef();
      def.id = CCTitleId(i);
      def.display = CCT(CCTitleNameKey(i));
      def.conditionKey = CCTitleConditionKey(i);
      def.priority = 40;
      def.hidden = false;
      CyberbaneAPI.RegisterTitle(def);
      i += 1;
    }
    CCLog.Info(s"Registered \(CCTitleCount()) titles with Cyberbane.");
  }

  public func UnlockTitle(game: GameInstance, id: CName) -> Bool {
    return CyberbaneAPI.UnlockTitle(game, id);
  }
}
