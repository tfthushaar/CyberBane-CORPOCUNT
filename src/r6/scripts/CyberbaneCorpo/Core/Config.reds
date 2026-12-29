module CyberbaneCorpo

// Every number Corpo tunes, in one place. Game times are in game seconds; the game clock runs about eight times real
// time. Tick counts are Cyberbane's settled ticks, about two real seconds each.
public abstract class CCConfig {
  public static func SecondsPerDay() -> Float = 86400.0
  public static func SecondsPerHour() -> Float = 3600.0

  // Ticks to wait before applying the head start to a playthrough Corpo meets with none recorded, so Cyberbane's own
  // first ticks (which may start the playthrough over) come first.
  public static func HeadStartWaitTicks() -> Int32 = 5
  // A fight is over for the corporations' books once no loss of theirs has come for this many ticks (20 s).
  public static func SettleQuietTicks() -> Int32 = 10
  // How often the tiers, the codes and the Hub are looked at, in ticks.
  public static func WatchEveryTicks() -> Int32 = 5
  // At most one corporation's text about its file per this many ticks, so a load never lands five at once.
  public static func TextGapTicks() -> Int32 = 30

  // ---- Liability (corpo.md 6) ----
  public static func LiabilityMax() -> Float = 100.0
  // Where each tier begins: Noticed, Flagged, Liability, Termination, Black budget.
  public static func TierNoticed() -> Float = 10.0
  public static func TierFlagged() -> Float = 25.0
  public static func TierLiability() -> Float = 45.0
  public static func TierTermination() -> Float = 65.0
  public static func TierBlack() -> Float = 85.0
  // What one of their people lost to V costs, and the most one fight can add.
  public static func LiabilityPerStaff() -> Float = 3.0
  public static func LiabilityFightCap() -> Float = 20.0
  // What MADMAX's signals cost a file (API level 3): per thousand eddies of a broken convoy's cargo; a black box sold to a
  // rival, given to the clans, or sent back (which lowers it); a border run past Militech; ten acres of a field crew
  // broken up in Biotechnica Flats.
  public static func LiabilityPerCargoK() -> Float = 1.0
  public static func LiabilityBoxSold() -> Float = 5.0
  public static func LiabilityBoxClans() -> Float = 4.0
  public static func LiabilityBoxReturned() -> Float = 5.0
  public static func LiabilityBorderRun() -> Float = 3.0
  public static func LiabilityPerFieldTen() -> Float = 1.5
  // How much fades in a game day (about a fifth of a tier), times the setting.
  public static func FadePerDay() -> Float = 4.0
  // The most one tick's fade may cover, so a long wait or sleep never jumps a week at once.
  public static func FadeMaxStep() -> Float = 86400.0
  // Before this Street Cred no department above Client Relations takes an interest (corpo.md 6.5): what V does can take
  // a file to Noticed and no further.
  public static func DeskStreetCred() -> Float = 30.0

  // The head start (corpo.md 6.4): a Corpo V is Flagged with Arasaka, a Nomad V Noticed with every corporation.
  public static func HeadStartCorpoArasaka() -> Float = 35.0
  public static func HeadStartNomad() -> Float = 15.0

  // ---- The desks (corpo.md 9) ----
  // What settling costs at each tier, before how deep into the tier V is (0.8 at its floor to 1.2 at its top).
  public static func SettlePrice(tier: Int32) -> Int32 {
    switch tier {
      case 1: return 1500;
      case 2: return 4000;
      case 3: return 8000;
      case 4: return 14000;
      case 5: return 20000;
      default: return 0;
    }
  }
  // With the partner code, settling costs this much of the price.
  public static func CodeDiscount() -> Float = 0.7
  // Settling writes off part of their hostility too: standing rises this much, never past neutral.
  public static func SettleStanding() -> Float = 8.0
  // The partner code comes with being Friendly with them (Cyberbane's own mark), and is rotated once V's file reaches
  // this tier.
  public static func CodeStanding() -> Float = 15.0
  public static func CodeRotateTier() -> Int32 = 3
  // A risk briefing's fee.
  public static func BriefingPrice() -> Int32 = 1000
  // How many Rivals a briefing names.
  public static func BriefingRivals() -> Int32 = 3
  // Cyberbane's marks for hostile and out-for-blood, which the Hub and the briefing read standing against.
  public static func PostureFriendly() -> Float = 15.0
  public static func PostureAllied() -> Float = 50.0
  public static func PostureHostile() -> Float = -30.0
  public static func PostureVendetta() -> Float = -70.0
  // Work offered to V needs V's file with them at this tier or below.
  public static func WorkMaxTier() -> Int32 = 2

