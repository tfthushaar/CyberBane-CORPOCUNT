module CyberbaneCorpo

// What Corpo asks of Cyberbane's extension API level 3 (Cyberbane 2.8.1), behind one object.
//
// The base answers as an older Cyberbane would: nothing held, nothing frozen, no claim, no price on V, no layers. The
// guarded class below it makes the real calls when module Cyberbane.Api3 is in the build, and Core/Bridge.reds hands the
// core whichever one exists. The base names no Cyberbane type, so it compiles on any install; where a call needs one of
// Cyberbane's objects it is passed as IScriptable and cast inside the guarded class.

public class CCLevel3Base {
  public func Present() -> Bool { return false; }
  // Signals to the rest of the family (expansions.md 6).
  public func Emit(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {}
  // Cyberbane's own clocks stand still: the story on stage, a load or menu, V down.
  public func ClockHeld(game: GameInstance) -> Bool { return false; }
  // Cyberbane's posture for a faction, layers included; -1 when it can't be asked.
  public func Posture(game: GameInstance, faction: CName) -> Int32 { return -1; }
  public func Frozen() -> Bool { return false; }
  public func SetCardOrder(card: ref<IScriptable>, order: Int32) -> Void {}
  // A group spec made to wait for V to pick a side. False when that can't be done.
  public func MakeNeutral(spec: ref<IScriptable>) -> Bool { return false; }
  // 0 no side yet, 1 V stood with the group, 2 V fought it.
  public func SideTaken(game: GameInstance, group: Int32) -> Int32 { return 0; }
  public func Claim(game: GameInstance, faction: CName) -> Bool { return false; }
  public func Release(game: GameInstance, faction: CName) -> Void {}
  public func PostBounty(game: GameInstance, payer: CName, amount: Int32, reasonKey: CName) -> Bool { return false; }
  public func CancelBounty(game: GameInstance, payer: CName) -> Bool { return false; }
  // Who has a price on V now (n"" for nobody), and how much.
  public func BountyBy(game: GameInstance) -> CName { return n""; }
  public func BountyAmount(game: GameInstance) -> Int32 { return 0; }
  public func AddPriceFactor(game: GameInstance, key: CName, factor: Float, until: Float) -> Int32 { return 0; }
  public func RemovePriceFactor(game: GameInstance, handle: Int32) -> Void {}
  public func AddLayer(game: GameInstance, faction: CName, delta: Float, until: Float, reasonKey: CName) -> Int32 { return 0; }
  public func RemoveLayer(game: GameInstance, handle: Int32) -> Void {}
  public func OfferCorpWork(game: GameInstance, faction: CName) -> Bool { return false; }
  public func SlotBusy(game: GameInstance) -> Bool { return false; }
  // An event with a window of its own. Only asked when Present(); the core falls back to level 2's StartEventFrom.
  public func StartEventFor(game: GameInstance, kind: CName, side: CName, at: Vector4, inSeconds: Float, sender: CName,
                            window: Float) -> Bool { return false; }
  public func EndEvent(game: GameInstance, kind: CName) -> Bool { return false; }
  public func RegisterTitles(game: GameInstance) -> Void {}
  public func UnlockTitle(game: GameInstance, id: CName) -> Bool { return false; }
  // Where V is, as the game's district name ("ArasakaWaterfront_KonpekiPlaza"); n"" when it can't be asked.
  public func PlaceId(game: GameInstance) -> CName { return n""; }
  // Fast-travel points inside one of the game's districts, between two distances from V. How many were found.
  public func FindPlacesIn(game: GameInstance, placeId: CName, near: Float, far: Float, out positions: array<Vector4>,
                           out names: array<String>) -> Int32 { return 0; }

  // ---- Level 5 (Cyberbane 2.8.3): the real calls are in Core/Level5.reds ----------------------------------------

  public func Level5() -> Bool { return false; }
  // Takes back the question waiting in a contact's thread: its answers neither show nor cost anything.
  public func Withdraw(game: GameInstance, sender: CName, token: Int32) -> Bool { return false; }
  // Keeps a faction off Cyberbane's Gangs list while Partner Net shows it, or puts it back.
  public func SetListed(game: GameInstance, id: CName, listed: Bool) -> Void {}
  // A bodyguard following V, the group's handle; 0 when it can't be asked.
  public func Escort(game: GameInstance, record: TweakDBID, untilFightEnds: Bool) -> Int32 { return 0; }
  public func EscortActive(game: GameInstance, handle: Int32) -> Bool { return false; }
  public func ReleaseEscort(game: GameInstance, handle: Int32) -> Bool { return false; }
  // People standing at a place, neutral to V, the group's handle; 0 when it can't be asked.
  public func Post(game: GameInstance, faction: CName, at: Vector4, count: Int32, records: array<TweakDBID>) -> Int32 {
    return 0;
  }
  public func ReleasePost(game: GameInstance, handle: Int32) -> Void {}
  // A line of Corpo's in street talk, with anybody; `owner` (the posts or a security contract) decides when it shows and
  // what is said back.
  public func Topic(game: GameInstance, lineKey: CName, token: Int32, owner: ref<IScriptable>) -> Bool { return false; }

  // ---- Level 6 (Cyberbane 2.9.0): the real calls are in Core/Level6.reds ----------------------------------------

  public func Level6() -> Bool { return false; }
  // A Rival of Cyberbane's own life for a faction; its id, 0 when refused.
  public func MakeRival(game: GameInstance, faction: CName, record: TweakDBID, rank: Int32) -> Int32 { return 0; }
  public func PromoteRival(game: GameInstance, id: Int32) -> Bool { return false; }
  public func RetireRival(game: GameInstance, id: Int32) -> Bool { return false; }
  public func HoldPlace(game: GameInstance, rivalId: Int32, at: Vector4, nameKey: CName, days: Float) -> Bool { return false; }
  public func ReleaseHold(game: GameInstance, rivalId: Int32) -> Bool { return false; }
  public func HoldActive(game: GameInstance, rivalId: Int32) -> Bool { return false; }
  // The point brought down to the street (never a rooftop); false when it can't be.
  public func OnStreet(game: GameInstance, at: Vector4, out ground: Vector4) -> Bool {
    ground = at;
    return false;
  }
  // Cyberbane's district id at a point, n"" when it can't be asked.
  public func DistrictAt(game: GameInstance, at: Vector4) -> CName { return n""; }
  public func SetHolder(game: GameInstance, district: CName, holder: CName, labelKey: CName) -> Bool { return false; }
  public func ClearHolder(game: GameInstance, district: CName) -> Bool { return false; }
  // Who Cyberbane says holds a district, and a faction's share of it (Cyberbane 2.9.0): nobody, and none, before that.
  public func TurfHolder(game: GameInstance, district: CName) -> CName { return n""; }
  public func TurfShareOf(game: GameInstance, district: CName, faction: CName) -> Float { return 0.0; }
  public func CrewOn() -> Bool { return false; }
  public func CrewIds(game: GameInstance) -> array<Int32> {
    let none: array<Int32>;
    return none;
  }
  public func CrewName(game: GameInstance, id: Int32) -> String { return ""; }
  public func CrewRank(game: GameInstance, id: Int32) -> Int32 { return 0; }
  public func CrewLoyalty(game: GameInstance, id: Int32) -> Int32 { return 0; }
  public func CrewFaction(game: GameInstance, id: Int32) -> CName { return n""; }
  public func CrewFree(game: GameInstance, id: Int32) -> Bool { return false; }
  public func CrewLoyaltyBy(game: GameInstance, id: Int32, delta: Int32) -> Bool { return false; }
  // One of Corpo's jobs for V's crew; the member's id, 0 when nobody could go.
  public func CrewJob(game: GameInstance, client: CName, hours: Float, pay: Int32, odds: Float) -> Int32 { return 0; }
  // 1 they took the offer and left, 0 they turned it down, -1 nobody to ask.
  public func Headhunt(game: GameInstance, id: Int32, faction: CName, price: Int32) -> Int32 { return -1; }
  public func CrewFundAdd(game: GameInstance, amount: Int32) -> Bool { return false; }
  public func CrewFund(game: GameInstance) -> Int32 { return 0; }
  // Eddies to V on Cyberbane's reward scale, and from V all or nothing; Corpo's own transfers before level 6.
  public func PayV(game: GameInstance, amount: Int32) -> Int32 {
    CCPay(game, amount);
    return Max(amount, 0);
  }
  public func ChargeV(game: GameInstance, amount: Int32) -> Bool { return CCTake(game, amount); }
  // How one of V's kills or knockdowns went, by the body; false when Cyberbane has no report of it.
  public func KillReport(game: GameInstance, body: EntityID, out witnessed: Bool, out stealth: Bool, out lethal: Bool,
                         out method: Int32) -> Bool { return false; }
  // Corpo's intel on one corporation's people (Core/Level6.reds, CCIntel), answered by `asset`.
  public func Intel(game: GameInstance, faction: CName, asset: ref<IScriptable>) -> Bool { return false; }
  public func Headline(game: GameInstance, key: CName, faction: CName) -> Bool { return false; }
  // Goods V carries and sells through Cyberbane's own talk.
  public func Goods(game: GameInstance, owner: CName, worth: Int32) -> Bool { return false; }
  public func SayAloud(game: GameInstance, speaker: EntityID, text: String) -> Bool { return false; }
  // Bianca V, the corporations' middleman: a line in her words, and a corporation's passed on by her.
  public func FromHandler(game: GameInstance, text: String) -> Bool { return false; }
  public func RelayFrom(game: GameInstance, corp: CName, text: String) -> Bool { return false; }
  public func PinWith(game: GameInstance, captionKey: CName, lineKey: CName, pos: Vector4, until: Float) -> Int32 { return 0; }
  public func OnBar(game: GameInstance, body: EntityID, labelKey: CName) -> Bool { return false; }
  public func HomeGround(game: GameInstance) -> Bool { return false; }

  // ---- Level 8 (Cyberbane 3.0.9): the real calls are in Core/Level8.reds ----------------------------------------

  public func Level8() -> Bool { return false; }
  // Level 9: V in a fight V took a side in, or just out of one (Cyberbane sends nobody else then, Response waits too).
  public func Level9() -> Bool { return false; }
  public func InSidedFight(game: GameInstance) -> Bool { return false; }
  // Level 10 (Cyberbane 3.2.0, Core/Level10.reds): Skip Time for something V came early for, taken down by its source;
  // a convoy of Corpo's in the player's words for the Hub ("" when it can't be asked).
  public func Level10() -> Bool { return false; }
  public func OfferSkipTime(game: GameInstance, source: CName, at: Float, why: String, where: Vector4, reach: Float) -> Void {}
  public func WithdrawSkipTime(game: GameInstance, source: CName) -> Void {}
  public func ConvoyStateLine(game: GameInstance, handle: Int32) -> String { return ""; }
  // Level 11 (Cyberbane 3.2.1, Core/Level11.reds): how one of Corpo's people is by their body (0 gone, 1 standing, 2 down
  // and breathing, 3 dead, 4 out of the world; -1 when it can't be asked), and letting that body go out of V's sight.
  public func Level11() -> Bool { return false; }
  public func BodyState(game: GameInstance, body: EntityID, out at: Vector4) -> Int32 { return -1; }
  public func LetBodyGo(game: GameInstance, body: EntityID) -> Bool { return true; }
  // Why nobody can join V's crew now, "" when there is room.
  public func CrewNoRoomWhy(game: GameInstance) -> String { return ""; }
  // A page of the guide on Cyberbane's Hub, under Corpo's chapter, with a button to `card` (n"" for none).
  public func GuidePage(game: GameInstance, nameKey: CName, textKey: CName, card: CName) -> Void {}
  // One of a group of Corpo's joins V's crew as they stand there; the member's id, 0 when they can't.
  public func Hire(game: GameInstance, group: Int32, body: EntityID, loyalty: Int32, wins: Int32) -> Int32 { return 0; }
  // How many buttons one of Corpo's cards shows on the Hub.
  public func CardActions() -> Int32 { return 3; }
}

@if(ModuleExists("Cyberbane.Api3"))
public class CCLevel3 extends CCLevel3Base {
  public func Present() -> Bool { return true; }

