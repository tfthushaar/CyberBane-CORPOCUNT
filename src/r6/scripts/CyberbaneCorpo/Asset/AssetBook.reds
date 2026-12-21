module CyberbaneCorpo

// The Asset's save (corpo.md 23): Bianca's trust, the contract on offer or under way, the ledger of contracts, the
// targets who got away, the other Assets, the burn notice, the heat, and a poaching offer coming. A book of its own, so it
// never touches another's save. Persistent arrays of CName, Int32 and Float only.

public func CCContractNone() -> Int32 = 0
public func CCContractQuiet() -> Int32 = 1
public func CCContractMessage() -> Int32 = 2
public func CCContractAccident() -> Int32 = 3
public func CCContractLift() -> Int32 = 4
public func CCContractSweep() -> Int32 = 5
public func CCContractProxy() -> Int32 = 6

public func CCContractOffered() -> Int32 = 1
public func CCContractOn() -> Int32 = 2

// A contract's outcome in the ledger.
public func CCLedgerClean() -> Int32 = 1
public func CCLedgerMessy() -> Int32 = 2
public func CCLedgerFailed() -> Int32 = 3

public class CCAssetBook extends ScriptableSystem {
  private persistent let m_trust: Int32;
  private persistent let m_trustSet: Bool;
  // The contract.
  private persistent let m_serial: Int32;
  private persistent let m_kind: Int32;
  private persistent let m_state: Int32;
  private persistent let m_client: Int32;
  private persistent let m_target: Int32;
  // Method bits the client forbids (a Quiet One's "no guns"), and whether the hour is known.
  private persistent let m_forbid: Int32;
  private persistent let m_intel: Bool;
  // The place, and a Lift's car.
  private persistent let m_place: array<Float>;
  private persistent let m_car: array<Float>;
  private persistent let m_offeredAt: Float;
  private persistent let m_from: Float;
  private persistent let m_until: Float;
  private persistent let m_arrive: Float;
  private persistent let m_pay: Int32;
  private persistent let m_nextAt: Float;
  // The ledger: the last ten outcomes, newest last; clean ones in a row; messy ones ever; contracts per client; rival
  // Assets killed; and which corporations V has worked for (bits).
  private persistent let m_outcomes: array<Int32>;
  private persistent let m_cleanRun: Int32;
  private persistent let m_messy: Int32;
  private persistent let m_byClient: array<Int32>;
  private persistent let m_assetsKilled: Int32;
  private persistent let m_clients: Int32;
  // Targets who got away, as Cyberbane's Rivals: their id, the client who still wants them, and what closing it pays.
  private persistent let m_openRival: array<Int32>;
  private persistent let m_openClient: array<Int32>;
  private persistent let m_openPay: array<Int32>;
  // Other corporations' Assets sent after V: their Rival id and whose they are.
  private persistent let m_assetRival: array<Int32>;
  private persistent let m_assetCorp: array<Int32>;
  // The burn notice: the client (plus one, 0 for none), until when, and its Asset's Rival id.
  private persistent let m_burnCorp: Int32;
  private persistent let m_burnUntil: Float;
  private persistent let m_burnAsset: Int32;
  // Heat per corporation: the posture layer's handle and its end.
  private persistent let m_heatLayer: array<Int32>;
  private persistent let m_heatUntil: array<Float>;
  // A corporation's offer for one of V's crew: the member, the corporation, when it comes; and the next look.
  private persistent let m_poachMember: Int32;
  private persistent let m_poachCorp: Int32;
  private persistent let m_poachAt: Float;
  private persistent let m_nextPoachAt: Float;
  // A contract handed to the crew: the client (plus one).
  private persistent let m_crewClient: Int32;

