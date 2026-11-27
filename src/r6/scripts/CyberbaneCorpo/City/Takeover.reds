module CyberbaneCorpo

// Hostile Takeover (corpo.md 10.4), run by Cyberbane's event engine (API/EventKinds.reds): the engine keeps the pin,
// the time to the minute, the holds (story, scenes, jobs) and the one event slot, places nothing until V is near and the
// time has come, and releases the group the handler hands back.
//
// Two corporations' security are set against each other, so they fight with or without V. On API level 3 both sides
// wait for V to pick one (Cyberbane's neutral groups): V stands with whichever side V does not shoot, and can even turn
// the job round and help the raiders. Before level 3 the side that asked V is on V's side from the start and the other
// is against V. If the holders fall while V is still there, V can finish the job.

public func CCTakeoverGoing() -> Int32 = 0
public func CCTakeoverHeld() -> Int32 = 1
public func CCTakeoverFell() -> Int32 = 2
public func CCTakeoverFinished() -> Int32 = 3

@if(ModuleExists("Cyberbane.Api2"))
public class CCTakeoverHandler extends CBEventKindHandler {
  public let city: wref<CCCity>;
  // The corporations, set by the director before it starts the event.
  public let holder: Int32;
  public let raider: Int32;
  private let m_hold: Int32;
  private let m_raid: Int32;
  private let m_paired: Bool;
  private let m_holdSeen: Bool;
  private let m_raidSeen: Bool;
  private let m_fell: Bool;
  private let m_outcome: Int32;
  // Which side V took: 1 the holders, 2 the raiders, 0 not yet.
  private let m_helped: Int32;

  private func Clear() -> Void {
    this.m_hold = 0;
    this.m_raid = 0;
    this.m_paired = false;
    this.m_holdSeen = false;
    this.m_raidSeen = false;
    this.m_fell = false;
    this.m_outcome = CCTakeoverGoing();
    this.m_helped = 0;
  }

  private func L3() -> ref<CCLevel3Base> {
    let c = this.city;
    return IsDefined(c) && IsDefined(c.core) ? c.core.l3 : new CCLevel3Base();
  }

  // Corpo sends its own text, from the side that holds the site; the engine's time is handed back for it.
  public func Announce(game: GameInstance, ev: ref<CBStreetEvent>) -> String {
    let c = this.city;
    if IsDefined(c) {
      c.eventFrom = ev.from;
    }
    return "";
  }

  public func Place(game: GameInstance, ev: ref<CBStreetEvent>) -> Int32 {
    this.Clear();
    let spec = new CBSpawnSpec();
    spec.faction = CCSecurityFaction(this.holder);
    spec.records = CCSecurity(this.holder);
    spec.count = CCConfig.TakeoverHolders();
    spec.place = CBApiPlaceAt();
    spec.at = ev.at;
    spec.onVsSide = true;
    spec.grade = CBApiGradeCrew();
    this.L3().MakeNeutral(spec);
    this.m_hold = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_hold <= 0 {
      return 0;   // the engine tries again a few ticks on
    }
    this.Raid(game, ev);
    CCLog.Info("A hostile takeover is under way.");
    return this.m_hold;
  }

  // The other side comes in from off to one side of the site, out of V's sight (Cyberbane places them).
  private func Raid(game: GameInstance, ev: ref<CBStreetEvent>) -> Void {
    let spec = new CBSpawnSpec();
    spec.faction = CCSecurityFaction(this.raider);
    spec.records = CCSecurity(this.raider);
    spec.count = CCConfig.TakeoverRaiders();
    spec.place = CBApiPlaceAt();
    spec.at = new Vector4(ev.at.X + 45.0, ev.at.Y - 30.0, ev.at.Z, 1.0);
    spec.onVsSide = false;
    spec.grade = CBApiGradeCrew();
    this.L3().MakeNeutral(spec);
    this.m_raid = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_raid > 0 {
      this.m_paired = CyberbaneAPI.SetGroupsHostile(game, this.m_hold, this.m_raid);
    }
  }

  public func Watch(game: GameInstance, ev: ref<CBStreetEvent>, handle: Int32) -> Bool {
    if this.m_raid <= 0 {
      this.Raid(game, ev);
      return false;
    }
    if !this.m_paired {
      this.m_paired = CyberbaneAPI.SetGroupsHostile(game, this.m_hold, this.m_raid);
    }
    this.ReadSides(game);
    let holdAlive = CyberbaneAPI.GroupAlive(game, this.m_hold);
    let raidAlive = CyberbaneAPI.GroupAlive(game, this.m_raid);
    if holdAlive > 0 {
      this.m_holdSeen = true;
    }
    if raidAlive > 0 {
      this.m_raidSeen = true;
    }
    if this.m_raidSeen && raidAlive == 0 {
      this.m_outcome = this.m_fell ? CCTakeoverFinished() : CCTakeoverHeld();
      return true;
    }
    if this.m_holdSeen && holdAlive == 0 {
      this.m_fell = true;
      // Lost, unless V is still there and fighting the other side.
      if !this.VNear(game, ev) || this.m_helped == 2 {
        this.m_outcome = CCTakeoverFell();
        return true;
      }
    }
    return false;
  }

  // Which side V took, once Cyberbane has decided it (level 3). Before level 3 V is with the holders by design.
  private func ReadSides(game: GameInstance) -> Void {
    let l3 = this.L3();
    if this.m_helped != 0 || !l3.Present() {
      return;
    }
    let hold = l3.SideTaken(game, this.m_hold);
    let raid = l3.SideTaken(game, this.m_raid);
    if hold == 1 || raid == 2 {
      this.m_helped = 1;
    }
    if raid == 1 || hold == 2 {
      this.m_helped = 2;
    }
  }

  public func Ended(game: GameInstance, ev: ref<CBStreetEvent>, placed: Bool) -> Void {
    let vThere = placed && this.VNear(game, ev);
    let outcome = this.m_fell && this.m_outcome == CCTakeoverGoing() ? CCTakeoverFell() : this.m_outcome;
    let helped = this.L3().Present() ? this.m_helped : (vThere ? 1 : 0);
    if this.m_raid > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_raid);
    }
    this.Clear();
    let c = this.city;
    if IsDefined(c) {
      c.TakeoverEnded(game, placed, outcome, vThere, helped, ev.at);
    }
  }

  // Start over: the other side's people go too (the engine takes the site's own).
  public func ReleaseAll(game: GameInstance) -> Void {
    if this.m_raid > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_raid);
    }
    this.Clear();
  }

  private func VNear(game: GameInstance, ev: ref<CBStreetEvent>) -> Bool {
    return Vector4.Distance(CCVPos(game), ev.at) <= CCConfig.TakeoverReach();
  }
}
