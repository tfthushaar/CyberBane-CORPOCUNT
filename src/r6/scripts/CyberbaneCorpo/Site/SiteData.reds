module CyberbaneCorpo

// What the Partner Net site shows, as plain data. The Hub builds it on Cyberbane's settled tick (Hub/Hub.reds,
// BuildSite), the site only draws it (Site/Site.reds), and buttons go back through CCCoreBase.SiteAct to be done on the
// next tick. So nothing in the browser's own events reads Cyberbane or touches the world. This file names nothing of
// Cyberbane's or of the browser framework's, so it always compiles.

public class CCSiteCorp {
  public let corp: Int32;
  public let on: Bool;
  public let name: String;
  // The file's tier, for the colour its status is drawn in.
  public let tier: Int32;
  public let status: String;
  public let posture: String;
  public let stake: String;
  public let shareTier: Int32;
  // Short flags for the directory: a price on V, a team out, an offer or a meeting waiting, files held.
  public let alerts: array<String>;
  public let file: array<String>;
  public let incidents: array<String>;
  public let brief: String;
  // The desks' services on offer now, labelled, and what each one does, in step.
  public let labels: array<String>;
  public let acts: array<Int32>;
  public let careers: array<String>;
  // What each rung of stock brings, from a retail holding (index 0) to control (index 4).
  public let perks: array<String>;
  // Under them, with Night City Exchange installed: its rungs by worth.
  public let ladderNote: String;
  public let next: String;
  public let directive: String;
  // Under the button to put money into it: how often, and what it does.
  public let investNote: String;
}

public class CCSiteData {
  public let corps: array<ref<CCSiteCorp>>;
  public let contract: String;
  public let done: String;
  public let program: String;
  // The Asset's lines: the contract, Bianca's trust and the ledger, targets still wanted, a burn, a poaching offer.
  public let asset: array<String>;
  public let ncse: Bool;
  public let ncx: Bool;
}

// Every service a page lists: the site has room for them all (the Hub's card shows a few at a time).
public func CCSiteMostActs() -> Int32 = 16

// The site's addresses, in the game's own style.
public func CCSiteRoot() -> String = "NETdir://partners.net"

public func CCSiteCorpAddress(corp: Int32) -> String {
  return CCSiteRoot() + "/" + StrLower(CCCorpSuffix(corp));
}

// A corporation's portal has four pages.
public func CCSiteTabFile() -> Int32 = 0
public func CCSiteTabServices() -> Int32 = 1
public func CCSiteTabCareers() -> Int32 = 2
public func CCSiteTabInvestors() -> Int32 = 3
public func CCSiteTabs() -> Int32 = 4

public func CCSiteTabSlug(tab: Int32) -> String {
  switch tab {
    case 1: return "services";
    case 2: return "careers";
    case 3: return "investors";
    default: return "file";
  }
}

public func CCSiteTabKey(tab: Int32) -> CName {
  switch tab {
    case 1: return n"CyberbaneCorpo-Site-TabServices";
    case 2: return n"CyberbaneCorpo-Site-TabCareers";
    case 3: return n"CyberbaneCorpo-Site-TabInvestors";
    default: return n"CyberbaneCorpo-Site-TabFile";
  }
}

public func CCSiteTabAddress(corp: Int32, tab: Int32) -> String {
  return CCSiteCorpAddress(corp) + "/" + CCSiteTabSlug(tab);
}

// The corporation a portal's address names, -1 for the directory.
public func CCSiteCorpOf(address: String) -> Int32 {
  let i = 0;
  while i < CCCorpCount() {
    if StrBeginsWith(address, CCSiteCorpAddress(i)) {
      return i;
    }
    i += 1;
  }
  return -1;
}

// The page of a portal an address names: its file page when it names none.
public func CCSiteTabOf(address: String, corp: Int32) -> Int32 {
  let tab = 1;
  while tab < CCSiteTabs() {
    if StrBeginsWith(address, CCSiteTabAddress(corp, tab)) {
      return tab;
    }
    tab += 1;
  }
  return CCSiteTabFile();
}