  // ---- City events (corpo.md 10) ----
  // The first offer after V is known, and the gap after a job ends or is turned down (divided by How often).
  public static func JobFirstDelay() -> Float = 7200.0
  public static func JobGapSeconds() -> Float = 28800.0
  public static func JobDeclinedGap() -> Float = 10800.0
  public static func JobRetryGap() -> Float = 1800.0
  public static func JobLookEveryTicks() -> Int32 = 15
  // How long an offer by text waits for V's answer, and never closer to its start than the second: a job whose start is
  // nearer than that can no longer be made, so its question closes (City.reds, Run and OnAnswer).
  public static func JobAnswerWait() -> Float = 3600.0
  public static func JobAnswerLead() -> Float = 600.0
  // A broken courier's loot is laid where it stopped; tried again for this many ticks if V is not near enough yet.
  public static func LootRetryTicks() -> Int32 = 60
  public static func LootOwedMost() -> Int32 = 6

  // Data Courier: from the text to setting off, how long the job stays open after, and the pace on paper.
  public static func CourierLeadSeconds() -> Float = 1200.0
  public static func CourierWindowSeconds() -> Float = 5400.0
  public static func CourierSpeed() -> Float = 12.0
  // It waits at its start through the window, and Cyberbane is asked for it once V is this near (Cyberbane puts a convoy
  // on the road within 300 m). Past its window with V there, it is held this much longer, this many times. Once on the
  // road V has at least this long to stop it (game seconds; a real minute is 480).
  public static func CourierAskReach() -> Float = 280.0
  public static func CourierLateSeconds() -> Float = 3600.0
  public static func CourierLateWaits() -> Int32 = 2
  public static func CourierChaseSeconds() -> Float = 3600.0
  // On paper this far past its start it is off the ground CCConvoyGround checked: it goes back and is asked for again
  // this many ticks on.
  public static func ConvoyStartSlack() -> Float = 90.0
  public static func CourierAskAgainTicks() -> Int32 = 10
  // An event job lost to a load, while Cyberbane has another event on: asked for again this many ticks on, with at least
  // this much of its hours left (game seconds).
  public static func EventAskAgainTicks() -> Int32 = 20
  public static func EventWindowLeast() -> Float = 1800.0
  // How far round a start the ground is checked, as Cyberbane places a convoy's cars, how far along the route the second
  // look is taken, how many points it asks for, and how far up or down one may be.
  public static func ConvoyGroundNear() -> Float = 4.0
  public static func ConvoyGroundFar() -> Float = 60.0
  public static func ConvoyGroundAhead() -> Float = 75.0
  public static func ConvoyGroundPoints() -> Int32 = 16
  public static func ConvoyGroundLeast() -> Int32 = 6
  public static func ConvoyGroundStep() -> Float = 2.5
  // Where it sets off (metres from V, close enough to get there by the time) and how far away it is going.
  public static func CourierStartMin() -> Float = 250.0
  public static func CourierStartMax() -> Float = 900.0
  public static func CourierEndMin() -> Float = 1200.0
  public static func CourierEndMax() -> Float = 3500.0
  public static func CourierEndFromStart() -> Float = 900.0
  public static func CourierPay() -> Int32 = 3000
  public static func CourierLootTier() -> Int32 = 3
  // What the job does to the books: the courier's corporation counts the data lost, the one V worked for is pleased.
  public static func CourierLiability() -> Float = 8.0
  public static func CourierStanding() -> Float = 5.0
  public static func WorkDoneLiability() -> Float = 6.0

