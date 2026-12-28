module CyberbaneCorpo

// Corp ground (corpo.md 8): guards posted at the corporations' places, on Cyberbane's API level 5 (2.8.3).
//
// While V is in one of the places (8.1, 4.2), a few of that corporation's guards stand at a fast-travel point near V,
// placed and kept by Cyberbane (RequestPost): neutral to V until V hurts one, talked to like anybody, gone when V leaves.
// City Center's posts are thicker (8.2). One post at a time, and a place whose guards were all put down stays empty for a
// while.
//
// Street talk with a post's guards (AddTalkTopic) gives three lines of Corpo's:
// - Squeeze them for the partner code (9.2): sometimes one gives it up; a refusal is reported, and the file grows.
// - A Mandated Break, for an intern with the guards of the corporation they work for (11.1): what the guards have heard
//   about V. Mercs with a price on V, a gang asking around, a Rival bragging, or a whistleblower about to walk, which
//   becomes a job.
// - A board member is greeted as one.
// Checkpoints (8.3, on foot): once V's file with the place's corporation reaches Liability, its post stands on the street
// as a checkpoint. V can go round, pay the inspection fee at the line, walk through unpaid (the guards report it and the
// file grows), or go through them. A car across the lane waits on a safety question never answered (spike S-7), so
// the checkpoint is its guards alone.
// The lines are words only while the talk is on screen: what they show is worked out on the tick, and what was said is
// acted on at the next tick.

// The corporate places, as the game names its districts (corpo.md 4.2). Arasaka Tower's floors, the story's cyberspace
// and V's own apartment are districts inside Corpo Plaza and never count; the Badlands' Biotechnica Flats are MADMAX's.
public func CCPostPlaces() -> array<CName> {
  return [n"CorpoPlaza", n"Downtown", n"ArasakaWaterfront", n"Arroyo_Arasaka_Warehouse", n"CharterHill_PowerPlant"];
}

// The corporate place a district of the game's is, or is inside; n"" for none.
public func CCPostPlaceOf(placeId: CName) -> CName {
  let s = NameToString(placeId);
  if StrLen(s) == 0 || StrBeginsWith(s, "CorpoPlaza_") {
    return n"";
  }
  let places = CCPostPlaces();
  for p in places {
    if StrBeginsWith(s, NameToString(p)) {
      return p;
    }
  }
  return n"";
}

// Whose guards stand there: Arasaka's at its own places and in Corpo Plaza, Militech's and Kang Tao's in Downtown by
// turns of a day, Petrochem's hired security at the Charter Hill power plant.
public func CCPostCorp(place: CName, day: Int32) -> Int32 {
  if Equals(place, n"Downtown") {
    return day % 2 == 0 ? CCCorpMilitech() : CCCorpKangTao();
  }
  if Equals(place, n"CharterHill_PowerPlant") {
    return CCCorpPetrochem();
  }
  return CCCorpArasaka();
}

public func CCPostPeople(place: CName) -> Int32 {
  return Equals(place, n"CorpoPlaza") || Equals(place, n"Downtown") ? CCConfig.PostPeopleCityCenter() : CCConfig.PostPeople();
}

// The lines' tokens.
public func CCTopicSqueeze() -> Int32 = 1
public func CCTopicBreak() -> Int32 = 2
public func CCTopicBoard() -> Int32 = 3
public func CCTopicFee() -> Int32 = 4
public func CCTopicWork() -> Int32 = 5

// What a Mandated Break turned up.
public func CCGossipNothing() -> Int32 = 1
public func CCGossipBounty() -> Int32 = 2
public func CCGossipHostile() -> Int32 = 3
public func CCGossipRival() -> Int32 = 4
public func CCGossipWhistle() -> Int32 = 5

