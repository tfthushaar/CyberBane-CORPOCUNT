module CyberbaneCorpo

import Codeware.Localization.*

// CyberBane - Corpo Expansion: English, the language every other one falls back to.
//
// Every line Corpo shows the player is in this one file, by key (CyberbaneCorpo-<Area>-<Id>): one class, one method per
// part of the mod. The code asks for a line by its key (CCT and CCTf, in Core/Base.reds). Log lines are not here: they
// are for bug reports.
//
// The easy way: tools/translate.py (github.com/tfthushaar/CyberBane-CORPOCUNT), run from the game folder with Python 3.8+.
//   python translate.py new de-de corpo     makes your file, every line ready to translate, steps 1 to 3 below done
//   python translate.py check <your file>   lists what the game would show wrong
//   python translate.py update <your file>  after an update: keeps your work, marks the new and changed lines
// When your translation loads, the game's log says how much of it is translated and what is still in English.
//
// To translate Corpo:
//   1. Copy this file into a folder of your own beside Corpo's, for example r6/scripts/CyberbaneCorpo_de/German.reds.
//      A folder of your own, so updating Corpo never overwrites your work.
//   2. In your copy, replace CCLocalizationEnUs with CyberbaneCorpoText_ and your game language with its dash as an
//      underscore: CyberbaneCorpoText_de_de, CyberbaneCorpoText_fr_fr, CyberbaneCorpoText_es_es,
//      CyberbaneCorpoText_pt_br, CyberbaneCorpoText_ru_ru, CyberbaneCorpoText_zh_cn and so on, the codes the game uses for
//      its interface languages. Corpo finds your package by that name (Localization/Provider.reds).
//   3. Replace the first line, module CyberbaneCorpo, with one of your own, for example: module CyberbaneCorpoDe
//      Keep the import line as it is.
//   4. Translate the second text in each this.Text(...) line and leave the first one, the key, exactly as it is.
//      Numbered slots like {0} and {1} are filled in by the game (a corporation, a place, a number of eddies, a time):
//      put them wherever your language needs them, in any order. The comment above a line says what fills its slots.
//      A line you have not translated yet can be deleted, and the English shows there instead. Keep every method, even
//      an empty one.
//   5. A line spoken to V can have a female and a male form: this.Text(key, "female", "male").
//   6. Keys ending in a corporation (-Arasaka, -Militech, -KangTao, -Biotechnica, -Petrochem) name that corporation
//      themselves; keep all five. DefineFormats sets how numbers and lists are written in your language.
//   7. Keep these as they are, because Corpo reads them: the \n line breaks, and a leading or trailing space where a
//      line has one (the separators in DefineFormats).
// When Corpo adds or changes lines, they show in English until your file has them; each release's changelog says which
// parts of this file changed. The log says whether your translation loaded ("Translation for ... loaded"), and once a
// launch whether translations can load at all ("Translations can load here").
//
// Voice (corpo.md 5): nobody at a corporation hates V; each desk has its own voice. Client Relations is polite and
// threatening only by implication, Legal writes like a notice, Asset Recovery is short, Special Projects says almost
// nothing, Accounting thanks V for choosing the corporation, and Bianca V is polished, dry and discreet. No line names
// or speaks for a story character, and no line promises anything the game will not do.

public class CCLocalizationEnUs extends ModLocalizationPackage {
  protected func DefineTexts() -> Void {
    // Keep this line in every language, translated or not: Corpo asks the game for it to learn whether mod texts load
    // on this setup at all.
    this.Text("CyberbaneCorpo-Probe", "ok");
    this.DefineFormats();
    this.DefineCorps();
    this.DefineLedger();
    this.DefineDesks();
    this.DefineCity();
    this.DefineHub();
    this.DefineHistory();
    this.DefineResponse();
    this.DefinePrograms();
    this.DefineDeals();
    this.DefineShares();
    this.DefineTitles();
    this.DefineSite();
    this.DefineAsset();
    this.DefinePosts();
    this.DefineGround();
    this.DefineHire();
    this.DefineGuide();
    this.DefineSettings();
  }

  // How numbers and lists are written: the separator in 4,000, between the items of a list, between longer items, and a
  // stake ({0} whole, {1} tenths: 3.2%). Keep the spaces where these have them.
  private func DefineFormats() -> Void {
    this.Text("CyberbaneCorpo-Format-Thousands", ",");
    this.Text("CyberbaneCorpo-Format-List", ", ");
    this.Text("CyberbaneCorpo-Format-ListLong", "; ");
    this.Text("CyberbaneCorpo-Format-Percent", "{0}.{1}%");
  }

  private func DefineCorps() -> Void {
    this.Text("CyberbaneCorpo-Corp-Arasaka", "Arasaka");
    this.Text("CyberbaneCorpo-Corp-Militech", "Militech");
    this.Text("CyberbaneCorpo-Corp-KangTao", "Kang Tao");
    this.Text("CyberbaneCorpo-Corp-Biotechnica", "Biotechnica");
    this.Text("CyberbaneCorpo-Corp-Petrochem", "Petrochem");
    // Each corporation's customer service line: the contact its texts come from.
    this.Text("CyberbaneCorpo-Line-Arasaka", "Arasaka Client Relations");
    this.Text("CyberbaneCorpo-Line-Militech", "Militech Partner Support");
    this.Text("CyberbaneCorpo-Line-KangTao", "Kang Tao Customer Care");
    this.Text("CyberbaneCorpo-Line-Biotechnica", "Biotechnica Grower Services");
    this.Text("CyberbaneCorpo-Line-Petrochem", "Petrochem Partner Desk");
    // Cyberbane's words for Biotechnica and Petrochem, and what each respects (after "Their code: they respect").
    this.Text("CyberbaneCorpo-Faction-NounCorporation", "corporation");
    this.Text("CyberbaneCorpo-Faction-CardCorporation", "Corporation");
    this.Text("CyberbaneCorpo-Respect-Biotechnica", "a contract delivered on time, and discretion");
    this.Text("CyberbaneCorpo-Respect-Petrochem", "results, and a competitor's losses");
    // A corporation's first text to V, after "Client Relations:".
    this.Text("CyberbaneCorpo-Opening-Arasaka", "This line has been opened for your account. Arasaka keeps a file on every party whose activity touches its interests. Yours is now among them.");
    this.Text("CyberbaneCorpo-Opening-Militech", "Militech Partner Support has opened an account in your name. We work with contractors of every kind. Keep this line.");
    this.Text("CyberbaneCorpo-Opening-KangTao", "An account has been created for you. Kang Tao's systems will contact you whenever your account requires attention.");
    this.Text("CyberbaneCorpo-Opening-Biotechnica", "We've opened a file for you. Biotechnica feeds this city, and we like to know who we're dealing with.");
    this.Text("CyberbaneCorpo-Opening-Petrochem", "Your name came up, so we opened an account. Petrochem is always looking for capable partners.");
    // The departments, which sign every text.
    this.Text("CyberbaneCorpo-Desk-ClientRelations", "Client Relations");
    this.Text("CyberbaneCorpo-Desk-Legal", "Legal");
    this.Text("CyberbaneCorpo-Desk-AssetRecovery", "Asset Recovery");
    this.Text("CyberbaneCorpo-Desk-SpecialProjects", "Special Projects");
    this.Text("CyberbaneCorpo-Desk-Accounting", "Accounting");
    this.Text("CyberbaneCorpo-Desk-RiskAssessment", "Risk Assessment");
    // {0} the desk, {1} what it says
    this.Text("CyberbaneCorpo-Desk-Signed", "{0}: {1}");
    // Cyberbane's districts, as a file names them.
    this.Text("CyberbaneCorpo-District-Watson", "Watson");
    this.Text("CyberbaneCorpo-District-Westbrook", "Westbrook");
    this.Text("CyberbaneCorpo-District-CityCenter", "City Center");
    this.Text("CyberbaneCorpo-District-Heywood", "Heywood");
    this.Text("CyberbaneCorpo-District-SantoDomingo", "Santo Domingo");
    this.Text("CyberbaneCorpo-District-Pacifica", "Pacifica");
    this.Text("CyberbaneCorpo-District-Dogtown", "Dogtown");
    this.Text("CyberbaneCorpo-District-Badlands", "the Badlands");
    this.Text("CyberbaneCorpo-District-Unknown", "not recorded");
    // Cyberbane's postures, as the Hub shows them.
    this.Text("CyberbaneCorpo-Posture-Allied", "Allied");
    this.Text("CyberbaneCorpo-Posture-Friendly", "Friendly");
    this.Text("CyberbaneCorpo-Posture-Neutral", "Neutral");
    this.Text("CyberbaneCorpo-Posture-Hostile", "Hostile");
    this.Text("CyberbaneCorpo-Posture-Vendetta", "Vendetta");
  }

  private func DefineLedger() -> Void {
    this.Text("CyberbaneCorpo-Tier-Nobody", "Nobody");
    this.Text("CyberbaneCorpo-Tier-Noticed", "Noticed");
    this.Text("CyberbaneCorpo-Tier-Flagged", "Flagged");
    this.Text("CyberbaneCorpo-Tier-Liability", "Liability");
    this.Text("CyberbaneCorpo-Tier-Termination", "Termination");
    this.Text("CyberbaneCorpo-Tier-Black", "Black budget");
    // What the desk that now has V's file says. {0} the corporation
    this.Text("CyberbaneCorpo-Tier-Line1", "Our records show a pattern of losses connected to your account. We trust this is coincidental.");
    this.Text("CyberbaneCorpo-Tier-Line2", "Your account with {0} has been referred to Legal. A review of what your activity has cost us is under way. This message is a courtesy.");
    this.Text("CyberbaneCorpo-Tier-Line3", "Your file has been passed to Asset Recovery. Cooperation will be noted.");
    this.Text("CyberbaneCorpo-Tier-Line4", "Your file is now held by Special Projects. Your relationship with {0} is under review.");
    this.Text("CyberbaneCorpo-Tier-Line5", "Authorised. Your file has been moved to a budget line that does not appear in our reports.");
    // The same, for a file opened by V's past rather than anything V has done to them. {0} the corporation
    this.Text("CyberbaneCorpo-Tier-LineFile", "Your file with {0} remains open. We trust you will give us no reason to review it.");
    this.Text("CyberbaneCorpo-Tier-Clear", "Your account is in good standing. We look forward to working with you.");
    // {0} the tier
    this.Text("CyberbaneCorpo-Tier-Lowered", "Your file has been reviewed. Its status is now {0}.");
    // The partner code. {0} the corporation
    this.Text("CyberbaneCorpo-Code-Issued", "As a valued partner of {0}, you have been issued a partner code. Our full range of services is now available to you on this line.");
    this.Text("CyberbaneCorpo-Code-Rotated", "Your partner code has been rotated for security reasons. Services on this line are limited until further notice.");
    // An incident in the corporation's own words, on its card in Your File. {0} how many, {1} where
    this.Text("CyberbaneCorpo-File-StaffLost", "Personnel lost: {0}. Location: {1}.");
    this.Text("CyberbaneCorpo-File-CourierLost", "Courier intercepted, data compromised. Location: {1}.");
    this.Text("CyberbaneCorpo-File-SiteDispute", "Interference in a site dispute on a competitor's behalf. Location: {1}.");
    this.Text("CyberbaneCorpo-File-Settled", "Account settled. Payment received.");
    this.Text("CyberbaneCorpo-File-WorkDone", "Contract completed on our behalf. Location: {1}.");
    this.Text("CyberbaneCorpo-File-FormerStaff", "Former employee. Separation on file.");
    this.Text("CyberbaneCorpo-File-Nomad", "Nomad. Armed. Monitor.");
    this.Text("CyberbaneCorpo-File-CodeIssued", "Partner code issued.");
    this.Text("CyberbaneCorpo-File-CodeRotated", "Partner code rotated.");
    this.Text("CyberbaneCorpo-File-Unknown", "Entry unreadable.");
  }