  // Hostile Takeover: when it starts, where, how many on each side, and what it does to the books.
  public static func TakeoverLeadSeconds() -> Float = 1200.0
  public static func TakeoverPlaceMin() -> Float = 300.0
  public static func TakeoverPlaceMax() -> Float = 1200.0
  public static func TakeoverHolders() -> Int32 = 3
  public static func TakeoverRaiders() -> Int32 = 4
  public static func TakeoverStanding() -> Float = 6.0
  public static func TakeoverFinishedStanding() -> Float = 3.0
  public static func TakeoverLiability() -> Float = 6.0
  public static func TakeoverLootTier() -> Int32 = 3
  // V counts as having been there when it ended this close to the place.
  public static func TakeoverReach() -> Float = 150.0
  // Without V, the side that asked holds the site this often.
  public static func TakeoverHeldChance() -> Float = 0.6

  // ---- Kills by who they were (API level 3): an officer or a rare costs more than a guard, an elite more again.
  public static func StaffWeightRare() -> Float = 1.5
  public static func StaffWeightElite() -> Float = 2.5

  // ---- The response (corpo.md 6.3 and 7; API level 3) ----
  // The price Legal puts on V, by tier (the family's ladder: 5,000 to 40,000).
  public static func BountyFor(tier: Int32) -> Int32 {
    switch tier {
      case 2: return 5000;
      case 3: return 10000;
      case 4: return 20000;
      case 5: return 40000;
      default: return 0;
    }
  }
  // City Center's shops charge V more for each tier of a file, at most this much a corporation.
  public static func PricePerTier() -> Float = 0.03
  public static func PriceDays() -> Float = 3.0
  // How long between two teams of one corporation, by tier, and how many people each brings.
  public static func TeamGap(tier: Int32) -> Float {
    if tier >= 5 { return 64800.0; }
    if tier == 4 { return 86400.0; }
    return 129600.0;
  }
  public static func TeamRecoveryCount() -> Int32 = 5
  public static func TeamSpecialCount() -> Int32 = 4
  public static func TeamHeavyCount() -> Int32 = 2
  public static func TeamLookEveryTicks() -> Int32 = 15
  // A team gives up once V is this far from where it was sent, for this many ticks, or once it has been out this long.
  public static func TeamLostDistance() -> Float = 600.0
  public static func TeamLostTicks() -> Int32 = 30
  public static func TeamMaxTicks() -> Int32 = 400
  // Teams beaten at Termination before an executive asks to meet (Bad for Business), and again after a no-show.
  public static func MeetingAfterTeams() -> Int32 = 6
  public static func MeetingRetryTeams() -> Int32 = 3
  // An Insurance Policy officer stays this long, and losing one costs the intern this much.
  public static func GuardTicks() -> Int32 = 150
  public static func GuardDocked() -> Int32 = 2500

  // ---- Programs (corpo.md 11; API level 3) ----
  public static func ProgramStreetCred() -> Float = 35.0
  // The first offer 0.1 to 0.4 of a day after the gates are first met at a look, a look every 6 hours: within a day.
  // The next, 4 days (to 1.4 times that) after one ended or went unanswered. The gap is the only roll: a 30% chance at
  // every look made the first offer days late ("Allied with Arasaka and never hired").
  public static func ProgramFirstDelay() -> Float = 86400.0
  public static func ProgramOfferGap() -> Float = 345600.0
  public static func ProgramLookSeconds() -> Float = 21600.0
  public static func ProgramOfferWait() -> Float = 86400.0
  public static func InternshipDays() -> Float = 7.0
  public static func InternshipPay() -> Int32 = 25000
  public static func InternshipLayer() -> Float = -15.0
  public static func InternshipRequestGap() -> Float = 129600.0
  public static func InternshipStanding() -> Float = 10.0
  public static func RetainerDays() -> Float = 7.0
  public static func RetainerPay() -> Int32 = 6000
  public static func RetainerJobGap() -> Float = 129600.0
  public static func RetainerMissesAllowed() -> Int32 = 2
  public static func RetainerBreakLiability() -> Float = 5.0
  // Severance: the exit interview comes this long after V resigns.
  public static func SeveranceDelay() -> Float = 86400.0
  // Leaving an internship sours the gangs that were already hostile a little more.
  public static func InternshipLeftHostile() -> Float = 3.0

