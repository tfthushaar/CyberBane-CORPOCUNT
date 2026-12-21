module CyberbaneCorpo

// What Corpo asks of Cyberbane's extension API level 8 (Cyberbane 3.0.9, the last level), on the same object as the levels
// before it. CCLevel3Base (Core/Level3.reds) answers as an older Cyberbane would: nobody for hire, three buttons on a card, no
// guide.

@if(ModuleExists("Cyberbane.Api8"))
public class CCLevel8 extends CCLevel6 {
  public func Level8() -> Bool { return true; }

  public func CrewNoRoomWhy(game: GameInstance) -> String {
    return CyberbaneAPI.CrewNoRoomWhy(game);
  }

  public func Hire(game: GameInstance, group: Int32, body: EntityID, loyalty: Int32, wins: Int32) -> Int32 {
    return group > 0 ? CyberbaneAPI.HireFromGroup(game, group, body, loyalty, wins) : 0;
  }

  public func CardActions() -> Int32 { return 4; }

  public func GuidePage(game: GameInstance, nameKey: CName, textKey: CName, card: CName) -> Void {
    CyberbaneAPI.AddGuidePage(game, n"CyberbaneCorpo-Guide-Chapter", nameKey, textKey, card);
  }
}
