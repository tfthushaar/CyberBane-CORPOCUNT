module CyberbaneCorpo

// What Corpo keeps in the save, in books of its own (corpo.md 19).
//
// Adding or removing a persistent field on a class wipes that class's saved data, so once Corpo ships these layouts are
// frozen: a new feature gets a new book, never a field here. Nothing of Cyberbane's is ever written by Corpo except
// through its API. No strings are saved: corporations are positions in Data/Corps.reds, incidents and districts are ids,
// and every text is written from them when it is shown. Per-corporation arrays grow to the table's size on first use and
// are read only through bounds-checked getters.

// The playthrough: which one this is, whether its head start was applied, and which corporations have opened a line to V.
public class CCBook extends ScriptableSystem {
  private persistent let m_seen: Bool;
  // Cyberbane's Start-over count when this book was last in step with it (CyberbaneAPI.PlaythroughEpoch).
  private persistent let m_epoch: Int32;
  private persistent let m_bornApplied: Bool;
  // Bits by corporation: its line to V is open (it has said its first word).
  private persistent let m_known: Int32;
  // Bits by corporation: it owes V one early contract (a Corpo V's head start, corpo.md 6.4).
  private persistent let m_curious: Int32;

  public static func Get(game: GameInstance) -> ref<CCBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneCorpo.CCBook") as CCBook : null;
  }

  public func Seen() -> Bool { return this.m_seen; }
  public func Epoch() -> Int32 { return this.m_epoch; }

  public func MarkSeen(epoch: Int32) -> Void {
    this.m_seen = true;
    this.m_epoch = epoch;
  }

  public func ResetFor(epoch: Int32) -> Void {
    this.m_seen = true;
    this.m_epoch = epoch;
    this.m_bornApplied = false;
    this.m_known = 0;
    this.m_curious = 0;
  }

  public func BornApplied() -> Bool { return this.m_bornApplied; }
  public func SetBornApplied() -> Void { this.m_bornApplied = true; }

  public func Known(corp: Int32) -> Bool { return (this.m_known & CCBit(corp)) != 0; }
  public func SetKnown(corp: Int32) -> Void { this.m_known = this.m_known | CCBit(corp); }

  public func Curious(corp: Int32) -> Bool { return (this.m_curious & CCBit(corp)) != 0; }
  public func SetCurious(corp: Int32) -> Void { this.m_curious = this.m_curious | CCBit(corp); }
  public func AnyCurious() -> Bool { return this.m_curious != 0; }
  public func ClearCurious() -> Void { this.m_curious = 0; }
}

// The Liability ledger (corpo.md 6): per corporation, what V costs it now, the tier V was last told of, and the losses
// it has filed; and the incident log the Hub's Your File reads.
public class CCLiabilityBook extends ScriptableSystem {
  private persistent let m_liability: array<Float>;
  private persistent let m_tier: array<Int32>;
  private persistent let m_changedAt: array<Float>;
  private persistent let m_staffLost: array<Int32>;
  // Losses not yet turned into a change of file (a fight is one piece of news): their weight in tenths of a guard, how
  // many people, and where the fight was.
  private persistent let m_pending: array<Int32>;
  private persistent let m_pendingHeads: array<Int32>;
  private persistent let m_pendingAt: array<CName>;
  // The incident log, oldest first, in step: whose file, what kind (CCIncident*), how many, where and when.
  private persistent let m_logCorp: array<Int32>;
  private persistent let m_logKind: array<Int32>;
  private persistent let m_logCount: array<Int32>;
  private persistent let m_logDistrict: array<CName>;
  private persistent let m_logAt: array<Float>;

