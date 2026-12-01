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