  public func Emit(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
    CyberbaneAPI.Emit(game, name, faction, value);
  }

  public func ClockHeld(game: GameInstance) -> Bool {
    return CyberbaneAPI.ClockHeld(game);
  }

  public func Posture(game: GameInstance, faction: CName) -> Int32 {
    return CyberbaneAPI.PostureOf(game, faction);
  }

  public func Frozen() -> Bool {
    return CyberbaneAPI.ReputationFrozen();
  }

  public func SetCardOrder(card: ref<IScriptable>, order: Int32) -> Void {
    let spec = card as CBHubCardSpec;
    if IsDefined(spec) {
      spec.order = order;
    }
  }

  public func MakeNeutral(spec: ref<IScriptable>) -> Bool {
    let s = spec as CBSpawnSpec;
    if !IsDefined(s) {
      return false;
    }
    s.onVsSide = false;
    s.neutralToV = true;
    return true;
  }

  public func SideTaken(game: GameInstance, group: Int32) -> Int32 {
    return CyberbaneAPI.GroupSideTaken(game, group);
  }

  public func Claim(game: GameInstance, faction: CName) -> Bool {
    return CyberbaneAPI.ClaimFaction(game, faction);
  }

  public func Release(game: GameInstance, faction: CName) -> Void {
    CyberbaneAPI.ReleaseFaction(game, faction);
  }