  public static func Get(game: GameInstance) -> ref<CCLiabilityBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneCorpo.CCLiabilityBook") as CCLiabilityBook : null;
  }

  public func Clear() -> Void {
    ArrayClear(this.m_liability);
    ArrayClear(this.m_tier);
    ArrayClear(this.m_changedAt);
    ArrayClear(this.m_staffLost);
    ArrayClear(this.m_pending);
    ArrayClear(this.m_pendingHeads);
    ArrayClear(this.m_pendingAt);
    ArrayClear(this.m_logCorp);
    ArrayClear(this.m_logKind);
    ArrayClear(this.m_logCount);
    ArrayClear(this.m_logDistrict);
    ArrayClear(this.m_logAt);
  }

  private func Ensure() -> Void {
    let n = CCCorpCount();
    while ArraySize(this.m_liability) < n { ArrayPush(this.m_liability, 0.0); }
    while ArraySize(this.m_tier) < n { ArrayPush(this.m_tier, 0); }
    while ArraySize(this.m_changedAt) < n { ArrayPush(this.m_changedAt, 0.0); }
    while ArraySize(this.m_staffLost) < n { ArrayPush(this.m_staffLost, 0); }
    while ArraySize(this.m_pending) < n { ArrayPush(this.m_pending, 0); }
    while ArraySize(this.m_pendingHeads) < n { ArrayPush(this.m_pendingHeads, 0); }
    while ArraySize(this.m_pendingAt) < n { ArrayPush(this.m_pendingAt, n""); }
  }

  private func Ok(corp: Int32) -> Bool {
    this.Ensure();
    return corp >= 0 && corp < CCCorpCount() && corp < ArraySize(this.m_liability) && corp < ArraySize(this.m_tier)
        && corp < ArraySize(this.m_changedAt) && corp < ArraySize(this.m_staffLost) && corp < ArraySize(this.m_pending)
        && corp < ArraySize(this.m_pendingHeads) && corp < ArraySize(this.m_pendingAt);
  }

  public func Liability(corp: Int32) -> Float { return this.Ok(corp) ? this.m_liability[corp] : 0.0; }
  public func Tier(corp: Int32) -> Int32 { return CCTierOf(this.Liability(corp)); }
  public func ToldTier(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_tier[corp] : 0; }
  public func ChangedAt(corp: Int32) -> Float { return this.Ok(corp) ? this.m_changedAt[corp] : 0.0; }
  public func StaffLost(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_staffLost[corp] : 0; }
  public func Pending(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_pending[corp] : 0; }
  public func PendingHeads(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_pendingHeads[corp] : 0; }
  public func PendingAt(corp: Int32) -> CName { return this.Ok(corp) ? this.m_pendingAt[corp] : n""; }

  public func SetLiability(corp: Int32, value: Float, now: Float) -> Void {
    if this.Ok(corp) {
      this.m_liability[corp] = ClampF(value, 0.0, CCConfig.LiabilityMax());
      this.m_changedAt[corp] = now;
    }
  }

  // Fading is not news, so it does not move the time of the last change.
  public func Fade(corp: Int32, amount: Float) -> Void {
    if this.Ok(corp) {
      this.m_liability[corp] = MaxF(this.m_liability[corp] - amount, 0.0);
    }
  }

  public func SetToldTier(corp: Int32, tier: Int32) -> Void {
    if this.Ok(corp) {
      this.m_tier[corp] = tier;
    }
  }

  public func AddPending(corp: Int32, district: CName, tenths: Int32) -> Void {
    if this.Ok(corp) {
      this.m_pending[corp] += Max(tenths, 1);
      this.m_pendingHeads[corp] += 1;
      if IsNameValid(district) {
        this.m_pendingAt[corp] = district;
      }
    }
  }

  public func ClearPending(corp: Int32) -> Void {
    if this.Ok(corp) {
      this.m_pending[corp] = 0;
      this.m_pendingHeads[corp] = 0;
      this.m_pendingAt[corp] = n"";
    }
  }

  public func AnyPending() -> Bool {
    this.Ensure();
    for p in this.m_pending {
      if p > 0 {
        return true;
      }
    }
    return false;
  }

  // Anything V has cost the corporation on file: its people, a courier's data, a site.
  public func HasLoss(corp: Int32) -> Bool {
    if this.StaffLost(corp) > 0 {
      return true;
    }
    let i = 0;
    while i < this.LogCount() {
      if this.m_logCorp[i] == corp
         && (this.m_logKind[i] == CCIncidentCourierLost() || this.m_logKind[i] == CCIncidentSiteDispute()) {
        return true;
      }
      i += 1;
    }
    return false;
  }

  public func AddStaffLost(corp: Int32, count: Int32) -> Void {
    if this.Ok(corp) {
      this.m_staffLost[corp] += Max(count, 0);
    }
  }

  // ---- The incident log ----

  public func LogCount() -> Int32 {
    return Min(Min(Min(ArraySize(this.m_logCorp), ArraySize(this.m_logKind)), Min(ArraySize(this.m_logCount), ArraySize(this.m_logDistrict))),
               ArraySize(this.m_logAt));
  }

  public func AddIncident(corp: Int32, kind: Int32, count: Int32, district: CName, at: Float) -> Void {
    ArrayPush(this.m_logCorp, corp);
    ArrayPush(this.m_logKind, kind);
    ArrayPush(this.m_logCount, count);
    ArrayPush(this.m_logDistrict, district);
    ArrayPush(this.m_logAt, at);
    while this.LogCount() > CCLogKeep() {
      ArrayErase(this.m_logCorp, 0);
      ArrayErase(this.m_logKind, 0);
      ArrayErase(this.m_logCount, 0);
      ArrayErase(this.m_logDistrict, 0);
      ArrayErase(this.m_logAt, 0);
    }
  }

  public func LogCorp(i: Int32) -> Int32 { return i >= 0 && i < this.LogCount() ? this.m_logCorp[i] : -1; }
  public func LogKind(i: Int32) -> Int32 { return i >= 0 && i < this.LogCount() ? this.m_logKind[i] : 0; }
  public func LogNumber(i: Int32) -> Int32 { return i >= 0 && i < this.LogCount() ? this.m_logCount[i] : 0; }
  public func LogDistrict(i: Int32) -> CName { return i >= 0 && i < this.LogCount() ? this.m_logDistrict[i] : n""; }
  public func LogAt(i: Int32) -> Float { return i >= 0 && i < this.LogCount() ? this.m_logAt[i] : 0.0; }
}

