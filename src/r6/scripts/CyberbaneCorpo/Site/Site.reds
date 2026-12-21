module CyberbaneCorpo

@if(ModuleExists("BrowserExtension.DataStructures"))
import BrowserExtension.DataStructures.*
@if(ModuleExists("BrowserExtension.Classes"))
import BrowserExtension.Classes.*
@if(ModuleExists("BrowserExtension.System"))
import BrowserExtension.System.*

// Partner Net, the corporations' extranet, on every computer's browser (NETdir://partners.net), through the Browser
// Extension Framework (r457 and gh057). A directory of the five corporations, and a portal for each with four pages:
// Your File (the dossier and its incidents), Services (every desk service on offer, as buttons), Careers (Human
// Resources) and Investor Relations (V's stake, what each rung brings, and a link to NCSE's exchange).
//
// What it draws is data the Hub built on Cyberbane's last tick (Site/SiteData.reds); a button is handed to the core and
// done on the next tick (Desks.DrainQueue). So nothing in the browser's own events reads Cyberbane or touches the world.
// The widgets are Corpo's own, drawn into the slot the framework owns (a page of the browser, as the framework's own
// BrowserEventsListener expects), never put into the game's own screens. The only game code Corpo hooks is the browser's
// controller starting and stopping, to make and drop the site. Without the framework installed none of this exists, and
// Your File stays on the Hub.

// The framework is installed and switched on: the site is there to carry Your File.
@if(ModuleExists("BrowserExtension.System"))
public func CCBrowserSiteOn(game: GameInstance) -> Bool {
  let container = GameInstance.GetScriptableSystemsContainer(game);
  if !IsDefined(container) {
    return false;
  }
  let system = container.Get(n"BrowserExtension.System.BrowserExtensionSystem") as BrowserExtensionSystem;
  return IsDefined(system) && system.IsEnabled();
}

@if(!ModuleExists("BrowserExtension.System"))
public func CCBrowserSiteOn(game: GameInstance) -> Bool = false

// ---- The page's look: the game's own fonts, a dark extranet with each corporation's colour -----------------------

// The page is drawn in the browser's design units (about 3140 by 1400), shown at roughly half that on a monitor, so no
// text is smaller than 32.
public func CCSiteWidth() -> Float = 3140.0
public func CCSiteHeight() -> Float = 1400.0
public func CCSiteLeft() -> Float = 70.0
public func CCSiteBottom() -> Float = 1300.0

public func CCSiteDisplayFont() -> String = "base\\gameplay\\gui\\fonts\\orbitron\\orbitron.inkfontfamily"
public func CCSiteBodyFont() -> String = "base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily"

public func CCSiteBg() -> HDRColor = new HDRColor(0.035, 0.04, 0.055, 1.0)
public func CCSitePanel() -> HDRColor = new HDRColor(0.075, 0.085, 0.11, 1.0)
public func CCSiteRule() -> HDRColor = new HDRColor(0.2, 0.24, 0.3, 1.0)
public func CCSiteInk() -> HDRColor = new HDRColor(0.86, 0.89, 0.92, 1.0)
public func CCSiteDim() -> HDRColor = new HDRColor(0.5, 0.55, 0.62, 1.0)
public func CCSiteBrand() -> HDRColor = new HDRColor(0.37, 0.96, 0.97, 1.0)
public func CCSiteWarn() -> HDRColor = new HDRColor(1.0, 0.72, 0.26, 1.0)
public func CCSiteHover() -> HDRColor = new HDRColor(1.0, 1.0, 1.0, 1.0)
// A button's face: all but invisible, so it still takes the pointer, and a little lighter under it.
public func CCSiteRestOpacity() -> Float = 0.01
public func CCSiteHoverOpacity() -> Float = 0.1

// ---- A button --------------------------------------------------------------------------------------------------

// Where it goes (an address), or the service it asks for (a corporation and a desk action). Held by the site for as
// long as its page is up, and one page longer: a click rebuilds the page from inside its own button's event.
@if(ModuleExists("BrowserExtension.System"))
public class CCSiteClick extends IScriptable {
  public let site: wref<CCSiteListener>;
  public let face: wref<inkWidget>;
  public let address: String;
  public let corp: Int32;
  public let act: Int32;

  protected cb func OnRelease(e: ref<inkPointerEvent>) -> Bool {
    let site = this.site;
    if IsDefined(e) && e.IsAction(n"click") && IsDefined(site) {
      site.Clicked(this.address, this.corp, this.act);
    }
    return false;
  }