@if(ModuleExists("Cyberbane.Api2"))
public class CCPosts {
  public let core: wref<CCCore>;
  // The one post up: its group, whose, where, and whether its people were ever seen standing.
  private let m_handle: Int32;
  private let m_corp: Int32;
  private let m_place: CName;
  private let m_at: Vector4;
  private let m_seen: Bool;
  private let m_age: Int32;
  // Its people as counted on the last tick, so street talk knows them.
  private let m_bodies: array<EntityID>;
  // What street talk may offer at the post, worked out on the tick.
  private let m_canSqueeze: Bool;
  private let m_squeezeChance: Float;
  private let m_squeezed: Bool;
  private let m_canBreak: Bool;
  private let m_gossip: String;
  private let m_gossipKind: Int32;
  private let m_board: Bool;
  // "Got work for me?": shown once a post, the verdict Human Resources goes by (CCPrograms.Verdict) and its sentence.
  private let m_canWork: Bool;
  private let m_workAsked: Bool;
  private let m_workOpen: Bool;
  private let m_workLine: String;
  // A checkpoint: whether this post is one, whether V paid the fee or was reported walking through.
  private let m_checkpoint: Bool;
  private let m_paid: Bool;
  private let m_reported: Bool;
  // Per corporation: the game day of V's last Mandated Break with its guards.
  private let m_breakDay: array<Int32>;
  // Said in street talk, to act on at the next tick: 1 the code given, 2 refused; the gossip's kind; whose.
  private let m_noteSqueeze: Int32;
  // The fee asked for at the line, to take at the tick.
  private let m_noteFee: Bool;
  private let m_noteGossip: Int32;
  private let m_noteWork: Bool;
  private let m_noteCorp: Int32;
  // A place that was emptied (or refused a post) and stays quiet until then.
  private let m_quietPlace: CName;
  private let m_quietUntil: Float;

  // ---- The session ----------------------------------------------------------------------------------------------

  // Street talk's lines last a session, so they are added each one.
  public func Start(game: GameInstance) -> Void {
    let c = this.core;
    if !c.l3.Level5() {
      return;
    }
    c.l3.Topic(game, n"CyberbaneCorpo-Talk-Squeeze", CCTopicSqueeze(), this);
    c.l3.Topic(game, n"CyberbaneCorpo-Talk-Break", CCTopicBreak(), this);
    c.l3.Topic(game, n"CyberbaneCorpo-Talk-Board", CCTopicBoard(), this);
    c.l3.Topic(game, n"CyberbaneCorpo-Talk-Fee", CCTopicFee(), this);
    c.l3.Topic(game, n"CyberbaneCorpo-Talk-Work", CCTopicWork(), this);
  }

  public func Reset() -> Void {
    ArrayClear(this.m_breakDay);
    this.m_noteSqueeze = 0;
    this.m_noteGossip = 0;
    this.m_noteWork = false;
    this.m_quietPlace = n"";
    this.m_quietUntil = 0.0;
  }

  // The post goes, the safe way.
  public func ReleaseWorld(game: GameInstance) -> Void {
    if this.m_handle > 0 {
      this.core.l3.ReleasePost(game, this.m_handle);
    }
    this.Forget();
  }

  private func Forget() -> Void {
    this.m_handle = 0;
    this.m_seen = false;
    this.m_age = 0;
    ArrayClear(this.m_bodies);
    this.m_canSqueeze = false;
    this.m_canBreak = false;
    this.m_board = false;
    this.m_canWork = false;
    this.m_workAsked = false;
    this.m_workOpen = false;
    this.m_workLine = "";
    this.m_gossip = "";
    this.m_checkpoint = false;
    this.m_paid = false;
    this.m_reported = false;
  }

  public func Tick(game: GameInstance, ticks: Int32) -> Void {
    let c = this.core;
    this.Act(game);
    if !c.l3.Level5() {
      return;
    }
    if this.m_handle > 0 {
      this.Watch(game);
      return;
    }
    if ticks % CCConfig.PostLookEveryTicks() == 0 {
      this.MaybePlace(game);
    }
  }

  // ---- Placing and keeping the post -----------------------------------------------------------------------------

