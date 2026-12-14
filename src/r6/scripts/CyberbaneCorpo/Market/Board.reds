module CyberbaneCorpo

// Owning a piece of the corporation (NCSE's stakes, read in Market/Shares.reds).
//
// A corporation treats its shareholders as money, the way it treats everything else. Any holder hears from Investor
// Relations. From 1% V's file grows a little slower and settling costs less; from 5% the corporation issues V its
// partner code, the file fades twice as fast and Legal never puts a price on a shareholder of note. At 20%, a seat on the
// board: the corporation handles V's file inside the building and sends nobody, its people treat V as one of the board,
// once a week the board can close V's file outright, and its rivals open a file on V for sitting there. At 50% V owns
// it: the file is closed for good and its security stands with V when V is hunted.
//
// Corpo/Board (API level 3) tells the family V's rung at each corporation, 0 to 5, whenever it changes and once a
// session, as Corpo/Tier does, so a listener keeps no saved copy.

@if(ModuleExists("Cyberbane.Api2"))
public class CCBoard {
  public let core: wref<CCCore>;
  // This session, as last read from NCSE.
  private let m_stakes: array<Float>;
  private let m_shares: array<Int32>;
  private let m_readable: Bool;
  // The rung each corporation was last signalled at (Corpo/Board), this session; -1 not yet.
  private let m_sentTier: array<Int32>;
  // NCSE installed and its market not up yet, before the first read this session: the rungs the save has (CCDealBook),
  // so a seat on the board doesn't drop for the minute after every load. Empty once read, or when not waiting.
  private let m_held: array<Int32>;
  private let m_waitLooks: Int32;

  public func Reset() -> Void {
    ArrayClear(this.m_stakes);
    ArrayClear(this.m_shares);
    ArrayClear(this.m_held);
    this.m_readable = false;
    this.m_waitLooks = 0;
  }

  public func Readable() -> Bool { return this.m_readable; }

  // Waiting on NCSE's first read, the saved rungs standing in for it.
  public func Waiting() -> Bool { return !this.m_readable && ArraySize(this.m_held) > 0; }

  public func Stake(corp: Int32) -> Float {
    return corp >= 0 && corp < ArraySize(this.m_stakes) ? this.m_stakes[corp] : 0.0;
  }

  public func Shares(corp: Int32) -> Int32 {
    return corp >= 0 && corp < ArraySize(this.m_shares) ? this.m_shares[corp] : 0;
  }

  // NCSE's tier of V's stake now, the saved one while NCSE is still loading; none with stock switched off or NCSE missing.
  public func Tier(corp: Int32) -> Int32 {
    if !this.m_readable && corp >= 0 && corp < ArraySize(this.m_held) {
      return this.m_held[corp];
    }
    return CCShareTierOf(this.Stake(corp));
  }

  private func HoldSaved(game: GameInstance) -> Void {
    let deals = CCDealBook.Get(game);
    ArrayClear(this.m_held);
    let i = 0;
    while i < CCCorpCount() {
      ArrayPush(this.m_held, IsDefined(deals) ? deals.ShareTier(i) : CCShareNone());
      i += 1;
    }
  }

  private func SignalTiers(game: GameInstance) -> Void {
    let c = this.core;
    while ArraySize(this.m_sentTier) < CCCorpCount() {
      ArrayPush(this.m_sentTier, -1);
    }
    let i = 0;
    while i < CCCorpCount() {
      let tier = c.CorpOn(game, i) ? this.Tier(i) : CCShareNone();
      if tier != this.m_sentTier[i] {
        this.m_sentTier[i] = tier;
        c.l3.Emit(game, n"Corpo/Board", CCCorpFaction(i), tier);
      }
      i += 1;
    }
  }

  public func Tick(game: GameInstance, ticks: Int32) -> Void {
    let c = this.core;
    if ticks % CCConfig.SharesLookEveryTicks() != 1 {
      return;
    }
    if !CCS(game).shares {
      this.Reset();
      this.DropAllLayers(game);
      this.SignalTiers(game);
      return;
    }
    let stakes: array<Float>;
    let shares: array<Int32>;
    let read = CCReadStakes(game, stakes, shares);
    // NCSE there and its market not up yet: what was last read stands, or before that what the save says. Nothing
    // changes and nothing is said until a real read. "My holdings disappeared after loading."
    if !read && CCNcseFound() && this.m_waitLooks < CCConfig.SharesWaitLooks() {
      this.m_waitLooks += 1;
      if !this.m_readable && ArraySize(this.m_held) == 0 {
        this.HoldSaved(game);
        this.SignalTiers(game);
      }
      return;
    }
    if read {
      this.m_waitLooks = 0;
    }
    ArrayClear(this.m_held);
    this.m_readable = read;
    this.m_stakes = stakes;
    this.m_shares = shares;
    this.SignalTiers(game);
    let deals = CCDealBook.Get(game);
    if !IsDefined(deals) || !this.m_readable {
      return;
    }
    let i = 0;
    while i < CCCorpCount() {
      if c.CorpOn(game, i) {
        let tier = this.Tier(i);
        // News waits for V to be known, and for the story to be off the stage.
        if tier != deals.ShareTier(i) && c.VKnown(game) && !c.l3.ClockHeld(game) {
          this.Changed(game, deals, i, deals.ShareTier(i), tier);
        }
        if tier >= CCShareBoard() {
          this.KeepLayer(game, deals, i);
        } else {
          this.DropLayer(game, deals, i);
        }
        if tier >= CCShareControl() {
          c.ledger.WriteOff(game, i, 0);
        }
      }
      i += 1;
    }
  }

