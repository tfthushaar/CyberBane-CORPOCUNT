module CyberbaneCorpo

// The corporations (corpo.md 5.2).
//
// Arasaka, Militech and Kang Tao are Cyberbane's own factions, with people in the world. Biotechnica and Petrochem have
// no generic people in the game (the only records filed under Biotechnica are street-story characters, which stay out of
// it), so Corpo registers them with Cyberbane as standing-only corporations: texts and contracts, guarded by hired
// security. MetaCorp is MADMAX's nation and never a Liability file.
//
// A corporation is a position in this table, saved by position in Corpo's books: only ever add at the end.

public func CCCorpCount() -> Int32 = 5

public func CCCorpArasaka() -> Int32 = 0
public func CCCorpMilitech() -> Int32 = 1
public func CCCorpKangTao() -> Int32 = 2
public func CCCorpBiotechnica() -> Int32 = 3
public func CCCorpPetrochem() -> Int32 = 4

// Cyberbane's faction id.
public func CCCorpFaction(corp: Int32) -> CName {
  switch corp {
    case 0: return n"Arasaka";
    case 1: return n"Militech";
    case 2: return n"KangTao";
    case 3: return n"Biotechnica";
    case 4: return n"Petrochem";
    default: return n"";
  }
}

public func CCCorpIndex(faction: CName) -> Int32 {
  let i = 0;
  while i < CCCorpCount() {
    if Equals(CCCorpFaction(i), faction) {
      return i;
    }
    i += 1;
  }
  return -1;
}

// The ones with people of their own in the world, whose losses Cyberbane reports.
public func CCCorpHasPeople(corp: Int32) -> Bool {
  return corp >= 0 && corp <= CCCorpKangTao();
}

// The ones Corpo registers with Cyberbane.
public func CCCorpRegisteredHere(corp: Int32) -> Bool {
  return corp == CCCorpBiotechnica() || corp == CCCorpPetrochem();
}

// The end of a per-corporation key (CCKeyFor).
public func CCCorpSuffix(corp: Int32) -> String {
  switch corp {
    case 0: return "Arasaka";
    case 1: return "Militech";
    case 2: return "KangTao";
    case 3: return "Biotechnica";
    case 4: return "Petrochem";
    default: return "None";
  }
}

public func CCCorpNameKey(corp: Int32) -> CName {
  return CCKeyFor("CyberbaneCorpo-Corp", corp);
}

public func CCCorpName(corp: Int32) -> String {
  return CCT(CCCorpNameKey(corp));
}

// The phone contact each corporation texts from: its customer service line, one thread per corporation (corpo.md 9.1).
public func CCCorpSender(corp: Int32) -> CName {
  switch corp {
    case 0: return n"CCArasakaLine";
    case 1: return n"CCMilitechLine";
    case 2: return n"CCKangTaoLine";
    case 3: return n"CCBiotechnicaLine";
    case 4: return n"CCPetrochemLine";
    default: return n"";
  }
}

public func CCCorpLineKey(corp: Int32) -> CName {
  return CCKeyFor("CyberbaneCorpo-Line", corp);
}

// What a corporation Corpo registers respects, shown on its Cyberbane card the way Cyberbane shows a gang's code.
public func CCCorpRespectKey(corp: Int32) -> CName {
  switch corp {
    case 3: return n"CyberbaneCorpo-Respect-Biotechnica";
    case 4: return n"CyberbaneCorpo-Respect-Petrochem";
    default: return n"";
  }
}

// The rivals a corporation will pay to see hurt: who it offers work against.
public func CCCorpRivals(corp: Int32) -> array<Int32> {
  let r: array<Int32>;
  if corp == CCCorpArasaka() {
    ArrayPush(r, CCCorpMilitech());
    ArrayPush(r, CCCorpKangTao());
  }
  if corp == CCCorpMilitech() || corp == CCCorpKangTao() {
    ArrayPush(r, CCCorpArasaka());
  }
  if corp == CCCorpBiotechnica() {
    ArrayPush(r, CCCorpPetrochem());
  }
  if corp == CCCorpPetrochem() {
    ArrayPush(r, CCCorpBiotechnica());
  }
  return r;
}

// ---- Tiers of Liability (corpo.md 6.3) ----------------------------------------------------------------------------

public func CCTierNobody() -> Int32 = 0
public func CCTierNoticed() -> Int32 = 1
public func CCTierFlagged() -> Int32 = 2
public func CCTierLiability() -> Int32 = 3
public func CCTierTermination() -> Int32 = 4
public func CCTierBlack() -> Int32 = 5