  // ---- Whistleblowers (corpo.md 10.1) ----
  public static func WhistleLeadSeconds() -> Float = 1800.0
  public static func WhistleWindowSeconds() -> Float = 10800.0
  public static func WhistleGuards() -> Int32 = 2
  public static func WhistleReach() -> Float = 8.0
  public static func FilesToRival() -> Int32 = 6000
  public static func FilesToRivalPerStanding() -> Float = 40.0
  public static func FilesToOwner() -> Int32 = 2000
  public static func FilesLeakedLiability() -> Float = 10.0
  public static func FilesReturnedLiability() -> Float = 10.0
  public static func FilesStanding() -> Float = 5.0

  // ---- Bad for Business (corpo.md 10.6) ----
  public static func MeetingLeadSeconds() -> Float = 7200.0
  public static func MeetingWindowSeconds() -> Float = 21600.0
  public static func MeetingPay() -> Int32 = 20000
  public static func MeetingLootTier() -> Int32 = 5
  public static func MeetingAskReach() -> Float = 20.0
  public static func MeetingTeamCount() -> Int32 = 4

  // ---- Black sites (corpo.md 10.5) ----
  public static func BlackSiteTier() -> Int32 = 4
  public static func BlackSiteLeadSeconds() -> Float = 1800.0
  public static func BlackSiteWindowSeconds() -> Float = 14400.0
  public static func BlackSiteGuards() -> Int32 = 4
  public static func BlackSiteLootTier() -> Int32 = 5
  public static func BlackSiteOwnerLiability() -> Float = 8.0
  public static func BlackSiteRivalLiability() -> Float = 8.0

  // ---- Stock in the corporations (NCSE) ----
  // A shareholder's file grows a little slower; a significant one fades twice as fast; settling costs a holder less.
  public static func ShareRiseScale() -> Float = 0.9
  public static func ShareFadeScale() -> Float = 2.0
  public static func ShareSettleDiscount() -> Float = 0.8
  // A board member's standing with the corporation, as a layer kept on while the seat is held, and how rivals take it.
  public static func BoardLayer() -> Float = 40.0
  // Arasaka's standing with V while V works there (Arasaka Office Job).
  public static func OfficeJobLayer() -> Float = 25.0
  public static func BoardRivalLiability() -> Float = 10.0
  public static func SharesLookEveryTicks() -> Int32 = 10
  // Looks to wait for NCSE's market after a load before its stakes count as none (a look is about 20 s).
  public static func SharesWaitLooks() -> Int32 = 9

  // ---- Corp ground: posts (corpo.md 8; API level 5) ----
  public static func PostPeople() -> Int32 = 3
  public static func PostPeopleCityCenter() -> Int32 = 4
  public static func PostLookEveryTicks() -> Int32 = 5
  public static func PostNear() -> Float = 40.0
  public static func PostFar() -> Float = 260.0
  public static func PostLeaveDistance() -> Float = 350.0
  public static func PostPlaceTicks() -> Int32 = 60
  // A place that refused a post waits half an hour; one whose guards were all put down, two hours.
  public static func PostRetrySeconds() -> Float = 1800.0
  public static func PostQuietSeconds() -> Float = 7200.0
  // Squeezing a guard for the code: a fifth of the time, more with Street Cred, at most three in five; a refusal is
  // reported.
  public static func SqueezeBase() -> Float = 0.2
  public static func SqueezePerCred() -> Float = 0.004
  public static func SqueezeMost() -> Float = 0.6
  public static func SqueezeReported() -> Float = 3.0

