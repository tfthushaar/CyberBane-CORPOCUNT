module CyberbaneCorpo

// Corpo on Cyberbane's Hub (corpo.md 15), as data Cyberbane draws in its own style: one row on the Gangs page, The
// Corporations, and one page, Your File, with a card per corporation. The Hub reads the cards each time it draws, so
// changing them here is all it takes.
//
// - The Corporations: every corporation's tier, the desk handling V's file, how it sees V, and the job on.
// - Your File: the corporation's dossier on V in its own words, what settling would cost, the partner code, the last
//   risk briefing, and the desks' services as buttons.
//
// With the Browser Extension Framework installed and on, the Partner Net site (Site/) carries the dossiers, every
// service, careers and investor relations on any computer, so Your File stays off the Hub and the row points there
// (corpo.md 15.1), unless the setting keeps it on the Hub as well. The site's pages are built here too, from the same
// lines, so the Hub and the site never disagree.

@if(ModuleExists("Cyberbane.Api2"))
public class CCHub {
  public let core: wref<CCCore>;
  private let m_row: ref<CBHubCardSpec>;
  private let m_page: ref<CBHubPageSpec>;
  private let m_files: array<ref<CBHubCardSpec>>;
  private let m_actions: wref<CBHubActionListener>;
  // Your File is on the Hub this session (Cyberbane's Hub keeps a page once it has it).
  private let m_pageOn: Bool;
  private let m_site: ref<CCSiteData>;
  // Whether Biotechnica and Petrochem are off Cyberbane's Gangs list this session, and whether that was decided yet.
  private let m_unlisted: Bool;
  private let m_listedKnown: Bool;

  public func Start(game: GameInstance, actions: ref<CBHubActionListener>) -> Void {
    if !IsDefined(this.m_row) {
      this.m_row = new CBHubCardSpec();
      this.m_row.id = n"CCCorporations";
      this.m_row.titleKey = n"CyberbaneCorpo-Hub-RowTitle";
      // After Cyberbane's gangs and MADMAX's Nations (expansions.md 5.4), where Cyberbane can sort them (level 3).
      this.core.l3.SetCardOrder(this.m_row, CCHubOrder());
      this.m_page = new CBHubPageSpec();
      this.m_page.id = n"CCYourFile";
      this.m_page.titleKey = n"CyberbaneCorpo-Hub-FileTitle";
      let i = 0;
      while i < CCCorpCount() {
        let card = new CBHubCardSpec();
        card.id = StringToName("CCFile" + IntToString(i));
        card.titleKey = CCCorpNameKey(i);
        this.core.l3.SetCardOrder(card, CCHubOrder() + 1 + i);
        ArrayPush(this.m_files, card);
        ArrayPush(this.m_page.cards, card);
        i += 1;
      }
    }
    this.m_actions = actions;
    this.m_pageOn = false;
    this.m_listedKnown = false;
    // The row first, as before, then the page (Refresh decides whether it goes on): the Hub reads both as it draws.
    CyberbaneAPI.RegisterGangsRow(game, this.m_row, null);
    this.Refresh(game);
  }

  // The corporations Corpo registers (Biotechnica, Petrochem) stay off Cyberbane's Gangs list while Partner Net shows them
  // (expansions.md 5.4, level 5); their standing and History stay Cyberbane's. Session only, so decided each session.
  private func KeepListed(game: GameInstance) -> Void {
    let c = this.core;
    if !c.l3.Level5() {
      return;
    }
    let unlisted = CCBrowserSiteOn(game) && !CCS(game).hubFile;
    if this.m_listedKnown && Equals(unlisted, this.m_unlisted) {
      return;
    }
    let i = 0;
    while i < CCCorpCount() {
      if CCCorpRegisteredHere(i) {
        c.l3.SetListed(game, CCCorpFaction(i), !unlisted);
      }
      i += 1;
    }
    this.m_unlisted = unlisted;
    this.m_listedKnown = true;
  }