  private func DefineDesks() -> Void {
    // V's answers in a corporation's thread.
    this.Text("CyberbaneCorpo-Menu-Settle", "Settle the account");
    this.Text("CyberbaneCorpo-Menu-Work", "Request work");
    this.Text("CyberbaneCorpo-Menu-Brief", "Ask about threats");
    this.Text("CyberbaneCorpo-Menu-Else", "Something else");
    this.Text("CyberbaneCorpo-Desk-Hold", "Your call is important to us. Please stay on the line, and a representative will be with you shortly.");
    // Settling. {0} eddies, {1} the tier the file now reads, {2} the corporation
    this.Text("CyberbaneCorpo-Settle-Done", "Payment of {0} eddies received. Your file now reads {1}. Thank you for choosing {2}.");
    this.Text("CyberbaneCorpo-Settle-Refunded", "Your payment has been returned. There is nothing on your account to settle.");
    this.Text("CyberbaneCorpo-Settle-AlreadyDone", "Your account was settled before this payment arrived. It has been returned.");
    this.Text("CyberbaneCorpo-Brief-Refunded", "You already hold our latest briefing. Your payment has been returned.");
    // {0} eddies
    this.Text("CyberbaneCorpo-Settle-Short", "The payment of {0} eddies could not be completed. Your balance is insufficient.");
    // Work on request.
    this.Text("CyberbaneCorpo-Work-NotForYou", "No work is available for your account while its status stands as it does.");
    this.Text("CyberbaneCorpo-Work-Tomorrow", "Your next opening for work with us is tomorrow.");
    this.Text("CyberbaneCorpo-Work-Busy", "Our records show you already have an open contract. Please complete it first.");
    this.Text("CyberbaneCorpo-Work-None", "No work is available at this time.");
    // A risk briefing.
    this.Text("CyberbaneCorpo-Brief-Ask", "A briefing on your current exposure is available for a fee.");
    this.Text("CyberbaneCorpo-Brief-Pay", "Send the briefing");
    this.Text("CyberbaneCorpo-Brief-No", "Never mind");
    // {0} a faction, out for V's blood
    this.Text("CyberbaneCorpo-Brief-Vendetta", "{0} (out for blood)");
    // {0} the factions hostile to V
    this.Text("CyberbaneCorpo-Brief-Hostile", "Hostile to you: {0}.");
    this.Text("CyberbaneCorpo-Brief-NoHostile", "Nobody we track is hostile to you.");
    // {0} the Rivals, each one "name, rank, faction"
    this.Text("CyberbaneCorpo-Brief-Rivals", "Rivals of yours still breathing: {0}.");
    // {0} the Rival's name, {1} their rank, {2} their faction
    this.Text("CyberbaneCorpo-Brief-Rival", "{0}, rank {1}, {2}");
    this.Text("CyberbaneCorpo-Brief-NoRivals", "No Rival of yours is still breathing that we know of.");
    // {0} the corporation, {1} its tier
    this.Text("CyberbaneCorpo-Brief-File", "{0}, {1}");
    // {0} the other corporations' files
    this.Text("CyberbaneCorpo-Brief-Files", "Our competitors' files on you: {0}.");
    this.Text("CyberbaneCorpo-Brief-NoFiles", "None of our competitors has a file on you.");
    // {0} who has a price on V, {1} eddies
    this.Text("CyberbaneCorpo-Brief-Bounty", "A price of {1} eddies is on your head, put up by {0}.");
    this.Text("CyberbaneCorpo-Brief-NoBounty", "Nobody has a price on your head.");
  }

  private func DefineCity() -> Void {
    // Map pins and event captions.
    this.Text("CyberbaneCorpo-Pin-Courier", "Courier");
    this.Text("CyberbaneCorpo-Event-Takeover", "Hostile takeover");
    // Data Courier. {0} the courier's corporation, {1} where it leaves from, {2} when, {3} where it is going, {4} eddies
    this.Text("CyberbaneCorpo-Offer-Courier", "A {0} courier leaves {1} at {2} for {3}, carrying data we would like to see go missing. Be at {1} when it leaves and stop it before it gets there. {4} eddies on completion.");
    this.Text("CyberbaneCorpo-Answer-Take", "I'll take it.");
    this.Text("CyberbaneCorpo-Answer-Pass", "Not this one.");
    this.Text("CyberbaneCorpo-Courier-Confirmed", "Confirmed. Where the courier leaves from is on your map.");
    this.Text("CyberbaneCorpo-Courier-Cancelled", "The courier's run has been cancelled. The contract is void.");
    this.Text("CyberbaneCorpo-Offer-TooLate", "Our offer lapsed before your answer arrived. It leaves too soon for you to reach it now. We will be in touch.");
    // {0} eddies, {1} the corporation
    this.Text("CyberbaneCorpo-Courier-Kept", "Contract complete. {0} eddies released. Thank you for choosing {1}.");
    this.Text("CyberbaneCorpo-Courier-Failed", "The courier got through. The contract is closed.");
    this.Text("CyberbaneCorpo-Courier-Lapsed", "The courier arrived on schedule. The contract has lapsed.");
    // Hostile Takeover. {0} the corporation holding the site, {1} the place, {2} when, {3} the corporation coming for it
    this.Text("CyberbaneCorpo-Offer-Takeover", "{0} security will hold a site near {1} from {2}. {3} wants it, and is sending people. Our security will stand with you if you come. Your assistance would be noted.");
    // {0} the corporation that came for the site
    this.Text("CyberbaneCorpo-Takeover-Kept", "The site is secured and {0} has withdrawn. Your assistance has been noted.");
    this.Text("CyberbaneCorpo-Takeover-Finished", "Our people at the site were lost, and you finished what they started. {0} has withdrawn. This has been noted.");
    this.Text("CyberbaneCorpo-Takeover-Failed", "The site has been lost to {0}.");
    this.Text("CyberbaneCorpo-Takeover-HeldWithout", "Our security held the site against {0}.");
    this.Text("CyberbaneCorpo-Takeover-LostWithout", "The site was lost to {0}.");
  }

  private func DefineHub() -> Void {
    this.Text("CyberbaneCorpo-Hub-RowTitle", "The Corporations");
    this.Text("CyberbaneCorpo-Hub-FileTitle", "Your File");
    // {0} the corporation with the worst file, {1} its tier
    this.Text("CyberbaneCorpo-Hub-RowSubtitle", "Worst file: {0}, {1}");
    this.Text("CyberbaneCorpo-Hub-RowQuiet", "No corporation has a file on you");
    // {0} the corporation, {1} its tier, {2} the desk, {3} its posture towards V
    this.Text("CyberbaneCorpo-Hub-CorpLine", "{0}: {1}, handled by {2}. Standing: {3}.");
    this.Text("CyberbaneCorpo-Hub-CodeHeld", "You hold their partner code.");
    // {0} the corporation
    this.Text("CyberbaneCorpo-Hub-CorpOff", "{0}: switched off.");
    // {0} the corporation that offered it, {1} the courier's, {2} when it leaves
    this.Text("CyberbaneCorpo-Hub-JobCourier", "Open contract: stop a {1} courier for {0}. It leaves at {2}.");
    // {0} the corporation holding the site, {1} the one coming for it, {2} when
    this.Text("CyberbaneCorpo-Hub-JobTakeover", "Hostile takeover: {0} holds a site against {1} from {2}.");
    this.Text("CyberbaneCorpo-Hub-JobAsked", "Waiting for your answer.");
    // After a courier's or freight's line once its hour has passed, until Cyberbane has its cars. {0} a time of day
    this.Text("CyberbaneCorpo-Hub-JobDue", "It waits at its start for you until {0}.");
    // {0} couriers stopped, {1} sites held
    this.Text("CyberbaneCorpo-Hub-DoneLine", "Done for them so far: {0} couriers stopped, {1} sites held.");
    // {0} the site's address
    this.Text("CyberbaneCorpo-Hub-OnPartnerNet", "Your files, every desk's services, careers and investor relations are on Partner Net, from any computer: {0}.");
    this.Text("CyberbaneCorpo-Hub-HowItWorks", "A file grows with what you cost a corporation and fades while you stay out of its way. Settling the account pays it down a tier.");
    // The buttons on a corporation's card. {0} eddies
    this.Text("CyberbaneCorpo-Hub-ActSettle", "Settle the account ({0} eddies)");
    this.Text("CyberbaneCorpo-Hub-ActWork", "Request work");
    this.Text("CyberbaneCorpo-Hub-ActBrief", "Risk briefing ({0} eddies)");
    // A corporation's card in Your File.
    this.Text("CyberbaneCorpo-File-OffSubtitle", "Switched off");
    this.Text("CyberbaneCorpo-File-OffSmall", "Switched off on Corpo's settings page.");
    this.Text("CyberbaneCorpo-File-OffFaction", "Switched off under Cyberbane's Factions.");
    // {0} the tier, {1} the desk
    this.Text("CyberbaneCorpo-File-Subtitle", "{0}, handled by {1}");
    this.Text("CyberbaneCorpo-File-NoFile", "No file on you yet");
    // {0} the tier, {1} the desk
    this.Text("CyberbaneCorpo-File-Status", "Status: {0}. Your file is with {1}.");
    // {0} the posture
    this.Text("CyberbaneCorpo-File-Posture", "Standing: {0}.");
    // {0} their people V has killed, {1} accounts settled
    this.Text("CyberbaneCorpo-File-Costs", "Personnel lost to you: {0}. Accounts settled: {1}.");
    // {0} eddies, {1} the tier it would come down to
    this.Text("CyberbaneCorpo-File-SettleCost", "Settling the account costs {0} eddies and brings your file down to {1}. It also eases their hostility, never past neutral.");
    this.Text("CyberbaneCorpo-File-SettleRefused", "Arasaka does not settle a file this far along.");
    this.Text("CyberbaneCorpo-File-NothingToSettle", "Nothing on your account to settle.");
    this.Text("CyberbaneCorpo-File-CodeHeld", "Partner code: held. Work on request and risk briefings are open to you.");
    this.Text("CyberbaneCorpo-File-CodeNone", "Partner code: not held. They issue one to partners they count as Friendly.");
    // {0} what the briefing said
    this.Text("CyberbaneCorpo-File-Briefing", "Last risk briefing: {0}");
    this.Text("CyberbaneCorpo-File-Fades", "Your file fades by itself while you stay out of their way.");
    this.Text("CyberbaneCorpo-File-OnFile", "On file:");
    this.Text("CyberbaneCorpo-File-Empty", "Nothing on file yet.");
  }

  // Lines in Cyberbane's History, one per corporation, since a History line is shown as it is written.
  private func DefineHistory() -> Void {
    this.Text("CyberbaneCorpo-History-Rose-Arasaka", "Arasaka moved your file up to a new desk.");
    this.Text("CyberbaneCorpo-History-Rose-Militech", "Militech moved your file up to a new desk.");
    this.Text("CyberbaneCorpo-History-Rose-KangTao", "Kang Tao moved your file up to a new desk.");
    this.Text("CyberbaneCorpo-History-Rose-Biotechnica", "Biotechnica moved your file up to a new desk.");
    this.Text("CyberbaneCorpo-History-Rose-Petrochem", "Petrochem moved your file up to a new desk.");
    this.Text("CyberbaneCorpo-History-Fell-Arasaka", "Arasaka's file on you has gone quieter.");
    this.Text("CyberbaneCorpo-History-Fell-Militech", "Militech's file on you has gone quieter.");
    this.Text("CyberbaneCorpo-History-Fell-KangTao", "Kang Tao's file on you has gone quieter.");
    this.Text("CyberbaneCorpo-History-Fell-Biotechnica", "Biotechnica's file on you has gone quieter.");
    this.Text("CyberbaneCorpo-History-Fell-Petrochem", "Petrochem's file on you has gone quieter.");
    this.Text("CyberbaneCorpo-History-Convoy-Arasaka", "Arasaka wrote down the convoy you broke in the Badlands.");
    this.Text("CyberbaneCorpo-History-Convoy-Militech", "Militech wrote down the convoy you broke in the Badlands.");
    this.Text("CyberbaneCorpo-History-Convoy-KangTao", "Kang Tao wrote down the convoy you broke in the Badlands.");
    this.Text("CyberbaneCorpo-History-Convoy-Biotechnica", "Biotechnica wrote down the convoy you broke in the Badlands.");
    this.Text("CyberbaneCorpo-History-Convoy-Petrochem", "Petrochem wrote down the convoy you broke in the Badlands.");
    this.Text("CyberbaneCorpo-History-BoxLost-Arasaka", "A black box of Arasaka's went to somebody else, and they know it was you.");
    this.Text("CyberbaneCorpo-History-BoxLost-Militech", "A black box of Militech's went to somebody else, and they know it was you.");
    this.Text("CyberbaneCorpo-History-BoxLost-KangTao", "A black box of Kang Tao's went to somebody else, and they know it was you.");
    this.Text("CyberbaneCorpo-History-BoxLost-Biotechnica", "A black box of Biotechnica's went to somebody else, and they know it was you.");
    this.Text("CyberbaneCorpo-History-BoxLost-Petrochem", "A black box of Petrochem's went to somebody else, and they know it was you.");
    this.Text("CyberbaneCorpo-History-BoxBack-Arasaka", "You sent Arasaka its black box back.");
    this.Text("CyberbaneCorpo-History-BoxBack-Militech", "You sent Militech its black box back.");
    this.Text("CyberbaneCorpo-History-BoxBack-KangTao", "You sent Kang Tao its black box back.");
    this.Text("CyberbaneCorpo-History-BoxBack-Biotechnica", "You sent Biotechnica its black box back.");
    this.Text("CyberbaneCorpo-History-BoxBack-Petrochem", "You sent Petrochem its black box back.");
    this.Text("CyberbaneCorpo-History-Border-Arasaka", "Arasaka noted a border run that got past them.");
    this.Text("CyberbaneCorpo-History-Border-Militech", "Militech noted a border run that got past them.");
    this.Text("CyberbaneCorpo-History-Border-KangTao", "Kang Tao noted a border run that got past them.");
    this.Text("CyberbaneCorpo-History-Border-Biotechnica", "Biotechnica noted a border run that got past them.");
    this.Text("CyberbaneCorpo-History-Border-Petrochem", "Petrochem noted a border run that got past them.");
    this.Text("CyberbaneCorpo-History-Fields-Arasaka", "Arasaka counted the field crew you broke up against you.");
    this.Text("CyberbaneCorpo-History-Fields-Militech", "Militech counted the field crew you broke up against you.");
    this.Text("CyberbaneCorpo-History-Fields-KangTao", "Kang Tao counted the field crew you broke up against you.");
    this.Text("CyberbaneCorpo-History-Fields-Biotechnica", "Biotechnica counted the field crew you broke up against you.");
    this.Text("CyberbaneCorpo-History-Fields-Petrochem", "Petrochem counted the field crew you broke up against you.");
    this.Text("CyberbaneCorpo-History-Code-Arasaka", "Arasaka issued you a partner code.");
    this.Text("CyberbaneCorpo-History-Code-Militech", "Militech issued you a partner code.");
    this.Text("CyberbaneCorpo-History-Code-KangTao", "Kang Tao issued you a partner code.");
    this.Text("CyberbaneCorpo-History-Code-Biotechnica", "Biotechnica issued you a partner code.");
    this.Text("CyberbaneCorpo-History-Code-Petrochem", "Petrochem issued you a partner code.");
    this.Text("CyberbaneCorpo-History-Rotated-Arasaka", "Arasaka rotated your partner code.");
    this.Text("CyberbaneCorpo-History-Rotated-Militech", "Militech rotated your partner code.");
    this.Text("CyberbaneCorpo-History-Rotated-KangTao", "Kang Tao rotated your partner code.");
    this.Text("CyberbaneCorpo-History-Rotated-Biotechnica", "Biotechnica rotated your partner code.");
    this.Text("CyberbaneCorpo-History-Rotated-Petrochem", "Petrochem rotated your partner code.");
    this.Text("CyberbaneCorpo-History-Settled-Arasaka", "You settled your account with Arasaka.");
    this.Text("CyberbaneCorpo-History-Settled-Militech", "You settled your account with Militech.");
    this.Text("CyberbaneCorpo-History-Settled-KangTao", "You settled your account with Kang Tao.");
    this.Text("CyberbaneCorpo-History-Settled-Biotechnica", "You settled your account with Biotechnica.");
    this.Text("CyberbaneCorpo-History-Settled-Petrochem", "You settled your account with Petrochem.");
    this.Text("CyberbaneCorpo-History-WorkDone-Arasaka", "Arasaka noted a job you did for it.");
    this.Text("CyberbaneCorpo-History-WorkDone-Militech", "Militech noted a job you did for it.");
    this.Text("CyberbaneCorpo-History-WorkDone-KangTao", "Kang Tao noted a job you did for it.");
    this.Text("CyberbaneCorpo-History-WorkDone-Biotechnica", "Biotechnica noted a job you did for it.");
    this.Text("CyberbaneCorpo-History-WorkDone-Petrochem", "Petrochem noted a job you did for it.");
    this.Text("CyberbaneCorpo-History-Site-Arasaka", "Arasaka noted you finished off a hostile takeover its people lost.");
    this.Text("CyberbaneCorpo-History-Site-Militech", "Militech noted you finished off a hostile takeover its people lost.");
    this.Text("CyberbaneCorpo-History-Site-KangTao", "Kang Tao noted you finished off a hostile takeover its people lost.");
    this.Text("CyberbaneCorpo-History-Site-Biotechnica", "Biotechnica noted you finished off a hostile takeover its people lost.");
    this.Text("CyberbaneCorpo-History-Site-Petrochem", "Petrochem noted you finished off a hostile takeover its people lost.");
  }