  public func PostBounty(game: GameInstance, payer: CName, amount: Int32, reasonKey: CName) -> Bool {
    return CyberbaneAPI.PostBounty(game, payer, amount, reasonKey);
  }

  public func CancelBounty(game: GameInstance, payer: CName) -> Bool {
    return CyberbaneAPI.CancelBounty(game, payer);
  }

  public func BountyBy(game: GameInstance) -> CName {
    let payers: array<CName>;
    let amounts: array<Int32>;
    let n = CyberbaneAPI.BountyOn(game, payers, amounts);
    return n > 0 && ArraySize(payers) > 0 ? payers[0] : n"";
  }

  public func BountyAmount(game: GameInstance) -> Int32 {
    let payers: array<CName>;
    let amounts: array<Int32>;
    let n = CyberbaneAPI.BountyOn(game, payers, amounts);
    return n > 0 && ArraySize(amounts) > 0 ? amounts[0] : 0;
  }

  public func AddPriceFactor(game: GameInstance, key: CName, factor: Float, until: Float) -> Int32 {
    return CyberbaneAPI.AddPriceFactor(game, key, factor, until);
  }

  public func RemovePriceFactor(game: GameInstance, handle: Int32) -> Void {
    CyberbaneAPI.RemovePriceFactor(game, handle);
  }