  private func MaybePlace(game: GameInstance) -> Void {
    let c = this.core;
    if !CCS(game).posts || c.l3.ClockHeld(game) {
      return;
    }
    let place = CCPostPlaceOf(c.l3.PlaceId(game));
    let now = CCGameSeconds(game);
    if !IsNameValid(place) || (Equals(place, this.m_quietPlace) && now < this.m_quietUntil) {
      return;
    }
    let corp = CCPostCorp(place, CCGameDay(now));
    // Not while that corporation's own team is out after V: one of its groups at a time.
    if !c.CorpOn(game, corp) || c.response.TeamOut(corp) {
      return;
    }
    let positions: array<Vector4>;
    let names: array<String>;
    let n = Min(c.l3.FindPlacesIn(game, place, CCConfig.PostNear(), CCConfig.PostFar(), positions, names), ArraySize(positions));
    if n <= 0 {
      this.Quiet(place, now, CCConfig.PostRetrySeconds());
      return;
    }
    let vpos = CCVPos(game);
    let best = 0;
    let i = 1;
    while i < n {
      if Vector4.Distance(positions[i], vpos) < Vector4.Distance(positions[best], vpos) {
        best = i;
      }
      i += 1;
    }
    // At Liability and up the post is a checkpoint, brought down onto the street where Cyberbane can (level 6).
    let checkpoint = CCS(game).checkpoints && c.Tier(game, corp) >= CCTierLiability() && c.Posture(game, corp) < 4;
    let at = positions[best];
    if checkpoint {
      let ground: Vector4;
      if c.l3.OnStreet(game, at, ground) {
        at = ground;
      }
    }
    let people = checkpoint ? CCConfig.CheckpointPeople() : CCPostPeople(place);
    let handle = c.l3.Post(game, CCCorpFaction(corp), at, people, CCSecurity(corp));
    if handle <= 0 {
      CCLog.Info(s"No post at \(NameToString(place)): \(CyberbaneAPI.GroupWhyNot(game, 0)).");
      this.Quiet(place, now, CCConfig.PostRetrySeconds());
      return;
    }
    this.Forget();
    this.m_handle = handle;
    this.m_corp = corp;
    this.m_place = place;
    this.m_at = at;
    this.m_squeezed = false;
    this.m_checkpoint = checkpoint;
    if checkpoint && c.MayTextNow(game) {
      c.TextedNow();
      c.Say(game, corp, CCDeskLine(CCDeskAssetRecovery(), CCTf(n"CyberbaneCorpo-Checkpoint-Up", [CCMoney(CCConfig.CheckpointFee())])));
    }
    CCLog.Info(s"\(NameToString(CCCorpFaction(corp))) has a post at \(NameToString(place)) (group \(handle)).");
  }

  private func Quiet(place: CName, now: Float, seconds: Float) -> Void {
    this.m_quietPlace = place;
    this.m_quietUntil = now + seconds;
  }

  private func Watch(game: GameInstance) -> Void {
    let c = this.core;
    this.m_age += 1;
    let alive = CyberbaneAPI.GroupAlive(game, this.m_handle);
    if alive > 0 {
      this.m_seen = true;
    }
    let now = CCGameSeconds(game);
    // Everyone down, or streamed out with the world: the place stays empty for a while.
    if this.m_seen && alive == 0 {
      CCLog.Info(s"The post at \(NameToString(this.m_place)) is gone.");
      this.Quiet(this.m_place, now, CCConfig.PostQuietSeconds());
      this.ReleaseWorld(game);
      return;
    }
    // Never stood: Cyberbane could not place them after all.
    if !this.m_seen && this.m_age >= CCConfig.PostPlaceTicks() {
      this.Quiet(this.m_place, now, CCConfig.PostRetrySeconds());
      this.ReleaseWorld(game);
      return;
    }
    let here = CCPostPlaceOf(c.l3.PlaceId(game));
    let away = !Equals(here, this.m_place) && Vector4.Distance(CCVPos(game), this.m_at) > CCConfig.PostLeaveDistance();
    if away || !CCS(game).posts || !c.CorpOn(game, this.m_corp) {
      this.ReleaseWorld(game);
      return;
    }
    let bodies: array<EntityID>;
    CyberbaneAPI.GroupBodies(game, this.m_handle, bodies);
    this.m_bodies = bodies;
    this.WorkOutTalk(game);
    // Walked through the line without paying: the guards report it, once.
    if this.m_checkpoint && !this.m_paid && !this.m_reported && alive > 0
       && Vector4.Distance(CCVPos(game), this.m_at) <= CCConfig.CheckpointReach() {
      this.m_reported = true;
      c.ledger.Change(game, this.m_corp, CCConfig.CheckpointLiability(), CCIncidentCheckpoint(), 1, CyberbaneAPI.CurrentDistrict(game), true);
      c.Say(game, this.m_corp, CCDeskLine(CCDeskAssetRecovery(), CCT(n"CyberbaneCorpo-Checkpoint-Reported")));
    }
  }

