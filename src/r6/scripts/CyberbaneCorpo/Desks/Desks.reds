module CyberbaneCorpo

// The desks (corpo.md 7 and 9): each corporation's customer service line, and what V can ask of it.
//
// A corporation's thread opens the first time it texts V. Whenever it has something to say about V's file, it says it as
// a question with its menu, when messages go to the phone: settle the account (paid in the thread), and with a partner
// code, ask for work or a risk briefing. Without a code the only other answer is to be put on hold. The same services
// are buttons on the corporation's card in the Hub's Your File, which need no phone.
//
// Settling drops the file one tier and writes off some of the corporation's hostility, never past neutral: the payment
// changes how it treats V in the world, not only a number. Work on request is a Data Courier against one of its rivals
// (City/City.reds), one a day. A briefing reads only what Cyberbane and Corpo really know: who is hostile to V, the Rivals
// still after V, and the other corporations' files.

@if(ModuleExists("Cyberbane.Api2"))
public class CCMenu {
  public let actions: array<Int32>;
  public let price: Int32;
  // Settled some other way (the Hub or Partner Net) while this was still waiting in the thread: its price, if Cyberbane
  // takes it, is paid back (expansions.md 5.4).
  public let spent: Bool;
}

public func CCActSettle() -> Int32 = 1
public func CCActWork() -> Int32 = 2
public func CCActBrief() -> Int32 = 3
public func CCActHold() -> Int32 = 4
public func CCActTakeProgram() -> Int32 = 5
public func CCActDeclineProgram() -> Int32 = 6
public func CCActResign() -> Int32 = 7
public func CCActSellFiles() -> Int32 = 8
public func CCActReturnFiles() -> Int32 = 9
public func CCActDirective() -> Int32 = 10
public func CCActMeetAccept() -> Int32 = 11
public func CCActMeetRefuse() -> Int32 = 12
// The Asset's buttons are 13 to 18 (Asset/Asset.reds).
public func CCActReport() -> Int32 = 19
public func CCActInvest() -> Int32 = 20
public func CCActHire() -> Int32 = 21
// The Hub card's last button when there are more services than it has room for: the next few.
public func CCActMore() -> Int32 = 22

@if(ModuleExists("Cyberbane.Api2"))
public class CCDesks {
  public let core: wref<CCCore>;
  // Per corporation, this session: the menu waiting in its thread, and the last briefing V paid for, which its card
  // shows as well.
  private let m_menus: array<ref<CCMenu>>;
  private let m_briefs: array<String>;
  // A priced briefing question waiting in the thread, not yet answered and not bought some other way.
  private let m_briefAsked: array<Bool>;
  // The same for a report on a competitor, and whom it was about.
  private let m_reportAsked: array<Bool>;
  // Buttons pressed on the site, waiting for the tick: corporation times 100 plus the service.
  private let m_queued: array<Int32>;
  // Per corporation: which few of its services its card on the Hub shows.
  private let m_cardPage: array<Int32>;

  public func Reset() -> Void {
    ArrayClear(this.m_menus);
    ArrayClear(this.m_briefs);
    ArrayClear(this.m_briefAsked);
    ArrayClear(this.m_reportAsked);
    ArrayClear(this.m_cardPage);
  }

  private func Ensure() -> Void {
    while ArraySize(this.m_menus) < CCCorpCount() {
      ArrayPush(this.m_menus, null);
    }
    while ArraySize(this.m_briefs) < CCCorpCount() {
      ArrayPush(this.m_briefs, "");
    }
    while ArraySize(this.m_briefAsked) < CCCorpCount() {
      ArrayPush(this.m_briefAsked, false);
    }
    while ArraySize(this.m_reportAsked) < CCCorpCount() {
      ArrayPush(this.m_reportAsked, false);
    }
    while ArraySize(this.m_cardPage) < CCCorpCount() {
      ArrayPush(this.m_cardPage, 0);
    }
  }

  // ---- What a corporation will do for V ---------------------------------------------------------------------------

  public func HasCode(game: GameInstance, corp: Int32) -> Bool {
    let desk = CCDeskBook.Get(game);
    return IsDefined(desk) && desk.HasCode(corp);
  }

  // Arasaka never negotiates past Termination (corpo.md 5.2).
  public func SettleRefused(game: GameInstance, corp: Int32) -> Bool {
    return corp == CCCorpArasaka() && this.core.Tier(game, corp) >= CCTierTermination();
  }

