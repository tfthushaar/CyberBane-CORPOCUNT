module CyberbaneCorpo

// Black Site (corpo.md 10.5), run by Cyberbane's event engine. A corporation with V at Termination guards a site with its
// Special Projects people; a rival V holds the code of says where. Clear it, and the prototype inside is V's, the owner's
// file on V grows, and every rival of the owner thinks the better of V for it.

@if(ModuleExists("Cyberbane.Api2"))
public class CCBlackSiteHandler extends CBEventKindHandler {
  public let city: wref<CCCity>;
  // The corporation whose site it is, set by the director.
  public let owner: Int32;
  private let m_guards: Int32;
  private let m_seen: Bool;
  private let m_cleared: Bool;

  public func Announce(game: GameInstance, ev: ref<CBStreetEvent>) -> String {
    let c = this.city;
    if IsDefined(c) {
      c.eventFrom = ev.from;
    }
    return "";
  }

  public func Place(game: GameInstance, ev: ref<CBStreetEvent>) -> Int32 {
    this.m_seen = false;
    this.m_cleared = false;
    let spec = new CBSpawnSpec();
    spec.faction = CCSecurityFaction(this.owner);
    spec.records = CCSpecialTeam(this.owner);
    spec.count = CCConfig.BlackSiteGuards();
    spec.place = CBApiPlaceAt();
    spec.at = ev.at;
    spec.onVsSide = false;
    spec.grade = CBApiGradeApex();
    this.m_guards = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_guards > 0 {
      CCLog.Info("A black site is guarded.");
    }
    return Max(this.m_guards, 0);
  }

  public func Watch(game: GameInstance, ev: ref<CBStreetEvent>, handle: Int32) -> Bool {
    let alive = CyberbaneAPI.GroupAlive(game, handle);
    if alive > 0 {
      this.m_seen = true;
    }
    if this.m_seen && alive == 0 {
      this.m_cleared = true;
      return true;
    }
    return false;
  }

  public func Ended(game: GameInstance, ev: ref<CBStreetEvent>, placed: Bool) -> Void {
    let cleared = this.m_cleared;
    this.m_guards = 0;
    this.m_seen = false;
    this.m_cleared = false;
    let c = this.city;
    if IsDefined(c) {
      c.BlackSiteEnded(game, placed, cleared, ev.at);
    }
  }
}
