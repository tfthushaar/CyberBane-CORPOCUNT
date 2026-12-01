module CyberbaneCorpo

// The Audit (corpo.md 10.7), run by Cyberbane's event engine, on API level 6. When V's crew holds a district with one of
// a corporation's places in it, the corporation sends its security to sweep the crew's corners for an hour, announced
// like a compliance notice. Be there and put them down, and the crew thinks the better of V for it; leave them to it, and
// the audit fines the crew's fund and the crew's people take it badly.

// The id Cyberbane's turf map holds V's crew under (what TurfHolder answers for a district the crew holds). It is not in
// Cyberbane's README, so it is named once, here; Cyberbane is no longer changed for the expansions after 2.9.0.
public func CCCrewTurf() -> CName = n"CB_Crew"

// The districts with a corporate place in them (corpo.md 4.2) a crew can hold, and whose place it is: Arasaka's in Watson
// (the waterfront) and Santo Domingo (the Arroyo warehouse), Petrochem's in Westbrook (the Charter Hill power plant).
// City Center is the corporations' own ground and no crew can hold it.
public func CCAuditDistricts() -> array<CName> {
  return [n"Watson", n"SantoDomingo", n"Westbrook"];
}

public func CCAuditCorp(district: CName) -> Int32 {
  return Equals(district, n"Westbrook") ? CCCorpPetrochem() : CCCorpArasaka();
}

@if(ModuleExists("Cyberbane.Api2"))
public class CCAuditHandler extends CBEventKindHandler {
  public let city: wref<CCCity>;
  // The corporation doing the audit, set by the director.
  public let corp: Int32;
  private let m_seen: Bool;
  private let m_beaten: Bool;

  public func Announce(game: GameInstance, ev: ref<CBStreetEvent>) -> String {
    let c = this.city;
    if IsDefined(c) {
      c.eventFrom = ev.from;
    }
    return "";
  }

  public func Place(game: GameInstance, ev: ref<CBStreetEvent>) -> Int32 {
    this.m_seen = false;
    this.m_beaten = false;
    let spec = new CBSpawnSpec();
    spec.faction = CCCorpFaction(this.corp);
    spec.records = CCSecurity(this.corp);
    spec.count = CCConfig.AuditPeople();
    spec.place = CBApiPlaceAt();
    spec.at = ev.at;
    spec.onVsSide = false;
    spec.grade = CBApiGradeCrew();
    let handle = CyberbaneAPI.RequestGroup(game, spec);
    if handle > 0 {
      CCLog.Info("An audit team is sweeping the crew's corners.");
    }
    return Max(handle, 0);
  }

  public func Watch(game: GameInstance, ev: ref<CBStreetEvent>, handle: Int32) -> Bool {
    let alive = CyberbaneAPI.GroupAlive(game, handle);
    if alive > 0 {
      this.m_seen = true;
    }
    if this.m_seen && alive == 0 {
      this.m_beaten = true;
      return true;
    }
    return false;
  }

  public func Ended(game: GameInstance, ev: ref<CBStreetEvent>, placed: Bool) -> Void {
    let beaten = this.m_beaten;
    this.m_seen = false;
    this.m_beaten = false;
    let c = this.city;
    if IsDefined(c) {
      c.AuditEnded(game, placed, beaten);
    }
  }
}