public func CCTierOf(liability: Float) -> Int32 {
  if liability >= CCConfig.TierBlack() { return CCTierBlack(); }
  if liability >= CCConfig.TierTermination() { return CCTierTermination(); }
  if liability >= CCConfig.TierLiability() { return CCTierLiability(); }
  if liability >= CCConfig.TierFlagged() { return CCTierFlagged(); }
  if liability >= CCConfig.TierNoticed() { return CCTierNoticed(); }
  return CCTierNobody();
}

// Where a tier begins, and where the next one does (the top of the scale for the last).
public func CCTierFloor(tier: Int32) -> Float {
  switch tier {
    case 1: return CCConfig.TierNoticed();
    case 2: return CCConfig.TierFlagged();
    case 3: return CCConfig.TierLiability();
    case 4: return CCConfig.TierTermination();
    case 5: return CCConfig.TierBlack();
    default: return 0.0;
  }
}

public func CCTierCeiling(tier: Int32) -> Float {
  return tier >= CCTierBlack() ? CCConfig.LiabilityMax() : CCTierFloor(tier + 1);
}

public func CCTierNameKey(tier: Int32) -> CName {
  switch tier {
    case 1: return n"CyberbaneCorpo-Tier-Noticed";
    case 2: return n"CyberbaneCorpo-Tier-Flagged";
    case 3: return n"CyberbaneCorpo-Tier-Liability";
    case 4: return n"CyberbaneCorpo-Tier-Termination";
    case 5: return n"CyberbaneCorpo-Tier-Black";
    default: return n"CyberbaneCorpo-Tier-Nobody";
  }
}

// ---- The departments (corpo.md 7) -----------------------------------------------------------------------------------

public func CCDeskClientRelations() -> Int32 = 0
public func CCDeskLegal() -> Int32 = 1
public func CCDeskAssetRecovery() -> Int32 = 2
public func CCDeskSpecialProjects() -> Int32 = 3
public func CCDeskAccounting() -> Int32 = 4
public func CCDeskRiskAssessment() -> Int32 = 5
public func CCDeskInvestorRelations() -> Int32 = 6
public func CCDeskHumanResources() -> Int32 = 7
public func CCDeskExecutive() -> Int32 = 8

// The desk that handles V's file at a tier.
public func CCDeskOfTier(tier: Int32) -> Int32 {
  if tier >= CCTierTermination() { return CCDeskSpecialProjects(); }
  if tier == CCTierLiability() { return CCDeskAssetRecovery(); }
  if tier == CCTierFlagged() { return CCDeskLegal(); }
  return CCDeskClientRelations();
}

public func CCDeskNameKey(desk: Int32) -> CName {
  switch desk {
    case 1: return n"CyberbaneCorpo-Desk-Legal";
    case 2: return n"CyberbaneCorpo-Desk-AssetRecovery";
    case 3: return n"CyberbaneCorpo-Desk-SpecialProjects";
    case 4: return n"CyberbaneCorpo-Desk-Accounting";
    case 5: return n"CyberbaneCorpo-Desk-RiskAssessment";
    case 6: return n"CyberbaneCorpo-Desk-InvestorRelations";
    case 7: return n"CyberbaneCorpo-Desk-HumanResources";
    case 8: return n"CyberbaneCorpo-Desk-Executive";
    default: return n"CyberbaneCorpo-Desk-ClientRelations";
  }
}

// A desk's text: every department's line carries its name (corpo.md 7).
public func CCDeskLine(desk: Int32, text: String) -> String {
  return CCTf(n"CyberbaneCorpo-Desk-Signed", [CCT(CCDeskNameKey(desk)), text]);
}

// ---- What a corporation files (corpo.md 6.2 and 15) -----------------------------------------------------------------
//
// Saved by number in the incident log: only ever add at the end.