// NCSE's exchange on the same browser (its README's address), for Investor Relations' link.
public func CCNcseAddress() -> String = "NETdir://ncse.exchange"
// Night City Exchange's, the same way (its site's address).
public func CCNcxAddress() -> String = "NETdir://ncx.exchange"

// How wide a text is drawn, in Latin letters: a Chinese, Japanese or Korean letter (three bytes or more in the game's
// text) takes two, any other one. The game's own string length counts bytes.
public func CCTextWidth(text: String) -> Int32 {
  let letters = UTF8StrLen(text);
  if letters == StrLen(text) {
    return letters;
  }
  let wide = 0;
  let i = 0;
  while i < letters {
    if StrLen(UTF8StrMid(text, i, 1)) > 2 {
      wide += 1;
    }
    i += 1;
  }
  return letters + wide;
}

// A text split into lines at most `width` Latin letters wide: the page's text is placed by hand, so it is wrapped by hand
// too. At spaces, and a word too long for a line of its own (Chinese is written without spaces) at a letter.
public func CCWrap(text: String, width: Int32) -> array<String> {
  let out: array<String>;
  let words = StrSplit(text, " ");
  let line = "";
  for w in words {
    let gap = StrLen(line) > 0 ? 1 : 0;
    if CCTextWidth(line) + gap + CCTextWidth(w) <= width {
      line = gap > 0 ? line + " " + w : w;
    } else {
      if CCTextWidth(w) <= width {
        if gap > 0 {
          ArrayPush(out, line);
        }
        line = w;
      } else {
        line = CCWrapLetters(out, gap > 0 ? line + " " : "", w, width);
      }
    }
  }
  if StrLen(line) > 0 {
    ArrayPush(out, line);
  }
  return out;
}

// One long word laid on from `line`, letter by letter; full lines go to `lines`, what is left is handed back. A line never
// starts with a full stop, a comma or a closing bracket.
public func CCWrapLetters(out lines: array<String>, line: String, word: String, width: Int32) -> String {
  let at = line;
  let wide = CCTextWidth(line);
  let n = UTF8StrLen(word);
  let i = 0;
  while i < n {
    let letter = UTF8StrMid(word, i, 1);
    let w = StrLen(letter) > 2 ? 2 : 1;
    if wide + w > width && !CCClosingMark(letter) {
      ArrayPush(lines, at);
      at = "";
      wide = 0;
    }
    at += letter;
    wide += w;
    i += 1;
  }
  return at;
}

public func CCClosingMark(letter: String) -> Bool {
  let marks = [",", ".", "!", "?", ";", ":", ")", "\u{ff0c}", "\u{3002}", "\u{ff01}", "\u{ff1f}", "\u{ff1b}", "\u{ff1a}", "\u{ff09}",
               "\u{3001}", "\u{300d}", "\u{300f}", "\u{201d}"];
  return ArrayContains(marks, letter);
}

// Each corporation's colour on its portal: Arasaka's red, Militech's olive, Kang Tao's gold, Biotechnica's green and
// Petrochem's orange.
public func CCCorpColour(corp: Int32) -> HDRColor {
  switch corp {
    case 0: return new HDRColor(0.92, 0.18, 0.2, 1.0);
    case 1: return new HDRColor(0.62, 0.68, 0.38, 1.0);
    case 2: return new HDRColor(0.98, 0.76, 0.28, 1.0);
    case 3: return new HDRColor(0.36, 0.86, 0.46, 1.0);
    default: return new HDRColor(1.0, 0.56, 0.18, 1.0);
  }
}

// A file's tier as the site colours it, the way the Hub's cards do: grey with no file, cyan while Client Relations has
// it, amber with Legal and Asset Recovery, red with Special Projects.
public func CCSiteTierColour(tier: Int32) -> HDRColor {
  if tier >= CCTierTermination() { return new HDRColor(1.0, 0.33, 0.3, 1.0); }
  if tier >= CCTierFlagged() { return new HDRColor(1.0, 0.72, 0.26, 1.0); }
  if tier >= CCTierNoticed() { return new HDRColor(0.37, 0.96, 0.97, 1.0); }
  return new HDRColor(0.55, 0.6, 0.66, 1.0);
}