  protected cb func OnHoverOver(e: ref<inkPointerEvent>) -> Bool {
    let face = this.face;
    if IsDefined(face) {
      face.SetOpacity(CCSiteHoverOpacity());
    }
    return false;
  }

  protected cb func OnHoverOut(e: ref<inkPointerEvent>) -> Bool {
    let face = this.face;
    if IsDefined(face) {
      face.SetOpacity(CCSiteRestOpacity());
    }
    return false;
  }
}

// A page to load on the next frame. The browser may have closed by then: then the site is gone and nothing happens.
@if(ModuleExists("BrowserExtension.System"))
public class CCSiteGo extends DelayCallback {
  public let site: wref<CCSiteListener>;
  public let address: String;

  public func Call() -> Void {
    let site = this.site;
    if IsDefined(site) {
      site.Go(this.address);
    }
  }
}

// ---- The site ----------------------------------------------------------------------------------------------------

@if(ModuleExists("BrowserExtension.System"))
public class CCSiteListener extends BrowserEventsListener {
  private let m_clicks: array<ref<CCSiteClick>>;
  private let m_lastClicks: array<ref<CCSiteClick>>;
  private let m_address: String;

  public func Init(logic: ref<BrowserGameController>) {
    super.Init(logic);
    // The framework's own icon from the game's internet atlas stays (Init set it).
    this.m_siteData.address = CCSiteRoot();
    this.m_siteData.shortName = CCT(n"CyberbaneCorpo-Site-Short");
  }

  public func Uninit() {
    ArrayClear(this.m_clicks);
    ArrayClear(this.m_lastClicks);
    super.Uninit();
  }

  public func GetWebPage(address: String) -> ref<inkCompoundWidget> {
    this.m_address = address;
    ArrayClear(this.m_lastClicks);
    for click in this.m_clicks {
      ArrayPush(this.m_lastClicks, click);
    }
    ArrayClear(this.m_clicks);
    let root = new inkCanvas();
    root.SetAnchor(inkEAnchor.Fill);
    this.Box(root, 0.0, 0.0, CCSiteWidth(), CCSiteHeight(), CCSiteBg());
    this.Masthead(root);
    let data = this.Data();
    let corp = CCSiteCorpOf(address);
    if !IsDefined(data) || corp >= ArraySize(data.corps) {
      this.Down(root);
    } else {
      if corp < 0 {
        this.Directory(root, data);
      } else {
        this.Portal(root, data, data.corps[corp], CCSiteTabOf(address, corp));
      }
    }
    this.Label(root, CCT(n"CyberbaneCorpo-Site-Footer"), CCSiteLeft(), CCSiteBottom() + 30.0, 32, n"Medium", CCSiteDim(), false);
    return root;
  }

  // A button pressed. A service is only written down here, for the core's next tick. The page changes on the next
  // frame, never inside the click, since loading a page replaces the one the button sits on (expansions.md 5.4): a
  // link's page, or this one again so a service's button reads as sent.
  public func Clicked(address: String, corp: Int32, act: Int32) -> Void {
    let owner = this.m_deviceObject;
    if !IsDefined(owner) {
      return;
    }
    let game = owner.GetGame();
    if StrLen(address) == 0 {
      let core = this.Core();
      if IsDefined(core) {
        core.SiteAct(game, corp, act);
      }
    }
    let delays = GameInstance.GetDelaySystem(game);
    if IsDefined(delays) {
      let go = new CCSiteGo();
      go.site = this;
      go.address = StrLen(address) > 0 ? address : this.m_address;
      delays.DelayCallbackNextFrame(go);
    }
  }

  public func Go(address: String) -> Void {
    let logic = this.m_deviceLogicController;
    if IsDefined(logic) {
      logic.LoadPageByAddress(address);
    }
  }

  private func Core() -> ref<CCCoreBase> {
    let owner = this.m_deviceObject;
    if !IsDefined(owner) {
      return null;
    }
    let sys = CCSystem.Get(owner.GetGame());
    if !IsDefined(sys) {
      return null;
    }
    return sys.Core();
  }

  private func Data() -> ref<CCSiteData> {
    let owner = this.m_deviceObject;
    let core = this.Core();
    if !IsDefined(owner) || !IsDefined(core) {
      return null;
    }
    return core.SiteData(owner.GetGame());
  }

