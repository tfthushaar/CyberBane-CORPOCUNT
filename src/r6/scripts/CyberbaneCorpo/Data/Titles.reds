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
public func CCTitleCount() -> Int32 = 7

public func CCTitleId(i: Int32) -> CName {
  switch i {
    case 0: return n"CC_COMPANY_RAT";
    case 1: return n"CC_ON_THE_BOARD";
    case 2: return n"CC_THE_OWNER";
    case 3: return n"CC_PERSONA_NON_GRATA";
    case 4: return n"CC_COURIER_HUNTER";
    case 5: return n"CC_WHISTLEBLOWERS_FRIEND";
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
    default: return n"CyberbaneCorpo-Title-BadBusiness-How";
  }
}

// Couriers stopped, and whistleblowers let walk, for the titles that count them.
public func CCCouriersForTitle() -> Int32 = 5
public func CCSparedForTitle() -> Int32 = 3
