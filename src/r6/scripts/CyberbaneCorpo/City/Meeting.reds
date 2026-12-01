module CyberbaneCorpo

// Bad for Business (corpo.md 10.6), run by Cyberbane's event engine on API level 3, at a fast-travel point of the
// Badlands (the one Corpo event there; Corpo/Meeting asks MADMAX to stand aside while it runs).
//
// A corporate officer speaks for the executive, with two of the corporation's bodyguards; all of them wait for V to pick
// a side. Once V is close the offer comes, in the thread or on the corporation's card: take the settlement (the file
// closed, the price on V taken down, 20,000 eddies and something from the armoury), or refuse it, and a Special
// Projects team comes on the spot. Live through it and what they carried is V's. Hurting the officer or the guards before
// answering is refusing.

public func CCMeetingNone() -> Int32 = 0
public func CCMeetingAccepted() -> Int32 = 1
public func CCMeetingSurvived() -> Int32 = 2
public func CCMeetingRefused() -> Int32 = 3

@if(ModuleExists("Cyberbane.Api2"))
public class CCMeetingHandler extends CBEventKindHandler {
  public let city: wref<CCCity>;
  // The corporation, set by the director.
  public let corp: Int32;
  private let m_rep: Int32;
  private let m_guards: Int32;
  private let m_team: Int32;
  private let m_teamSeen: Bool;
  private let m_asked: Bool;
  // 0 no answer yet, 1 accepted, 2 refused.
  private let m_answer: Int32;
  private let m_outcome: Int32;
  // The executive was still standing when V lived through what came after refusing.
  private let m_spared: Bool;

  private func Clear() -> Void {
    this.m_rep = 0;
    this.m_guards = 0;
    this.m_team = 0;
    this.m_teamSeen = false;
    this.m_asked = false;
    this.m_answer = 0;
    this.m_outcome = CCMeetingNone();
    this.m_spared = false;
  }

  private func L3() -> ref<CCLevel3Base> {
    let c = this.city;
    return IsDefined(c) && IsDefined(c.core) ? c.core.l3 : new CCLevel3Base();
  }

  public func Asked() -> Bool { return this.m_asked && this.m_answer == 0; }

  public func Answer(choice: Int32) -> Void {
    if this.m_answer == 0 {
      this.m_answer = choice == 0 ? 1 : 2;
    }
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
      return 0;
    }
    this.m_rep = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_rep <= 0 {
      return 0;
    }
    let guards = new CBSpawnSpec();
    guards.faction = CCSecurityFaction(this.corp);
    guards.records = CCBodyguards(this.corp);
    guards.count = 2;
    guards.place = CBApiPlaceAt();
    guards.at = new Vector4(ev.at.X + 3.0, ev.at.Y + 2.0, ev.at.Z, 1.0);
    guards.grade = CBApiGradeCrew();
    this.L3().MakeNeutral(guards);
    this.m_guards = CyberbaneAPI.RequestGroup(game, guards);
    if this.m_guards > 0 {
      CyberbaneAPI.SetGroupsNeutral(game, this.m_rep, this.m_guards);
    }
    CCLog.Info("An executive's representative is waiting at the meeting.");
    return this.m_rep;
  }

  public func Watch(game: GameInstance, ev: ref<CBStreetEvent>, handle: Int32) -> Bool {
    let c = this.city;
    let l3 = this.L3();
    let near = Vector4.Distance(CCVPos(game), ev.at) <= CCConfig.MeetingAskReach();
    if !this.m_asked && near && IsDefined(c) {
      this.m_asked = true;
      c.AskMeeting(game, this.corp);
    }
    // Shooting first is an answer too.
    if this.m_answer == 0 && (l3.SideTaken(game, this.m_rep) == 2 || l3.SideTaken(game, this.m_guards) == 2) {
      this.m_answer = 2;
    }
    if this.m_answer == 1 {
      this.m_outcome = CCMeetingAccepted();
      return true;
    }
    if this.m_answer == 2 {
      if this.m_team == 0 {
        this.SendTeam(game, ev);
        this.m_outcome = CCMeetingRefused();
        return false;
      }
      if this.m_team < 0 {
        return true;
      }
      let alive = CyberbaneAPI.GroupAlive(game, this.m_team);
      if alive > 0 {
        this.m_teamSeen = true;
      }
      if this.m_teamSeen && alive == 0 {
        this.m_outcome = CCMeetingSurvived();
        this.m_spared = CyberbaneAPI.GroupAlive(game, this.m_rep) > 0;
        return true;
      }
    }
    return false;
  }

  private func SendTeam(game: GameInstance, ev: ref<CBStreetEvent>) -> Void {
    let spec = new CBSpawnSpec();
    spec.faction = CCSecurityFaction(this.corp);
    spec.records = CCSpecialTeam(this.corp);
    spec.count = CCConfig.MeetingTeamCount();
    spec.place = CBApiPlaceAt();
    spec.at = new Vector4(ev.at.X - 40.0, ev.at.Y + 25.0, ev.at.Z, 1.0);
    spec.onVsSide = false;
    spec.grade = CBApiGradeApex();
    this.m_team = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_team <= 0 {
      this.m_team = -1;   // nobody could be placed: V walks away from a refusal with nothing come of it
    }
  }

  public func Ended(game: GameInstance, ev: ref<CBStreetEvent>, placed: Bool) -> Void {
    let outcome = this.m_outcome;
    let spared = this.m_spared;
    if this.m_team > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_team);
    }
    if this.m_guards > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_guards);
    }
    this.Clear();
    let c = this.city;
    if IsDefined(c) {
      c.MeetingEnded(game, placed, outcome, ev.at, spared);
    }
  }

  public func ReleaseAll(game: GameInstance) -> Void {
    if this.m_team > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_team);
    }
    if this.m_guards > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_guards);
    }
    this.Clear();
  }
}
