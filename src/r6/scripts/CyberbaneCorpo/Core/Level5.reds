module CyberbaneCorpo

// What Corpo asks of Cyberbane's extension API level 5 (Cyberbane 2.8.3), on the same object as level 3.
//
// CCLevel3Base (Core/Level3.reds) answers as an older Cyberbane would: no question taken back, no bodyguard, no post, no
// line in street talk. The class below makes the real calls when module Cyberbane.Api5 is in the build; Core/Bridge.reds
// hands the core the deepest one that exists. Level 5 builds on level 3, so this class extends that one.

@if(ModuleExists("Cyberbane.Api5"))
public class CCLevel5 extends CCLevel3 {
  // The one listener every line of Corpo's in street talk goes through, for the session.
  private let m_talk: ref<CCTalk>;

  public func Level5() -> Bool { return true; }

  public func Withdraw(game: GameInstance, sender: CName, token: Int32) -> Bool {
    return CyberbaneAPI.WithdrawAsk(game, sender, token);
  }

  public func SetListed(game: GameInstance, id: CName, listed: Bool) -> Void {
    CyberbaneAPI.SetFactionListed(game, id, listed);
  }

  public func Escort(game: GameInstance, record: TweakDBID, untilFightEnds: Bool) -> Int32 {
    return CyberbaneAPI.RequestEscort(game, record, untilFightEnds);
  }

  public func EscortActive(game: GameInstance, handle: Int32) -> Bool {
    return handle > 0 && CyberbaneAPI.EscortActive(game, handle);
  }

  public func ReleaseEscort(game: GameInstance, handle: Int32) -> Bool {
    return handle > 0 && CyberbaneAPI.ReleaseEscort(game, handle);
  }

  public func Post(game: GameInstance, faction: CName, at: Vector4, count: Int32, records: array<TweakDBID>) -> Int32 {
    return CyberbaneAPI.RequestPost(game, faction, at, count, records);
  }

  public func ReleasePost(game: GameInstance, handle: Int32) -> Void {
    if handle > 0 {
      CyberbaneAPI.ReleasePost(game, handle);
    }
  }

  // With anybody (n""): the listener knows a post's or a security contract's people by their bodies, counted on the tick.
  public func Topic(game: GameInstance, lineKey: CName, token: Int32, owner: ref<IScriptable>) -> Bool {
    let posts = owner as CCPosts;
    let hire = owner as CCHire;
    if !IsDefined(posts) && !IsDefined(hire) {
      return false;
    }
    if !IsDefined(this.m_talk) {
      this.m_talk = new CCTalk();
    }
    if IsDefined(posts) {
      this.m_talk.posts = posts;
    } else {
      this.m_talk.hire = hire;
    }
    return CyberbaneAPI.AddTalkTopic(game, n"", lineKey, token, this.m_talk);
  }
}

// Corpo's lines in street talk, a corporate post's (Posts/Posts.reds) and a security contract's (Hire/Hire.reds). Both
// calls come while the talk is on screen: they read what the owner worked out on the last tick and write down what was said,
// and the owner acts on it on the next tick.
@if(ModuleExists("Cyberbane.Api5"))
public class CCTalk extends CBTalkTopicListener {
  public let posts: wref<CCPosts>;
  public let hire: wref<CCHire>;

  public func TopicShown(game: GameInstance, faction: CName, token: Int32, speaker: EntityID) -> Bool {
    if CCTopicIsHire(token) {
      let h = this.hire;
      return IsDefined(h) && h.Shown(token, speaker);
    }
    let p = this.posts;
    return IsDefined(p) && p.Shown(token, speaker);
  }

  public func OnTopic(game: GameInstance, faction: CName, token: Int32, speaker: EntityID) -> String {
    if CCTopicIsHire(token) {
      let h = this.hire;
      return IsDefined(h) ? h.Said(token, speaker) : "";
    }
    let p = this.posts;
    return IsDefined(p) ? p.Said(token, speaker) : "";
  }
}
