module CyberbaneCorpo

// What Corpo remembers for as long as the game runs, across loads: a Codeware service, as Cyberbane keeps its content.
// Cyberbane's titles live that long too, so Corpo registers its own once a launch, never once a session.

public class CCLaunch extends ScriptableService {
  public let titlesRegistered: Bool;
  // NCSE, looked up once a launch (Market/Shares.reds).
  public let shares: ref<CCSharesProbe>;
  // Arasaka Office Job, the same way (Programs/OfficeJob.reds).
  public let officeJob: ref<CCOfficeJobProbe>;

  // The service container is gone during world transitions (sleep, fast travel, skipping time): nothing then.
  public static func Get() -> ref<CCLaunch> {
    let container = GameInstance.GetScriptableServiceContainer();
    return IsDefined(container) ? container.GetService(n"CyberbaneCorpo.CCLaunch") as CCLaunch : null;
  }
}
