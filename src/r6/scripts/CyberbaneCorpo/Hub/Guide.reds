module CyberbaneCorpo

// Corpo's chapter of the guide on Cyberbane's Hub (API level 8): a page for each part, with a button to its card where it
// has one. Cyberbane keeps the pages for the session, so they go in at every start. The words are in English.reds
// (DefineGuide).
public func CCGuide(game: GameInstance, l3: ref<CCLevel3Base>) -> Void {
  l3.GuidePage(game, n"CyberbaneCorpo-Guide-File", n"CyberbaneCorpo-Guide-File-Text", n"CCCorporations");
  l3.GuidePage(game, n"CyberbaneCorpo-Guide-Desks", n"CyberbaneCorpo-Guide-Desks-Text", n"CCCorporations");
  l3.GuidePage(game, n"CyberbaneCorpo-Guide-Invest", n"CyberbaneCorpo-Guide-Invest-Text", n"CCCorporations");
  l3.GuidePage(game, n"CyberbaneCorpo-Guide-Ground", n"CyberbaneCorpo-Guide-Ground-Text", n"");
  l3.GuidePage(game, n"CyberbaneCorpo-Guide-Payroll", n"CyberbaneCorpo-Guide-Payroll-Text", n"");
  l3.GuidePage(game, n"CyberbaneCorpo-Guide-Asset", n"CyberbaneCorpo-Guide-Asset-Text", n"");
  l3.GuidePage(game, n"CyberbaneCorpo-Guide-Burned", n"CyberbaneCorpo-Guide-Burned-Text", n"");
  l3.GuidePage(game, n"CyberbaneCorpo-Guide-Mods", n"CyberbaneCorpo-Guide-Mods-Text", n"");
}