  private func Queued(corp: Int32, act: Int32) -> Bool {
    let core = this.Core();
    return IsDefined(core) && core.SiteQueued(corp, act);
  }

  // ---- Every page's head -----------------------------------------------------------------------------------------

  private func Masthead(root: ref<inkCanvas>) -> Void {
    let x = CCSiteLeft();
    this.Label(root, CCT(n"CyberbaneCorpo-Site-Brand"), x, 28.0, 60, n"Bold", CCSiteBrand(), true);
    this.Label(root, CCT(n"CyberbaneCorpo-Site-Tagline"), x, 104.0, 34, n"Medium", CCSiteDim(), false);
    this.Box(root, x, 160.0, CCSiteWidth() - 2.0 * x, 3.0, CCSiteRule());
  }

  private func Down(root: ref<inkCanvas>) -> Void {
    let x = CCSiteLeft();
    this.Label(root, CCT(n"CyberbaneCorpo-Site-DownTitle"), x, 260.0, 48, n"Bold", CCSiteWarn(), true);
    this.Para(root, CCT(n"CyberbaneCorpo-Site-Down"), x, 350.0, 2000.0, 40, n"Medium", CCSiteInk());
  }

  // ---- The directory ---------------------------------------------------------------------------------------------

  private func Directory(root: ref<inkCanvas>, data: ref<CCSiteData>) -> Void {
    let x = CCSiteLeft();
    this.Label(root, CCT(n"CyberbaneCorpo-Site-DirectoryTitle"), x, 190.0, 38, n"Bold", CCSiteDim(), true);
    let i = 0;
    while i < ArraySize(data.corps) {
      this.Tile(root, data.corps[i], x + Cast<Float>(i) * 600.0, 260.0, 570.0, 740.0);
      i += 1;
    }
    let y = 1040.0;
    this.Label(root, CCT(n"CyberbaneCorpo-Site-ContractTitle"), x, y, 34, n"Bold", CCSiteDim(), true);
    y += 56.0;
    y = this.Para(root, StrLen(data.contract) > 0 ? data.contract : CCT(n"CyberbaneCorpo-Site-NoContract"), x, y, 2990.0, 40, n"Semi-Bold",
                  StrLen(data.contract) > 0 ? CCSiteWarn() : CCSiteInk());
    if StrLen(data.program) > 0 {
      y = this.Para(root, data.program, x, y, 2990.0, 40, n"Medium", CCSiteInk());
    }
    if StrLen(data.done) > 0 && y < CCSiteBottom() - 40.0 {
      y = this.Para(root, data.done, x, y, 2990.0, 36, n"Medium", CCSiteDim());
    }
    for line in data.asset {
      if y < CCSiteBottom() - 40.0 {
        y = this.Para(root, line, x, y, 2990.0, 36, n"Semi-Bold", CCSiteBrand());
      }
    }
  }

  // A corporation's card in the directory; the whole card opens its portal.
  private func Tile(root: ref<inkCanvas>, s: ref<CCSiteCorp>, x: Float, y: Float, w: Float, h: Float) -> Void {
    let colour = CCCorpColour(s.corp);
    this.Box(root, x, y, w, h, CCSitePanel());
    this.Box(root, x, y, w, 10.0, s.on ? colour : CCSiteRule());
    let pad = 26.0;
    let inner = w - 2.0 * pad;
    let bottom = y + h - 110.0;
    this.Label(root, StrUpper(s.name), x + pad, y + 40.0, 44, n"Bold", s.on ? colour : CCSiteDim(), true);
    let at = y + 120.0;
    if !s.on {
      this.Para(root, s.status, x + pad, at, inner, 36, n"Medium", CCSiteDim());
      return;
    }
    at = this.Para(root, s.status, x + pad, at, inner, 36, n"Semi-Bold", CCSiteTierColour(s.tier));
    at = this.Para(root, s.posture, x + pad, at, inner, 36, n"Medium", CCSiteInk());
    if s.shareTier > CCShareNone() {
      at = this.Para(root, CCT(CCShareTierKey(s.shareTier)), x + pad, at, inner, 36, n"Medium", colour);
    }
    at += 16.0;
    for alert in s.alerts {
      if at < bottom {
        at = this.Para(root, alert, x + pad, at, inner, 34, n"Semi-Bold", CCSiteWarn());
      }
    }
    this.Box(root, x + pad, y + h - 96.0, inner, 2.0, CCSiteRule());
    this.Label(root, CCT(n"CyberbaneCorpo-Site-OpenPortal"), x + pad, y + h - 76.0, 36, n"Bold", colour, false);
    this.Hit(root, x, y, w, h, CCSiteCorpAddress(s.corp), -1, 0);
  }