  private func Changed(game: GameInstance, deals: ref<CCDealBook>, corp: Int32, was: Int32, tier: Int32) -> Void {
    let c = this.core;
    deals.SetShareTier(corp, tier);
    let name = CCCorpName(corp);
    if tier > was {
      let book = CCLiabilityBook.Get(game);
      if IsDefined(book) {
        book.AddIncident(corp, CCIncidentShareholder(), tier, n"", CCGameSeconds(game));
      }
      c.Say(game, corp, CCDeskLine(CCDeskInvestorRelations(), CCTf(CCShareRiseKey(tier), [name])));
      if tier >= CCShareBoard() && was < CCShareBoard() {
        c.l3.UnlockTitle(game, CCTitleId(CCTitleBoard()));
        c.l3.Emit(game, n"Corpo/Board", CCCorpFaction(corp), tier);
        c.response.CancelBounty(game, corp);
        this.RivalsNotice(game, deals, corp);
      }
      if tier >= CCShareControl() {
        c.l3.UnlockTitle(game, CCTitleId(CCTitleOwner()));
        c.l3.Emit(game, n"Corpo/Board", CCCorpFaction(corp), tier);
      }
    } else {
      c.Say(game, corp, CCDeskLine(CCDeskInvestorRelations(), CCTf(n"CyberbaneCorpo-Share-Fell", [name, CCT(CCShareTierKey(tier))])));
      if was >= CCShareBoard() && tier < CCShareBoard() {
        c.l3.Emit(game, n"Corpo/Board", CCCorpFaction(corp), 0);
      }
    }
    CyberbaneAPI.FileHistory(game, CCCorpFaction(corp), tier > was ? CCKeyFor("CyberbaneCorpo-History-ShareUp", corp)
                                                                   : CCKeyFor("CyberbaneCorpo-History-ShareDown", corp));
    c.hub.Refresh(game);
    CCLog.Info(s"V's stake in \(NameToString(CCCorpFaction(corp))) is now tier \(tier) (was \(was)).");
  }

  // A seat at one corporation's table is a file at its rivals, once.
  private func RivalsNotice(game: GameInstance, deals: ref<CCDealBook>, corp: Int32) -> Void {
    let c = this.core;
    if deals.RivalsNoted(corp) {
      return;
    }
    deals.SetRivalsNoted(corp);
    let rivals = CCCorpRivals(corp);
    for r in rivals {
      if c.CorpOn(game, r) && c.ledger.Change(game, r, CCConfig.BoardRivalLiability(), CCIncidentRivalSeat(), 1, n"", true) {
        c.Say(game, r, CCDeskLine(CCDeskClientRelations(), CCTf(n"CyberbaneCorpo-Share-RivalNoted", [CCCorpName(corp)])));
      }
    }
  }

  // The board's people treat V as one of the board: a layer on the corporation's posture, renewed while the seat is
  // held, never two at once.
  private func KeepLayer(game: GameInstance, deals: ref<CCDealBook>, corp: Int32) -> Void {
    let c = this.core;
    let now = CCGameSeconds(game);
    let handle = deals.BoardLayer(corp);
    if handle > 0 && deals.BoardUntil(corp) - now > CCConfig.SecondsPerDay() {
      return;
    }
    if handle > 0 {
      c.l3.RemoveLayer(game, handle);
    }
    let until = now + 3.0 * CCConfig.SecondsPerDay();
    let fresh = c.l3.AddLayer(game, CCCorpFaction(corp), CCConfig.BoardLayer(), until, n"CyberbaneCorpo-Layer-Board");
    deals.SetBoardLayer(corp, fresh, fresh > 0 ? until : 0.0);
  }

  private func DropLayer(game: GameInstance, deals: ref<CCDealBook>, corp: Int32) -> Void {
    let handle = deals.BoardLayer(corp);
    if handle > 0 {
      this.core.l3.RemoveLayer(game, handle);
      deals.SetBoardLayer(corp, 0, 0.0);
    }
  }

  private func DropAllLayers(game: GameInstance) -> Void {
    let deals = CCDealBook.Get(game);
    if !IsDefined(deals) {
      return;
    }
    let i = 0;
    while i < CCCorpCount() {
      this.DropLayer(game, deals, i);
      i += 1;
    }
  }

  // ---- The board's directive: once a week, a seat closes V's file ---------------------------------------------------

  public func DirectiveDue(game: GameInstance, corp: Int32) -> Bool {
    let deals = CCDealBook.Get(game);
    return this.Tier(corp) >= CCShareBoard() && IsDefined(deals)
        && deals.DirectiveDue(corp, CCGameDay(CCGameSeconds(game)));
  }

  public func Directive(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let deals = CCDealBook.Get(game);
    if !this.DirectiveDue(game, corp) || !IsDefined(deals) {
      return;
    }
    deals.SetDirective(corp, CCGameDay(CCGameSeconds(game)));
    c.ledger.WriteOff(game, corp, CCIncidentWrittenOff());
    c.response.CancelBounty(game, corp);
    CyberbaneAPI.FileHistory(game, CCCorpFaction(corp), CCKeyFor("CyberbaneCorpo-History-Directive", corp));
    c.Say(game, corp, CCDeskLine(CCDeskInvestorRelations(), CCTf(n"CyberbaneCorpo-Share-Directive", [CCCorpName(corp)])));
    c.hub.Refresh(game);
  }
}

// What Investor Relations says when V's stake reaches a tier. {0} the corporation
public func CCShareRiseKey(tier: Int32) -> CName {
  switch tier {
    case 1: return n"CyberbaneCorpo-Share-UpRetail";
    case 2: return n"CyberbaneCorpo-Share-UpMinor";
    case 3: return n"CyberbaneCorpo-Share-UpSignificant";
    case 4: return n"CyberbaneCorpo-Share-UpBoard";
    default: return n"CyberbaneCorpo-Share-UpControl";
  }
}