  public func AddLayer(game: GameInstance, faction: CName, delta: Float, until: Float, reasonKey: CName) -> Int32 {
    return CyberbaneAPI.AddPostureLayer(game, faction, delta, until, reasonKey);
  }

  public func RemoveLayer(game: GameInstance, handle: Int32) -> Void {
    CyberbaneAPI.RemovePostureLayer(game, handle);
  }

  public func OfferCorpWork(game: GameInstance, faction: CName) -> Bool {
    return CyberbaneAPI.OfferCorpWork(game, faction);
  }

  public func SlotBusy(game: GameInstance) -> Bool {
    return CyberbaneAPI.EventSlotBusy(game);
  }

  public func StartEventFor(game: GameInstance, kind: CName, side: CName, at: Vector4, inSeconds: Float, sender: CName,
                            window: Float) -> Bool {
    return CyberbaneAPI.StartEventFromFor(game, kind, side, at, inSeconds, sender, window);
  }

  public func EndEvent(game: GameInstance, kind: CName) -> Bool {
    return CyberbaneAPI.EndEvent(game, kind);
  }

  // Once a launch: Cyberbane's titles outlive a session, and before 2.8.3 adding one twice listed it twice (2.8.3
  // refuses the second copy itself, so on it the flag only saves the asking).
  public func RegisterTitles(game: GameInstance) -> Void {
    let launch = CCLaunch.Get();
    // Their names go over as text: before the game's text has loaded a key reads back as itself, so nothing is registered
    // yet and the tick asks again.
    let probe = CCTitleNameKey(0);
    if !IsDefined(launch) || launch.titlesRegistered || Equals(CCT(probe), NameToString(probe)) {
      return;
    }
    launch.titlesRegistered = true;
    let i = 0;
    while i < CCTitleCount() {
      let def = new CBTitleDef();
      def.id = CCTitleId(i);
      def.display = CCT(CCTitleNameKey(i));
      def.conditionKey = CCTitleConditionKey(i);
      def.effect = CCT(CCTitleEffectKey(i));
      this.Perks(i, def);
      def.priority = 40;
      // The Asset's titles can only be won on level 6: hidden on an older Cyberbane.
      def.hidden = i >= CCTitleQuiet() && !this.Level6();
      CyberbaneAPI.RegisterTitle(def);
      i += 1;
    }
    CCLog.Info(s"Registered \(CCTitleCount()) titles with Cyberbane.");
  }