  // ---- A corporation's portal ------------------------------------------------------------------------------------

  private func Portal(root: ref<inkCanvas>, data: ref<CCSiteData>, s: ref<CCSiteCorp>, tab: Int32) -> Void {
    let x = CCSiteLeft();
    let colour = CCCorpColour(s.corp);
    this.Link(root, CCT(n"CyberbaneCorpo-Site-Back"), CCSiteWidth() - x - 440.0, 30.0, 440.0, 84.0, CCSiteRoot(), CCSiteBrand());
    this.Label(root, StrUpper(s.name), x, 186.0, 56, n"Bold", colour, true);
    this.Label(root, s.status, x, 262.0, 40, n"Semi-Bold", s.on ? CCSiteTierColour(s.tier) : CCSiteDim(), false);
    if !s.on {
      return;
    }
    let t = 0;
    while t < CCSiteTabs() {
      this.Tab(root, s.corp, t, t == tab, x + Cast<Float>(t) * 600.0, 330.0);
      t += 1;
    }
    let top = 450.0;
    if tab == CCSiteTabServices() {
      this.Services(root, s, top);
    } else {
      if tab == CCSiteTabCareers() {
        this.Careers(root, s, top);
      } else {
        if tab == CCSiteTabInvestors() {
          this.Investors(root, data, s, top);
        } else {
          this.File(root, s, top);
        }
      }
    }
  }

  private func Tab(root: ref<inkCanvas>, corp: Int32, tab: Int32, current: Bool, x: Float, y: Float) -> Void {
    let colour = CCCorpColour(corp);
    let w = 580.0;
    let h = 76.0;
    this.Box(root, x, y, w, h, CCSitePanel());
    if current {
      this.Box(root, x, y + h - 6.0, w, 6.0, colour);
    }
    this.Label(root, StrUpper(CCT(CCSiteTabKey(tab))), x + 28.0, y + 16.0, 38, n"Bold", current ? colour : CCSiteInk(), false);
    if !current {
      this.Hit(root, x, y, w, h, CCSiteTabAddress(corp, tab), -1, 0);
    }
  }

  // Your File: the dossier on the left, what is on file on the right.
  private func File(root: ref<inkCanvas>, s: ref<CCSiteCorp>, top: Float) -> Void {
    let x = CCSiteLeft();
    let y = top;
    for line in s.file {
      if y < CCSiteBottom() - 40.0 {
        y = this.Para(root, line, x, y, 1640.0, 40, n"Medium", CCSiteInk()) + 8.0;
      }
    }
    let rx = 1820.0;
    y = top;
    let first = true;
    for line in s.incidents {
      if y < CCSiteBottom() - 40.0 {
        y = this.Para(root, line, rx, y, 1250.0, 36, first ? n"Bold" : n"Medium", first ? CCSiteDim() : CCSiteInk()) + 6.0;
      }
      first = false;
    }
  }

  // Services: every desk service on offer now, and the last risk briefing.
  private func Services(root: ref<inkCanvas>, s: ref<CCSiteCorp>, top: Float) -> Void {
    let x = CCSiteLeft();
    let colour = CCCorpColour(s.corp);
    let w = 1500.0;
    let y = top;
    if ArraySize(s.labels) == 0 {
      y = this.Para(root, CCT(n"CyberbaneCorpo-Site-NoServices"), x, y, w, 40, n"Medium", CCSiteInk());
    }
    let i = 0;
    while i < ArraySize(s.labels) && i < ArraySize(s.acts) && y < CCSiteBottom() - 200.0 {
      this.Service(root, s, i, x, y, w, colour);
      y += 104.0;
      i += 1;
    }
    this.Para(root, CCT(n"CyberbaneCorpo-Site-ServicesNote"), x, y + 10.0, w, 34, n"Medium", CCSiteDim());
    let rx = 1700.0;
    this.Label(root, CCT(n"CyberbaneCorpo-Site-BriefTitle"), rx, top, 34, n"Bold", CCSiteDim(), true);
    this.Para(root, StrLen(s.brief) > 0 ? s.brief : CCT(n"CyberbaneCorpo-Site-NoBrief"), rx, top + 60.0, 1370.0, 38, n"Medium", CCSiteInk());
  }

