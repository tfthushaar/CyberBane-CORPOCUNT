module CyberbaneCorpo

import Codeware.Localization.*

// CyberBane - Corpo Expansion: English, the language every other one falls back to.
//
// Every line Corpo shows is here, by key (CyberbaneCorpo-<Area>-<Id>); the code asks for it with CCT and CCTf. Numbered
// slots ({0}, {1}) are filled in by the code. Keys ending in a corporation's name (-Arasaka, -Militech, -KangTao,
// -Biotechnica, -Petrochem) are picked by the code for that corporation and must exist for all five. Log lines are not
// here: they are for bug reports.
//
// Voice (corpo.md 5): nobody at a corporation hates V; each desk has its own voice. Client Relations is polite and
// threatening only by implication, Legal writes like a notice, Asset Recovery is short, Special Projects says almost
// nothing, Accounting thanks V for choosing the corporation. No line names or speaks for a story character, and no line
// promises anything the game will not do.

public class CCLocalizationEnUs extends ModLocalizationPackage {
  protected func DefineTexts() -> Void {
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
    this.DefineSettings();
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
    this.Text("CyberbaneCorpo-File-BoardDue", "Board directive: available. The board can close your file this week.");
    this.Text("CyberbaneCorpo-File-BoardSpent", "Board directive: used this week.");
    this.Text("CyberbaneCorpo-File-OnInternship", "Program: you are interning here. Harming staff is a breach of contract.");
    this.Text("CyberbaneCorpo-File-OnRetainer", "Program: you are on retainer here. Answer their calls.");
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
    this.Text("CyberbaneCorpo-Title-Rat-How", "Finish an internship with a corporation.");
    this.Text("CyberbaneCorpo-Title-Board", "On the Board");
    this.Text("CyberbaneCorpo-Title-Board-How", "Hold a fifth of a corporation's stock, for a seat on its board.");
    this.Text("CyberbaneCorpo-Title-Owner", "The Owner");
    this.Text("CyberbaneCorpo-Title-Owner-How", "Hold a controlling stake in a corporation.");
    this.Text("CyberbaneCorpo-Title-NonGrata", "Persona Non Grata");
    this.Text("CyberbaneCorpo-Title-NonGrata-How", "Have a corporation's file on you reach Termination.");
    this.Text("CyberbaneCorpo-Title-Couriers", "Courier Hunter");
    this.Text("CyberbaneCorpo-Title-Couriers-How", "Stop five corporate couriers.");
    this.Text("CyberbaneCorpo-Title-Whistle", "Friend of Whistleblowers");
    this.Text("CyberbaneCorpo-Title-Whistle-How", "Let three whistleblowers walk away with their lives.");
    this.Text("CyberbaneCorpo-Title-BadBusiness", "Bad for Business");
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
    this.Text("CyberbaneCorpo-Site-NoExchange", "No exchange on your NET lists our stock. (Holdings need NCSE, Night City Stock Exchange and Wire.)");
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
    this.Text("CyberbaneCorpo-Site-CareersNoRehire", "Our records show a previous employment. We do not rehire.");
    this.Text("CyberbaneCorpo-Site-CareersElsewhere", "Our records show you are working for {0}.");
    this.Text("CyberbaneCorpo-Site-CareersOpen", "Openings go out by message to contractors with Street Cred {0} or more: a retainer to those we count as allies with a clean file, an internship to anyone whose file is no worse than Noticed.");
    this.Text("CyberbaneCorpo-Site-CareersInternship", "Temporary Internship Program: seven days, {0} eddies on completion. Harming our staff while with us is a breach of contract.");
    this.Text("CyberbaneCorpo-Site-CareersRetainer", "Retainer: a week on call, {0} eddies up front. Two calls left unanswered end it.");
    this.Text("CyberbaneCorpo-Site-CareersServed", "Internships completed with any member: {0}.");
    // Investor Relations. {0} a corporation; in Next, {0} a stake and {1} what it makes you
    this.Text("CyberbaneCorpo-Site-NoStake", "You hold no {0} stock.");
    this.Text("CyberbaneCorpo-Site-NextAny", "Any holding makes you a shareholder of record.");
    this.Text("CyberbaneCorpo-Site-Next", "At {0} you would be {1}.");
    this.Text("CyberbaneCorpo-Site-Perk-Retail", "Any holding, shareholder of record: Investor Relations keeps you informed.");
    this.Text("CyberbaneCorpo-Site-Perk-Minor", "1%, minor shareholder: your file grows a tenth slower, and settling it costs a fifth less.");
    this.Text("CyberbaneCorpo-Site-Perk-Significant", "5%, significant shareholder: a partner code, no price on your head from Legal, and your file fades twice as fast.");
    this.Text("CyberbaneCorpo-Site-Perk-Board", "20%, a seat on the board: we send nobody after you and count you as one of ours, and once a week the board can close your file. Our competitors open one on you.");
    this.Text("CyberbaneCorpo-Site-Perk-Control", "50%, control: your file stays closed, and our security watches your back when anyone else comes for you.");
  }