  // ---- Street talk ----------------------------------------------------------------------------------------------

  // What the post's guards will talk about, from the books as they are this tick.
  private func WorkOutTalk(game: GameInstance) -> Void {
    let c = this.core;
    let corp = this.m_corp;
    let desk = CCDeskBook.Get(game);
    let programs = CCProgramBook.Get(game);
    let tier = c.Tier(game, corp);
    this.m_canSqueeze = !this.m_squeezed && IsDefined(desk) && !desk.HasCode(corp) && tier < CCConfig.CodeRotateTier()
                        && c.Posture(game, corp) < 3;
    this.m_squeezeChance = ClampF(CCConfig.SqueezeBase() + CCStreetCred(game) * CCConfig.SqueezePerCred(), 0.0, CCConfig.SqueezeMost());
    this.m_board = c.OnBoard(corp);
    let today = CCGameDay(CCGameSeconds(game));
    let interning = IsDefined(programs) && programs.Kind() == CCProgramInternship() && programs.Corp() == corp;
    this.m_canBreak = interning && this.BreakDay(corp) != today;
    if this.m_canBreak && StrLen(this.m_gossip) == 0 {
      this.Gossip(game, corp);
    }
    // Asked for work: not of the board (who reports to V), nor while on one of their programs (a break is had then).
    this.m_canWork = false;
    if !this.m_workAsked && CCS(game).programs {
      let kind = CCProgramNone();
      let why = c.programs.Verdict(game, corp, kind);
      if why != CCWhyClosed() && why != CCWhyNoPeople() && why != CCWhyRunning() && why != CCWhyBoard() {
        this.m_canWork = true;
        this.m_workOpen = why == CCWhyOpen();
        this.m_workLine = this.m_workOpen ? CCT(n"CyberbaneCorpo-Talk-WorkYes")
                                          : CCTf(n"CyberbaneCorpo-Talk-WorkNo", [c.programs.WhyLine(game, corp, why, kind)]);
      }
    }
  }

  private func BreakDay(corp: Int32) -> Int32 {
    return corp >= 0 && corp < ArraySize(this.m_breakDay) ? this.m_breakDay[corp] : -1;
  }