  // The corporations' own response (API level 3).
  private func DefineResponse() -> Void {
    this.Text("CyberbaneCorpo-Desk-InvestorRelations", "Investor Relations");
    this.Text("CyberbaneCorpo-Desk-HumanResources", "Human Resources");
    this.Text("CyberbaneCorpo-Desk-Executive", "Office of the Executive");
    // Legal's price on V. {0} the corporation, {1} eddies
    this.Text("CyberbaneCorpo-Legal-Posted", "A contract of {1} eddies has been tendered for the resolution of your account with {0}. This message is a courtesy.");
    this.Text("CyberbaneCorpo-Legal-Withdrawn", "The contract on your account has been withdrawn.");
    // A team sent after V. {0} the corporation
    this.Text("CyberbaneCorpo-Team-Recovery", "A {0} recovery team has been assigned to your account. Do not resist. Cooperation will be noted.");
    this.Text("CyberbaneCorpo-Team-Special", "Your relationship with {0} has been concluded.");
    this.Text("CyberbaneCorpo-Team-Black", "Authorised. {0} has released the budget for your account.");
    this.Text("CyberbaneCorpo-Team-Exit", "Your exit interview with {0} has been scheduled. An interviewer will come to you.");
    this.Text("CyberbaneCorpo-Team-Beaten", "Recovery team lost contact. Your account remains open.");
    this.Text("CyberbaneCorpo-Team-BeatenSpecial", "Operation closed. Losses have been entered against your file.");
    this.Text("CyberbaneCorpo-Team-Lost", "The team assigned to your account has lost your trail. It has been recalled.");
    // What the desk says at Termination and Black budget when nobody of the corporation's own can come. {0} the corporation
    this.Text("CyberbaneCorpo-Tier-Line4Quiet", "Your file is now held by Special Projects. Your relationship with {0} is under review.");
    this.Text("CyberbaneCorpo-Tier-Line5Quiet", "Authorised. Your file has been moved to a budget line that does not appear in {0}'s reports.");
    // The Insurance Policy.
    this.Text("CyberbaneCorpo-Insurance-Sent", "Your Insurance Policy is active. An officer is on the way to you. Please do not engage without them.");
    this.Text("CyberbaneCorpo-Insurance-Owner", "Company security is on the way to you. The board looks after its own.");
    // {0} eddies
    this.Text("CyberbaneCorpo-Insurance-Lost", "Your Insurance Policy officer was lost in the line of duty. {0} eddies will be taken from your pay.");
    // Lines in Cyberbane's History; {0} is the corporation (Cyberbane 2.8.1 fills it).
    this.Text("CyberbaneCorpo-History-Team", "{0} sent its own people after you.");
    this.Text("CyberbaneCorpo-History-Bounty", "{0} put a price on your head.");
    // Why a faction treats V differently for a while, as Cyberbane lists a posture layer.
    this.Text("CyberbaneCorpo-Layer-Board", "A seat on the board.");
    this.Text("CyberbaneCorpo-Layer-Staff", "On the payroll.");
    this.Text("CyberbaneCorpo-Layer-Intern", "Working for a corporation.");
  }

  // The programs (API level 3).
  private func DefinePrograms() -> Void {
    // {0} the corporation, {1} eddies
    this.Text("CyberbaneCorpo-Program-OfferInternship", "Congratulations! You have been selected for the {0} Temporary Internship Program. Seven days. Competitive compensation: {1} eddies on completion. While you are with us, harming {0} staff is a breach of contract.");
    this.Text("CyberbaneCorpo-Program-OfferAgain", "Thank you for completing your internship with {0}. We would like to extend it: seven more days, {1} eddies on completion.");
    this.Text("CyberbaneCorpo-Program-OfferRetainer", "{0} would like to keep you on retainer for a week: {1} eddies up front. We may contact you with work that needs an answer within the hour.");
    this.Text("CyberbaneCorpo-Program-TakeInternship", "Accept the internship");
    this.Text("CyberbaneCorpo-Program-TakeRetainer", "Accept the retainer");
    this.Text("CyberbaneCorpo-Program-Decline", "Decline");
    this.Text("CyberbaneCorpo-Program-Declined", "Understood. We will keep your details on file.");
    // {0} the corporation
    this.Text("CyberbaneCorpo-Program-InternshipRules", "Welcome to {0}. For the next seven days you represent the company. Requests will come through this line. Your Insurance Policy covers you if anyone comes for you. Do not harm company staff.");
    this.Text("CyberbaneCorpo-Program-Request", "A request from your department has been sent to you.");
    this.Text("CyberbaneCorpo-Program-Breached", "Your contract has been terminated for cause. Your file has been passed to Special Projects.");
    this.Text("CyberbaneCorpo-Program-Resigned", "Your resignation has been accepted. Please make yourself available for your exit interview.");
    // {0} eddies, {1} the corporation
    this.Text("CyberbaneCorpo-Program-InternshipPaid", "Internship complete. {0} eddies released, and a token of appreciation from our armoury has been left with you. Thank you for choosing {1}.");
    this.Text("CyberbaneCorpo-Program-RetainerPaid", "Retainer of {0} eddies released. Thank you for choosing {1}.");
    this.Text("CyberbaneCorpo-Program-RetainerBroken", "You have not answered our calls. Your retainer has been cancelled and the matter noted on your file.");
    this.Text("CyberbaneCorpo-Program-RetainerDone", "Your retainer week is over. We will be in touch.");
    this.Text("CyberbaneCorpo-History-InternshipOn", "You started an internship with {0}.");
    this.Text("CyberbaneCorpo-History-RetainerOn", "{0} took you on retainer.");
    this.Text("CyberbaneCorpo-History-Internship", "You finished an internship with {0}.");
    this.Text("CyberbaneCorpo-History-Breach", "You breached your contract with {0}.");
  }