  private func DefineSettings() -> Void {
    this.Text("CyberbaneCorpo-Settings-Category-General", "General");
    this.Text("CyberbaneCorpo-Settings-Category-Ledger", "The files");
    this.Text("CyberbaneCorpo-Settings-Category-Desks", "Customer service");
    this.Text("CyberbaneCorpo-Settings-Category-Events", "City events");
    this.Text("CyberbaneCorpo-Settings-Enabled", "Corpo on");
    this.Text("CyberbaneCorpo-Settings-Enabled-Desc", "The corporations expansion for Cyberbane. Arasaka, Militech, Kang Tao, Biotechnica and Petrochem keep a file on what you cost them, answer the phone and offer work in the city. Needs Cyberbane 2.7.5 or later; without it, Corpo does nothing. The corporations sending their own teams, their guards at corporate sites, the Internship and working alongside MADMAX need a later Cyberbane and are not in this version. Cyberbane's own switches still apply: turn Cyberbane off and Corpo stops too.");
    this.Text("CyberbaneCorpo-Settings-Texts", "Texts from the corporations");
    this.Text("CyberbaneCorpo-Settings-HubFile", "Your File on the Hub as well");
    this.Text("CyberbaneCorpo-Settings-HubFile-Desc", "With the Browser Extension Framework installed, your files and the desks' services are on Partner Net (NETdir://partners.net) on any computer, and Your File stays off the Hub. On, Your File is on the Hub as well; switched back off, it leaves the Hub from the next load. Without the framework Your File is always on the Hub.");
    this.Text("CyberbaneCorpo-Settings-Texts-Desc", "The corporations' customer service lines text you about your file and with offers of work. Off, they say nothing, and work comes only when you ask for it, from Your File on the Hub or on Partner Net. Cyberbane's Where messages go and How much you hear apply as well.");
    this.Text("CyberbaneCorpo-Settings-FadeRate", "How fast files fade");
    this.Text("CyberbaneCorpo-Settings-FadeRate-Desc", "How quickly a corporation's file on you shrinks while you stay out of its way.");
    this.Text("CyberbaneCorpo-Settings-SmallCorps", "Biotechnica and Petrochem");
    this.Text("CyberbaneCorpo-Settings-SmallCorps-Desc", "Biotechnica and Petrochem keep files on you and offer work against each other. They have no soldiers of their own in the city, so their couriers ride with hired security. Off, their files stay as they are and they offer nothing.");
    this.Text("CyberbaneCorpo-Settings-CustomerService", "Customer service");
    this.Text("CyberbaneCorpo-Settings-CustomerService-Desc", "Answer a corporation's texts to settle your account, and with a partner code, to ask for work or a risk briefing. The same services are buttons on each corporation's card under Your File on the Hub, or on Partner Net with the Browser Extension Framework.");
    this.Text("CyberbaneCorpo-Settings-Shares", "Stock in the corporations");
    this.Text("CyberbaneCorpo-Settings-Shares-Desc", "With NCSE (Night City Stock Exchange and Wire) installed, the stock you hold in Arasaka, Militech, Kang Tao, Biotechnica and Petrochem changes how they treat you, up to a seat on the board and control of the company. Without NCSE this does nothing.");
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
}
