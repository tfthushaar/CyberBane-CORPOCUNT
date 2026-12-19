module CyberbaneCorpo

import Codeware.Localization.*

// Corpo's text, through Codeware's localization: a provider of its own with its own keys (CyberbaneCorpo-<Area>-<Id>),
// so it never writes over Cyberbane's or MADMAX's. The game's lookup is shared, which is how Cyberbane's Hub, History and
// phone show Corpo's lines from the keys Corpo hands them.
//
// English is in Localization/en-us/English.reds and is the fallback for every language. Any other language is a
// translator's own download: a package class whose name ends in CyberbaneCorpoText_<language> (de_de, fr_fr, pt_br...),
// found here by its name, so a translation needs nothing changed in Corpo and survives every update (README,
// "Translating"). A line a translation lacks shows in English.

public class CCLocalizationProvider extends ModLocalizationProvider {
  // Built once a session each: Codeware asks for a package more than once.
  private let m_english: ref<ModLocalizationPackage>;
  private let m_languages: array<CName>;
  private let m_packages: array<ref<ModLocalizationPackage>>;
  private let m_checked: Bool;

  public func GetPackage(language: CName) -> ref<ModLocalizationPackage> {
    if !this.m_checked {
      this.m_checked = true;
      CCCheckTranslations();
    }
    if Equals(language, n"en-us") {
      if !IsDefined(this.m_english) {
        this.m_english = new CCLocalizationEnUs();
      }
      return this.m_english;
    }
    let i = 0;
    while i < Min(ArraySize(this.m_languages), ArraySize(this.m_packages)) {
      if Equals(this.m_languages[i], language) {
        return this.m_packages[i];
      }
      i += 1;
    }
    // Null for a language nobody translated: Codeware falls back to English.
    let found = CCTranslationFor(language, false);
    ArrayPush(this.m_languages, language);
    ArrayPush(this.m_packages, found);
    return found;
  }

  public func GetFallback() -> CName {
    return n"en-us";
  }
}

// A line without asking the game (CCT, when the game hands back nothing at all: on a setup whose mod texts never
// load the player read keys instead of words). Codeware's own table first, which holds the player's language and is
// filled by script even when the game's lookup is not (GetText answers the key itself for a key it lacks), then this
// mod's English, read from its own package, built once a launch and kept. "" for a key the English does not have.
public func CCOwnText(key: CName) -> String {
  let k = NameToString(key);
  let ls = LocalizationSystem.GetInstance(GetGameInstance());
  if IsDefined(ls) {
    let own = ls.GetText(k);
    if StrLen(own) > 0 && NotEquals(own, k) {
      return own;
    }
  }
  let pack = CCEnglishPack();
  if !IsDefined(pack) {
    return "";
  }
  let entries = pack.GetEntries(EntryType.Interface);
  let entry = IsDefined(entries) ? entries.Get(LocalizationEntry.Hash(k)) as LocalizationEntry : null;
  return IsDefined(entry) ? entry.GetVariant(PlayerGender.Default) : "";
}

// This mod's English package, built once a launch when first needed and kept (null during a world transition).
func CCEnglishPack() -> ref<ModLocalizationPackage> {
  let launch = CCLaunch.Get();
  if !IsDefined(launch) {
    return null;
  }
  let pack = launch.englishPack as ModLocalizationPackage;
  if !IsDefined(pack) {
    pack = new CCLocalizationEnUs();
    launch.englishPack = pack;
  }
  return pack;
}

// What a translator needs after an update, in the log as their package loads: how much of the English it covers, the
// lines still in English, keys the English does not have (misspelt, or lines Corpo dropped), and lines that lost
// or gained a numbered slot, where a name or a number would go missing or {1} show as it is. The full lists:
// tools/translate.py check.
func CCTranslationReport(language: CName, pkg: ref<ModLocalizationPackage>) -> Void {
  let english = CCEnglishPack();
  if !IsDefined(english) || !IsDefined(pkg) {
    return;
  }
  let ours = english.GetEntries(EntryType.Interface);
  let theirs = pkg.GetEntries(EntryType.Interface);
  if !IsDefined(ours) || !IsDefined(theirs) {
    return;
  }
  let lang = NameToString(language);
  let total = 0;
  let missing = 0;
  let missingList = "";
  let slots = 0;
  let slotList = "";
  let englishLines = english.GetEntriesList(EntryType.Interface);   // a local, never a temporary (crash rules)
  for value in englishLines {
    let e = value as LocalizationEntry;
    if IsDefined(e) {
      total += 1;
      let hash = LocalizationEntry.Hash(e.GetKey());
      if !theirs.KeyExist(hash) {
        missing += 1;
        if missing <= 25 {
          missingList += (missing > 1 ? ", " : "") + e.GetKey();
        }
      } else {
        let t = theirs.Get(hash) as LocalizationEntry;
        let gap = "";
        if IsDefined(t) {
          gap = CCSlotGap(e.GetVariant(PlayerGender.Default), t.GetVariant(PlayerGender.Female));
          if StrLen(gap) == 0 {
            gap = CCSlotGap(e.GetVariant(PlayerGender.Default), t.GetVariant(PlayerGender.Male));
          }
        }
        if StrLen(gap) > 0 {
          slots += 1;
          if slots <= 25 {
            slotList += (slots > 1 ? ", " : "") + e.GetKey() + " (" + gap + ")";
          }
        }
      }
    }
  }
  let extra = 0;
  let extraList = "";
  let theirLines = pkg.GetEntriesList(EntryType.Interface);
  for value in theirLines {
    let t = value as LocalizationEntry;
    if IsDefined(t) && !ours.KeyExist(LocalizationEntry.Hash(t.GetKey())) {
      extra += 1;
      if extra <= 25 {
        extraList += (extra > 1 ? ", " : "") + t.GetKey();
      }
    }
  }
  CCLog.Info(s"\(lang): \(total - missing) of \(total) lines translated, \(missing) still in English.");
  if missing > 0 {
    CCLog.Info(s"\(lang), still in English\(missing > 25 ? " (the first 25)" : ""): \(missingList)");
  }
  if extra > 0 {
    CCLog.Info(s"\(lang), \(extra) keys Corpo does not have (misspelt, or lines it dropped)\(extra > 25 ? ", the first 25" : ""): \(extraList)");
  }
  if slots > 0 {
    CCLog.Info(s"\(lang), \(slots) lines whose numbered slots differ from the English\(slots > 25 ? ", the first 25" : ""): \(slotList)");
  }
}

