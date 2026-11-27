module CyberbaneCorpo

// The one place the always-compiled half meets the guarded half.
//
// Each function comes as a pair: the real one when Cyberbane's API module is in the build, and one that does without
// when it is not, so the code calling it compiles either way. Corpo needs API level 2 (Cyberbane 2.7.5) for everything it
// does; level 3 (Cyberbane 2.8.1) adds what Core/Level3.reds lists. Mod Settings is optional the same way: without it
// Corpo runs on its defaults.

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
  return new CCLevel3();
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