  // ---- The Asset (corpo.md 23; API level 6) ----
  public static func TrustStart() -> Int32 = 50
  public static func TrustHigh() -> Int32 = 60
  public static func TrustDirtyBelow() -> Int32 = 30
  public static func TrustClean() -> Int32 = 6
  public static func TrustMessy() -> Int32 = 8
  public static func TrustFailed() -> Int32 = 10
  public static func ContractLookEveryTicks() -> Int32 = 20
  public static func ContractFirstDelay() -> Float = 86400.0
  public static func ContractChance() -> Float = 0.35
  public static func ContractLookGap() -> Float = 7200.0
  public static func ContractGap() -> Float = 43200.0
  public static func ContractAnswerWait() -> Float = 7200.0
  public static func ContractPlaceMin() -> Float = 500.0
  public static func ContractPlaceMax() -> Float = 1500.0
  public static func ContractLeadMin() -> Float = 1800.0
  public static func ContractLeadMax() -> Float = 3600.0
  public static func ContractWindow() -> Float = 10800.0
  public static func ContractLastHour() -> Float = 3600.0
  public static func ContractGrace() -> Float = 1800.0
  public static func ContractPlaceDistance() -> Float = 140.0
  public static func ContractEngageDistance() -> Float = 60.0
  public static func ContractEscapeDistance() -> Float = 450.0
  public static func ContractEscapeTicks() -> Int32 = 10
  public static func ContractSeenTicks() -> Int32 = 40
  public static func ContractPlaceEveryTicks() -> Int32 = 3
  // V at the place before they come: told after the first, and on a blind contract they come after the second. Trying to
  // put them there this long, V is told they are kept off the street.
  public static func ContractEarlyTicks() -> Int32 = 3
  public static func ContractHereTicks() -> Int32 = 60
  public static func ContractStallTicks() -> Int32 = 25
  // Once they are there V has at least this long (game seconds), and V at the place when the hours run out is given it
  // again, this many times.
  public static func ContractStaySeconds() -> Float = 3600.0
  public static func ContractLateWaits() -> Int32 = 2
  public static func ContractGuards() -> Int32 = 2
  public static func PayQuiet() -> Int32 = 6000
  public static func PayMessage() -> Int32 = 9000
  public static func PayAccident() -> Int32 = 7000
  public static func AccidentBonus() -> Int32 = 2000
  public static func PayLift() -> Int32 = 8000
  public static func SweepPerHead() -> Int32 = 1200
  public static func SweepPeople() -> Int32 = 4
  public static func CityCenterPay() -> Float = 1.25
  public static func IntelPrice() -> Int32 = 2000
  public static func LiftCarMin() -> Float = 300.0
  public static func LiftCarMax() -> Float = 900.0
  public static func LiftReach() -> Float = 20.0
  // A Lift's target this near V is being carried. On their feet this long, they were walking with V. How often Cyberbane is
  // asked to put them on their feet.
  public static func LiftCarryReach() -> Float = 6.0
  public static func LiftWalkedTicks() -> Int32 = 20
  public static func LiftAskEveryTicks() -> Int32 = 10
  public static func LiftTries() -> Int32 = 3
  public static func MessageRivalCool() -> Float = 4.0
  public static func AvengerChance() -> Float = 0.25
  public static func OtherAssetChance() -> Float = 0.25
  public static func OtherAssetRank() -> Int32 = 3
  public static func AssetKillLayer() -> Float = 15.0
  public static func CrewJobHours() -> Float = 6.0
  public static func HeatLiability() -> Float = 6.0
  public static func HeatStanding() -> Float = 4.0
  public static func HeatLayer() -> Float = 15.0
  public static func HeatDays() -> Float = 3.0
  public static func OpenMost() -> Int32 = 8
  public static func HoldDays() -> Float = 7.0
  public static func BurnDays() -> Float = 7.0
  public static func BurnBounty() -> Int32 = 15000
  public static func BurnForget() -> Int32 = 30000
  public static func PoachGap() -> Float = 432000.0
  public static func PoachRank() -> Int32 = 3
  public static func PoachLoyalty() -> Int32 = 55
  public static func PoachPrice() -> Int32 = 10000
  public static func CounterPrice() -> Int32 = 2000
  public static func CounterLoyalty() -> Int32 = 15
  public static func CleanForTitle() -> Int32 = 10
  public static func MessyForTitle() -> Int32 = 10
  public static func ClientForTitle() -> Int32 = 20

