module CyberbaneCorpo

// Whistleblower Run (corpo.md 10.1), run by Cyberbane's event engine, on API level 3.
//
// One of a corporation's security officers walks to a handoff with two hired guns, carrying files. The officer waits for
// V to pick a side (a neutral group of Cyberbane's); the guns are against V. With the guns down, V only has to reach the
// officer to take the files; hurt the officer and they turn on V, and the files come off the body instead. An officer
// still standing when V leaves with the files was let walk: Corpo/Exodus tells MADMAX somebody needs out of the city.

@if(ModuleExists("Cyberbane.Api2"))
public class CCWhistleHandler extends CBEventKindHandler {
  public let city: wref<CCCity>;
  // The corporation whose files they are, and the one that tipped V off; set by the director.
  public let owner: Int32;
  public let buyer: Int32;
  private let m_whistle: Int32;
  private let m_guns: Int32;
  private let m_whistleSeen: Bool;
  private let m_gunsSeen: Bool;
  private let m_taken: Bool;
  private let m_spared: Bool;

  private func Clear() -> Void {
    this.m_whistle = 0;
    this.m_guns = 0;
    this.m_whistleSeen = false;
    this.m_gunsSeen = false;
    this.m_taken = false;
    this.m_spared = false;
  }

  private func L3() -> ref<CCLevel3Base> {
    let c = this.city;
    return IsDefined(c) && IsDefined(c.core) ? c.core.l3 : new CCLevel3Base();
  }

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
    spec.faction = n"";
    let records: array<TweakDBID>;
    ArrayPush(records, CCOfficer());
    spec.records = records;
    spec.count = 1;
    spec.place = CBApiPlaceAt();
    spec.at = ev.at;
    spec.grade = CBApiGradeCrew();
    if !this.L3().MakeNeutral(spec) {
      return 0;   // never placed without a side to wait on; the director only offers this on level 3
    }
    this.m_whistle = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_whistle <= 0 {
      return 0;
    }
    this.Guns(game, ev);
    CCLog.Info("A whistleblower is walking to a handoff.");
    return this.m_whistle;
  }

  private func Guns(game: GameInstance, ev: ref<CBStreetEvent>) -> Void {
    let spec = new CBSpawnSpec();
    spec.faction = n"";
    spec.records = CCHiredGuns();
    spec.count = CCConfig.WhistleGuards();
    spec.place = CBApiPlaceAt();
    spec.at = new Vector4(ev.at.X + 5.0, ev.at.Y + 3.0, ev.at.Z, 1.0);
    spec.onVsSide = false;
    spec.grade = CBApiGradeCrew();
    this.m_guns = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_guns > 0 {
      CyberbaneAPI.SetGroupsNeutral(game, this.m_whistle, this.m_guns);
    }
  }

  public func Watch(game: GameInstance, ev: ref<CBStreetEvent>, handle: Int32) -> Bool {
    if this.m_guns <= 0 {
      this.Guns(game, ev);
      return false;
    }
    let whistleAlive = CyberbaneAPI.GroupAlive(game, this.m_whistle);
    let gunsAlive = CyberbaneAPI.GroupAlive(game, this.m_guns);
    if whistleAlive > 0 {
      this.m_whistleSeen = true;
    }
    if gunsAlive > 0 {
      this.m_gunsSeen = true;
    }
    let near = Vector4.Distance(CCVPos(game), ev.at) <= CCConfig.WhistleReach() * 1.5;
    let gunsDown = this.m_gunsSeen && gunsAlive == 0;
    let officerDown = this.m_whistleSeen && whistleAlive == 0;
    if near && (gunsDown || officerDown) {
      this.m_taken = true;
      this.m_spared = whistleAlive > 0 && this.L3().SideTaken(game, this.m_whistle) != 2;
      return true;
    }
    return false;
  }

  public func Ended(game: GameInstance, ev: ref<CBStreetEvent>, placed: Bool) -> Void {
    let taken = this.m_taken;
    let spared = this.m_spared;
    if this.m_guns > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_guns);
    }
    this.Clear();
    let c = this.city;
    if IsDefined(c) {
      c.WhistleEnded(game, placed, taken, spared);
    }
  }

  public func ReleaseAll(game: GameInstance) -> Void {
    if this.m_guns > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_guns);
    }
    this.Clear();
  }
}
