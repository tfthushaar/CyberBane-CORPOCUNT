module CyberbaneCorpo

// The programs (corpo.md 11), kept in the save: the one V is on, with which corporation, how long V has served of it,
// what has been docked, the gangs' cold shoulder while it lasts, and the Severance team still owed. One program at a time.

public func CCProgramNone() -> Int32 = 0
public func CCProgramInternship() -> Int32 = 1
public func CCProgramRetainer() -> Int32 = 2

// V is on a program with this corporation now.
public func CCOnProgramWith(game: GameInstance, corp: Int32) -> Bool {
  let book = CCProgramBook.Get(game);
  return corp >= 0 && IsDefined(book) && book.Kind() != CCProgramNone() && book.Corp() == corp;
}

public class CCProgramBook extends ScriptableSystem {
  private persistent let m_kind: Int32;
  // The corporation plus one (0 for none).
  private persistent let m_corp: Int32;
  // Game seconds served while Cyberbane's clocks ran (a story hold stops the count), and how long the term is.
  private persistent let m_served: Float;
  private persistent let m_term: Float;
  private persistent let m_docked: Int32;
  private persistent let m_extensions: Int32;
  // When HR next asks something of V, and when a retainer next pays.
  private persistent let m_requestAt: Float;
  private persistent let m_payAt: Float;
  // Retainer jobs V never answered.
  private persistent let m_misses: Int32;
  // The posture layers on the gangs while an internship runs (Cyberbane's handles).
  private persistent let m_layers: array<Int32>;
  // An offer waiting for V's answer: its corporation plus one, its kind, and since when.
  private persistent let m_offerCorp: Int32;
  private persistent let m_offerKind: Int32;
  private persistent let m_offerAt: Float;
  // The earliest the next offer may come.
  private persistent let m_nextOfferAt: Float;
  // Severance: the corporation plus one whose exit interview is owed, and when.
  private persistent let m_exitCorp: Int32;
  private persistent let m_exitAt: Float;
  // Bits by corporation: it will never offer V a program again (a breach, or a nation that hates it took V in).
  private persistent let m_barred: Int32;
  private persistent let m_internships: Int32;

  public static func Get(game: GameInstance) -> ref<CCProgramBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneCorpo.CCProgramBook") as CCProgramBook : null;
  }

  public func Clear() -> Void {
    this.End();
    this.m_offerCorp = 0;
    this.m_offerKind = 0;
    this.m_offerAt = 0.0;
    this.m_nextOfferAt = 0.0;
    this.m_exitCorp = 0;
    this.m_exitAt = 0.0;
    this.m_barred = 0;
    this.m_internships = 0;
  }

  // The program is over, however it went. Its layers are taken off by the caller first.
  public func End() -> Void {
    this.m_kind = CCProgramNone();
    this.m_corp = 0;
    this.m_served = 0.0;
    this.m_term = 0.0;
    this.m_docked = 0;
    this.m_extensions = 0;
    this.m_requestAt = 0.0;
    this.m_payAt = 0.0;
    this.m_misses = 0;
    ArrayClear(this.m_layers);
  }

  public func Begin(kind: Int32, corp: Int32, term: Float, now: Float) -> Void {
    this.End();
    this.m_kind = kind;
    this.m_corp = corp + 1;
    this.m_term = term;
    this.m_requestAt = now;
    this.m_payAt = now;
  }

  public func Kind() -> Int32 { return this.m_kind; }
  public func Corp() -> Int32 { return this.m_corp - 1; }
  public func Served() -> Float { return this.m_served; }
  public func Serve(seconds: Float) -> Void { this.m_served += MaxF(seconds, 0.0); }
  public func Term() -> Float { return this.m_term; }
  public func Extend(term: Float) -> Void {
    this.m_served = 0.0;
    this.m_term = term;
    this.m_extensions += 1;
  }
  public func Extensions() -> Int32 { return this.m_extensions; }
  public func Docked() -> Int32 { return this.m_docked; }
  public func Dock(amount: Int32) -> Void { this.m_docked += Max(amount, 0); }
  public func RequestAt() -> Float { return this.m_requestAt; }
  public func SetRequestAt(t: Float) -> Void { this.m_requestAt = t; }
  public func PayAt() -> Float { return this.m_payAt; }
  public func SetPayAt(t: Float) -> Void { this.m_payAt = t; }
  public func Misses() -> Int32 { return this.m_misses; }
  public func AddMiss() -> Void { this.m_misses += 1; }
  public func Layers() -> array<Int32> { return this.m_layers; }
  public func AddLayer(handle: Int32) -> Void { if handle > 0 { ArrayPush(this.m_layers, handle); } }

  public func OfferCorp() -> Int32 { return this.m_offerCorp - 1; }
  public func OfferKind() -> Int32 { return this.m_offerKind; }
  public func OfferAt() -> Float { return this.m_offerAt; }

  public func SetOffer(corp: Int32, kind: Int32, at: Float) -> Void {
    this.m_offerCorp = corp + 1;
    this.m_offerKind = kind;
    this.m_offerAt = at;
  }

  public func ClearOffer() -> Void {
    this.m_offerCorp = 0;
    this.m_offerKind = 0;
    this.m_offerAt = 0.0;
  }

  public func NextOfferAt() -> Float { return this.m_nextOfferAt; }
  public func SetNextOfferAt(t: Float) -> Void { this.m_nextOfferAt = t; }
  public func ExitCorp() -> Int32 { return this.m_exitCorp - 1; }
  public func ExitAt() -> Float { return this.m_exitAt; }

  public func SetExit(corp: Int32, at: Float) -> Void {
    this.m_exitCorp = corp + 1;
    this.m_exitAt = at;
  }

  public func Barred(corp: Int32) -> Bool { return (this.m_barred & CCBit(corp)) != 0; }
  public func Bar(corp: Int32) -> Void { this.m_barred = this.m_barred | CCBit(corp); }
  public func Internships() -> Int32 { return this.m_internships; }
  public func AddInternship() -> Void { this.m_internships += 1; }
}