  // At most one offer V didn't ask for, from all of Corpo, per in-game hour (expansions.md 5.3).
  public static func OfferGapSeconds() -> Float = 3600.0

  // ---- City Freight (corpo.md 10.10): once V is infamous ----
  public static func FreightStreetCred() -> Float = 40.0
  public static func FreightPay() -> Int32 = 8000
  public static func FreightLootTier() -> Int32 = 4
  public static func FreightLiability() -> Float = 12.0
  public static func FreightGoods() -> Int32 = 6000

  // ---- The Audit (corpo.md 10.7; level 6) ----
  public static func AuditPeople() -> Int32 = 5
  public static func AuditPlaceFar() -> Float = 20000.0
  public static func AuditLeadSeconds() -> Float = 1800.0
  public static func AuditWindowSeconds() -> Float = 3600.0
  public static func AuditGap() -> Float = 259200.0
  public static func AuditLoyalty() -> Int32 = 5
  public static func AuditLiability() -> Float = 6.0
  public static func AuditFine() -> Int32 = 3000

  // ---- Checkpoints (corpo.md 8.3, on foot; level 5) ----
  public static func CheckpointPeople() -> Int32 = 3
  public static func CheckpointFee() -> Int32 = 1500
  public static func CheckpointReach() -> Float = 10.0
  public static func CheckpointLiability() -> Float = 2.0
  public static func CheckpointPaid() -> Float = 1.0

  // ---- Cleanup (corpo.md 10.9, redesigned; level 3) ----
  public static func CleanupGap() -> Float = 7200.0

  // ---- Report a competitor (corpo.md 9.1; level 3) ----
  public static func ReportPrice() -> Int32 = 3000
  public static func ReportDays() -> Float = 3.0
  public static func ReportLayer() -> Float = 15.0

  // ---- Money put into a corporation: once a game day each, up to the best standing there is ----
  public static func InvestPrice() -> Int32 = 10000
  public static func InvestStanding() -> Float = 5.0
  public static func StandingMax() -> Float = 100.0

  // ---- Security contracts: a corporation's own people for hire (level 8) ----
  public static func HirePeople() -> Int32 = 3
  // For each one V takes. An Allied corporation asks less and sends better people.
  public static func HirePrice(allied: Bool) -> Int32 { return allied ? 8000 : 10000; }
  public static func HireLoyalty(allied: Bool) -> Int32 { return allied ? 70 : 55; }
  // The fights behind them, by Cyberbane's crew ranks: 3 a Soldier, 7 a Veteran.
  public static func HireWins(allied: Bool) -> Int32 { return allied ? 7 : 3; }
  public static func HirePlaceMin() -> Float = 150.0
  public static func HirePlaceMax() -> Float = 1200.0
  public static func HireWindow() -> Float = 10800.0
  // Out of its hours with V this near, the contract stays open.
  public static func HireHereDistance() -> Float = 60.0
  // Before the next contract, after one V hired from and one V didn't (game seconds).
  public static func HireGap() -> Float = 86400.0
  public static func HireGapNone() -> Float = 10800.0
}
