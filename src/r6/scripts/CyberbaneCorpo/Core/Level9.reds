module CyberbaneCorpo

// What Corpo asks of Cyberbane's extension API level 9 (Cyberbane 3.1.1, the last level), on the same object as the levels
// before it. CCLevel3Base (Core/Level3.reds) answers as an older Cyberbane would: V is never in a fight V took a side in.

@if(ModuleExists("Cyberbane.Api9"))
public class CCLevel9 extends CCLevel8 {
  public func Level9() -> Bool { return true; }

  public func InSidedFight(game: GameInstance) -> Bool {
    return CyberbaneAPI.InSidedFight(game);
  }
}