  // One service's button, or word that it was sent.
  private func Service(root: ref<inkCanvas>, s: ref<CCSiteCorp>, i: Int32, x: Float, y: Float, w: Float, colour: HDRColor) -> Void {
    let sent = this.Queued(s.corp, s.acts[i]);
    this.Box(root, x, y, w, 84.0, CCSitePanel());
    this.Box(root, x, y, 8.0, 84.0, sent ? CCSiteRule() : colour);
    this.Label(root, s.labels[i], x + 36.0, y + 20.0, 38, n"Semi-Bold", sent ? CCSiteDim() : CCSiteInk(), false);
    if sent {
      this.Label(root, CCT(n"CyberbaneCorpo-Site-Sent"), x + w - 260.0, y + 20.0, 38, n"Bold", CCSiteWarn(), false);
    } else {
      this.Hit(root, x, y, w, 84.0, "", s.corp, s.acts[i]);
    }
  }

  // Careers: what Human Resources makes of V, and what it offers.
  private func Careers(root: ref<inkCanvas>, s: ref<CCSiteCorp>, top: Float) -> Void {
    let x = CCSiteLeft();
    this.Label(root, CCT(n"CyberbaneCorpo-Site-CareersTitle"), x, top, 34, n"Bold", CCSiteDim(), true);
    let y = top + 60.0;
    let first = true;
    for line in s.careers {
      if y < CCSiteBottom() - 40.0 {
        y = this.Para(root, line, x, y, 2200.0, 40, first ? n"Semi-Bold" : n"Medium", first ? CCCorpColour(s.corp) : CCSiteInk()) + 14.0;
      }
      first = false;
    }
  }

  // Investor Relations: V's holding on the left, the ladder on the right.
  private func Investors(root: ref<inkCanvas>, data: ref<CCSiteData>, s: ref<CCSiteCorp>, top: Float) -> Void {
    let x = CCSiteLeft();
    let colour = CCCorpColour(s.corp);
    let w = 1450.0;
    let y = this.Para(root, s.stake, x, top, w, 40, n"Semi-Bold", s.shareTier > CCShareNone() ? colour : CCSiteInk()) + 10.0;
    if StrLen(s.next) > 0 {
      y = this.Para(root, s.next, x, y, w, 38, n"Medium", CCSiteInk()) + 10.0;
    }
    if StrLen(s.directive) > 0 {
      y = this.Para(root, s.directive, x, y, w, 38, n"Medium", CCSiteWarn()) + 10.0;
    }
    y += 20.0;
    // A link to each exchange installed, side by side.
    if data.ncse {
      this.Link(root, CCT(n"CyberbaneCorpo-Site-Trade"), x, y, 640.0, 84.0, CCNcseAddress(), colour);
    }
    if data.ncx {
      this.Link(root, CCT(n"CyberbaneCorpo-Site-TradeNcx"), data.ncse ? x + 680.0 : x, y, 640.0, 84.0, CCNcxAddress(), colour);
    }
    if !data.ncse && !data.ncx {
      y = this.Para(root, CCT(n"CyberbaneCorpo-Site-NoExchange"), x, y, w, 34, n"Medium", CCSiteDim()) + 20.0;
    } else {
      y += 104.0;
    }
    // Money straight into it, stock or not: the button while it is on offer, and how it works either way.
    let invest = ArrayFindFirst(s.acts, CCActInvest());
    if invest >= 0 && invest < ArraySize(s.labels) {
      this.Service(root, s, invest, x, y, w, colour);
      y += 104.0;
    }
    this.Para(root, s.investNote, x, y, w, 34, n"Medium", CCSiteDim());
    let rx = 1640.0;
    this.Label(root, CCT(n"CyberbaneCorpo-Site-LadderTitle"), rx, top, 34, n"Bold", CCSiteDim(), true);
    let ry = top + 64.0;
    let i = 0;
    while i < ArraySize(s.perks) {
      let reached = s.shareTier >= CCShareRetail() + i;
      this.Box(root, rx, ry + 14.0, 22.0, 22.0, reached ? colour : CCSiteRule());
      ry = this.Para(root, s.perks[i], rx + 50.0, ry, 1380.0, 36, reached ? n"Semi-Bold" : n"Medium", reached ? CCSiteInk() : CCSiteDim()) + 14.0;
      i += 1;
    }
    if StrLen(s.ladderNote) > 0 {
      this.Para(root, s.ladderNote, rx + 50.0, ry + 10.0, 1380.0, 32, n"Medium", CCSiteDim());
    }
  }