  // What a title does while V goes by it, as Cyberbane's own do. The words are CCTitleEffectKey's: a number changed here is
  // changed there too. Only numbers every Cyberbane since 2.7.5 reads.
  private func Perks(i: Int32, def: ref<CBTitleDef>) -> Void {
    switch i {
      case 0: def.gigBonus = 0.03; def.priceMod = -0.02; break;
      case 1: def.priceMod = -0.05; def.recognitionAdd = 0.05; break;
      case 2: def.priceMod = -0.08; def.tributeMult = 1.25; def.recognitionAdd = 0.1; break;
      case 3: def.breakMult = 1.15; def.bountyMult = 1.1; def.priceMod = 0.03; break;
      case 4: def.lootMult = 1.15; def.giveUpMult = 0.9; break;
      case 5: def.mercyMult = 1.4; def.recognitionAdd = -0.05; break;
      case 6: def.breakMult = 1.15; def.crowdMult = 1.1; break;
      case 7: def.senseMult = 0.8; def.gigBonus = 0.05; break;
      case 8: def.bountyMult = 1.15; def.crowdMult = 1.1; break;
      case 9: def.gigBonus = 0.08; def.renownMult = 0.95; break;
      case 10: def.gigBonus = 0.05; def.peaceMult = 0.85; break;
      case 11: def.breakMult = 1.2; def.giveUpMult = 0.85; break;
      default: break;
    }
  }

  public func UnlockTitle(game: GameInstance, id: CName) -> Bool {
    return CyberbaneAPI.UnlockTitle(game, id);
  }

  public func PlaceId(game: GameInstance) -> CName {
    return CyberbaneAPI.PlaceId(game);
  }

  public func FindPlacesIn(game: GameInstance, placeId: CName, near: Float, far: Float, out positions: array<Vector4>,
                           out names: array<String>) -> Int32 {
    return CyberbaneAPI.FindPlacesIn(game, placeId, near, far, positions, names);
  }
}
