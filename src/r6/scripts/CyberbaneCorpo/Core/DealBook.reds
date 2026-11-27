module CyberbaneCorpo

// V's dealings with the corporations beyond the file, kept in the save: a whistleblower's files V holds and who wants
// them, the whistleblowers V let walk, the stake V holds in each corporation as last seen (so a seat on the board is
// news once), the board's directives, and the executives V met.

public class CCDealBook extends ScriptableSystem {
  // Per corporation that lost them: files V holds (0 or 1), and the corporation that tipped V off, plus one.
  private persistent let m_files: array<Int32>;
  private persistent let m_filesFor: array<Int32>;
  private persistent let m_spared: Int32;
  // Per corporation: NCSE's tier of V's stake as last seen, and the game day of the board's last directive plus one.
  private persistent let m_shareTier: array<Int32>;
  private persistent let m_directiveDay: array<Int32>;
  // Bits by corporation: its rivals have noted V's seat on its board; an executive of it has met V (Bad for Business).
  private persistent let m_rivalsNoted: Int32;
  private persistent let m_met: Int32;
  private persistent let m_filesSold: Int32;
  // Per corporation: the posture layer a board seat keeps on (Cyberbane's handle) and when it runs out. Kept in the save
  // so a load renews the one layer instead of laying a second over it.
  private persistent let m_boardLayer: array<Int32>;
  private persistent let m_boardUntil: array<Float>;

  public static func Get(game: GameInstance) -> ref<CCDealBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneCorpo.CCDealBook") as CCDealBook : null;
  }

  public func Clear() -> Void {
    ArrayClear(this.m_files);
    ArrayClear(this.m_filesFor);
    this.m_spared = 0;
    ArrayClear(this.m_shareTier);
    ArrayClear(this.m_directiveDay);
    this.m_rivalsNoted = 0;
    this.m_met = 0;
    this.m_filesSold = 0;
    ArrayClear(this.m_boardLayer);
    ArrayClear(this.m_boardUntil);
  }

  private func Ok(corp: Int32) -> Bool {
    let n = CCCorpCount();
    while ArraySize(this.m_files) < n { ArrayPush(this.m_files, 0); }
    while ArraySize(this.m_filesFor) < n { ArrayPush(this.m_filesFor, 0); }
    while ArraySize(this.m_shareTier) < n { ArrayPush(this.m_shareTier, 0); }
    while ArraySize(this.m_directiveDay) < n { ArrayPush(this.m_directiveDay, 0); }
    while ArraySize(this.m_boardLayer) < n { ArrayPush(this.m_boardLayer, 0); }
    while ArraySize(this.m_boardUntil) < n { ArrayPush(this.m_boardUntil, 0.0); }
    return corp >= 0 && corp < n && corp < ArraySize(this.m_files) && corp < ArraySize(this.m_filesFor)
        && corp < ArraySize(this.m_shareTier) && corp < ArraySize(this.m_directiveDay)
        && corp < ArraySize(this.m_boardLayer) && corp < ArraySize(this.m_boardUntil);
  }

  public func HasFiles(corp: Int32) -> Bool { return this.Ok(corp) && this.m_files[corp] > 0; }
  public func FilesFor(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_filesFor[corp] - 1 : -1; }

  public func TakeFiles(corp: Int32, buyer: Int32) -> Void {
    if this.Ok(corp) {
      this.m_files[corp] = 1;
      this.m_filesFor[corp] = buyer + 1;
    }
  }

  public func DropFiles(corp: Int32, sold: Bool) -> Void {
    if this.Ok(corp) {
      this.m_files[corp] = 0;
      this.m_filesFor[corp] = 0;
      if sold {
        this.m_filesSold += 1;
      }
    }
  }

  public func FilesSold() -> Int32 { return this.m_filesSold; }
  public func Spared() -> Int32 { return this.m_spared; }
  public func AddSpared() -> Void { this.m_spared += 1; }
  public func ShareTier(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_shareTier[corp] : 0; }
  public func SetShareTier(corp: Int32, tier: Int32) -> Void { if this.Ok(corp) { this.m_shareTier[corp] = tier; } }

  // A directive needs a week since the last one.
  public func DirectiveDue(corp: Int32, day: Int32) -> Bool {
    return this.Ok(corp) && (this.m_directiveDay[corp] == 0 || day + 1 - this.m_directiveDay[corp] >= 7);
  }

  public func SetDirective(corp: Int32, day: Int32) -> Void { if this.Ok(corp) { this.m_directiveDay[corp] = day + 1; } }
  public func RivalsNoted(corp: Int32) -> Bool { return (this.m_rivalsNoted & CCBit(corp)) != 0; }
  public func SetRivalsNoted(corp: Int32) -> Void { this.m_rivalsNoted = this.m_rivalsNoted | CCBit(corp); }
  public func Met(corp: Int32) -> Bool { return (this.m_met & CCBit(corp)) != 0; }
  public func SetMet(corp: Int32) -> Void { this.m_met = this.m_met | CCBit(corp); }

  public func BoardLayer(corp: Int32) -> Int32 { return this.Ok(corp) ? this.m_boardLayer[corp] : 0; }
  public func BoardUntil(corp: Int32) -> Float { return this.Ok(corp) ? this.m_boardUntil[corp] : 0.0; }

  public func SetBoardLayer(corp: Int32, handle: Int32, until: Float) -> Void {
    if this.Ok(corp) {
      this.m_boardLayer[corp] = handle;
      this.m_boardUntil[corp] = until;
    }
  }
}
