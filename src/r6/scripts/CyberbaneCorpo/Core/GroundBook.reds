module CyberbaneCorpo

// The save of Report a competitor (corpo.md 9.1) and the Audit (10.7): a book of its own, so it never touches another's
// save. Persistent CName, Int32 and Float only.

public class CCGroundBook extends ScriptableSystem {
  // The competitor a corporation was paid to lean on: who paid (plus one, 0 for none), the gang, the posture layer's
  // handle and when it lifts.
  private persistent let m_reportCorp: Int32;
  private persistent let m_reportGang: CName;
  private persistent let m_reportLayer: Int32;
  private persistent let m_reportUntil: Float;
  // The next time a corporation may audit the crew.
  private persistent let m_auditNextAt: Float;

  public static func Get(game: GameInstance) -> ref<CCGroundBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneCorpo.CCGroundBook") as CCGroundBook : null;
  }

  public func Clear() -> Void {
    this.EndReport();
    this.m_auditNextAt = 0.0;
  }

  public func Reporting(now: Float) -> Bool { return this.m_reportCorp > 0 && now < this.m_reportUntil; }
  public func ReportCorp() -> Int32 { return this.m_reportCorp - 1; }
  public func ReportGang() -> CName { return this.m_reportGang; }
  public func ReportLayer() -> Int32 { return this.m_reportLayer; }
  public func ReportUntil() -> Float { return this.m_reportUntil; }
  public func Report(corp: Int32, gang: CName, layer: Int32, until: Float) -> Void {
    this.m_reportCorp = corp + 1;
    this.m_reportGang = gang;
    this.m_reportLayer = layer;
    this.m_reportUntil = until;
  }
  public func EndReport() -> Void {
    this.m_reportCorp = 0;
    this.m_reportGang = n"";
    this.m_reportLayer = 0;
    this.m_reportUntil = 0.0;
  }

  public func AuditNextAt() -> Float { return this.m_auditNextAt; }
  public func SetAuditNextAt(t: Float) -> Void { this.m_auditNextAt = t; }
}
