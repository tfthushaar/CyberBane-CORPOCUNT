module CyberbaneCorpo

// Corpo's titles, registered with Cyberbane once a launch (Core/Level3.reds) and won through Cyberbane's own unlock,
// which pays the Renown and spreads the word as for its own. A title is a position in this table: only add at the end.
// Ids never start with T_, which Cyberbane keeps for its own.

public func CCTitleRat() -> Int32 = 0
public func CCTitleBoard() -> Int32 = 1
public func CCTitleOwner() -> Int32 = 2
public func CCTitleNonGrata() -> Int32 = 3
public func CCTitleCouriers() -> Int32 = 4
public func CCTitleWhistle() -> Int32 = 5
public func CCTitleBadBusiness() -> Int32 = 6
// The Asset's (corpo.md 23.6).
public func CCTitleQuiet() -> Int32 = 7
public func CCTitleWetWork() -> Int32 = 8
public func CCTitleCompanyMan() -> Int32 = 9
public func CCTitleFreelance() -> Int32 = 10
public func CCTitleOtherAsset() -> Int32 = 11
public func CCTitleCount() -> Int32 = 12

public func CCTitleId(i: Int32) -> CName {
  switch i {
    case 0: return n"CC_COMPANY_RAT";
    case 1: return n"CC_ON_THE_BOARD";
    case 2: return n"CC_THE_OWNER";
    case 3: return n"CC_PERSONA_NON_GRATA";
    case 4: return n"CC_COURIER_HUNTER";
    case 5: return n"CC_WHISTLEBLOWERS_FRIEND";
    case 7: return n"CC_QUIET_PROFESSIONAL";
    case 8: return n"CC_WET_WORK";
    case 9: return n"CC_COMPANY_MAN";
    case 10: return n"CC_FREELANCE";
    case 11: return n"CC_THE_OTHER_ASSET";
    default: return n"CC_BAD_FOR_BUSINESS";
  }
}

public func CCTitleNameKey(i: Int32) -> CName {
  switch i {
    case 0: return n"CyberbaneCorpo-Title-Rat";
    case 1: return n"CyberbaneCorpo-Title-Board";
    case 2: return n"CyberbaneCorpo-Title-Owner";
    case 3: return n"CyberbaneCorpo-Title-NonGrata";
    case 4: return n"CyberbaneCorpo-Title-Couriers";
    case 5: return n"CyberbaneCorpo-Title-Whistle";
    case 7: return n"CyberbaneCorpo-Title-Quiet";
    case 8: return n"CyberbaneCorpo-Title-WetWork";
    case 9: return n"CyberbaneCorpo-Title-CompanyMan";
    case 10: return n"CyberbaneCorpo-Title-Freelance";
    case 11: return n"CyberbaneCorpo-Title-OtherAsset";
    default: return n"CyberbaneCorpo-Title-BadBusiness";
  }
}

// What it takes, shown on Cyberbane's Titles page before it is won.
public func CCTitleConditionKey(i: Int32) -> CName {
  switch i {
    case 0: return n"CyberbaneCorpo-Title-Rat-How";
    case 1: return n"CyberbaneCorpo-Title-Board-How";
    case 2: return n"CyberbaneCorpo-Title-Owner-How";
    case 3: return n"CyberbaneCorpo-Title-NonGrata-How";
    case 4: return n"CyberbaneCorpo-Title-Couriers-How";
    case 5: return n"CyberbaneCorpo-Title-Whistle-How";
    case 7: return n"CyberbaneCorpo-Title-Quiet-How";
    case 8: return n"CyberbaneCorpo-Title-WetWork-How";
    case 9: return n"CyberbaneCorpo-Title-CompanyMan-How";
    case 10: return n"CyberbaneCorpo-Title-Freelance-How";
    case 11: return n"CyberbaneCorpo-Title-OtherAsset-How";
    default: return n"CyberbaneCorpo-Title-BadBusiness-How";
  }
}

// What it does while V goes by it, in words; the numbers are beside its registration (Core/Level3.reds, Perks).
public func CCTitleEffectKey(i: Int32) -> CName {
  switch i {
    case 0: return n"CyberbaneCorpo-Title-Rat-Effect";
    case 1: return n"CyberbaneCorpo-Title-Board-Effect";
    case 2: return n"CyberbaneCorpo-Title-Owner-Effect";
    case 3: return n"CyberbaneCorpo-Title-NonGrata-Effect";
    case 4: return n"CyberbaneCorpo-Title-Couriers-Effect";
    case 5: return n"CyberbaneCorpo-Title-Whistle-Effect";
    case 7: return n"CyberbaneCorpo-Title-Quiet-Effect";
    case 8: return n"CyberbaneCorpo-Title-WetWork-Effect";
    case 9: return n"CyberbaneCorpo-Title-CompanyMan-Effect";
    case 10: return n"CyberbaneCorpo-Title-Freelance-Effect";
    case 11: return n"CyberbaneCorpo-Title-OtherAsset-Effect";
    default: return n"CyberbaneCorpo-Title-BadBusiness-Effect";
  }
}

// Couriers stopped, and whistleblowers let walk, for the titles that count them.
public func CCCouriersForTitle() -> Int32 = 5
public func CCSparedForTitle() -> Int32 = 3
