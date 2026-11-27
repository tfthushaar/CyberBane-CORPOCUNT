module CyberbaneCorpo

import Codeware.Localization.*

// Corpo's text, through Codeware's localization: a provider of its own with its own keys (CyberbaneCorpo-<Area>-<Id>),
// so it never writes over Cyberbane's or MADMAX's. The game's lookup is shared, which is how Cyberbane's Hub, History and
// phone show Corpo's lines from the keys Corpo hands them.
//
// English only for now, and the fallback for every language: a key a later translation lacks shows in English.

public class CCLocalizationProvider extends ModLocalizationProvider {
  private let m_english: ref<ModLocalizationPackage>;

  public func GetPackage(language: CName) -> ref<ModLocalizationPackage> {
    if !IsDefined(this.m_english) {
      this.m_english = new CCLocalizationEnUs();
    }
    return this.m_english;
  }

  public func GetFallback() -> CName {
    return n"en-us";
  }
}