  // Whistleblowers, black sites and executive meetings.
  private func DefineDeals() -> Void {
    this.Text("CyberbaneCorpo-Event-Whistle", "Whistleblower");
    this.Text("CyberbaneCorpo-Event-Meeting", "Executive meeting");
    this.Text("CyberbaneCorpo-Event-BlackSite", "Black site");
    // {0} the corporation holding the site, {1} the place, {2} when, {3} the corporation coming for it
    this.Text("CyberbaneCorpo-Offer-TakeoverChoose", "{0} security will hold a site near {1} from {2}. {3} wants it, and is sending people. Stand with whoever you like; we would rather it were us.");
    // {0} the corporation that came for the site
    this.Text("CyberbaneCorpo-Takeover-Turned", "You stood with {0} at our site. It has been noted on your file.");
    // {0} the corporation whose site it was
    this.Text("CyberbaneCorpo-Takeover-TurnedKept", "{0}'s people are off the site, with your help. We will remember it.");
    // {0} the corporation the files belong to, {1} the place, {2} when
    this.Text("CyberbaneCorpo-Offer-Whistle", "One of {0}'s security officers is walking out tonight with internal files, near {1} from {2}. Hired guns with them. Bring us the files. What happens to the officer is your business.");
    this.Text("CyberbaneCorpo-Whistle-Taken", "You have the files. We are ready to make an offer.");
    this.Text("CyberbaneCorpo-Whistle-TakenSpared", "You have the files, and you let the officer walk. They will need a way out of the city now. We are ready to make an offer.");
    this.Text("CyberbaneCorpo-Whistle-Lost", "The officer got away with the files. Somebody else will be buying them.");
    this.Text("CyberbaneCorpo-Whistle-Lapsed", "The handoff happened without you. The files are gone.");
    this.Text("CyberbaneCorpo-Files-Sell", "Sell them the files");
    this.Text("CyberbaneCorpo-Files-Return", "Give the files back");
    this.Text("CyberbaneCorpo-Files-NotYet", "Not yet");
    // {0} eddies, {1} the corporation the files belong to
    this.Text("CyberbaneCorpo-Files-BuyerAsks", "We will pay {0} eddies for {1}'s files.");
    // {0} eddies
    this.Text("CyberbaneCorpo-Files-OwnerAsks", "Property of ours has come into your hands. Return it, and we will pay {0} eddies and forget your part in this.");
    // {0} eddies, {1} the corporation
    this.Text("CyberbaneCorpo-Files-Sold", "Files received. {0} eddies released. Thank you for choosing {1}.");
    this.Text("CyberbaneCorpo-Files-Returned", "Our property has been returned. {0} eddies released, and the matter is closed. Thank you for choosing {1}.");
    // {0} the corporation that owns the site, {1} the place, {2} when
    this.Text("CyberbaneCorpo-Offer-BlackSite", "{0} is keeping a site off its books near {1}, guarded by its Special Projects people from {2}. There is a prototype inside. Take it, and {0} has one less thing to send after you.");
    // {0} the corporation that owned the site
    this.Text("CyberbaneCorpo-BlackSite-Cleared", "{0}'s site is gone and the prototype is yours. We are grateful.");
    this.Text("CyberbaneCorpo-BlackSite-Failed", "The site held. Get out while you can.");
    this.Text("CyberbaneCorpo-BlackSite-Lapsed", "The site has been moved. The chance has passed.");
    // {0} the corporation, {1} the place, {2} when
    this.Text("CyberbaneCorpo-Offer-Meeting", "An executive of {0} would like a word with you in person. {1}, out in the Badlands, from {2}. Come alone, or don't come.");
    // {0} the corporation, {1} eddies
    this.Text("CyberbaneCorpo-Meeting-Offer", "The {0} board is prepared to close your file: your account cleared, the contract on you withdrawn, and {1} eddies for your trouble. Or we can do this the other way.");
    this.Text("CyberbaneCorpo-Meeting-Accept", "Accept the settlement");
    this.Text("CyberbaneCorpo-Meeting-Refuse", "Refuse");
    // {0} eddies, {1} the corporation
    this.Text("CyberbaneCorpo-Meeting-Paid", "Settlement concluded. {0} eddies released, with something from our armoury. Thank you for choosing {1}.");
    this.Text("CyberbaneCorpo-Meeting-Survived", "Unfortunate.");
    this.Text("CyberbaneCorpo-Meeting-Lapsed", "The executive waited. The offer is withdrawn, for now.");
    this.Text("CyberbaneCorpo-History-MeetingAccepted", "You took {0}'s settlement and your file was closed.");
    this.Text("CyberbaneCorpo-History-MeetingRefused", "You refused {0}'s settlement.");
    // The Hub's lines for these. {0} who offered it, {1} whose it is, {2} when
    this.Text("CyberbaneCorpo-Hub-JobWhistle", "Whistleblower: {1}'s files, tipped by {0}, from {2}.");
    this.Text("CyberbaneCorpo-Hub-JobMeeting", "Executive meeting: {0}'s executive waits in the Badlands from {2}.");
    this.Text("CyberbaneCorpo-Hub-JobFreight", "City freight: stop a {1} van for {0}. It leaves at {2}.");
    this.Text("CyberbaneCorpo-Hub-JobAudit", "Audit: {0} sweeps your crew's corners from {2}.");
    this.Text("CyberbaneCorpo-Hub-JobBlackSite", "Black site: {1}'s, tipped by {0}, from {2}.");
    // {0} the corporation, {1} days left
    this.Text("CyberbaneCorpo-Hub-OnInternship", "Interning at {0}: {1} days to go.");
    this.Text("CyberbaneCorpo-Hub-OnRetainer", "On retainer with {0}: {1} days to go.");
    this.Text("CyberbaneCorpo-Hub-ActTakeInternship", "Accept the internship");
    this.Text("CyberbaneCorpo-Hub-ActTakeRetainer", "Accept the retainer");
    this.Text("CyberbaneCorpo-Hub-ActDecline", "Decline the offer");
    this.Text("CyberbaneCorpo-Hub-ActResign", "Resign");
    this.Text("CyberbaneCorpo-Hub-ActMeetAccept", "Accept the settlement");
    this.Text("CyberbaneCorpo-Hub-ActMeetRefuse", "Refuse the settlement");
    this.Text("CyberbaneCorpo-Hub-ActDirective", "Board directive: close my file");
    // {0} eddies
    this.Text("CyberbaneCorpo-Hub-ActReturnFiles", "Give their files back ({0} eddies)");
    this.Text("CyberbaneCorpo-Hub-ActSellFiles", "Sell them the files ({0} eddies)");
    // A corporation's card in Your File.
    // {0} shares, {1} the stake, {2} what that makes V
    this.Text("CyberbaneCorpo-File-Stake", "Your stake: {0} shares, {1}. You are {2}.");
    // Night City Exchange, where a holding counts by what it is worth: {0} shares, {1} eddies, {2} what that makes V.
    // HoldingAlso is the same under a Stake line, which already says what V is.
    this.Text("CyberbaneCorpo-File-Holding", "Your holding on Night City Exchange: {0} shares, worth {1} eddies. You are {2}.");
    this.Text("CyberbaneCorpo-File-HoldingAlso", "Your holding on Night City Exchange: {0} shares, worth {1} eddies.");
    this.Text("CyberbaneCorpo-File-BoardDue", "Board directive: available. The board can close your file this week.");
    this.Text("CyberbaneCorpo-File-BoardSpent", "Board directive: used this week.");
    this.Text("CyberbaneCorpo-File-OnInternship", "Program: you are interning here. Harming staff is a breach of contract.");
    this.Text("CyberbaneCorpo-File-OnRetainer", "Program: you are on retainer here. Answer their calls.");
    // {0} one of the Careers sentences below (CyberbaneCorpo-Careers-*, CyberbaneCorpo-Site-Careers*): why Human
    // Resources is or isn't writing to V
    this.Text("CyberbaneCorpo-File-Careers", "Careers: {0}");
    // {0} eddies
    this.Text("CyberbaneCorpo-File-Bounty", "Legal: a contract of {0} eddies on your head.");
    this.Text("CyberbaneCorpo-File-TeamOut", "A team of theirs is out after you.");
    this.Text("CyberbaneCorpo-File-YouHaveFiles", "You hold files of theirs.");
    // Incidents in the corporation's own words. {0} how many, {1} where
    this.Text("CyberbaneCorpo-File-Shareholder", "Shareholder of record.");
    this.Text("CyberbaneCorpo-File-RivalSeat", "Seat on a competitor's board.");
    this.Text("CyberbaneCorpo-File-WrittenOff", "File closed by direction of the board.");
    this.Text("CyberbaneCorpo-File-FilesLeaked", "Internal files leaked to a competitor. Location: {1}.");
    this.Text("CyberbaneCorpo-File-FilesReturned", "Stolen files returned.");
    this.Text("CyberbaneCorpo-File-TeamLost", "Response team lost. Location: {1}.");
    this.Text("CyberbaneCorpo-File-Breach", "Internship contract breached.");
    this.Text("CyberbaneCorpo-File-Served", "Internship completed.");
    this.Text("CyberbaneCorpo-File-MeetingAccepted", "Settlement accepted at an executive meeting.");
    this.Text("CyberbaneCorpo-File-MeetingRefused", "Settlement refused at an executive meeting.");
    this.Text("CyberbaneCorpo-File-BlackSite", "Black site compromised. Location: {1}.");
    // {0} how many, {1} where
    this.Text("CyberbaneCorpo-File-Contract", "A contract killing traced to you, {1}.");
    this.Text("CyberbaneCorpo-File-Squeeze", "Attempted to obtain company credentials from staff, {1}.");
    this.Text("CyberbaneCorpo-File-Checkpoint", "Passed a checkpoint without inspection, {1}.");
    this.Text("CyberbaneCorpo-File-RetainerBroken", "Retainer broken.");
  }

  // Stock in the corporations (NCSE).
  private func DefineShares() -> Void {
    this.Text("CyberbaneCorpo-Share-None", "not a shareholder");
    this.Text("CyberbaneCorpo-Share-Retail", "a retail holder");
    this.Text("CyberbaneCorpo-Share-Minor", "a minor shareholder");
    this.Text("CyberbaneCorpo-Share-Significant", "a significant shareholder");
    this.Text("CyberbaneCorpo-Share-Board", "a member of the board");
    this.Text("CyberbaneCorpo-Share-Control", "the controlling shareholder");
    // {0} the corporation
    this.Text("CyberbaneCorpo-Share-UpRetail", "Thank you for investing in {0}. Investor Relations will keep you informed.");
    this.Text("CyberbaneCorpo-Share-UpMinor", "As a shareholder of note, your account with {0} will be handled with the courtesy our shareholders expect.");
    this.Text("CyberbaneCorpo-Share-UpSignificant", "A significant holding in {0} brings a partner code and our attention. Legal has been informed that your account is not to be pursued.");
    this.Text("CyberbaneCorpo-Share-UpBoard", "Welcome to the board of {0}. Your seat carries the full cooperation of the company and its security. Your file will be handled inside the building from now on.");
    this.Text("CyberbaneCorpo-Share-UpControl", "The board recognises a controlling interest in {0}. Your file is closed. The company is at your disposal.");
    // {0} the corporation, {1} what V is now
    this.Text("CyberbaneCorpo-Share-Fell", "Investor Relations notes your reduced holding in {0}. You are now {1}.");
    this.Text("CyberbaneCorpo-Share-RivalNoted", "Our records note your new seat on {0}'s board. A file has been opened accordingly.");
    this.Text("CyberbaneCorpo-Share-Directive", "By direction of the {0} board, your file has been closed.");
    this.Text("CyberbaneCorpo-History-ShareUp-Arasaka", "You bought further into Arasaka.");
    this.Text("CyberbaneCorpo-History-ShareUp-Militech", "You bought further into Militech.");
    this.Text("CyberbaneCorpo-History-ShareUp-KangTao", "You bought further into Kang Tao.");
    this.Text("CyberbaneCorpo-History-ShareUp-Biotechnica", "You bought further into Biotechnica.");
    this.Text("CyberbaneCorpo-History-ShareUp-Petrochem", "You bought further into Petrochem.");
    this.Text("CyberbaneCorpo-History-ShareDown-Arasaka", "Your stake in Arasaka shrank.");
    this.Text("CyberbaneCorpo-History-ShareDown-Militech", "Your stake in Militech shrank.");
    this.Text("CyberbaneCorpo-History-ShareDown-KangTao", "Your stake in Kang Tao shrank.");
    this.Text("CyberbaneCorpo-History-ShareDown-Biotechnica", "Your stake in Biotechnica shrank.");
    this.Text("CyberbaneCorpo-History-ShareDown-Petrochem", "Your stake in Petrochem shrank.");
    this.Text("CyberbaneCorpo-History-Directive-Arasaka", "The Arasaka board closed your file.");
    this.Text("CyberbaneCorpo-History-Directive-Militech", "The Militech board closed your file.");
    this.Text("CyberbaneCorpo-History-Directive-KangTao", "The Kang Tao board closed your file.");
    this.Text("CyberbaneCorpo-History-Directive-Biotechnica", "The Biotechnica board closed your file.");
    this.Text("CyberbaneCorpo-History-Directive-Petrochem", "The Petrochem board closed your file.");
  }

  // Corpo's titles on Cyberbane's Titles page.
  private func DefineTitles() -> Void {
    this.Text("CyberbaneCorpo-Title-Rat", "Company Rat");
    this.Text("CyberbaneCorpo-Title-Rat-Effect", "You earn an extra 3% on every job, and vendors charge 2% less.");
    this.Text("CyberbaneCorpo-Title-Rat-How", "Finish an internship with a corporation.");
    this.Text("CyberbaneCorpo-Title-Board", "On the Board");
    this.Text("CyberbaneCorpo-Title-Board-Effect", "Vendors charge 5% less, and 5% more people recognise you.");
    this.Text("CyberbaneCorpo-Title-Board-How", "Hold a fifth of a corporation's stock, for a seat on its board.");
    this.Text("CyberbaneCorpo-Title-Owner", "The Owner");
    this.Text("CyberbaneCorpo-Title-Owner-Effect", "Vendors charge 8% less and tribute pays 25% more. 10% more people recognise you.");
    this.Text("CyberbaneCorpo-Title-Owner-How", "Hold a controlling stake in a corporation.");
    this.Text("CyberbaneCorpo-Title-NonGrata", "Persona Non Grata");
    this.Text("CyberbaneCorpo-Title-NonGrata-Effect", "Enemies are 15% more likely to break, and rewards for kills pay 10% more. Vendors charge 3% more.");
    this.Text("CyberbaneCorpo-Title-NonGrata-How", "Have a corporation's file on you reach Termination.");
    this.Text("CyberbaneCorpo-Title-Couriers", "Courier Hunter");
    this.Text("CyberbaneCorpo-Title-Couriers-Effect", "Crews, Rivals and apex squads leave 15% more loot, and hunters give up on you 10% sooner.");
    this.Text("CyberbaneCorpo-Title-Couriers-How", "Stop five corporate couriers.");
    this.Text("CyberbaneCorpo-Title-Whistle", "Friend of Whistleblowers");
    this.Text("CyberbaneCorpo-Title-Whistle-Effect", "Sparing people earns 40% more goodwill with their gang, and 5% fewer people recognise you.");
    this.Text("CyberbaneCorpo-Title-Whistle-How", "Let three whistleblowers walk away with their lives.");
    this.Text("CyberbaneCorpo-Title-BadBusiness", "Bad for Business");
    this.Text("CyberbaneCorpo-Title-Quiet", "The Quiet Professional");
    this.Text("CyberbaneCorpo-Title-Quiet-Effect", "Hunters find you 20% less easily, and you earn an extra 5% on every job.");
    this.Text("CyberbaneCorpo-Title-Quiet-How", "Finish ten contracts clean in a row.");
    this.Text("CyberbaneCorpo-Title-WetWork", "Wet Work");
    this.Text("CyberbaneCorpo-Title-WetWork-Effect", "Rewards for kills pay 15% more, and people read you as 10% more frightening.");
    this.Text("CyberbaneCorpo-Title-WetWork-How", "Finish ten contracts messy.");
    this.Text("CyberbaneCorpo-Title-CompanyMan", "Company Man");
    this.Text("CyberbaneCorpo-Title-CompanyMan-Effect", "You earn an extra 8% on every job, but kills earn you 5% less Renown.");
    this.Text("CyberbaneCorpo-Title-CompanyMan-How", "Take twenty contracts from one corporation.");
    this.Text("CyberbaneCorpo-Title-Freelance", "Freelance");
    this.Text("CyberbaneCorpo-Title-Freelance-Effect", "You earn an extra 5% on every job, and paying a gang off costs 15% less.");
    this.Text("CyberbaneCorpo-Title-Freelance-How", "Take contracts from Arasaka, Militech and Kang Tao.");
    this.Text("CyberbaneCorpo-Title-OtherAsset", "The Other Asset");
    this.Text("CyberbaneCorpo-Title-OtherAsset-Effect", "Enemies are 20% more likely to break, and hunters give up on you 15% sooner.");
    this.Text("CyberbaneCorpo-Title-OtherAsset-How", "Kill a rival corporation's Asset.");
    this.Text("CyberbaneCorpo-Title-BadBusiness-Effect", "Enemies are 15% more likely to break, and people read you as 10% more frightening.");
    this.Text("CyberbaneCorpo-Title-BadBusiness-How", "Refuse an executive's settlement, and live through what comes after.");
  }

