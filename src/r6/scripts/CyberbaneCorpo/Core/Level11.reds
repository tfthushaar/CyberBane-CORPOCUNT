module CyberbaneCorpo

// What Corpo asks of Cyberbane's extension API level 11 (Cyberbane 3.2.1, the last level), on the same object as the
// levels before it. CCLevel3Base (Core/Level3.reds) answers as an older Cyberbane would: nothing known of a body, so a
// Lift's target can only be walked to the car, never carried.

@if(ModuleExists("Cyberbane.Api11"))
public class CCLevel11 extends CCLevel10 {
  public func Level11() -> Bool { return true; }

  public func BodyState(game: GameInstance, body: EntityID, out at: Vector4) -> Int32 {
    return CyberbaneAPI.BodyState(game, body, at);
  }

  public func LetBodyGo(game: GameInstance, body: EntityID) -> Bool {
    return CyberbaneAPI.LetBodyGo(game, body);
  }
}
