module CyberbaneCorpo

// What the corporations do back (corpo.md 6.3 and 7), kept in the save: per corporation, when it last sent a team, the
// teams V has beaten, the price Legal put on V, and the handle of the City Center price it set. Its own book, so nothing
// of the ledger changes shape for it. Handles are Cyberbane's, which keeps the factors themselves in the save.

public class CCResponseBook extends ScriptableSystem {
  private persistent let m_teamAt: array<Float>;
  // Teams beaten while the file was at Termination or worse (Bad for Business counts these), and in all.
  private persistent let m_beatenAtTop: array<Int32>;
  private persistent let m_beaten: array<Int32>;
  // The price on V that Legal put up, 0 for none.
  private persistent let m_bounty: array<Int32>;
  private persistent let m_priceHandle: array<Int32>;
  private persistent let m_priceTier: array<Int32>;
  private persistent let m_priceUntil: array<Float>;

  public static func Get(game: GameInstance) -> ref<CCResponseBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneCorpo.CCResponseBook") as CCResponseBook : null;
  }

  public func Clear() -> Void {
    ArrayClear(this.m_teamAt);
    ArrayClear(this.m_beatenAtTop);
    ArrayClear(this.m_beaten);
    ArrayClear(this.m_bounty);
    ArrayClear(this.m_priceHandle);
    ArrayClear(this.m_priceTier);
    ArrayClear(this.m_priceUntil);
  }

  private func Ok(corp: Int32) -> Bool {
    let n = CCCorpCount();
    while ArraySize(this.m_teamAt) < n { ArrayPush(this.m_teamAt, 0.0); }
    while ArraySize(this.m_beatenAtTop) < n { ArrayPush(this.m_beatenAtTop, 0); }
    while ArraySize(this.m_beaten) < n { ArrayPush(this.m_beaten, 0); }
    while ArraySize(this.m_bounty) < n { ArrayPush(this.m_bounty, 0); }
    while ArraySize(this.m_priceHandle) < n { ArrayPush(this.m_priceHandle, 0); }
    while ArraySize(this.m_priceTier) < n { ArrayPush(this.m_priceTier, 0); }
    while ArraySize(this.m_priceUntil) < n { ArrayPush(this.m_priceUntil, 0.0); }
    return corp >= 0 && corp < n && corp < ArraySize(this.m_teamAt) && corp < ArraySize(this.m_beatenAtTop)
        && corp < ArraySize(this.m_beaten) && corp < ArraySize(this.m_bounty) && corp < ArraySize(this.m_priceHandle)
        && corp < ArraySize(this.m_priceTier) && corp < ArraySize(this.m_priceUntil);
  }

  public func TeamAt(corp: Int32) -> Float { return this.Ok(corp) ? this.m_teamAt[corp] : 0.0; }
  public func SetTeamAt(corp: Int32, t: Float) -> Void { if this.Ok(corp) { this.m_teamAt[corp] = t; } }
  public func BeatenAtTop(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_beatenAtTop[corp] : 0; }
  public func Beaten(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_beaten[corp] : 0; }

  public func AddBeaten(corp: Int32, atTop: Bool) -> Void {
    if this.Ok(corp) {
      this.m_beaten[corp] += 1;
      if atTop {
        this.m_beatenAtTop[corp] += 1;
      }
    }
  }

  public func ClearBeatenAtTop(corp: Int32) -> Void { if this.Ok(corp) { this.m_beatenAtTop[corp] = 0; } }
  public func Bounty(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_bounty[corp] : 0; }
  public func SetBounty(corp: Int32, amount: Int32) -> Void { if this.Ok(corp) { this.m_bounty[corp] = Max(amount, 0); } }
  public func PriceHandle(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_priceHandle[corp] : 0; }
  public func PriceTier(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_priceTier[corp] : 0; }
  public func PriceUntil(corp: Int32) -> Float { return this.Ok(corp) ? this.m_priceUntil[corp] : 0.0; }

  public func SetPrice(corp: Int32, handle: Int32, tier: Int32, until: Float) -> Void {
    if this.Ok(corp) {
      this.m_priceHandle[corp] = handle;
      this.m_priceTier[corp] = tier;
      this.m_priceUntil[corp] = until;
    }
  }
}