  // Partner Net, the corporations' extranet on the browser (Site/; needs the Browser Extension Framework). Kept to the
  // voice of a corporate portal: it serves, it never threatens.
  private func DefineSite() -> Void {
    this.Text("CyberbaneCorpo-Site-Short", "Partner Net");
    this.Text("CyberbaneCorpo-Site-Brand", "PARTNER NET");
    this.Text("CyberbaneCorpo-Site-Tagline", "The extranet of Night City's corporations, for contractors, clients and shareholders.");
    this.Text("CyberbaneCorpo-Site-Footer", "Partner Net is operated jointly by its member corporations. Requests are answered by message.");
    this.Text("CyberbaneCorpo-Site-DownTitle", "SERVICE UNAVAILABLE");
    this.Text("CyberbaneCorpo-Site-Down", "Partner Net cannot be reached from this terminal right now. Please try again later.");
    this.Text("CyberbaneCorpo-Site-DirectoryTitle", "MEMBER CORPORATIONS");
    this.Text("CyberbaneCorpo-Site-ContractTitle", "OPEN CONTRACT");
    this.Text("CyberbaneCorpo-Site-NoContract", "No contract is open for you.");
    this.Text("CyberbaneCorpo-Site-OpenPortal", "OPEN PORTAL");
    this.Text("CyberbaneCorpo-Site-Back", "ALL MEMBERS");
    this.Text("CyberbaneCorpo-Site-TabFile", "Your File");
    this.Text("CyberbaneCorpo-Site-TabServices", "Services");
    this.Text("CyberbaneCorpo-Site-TabCareers", "Careers");
    this.Text("CyberbaneCorpo-Site-TabInvestors", "Investor Relations");
    this.Text("CyberbaneCorpo-Site-NoServices", "No service is open to you right now.");
    this.Text("CyberbaneCorpo-Site-Sent", "REQUEST SENT");
    this.Text("CyberbaneCorpo-Site-ServicesNote", "Requests go to the desk handling your file. Its answer will reach you by message.");
    this.Text("CyberbaneCorpo-Site-BriefTitle", "RISK BRIEFING");
    this.Text("CyberbaneCorpo-Site-NoBrief", "No briefing on file. Order one from the services on this page.");
    this.Text("CyberbaneCorpo-Site-CareersTitle", "HUMAN RESOURCES");
    this.Text("CyberbaneCorpo-Site-Trade", "TRADE ON NCSE");
    this.Text("CyberbaneCorpo-Site-TradeNcx", "TRADE ON NIGHT CITY EXCHANGE");
    this.Text("CyberbaneCorpo-Site-NoExchange", "No exchange on your NET lists our stock. (Holdings need NCSE, Night City Stock Exchange and Wire, or Night City Exchange.)");
    this.Text("CyberbaneCorpo-Site-LadderTitle", "SHAREHOLDER BENEFITS");
    // The directory's flags. {0} eddies
    this.Text("CyberbaneCorpo-Site-AlertBounty", "A price of {0} eddies on your head");
    this.Text("CyberbaneCorpo-Site-AlertTeam", "A team is out after you");
    this.Text("CyberbaneCorpo-Site-AlertMeeting", "An executive asks to meet");
    this.Text("CyberbaneCorpo-Site-AlertOffer", "An offer from Human Resources");
    this.Text("CyberbaneCorpo-Site-AlertRetainer", "You are on retainer here");
    this.Text("CyberbaneCorpo-Site-AlertInternship", "You are interning here");
    this.Text("CyberbaneCorpo-Site-AlertFiles", "You hold their files");
    this.Text("CyberbaneCorpo-Site-AlertDirective", "Board directive available");
    // Careers. {0} a corporation, a number of days, an amount or a count
    this.Text("CyberbaneCorpo-Site-CareersClosed", "Human Resources is not taking applications.");
    this.Text("CyberbaneCorpo-Site-CareersNone", "{0} does not place contractors through Partner Net.");
    this.Text("CyberbaneCorpo-Site-CareersOnInternship", "You are on our Temporary Internship Program: {0} days to go.");
    this.Text("CyberbaneCorpo-Site-CareersOnRetainer", "You are on retainer with us: {0} days to go.");
    this.Text("CyberbaneCorpo-Site-CareersDocked", "{0} eddies have been docked from your compensation so far.");
    this.Text("CyberbaneCorpo-Site-CareersMissed", "You have left one of our calls unanswered. A second ends the retainer, with a note on your file.");
    this.Text("CyberbaneCorpo-Site-CareersOffer", "An offer is waiting for your answer, under Services.");
    this.Text("CyberbaneCorpo-Site-CareersBarred", "Your application has been closed. Human Resources will not consider you again.");
    this.Text("CyberbaneCorpo-Site-CareersBoard", "Members of the board are not offered positions.");
    this.Text("CyberbaneCorpo-Site-CareersStaffNoOffers", "Employees are not offered contracts.");
    this.Text("CyberbaneCorpo-Site-CareersStaff", "Our records show you as an employee in good standing.");
    this.Text("CyberbaneCorpo-Site-CareersStaffProbation", "Our records show you as an employee on probation.");
    this.Text("CyberbaneCorpo-Site-CareersStaffPending", "Your application is with Human Resources.");
    this.Text("CyberbaneCorpo-Site-CareersStaffFired", "Our records show your employment was terminated.");
    this.Text("CyberbaneCorpo-Site-CareersNoRehire", "Our records show a previous employment. We do not rehire.");
    this.Text("CyberbaneCorpo-Site-CareersElsewhere", "Our records show you are working for {0}.");
    this.Text("CyberbaneCorpo-Site-CareersInternship", "Temporary Internship Program: seven days, {0} eddies on completion. Harming our staff while with us is a breach of contract.");
    this.Text("CyberbaneCorpo-Site-CareersRetainer", "Retainer: a week on call, {0} eddies up front. Two calls left unanswered end it.");
    this.Text("CyberbaneCorpo-Site-CareersServed", "Internships completed with any member: {0}.");
    // Why Human Resources is or isn't writing to V, one whole sentence each, in Human Resources' voice. Shown on Careers,
    // on the corporation's card in Your File, and after a guard's CyberbaneCorpo-Talk-WorkNo.
    this.Text("CyberbaneCorpo-Careers-OpenRetainer", "You meet our requirements for a retainer. Expect a message from Human Resources soon.");
    this.Text("CyberbaneCorpo-Careers-OpenInternship", "You meet our requirements for an internship. Expect a message from Human Resources soon.");
    this.Text("CyberbaneCorpo-Careers-Running", "You are already on one of our programs.");
    // {0} the corporation whose offer is waiting
    this.Text("CyberbaneCorpo-Careers-OfferElsewhere", "Our records show an open offer to you from {0}. We wait until you have answered it.");
    this.Text("CyberbaneCorpo-Careers-Unknown", "We do not keep files on unknowns. Make a name for yourself on the street first.");
    // {0} the Street Cred needed, {1} V's
    this.Text("CyberbaneCorpo-Careers-Cred", "We place contractors with Street Cred {0} or more. Yours is {1}.");
    // {0} how the corporation counts V: Hostile or Vendetta (CyberbaneCorpo-Posture-*)
    this.Text("CyberbaneCorpo-Careers-Standing", "We count you as {0}. We do not place contractors on those terms.");
    // {0} the tier of V's file with them (CyberbaneCorpo-Tier-*), {1} the worst tier still placed (Noticed)
    this.Text("CyberbaneCorpo-Careers-File", "Your file with us reads {0}. We only place contractors whose file is no worse than {1}.");
    // Partner Net's Careers lists every requirement, then whether V meets it: {0}, {1}, {2} or {3} at the end is
    // CyberbaneCorpo-Careers-Met or CyberbaneCorpo-Careers-NotYet.
    // {0} met or not yet
    this.Text("CyberbaneCorpo-Careers-GateKnown", "Known on the street: {0}");
    // {0} the Street Cred needed, {1} V's, {2} met or not yet
    this.Text("CyberbaneCorpo-Careers-GateCred", "Street Cred {0} or more (yours: {1}): {2}");
    // {0} how they count V (CyberbaneCorpo-Posture-*), {1} the tier of V's file (CyberbaneCorpo-Tier-*), {2} met or not yet
    this.Text("CyberbaneCorpo-Careers-GateRetainer", "Retainer: counted as Allied, with a file reading Nobody (now {0}, {1}): {2}");
    this.Text("CyberbaneCorpo-Careers-GateInternship", "Internship: counted as Neutral or better, with a file no worse than Noticed (now {0}, {1}): {2}");
    this.Text("CyberbaneCorpo-Careers-Met", "met");
    this.Text("CyberbaneCorpo-Careers-NotYet", "not yet");
    // Investor Relations. {0} a corporation; in Next, {0} a stake and {1} what it makes you
    this.Text("CyberbaneCorpo-Site-NoStake", "You hold no {0} stock.");
    this.Text("CyberbaneCorpo-Site-StakeReading", "Reading your holdings from the exchange...");
    this.Text("CyberbaneCorpo-Site-NextAny", "Any holding makes you a shareholder of record.");
    this.Text("CyberbaneCorpo-Site-Next", "At {0} you would be {1}.");
    // {0} eddies, {1} what a holding worth that much makes you
    this.Text("CyberbaneCorpo-Site-NextValue", "With {0} eddies of our stock on Night City Exchange you would be {1}.");
    // Under the benefits, with Night City Exchange installed: {0} to {3} eddies, the least for each rung from minor up
    this.Text("CyberbaneCorpo-Site-LadderNcx", "On Night City Exchange the rungs go by what your holding is worth: {0} eddies for minor, {1} significant, {2} a board seat, {3} control.");
    this.Text("CyberbaneCorpo-Site-Perk-Retail", "Any holding, shareholder of record: Investor Relations keeps you informed.");
    this.Text("CyberbaneCorpo-Site-Perk-Minor", "1%, minor shareholder: your file grows a tenth slower, and settling it costs a fifth less.");
    this.Text("CyberbaneCorpo-Site-Perk-Significant", "5%, significant shareholder: a partner code, no price on your head from Legal, and your file fades twice as fast.");
    this.Text("CyberbaneCorpo-Site-Perk-Board", "20%, a seat on the board: we send nobody after you and count you as one of ours, and once a week the board can close your file. Our competitors open one on you.");
    this.Text("CyberbaneCorpo-Site-Perk-Control", "50%, control: your file stays closed, and our security watches your back when anyone else comes for you.");
  }

