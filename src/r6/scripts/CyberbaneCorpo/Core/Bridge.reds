module CyberbaneCorpo

// The one place the always-compiled half meets the guarded half.
//
// Each function comes as a pair: the real one when Cyberbane's API module is in the build, and one that does without
// when it is not, so the code calling it compiles either way. Corpo needs API level 2 (Cyberbane 2.7.5) for everything it
// does; level 3 (Cyberbane 2.8.1) adds what Core/Level3.reds lists, level 5 (Cyberbane 2.8.3) what Core/Level5.reds
// lists, level 6 (Cyberbane 2.9.0) what Core/Level6.reds lists, level 8 (Cyberbane 3.0.9) what Core/Level8.reds lists,
// level 9 (Cyberbane 3.1.1) what Core/Level9.reds lists, level 10 (Cyberbane 3.2.0) what Core/Level10.reds lists
// and level 11 (Cyberbane 3.2.1) what Core/Level11.reds lists, all
// on the same object. Mod Settings is optional the same way: without it Corpo runs on its defaults.

@if(ModuleExists("Cyberbane.Api2"))
public func CCMakeCore() -> ref<CCCoreBase> {
  return new CCCore();
}

@if(!ModuleExists("Cyberbane.Api2"))
public func CCMakeCore() -> ref<CCCoreBase> {
  return null;
}

@if(ModuleExists("Cyberbane.Api3"))
public func CCMakeLevel3() -> ref<CCLevel3Base> {
  let five = CCMakeLevel5();
  if IsDefined(five) {
    return five;
  }
  return new CCLevel3();
}

// Level 5 builds on level 3's object, so it is asked for from inside level 3's maker, level 6 from inside level 5's,
// level 8 from inside level 6's, level 9 from inside level 8's, level 10 from inside level 9's and level 11 from inside level 10's.
@if(ModuleExists("Cyberbane.Api5"))
public func CCMakeLevel5() -> ref<CCLevel3Base> {
  let six = CCMakeLevel6();
  if IsDefined(six) {
    return six;
  }
  return new CCLevel5();
}

@if(ModuleExists("Cyberbane.Api6"))
public func CCMakeLevel6() -> ref<CCLevel3Base> {
  let eight = CCMakeLevel8();
  if IsDefined(eight) {
    return eight;
  }
  return new CCLevel6();
}

@if(ModuleExists("Cyberbane.Api8"))
public func CCMakeLevel8() -> ref<CCLevel3Base> {
  let nine = CCMakeLevel9();
  if IsDefined(nine) {
    return nine;
  }
  return new CCLevel8();
}

@if(ModuleExists("Cyberbane.Api9"))
public func CCMakeLevel9() -> ref<CCLevel3Base> {
  let ten = CCMakeLevel10();
  if IsDefined(ten) {
    return ten;
  }
  return new CCLevel9();
}

@if(ModuleExists("Cyberbane.Api10"))
public func CCMakeLevel10() -> ref<CCLevel3Base> {
  let eleven = CCMakeLevel11();
  if IsDefined(eleven) {
    return eleven;
  }
  return new CCLevel10();
}

@if(ModuleExists("Cyberbane.Api11"))
public func CCMakeLevel11() -> ref<CCLevel3Base> {
  return new CCLevel11();
}

@if(!ModuleExists("Cyberbane.Api11"))
public func CCMakeLevel11() -> ref<CCLevel3Base> {
  return null;
}

@if(!ModuleExists("Cyberbane.Api10"))
public func CCMakeLevel10() -> ref<CCLevel3Base> {
  return null;
}

@if(!ModuleExists("Cyberbane.Api9"))
public func CCMakeLevel9() -> ref<CCLevel3Base> {
  return null;
}

@if(!ModuleExists("Cyberbane.Api8"))
public func CCMakeLevel8() -> ref<CCLevel3Base> {
  return null;
}

@if(!ModuleExists("Cyberbane.Api6"))
public func CCMakeLevel6() -> ref<CCLevel3Base> {
  return null;
}

@if(!ModuleExists("Cyberbane.Api5"))
public func CCMakeLevel5() -> ref<CCLevel3Base> {
  return null;
}

@if(!ModuleExists("Cyberbane.Api3"))
public func CCMakeLevel3() -> ref<CCLevel3Base> {
  return new CCLevel3Base();
}

@if(ModuleExists("ModSettingsModule"))
public func CCSettingsListen(s: ref<IScriptable>) -> Void {
  if IsDefined(s) {
    ModSettings.RegisterListenerToClass(s);
    ModSettings.RegisterListenerToModifications(s);
  }
}

@if(!ModuleExists("ModSettingsModule"))
public func CCSettingsListen(s: ref<IScriptable>) -> Void {
}

@if(ModuleExists("ModSettingsModule"))
public func CCSettingsUnlisten(s: ref<IScriptable>) -> Void {
  if IsDefined(s) {
    ModSettings.UnregisterListenerToClass(s);
    ModSettings.UnregisterListenerToModifications(s);
  }
}

@if(!ModuleExists("ModSettingsModule"))
public func CCSettingsUnlisten(s: ref<IScriptable>) -> Void {
}

// What V earned with a faction, and whether the player set its stance by hand (Cyberbane API level 7). On an older
// Cyberbane the standing it acts on (`acting`, read by the caller) stands in, and no stance counts as set by hand.
@if(ModuleExists("Cyberbane.Api7"))
public func CCEarnedStanding(game: GameInstance, faction: CName, acting: Float) -> Float {
  return CyberbaneAPI.EarnedStanding(game, faction);
}

@if(!ModuleExists("Cyberbane.Api7"))
public func CCEarnedStanding(game: GameInstance, faction: CName, acting: Float) -> Float {
  return acting;
}

// A sum quoted in advance as Cyberbane will pay it (How much Cyberbane pays). On an older Cyberbane, the sum itself.
@if(ModuleExists("Cyberbane.Api7"))
public func CCRewardFor(amount: Int32) -> Int32 {
  return CyberbaneAPI.RewardFor(amount);
}

@if(!ModuleExists("Cyberbane.Api7"))
public func CCRewardFor(amount: Int32) -> Int32 {
  return amount;
}

@if(ModuleExists("Cyberbane.Api7"))
public func CCStanceByHand(faction: CName) -> Bool {
  return CyberbaneAPI.StanceSetByHand(faction);
}

@if(!ModuleExists("Cyberbane.Api7"))
public func CCStanceByHand(faction: CName) -> Bool {
  return false;
}