  // Your File goes on the Hub unless the Partner Net site carries it. Once on, it stays for the session: Cyberbane's Hub
  // can't take a page back, so the browser framework switched on mid-session takes over from the next load.
  private func KeepPage(game: GameInstance) -> Void {
    if this.m_pageOn || (CCBrowserSiteOn(game) && !CCS(game).hubFile) {
      return;
    }
    this.RefreshFiles(game);
    this.m_pageOn = CyberbaneAPI.RegisterPage(game, this.m_page, this.m_actions);
  }

  public func CorpOfCard(id: CName) -> Int32 {
    let i = 0;
    while i < ArraySize(this.m_files) {
      if IsDefined(this.m_files[i]) && Equals(this.m_files[i].id, id) {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  public func Refresh(game: GameInstance) -> Void {
    if !IsDefined(this.m_row) {
      return;
    }
    this.KeepPage(game);
    this.KeepListed(game);
    this.RefreshRow(game);
    if this.m_pageOn {
      this.RefreshFiles(game);
    }
    this.m_site = this.BuildSite(game);
  }

  private func RefreshFiles(game: GameInstance) -> Void {
    let i = 0;
    while i < ArraySize(this.m_files) {
      this.RefreshFile(game, i, this.m_files[i]);
      i += 1;
    }
  }

  // ---- The Corporations, on the Gangs page ------------------------------------------------------------------------

  private func RefreshRow(game: GameInstance) -> Void {
    let c = this.core;
    let desk = CCDeskBook.Get(game);
    let events = CCEventBook.Get(game);
    let lines: array<String>;
    let worst = -1;
    let worstTier = 0;
    let i = 0;
    while i < CCCorpCount() {
      if c.CorpOn(game, i) {
        let tier = c.Tier(game, i);
        let line = CCTf(n"CyberbaneCorpo-Hub-CorpLine", [CCCorpName(i), CCT(CCTierNameKey(tier)), CCT(CCDeskNameKey(c.DeskOf(game, i))),
                                                         CCT(CCPostureKey(c.Posture(game, i)))]);
        if IsDefined(desk) && desk.HasCode(i) {
          line += " " + CCT(n"CyberbaneCorpo-Hub-CodeHeld");
        }
        ArrayPush(lines, line);
        if tier > worstTier {
          worst = i;
          worstTier = tier;
        }
      } else {
        ArrayPush(lines, CCTf(n"CyberbaneCorpo-Hub-CorpOff", [CCCorpName(i)]));
      }
      i += 1;
    }
    let program = this.ProgramLine(game);
    if StrLen(program) > 0 {
      ArrayPush(lines, program);
    }
    let asset: array<String>;
    c.asset.Lines(game, asset);
    for line in asset {
      ArrayPush(lines, line);
    }
    if IsDefined(events) {
      let job = this.JobLine(game, events);
      if StrLen(job) > 0 {
        ArrayPush(lines, job);
      }
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Hub-DoneLine", [IntToString(events.Done(CCJobCourier())), IntToString(events.Done(CCJobTakeover()))]));
    }
    ArrayPush(lines, CCT(n"CyberbaneCorpo-Hub-HowItWorks"));
    if !this.m_pageOn {
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Hub-OnPartnerNet", [CCSiteRoot()]));
    }
    this.m_row.lines = lines;
    this.m_row.subtitle = worst >= 0 ? CCTf(n"CyberbaneCorpo-Hub-RowSubtitle", [CCCorpName(worst), CCT(CCTierNameKey(worstTier))])
                                     : CCT(n"CyberbaneCorpo-Hub-RowQuiet");
    this.m_row.colour = CCTierColour(worstTier);
    this.m_row.pips = worstTier;
  }

  // The program V is on, and how long it has to run; "" with none.
  private func ProgramLine(game: GameInstance) -> String {
    let programs = CCProgramBook.Get(game);
    if !IsDefined(programs) || programs.Kind() == CCProgramNone() {
      return "";
    }
    return CCTf(programs.Kind() == CCProgramRetainer() ? n"CyberbaneCorpo-Hub-OnRetainer" : n"CyberbaneCorpo-Hub-OnInternship",
                [CCCorpName(programs.Corp()), IntToString(this.DaysLeft(programs))]);
  }

  private func DaysLeft(programs: ref<CCProgramBook>) -> Int32 {
    return CeilF(MaxF(programs.Term() - programs.Served(), 0.0) / CCConfig.SecondsPerDay());
  }

  private func JobLine(game: GameInstance, events: ref<CCEventBook>) -> String {
    let kind = events.Kind();
    if kind == CCJobNone() {
      return "";
    }
    let line = "";
    let key = n"CyberbaneCorpo-Hub-JobTakeover";
    if kind == CCJobCourier() { key = n"CyberbaneCorpo-Hub-JobCourier"; }
    if kind == CCJobWhistle() { key = n"CyberbaneCorpo-Hub-JobWhistle"; }
    if kind == CCJobMeeting() { key = n"CyberbaneCorpo-Hub-JobMeeting"; }
    if kind == CCJobBlackSite() { key = n"CyberbaneCorpo-Hub-JobBlackSite"; }
    if kind == CCJobFreight() { key = n"CyberbaneCorpo-Hub-JobFreight"; }
    if kind == CCJobAudit() { key = n"CyberbaneCorpo-Hub-JobAudit"; }
    line = CCTf(key, [CCCorpName(events.Offerer()), CCCorpName(events.Target()), CyberbaneAPI.ClockWord(events.From())]);
    if events.State() == CCJobOffered() {
      line += " " + CCT(n"CyberbaneCorpo-Hub-JobAsked");
    }
    return line;
  }

  // ---- Your File: a card per corporation ---------------------------------------------------------------------------

  private func RefreshFile(game: GameInstance, corp: Int32, card: ref<CBHubCardSpec>) -> Void {
    let c = this.core;
    let book = CCLiabilityBook.Get(game);
    let desk = CCDeskBook.Get(game);
    if !IsDefined(card) || !IsDefined(book) || !IsDefined(desk) {
      return;
    }
    let lines: array<String>;
    let labels: array<String>;
    let acts: array<Int32>;
    if !c.CorpOn(game, corp) {
      card.subtitle = CCT(n"CyberbaneCorpo-File-OffSubtitle");
      ArrayPush(lines, CCT(CCCorpRegisteredHere(corp) ? n"CyberbaneCorpo-File-OffSmall" : n"CyberbaneCorpo-File-OffFaction"));
      card.lines = lines;
      card.actions = labels;
      card.colour = CBHubCardDim();
      card.pips = 0;
      return;
    }
    let tier = book.Tier(corp);
    let deskName = CCT(CCDeskNameKey(c.DeskOf(game, corp)));
    card.subtitle = tier > CCTierNobody() ? CCTf(n"CyberbaneCorpo-File-Subtitle", [CCT(CCTierNameKey(tier)), deskName])
                                          : CCT(n"CyberbaneCorpo-File-NoFile");
    this.FileLines(game, corp, true, lines);
    this.Incidents(book, corp, lines);
    c.desks.CardActs(game, corp, labels, acts);
    card.lines = lines;
    card.actions = labels;
    card.colour = CCTierColour(tier);
    card.pips = tier;
  }

  // The dossier's lines, shared by the card and the Partner Net site so the two never disagree. `withBrief`: the last risk
  // briefing as a line (the card; the site gives it a place of its own).
  public func FileLines(game: GameInstance, corp: Int32, withBrief: Bool, out lines: array<String>) -> Void {
    let c = this.core;
    let book = CCLiabilityBook.Get(game);
    let desk = CCDeskBook.Get(game);
    if !IsDefined(book) || !IsDefined(desk) {
      return;
    }
    let tier = book.Tier(corp);
    let deskName = CCT(CCDeskNameKey(c.DeskOf(game, corp)));
    ArrayPush(lines, CCTf(n"CyberbaneCorpo-File-Status", [CCT(CCTierNameKey(tier)), deskName]));
    ArrayPush(lines, CCTf(n"CyberbaneCorpo-File-Posture", [CCT(CCPostureKey(c.Posture(game, corp)))]));
    ArrayPush(lines, CCTf(n"CyberbaneCorpo-File-Costs", [IntToString(book.StaffLost(corp)), IntToString(desk.Settles(corp))]));
    if c.desks.SettleAllowed(game, corp) {
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-File-SettleCost",
                            [CCMoney(c.desks.SettlePrice(game, corp)), CCT(CCTierNameKey(tier - 1))]));
    } else {
      ArrayPush(lines, CCT(c.desks.SettleRefused(game, corp) ? n"CyberbaneCorpo-File-SettleRefused" : n"CyberbaneCorpo-File-NothingToSettle"));
    }
    ArrayPush(lines, CCT(desk.HasCode(corp) ? n"CyberbaneCorpo-File-CodeHeld" : n"CyberbaneCorpo-File-CodeNone"));
    let stake = c.board.Stake(corp);
    if stake > 0.0 {
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-File-Stake", [IntToString(c.board.Shares(corp)), CCPercent(stake),
                                                          CCT(CCShareTierKey(c.board.Tier(corp)))]));
    }
    let worth = c.board.Value(corp);
    if worth > 0.0 {
      ArrayPush(lines, CCHoldingLine(c.board, corp, stake > 0.0));
    }
    let service = CCServiceBook.Get(game);
    if IsDefined(service) && service.Invested(corp) > 0 {
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-File-Invested", [CCMoney(service.Invested(corp)), CCCorpName(corp)]));
    }
    let hire = c.hire.FileLine(game, corp);
    if StrLen(hire) > 0 {
      ArrayPush(lines, hire);
    }
    if c.OnBoard(corp) {
      ArrayPush(lines, CCT(c.board.DirectiveDue(game, corp) ? n"CyberbaneCorpo-File-BoardDue" : n"CyberbaneCorpo-File-BoardSpent"));
    }
    let program = c.programs.Running(game, corp);
    if program != CCProgramNone() {
      ArrayPush(lines, CCT(program == CCProgramRetainer() ? n"CyberbaneCorpo-File-OnRetainer" : n"CyberbaneCorpo-File-OnInternship"));
    }
    let response = CCResponseBook.Get(game);
    if IsDefined(response) && response.Bounty(corp) > 0 {
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-File-Bounty", [CCMoney(response.Bounty(corp))]));
    }
    if c.response.TeamOut(corp) {
      ArrayPush(lines, CCT(n"CyberbaneCorpo-File-TeamOut"));
    }
    let deals = CCDealBook.Get(game);
    if IsDefined(deals) && deals.HasFiles(corp) {
      ArrayPush(lines, CCT(n"CyberbaneCorpo-File-YouHaveFiles"));
    }
    let brief = c.desks.LastBriefing(corp);
    if withBrief && StrLen(brief) > 0 {
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-File-Briefing", [brief]));
    }
    ArrayPush(lines, CCT(n"CyberbaneCorpo-File-Fades"));
  }

  public func IncidentLines(game: GameInstance, corp: Int32, out lines: array<String>) -> Void {
    let book = CCLiabilityBook.Get(game);
    if IsDefined(book) {
      this.Incidents(book, corp, lines);
    }
  }

  // The latest incidents on this corporation's file, newest first, in its own words.
  private func Incidents(book: ref<CCLiabilityBook>, corp: Int32, out lines: array<String>) -> Void {
    let shown = 0;
    let i = book.LogCount() - 1;
    while i >= 0 && shown < CCFileShows() {
      if book.LogCorp(i) == corp {
        if shown == 0 {
          ArrayPush(lines, CCT(n"CyberbaneCorpo-File-OnFile"));
        }
        ArrayPush(lines, CCTf(CCIncidentKey(book.LogKind(i)), [IntToString(book.LogNumber(i)), CCT(CCDistrictKey(book.LogDistrict(i)))]));
        shown += 1;
      }
      i -= 1;
    }
    if shown == 0 {
      ArrayPush(lines, CCT(n"CyberbaneCorpo-File-Empty"));
    }
  }

  // ---- The Partner Net site: its pages' data, built on the tick ----------------------------------------------------

  public func Site() -> ref<CCSiteData> {
    return this.m_site;
  }

  private func BuildSite(game: GameInstance) -> ref<CCSiteData> {
    let site = new CCSiteData();
    site.ncse = CCNcseFound();
    site.ncx = CCNcxFound();
    site.program = this.ProgramLine(game);
    let asset: array<String>;
    this.core.asset.Lines(game, asset);
    site.asset = asset;
    let events = CCEventBook.Get(game);
    if IsDefined(events) {
      site.contract = this.JobLine(game, events);
      site.done = CCTf(n"CyberbaneCorpo-Hub-DoneLine", [IntToString(events.Done(CCJobCourier())), IntToString(events.Done(CCJobTakeover()))]);
    }
    let i = 0;
    while i < CCCorpCount() {
      ArrayPush(site.corps, this.SiteCorp(game, i));
      i += 1;
    }
    return site;
  }

  private func SiteCorp(game: GameInstance, corp: Int32) -> ref<CCSiteCorp> {
    let c = this.core;
    let s = new CCSiteCorp();
    s.corp = corp;
    s.name = CCCorpName(corp);
    s.on = c.CorpOn(game, corp);
    if !s.on {
      s.status = CCT(CCCorpRegisteredHere(corp) ? n"CyberbaneCorpo-File-OffSmall" : n"CyberbaneCorpo-File-OffFaction");
      return s;
    }
    let tier = c.Tier(game, corp);
    s.tier = tier;
    s.status = tier > CCTierNobody() ? CCTf(n"CyberbaneCorpo-File-Subtitle", [CCT(CCTierNameKey(tier)), CCT(CCDeskNameKey(c.DeskOf(game, corp)))])
                                     : CCT(n"CyberbaneCorpo-File-NoFile");
    s.posture = CCTf(n"CyberbaneCorpo-File-Posture", [CCT(CCPostureKey(c.Posture(game, corp)))]);
    let file: array<String>;
    this.FileLines(game, corp, false, file);
    s.file = file;
    let incidents: array<String>;
    this.IncidentLines(game, corp, incidents);
    s.incidents = incidents;
    s.brief = c.desks.LastBriefing(corp);
    let labels: array<String>;
    let acts: array<Int32>;
    c.desks.HubActions(game, corp, CCSiteMostActs(), labels, acts);
    s.labels = labels;
    s.acts = acts;
    let alerts: array<String>;
    this.SiteAlerts(game, corp, acts, alerts);
    s.alerts = alerts;
    let careers: array<String>;
    this.CareerLines(game, corp, careers);
    s.careers = careers;
    this.Investors(game, corp, s);
    return s;
  }

  // The directory's flags: what wants V's attention at this corporation.
  private func SiteAlerts(game: GameInstance, corp: Int32, acts: array<Int32>, out alerts: array<String>) -> Void {
    let c = this.core;
    let response = CCResponseBook.Get(game);
    if IsDefined(response) && response.Bounty(corp) > 0 {
      ArrayPush(alerts, CCTf(n"CyberbaneCorpo-Site-AlertBounty", [CCMoney(response.Bounty(corp))]));
    }
    if c.response.TeamOut(corp) {
      ArrayPush(alerts, CCT(n"CyberbaneCorpo-Site-AlertTeam"));
    }
    if ArrayContains(acts, CCActMeetAccept()) {
      ArrayPush(alerts, CCT(n"CyberbaneCorpo-Site-AlertMeeting"));
    }
    if ArrayContains(acts, CCActTakeProgram()) {
      ArrayPush(alerts, CCT(n"CyberbaneCorpo-Site-AlertOffer"));
    }
    let program = c.programs.Running(game, corp);
    if program != CCProgramNone() {
      ArrayPush(alerts, CCT(program == CCProgramRetainer() ? n"CyberbaneCorpo-Site-AlertRetainer" : n"CyberbaneCorpo-Site-AlertInternship"));
    }
    let deals = CCDealBook.Get(game);
    if IsDefined(deals) && deals.HasFiles(corp) {
      ArrayPush(alerts, CCT(n"CyberbaneCorpo-Site-AlertFiles"));
    }
    if ArrayContains(acts, CCActDirective()) {
      ArrayPush(alerts, CCT(n"CyberbaneCorpo-Site-AlertDirective"));
    }
  }

  // Careers: where V stands with Human Resources, by the same gates Programs offers by (MaybeOffer, MayOffer).
  private func CareerLines(game: GameInstance, corp: Int32, out lines: array<String>) -> Void {
    let c = this.core;
    let book = CCProgramBook.Get(game);
    if !c.l3.Present() || !CCS(game).programs || !IsDefined(book) {
      ArrayPush(lines, CCT(n"CyberbaneCorpo-Site-CareersClosed"));
      return;
    }
    if !CCCorpHasPeople(corp) {
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Site-CareersNone", [CCCorpName(corp)]));
      return;
    }
    // A job there of Arasaka Office Job's, kept by that mod: said first.
    let staff = corp == CCCorpArasaka() ? c.office.CareerLine() : "";
    if StrLen(staff) > 0 {
      ArrayPush(lines, staff);
    }
    let running = c.programs.Running(game, corp);
    if running != CCProgramNone() {
      ArrayPush(lines, CCTf(running == CCProgramRetainer() ? n"CyberbaneCorpo-Site-CareersOnRetainer" : n"CyberbaneCorpo-Site-CareersOnInternship",
                            [IntToString(this.DaysLeft(book))]));
      if running == CCProgramInternship() && book.Docked() > 0 {
        ArrayPush(lines, CCTf(n"CyberbaneCorpo-Site-CareersDocked", [CCMoney(book.Docked())]));
      }
      if running == CCProgramRetainer() && book.Misses() > 0 {
        ArrayPush(lines, CCT(n"CyberbaneCorpo-Site-CareersMissed"));
      }
    } else {
      ArrayPush(lines, this.CareerStanding(game, corp, book));
    }
    ArrayPush(lines, CCTf(n"CyberbaneCorpo-Site-CareersInternship", [CCMoney(CCRewardFor(CCConfig.InternshipPay()))]));
    ArrayPush(lines, CCTf(n"CyberbaneCorpo-Site-CareersRetainer", [CCMoney(CCRewardFor(CCConfig.RetainerPay()))]));
    if book.Internships() > 0 {
      ArrayPush(lines, CCTf(n"CyberbaneCorpo-Site-CareersServed", [IntToString(book.Internships())]));
    }
  }

  // Why Human Resources is or isn't writing to V, by the first gate that holds.
  private func CareerStanding(game: GameInstance, corp: Int32, book: ref<CCProgramBook>) -> String {
    let c = this.core;
    if c.programs.OfferPending(game, corp) {
      return CCT(n"CyberbaneCorpo-Site-CareersOffer");
    }
    if book.Barred(corp) {
      return CCT(n"CyberbaneCorpo-Site-CareersBarred");
    }
    if c.OnBoard(corp) {
      return CCT(n"CyberbaneCorpo-Site-CareersBoard");
    }
    if c.Staff(corp) {
      return CCT(n"CyberbaneCorpo-Site-CareersStaffNoOffers");
    }
    if corp == CCCorpArasaka() && CCLifePath(game) == EnumInt(gamedataLifePath.Corporate) {
      return CCT(n"CyberbaneCorpo-Site-CareersNoRehire");
    }
    if book.Kind() != CCProgramNone() {
      return CCTf(n"CyberbaneCorpo-Site-CareersElsewhere", [CCCorpName(book.Corp())]);
    }
    return CCTf(n"CyberbaneCorpo-Site-CareersOpen", [IntToString(RoundF(CCConfig.ProgramStreetCred()))]);
  }

  // Investor Relations: V's holding, what each rung brings, the next rung, and the board's directive.
  private func Investors(game: GameInstance, corp: Int32, s: ref<CCSiteCorp>) -> Void {
    let c = this.core;
    let share = c.board.Tier(corp);
    s.shareTier = share;
    let stake = c.board.Stake(corp);
    let worth = c.board.Value(corp);
    s.stake = stake > 0.0 ? CCTf(n"CyberbaneCorpo-File-Stake", [IntToString(c.board.Shares(corp)), CCPercent(stake), CCT(CCShareTierKey(share))])
                          : (worth > 0.0 ? CCHoldingLine(c.board, corp, false)
                                         : (c.board.Waiting() ? CCT(n"CyberbaneCorpo-Site-StakeReading")
                                                              : CCTf(n"CyberbaneCorpo-Site-NoStake", [CCCorpName(corp)])));
    if stake > 0.0 && worth > 0.0 {
      s.stake += " " + CCHoldingLine(c.board, corp, true);
    }
    let perks: array<String>;
    let tier = CCShareRetail();
    while tier <= CCShareControl() {
      ArrayPush(perks, CCT(CCSharePerkKey(tier)));
      tier += 1;
    }
    s.perks = perks;
    if CCNcxFound() {
      s.ladderNote = CCTf(n"CyberbaneCorpo-Site-LadderNcx", [CCMoney(RoundF(CCShareValueFloor(CCShareMinor()))),
                          CCMoney(RoundF(CCShareValueFloor(CCShareSignificant()))), CCMoney(RoundF(CCShareValueFloor(CCShareBoard()))),
                          CCMoney(RoundF(CCShareValueFloor(CCShareControl())))]);
    }
    if share == CCShareNone() {
      s.next = CCT(n"CyberbaneCorpo-Site-NextAny");
    } else {
      // The next rung on each exchange installed.
      if share < CCShareControl() {
        let nextKey = CCShareTierKey(share + 1);
        if CCNcseFound() || !CCNcxFound() {
          s.next = CCTf(n"CyberbaneCorpo-Site-Next", [CCPercent(CCShareFloor(share + 1)), CCT(nextKey)]);
        }
        if CCNcxFound() {
          let byValue = CCTf(n"CyberbaneCorpo-Site-NextValue", [CCMoney(RoundF(CCShareValueFloor(share + 1))), CCT(nextKey)]);
          s.next = StrLen(s.next) > 0 ? s.next + " " + byValue : byValue;
        }
      }
    }
    s.investNote = CCTf(n"CyberbaneCorpo-Site-InvestNote", [CCMoney(CCConfig.InvestPrice()), CCCorpName(corp)]);
    if c.OnBoard(corp) {
      s.directive = CCT(c.board.DirectiveDue(game, corp) ? n"CyberbaneCorpo-File-BoardDue" : n"CyberbaneCorpo-File-BoardSpent");
    }
  }
}