  // The Asset (corpo.md 23): Bianca V's lines in her own voice, polished, dry and discreet; a client's in its own.
  private func DefineAsset() -> Void {
    this.Text("CyberbaneCorpo-Contract-Quiet", "Quiet One");
    this.Text("CyberbaneCorpo-Contract-Message", "Message");
    this.Text("CyberbaneCorpo-Contract-Accident", "Accident");
    this.Text("CyberbaneCorpo-Contract-Lift", "Lift");
    this.Text("CyberbaneCorpo-Contract-Sweep", "Sweep");
    this.Text("CyberbaneCorpo-Contract-Proxy", "Proxy");
    // Pitches. {0} the client, {1} the target's corporation, {2} the place, {3} and {4} the window, {5} eddies, {6} terms
    this.Text("CyberbaneCorpo-Contract-PitchQuiet", "{0} has a quiet one. One of {1}'s people walks out of a meeting near {2}, some time between {3} and {4}. Nobody sees it. {6} {5} eddies.");
    this.Text("CyberbaneCorpo-Contract-PitchMessage", "{0} wants a message sent. A {1} director, near {2}, between {3} and {4}, and they want it seen. {5} eddies. Loud is the point, for once.");
    this.Text("CyberbaneCorpo-Contract-PitchAccident", "{0} needs an accident. Someone who knows too much about {1}, near {2}, between {3} and {4}. Blunt, fists or a bang, and nobody watching. {5} eddies, and a little more if it reads right.");
    this.Text("CyberbaneCorpo-Contract-PitchLift", "{0} would like one of {1}'s researchers to change employers. Near {2}, between {3} and {4}. Put them down, not out, and bring them to the car. {5} eddies on delivery.");
    this.Text("CyberbaneCorpo-Contract-PitchSweep", "{0} wants a {1} post near {2} cleared, between {3} and {4}. Paid by the head: {5} eddies if nobody walks away.");
    this.Text("CyberbaneCorpo-Contract-PitchProxy", "{0} has someone on the street it would rather didn't exist. I can put it through the usual channels.");
    // {0} the client
    this.Text("CyberbaneCorpo-Contract-Ask", "{0} awaits your answer on the contract Bianca V described.");
    // {0} eddies
    this.Text("CyberbaneCorpo-Contract-TakeIntel", "Take it, with the intel package ({0} eddies)");
    this.Text("CyberbaneCorpo-Contract-Take", "Take it");
    this.Text("CyberbaneCorpo-Contract-Crew", "Give it to my crew");
    this.Text("CyberbaneCorpo-Contract-Pass", "Pass");
    this.Text("CyberbaneCorpo-Contract-Passed", "Noted. I'll tell them you're booked.");
    this.Text("CyberbaneCorpo-Contract-Withdrawn", "The client found someone else. It happens when you take your time.");
    this.Text("CyberbaneCorpo-Contract-CantPay", "That's {0} eddies you don't have. Come back when you do.");
    this.Text("CyberbaneCorpo-Contract-NoGuns", "No guns.");
    this.Text("CyberbaneCorpo-Contract-NoExplosives", "No explosives.");
    this.Text("CyberbaneCorpo-Contract-NoHacks", "No quickhacks.");
    this.Text("CyberbaneCorpo-Contract-AnyMethod", "Any way you like.");
    // {0} the hour; {0} and {1} the window
    this.Text("CyberbaneCorpo-Contract-OnIntel", "Contract's yours. The package says they arrive at {0}. It's pinned.");
    this.Text("CyberbaneCorpo-Contract-OnBlind", "Contract's yours. Some time between {0} and {1}. Lean on their people if you want the hour. It's pinned.");
    // V is at the contract's place before the target. {0} the hour they arrive.
    this.Text("CyberbaneCorpo-Contract-EarlyIntel", "You're early. The package says {0}. Nobody's there until then.");
    // Finishes Cyberbane's Skip Time note: "Your target arrives at 21:00. Press F7 to skip to it."
    this.Text("CyberbaneCorpo-Contract-SkipWhy", "Your target arrives");
    this.Text("CyberbaneCorpo-Contract-EarlyBlind", "You're early. Nobody's there yet. Stay close, they won't be long.");
    // The target is due, V is there, and the street is too busy or too open to bring them in.
    this.Text("CyberbaneCorpo-Contract-Stalled", "They're close, and something is keeping them off that street. Step back out of the way and give it a minute.");
    this.Text("CyberbaneCorpo-Contract-ProxyOn", "Done. The contract will reach you the usual way.");
    this.Text("CyberbaneCorpo-Contract-ProxyNone", "The usual channels are busy. Another time.");
    // Endings. {0} eddies paid, {1} the client
    this.Text("CyberbaneCorpo-Contract-PaidClean", "Clean. {1} sends {0} eddies, and its regards.");
    this.Text("CyberbaneCorpo-Contract-PaidMessy", "Done, not the way they asked. {1} pays {0}. Clean is the only result that pays in full.");
    this.Text("CyberbaneCorpo-Contract-Lapsed", "The window closed with nothing to show for it. {1} is disappointed. So am I.");
    this.Text("CyberbaneCorpo-Contract-Gone", "The contract fell through. Nobody's fault, for once.");
    this.Text("CyberbaneCorpo-Contract-Beaten", "Somebody else got there first. {1} pays the one who did it.");
    this.Text("CyberbaneCorpo-Contract-LiftDead", "They wanted them breathing. {1} pays nothing for a body.");
    this.Text("CyberbaneCorpo-Contract-Target", "Your target");
    this.Text("CyberbaneCorpo-Contract-LiftWalk", "They're out cold. Get them to the client's car; it's pinned. Carry them, or walk on. They'll come round and catch up with you.");
    this.Text("CyberbaneCorpo-Contract-LiftLost", "You lost the package. {1} is less than pleased.");
    this.Text("CyberbaneCorpo-Contract-LiftDone", "Delivered. {1} sends {0} eddies, and a new employee's thanks.");
    this.Text("CyberbaneCorpo-Contract-SweepPaid", "The post is quiet. {1} sends {0} eddies, by the head.");
    // {0} the Rival's name, {1} eddies
    this.Text("CyberbaneCorpo-Contract-Escaped", "{0} got away. The client still wants the file closed: {1} eddies whenever you manage it.");
    // {0} eddies, {1} the client
    this.Text("CyberbaneCorpo-Contract-OpenClosed", "An old file closed at last. {1} sends {0} eddies.");
    // The other Asset, avengers, strongholds. {0} a corporation, {1} a Rival's name
    this.Text("CyberbaneCorpo-Asset-Other", "{0} hedged its bets. It has its own Asset on this, {1}, and they know your name now.");
    this.Text("CyberbaneCorpo-Asset-Avenger", "The director had friends. {0}'s head of security, {1}, has taken it personally.");
    this.Text("CyberbaneCorpo-Asset-Down", "{0}'s Asset is out of the business. That was impressive, and expensive.");
    // {0} a Rival's name
    this.Text("CyberbaneCorpo-Asset-Hold", "{0} has gone to ground at a black site. The client's offer still stands.");
    this.Text("CyberbaneCorpo-Hold-BlackSite", "Black site");
    // The burn notice. {0} the corporation
    this.Text("CyberbaneCorpo-Burn-Notice", "{0} is ending its arrangement with you. Our people have been informed.");
    this.Text("CyberbaneCorpo-Burn-Bianca", "{0} has burned you. I can't put work your way for a week. They've put a price on you and sent their Asset. Survive, pay, or make the Asset go away.");
    this.Text("CyberbaneCorpo-Burn-Ask", "Your arrangement with us can be forgotten, for a fee.");
    // {0} eddies
    this.Text("CyberbaneCorpo-Burn-Pay", "Pay to be forgotten ({0} eddies)");
    this.Text("CyberbaneCorpo-Burn-Refuse", "Refuse");
    this.Text("CyberbaneCorpo-Burn-ForgetButton", "Pay to be forgotten ({0} eddies)");
    this.Text("CyberbaneCorpo-Burn-Forgotten", "{0} has forgotten you. Expensive memories, theirs.");
    this.Text("CyberbaneCorpo-Burn-Over", "{0} has moved on. You're back on my list.");
    this.Text("CyberbaneCorpo-Burn-AssetDown", "{0}'s Asset is gone and so is the burn. That was impressive, and expensive.");
    // The crew. {0} a crew member's name, or the client
    this.Text("CyberbaneCorpo-Crew-Sent", "{0} is on it. I'll tell you how it goes.");
    this.Text("CyberbaneCorpo-Crew-None", "Nobody of yours is free for it.");
    this.Text("CyberbaneCorpo-Crew-Done", "Your people did {0}'s job. The pay is in your crew's fund.");
    this.Text("CyberbaneCorpo-Crew-Missed", "Your people missed {0}'s job. Nobody's dead, at least.");
    // Poaching. {0} a corporation, {1} a crew member, {2} eddies
    this.Text("CyberbaneCorpo-Poach-Warn", "A word: {0} means to make {1} an offer tomorrow. A raise of {2} eddies would keep them, on Partner Net or the Hub.");
    // {0} a crew member, {1} a corporation
    this.Text("CyberbaneCorpo-Poach-Took", "{0} took {1}'s offer. Loyalty has a price, and they named it.");
    this.Text("CyberbaneCorpo-Poach-Refused", "{0} turned {1} down. Keep that one.");
    this.Text("CyberbaneCorpo-Poach-Kept", "{0} is staying. Money well spent.");
    // {0} a crew member, {1} eddies
    this.Text("CyberbaneCorpo-Poach-CounterButton", "Raise {0}'s cut ({1} eddies)");
    // Intel. {0} the hour
    this.Text("CyberbaneCorpo-Intel-Hour", "Useful. The target arrives at {0}.");
    this.Text("CyberbaneCorpo-Intel-HourSaid", "Alright! They come through at {0}. You didn't hear it from me.");
    this.Text("CyberbaneCorpo-Intel-HourPassed", "Useful. The target's already due. They'll be there when you are.");
    this.Text("CyberbaneCorpo-Intel-HourPassedSaid", "Alright! They're already on their way in. You didn't hear it from me.");
    this.Text("CyberbaneCorpo-Intel-CodeSaid", "Fine! Take the partner code, just leave me out of it.");
    // Partner Net and the Hub. {0} the kind, {1} the client, {2} the target's corporation, {3} eddies or when
    this.Text("CyberbaneCorpo-Asset-LineOffered", "Contract on offer: a {0} for {1}, on {2}, {3} eddies.");
    this.Text("CyberbaneCorpo-Asset-LineOn", "Contract: a {0} for {1}, on {2}, {3}.");
    this.Text("CyberbaneCorpo-Asset-At", "at {0}");
    this.Text("CyberbaneCorpo-Asset-Between", "between {0} and {1}");
    // Under a contract's line on the Hub, while it runs.
    this.Text("CyberbaneCorpo-Asset-LineThere", "Your target is there now.");
    this.Text("CyberbaneCorpo-Asset-LineHeld", "Held up: something is keeping them off that street. Step back out of the way.");
    // {0} trust, {1} clean contracts, {2} of how many
    this.Text("CyberbaneCorpo-Asset-LineTrust", "Bianca V's trust: {0}. Clean: {1} of your last {2} contracts.");
    this.Text("CyberbaneCorpo-Asset-LineOpen", "Targets who got away and are still wanted: {0}.");
    // {0} a corporation, {1} until when
    this.Text("CyberbaneCorpo-Asset-LineBurned", "Burned by {0} until {1}.");
    this.Text("CyberbaneCorpo-Asset-LinePoach", "{0} is about to make {1} an offer.");
    // Pins
    this.Text("CyberbaneCorpo-Pin-Contract", "Contract");
    this.Text("CyberbaneCorpo-Pin-ContractQuiet", "A quiet one: nobody sees it.");
    this.Text("CyberbaneCorpo-Pin-ContractMessage", "A message: make sure it's seen.");
    this.Text("CyberbaneCorpo-Pin-ContractAccident", "An accident: blunt, fists or a bang, unseen.");
    this.Text("CyberbaneCorpo-Pin-ContractLift", "A lift: put them down, not out.");
    this.Text("CyberbaneCorpo-Pin-ContractSweep", "A sweep: nobody walks away.");
    this.Text("CyberbaneCorpo-Pin-LiftCar", "The client's car");
    this.Text("CyberbaneCorpo-Pin-LiftCarLine", "Bring them here.");
    // What the street and the History hear. {0} the corporation
    this.Text("CyberbaneCorpo-Headline-Message", "A {0} director was killed in the street, in front of everyone.");
    this.Text("CyberbaneCorpo-Headline-BlackSite", "A {0} black site was cleared out.");
    this.Text("CyberbaneCorpo-History-Contract", "A contract killing was traced back to you.");
    this.Text("CyberbaneCorpo-History-Message", "Your message was received, by everyone.");
    this.Text("CyberbaneCorpo-Layer-Heat", "Heat from a contract.");
    this.Text("CyberbaneCorpo-Layer-AssetKilled", "You killed their Asset.");
    this.Text("CyberbaneCorpo-Turf-Corporations", "The corporations");
  }

  // Corp ground's posts (corpo.md 8): street talk with a corporation's guards.
  private func DefinePosts() -> Void {
    this.Text("CyberbaneCorpo-Talk-Squeeze", "I need your partner code.");
    this.Text("CyberbaneCorpo-Talk-SqueezeGiven", "...Fine. Here. You didn't get it from me.");
    this.Text("CyberbaneCorpo-Talk-SqueezeRefused", "Move along, before this becomes a report.");
    this.Text("CyberbaneCorpo-Talk-Break", "Mandated break. Heard anything?");
    // V asks a guard for work: an offer comes at once if V meets the requirements, or the guard says why not.
    this.Text("CyberbaneCorpo-Talk-Work", "Got work for me?");
    this.Text("CyberbaneCorpo-Talk-WorkYes", "Human Resources handles that. Check your messages.");
    // {0} one of the Careers sentences (CyberbaneCorpo-Careers-*, CyberbaneCorpo-Site-Careers*), in Human Resources' voice
    this.Text("CyberbaneCorpo-Talk-WorkNo", "Ran your name past Human Resources. {0}");
    // {0} a corporation
    this.Text("CyberbaneCorpo-Break-Whistle", "One of {0}'s people is about to walk out with files. Keep your phone on.");
    // {0} who has a price on V, {1} eddies
    this.Text("CyberbaneCorpo-Break-Bounty", "{0} put {1} eddies on you. The hunters are already talking.");
    // {0} a gang
    this.Text("CyberbaneCorpo-Break-Hostile", "{0} have been asking around about you.");
    // {0} a Rival, {1} their gang
    this.Text("CyberbaneCorpo-Break-Rival", "{0} of {1} has been telling everyone what they'll do to you.");
    this.Text("CyberbaneCorpo-Break-Nothing", "Quiet week. Nobody's asking about you. Enjoy it.");
    this.Text("CyberbaneCorpo-Talk-Board", "Report.");
    this.Text("CyberbaneCorpo-Talk-Board1", "Director. All quiet on this post.");
    this.Text("CyberbaneCorpo-Talk-Board2", "Nothing to report. Anything you need, just say the word.");
    this.Text("CyberbaneCorpo-Talk-Board3", "All in order. The board's visits keep us sharp.");
    this.Text("CyberbaneCorpo-Squeeze-Reported", "An attempt to obtain company credentials from our staff has been noted on your account.");
    // {0} the corporation
    this.Text("CyberbaneCorpo-History-Squeezed", "You squeezed {0}'s partner code out of one of its guards.");
  }

