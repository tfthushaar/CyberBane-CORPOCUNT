module CyberbaneCorpo

// The save of what V buys from a corporation: money put into it, and a security contract for people V may hire away. A book
// of its own, so it never touches another's save. Persistent Int32 and Float only.

public class CCServiceBook extends ScriptableSystem {
  // Per corporation: the game day of V's last contribution plus one, and what V has put in altogether.
  private persistent let m_investDay: array<Int32>;
  private persistent let m_invested: array<Int32>;
  // The security contract open now: whose (plus one, 0 for none), where its people wait, until when, and how many V has
  // hired from it.
  private persistent let m_hireCorp: Int32;
  private persistent let m_hireX: Float;
  private persistent let m_hireY: Float;
  private persistent let m_hireZ: Float;
  private persistent let m_hireUntil: Float;
  private persistent let m_hireTaken: Int32;
  // When a corporation will write the next one.
  private persistent let m_hireNextAt: Float;

  public static func Get(game: GameInstance) -> ref<CCServiceBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneCorpo.CCServiceBook") as CCServiceBook : null;
  }

  public func Clear() -> Void {
    ArrayClear(this.m_investDay);
    ArrayClear(this.m_invested);
    this.CloseHire(0.0);
  }

  private func Ok(corp: Int32) -> Bool {
    let n = CCCorpCount();
    while ArraySize(this.m_investDay) < n { ArrayPush(this.m_investDay, 0); }
    while ArraySize(this.m_invested) < n { ArrayPush(this.m_invested, 0); }
    return corp >= 0 && corp < n;
  }

  public func InvestedOn(corp: Int32, day: Int32) -> Bool { return this.Ok(corp) && this.m_investDay[corp] == day + 1; }
  public func Invested(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_invested[corp] : 0; }

  public func Invest(corp: Int32, day: Int32, amount: Int32) -> Void {
    if this.Ok(corp) {
      this.m_investDay[corp] = day + 1;
      this.m_invested[corp] += Max(amount, 0);
    }
  }

  public func HireOpen() -> Bool { return this.m_hireCorp > 0; }
  public func HireCorp() -> Int32 { return this.m_hireCorp - 1; }
  public func HirePlace() -> Vector4 { return new Vector4(this.m_hireX, this.m_hireY, this.m_hireZ, 1.0); }
  public func HireUntil() -> Float { return this.m_hireUntil; }
  public func HoldHire(until: Float) -> Void { this.m_hireUntil = until; }
  public func HireTaken() -> Int32 { return this.m_hireTaken; }
  public func AddHired() -> Void { this.m_hireTaken += 1; }
  public func HireNextAt() -> Float { return this.m_hireNextAt; }

  public func OpenHire(corp: Int32, at: Vector4, until: Float) -> Void {
    this.m_hireCorp = corp + 1;
    this.m_hireX = at.X;
    this.m_hireY = at.Y;
    this.m_hireZ = at.Z;
    this.m_hireUntil = until;
    this.m_hireTaken = 0;
  }

  public func CloseHire(nextAt: Float) -> Void {
    this.m_hireCorp = 0;
    this.m_hireX = 0.0;
    this.m_hireY = 0.0;
    this.m_hireZ = 0.0;
    this.m_hireUntil = 0.0;
    this.m_hireTaken = 0;
    this.m_hireNextAt = nextAt;
  }
}