  public func SettleAllowed(game: GameInstance, corp: Int32) -> Bool {
    let c = this.core;
    return IsDefined(c) && c.CorpOn(game, corp) && c.Tier(game, corp) >= CCTierNoticed() && !this.SettleRefused(game, corp);
  }

  // The price scales with the tier and how deep into it V is, and the partner code takes a part off (corpo.md 9.1).
  public func SettlePrice(game: GameInstance, corp: Int32) -> Int32 {
    let book = CCLiabilityBook.Get(game);
    if !IsDefined(book) {
      return 0;
    }
    let tier = book.Tier(corp);
    let floor = CCTierFloor(tier);
    let span = MaxF(CCTierCeiling(tier) - floor, 1.0);
    let depth = ClampF((book.Liability(corp) - floor) / span, 0.0, 1.0);
    let price = Cast<Float>(CCConfig.SettlePrice(tier)) * (0.8 + 0.4 * depth);
    if this.HasCode(game, corp) {
      price *= CCConfig.CodeDiscount();
    }
    if this.core.board.Tier(corp) >= CCShareMinor() {
      price *= CCConfig.ShareSettleDiscount();
    }
    return RoundF(price / 50.0) * 50;
  }

  // ---- The menu ----------------------------------------------------------------------------------------------------

  // Something the corporation says about V's file, with its menu as the answers when there is anything to ask and the
  // phone can ask it; as a plain text otherwise.
  public func Offer(game: GameInstance, corp: Int32, body: String) -> Void {
    let c = this.core;
    if !IsDefined(c) {
      return;
    }
    let labels: array<String>;
    let menu = new CCMenu();
    if CCS(game).customerService {
      this.BuildMenu(game, corp, labels, menu);
    }
    if ArraySize(menu.actions) > 0
       && c.Ask(game, corp, CCAskMenu(), body, labels, menu.price, CCTokenMenu() + corp) {
      this.Ensure();
      this.m_menus[corp] = menu;
      return;
    }
    c.Say(game, corp, body);
  }

  private func BuildMenu(game: GameInstance, corp: Int32, out labels: array<String>, menu: ref<CCMenu>) -> Void {
    let c = this.core;
    menu.price = 0;
    if this.SettleAllowed(game, corp) {
      ArrayPush(labels, CCT(n"CyberbaneCorpo-Menu-Settle"));
      ArrayPush(menu.actions, CCActSettle());
      menu.price = this.SettlePrice(game, corp);
    }
    if this.HasCode(game, corp) {
      if c.WillWork(game, corp) {
        ArrayPush(labels, CCT(n"CyberbaneCorpo-Menu-Work"));
        ArrayPush(menu.actions, CCActWork());
      }
      ArrayPush(labels, CCT(n"CyberbaneCorpo-Menu-Brief"));
      ArrayPush(menu.actions, CCActBrief());
      if IsNameValid(this.Competitor(game, corp)) {
        ArrayPush(labels, CCT(n"CyberbaneCorpo-Menu-Report"));
        ArrayPush(menu.actions, CCActReport());
      }
      return;
    }
    if ArraySize(menu.actions) > 0 {
      ArrayPush(labels, CCT(n"CyberbaneCorpo-Menu-Else"));
      ArrayPush(menu.actions, CCActHold());
    }
  }

  public func MenuAnswered(game: GameInstance, corp: Int32, choice: Int32, paid: Bool) -> Void {
    this.Ensure();
    let menu = corp >= 0 && corp < ArraySize(this.m_menus) ? this.m_menus[corp] : null;
    if !IsDefined(menu) || choice < 0 || choice >= ArraySize(menu.actions) {
      return;   // a question from before a load, or one already put over
    }
    this.m_menus[corp] = null;
    let act = menu.actions[choice];
    if act == CCActSettle() {
      if paid && menu.spent {
        this.Refund(game, corp, menu.price, CCDeskAccounting(), n"CyberbaneCorpo-Settle-AlreadyDone");
        return;
      }
      if paid {
        this.Settled(game, corp, menu.price);
      }
      return;
    }
    if act == CCActWork() {
      this.RequestWork(game, corp);
      return;
    }
    if act == CCActReport() {
      this.AskReport(game, corp);
      return;
    }
    if act == CCActBrief() {
      this.AskBrief(game, corp);
      return;
    }
    this.core.Say(game, corp, CCDeskLine(CCDeskClientRelations(), CCT(n"CyberbaneCorpo-Desk-Hold")));
  }

  // ---- Settling the account -----------------------------------------------------------------------------------------