  // City Freight, the Audit, checkpoints, Cleanup and Report a competitor (corpo.md 10.10, 10.7, 8.3, 10.9, 9.1).
  private func DefineGround() -> Void {
    // {0} the target corporation, {1} where it leaves, {2} when, {3} where it is going, {4} eddies
    this.Text("CyberbaneCorpo-Offer-Freight", "{0} is moving freight across the city: an armoured van with escorts, leaving {1} at {2} for {3}. Stop it and the cargo is yours to sell, with {4} eddies from us.");
    this.Text("CyberbaneCorpo-Freight-Confirmed", "The freight job is yours. It's pinned.");
    this.Text("CyberbaneCorpo-Freight-Cancelled", "The freight run was called off. Another time.");
    // {0} eddies, {1} the corporation
    this.Text("CyberbaneCorpo-Freight-Kept", "Freight stopped. {0} eddies released. Thank you for choosing {1}.");
    this.Text("CyberbaneCorpo-Freight-Missed", "The freight got through. A pity.");
    this.Text("CyberbaneCorpo-Pin-Freight", "Corporate freight");
    // {0} the district, {1} the place, {2} when
    this.Text("CyberbaneCorpo-Offer-Audit", "Compliance notice: unregistered operations in {0} will be audited at {1}, from {2}. Cooperation is expected.");
    this.Text("CyberbaneCorpo-Audit-Resisted", "The audit of your operations met with resistance. This has been noted.");
    // {0} eddies
    this.Text("CyberbaneCorpo-Audit-ConcludedEmpty", "Audit concluded. Irregularities found. Your associates had nothing worth collecting. This has been noted.");
    this.Text("CyberbaneCorpo-Audit-Concluded", "Audit concluded. Irregularities found. A fine of {0} eddies has been collected from your associates.");
    this.Text("CyberbaneCorpo-Event-Audit", "Corporate audit");
    // {0} eddies
    this.Text("CyberbaneCorpo-Checkpoint-Up", "A checkpoint has been set up near your location. Inspection fee: {0} eddies, payable at the line.");
    this.Text("CyberbaneCorpo-Checkpoint-Reported", "You passed our checkpoint without inspection. Noted.");
    this.Text("CyberbaneCorpo-Checkpoint-CantPay", "The inspection fee is {0} eddies. Come back when you have it.");
    this.Text("CyberbaneCorpo-Talk-Fee", "Pay the inspection fee.");
    // {0} eddies
    this.Text("CyberbaneCorpo-Talk-FeeTaken", "{0} eddies. You're cleared. Move along.");
    // {0} the corporation
    this.Text("CyberbaneCorpo-Team-Cleanup", "Cleanup crew dispatched to your location. {0} regrets any disruption.");
    this.Text("CyberbaneCorpo-Menu-Report", "Report a competitor");
    // {0} a gang, {1} eddies
    this.Text("CyberbaneCorpo-Hub-ActReport", "Report a competitor: {0} ({1} eddies)");
    // {0} a gang
    this.Text("CyberbaneCorpo-Report-Ask", "We can have a word with {0} on your behalf, for a fee.");
    // {0} eddies
    this.Text("CyberbaneCorpo-Report-Pay", "Have a word ({0} eddies)");
    // {0} a gang
    this.Text("CyberbaneCorpo-Report-Done", "Our people have spoken with {0}. They will be keeping their distance for a while.");
    this.Text("CyberbaneCorpo-Report-Nobody", "Nobody is giving you enough trouble to be worth our time.");
    this.Text("CyberbaneCorpo-Report-Refunded", "That matter has already been handled. Your payment has been returned.");
    this.Text("CyberbaneCorpo-Layer-Report", "A corporation had a word with them.");
    // {0} the corporation
    this.Text("CyberbaneCorpo-History-Report", "{0} leaned on a gang for you.");
    // {0} the corporation, {1} the Rival's name
    this.Text("CyberbaneCorpo-Meeting-Spared", "The {0} executive you let walk has a new name on the street: {1}. They remember you.");
  }

  // Money put into a corporation, and security contracts: a corporation's own people for hire into V's crew.
  private func DefineHire() -> Void {
    // The buttons on a corporation's card and on Partner Net. {0} eddies
    this.Text("CyberbaneCorpo-Hub-ActInvest", "Invest in us ({0} eddies)");
    // {0} eddies, for each person V hires
    this.Text("CyberbaneCorpo-Hub-ActHire", "Hire from our security ({0} eddies each)");
    // The last button when there are more services than the card has room for. {0} which few, {1} of how many
    this.Text("CyberbaneCorpo-Hub-ActMore", "More services ({0} of {1})");
    // {0} eddies, {1} the corporation
    this.Text("CyberbaneCorpo-Invest-Done", "We have received your investment of {0} eddies. {1} remembers who believes in it.");
    this.Text("CyberbaneCorpo-Invest-Refunded", "We are unable to accept investments at this time. Your payment has been returned.");
    // On Partner Net, under the button. {0} eddies, {1} the corporation
    this.Text("CyberbaneCorpo-Site-InvestNote", "Private investments of {0} eddies are accepted once a day, even from people {1} has a dispute with. Each one improves how we see you.");
    // {0} eddies, {1} the corporation
    this.Text("CyberbaneCorpo-File-Invested", "You have invested {0} eddies in {1}.");
    // {0} until when
    this.Text("CyberbaneCorpo-File-Hire", "Security contract open: their people are waiting for you at the pin until {0}.");
    // {0} how many people, {1} the place, {2} until when, {3} eddies for each one
    this.Text("CyberbaneCorpo-Hire-Ordered", "Your security contract is approved. {0} of our people will be waiting at {1} until {2}. Speak to the one you want: {3} eddies each, paid on the spot.");
    // {0} why nobody can join, as a sentence of its own ("Your crew's full.")
    this.Text("CyberbaneCorpo-Hire-NoRoom", "We could not place anyone with you. {0}");
    this.Text("CyberbaneCorpo-Hire-NoPlace", "We have no suitable meeting point near you. Please ask again from another part of the city.");
    this.Text("CyberbaneCorpo-Hire-Lapsed", "Our people have returned to their posts. Please contact us again if you still require staff.");
    this.Text("CyberbaneCorpo-Hire-Done", "Your security contract is complete. The staff you hired are off our payroll as of today.");
    this.Text("CyberbaneCorpo-Hire-Cancelled", "Your security contract has been cancelled.");
    this.Text("CyberbaneCorpo-Hire-Broken", "You were sent our people in good faith. Your security contract is void, and this has been noted.");
    this.Text("CyberbaneCorpo-Hire-Refunded", "The transfer could not be completed. Your payment has been returned.");
    this.Text("CyberbaneCorpo-Pin-Hire", "Security contract");
    this.Text("CyberbaneCorpo-Pin-HireLine", "Talk to the one you want on your crew.");
    // Street talk with one of them: V's lines, and what they answer.
    this.Text("CyberbaneCorpo-Talk-Hire", "What would it take to get you on my crew?");
    // {0} eddies
    this.Text("CyberbaneCorpo-Talk-HirePrice", "{0} eddies, up front. I know what I'm worth.");
    this.Text("CyberbaneCorpo-Talk-HireDeal", "Deal. You work for me now.");
    this.Text("CyberbaneCorpo-Talk-HireTaken", "Then I'm done here. Let me hand in my badge. Call when you need me.");
    // {0} eddies
    this.Text("CyberbaneCorpo-Talk-HireShort", "You don't have it. Come back with {0} eddies.");
    this.Text("CyberbaneCorpo-Talk-HireNoRoom", "Word is you've got no room on your crew. Sort that out first.");
    this.Text("CyberbaneCorpo-History-Invested-Arasaka", "You put money into Arasaka.");
    this.Text("CyberbaneCorpo-History-Invested-Militech", "You put money into Militech.");
    this.Text("CyberbaneCorpo-History-Invested-KangTao", "You put money into Kang Tao.");
    this.Text("CyberbaneCorpo-History-Invested-Biotechnica", "You put money into Biotechnica.");
    this.Text("CyberbaneCorpo-History-Invested-Petrochem", "You put money into Petrochem.");
    this.Text("CyberbaneCorpo-History-Hired-Arasaka", "You hired one of Arasaka's security staff into your crew.");
    this.Text("CyberbaneCorpo-History-Hired-Militech", "You hired one of Militech's security staff into your crew.");
    this.Text("CyberbaneCorpo-History-Hired-KangTao", "You hired one of Kang Tao's security staff into your crew.");
    this.Text("CyberbaneCorpo-History-Hired-Biotechnica", "You hired one of Biotechnica's security staff into your crew.");
    this.Text("CyberbaneCorpo-History-Hired-Petrochem", "You hired one of Petrochem's security staff into your crew.");
  }

