module CyberbaneCorpo

// Corpo's own page in Mod Settings, "CyberBane Corpo". Mod Settings finds this class by its annotations; CCSystem makes
// one each session and registers it (Core/Bridge.reds, only when Mod Settings is installed). Without Mod Settings every
// value is its default. Each setting is one block, its annotations straight above its field: an annotation binds to the
// next field declared, so nothing may ever be put between them. Mod Settings keeps a value by its field's name, so a
// default that has to change for existing installs needs a new name.
//
// Cyberbane's own switches still apply on top of these: its master switch, Where messages go, How much you hear, Before
// you're known and the faction switches. Freeze reputation stops the standing changes Corpo asks for; Liability is
// Corpo's own and has no read of that switch yet.

public class CCSettings {
  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Enabled")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Enabled-Desc")
  public let enabled: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Texts")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Texts-Desc")
  public let texts: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-HubFile")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-HubFile-Desc")
  public let hubFile: Bool = false;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Asset")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Asset-Desc")
  public let asset: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Posts")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Posts-Desc")
  public let posts: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-CorpGround")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-CorpGround-Desc")
  public let corpGround: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Ledger")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-FadeRate")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-FadeRate-Desc")
  @runtimeProperty("ModSettings.step", "0.25")
  @runtimeProperty("ModSettings.min", "0.5")
  @runtimeProperty("ModSettings.max", "2.0")
  public let fadeRate: Float = 1.0;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Ledger")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-SmallCorps")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-SmallCorps-Desc")
  public let smallCorps: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Ledger")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Shares")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Shares-Desc")
  public let shares: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Response")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Teams")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Teams-Desc")
  public let teams: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Response")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Heavy")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Heavy-Desc")
  public let heavy: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Response")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Legal")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Legal-Desc")
  public let legal: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Response")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Prices")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Prices-Desc")
  public let prices: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Desks")
  @runtimeProperty("ModSettings.category.order", "4")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-CustomerService")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-CustomerService-Desc")
  public let customerService: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Desks")
  @runtimeProperty("ModSettings.category.order", "4")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Programs")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Programs-Desc")
  public let programs: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Events")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Events")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Events-Desc")
  public let events: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Events")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-EventsOften")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-EventsOften-Desc")
  @runtimeProperty("ModSettings.step", "0.25")
  @runtimeProperty("ModSettings.min", "0.25")
  @runtimeProperty("ModSettings.max", "3.0")
  public let eventsOften: Float = 1.0;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Events")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Couriers")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Couriers-Desc")
  public let couriers: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Events")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Takeovers")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Takeovers-Desc")
  public let takeovers: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Events")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Whistles")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Whistles-Desc")
  public let whistles: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Events")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-BlackSites")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-BlackSites-Desc")
  public let blackSites: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Events")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Meetings")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Meetings-Desc")
  public let meetings: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Events")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Freight")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Freight-Desc")
  public let freight: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Events")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Audits")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Audits-Desc")
  public let audits: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane Corpo")
  @runtimeProperty("ModSettings.category", "CyberbaneCorpo-Settings-Category-Events")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.displayName", "CyberbaneCorpo-Settings-Checkpoints")
  @runtimeProperty("ModSettings.description", "CyberbaneCorpo-Settings-Checkpoints-Desc")
  public let checkpoints: Bool = true;
}