  // ---- Drawing -----------------------------------------------------------------------------------------------------

  private func Label(parent: ref<inkCompoundWidget>, text: String, x: Float, y: Float, size: Int32, style: CName, colour: HDRColor,
                     display: Bool) -> ref<inkText> {
    let t = new inkText();
    t.SetFontFamily(display ? CCSiteDisplayFont() : CCSiteBodyFont());
    t.SetFontStyle(style);
    t.SetFontSize(size);
    t.SetTintColor(colour);
    t.SetAnchor(inkEAnchor.TopLeft);
    t.SetAnchorPoint(new Vector2(0.0, 0.0));
    t.SetFitToContent(true);
    t.SetTranslation(new Vector2(x, y));
    t.SetText(text);
    parent.AddChildWidget(t);
    return t;
  }

  // A text over as many lines as it takes at `width`; where the next thing goes below it.
  private func Para(parent: ref<inkCompoundWidget>, text: String, x: Float, y: Float, width: Float, size: Int32, style: CName,
                    colour: HDRColor) -> Float {
    let step = Cast<Float>(size) * 1.25;
    let chars = Max(FloorF(width / (Cast<Float>(size) * 0.5)), 12);
    let lines = CCWrap(text, chars);
    let at = y;
    for line in lines {
      this.Label(parent, line, x, at, size, style, colour, false);
      at += step;
    }
    return at;
  }

  private func Box(parent: ref<inkCompoundWidget>, x: Float, y: Float, w: Float, h: Float, colour: HDRColor) -> ref<inkRectangle> {
    let r = new inkRectangle();
    r.SetAnchor(inkEAnchor.TopLeft);
    r.SetAnchorPoint(new Vector2(0.0, 0.0));
    r.SetSize(new Vector2(w, h));
    r.SetTranslation(new Vector2(x, y));
    r.SetTintColor(colour);
    parent.AddChildWidget(r);
    return r;
  }

  // A boxed link to another page.
  private func Link(parent: ref<inkCompoundWidget>, text: String, x: Float, y: Float, w: Float, h: Float, address: String,
                    colour: HDRColor) -> Void {
    this.Box(parent, x, y, w, h, CCSitePanel());
    this.Box(parent, x, y, 8.0, h, colour);
    this.Label(parent, text, x + 34.0, y + (h - 46.0) / 2.0, 38, n"Bold", colour, false);
    this.Hit(parent, x, y, w, h, address, -1, 0);
  }

  // What takes the pointer, over whatever was drawn there: so it is drawn last.
  private func Hit(parent: ref<inkCompoundWidget>, x: Float, y: Float, w: Float, h: Float, address: String, corp: Int32, act: Int32) -> Void {
    let face = this.Box(parent, x, y, w, h, CCSiteHover());
    face.SetOpacity(CCSiteRestOpacity());
    face.SetInteractive(true);
    let click = new CCSiteClick();
    click.site = this;
    click.face = face;
    click.address = address;
    click.corp = corp;
    click.act = act;
    face.RegisterToCallback(n"OnRelease", click, n"OnRelease");
    face.RegisterToCallback(n"OnHoverOver", click, n"OnHoverOver");
    face.RegisterToCallback(n"OnHoverOut", click, n"OnHoverOut");
    ArrayPush(this.m_clicks, click);
  }
}

// The site lives as long as the browser's controller: made when a computer's browser starts, dropped when it stops.
// Both are the game's own events, so the original runs first, as a statement, and the event's answer is Corpo's own.
// Without the framework none of this is compiled, so Corpo hooks nothing in the game at all.
@if(ModuleExists("BrowserExtension.System"))
@addField(BrowserGameController)
private let m_ccSite: ref<CCSiteListener>;

@if(ModuleExists("BrowserExtension.System"))
@wrapMethod(BrowserGameController)
protected cb func OnInitialize() -> Bool {
  wrappedMethod();
  this.m_ccSite = new CCSiteListener();
  this.m_ccSite.Init(this);
  return true;
}

@if(ModuleExists("BrowserExtension.System"))
@wrapMethod(BrowserGameController)
protected cb func OnUninitialize() -> Bool {
  wrappedMethod();
  if IsDefined(this.m_ccSite) {
    this.m_ccSite.Uninit();
    this.m_ccSite = null;
  }
  return true;
}