// How many incidents the log keeps across every corporation.
public func CCLogKeep() -> Int32 = 60

// The desks (corpo.md 9): the partner codes V holds, when V last asked a corporation for work, and V's settlements.
public class CCDeskBook extends ScriptableSystem {
  // Bits by corporation.
  private persistent let m_codes: Int32;
  // Per corporation: the game day of the last work given on request, plus one (0 for never).
  private persistent let m_workDay: array<Int32>;
  // Per corporation: accounts settled, and when last.
  private persistent let m_settles: array<Int32>;
  private persistent let m_settledAt: array<Float>;

  public static func Get(game: GameInstance) -> ref<CCDeskBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneCorpo.CCDeskBook") as CCDeskBook : null;
  }

  public func Clear() -> Void {
    this.m_codes = 0;
    ArrayClear(this.m_workDay);
    ArrayClear(this.m_settles);
    ArrayClear(this.m_settledAt);
  }

  private func Ok(corp: Int32) -> Bool {
    let n = CCCorpCount();
    while ArraySize(this.m_workDay) < n { ArrayPush(this.m_workDay, 0); }
    while ArraySize(this.m_settles) < n { ArrayPush(this.m_settles, 0); }
    while ArraySize(this.m_settledAt) < n { ArrayPush(this.m_settledAt, 0.0); }
    return corp >= 0 && corp < n && corp < ArraySize(this.m_workDay) && corp < ArraySize(this.m_settles)
        && corp < ArraySize(this.m_settledAt);
  }

  public func HasCode(corp: Int32) -> Bool { return (this.m_codes & CCBit(corp)) != 0; }

  public func SetCode(corp: Int32, held: Bool) -> Void {
    if held {
      this.m_codes = this.m_codes | CCBit(corp);
    } else {
      this.m_codes = this.m_codes - (this.m_codes & CCBit(corp));
    }
  }

  public func WorkGivenOn(corp: Int32, day: Int32) -> Bool {
    return this.Ok(corp) && this.m_workDay[corp] == day + 1;
  }

  public func SetWorkGiven(corp: Int32, day: Int32) -> Void {
    if this.Ok(corp) {
      this.m_workDay[corp] = day + 1;
    }
  }

  public func Settles(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_settles[corp] : 0; }

  public func AddSettle(corp: Int32, at: Float) -> Void {
    if this.Ok(corp) {
      this.m_settles[corp] += 1;
      this.m_settledAt[corp] = at;
    }
  }
}

// The one city event or job Corpo has going (one at a time, as Cyberbane runs one event at a time), and the counts of
// those done. What happens in the world lives only for a session in Cyberbane's own registries; this book keeps what the
// job is, so after a load one that had not started yet is asked for again and one under way is let go.
public class CCEventBook extends ScriptableSystem {
  // Every job offered takes the next number; an answer by text is matched to its job by it.
  private persistent let m_serial: Int32;
  private persistent let m_kind: Int32;
  private persistent let m_state: Int32;
  // The corporation that offered it, and the one it is against, each plus one (0 for none).
  private persistent let m_offerer: Int32;
  private persistent let m_target: Int32;
  // V asked for it (Request work), so it was not offered by a question.
  private persistent let m_asked: Bool;
  private persistent let m_engaged: Bool;
  private persistent let m_offeredAt: Float;
  private persistent let m_from: Float;
  private persistent let m_until: Float;
  // The place, or a route's points in order, in step.
  private persistent let m_x: array<Float>;
  private persistent let m_y: array<Float>;
  private persistent let m_z: array<Float>;
  // The earliest the next unasked offer may come (game seconds); 0 until V is first known.
  private persistent let m_nextAt: Float;
  // Jobs done, per kind.
  private persistent let m_done: array<Int32>;