  // V has paid. If the file has moved since the price was asked and there is nothing left to settle, the money goes back.
  public func Settled(game: GameInstance, corp: Int32, paidPrice: Int32) -> Void {
    let c = this.core;
    let desk = CCDeskBook.Get(game);
    let lower = this.SettleAllowed(game, corp) ? c.ledger.Settle(game, corp) : -1;
    if lower < 0 {
      CCPay(game, paidPrice);
      c.Say(game, corp, CCDeskLine(CCDeskAccounting(), CCT(n"CyberbaneCorpo-Settle-Refunded")));
      return;
    }
    if IsDefined(desk) {
      desk.AddSettle(corp, CCGameSeconds(game));
    }
    // A settle menu still waiting in the thread is taken back (level 5); before that, spent, and its price paid back.
    this.Ensure();
    if IsDefined(this.m_menus[corp]) {
      if c.Withdraw(game, corp, CCAskMenu()) {
        this.m_menus[corp] = null;
      } else {
        this.m_menus[corp].spent = true;
      }
    }
    let standing = c.Earned(game, corp);
    if standing < 0.0 {
      CyberbaneAPI.AdjustStanding(game, CCCorpFaction(corp), MinF(CCConfig.SettleStanding(), -standing), n"");
    }
    CyberbaneAPI.FileHistory(game, CCCorpFaction(corp), CCKeyFor("CyberbaneCorpo-History-Settled", corp));
    c.Say(game, corp, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Settle-Done",
                                                         [CCMoney(paidPrice), CCT(CCTierNameKey(lower)), CCCorpName(corp)])));
    c.hub.Refresh(game);
    CCLog.Info(s"V settled with \(NameToString(CCCorpFaction(corp))) for \(paidPrice): the file is down to tier \(lower).");
  }

  // ---- Work on request ----------------------------------------------------------------------------------------------

  public func RequestWork(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let desk = CCDeskBook.Get(game);
    if !IsDefined(desk) || !this.HasCode(game, corp) {
      return;
    }
    if !c.WillWork(game, corp) {
      c.Say(game, corp, CCDeskLine(CCDeskClientRelations(), CCT(n"CyberbaneCorpo-Work-NotForYou")));
      return;
    }
    let today = CCGameDay(CCGameSeconds(game));
    if desk.WorkGivenOn(corp, today) {
      c.Say(game, corp, CCDeskLine(CCDeskClientRelations(), CCT(n"CyberbaneCorpo-Work-Tomorrow")));
      return;
    }
    // Half the time, and whenever no courier can be found, CyberBane's own Work for the corporations (level 3).
    let result = CCWorkNone();
    if c.l3.Present() && RandF() < 0.5 && c.l3.OfferCorpWork(game, CCCorpFaction(corp)) {
      result = CCWorkOk();
    } else {
      result = c.city.OfferWork(game, corp);
      if result != CCWorkOk() && c.l3.OfferCorpWork(game, CCCorpFaction(corp)) {
        result = CCWorkOk();
      }
    }
    if result == CCWorkOk() {
      desk.SetWorkGiven(corp, today);
      return;
    }
    // Nothing on the desk today: Bianca gets word that V wants work, and looks sooner.
    c.asset.LookSoon(game);
    c.Say(game, corp, CCDeskLine(CCDeskClientRelations(),
                                 CCT(result == CCWorkBusy() ? n"CyberbaneCorpo-Work-Busy" : n"CyberbaneCorpo-Work-None")));
  }

  // ---- A risk briefing -----------------------------------------------------------------------------------------------

  private func AskBrief(game: GameInstance, corp: Int32) -> Void {
    let options: array<String>;
    ArrayPush(options, CCT(n"CyberbaneCorpo-Brief-Pay"));
    ArrayPush(options, CCT(n"CyberbaneCorpo-Brief-No"));
    let text = CCDeskLine(CCDeskRiskAssessment(), CCT(n"CyberbaneCorpo-Brief-Ask"));
    if this.core.Ask(game, corp, CCAskBrief(), text, options, CCConfig.BriefingPrice(), CCTokenBrief() + corp) {
      this.Ensure();
      this.m_briefAsked[corp] = true;
    }
  }

  // ---- Report a competitor (corpo.md 9.1) -------------------------------------------------------------------------

  // The gang most against V that a corporation holding V's partner code will lean on: one hostile to V, the most hostile
  // first. Nobody while a report is still in force, or before level 3 (the posture layer it works through).
  public func Competitor(game: GameInstance, corp: Int32) -> CName {
    let c = this.core;
    let ground = CCGroundBook.Get(game);
    if !c.l3.Present() || !IsDefined(ground) || ground.Reporting(CCGameSeconds(game)) || !CCCorpHasPeople(corp) {
      return n"";
    }
    let worst = n"";
    let worstStanding = CCConfig.PostureHostile();
    let factions = CCTrackedFactions();
    for f in factions {
      // Never a gang whose stance the player set by hand: Cyberbane would not read the corporation's word with it.
      if CCCorpIndex(f) < 0 && CyberbaneAPI.FactionOn(f) && !CCStanceByHand(f) {
        let standing = CyberbaneAPI.GetStanding(game, f);
        if standing <= worstStanding {
          worst = f;
          worstStanding = standing;
        }
      }
    }
    return worst;
  }

  // Asked from the menu: the price as a question of its own, as a briefing is.
  private func AskReport(game: GameInstance, corp: Int32) -> Void {
    let competitor = this.Competitor(game, corp);
    if !IsNameValid(competitor) {
      this.core.Say(game, corp, CCDeskLine(CCDeskRiskAssessment(), CCT(n"CyberbaneCorpo-Report-Nobody")));
      return;
    }
    let options: array<String>;
    ArrayPush(options, CCTf(n"CyberbaneCorpo-Report-Pay", [CCMoney(CCConfig.ReportPrice())]));
    ArrayPush(options, CCT(n"CyberbaneCorpo-Brief-No"));
    let text = CCDeskLine(CCDeskRiskAssessment(), CCTf(n"CyberbaneCorpo-Report-Ask", [CyberbaneAPI.FactionLabel(competitor)]));
    if this.core.Ask(game, corp, CCAskReport(), text, options, CCConfig.ReportPrice(), CCTokenReport() + corp) {
      this.Ensure();
      this.m_reportAsked[corp] = true;
    }
  }

  public func ReportAnswered(game: GameInstance, corp: Int32, choice: Int32, paid: Bool) -> Void {
    this.Ensure();
    let open = corp >= 0 && corp < ArraySize(this.m_reportAsked) && this.m_reportAsked[corp];
    if corp >= 0 && corp < ArraySize(this.m_reportAsked) {
      this.m_reportAsked[corp] = false;
    }
    if choice == 0 && paid {
      if open && IsNameValid(this.Competitor(game, corp)) {
        this.Report(game, corp);
      } else {
        this.Refund(game, corp, CCConfig.ReportPrice(), CCDeskRiskAssessment(), n"CyberbaneCorpo-Report-Refunded");
      }
    }
  }

  // The corporation's people lean on the gang: for a few days it sits a band warmer towards V (a posture layer of
  // Cyberbane's, never what V earned), by text, as a crew job is.
  private func Report(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let ground = CCGroundBook.Get(game);
    let gang = this.Competitor(game, corp);
    if !IsDefined(ground) || !IsNameValid(gang) {
      CCPay(game, CCConfig.ReportPrice());
      return;
    }
    let until = CCGameSeconds(game) + CCConfig.ReportDays() * CCConfig.SecondsPerDay();
    let layer = c.l3.AddLayer(game, gang, CCConfig.ReportLayer(), until, n"CyberbaneCorpo-Layer-Report");
    // Cyberbane said no (the gang's stance is the player's, or it went off): the money back, nothing promised.
    if layer <= 0 {
      this.Refund(game, corp, CCConfig.ReportPrice(), CCDeskRiskAssessment(), n"CyberbaneCorpo-Report-Refunded");
      return;
    }
    ground.Report(corp, gang, layer, until);
    CyberbaneAPI.FileHistory(game, CCCorpFaction(corp), n"CyberbaneCorpo-History-Report");
    c.Say(game, corp, CCDeskLine(CCDeskRiskAssessment(), CCTf(n"CyberbaneCorpo-Report-Done", [CyberbaneAPI.FactionLabel(gang)])));
    c.hub.Refresh(game);
    CCLog.Info(s"\(NameToString(CCCorpFaction(corp))) leaned on \(NameToString(gang)) for V.");
  }

  // ---- Money put into the corporation ---------------------------------------------------------------------------

  // Anybody the corporation hasn't sworn to end may put money into it, once a day: it thinks a little better of them for it.
  // Hostile counts, since that is where the Heist leaves V with Arasaka and time was the only way back. Not
  // while standing is frozen or set by hand, which would take the money and change nothing.
  public func InvestAllowed(game: GameInstance, corp: Int32) -> Bool {
    let c = this.core;
    let book = CCServiceBook.Get(game);
    return IsDefined(book) && c.CorpOn(game, corp) && c.Posture(game, corp) <= 3 && !c.l3.Frozen() && !CCStanceByHand(CCCorpFaction(corp))
        && c.Earned(game, corp) < CCConfig.StandingMax() && !book.InvestedOn(corp, CCGameDay(CCGameSeconds(game)));
  }

  private func Invest(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let book = CCServiceBook.Get(game);
    let price = CCConfig.InvestPrice();
    if !this.InvestAllowed(game, corp) {
      return;
    }
    if !c.l3.ChargeV(game, price) {
      c.Say(game, corp, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Settle-Short", [CCMoney(price)])));
      return;
    }
    if !CyberbaneAPI.AdjustStanding(game, CCCorpFaction(corp), CCConfig.InvestStanding(), CCKeyFor("CyberbaneCorpo-History-Invested", corp)) {
      this.Refund(game, corp, price, CCDeskInvestorRelations(), n"CyberbaneCorpo-Invest-Refunded");
      return;
    }
    book.Invest(corp, CCGameDay(CCGameSeconds(game)), price);
    c.Say(game, corp, CCDeskLine(CCDeskInvestorRelations(), CCTf(n"CyberbaneCorpo-Invest-Done", [CCMoney(price), CCCorpName(corp)])));
    c.hub.Refresh(game);
    CCLog.Info(s"V put \(price) into \(NameToString(CCCorpFaction(corp))).");
  }

  // A price Cyberbane took for something already done some other way, paid back with the desk's word for it.
  private func Refund(game: GameInstance, corp: Int32, price: Int32, desk: Int32, key: CName) -> Void {
    CCPay(game, price);
    this.core.Say(game, corp, CCDeskLine(desk, CCT(key)));
  }

  public func BriefAnswered(game: GameInstance, corp: Int32, choice: Int32, paid: Bool) -> Void {
    this.Ensure();
    let open = corp >= 0 && corp < ArraySize(this.m_briefAsked) && this.m_briefAsked[corp];
    if corp >= 0 && corp < ArraySize(this.m_briefAsked) {
      this.m_briefAsked[corp] = false;
    }
    if choice == 0 && paid {
      if open {
        this.GiveBriefing(game, corp);
      } else {
        this.Refund(game, corp, CCConfig.BriefingPrice(), CCDeskRiskAssessment(), n"CyberbaneCorpo-Brief-Refunded");
      }
    }
  }

  private func GiveBriefing(game: GameInstance, corp: Int32) -> Void {
    let c = this.core;
    let text = this.Briefing(game, corp);
    this.Ensure();
    if corp >= 0 && corp < ArraySize(this.m_briefs) {
      this.m_briefs[corp] = text;
    }
    c.Say(game, corp, CCDeskLine(CCDeskRiskAssessment(), text));
    c.hub.Refresh(game);
  }

  public func LastBriefing(corp: Int32) -> String {
    return corp >= 0 && corp < ArraySize(this.m_briefs) ? this.m_briefs[corp] : "";
  }

  // Three sentences: who is hostile to V, the Rivals still after V, and what the other corporations have on file.
  private func Briefing(game: GameInstance, corp: Int32) -> String {
    let c = this.core;
    let hostile = "";
    let factions = CCTrackedFactions();
    for f in factions {
      if CyberbaneAPI.FactionOn(f) && NotEquals(f, CCCorpFaction(corp)) {
        let standing = CyberbaneAPI.GetStanding(game, f);
        if standing <= CCConfig.PostureHostile() {
          let label = CyberbaneAPI.FactionLabel(f);
          if standing <= CCConfig.PostureVendetta() {
            label = CCTf(n"CyberbaneCorpo-Brief-Vendetta", [label]);
          }
          hostile = StrLen(hostile) > 0 ? hostile + CCT(n"CyberbaneCorpo-Format-List") + label : label;
        }
      }
    }
    let out = StrLen(hostile) > 0 ? CCTf(n"CyberbaneCorpo-Brief-Hostile", [hostile]) : CCT(n"CyberbaneCorpo-Brief-NoHostile");
    out += " " + this.RivalsPart(game);
    let files = "";
    let i = 0;
    while i < CCCorpCount() {
      if i != corp && c.CorpOn(game, i) && c.Tier(game, i) > CCTierNobody() {
        let one = CCTf(n"CyberbaneCorpo-Brief-File", [CCCorpName(i), CCT(CCTierNameKey(c.Tier(game, i)))]);
        files = StrLen(files) > 0 ? files + CCT(n"CyberbaneCorpo-Format-List") + one : one;
      }
      i += 1;
    }
    out += " " + (StrLen(files) > 0 ? CCTf(n"CyberbaneCorpo-Brief-Files", [files]) : CCT(n"CyberbaneCorpo-Brief-NoFiles"));
    if c.l3.Present() {
      let payer = c.l3.BountyBy(game);
      out += " " + (IsNameValid(payer) ? CCTf(n"CyberbaneCorpo-Brief-Bounty", [CyberbaneAPI.FactionLabel(payer), CCMoney(c.l3.BountyAmount(game))])
                                       : CCT(n"CyberbaneCorpo-Brief-NoBounty"));
    }
    return out;
  }

  // The highest-ranked Rivals still breathing, best first.
  private func RivalsPart(game: GameInstance) -> String {
    let ids = CyberbaneAPI.RivalIds(game);
    let picked: array<Int32>;
    let n = 0;
    while n < CCConfig.BriefingRivals() {
      let best = 0;
      let bestRank = 0;
      for id in ids {
        if !ArrayContains(picked, id) && CyberbaneAPI.RivalAlive(game, id) {
          let rank = CyberbaneAPI.RivalRank(game, id);
          if rank > bestRank {
            best = id;
            bestRank = rank;
          }
        }
      }
      if best > 0 {
        ArrayPush(picked, best);
      }
      n += 1;
    }
    if ArraySize(picked) == 0 {
      return CCT(n"CyberbaneCorpo-Brief-NoRivals");
    }
    let names = "";
    for id in picked {
      let one = CCTf(n"CyberbaneCorpo-Brief-Rival", [CyberbaneAPI.RivalName(game, id), IntToString(CyberbaneAPI.RivalRank(game, id)),
                                                     CyberbaneAPI.FactionLabel(CyberbaneAPI.RivalFaction(game, id))]);
      names = StrLen(names) > 0 ? names + CCT(n"CyberbaneCorpo-Format-ListLong") + one : one;
    }
    return CCTf(n"CyberbaneCorpo-Brief-Rivals", [names]);
  }

  // ---- The same services from the Hub ------------------------------------------------------------------------------

  // The services a corporation offers V now, labelled with what they do and cost, and what each one does, in step, the
  // most pressing first: a meeting's offer, a program's, the files, the board, then the desk. The Partner Net site shows
  // them all, the Hub's card a few at a time (CardActs).
  public func HubActions(game: GameInstance, corp: Int32, cap: Int32, out labels: array<String>, out acts: array<Int32>) -> Void {
    let c = this.core;
    ArrayClear(labels);
    ArrayClear(acts);
    if !IsDefined(c) || !c.CorpOn(game, corp) {
      return;
    }
    let assetLabels: array<String>;
    let assetActs: array<Int32>;
    c.asset.Acts(game, corp, assetLabels, assetActs);
    let k = 0;
    while k < ArraySize(assetActs) && k < ArraySize(assetLabels) {
      this.AddAct(cap, labels, acts, assetLabels[k], assetActs[k]);
      k += 1;
    }
    if c.city.MeetingWaiting(game, corp) {
      this.AddAct(cap, labels, acts, CCT(n"CyberbaneCorpo-Hub-ActMeetAccept"), CCActMeetAccept());
      this.AddAct(cap, labels, acts, CCT(n"CyberbaneCorpo-Hub-ActMeetRefuse"), CCActMeetRefuse());
    }
    if c.programs.OfferPending(game, corp) {
      let retainer = c.programs.OfferKind(game) == CCProgramRetainer();
      this.AddAct(cap, labels, acts, CCT(retainer ? n"CyberbaneCorpo-Hub-ActTakeRetainer" : n"CyberbaneCorpo-Hub-ActTakeInternship"), CCActTakeProgram());
      this.AddAct(cap, labels, acts, CCT(n"CyberbaneCorpo-Hub-ActDecline"), CCActDeclineProgram());
    }
    if c.programs.Running(game, corp) != CCProgramNone() {
      this.AddAct(cap, labels, acts, CCT(n"CyberbaneCorpo-Hub-ActResign"), CCActResign());
    }
    let deals = CCDealBook.Get(game);
    if IsDefined(deals) {
      if deals.HasFiles(corp) {
        this.AddAct(cap, labels, acts, CCTf(n"CyberbaneCorpo-Hub-ActReturnFiles", [CCMoney(CCConfig.FilesToOwner())]), CCActReturnFiles());
      }
      let i = 0;
      while i < CCCorpCount() {
        if deals.HasFiles(i) && deals.FilesFor(i) == corp {
          this.AddAct(cap, labels, acts, CCTf(n"CyberbaneCorpo-Hub-ActSellFiles", [CCMoney(c.city.FilesPrice(game, corp))]), CCActSellFiles());
        }
        i += 1;
      }
    }
    if c.board.DirectiveDue(game, corp) && c.Tier(game, corp) > CCTierNobody() {
      this.AddAct(cap, labels, acts, CCT(n"CyberbaneCorpo-Hub-ActDirective"), CCActDirective());
    }
    if !CCS(game).customerService {
      return;
    }
    if this.SettleAllowed(game, corp) {
      this.AddAct(cap, labels, acts, CCTf(n"CyberbaneCorpo-Hub-ActSettle", [CCMoney(this.SettlePrice(game, corp))]), CCActSettle());
    }
    if this.HasCode(game, corp) && c.WillWork(game, corp) {
      this.AddAct(cap, labels, acts, CCT(n"CyberbaneCorpo-Hub-ActWork"), CCActWork());
    }
    if c.hire.Offered(game, corp) {
      this.AddAct(cap, labels, acts, CCTf(n"CyberbaneCorpo-Hub-ActHire", [CCMoney(CCConfig.HirePrice(c.hire.Allied(game, corp)))]), CCActHire());
    }
    if this.InvestAllowed(game, corp) {
      this.AddAct(cap, labels, acts, CCTf(n"CyberbaneCorpo-Hub-ActInvest", [CCMoney(CCConfig.InvestPrice())]), CCActInvest());
    }
    if this.HasCode(game, corp) {
      let competitor = this.Competitor(game, corp);
      if IsNameValid(competitor) {
        this.AddAct(cap, labels, acts, CCTf(n"CyberbaneCorpo-Hub-ActReport", [CyberbaneAPI.FactionLabel(competitor), CCMoney(CCConfig.ReportPrice())]),
                    CCActReport());
      }
      this.AddAct(cap, labels, acts, CCTf(n"CyberbaneCorpo-Hub-ActBrief", [CCMoney(CCConfig.BriefingPrice())]), CCActBrief());
    }
  }

  // What the corporation's card on the Hub shows of them: all, or a few at a time with the last button for the next few.
  // Only the first three were ever on the card, and the rest were nowhere to be found without Partner Net.
  public func CardActs(game: GameInstance, corp: Int32, out labels: array<String>, out acts: array<Int32>) -> Void {
    let allLabels: array<String>;
    let allActs: array<Int32>;
    this.HubActions(game, corp, CCSiteMostActs(), allLabels, allActs);
    ArrayClear(labels);
    ArrayClear(acts);
    this.Ensure();
    if corp < 0 || corp >= ArraySize(this.m_cardPage) {
      return;
    }
    let n = Min(ArraySize(allLabels), ArraySize(allActs));
    let most = this.core.l3.CardActions();
    let shown = n > most ? most - 1 : most;
    let pages = Max((n + shown - 1) / shown, 1);
    if this.m_cardPage[corp] >= pages {
      this.m_cardPage[corp] = 0;
    }
    let i = this.m_cardPage[corp] * shown;
    while i < n && ArraySize(acts) < shown {
      ArrayPush(labels, allLabels[i]);
      ArrayPush(acts, allActs[i]);
      i += 1;
    }
    if pages > 1 {
      ArrayPush(labels, CCTf(n"CyberbaneCorpo-Hub-ActMore", [IntToString(this.m_cardPage[corp] + 1), IntToString(pages)]));
      ArrayPush(acts, CCActMore());
    }
  }

  private func AddAct(cap: Int32, out labels: array<String>, out acts: array<Int32>, label: String, act: Int32) -> Void {
    if ArraySize(acts) < cap && !ArrayContains(acts, act) {
      ArrayPush(labels, label);
      ArrayPush(acts, act);
    }
  }

  // A click is told on the next settled tick. The buttons are worked out again the same way, so a click matches what
  // the card showed unless the file moved in between, and then it does what the card would show now.
  public func OnHubAction(game: GameInstance, cardId: CName, action: Int32) -> Void {
    let c = this.core;
    let corp = IsDefined(c) ? c.hub.CorpOfCard(cardId) : -1;
    if corp < 0 {
      return;
    }
    let labels: array<String>;
    let acts: array<Int32>;
    this.CardActs(game, corp, labels, acts);
    if action >= 0 && action < ArraySize(acts) {
      this.Do(game, corp, acts[action]);
    }
  }

  // ---- Buttons pressed on the Partner Net site ------------------------------------------------------------------

  // Pressed inside the browser's own event: written down here, done on the next tick.
  public func Queue(corp: Int32, act: Int32) -> Void {
    if corp >= 0 && corp < CCCorpCount() && ArraySize(this.m_queued) < 8 && !this.Queued(corp, act) {
      ArrayPush(this.m_queued, corp * 100 + act);
    }
  }

  public func Queued(corp: Int32, act: Int32) -> Bool {
    return ArrayContains(this.m_queued, corp * 100 + act);
  }

  // Corpo switched off: nothing asked for before it is done when it comes back on.
  public func DropQueue() -> Void {
    ArrayClear(this.m_queued);
  }

  // Each one only if the service is still on offer, the way the site showed it.
  public func DrainQueue(game: GameInstance) -> Void {
    let queued: array<Int32>;
    for q in this.m_queued {
      ArrayPush(queued, q);
    }
    ArrayClear(this.m_queued);
    for q in queued {
      let corp = q / 100;
      let act = q % 100;
      let labels: array<String>;
      let acts: array<Int32>;
      this.HubActions(game, corp, CCSiteMostActs(), labels, acts);
      if ArrayContains(acts, act) {
        this.Do(game, corp, act);
      }
    }
  }

  // What a service does, wherever it was asked for.
  public func Do(game: GameInstance, corp: Int32, act: Int32) -> Void {
    let c = this.core;
    if act == CCActMore() {
      this.Ensure();
      this.m_cardPage[corp] += 1;   // CardActs goes back to the first few after the last
      c.hub.Refresh(game);
      return;
    }
    if act == CCActInvest() {
      this.Invest(game, corp);
      return;
    }
    if act == CCActHire() {
      c.hire.Order(game, corp);
      c.hub.Refresh(game);
      return;
    }
    if act >= CCActContractIntel() && act <= CCActCounter() {
      c.asset.Act(game, corp, act);
      c.hub.Refresh(game);
      return;
    }
    if act == CCActReport() {
      if c.l3.ChargeV(game, CCConfig.ReportPrice()) {
        this.Ensure();
        this.m_reportAsked[corp] = false;
        c.Withdraw(game, corp, CCAskReport());
        this.Report(game, corp);
      } else {
        c.Say(game, corp, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Settle-Short", [CCMoney(CCConfig.ReportPrice())])));
      }
      c.hub.Refresh(game);
      return;
    }
    if act == CCActSettle() {
      let price = this.SettlePrice(game, corp);
      if CCTake(game, price) {
        this.Settled(game, corp, price);
      } else {
        c.Say(game, corp, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Settle-Short", [CCMoney(price)])));
      }
    }
    if act == CCActWork() {
      this.RequestWork(game, corp);
    }
    if act == CCActTakeProgram() || act == CCActDeclineProgram() {
      c.Withdraw(game, corp, CCAskProgram());
      c.DoneAsking(corp, CCAskProgram());
      c.programs.OfferAnswered(game, corp, act == CCActTakeProgram() ? 0 : 1);
    }
    if act == CCActResign() {
      c.programs.Resign(game, corp);
    }
    if act == CCActReturnFiles() {
      c.city.ReturnFiles(game, corp);
    }
    if act == CCActSellFiles() {
      let deals = CCDealBook.Get(game);
      let i = 0;
      while i < CCCorpCount() {
        if IsDefined(deals) && deals.HasFiles(i) && deals.FilesFor(i) == corp {
          c.city.SellFiles(game, i);
        }
        i += 1;
      }
    }
    if act == CCActDirective() {
      c.board.Directive(game, corp);
    }
    if act == CCActMeetAccept() || act == CCActMeetRefuse() {
      c.Withdraw(game, corp, CCAskMeeting());
      c.DoneAsking(corp, CCAskMeeting());
      c.city.MeetingAnswered(game, corp, act == CCActMeetAccept() ? 0 : 1);
    }
    if act == CCActBrief() {
      if CCTake(game, CCConfig.BriefingPrice()) {
        this.Ensure();
        this.m_briefAsked[corp] = false;
        c.Withdraw(game, corp, CCAskBrief());
        this.GiveBriefing(game, corp);
      } else {
        c.Say(game, corp, CCDeskLine(CCDeskAccounting(), CCTf(n"CyberbaneCorpo-Settle-Short", [CCMoney(CCConfig.BriefingPrice())])));
      }
    }
    c.hub.Refresh(game);
  }
}