// A holding on Night City Exchange in words; `also` under a Stake line, which already says what it makes V.
@if(ModuleExists("Cyberbane.Api2"))
public func CCHoldingLine(board: ref<CCBoard>, corp: Int32, also: Bool) -> String {
  let shares = IntToString(board.NcxShares(corp));
  let worth = CCMoney(RoundF(MinF(board.Value(corp), 2000000000.0)));
  return also ? CCTf(n"CyberbaneCorpo-File-HoldingAlso", [shares, worth])
              : CCTf(n"CyberbaneCorpo-File-Holding", [shares, worth, CCT(CCShareTierKey(board.Tier(corp)))]);
}

// Where Corpo's cards sit among the Hub's rows: after Cyberbane's own and MADMAX's (100 and 101), from 200
// (expansions.md 5.4).
public func CCHubOrder() -> Int32 = 200

// A stake as people write one: 3.2%.
public func CCPercent(fraction: Float) -> String {
  let tenths = RoundF(fraction * 1000.0);
  return CCTf(n"CyberbaneCorpo-Format-Percent", [IntToString(tenths / 10), IntToString(tenths % 10)]);
}

// How many incidents a card shows.
public func CCFileShows() -> Int32 = 6

// A card's colour by tier: dim with no file, cyan while it is with Client Relations, amber with Legal and Asset Recovery,
// red with Special Projects.
@if(ModuleExists("Cyberbane.Api2"))
public func CCTierColour(tier: Int32) -> Int32 {
  if tier >= CCTierTermination() { return CBHubCardRed(); }
  if tier >= CCTierFlagged() { return CBHubCardAmber(); }
  if tier >= CCTierNoticed() { return CBHubCardCyan(); }
  return CBHubCardDim();
}