  private func DefineSettings() -> Void {
    this.Text("CyberbaneCorpo-Settings-Category-General", "General");
    this.Text("CyberbaneCorpo-Settings-Category-Ledger", "The files");
    this.Text("CyberbaneCorpo-Settings-Category-Desks", "Customer service");
    this.Text("CyberbaneCorpo-Settings-Category-Events", "City events");
    this.Text("CyberbaneCorpo-Settings-Enabled", "Corpo on");
    this.Text("CyberbaneCorpo-Settings-Enabled-Desc", "The corporations expansion for Cyberbane. Arasaka, Militech, Kang Tao, Biotechnica and Petrochem keep a file on what you cost them, answer the phone and offer work in the city. Needs Cyberbane 2.7.5 or later; without it, Corpo does nothing. On an older Cyberbane it does what that version allows: the corporations' own teams, prices and programs need 2.8.1, their guards at corporate sites 2.8.3, and the Asset and City Center 2.9.0. Cyberbane's own switches still apply: turn Cyberbane off and Corpo stops too.");
    this.Text("CyberbaneCorpo-Settings-Texts", "Texts from the corporations");
    this.Text("CyberbaneCorpo-Settings-HubFile", "Your File on the Hub as well");
    this.Text("CyberbaneCorpo-Settings-HubFile-Desc", "With the Browser Extension Framework installed, your files and the desks' services are on Partner Net (NETdir://partners.net) on any computer, and Your File stays off the Hub. On, Your File is on the Hub as well; switched back off, it leaves the Hub from the next load. Without the framework Your File is always on the Hub.");
    this.Text("CyberbaneCorpo-Settings-Asset", "The Asset: contracts from Bianca V");
    this.Text("CyberbaneCorpo-Settings-Asset-Desc", "Bianca V, the corporations' middleman, offers you contracts: a target, a place, a window and terms the client reads off how you did it. Clean work earns her trust and better contracts; messy work gets you burned. Targets who get away become Rivals. Needs Cyberbane 2.9.0 or later.");
    this.Text("CyberbaneCorpo-Settings-Posts", "Guard posts at corporate places");
    this.Text("CyberbaneCorpo-Settings-Posts-Desc", "A few of a corporation's guards stand near you in Corpo Plaza, Downtown, Arasaka Waterfront, the Arroyo warehouse and the Charter Hill power plant. Talk to them: squeeze them for the partner code, or take a Mandated Break as an intern. Needs Cyberbane 2.8.3 or later.");
    this.Text("CyberbaneCorpo-Settings-CorpGround", "City Center is corporate ground");
    this.Text("CyberbaneCorpo-Settings-CorpGround-Desc", "City Center is held by the corporations on Cyberbane's turf map: no gang or crew can take it, and contracts there pay more. Needs Cyberbane 2.9.0 or later.");
    this.Text("CyberbaneCorpo-Settings-Freight", "City freight");
    this.Text("CyberbaneCorpo-Settings-Freight-Desc", "Once you are infamous, a corporation tips you off to a rival's armoured van crossing the city between its places. Stop it, and the cargo is yours to sell.");
    this.Text("CyberbaneCorpo-Settings-Audits", "Audits of your crew");
    this.Text("CyberbaneCorpo-Settings-Audits-Desc", "When your crew holds Watson, Santo Domingo or Westbrook, the corporation whose place is there sends security to sweep your crew's corners. Be there to stop it, or your crew pays a fine. Needs Cyberbane 2.9.0 or later.");
    this.Text("CyberbaneCorpo-Settings-Checkpoints", "Checkpoints");
    this.Text("CyberbaneCorpo-Settings-Checkpoints-Desc", "Once a corporation's file on you reaches Liability, its guards at its places stand as a checkpoint: go round, pay the inspection fee, walk through and be reported, or go through them. Needs Cyberbane 2.8.3 or later.");
    this.Text("CyberbaneCorpo-Settings-Texts-Desc", "The corporations' customer service lines text you about your file and with offers of work. Off, they say nothing, and work comes only when you ask for it, from Your File on the Hub or on Partner Net. Cyberbane's Where messages go and How much you hear apply as well.");
    this.Text("CyberbaneCorpo-Settings-FadeRate", "How fast files fade");
    this.Text("CyberbaneCorpo-Settings-FadeRate-Desc", "How quickly a corporation's file on you shrinks while you stay out of its way.");
    this.Text("CyberbaneCorpo-Settings-SmallCorps", "Biotechnica and Petrochem");
    this.Text("CyberbaneCorpo-Settings-SmallCorps-Desc", "Biotechnica and Petrochem keep files on you and offer work against each other. They have no soldiers of their own in the city, so their couriers ride with hired security. Off, their files stay as they are and they offer nothing.");
    this.Text("CyberbaneCorpo-Settings-CustomerService", "Customer service");
    this.Text("CyberbaneCorpo-Settings-CustomerService-Desc", "Answer a corporation's texts to settle your account, and with a partner code, to ask for work or a risk briefing. The same services are buttons on each corporation's card under Your File on the Hub, or on Partner Net with the Browser Extension Framework.");
    this.Text("CyberbaneCorpo-Settings-Shares", "Stock in the corporations");
    this.Text("CyberbaneCorpo-Settings-Shares-Desc", "With NCSE (Night City Stock Exchange and Wire) or Night City Exchange installed, the stock you hold in Arasaka, Militech, Kang Tao, Biotechnica and Petrochem changes how they treat you, up to a seat on the board and control of the company. On NCSE it goes by your stake, on Night City Exchange by what your holding is worth; with both, the higher counts. Without either this does nothing.");
    this.Text("CyberbaneCorpo-Settings-Category-Response", "What they send");
    this.Text("CyberbaneCorpo-Settings-Teams", "Corporations send their own people");
    this.Text("CyberbaneCorpo-Settings-Teams-Desc", "Once a file reaches Liability, the corporation sends its own security after you, and from Termination its Special Projects people. Cyberbane's own crews for that corporation stand down meanwhile. Needs Cyberbane 2.8.1 or later.");
    this.Text("CyberbaneCorpo-Settings-Heavy", "The heavy asset");
    this.Text("CyberbaneCorpo-Settings-Heavy-Desc", "At Black budget the corporation's heaviest people come with its Special Projects team: Arasaka's ninjas, Militech's and Kang Tao's heaviest elites.");
    this.Text("CyberbaneCorpo-Settings-Legal", "Prices on your head");
    this.Text("CyberbaneCorpo-Settings-Legal-Desc", "Once a file reaches Flagged, the corporation's Legal department puts a price on your head through Cyberbane's own bounty, and takes it down when the file drops. Needs Cyberbane 2.8.1 or later.");
    this.Text("CyberbaneCorpo-Settings-Prices", "Dearer in City Center");
    this.Text("CyberbaneCorpo-Settings-Prices-Desc", "City Center's shops charge you a little more for each corporation that has a file on you. Needs Cyberbane 2.8.1 or later.");
    this.Text("CyberbaneCorpo-Settings-Programs", "The Internship and the Retainer");
    this.Text("CyberbaneCorpo-Settings-Programs-Desc", "Now and then a corporation offers you a seven-day internship, or a week on retainer once it counts you as Allied. Needs Cyberbane 2.8.1 or later.");
    this.Text("CyberbaneCorpo-Settings-Whistles", "Whistleblowers");
    this.Text("CyberbaneCorpo-Settings-Whistles-Desc", "A corporation whose partner code you hold tips you off to a rival's officer walking out with files. Take them and sell them to the highest bidder. Needs Cyberbane 2.8.1 or later.");
    this.Text("CyberbaneCorpo-Settings-BlackSites", "Black sites");
    this.Text("CyberbaneCorpo-Settings-BlackSites-Desc", "When a corporation's file on you reaches Termination, a rival tells you where it keeps a guarded site with a prototype inside.");
    this.Text("CyberbaneCorpo-Settings-Meetings", "Executive meetings");
    this.Text("CyberbaneCorpo-Settings-Meetings-Desc", "Beat enough of a corporation's teams and one of its executives asks to meet you in the Badlands, with a settlement on the table. Needs Cyberbane 2.8.1 or later.");
    this.Text("CyberbaneCorpo-Settings-Events", "City events");
    this.Text("CyberbaneCorpo-Settings-Events-Desc", "The corporations offer work in the city: couriers to stop and sites to hold. Never in the Badlands, and nothing before your name is known on the street.");
    this.Text("CyberbaneCorpo-Settings-EventsOften", "How often city events come");
    this.Text("CyberbaneCorpo-Settings-EventsOften-Desc", "Higher, and the next offer comes sooner after the last one ends.");
    this.Text("CyberbaneCorpo-Settings-Couriers", "Data couriers");
    this.Text("CyberbaneCorpo-Settings-Couriers-Desc", "A corporation pays you to stop a rival's courier on its way across the city. Be where it leaves from when it leaves; stop it, and what it carried is on the ground.");
    this.Text("CyberbaneCorpo-Settings-Takeovers", "Hostile takeovers");
    this.Text("CyberbaneCorpo-Settings-Takeovers-Desc", "Two corporations' security fight over a site near you, whether you come or not. The side that texted you stands with you; help it hold the site and it thinks better of you.");
  }

  // The guide on Cyberbane's Hub (Cyberbane 3.0.9): this mod's chapter, then its pages. A page has a name for the list, a
  // short opening text (-Text), and up to four parts (-How, -Do, -Tips, -Settings), which Cyberbane shows under its own
  // headings in that order. A part is a list of points, one to a line: keep every \n between them. Words in quotes are a
  // button, screen or setting, so give them the words you gave those. A page longer than the English is drawn a little
  // smaller to fit.
  private func DefineGuide() -> Void {
    this.Text("CyberbaneCorpo-Guide-Chapter", "The corporations");
    this.Text("CyberbaneCorpo-Guide-File", "The file they keep");
    this.Text("CyberbaneCorpo-Guide-File-Text", "Five corporations keep a file on what you've cost them.");
    this.Text("CyberbaneCorpo-Guide-File-How", "They are Arasaka, Militech, Kang Tao, Biotechnica and Petrochem.\nKill their staff, stop their couriers or take their sites, and it grows.\nStay out of their way and it fades, faster while you lie low at home.\nAs it grows it passes from Client Relations to Legal, Asset Recovery and Special Projects, and each desk writes to you itself.\nLegal puts a price on you, and City Center's shops charge you more.\nAt Liability they send their own security, at Termination Special Projects, and at Black budget something heavy.\nBeat enough of their teams and an executive offers a settlement.\nYour files are on the Gangs screen, or on Partner Net with the Browser Extension Framework.");
    this.Text("CyberbaneCorpo-Guide-File-Settings", "\"How fast files fade\" sets how quickly a file shrinks.\n\"Biotechnica and Petrochem\" off leaves the smaller two out.");
    this.Text("CyberbaneCorpo-Guide-Desks", "Calling their desks");
    this.Text("CyberbaneCorpo-Guide-Desks-Text", "Every corporation has a line on your phone, answered by its own desk.");
    this.Text("CyberbaneCorpo-Guide-Desks-How", "A corporation gives you its partner code once you're Friendly.\nLean hard on one of its guards and they give it up too.\nReport a competitor and the gang giving you the most trouble keeps its distance for a few days.");
    this.Text("CyberbaneCorpo-Guide-Desks-Do", "Write to a corporation, or use the buttons on its file.\nPress \"Settle the account\" to bring your file down a step.\nWith a partner code you can press \"Request work\", buy a \"Risk briefing\" on who is after you, or \"Report a competitor\".\n\"More services\" shows the buttons that don't fit.");
    this.Text("CyberbaneCorpo-Guide-Desks-Settings", "\"Texts from the corporations\" off keeps them quiet until you ask.");
    this.Text("CyberbaneCorpo-Guide-Invest", "Investing and hired guards");
    this.Text("CyberbaneCorpo-Guide-Invest-Text", "You can buy your way into a corporation's good books, and some of them hire out their security.");
    this.Text("CyberbaneCorpo-Guide-Invest-How", "Each corporation takes one investment a day.\nA guard costs 10,000 eddies. An ally pays less and gets better people.\nYou need room in your crew. The ones you don't take go back to work, and you can order again a day later.");
    this.Text("CyberbaneCorpo-Guide-Invest-Do", "Press \"Invest in us\" on a corporation's file. Even a hostile one takes it, unless it has sworn a vendetta on you. It costs 10,000 eddies and they think better of you for it.\nOnce Arasaka, Militech or Kang Tao counts you as a friend, press \"Hire from our security\" on its file.\nThree of their people then wait for you somewhere in the city for a few hours, and the place goes on your map.\nWalk up, talk to the one you want and pay them there. They join your crew already knowing how to fight.");
    this.Text("CyberbaneCorpo-Guide-Ground", "Corporate ground");
    this.Text("CyberbaneCorpo-Guide-Ground-Text", "City Center is theirs. No gang and no crew can take it.");
    this.Text("CyberbaneCorpo-Guide-Ground-How", "Their guards stand at Corpo Plaza, Downtown, the Arasaka Waterfront, the Arroyo warehouse and the Charter Hill power plant.\nOnce you're a Liability to them, those guards are a checkpoint.\nKill people on their ground and a cleanup crew comes for you, whatever your file says.\nIf your crew holds Watson, Santo Domingo or Westbrook, expect an audit. Their security comes to sweep your corners.");
    this.Text("CyberbaneCorpo-Guide-Ground-Do", "Talk to their guards like anybody else. If you intern for their company, take a Mandated Break with them and hear what they know.\nAt a checkpoint, go round, pay the inspection fee, walk through and be reported, or go through them.\nStop an audit, or your crew pays a fine.");
    this.Text("CyberbaneCorpo-Guide-Ground-Settings", "\"Checkpoints\" and \"Audits of your crew\" each switch one off.");
    this.Text("CyberbaneCorpo-Guide-Payroll", "On the payroll");
    this.Text("CyberbaneCorpo-Guide-Payroll-Text", "The corporations hire people like you, and the offers come as texts.");
    this.Text("CyberbaneCorpo-Guide-Payroll-How", "The Temporary Internship Program is seven days with one corporation, paid at the end, and an officer guards you.\nThe Retainer is a week on call for a corporation that counts you as an ally, paid up front. Answer when they call.\nQuit early and an exit interview team visits you the next day.\nOther work comes in between: a competitor's courier or freight to stop, a hostile takeover, a whistleblower's files or a black site.");
    this.Text("CyberbaneCorpo-Guide-Payroll-Do", "Answer the text, or accept on their file. Ask one of their guards \"Got work for me?\": if you qualify, an offer comes at once.\nEvery job has a place on your map and a time. If you're late, they wait a while.");
    this.Text("CyberbaneCorpo-Guide-Payroll-Settings", "\"The Internship and the Retainer\" switches those off, and \"How often city events come\" sets the pace for the rest.");
    this.Text("CyberbaneCorpo-Guide-Asset", "The Asset");
    this.Text("CyberbaneCorpo-Guide-Asset-Text", "Bianca V also offers contracts of another kind: a target, their guards, a place, a time, and terms.");
    this.Text("CyberbaneCorpo-Guide-Asset-How", "The terms are what you're paid for, so read them.\nA Quiet One wants nobody to see it. A Message wants everybody to. An Accident has to look like one.\nA Lift wants the target down but breathing, then brought to the car, carried or on foot. A Sweep wants nobody left standing.\nClean work pays in full and Bianca remembers. Messy work pays half.");
    this.Text("CyberbaneCorpo-Guide-Asset-Do", "Take the intel package and you know what hour the target shows up.\nWithout it, lean on their people, stand near them and listen, or scan them until somebody gives it away.\nThen wait out of sight, or skip the time.\nYour crew can also take a contract off your hands.");
    this.Text("CyberbaneCorpo-Guide-Asset-Settings", "\"The Asset: contracts from Bianca V\" turns her contracts off.");
    this.Text("CyberbaneCorpo-Guide-Burned", "When a contract goes bad");
    this.Text("CyberbaneCorpo-Guide-Burned-Text", "Not every contract ends the way the client wanted.");
    this.Text("CyberbaneCorpo-Guide-Burned-How", "A target who gets away becomes one of your Rivals. They're still wanted at half the fee, and may dig in at a black site.\nEvery contract kill costs you with the corporation that lost somebody, for a few days.\nA Message can bring that corporation's own Asset after you, somebody like you paid to stop you.\nGo messy too often, or kill your client's own people, and the client burns you. That means no work for a week, a price on your head and their Asset on your trail.\nThe corporations also try to hire your best people away. If Bianca trusts you enough, you hear about it a day early.");
    this.Text("CyberbaneCorpo-Guide-Burned-Do", "Once you're burned, press \"Pay to be forgotten\", or put the Asset down.");
    this.Text("CyberbaneCorpo-Guide-Mods", "Stock and Partner Net");
    this.Text("CyberbaneCorpo-Guide-Mods-Text", "Corpo does more when a few other mods are installed.");
    this.Text("CyberbaneCorpo-Guide-Mods-How", "With the Browser Extension Framework, every computer's browser has Partner Net, with your files, every service as a button, careers, investor relations and your contracts.\nWith NCSE or Night City Exchange, the stock you hold counts. A little makes your file grow slower, and more brings a partner code and no price on your head.\nHigher up there's a seat on the board, and at the top you can press \"Board directive: close my file\".\nWith Arasaka Office Job, while you work at Arasaka they treat you as one of their own and send nobody after you.");
    this.Text("CyberbaneCorpo-Guide-Mods-Settings", "\"Your File on the Hub as well\" keeps your files on the Hub when Partner Net has them.\n\"Stock in the corporations\" turns the stock part off.");
  }
}