// The numbered slots ({0} to {9}) one line has and the other does not, as "{1} {2}"; "" when they match.
func CCSlotGap(english: String, theirs: String) -> String {
  let out = "";
  let i = 0;
  while i < 10 {
    let mark = "{" + IntToString(i) + "}";
    if NotEquals(StrContains(english, mark), StrContains(theirs, mark)) {
      out += (StrLen(out) > 0 ? " " : "") + mark;
    }
    i += 1;
  }
  return out;
}

// Is the game not handing mods their texts at all? Asked of a line every language has, once V is in the world (before
// the game's localization has loaded the answer is empty everywhere). Settled once a launch either way.
public func CCTextsDown() -> Bool {
  let launch = CCLaunch.Get();
  if !IsDefined(launch) {
    return false;
  }
  if launch.locState == 0 {
    if StrLen(GetLocalizedTextByKey(n"CyberbaneCorpo-Probe")) > 0 {
      launch.locState = 1;
    } else {
      let player = GetPlayer(GetGameInstance());
      if IsDefined(player) && player.IsAttached() {
        launch.locState = 2;
        FTLog("[CORPO] The game is not handing mods their texts: lines are read from Codeware's table, or the English.");
      }
    }
  }
  return launch.locState == 2;
}

// The class name a translation for this language ends in: CyberbaneCorpoText_de_de for de-de.
public func CCTranslationName(language: CName) -> String {
  return "CyberbaneCorpoText_" + StrReplaceAll(NameToString(language), "-", "_");
}

// The installed translation for a language, or nothing. `quiet` keeps the log out of it (the check below).
func CCTranslationFor(language: CName, quiet: Bool) -> ref<ModLocalizationPackage> {
  let wanted = CCTranslationName(language);
  let classes = Reflection.GetDerivedClasses(n"Codeware.Localization.ModLocalizationPackage");
  if ArraySize(classes) == 0 {
    classes = Reflection.GetDerivedClasses(n"ModLocalizationPackage");
  }
  for cls in classes {
    if IsDefined(cls) && !cls.IsAbstract() && !cls.IsNative() && StrEndsWith(NameToString(cls.GetName()), wanted) {
      // `as` checks the made object's real class when it runs; scc may call the cast one that cannot succeed, since
      // MakeHandle is declared as handing back an ISerializable. CCCheckTranslations proves it works once a launch.
      let made = cls.MakeHandle() as ModLocalizationPackage;
      if !quiet {
        CCLog.Info(IsDefined(made) ? s"Translation for \(NameToString(language)) loaded from \(NameToString(cls.GetName()))."
                                   : s"Translation \(NameToString(cls.GetName())) was found for \(NameToString(language)) but could not be made, so English stays.");
      }
      if IsDefined(made) {
        if !quiet {
          CCTranslationReport(language, made);
        }
        return made;
      }
    }
  }
  return null;
}

// Once a launch: Corpo's own one-line package is made the way a translation is, so the log tells a translator whether
// translations can load on this install before anybody has shipped one.
func CCCheckTranslations() -> Void {
  CCLog.Info(IsDefined(CCTranslationFor(n"cc-check", true))
             ? "Translations can load here: Corpo's test package was made the way a translation is."
             : "Translations cannot load here: Corpo's test package could not be made. Please report this with your log.");
}

public class CyberbaneCorpoText_cc_check extends ModLocalizationPackage {
  protected func DefineTexts() -> Void {
    this.Text("CyberbaneCorpo-LoaderCheck", "ok");
  }
}