  public static func Get(game: GameInstance) -> ref<CCAssetBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneCorpo.CCAssetBook") as CCAssetBook : null;
  }

  public func Clear() -> Void {
    this.m_trust = 0;
    this.m_trustSet = false;
    this.End();
    this.m_nextAt = 0.0;
    ArrayClear(this.m_outcomes);
    this.m_cleanRun = 0;
    this.m_messy = 0;
    ArrayClear(this.m_byClient);
    this.m_assetsKilled = 0;
    this.m_clients = 0;
    ArrayClear(this.m_openRival);
    ArrayClear(this.m_openClient);
    ArrayClear(this.m_openPay);
    ArrayClear(this.m_assetRival);
    ArrayClear(this.m_assetCorp);
    this.m_burnCorp = 0;
    this.m_burnUntil = 0.0;
    this.m_burnAsset = 0;
    ArrayClear(this.m_heatLayer);
    ArrayClear(this.m_heatUntil);
    this.m_poachMember = 0;
    this.m_poachCorp = 0;
    this.m_poachAt = 0.0;
    this.m_nextPoachAt = 0.0;
    this.m_crewClient = 0;
  }

  // ---- Trust: 0 to 100, from 50 ----
  public func Trust() -> Int32 { return this.m_trustSet ? this.m_trust : CCConfig.TrustStart(); }
  public func AddTrust(delta: Int32) -> Void {
    this.m_trust = Clamp(this.Trust() + delta, 0, 100);
    this.m_trustSet = true;
  }

  // ---- The contract ----
  public func Begin(kind: Int32, client: Int32, target: Int32, forbid: Int32, at: Vector4, now: Float, from: Float,
                    until: Float, arrive: Float, pay: Int32) -> Void {
    this.m_serial += 1;
    this.m_kind = kind;
    this.m_state = CCContractOffered();
    this.m_client = client;
    this.m_target = target;
    this.m_forbid = forbid;
    this.m_intel = false;
    ArrayClear(this.m_place);
    ArrayPush(this.m_place, at.X);
    ArrayPush(this.m_place, at.Y);
    ArrayPush(this.m_place, at.Z);
    ArrayClear(this.m_car);
    this.m_offeredAt = now;
    this.m_from = from;
    this.m_until = until;
    this.m_arrive = arrive;
    this.m_pay = pay;
  }

  public func End() -> Void {
    this.m_kind = CCContractNone();
    this.m_state = 0;
    this.m_client = -1;
    this.m_target = -1;
    this.m_forbid = 0;
    this.m_intel = false;
    ArrayClear(this.m_place);
    ArrayClear(this.m_car);
  }

  public func Serial() -> Int32 { return this.m_serial; }
  public func Kind() -> Int32 { return this.m_kind; }
  public func State() -> Int32 { return this.m_state; }
  public func SetState(s: Int32) -> Void { this.m_state = s; }
  public func Client() -> Int32 { return this.m_kind == CCContractNone() ? -1 : this.m_client; }
  public func Target() -> Int32 { return this.m_kind == CCContractNone() ? -1 : this.m_target; }
  public func Forbid() -> Int32 { return this.m_forbid; }
  public func Intel() -> Bool { return this.m_intel; }
  public func SetIntel() -> Void { this.m_intel = true; }
  public func Place() -> Vector4 {
    return ArraySize(this.m_place) >= 3 ? new Vector4(this.m_place[0], this.m_place[1], this.m_place[2], 1.0) : new Vector4(0.0, 0.0, 0.0, 1.0);
  }
  public func HasCar() -> Bool { return ArraySize(this.m_car) >= 3; }
  public func Car() -> Vector4 {
    return this.HasCar() ? new Vector4(this.m_car[0], this.m_car[1], this.m_car[2], 1.0) : new Vector4(0.0, 0.0, 0.0, 1.0);
  }
  public func SetCar(at: Vector4) -> Void {
    ArrayClear(this.m_car);
    ArrayPush(this.m_car, at.X);
    ArrayPush(this.m_car, at.Y);
    ArrayPush(this.m_car, at.Z);
  }
  public func OfferedAt() -> Float { return this.m_offeredAt; }
  public func From() -> Float { return this.m_from; }
  public func Until() -> Float { return this.m_until; }
  public func Arrive() -> Float { return this.m_arrive; }
  // Every hour of the contract moved later by `by` seconds (Asset.reds, Accept).
  public func PushBack(by: Float) -> Void {
    this.m_from += by;
    this.m_until += by;
    this.m_arrive += by;
  }
  // They come now, and the hours stay open until `t` (Asset.reds, Await).
  public func SetArrive(t: Float) -> Void { this.m_arrive = t; }
  public func HoldOpen(t: Float) -> Void { this.m_until = t; }
  public func Pay() -> Int32 { return this.m_pay; }
  public func NextAt() -> Float { return this.m_nextAt; }
  public func SetNextAt(t: Float) -> Void { this.m_nextAt = t; }

  // ---- The ledger ----
  public func Record(outcome: Int32, client: Int32) -> Void {
    ArrayPush(this.m_outcomes, outcome);
    while ArraySize(this.m_outcomes) > 10 {
      ArrayErase(this.m_outcomes, 0);
    }
    this.m_cleanRun = outcome == CCLedgerClean() ? this.m_cleanRun + 1 : 0;
    if outcome == CCLedgerMessy() {
      this.m_messy += 1;
    }
    if client >= 0 && client < CCCorpCount() {
      while ArraySize(this.m_byClient) < CCCorpCount() {
        ArrayPush(this.m_byClient, 0);
      }
      this.m_byClient[client] += 1;
      this.m_clients = this.m_clients | CCBit(client);
    }
  }
  public func Outcomes() -> array<Int32> { return this.m_outcomes; }
  public func CleanRun() -> Int32 { return this.m_cleanRun; }
  public func Messy() -> Int32 { return this.m_messy; }
  public func ByClient(corp: Int32) -> Int32 { return corp >= 0 && corp < ArraySize(this.m_byClient) ? this.m_byClient[corp] : 0; }
  public func WorkedFor(corp: Int32) -> Bool { return (this.m_clients & CCBit(corp)) != 0; }
  public func AssetsKilled() -> Int32 { return this.m_assetsKilled; }
  public func AddAssetKilled() -> Void { this.m_assetsKilled += 1; }

  // ---- Targets who got away ----
  public func OpenCount() -> Int32 { return Min(ArraySize(this.m_openRival), Min(ArraySize(this.m_openClient), ArraySize(this.m_openPay))); }
  public func OpenRival(i: Int32) -> Int32 { return this.m_openRival[i]; }
  public func OpenClient(i: Int32) -> Int32 { return this.m_openClient[i]; }
  public func OpenPay(i: Int32) -> Int32 { return this.m_openPay[i]; }
  public func AddOpen(rival: Int32, client: Int32, pay: Int32) -> Void {
    if rival > 0 && this.OpenIndex(rival) < 0 && this.OpenCount() < CCConfig.OpenMost() {
      ArrayPush(this.m_openRival, rival);
      ArrayPush(this.m_openClient, client);
      ArrayPush(this.m_openPay, pay);
    }
  }
  public func OpenIndex(rival: Int32) -> Int32 {
    let i = 0;
    while i < this.OpenCount() {
      if this.m_openRival[i] == rival {
        return i;
      }
      i += 1;
    }
    return -1;
  }
  public func DropOpen(i: Int32) -> Void {
    if i >= 0 && i < this.OpenCount() {
      ArrayErase(this.m_openRival, i);
      ArrayErase(this.m_openClient, i);
      ArrayErase(this.m_openPay, i);
    }
  }

  // ---- Other Assets ----
  public func AssetCount() -> Int32 { return Min(ArraySize(this.m_assetRival), ArraySize(this.m_assetCorp)); }
  public func AssetRival(i: Int32) -> Int32 { return this.m_assetRival[i]; }
  public func AssetCorp(i: Int32) -> Int32 { return this.m_assetCorp[i]; }
  public func AddAsset(rival: Int32, corp: Int32) -> Void {
    if rival > 0 && this.AssetIndex(rival) < 0 {
      ArrayPush(this.m_assetRival, rival);
      ArrayPush(this.m_assetCorp, corp);
    }
  }
  public func AssetIndex(rival: Int32) -> Int32 {
    let i = 0;
    while i < this.AssetCount() {
      if this.m_assetRival[i] == rival {
        return i;
      }
      i += 1;
    }
    return -1;
  }
  public func DropAsset(i: Int32) -> Void {
    if i >= 0 && i < this.AssetCount() {
      ArrayErase(this.m_assetRival, i);
      ArrayErase(this.m_assetCorp, i);
    }
  }

  // ---- The burn notice ----
  public func Burned(now: Float) -> Bool { return this.m_burnCorp > 0 && now < this.m_burnUntil; }
  public func BurnCorp() -> Int32 { return this.m_burnCorp - 1; }
  public func BurnUntil() -> Float { return this.m_burnUntil; }
  public func BurnAsset() -> Int32 { return this.m_burnAsset; }
  public func Burn(corp: Int32, until: Float, asset: Int32) -> Void {
    this.m_burnCorp = corp + 1;
    this.m_burnUntil = until;
    this.m_burnAsset = asset;
  }
  public func Unburn() -> Void {
    this.m_burnCorp = 0;
    this.m_burnUntil = 0.0;
    this.m_burnAsset = 0;
  }

  // ---- Heat ----
  public func HeatLayer(corp: Int32) -> Int32 { return corp >= 0 && corp < ArraySize(this.m_heatLayer) ? this.m_heatLayer[corp] : 0; }
  public func HeatUntil(corp: Int32) -> Float { return corp >= 0 && corp < ArraySize(this.m_heatUntil) ? this.m_heatUntil[corp] : 0.0; }
  public func SetHeat(corp: Int32, handle: Int32, until: Float) -> Void {
    while ArraySize(this.m_heatLayer) < CCCorpCount() {
      ArrayPush(this.m_heatLayer, 0);
    }
    while ArraySize(this.m_heatUntil) < CCCorpCount() {
      ArrayPush(this.m_heatUntil, 0.0);
    }
    if corp >= 0 && corp < CCCorpCount() {
      this.m_heatLayer[corp] = handle;
      this.m_heatUntil[corp] = until;
    }
  }

  // ---- Poaching ----
  public func PoachMember() -> Int32 { return this.m_poachMember; }
  public func PoachCorp() -> Int32 { return this.m_poachCorp; }
  public func PoachAt() -> Float { return this.m_poachAt; }
  public func Poach(member: Int32, corp: Int32, at: Float) -> Void {
    this.m_poachMember = member;
    this.m_poachCorp = corp;
    this.m_poachAt = at;
  }
  public func NextPoachAt() -> Float { return this.m_nextPoachAt; }
  public func SetNextPoachAt(t: Float) -> Void { this.m_nextPoachAt = t; }

  // ---- A contract handed to the crew ----
  public func CrewClient() -> Int32 { return this.m_crewClient - 1; }
  public func SetCrewClient(corp: Int32) -> Void { this.m_crewClient = corp + 1; }
}