public func CCIncidentStaffLost() -> Int32 = 1
public func CCIncidentCourierLost() -> Int32 = 2
public func CCIncidentSiteDispute() -> Int32 = 3
public func CCIncidentSettled() -> Int32 = 4
public func CCIncidentWorkDone() -> Int32 = 5
public func CCIncidentFormerStaff() -> Int32 = 6
public func CCIncidentNomad() -> Int32 = 7
public func CCIncidentCodeIssued() -> Int32 = 8
public func CCIncidentCodeRotated() -> Int32 = 9
public func CCIncidentShareholder() -> Int32 = 10
public func CCIncidentRivalSeat() -> Int32 = 11
public func CCIncidentWrittenOff() -> Int32 = 12
public func CCIncidentFilesLeaked() -> Int32 = 13
public func CCIncidentFilesReturned() -> Int32 = 14
public func CCIncidentTeamLost() -> Int32 = 15
public func CCIncidentBreach() -> Int32 = 16
public func CCIncidentServed() -> Int32 = 17
public func CCIncidentMeetingAccepted() -> Int32 = 18
public func CCIncidentMeetingRefused() -> Int32 = 19
public func CCIncidentBlackSite() -> Int32 = 20
public func CCIncidentRetainerBroken() -> Int32 = 21
public func CCIncidentContract() -> Int32 = 22
public func CCIncidentSqueeze() -> Int32 = 23
public func CCIncidentCheckpoint() -> Int32 = 24

// The incident in the corporation's own words, for Your File. {0} a count, {1} where.
public func CCIncidentKey(kind: Int32) -> CName {
  switch kind {
    case 1: return n"CyberbaneCorpo-File-StaffLost";
    case 2: return n"CyberbaneCorpo-File-CourierLost";
    case 3: return n"CyberbaneCorpo-File-SiteDispute";
    case 4: return n"CyberbaneCorpo-File-Settled";
    case 5: return n"CyberbaneCorpo-File-WorkDone";
    case 6: return n"CyberbaneCorpo-File-FormerStaff";
    case 7: return n"CyberbaneCorpo-File-Nomad";
    case 8: return n"CyberbaneCorpo-File-CodeIssued";
    case 9: return n"CyberbaneCorpo-File-CodeRotated";
    case 10: return n"CyberbaneCorpo-File-Shareholder";
    case 11: return n"CyberbaneCorpo-File-RivalSeat";
    case 12: return n"CyberbaneCorpo-File-WrittenOff";
    case 13: return n"CyberbaneCorpo-File-FilesLeaked";
    case 14: return n"CyberbaneCorpo-File-FilesReturned";
    case 15: return n"CyberbaneCorpo-File-TeamLost";
    case 16: return n"CyberbaneCorpo-File-Breach";
    case 17: return n"CyberbaneCorpo-File-Served";
    case 18: return n"CyberbaneCorpo-File-MeetingAccepted";
    case 19: return n"CyberbaneCorpo-File-MeetingRefused";
    case 20: return n"CyberbaneCorpo-File-BlackSite";
    case 21: return n"CyberbaneCorpo-File-RetainerBroken";
    case 22: return n"CyberbaneCorpo-File-Contract";
    case 23: return n"CyberbaneCorpo-File-Squeeze";
    case 24: return n"CyberbaneCorpo-File-Checkpoint";
    default: return n"CyberbaneCorpo-File-Unknown";
  }
}

// ---- Cyberbane's districts, as the corporations' files name them ----------------------------------------------------

// The city's districts, where Corpo's events may run (never the Badlands, which are MADMAX's).
public func CCCityDistricts() -> array<CName> {
  return [n"Watson", n"Westbrook", n"CityCenter", n"Heywood", n"SantoDomingo", n"Pacifica", n"Dogtown"];
}

public func CCDistrictKey(district: CName) -> CName {
  if Equals(district, n"Watson") { return n"CyberbaneCorpo-District-Watson"; }
  if Equals(district, n"Westbrook") { return n"CyberbaneCorpo-District-Westbrook"; }
  if Equals(district, n"CityCenter") { return n"CyberbaneCorpo-District-CityCenter"; }
  if Equals(district, n"Heywood") { return n"CyberbaneCorpo-District-Heywood"; }
  if Equals(district, n"SantoDomingo") { return n"CyberbaneCorpo-District-SantoDomingo"; }
  if Equals(district, n"Pacifica") { return n"CyberbaneCorpo-District-Pacifica"; }
  if Equals(district, n"Dogtown") { return n"CyberbaneCorpo-District-Dogtown"; }
  if Equals(district, n"Badlands") { return n"CyberbaneCorpo-District-Badlands"; }
  return n"CyberbaneCorpo-District-Unknown";
}

// ---- Cyberbane's factions, for the risk briefing ---------------------------------------------------------------------

public func CCTrackedFactions() -> array<CName> {
  return [n"TygerClaws", n"Maelstrom", n"Valentinos", n"SixthStreet", n"Animals", n"VoodooBoys", n"Scavengers", n"Mox",
          n"Barghest", n"Scrappers", n"Aldecaldos", n"Wraiths", n"Arasaka", n"Militech", n"KangTao"];
}
