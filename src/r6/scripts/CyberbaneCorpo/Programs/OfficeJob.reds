module CyberbaneCorpo

// Arasaka Office Job, another mod: V applies at Arasaka and works shifts there. Read by reflection, so nothing of it has
// to be installed. Only its saved employment state is read, never its functions: GetEffectiveState hires or clears V as
// it goes, and that is its business, not ours.
//
// While V is on its payroll (employed or on probation) Arasaka treats V as one of its own: the Careers page says so,
// Human Resources offers V nothing of Corpo's, nothing of Arasaka's is sent against V and V is offered no work against
// it (CCCore.Inside), and a layer on Arasaka's posture is kept on.

public func CCOfficeJobSystem() -> CName = n"ArasakaOfficeJob.ArasakaEmploymentSystem"

// Its states, as it numbers them (ArasakaEmploymentState).
public func CCOfficeNone() -> Int32 = 0
public func CCOfficePending() -> Int32 = 1
public func CCOfficeEmployed() -> Int32 = 2
public func CCOfficeProbation() -> Int32 = 3
public func CCOfficeFired() -> Int32 = 4

public class CCOfficeJobProbe {
  public let state: Int32;   // 0 not looked yet, 1 readable, 2 not installed or not the shape read here
  public let field: ref<ReflectionProp>;
}

// Looked for once a launch.
func CCOfficeJobResolve() -> ref<CCOfficeJobProbe> {
  let launch = CCLaunch.Get();
  if !IsDefined(launch) {
    return null;
  }
  if !IsDefined(launch.officeJob) {
    launch.officeJob = new CCOfficeJobProbe();
  }
  let probe = launch.officeJob;
  if probe.state != 0 {
    return probe;
  }
  probe.state = 2;
  let type = Reflection.GetClass(CCOfficeJobSystem());
  if !IsDefined(type) {
    return probe;
  }
  let field = type.GetProperty(n"m_state");
  let kind = IsDefined(field) ? field.GetType() : null;
  if IsDefined(kind) && Equals(kind.GetName(), n"Int32") {
    probe.field = field;
    probe.state = 1;
    CCLog.Info("Arasaka Office Job found: a job at Arasaka counts with the corporation.");
  } else {
    CCLog.Info("Arasaka Office Job found, but its employment state could not be read (m_state is missing or changed), so it counts for nothing here.");
  }
  return probe;
}

// V's state with Arasaka's office, CCOfficeNone() without the mod.
public func CCReadOfficeJob(game: GameInstance) -> Int32 {
  let probe = CCOfficeJobResolve();
  let container = GameInstance.GetScriptableSystemsContainer(game);
  if !IsDefined(probe) || probe.state != 1 || !IsDefined(container) {
    return CCOfficeNone();
  }
  let system = container.Get(CCOfficeJobSystem());
  if !IsDefined(system) {
    return CCOfficeNone();
  }
  let state = FromVariant<Int32>(probe.field.GetValue(ToVariant(system)));
  return state >= CCOfficeNone() && state <= CCOfficeFired() ? state : CCOfficeNone();
}

@if(ModuleExists("Cyberbane.Api2"))
public class CCOfficeJob {
  public let core: wref<CCCore>;
  // As last read, this session.
  private let m_state: Int32;

  public func State() -> Int32 { return this.m_state; }

  // On the payroll: employed, or on probation.
  public func Held() -> Bool {
    return this.m_state == CCOfficeEmployed() || this.m_state == CCOfficeProbation();
  }

  // Read with the board's look (Market/Board.reds), not every tick.
  public func Tick(game: GameInstance, ticks: Int32) -> Void {
    let c = this.core;
    if ticks % CCConfig.SharesLookEveryTicks() != 1 {
      return;
    }
    let was = this.m_state;
    this.m_state = c.CorpOn(game, CCCorpArasaka()) ? CCReadOfficeJob(game) : CCOfficeNone();
    let book = CCOfficeBook.Get(game);
    if IsDefined(book) {
      if this.Held() {
        this.KeepLayer(game, book);
      } else {
        this.DropLayer(game, book);
      }
    }
    if this.m_state != was {
      CCLog.Info(s"Arasaka Office Job: V's state there is now \(this.m_state) (was \(was)).");
      c.hub.Refresh(game);
    }
  }

  // Arasaka's people treat V as staff: a layer on its posture, renewed while V is on the payroll, never two at once.
  private func KeepLayer(game: GameInstance, book: ref<CCOfficeBook>) -> Void {
    let c = this.core;
    let now = CCGameSeconds(game);
    let handle = book.Layer();
    if handle > 0 && book.Until() - now > CCConfig.SecondsPerDay() {
      return;
    }
    if handle > 0 {
      c.l3.RemoveLayer(game, handle);
    }
    let until = now + 3.0 * CCConfig.SecondsPerDay();
    let fresh = c.l3.AddLayer(game, CCCorpFaction(CCCorpArasaka()), CCConfig.OfficeJobLayer(), until, n"CyberbaneCorpo-Layer-Staff");
    book.SetLayer(fresh, fresh > 0 ? until : 0.0);
  }

  private func DropLayer(game: GameInstance, book: ref<CCOfficeBook>) -> Void {
    if book.Layer() > 0 {
      this.core.l3.RemoveLayer(game, book.Layer());
      book.SetLayer(0, 0.0);
    }
  }

  // Where V stands with Arasaka's office, for the Careers page; "" when there is nothing to say.
  public func CareerLine() -> String {
    let s = this.m_state;
    if s == CCOfficeEmployed() { return CCT(n"CyberbaneCorpo-Site-CareersStaff"); }
    if s == CCOfficeProbation() { return CCT(n"CyberbaneCorpo-Site-CareersStaffProbation"); }
    if s == CCOfficePending() { return CCT(n"CyberbaneCorpo-Site-CareersStaffPending"); }
    if s == CCOfficeFired() { return CCT(n"CyberbaneCorpo-Site-CareersStaffFired"); }
    return "";
  }
}

// The save of the staff layer: a book of its own, so it never touches another's save. Kept so a load renews the one
// layer instead of laying a second over it.
public class CCOfficeBook extends ScriptableSystem {
  private persistent let m_layer: Int32;
  private persistent let m_until: Float;

  public static func Get(game: GameInstance) -> ref<CCOfficeBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneCorpo.CCOfficeBook") as CCOfficeBook : null;
  }

  public func Clear() -> Void {
    this.m_layer = 0;
    this.m_until = 0.0;
  }

  public func Layer() -> Int32 { return this.m_layer; }
  public func Until() -> Float { return this.m_until; }
  public func SetLayer(handle: Int32, until: Float) -> Void {
    this.m_layer = handle;
    this.m_until = until;
  }
}