  public static func Get(game: GameInstance) -> ref<CCEventBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneCorpo.CCEventBook") as CCEventBook : null;
  }

  public func Clear() -> Void {
    this.End();
    this.m_nextAt = 0.0;
    ArrayClear(this.m_done);
  }

  // The job is over, however it went. The serial keeps counting, so an old question's answer never matches a new job.
  public func End() -> Void {
    this.m_kind = CCJobNone();
    this.m_state = 0;
    this.m_offerer = 0;
    this.m_target = 0;
    this.m_asked = false;
    this.m_engaged = false;
    this.m_offeredAt = 0.0;
    this.m_from = 0.0;
    this.m_until = 0.0;
    ArrayClear(this.m_x);
    ArrayClear(this.m_y);
    ArrayClear(this.m_z);
  }

  public func Begin(kind: Int32, offerer: Int32, target: Int32, asked: Bool, now: Float, from: Float, until: Float) -> Int32 {
    this.End();
    this.m_serial += 1;
    this.m_kind = kind;
    this.m_state = CCJobOffered();
    this.m_offerer = offerer + 1;
    this.m_target = target + 1;
    this.m_asked = asked;
    this.m_offeredAt = now;
    this.m_from = from;
    this.m_until = until;
    return this.m_serial;
  }

  public func Serial() -> Int32 { return this.m_serial; }
  public func Kind() -> Int32 { return this.m_kind; }
  public func State() -> Int32 { return this.m_state; }
  public func SetState(s: Int32) -> Void { this.m_state = s; }
  public func Offerer() -> Int32 { return this.m_offerer - 1; }
  public func Target() -> Int32 { return this.m_target - 1; }
  public func Asked() -> Bool { return this.m_asked; }
  public func Engaged() -> Bool { return this.m_engaged; }
  public func SetEngaged() -> Void { this.m_engaged = true; }
  public func OfferedAt() -> Float { return this.m_offeredAt; }
  public func From() -> Float { return this.m_from; }
  public func SetFrom(t: Float) -> Void { this.m_from = t; }
  public func Until() -> Float { return this.m_until; }
  public func SetUntil(t: Float) -> Void { this.m_until = t; }
  public func NextAt() -> Float { return this.m_nextAt; }
  public func SetNextAt(t: Float) -> Void { this.m_nextAt = t; }

  public func AddPoint(p: Vector4) -> Void {
    ArrayPush(this.m_x, p.X);
    ArrayPush(this.m_y, p.Y);
    ArrayPush(this.m_z, p.Z);
  }

  public func PointCount() -> Int32 {
    return Min(Min(ArraySize(this.m_x), ArraySize(this.m_y)), ArraySize(this.m_z));
  }

  public func Point(i: Int32) -> Vector4 {
    if i < 0 || i >= this.PointCount() {
      return new Vector4(0.0, 0.0, 0.0, 1.0);
    }
    return new Vector4(this.m_x[i], this.m_y[i], this.m_z[i], 1.0);
  }

  public func Done(kind: Int32) -> Int32 {
    return kind >= 0 && kind < ArraySize(this.m_done) ? this.m_done[kind] : 0;
  }

  public func AddDone(kind: Int32) -> Void {
    while ArraySize(this.m_done) < CCJobKinds() {
      ArrayPush(this.m_done, 0);
    }
    if kind >= 0 && kind < ArraySize(this.m_done) {
      this.m_done[kind] += 1;
    }
  }
}

// ---- Jobs (corpo.md 10) ---------------------------------------------------------------------------------------------

public func CCJobNone() -> Int32 = 0
public func CCJobCourier() -> Int32 = 1
public func CCJobTakeover() -> Int32 = 2
public func CCJobWhistle() -> Int32 = 3
public func CCJobMeeting() -> Int32 = 4
public func CCJobBlackSite() -> Int32 = 5
public func CCJobFreight() -> Int32 = 6
public func CCJobAudit() -> Int32 = 7
public func CCJobKinds() -> Int32 = 8   // one past the last, for per-kind counts

public func CCJobOffered() -> Int32 = 1    // asked by text, no answer yet
public func CCJobOn() -> Int32 = 2         // on: waiting for its time, or under way
