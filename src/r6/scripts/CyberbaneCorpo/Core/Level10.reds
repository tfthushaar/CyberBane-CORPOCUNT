module CyberbaneCorpo

// What Corpo asks of Cyberbane's extension API level 10 (Cyberbane 3.2.0, the last level), on the same object as the
// levels before it. CCLevel3Base (Core/Level3.reds) answers as an older Cyberbane would: no Skip Time for a contract, and
// nothing said of a courier's convoy beyond Corpo's own line.

@if(ModuleExists("Cyberbane.Api10"))
public class CCLevel10 extends CCLevel9 {
  public func Level10() -> Bool { return true; }

  public func OfferSkipTime(game: GameInstance, source: CName, at: Float, why: String, where: Vector4, reach: Float) -> Void {
    CyberbaneAPI.OfferSkipTime(game, source, at, why, where, reach);
  }

  public func WithdrawSkipTime(game: GameInstance, source: CName) -> Void {
    CyberbaneAPI.WithdrawSkipTime(game, source);
  }

  public func ConvoyStateLine(game: GameInstance, handle: Int32) -> String {
    return CyberbaneAPI.ConvoyStateLine(game, handle);
  }
}