  // One thing the guards have heard, picked once for the break: a whistleblower about to walk more often than the rest,
  // since that one is work.
  private func Gossip(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let kinds: array<Int32>;
    let lines: array<String>;
    let owner = this.WhistleOwner(game, corp);
    if owner >= 0 {
      ArrayPush(kinds, CCGossipWhistle());
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Break-Whistle", [CCCorpName(owner)]));
      ArrayPush(kinds, CCGossipWhistle());
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Break-Whistle", [CCCorpName(owner)]));
    }
    let payer = c.l3.BountyBy(game);
    if IsNameValid(payer) {
      ArrayPush(kinds, CCGossipBounty());
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Break-Bounty", [CyberbaneAPI.FactionLabel(payer), CCMoney(c.l3.BountyAmount(game))]));
    }
    let factions = CCTrackedFactions();
    for f in factions {
      if CCCorpIndex(f) < 0 && CyberbaneAPI.FactionOn(f) && CyberbaneAPI.GetStanding(game, f) <= CCConfig.PostureHostile() {
        ArrayPush(kinds, CCGossipHostile());
        ArrayPush(lines, CCTf(n"CyberbaneCorpo-Break-Hostile", [CyberbaneAPI.FactionLabel(f)]));
      }
    }
    let rival = this.TopRival(game);
    if rival > 0 {
      ArrayPush(kinds, CCGossipRival());
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Break-Rival", [CyberbaneAPI.RivalName(game, rival),
                                                             CyberbaneAPI.FactionLabel(CyberbaneAPI.RivalFaction(game, rival))]));
    }
    if ArraySize(kinds) == 0 {
      this.m_gossipKind = CCGossipNothing();
      this.m_gossip = CCT(n"CyberbaneCorpo-Break-Nothing");
      return;
    }
    let k = RandRange(0, ArraySize(kinds));
    this.m_gossipKind = kinds[k];
    this.m_gossip = lines[k];
  }

  // A rival of the intern's corporation whose files could walk: the same job a partner code tips V off to.
  private func WhistleOwner(game: GameInstance, corp: Int32) -> Int32 {
    let c = this.core;
    let book = CCEventBook.Get(game);
    let deals = CCDealBook.Get(game);
    if !CCS(game).whistles || !CCS(game).events || !IsDefined(book) || book.Kind() != CCJobNone() || !IsDefined(deals) {
      return -1;
    }
    let rivals = CCCorpRivals(corp);
    for r in rivals {
      if c.CorpOn(game, r) && !c.Inside(r) && !deals.HasFiles(r) {
        return r;
      }
    }
    return -1;
  }

  // The highest-ranked Rival still breathing, 0 for none.
  private func TopRival(game: GameInstance) -> Int32 {
    let ids = CyberbaneAPI.RivalIds(game);
    let best = 0;
    let bestRank = 0;
    for id in ids {
      if CyberbaneAPI.RivalAlive(game, id) && CyberbaneAPI.RivalRank(game, id) > bestRank {
        best = id;
        bestRank = CyberbaneAPI.RivalRank(game, id);
      }
    }
    return best;
  }

  // Asked while the talk is on screen: only what the tick worked out.
  public func Shown(token: Int32, speaker: EntityID) -> Bool {
    if this.m_handle <= 0 || !ArrayContains(this.m_bodies, speaker) {
      return false;
    }
    if token == CCTopicSqueeze() {
      return this.m_canSqueeze;
    }
    if token == CCTopicBreak() {
      return this.m_canBreak && StrLen(this.m_gossip) > 0;
    }
    if token == CCTopicBoard() {
      return this.m_board;
    }
    if token == CCTopicFee() {
      return this.m_checkpoint && !this.m_paid;
    }
    if token == CCTopicWork() {
      return this.m_canWork && StrLen(this.m_workLine) > 0;
    }
    return false;
  }

  // V said it: the guard's answer now, and what it does written down for the next tick.
  public func Said(token: Int32, speaker: EntityID) -> String {
    if !this.Shown(token, speaker) {
      return "";
    }
    if token == CCTopicSqueeze() {
      this.m_squeezed = true;
      this.m_canSqueeze = false;
      let given = RandF() < this.m_squeezeChance;
      this.m_noteSqueeze = given ? 1 : 2;
      this.m_noteCorp = this.m_corp;
      return CCT(given ? n"CyberbaneCorpo-Talk-SqueezeGiven" : n"CyberbaneCorpo-Talk-SqueezeRefused");
    }
    if token == CCTopicBreak() {
      let said = this.m_gossip;
      this.m_canBreak = false;
      this.m_noteGossip = this.m_gossipKind;
      this.m_noteCorp = this.m_corp;
      while ArraySize(this.m_breakDay) < CCCorpCount() {
        ArrayPush(this.m_breakDay, -1);
      }
      this.m_breakDay[this.m_corp] = -2;   // taken; the tick writes today's day
      this.m_gossip = "";
      return said;
    }
    if token == CCTopicFee() {
      // Taken at the tick, all or nothing; the guard's word is said now.
      this.m_noteFee = true;
      this.m_noteCorp = this.m_corp;
      this.m_paid = true;
      return CCTf(n"CyberbaneCorpo-Talk-FeeTaken", [CCMoney(CCConfig.CheckpointFee())]);
    }
    if token == CCTopicWork() {
      // The offer is made at the tick; asked once a post.
      this.m_canWork = false;
      this.m_workAsked = true;
      this.m_noteWork = this.m_workOpen;
      this.m_noteCorp = this.m_corp;
      return this.m_workLine;
    }
    return CCPick([n"CyberbaneCorpo-Talk-Board1", n"CyberbaneCorpo-Talk-Board2", n"CyberbaneCorpo-Talk-Board3"]);
  }

  // ---- What was said, acted on at the tick ----------------------------------------------------------------------

  private func Act(game: GameInstance) -> Void {
    let c = this.core;
    let corp = this.m_noteCorp;
    if this.m_noteFee && corp >= 0 && corp < CCCorpCount() {
      this.m_noteFee = false;
      if c.l3.ChargeV(game, CCConfig.CheckpointFee()) {
        c.ledger.Change(game, corp, -CCConfig.CheckpointPaid(), 0, 0, n"", false);
      } else {
        // V couldn't cover it: not paid after all, and the line still stands.
        this.m_paid = false;
        c.Say(game, corp, CCDeskLine(CCDeskAssetRecovery(), CCTf(n"CyberbaneCorpo-Checkpoint-CantPay", [CCMoney(CCConfig.CheckpointFee())])));
      }
    }
    if this.m_noteSqueeze != 0 && corp >= 0 && corp < CCCorpCount() {
      let given = this.m_noteSqueeze == 1;
      this.m_noteSqueeze = 0;
      if given {
        this.Squeezed(game, corp);
      } else {
        this.Reported(game, corp);
      }
    }
    if this.m_noteGossip != 0 && corp >= 0 && corp < CCCorpCount() {
      let kind = this.m_noteGossip;
      this.m_noteGossip = 0;
      while ArraySize(this.m_breakDay) < CCCorpCount() {
        ArrayPush(this.m_breakDay, -1);
      }
      this.m_breakDay[corp] = CCGameDay(CCGameSeconds(game));
      if kind == CCGossipWhistle() && !c.city.TipWhistle(game, corp) {
        CCLog.Info("A Mandated Break's whistleblower tip could not be set up after all.");
      }
    }
    if this.m_noteWork && corp >= 0 && corp < CCCorpCount() {
      this.m_noteWork = false;
      // The guard said to check the messages: if the gates closed in the second since, Human Resources says why instead.
      if !c.programs.AskedForWork(game, corp) {
        let kind = CCProgramNone();
        let why = c.programs.Verdict(game, corp, kind);
        c.Say(game, corp, CCDeskLine(CCDeskHumanResources(), c.programs.WhyLine(game, corp, why, kind)));
      }
    }
  }

  // A guard gave up the partner code. The corporation never hears of it: no incident on the file.
  private func Squeezed(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let desk = CCDeskBook.Get(game);
    if !IsDefined(desk) || desk.HasCode(corp) {
      return;
    }
    desk.SetCode(corp, true);
    CyberbaneAPI.FileHistory(game, CCCorpFaction(corp), n"CyberbaneCorpo-History-Squeezed");
    c.hub.Refresh(game);
    CCLog.Info(s"V squeezed \(NameToString(CCCorpFaction(corp)))'s partner code out of a guard.");
  }

  // The guard reported it.
  private func Reported(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    c.ledger.Change(game, corp, CCConfig.SqueezeReported(), CCIncidentSqueeze(), 1, CyberbaneAPI.CurrentDistrict(game), true);
    if c.MayTextNow(game) {
      c.TextedNow();
      c.Say(game, corp, CCDeskLine(CCDeskLegal(), CCT(n"CyberbaneCorpo-Squeeze-Reported")));
    }
    c.hub.Refresh(game);
  }
}
