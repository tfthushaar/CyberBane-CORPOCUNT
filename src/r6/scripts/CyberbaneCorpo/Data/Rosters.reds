module CyberbaneCorpo

// Who and what Corpo's city events put in the world: the game's own records only (corpo.md 4), each checked against the
// game's TweakDB by script before it went in. People are generic combat records filed under their corporation's
// affiliation, never a story character's and never anyone filed as police; Biotechnica and Petrochem have no soldiers
// of their own, so their couriers ride with the game's hired corporate security. Cars are the ones Cyberbane already
// sends the corporations in.

// A corporation's ordinary security: the people Corpo puts at a site and in a courier's cars.
public func CCSecurity(corp: Int32) -> array<TweakDBID> {
  let c: array<TweakDBID>;
  if corp == CCCorpArasaka() {
    ArrayPush(c, t"Character.arasaka_ranger1_ranged2_masamune_ma");
    ArrayPush(c, t"Character.arasaka_security1_ranged1_shingen_ma");
    ArrayPush(c, t"Character.arasaka_ranger1_ranged2_shingen_wa");
    ArrayPush(c, t"Character.arasaka_soldier2_shotgun2_tactician_mah_rare");
    return c;
  }
  if corp == CCCorpMilitech() {
    ArrayPush(c, t"Character.militech_ranger2_ranged2_ajax_ma");
    ArrayPush(c, t"Character.militech_ranger1_ranged1_saratoga_ma");
    ArrayPush(c, t"Character.militech_ranger1_ranged1_lexington_ma");
    ArrayPush(c, t"Character.militech_enforcer2_shotgun2_tactician_mah_rare");
    return c;
  }
  if corp == CCCorpKangTao() {
    ArrayPush(c, t"Character.kangtao_ranger1_ranged2_dian_ma");
    ArrayPush(c, t"Character.kangtao_soldier2_shotgun2_zhuo_mah_rare");
    ArrayPush(c, t"Character.kangtao_ranger1_ranged2_dian_ma");
    return c;
  }
  // Hired security (Factions.UnaffiliatedCorpo), for the corporations with no soldiers.
  ArrayPush(c, t"Character.security_security2_ranged2_ajax_ma");
  ArrayPush(c, t"Character.security_guard1_ranged1_nue_wa");
  return c;
}

// The faction a corporation's people in the world are filed under: its own, or none for hired security, whose losses
// the corporation counts through the job itself rather than through Cyberbane's kill reports.
public func CCSecurityFaction(corp: Int32) -> CName {
  return CCCorpHasPeople(corp) ? CCCorpFaction(corp) : n"";
}

// A courier's car and its one escort.
public func CCCourierCars(corp: Int32) -> array<TweakDBID> {
  let v: array<TweakDBID>;
  if corp == CCCorpArasaka() {
    ArrayPush(v, t"Vehicle.v_standard2_villefort_cortes_arasaka");
    ArrayPush(v, t"Vehicle.cs_savable_villefort_columbus_arasaka");
    return v;
  }
  if corp == CCCorpMilitech() {
    ArrayPush(v, t"Vehicle.v_standard3_chevalier_emperor_militech");
    ArrayPush(v, t"Vehicle.v_standard3_militech_hellhound");
    return v;
  }
  if corp == CCCorpKangTao() {
    ArrayPush(v, t"Vehicle.cs_savable_villefort_cortes_kangtao");
    ArrayPush(v, t"Vehicle.cs_savable_villefort_columbus_kangtao");
    return v;
  }
  ArrayPush(v, t"Vehicle.cs_savable_villefort_cortes");
  ArrayPush(v, t"Vehicle.cs_savable_villefort_columbus");
  return v;
}

// City Freight's convoy (corpo.md 10.10): the corporation's van in the lead, its courier cars as escorts. The Behemoth
// stays MADMAX's and the Badlands': it is too big for the city's streets.
public func CCFreightCars(corp: Int32) -> array<TweakDBID> {
  let v: array<TweakDBID>;
  if corp == CCCorpArasaka() {
    ArrayPush(v, t"Vehicle.v_standard25_villefort_columbus_arasaka");
  } else {
    if corp == CCCorpMilitech() {
      ArrayPush(v, t"Vehicle.v_standard3_militech_hellhound");
    } else {
      if corp == CCCorpKangTao() {
        ArrayPush(v, t"Vehicle.v_standard25_villefort_columbus_kangtao");
      } else {
        ArrayPush(v, t"Vehicle.cs_savable_villefort_columbus");
      }
    }
  }
  let escorts = CCCourierCars(corp);
  for e in escorts {
    ArrayPush(v, e);
  }
  return v;
}

// ---- The response: who each department sends (corpo.md 6.3) -------------------------------------------------------

// One of the corporation's elites: an Asset Recovery team's lead, an Insurance Policy officer.
public func CCElite(corp: Int32) -> TweakDBID {
  if corp == CCCorpArasaka() { return t"Character.arasaka_cyborg_franged3_shingen_ma_elite"; }
  if corp == CCCorpMilitech() { return t"Character.militech_soldier3_shotgun3_crusher_mah_elite"; }
  if corp == CCCorpKangTao() { return t"Character.kangtao_soldier2_shotgun3_zhuo_mah_elite"; }
  return t"Character.security_officer_officer_nue_ma";
}

// Asset Recovery: an elite leading the corporation's own security.
public func CCRecoveryTeam(corp: Int32) -> array<TweakDBID> {
  let team: array<TweakDBID>;
  ArrayPush(team, CCElite(corp));
  let security = CCSecurity(corp);
  for r in security {
    ArrayPush(team, r);
  }
  return team;
}

// Special Projects: the corporation's elites, built like an apex squad by Cyberbane.
public func CCSpecialTeam(corp: Int32) -> array<TweakDBID> {
  let team: array<TweakDBID>;
  if corp == CCCorpArasaka() {
    ArrayPush(team, t"Character.arasaka_cyborg_franged3_shingen_ma_elite");
    ArrayPush(team, t"Character.arasaka_cyborg_fshotgun3_zhuo_ma_elite");
    ArrayPush(team, t"Character.arasaka_cyborg_grenadier3_yukimura_ma_elite");
    ArrayPush(team, t"Character.arasaka_netrunner_netrunner2_yukimura_wa_rare");
    return team;
  }
  if corp == CCCorpMilitech() {
    ArrayPush(team, t"Character.militech_soldier3_shotgun3_crusher_mah_elite");
    ArrayPush(team, t"Character.militech_enforcer3_gunner3_HMG_mb_elite");
    ArrayPush(team, t"Character.militech_strongarms_hmelee3_fists_mb_elite");
    ArrayPush(team, t"Character.militech_tech_grenadier2_omaha_ma_rare");
    return team;
  }
  ArrayPush(team, t"Character.kangtao_officer_grenadier3_mah_elite");
  ArrayPush(team, t"Character.kangtao_soldier2_shotgun3_zhuo_mah_elite");
  ArrayPush(team, t"Character.kangtao_soldier2_shotgun2_zhuo_mah_rare");
  ArrayPush(team, t"Character.kangtao_ranger1_ranged2_dian_ma");
  return team;
}

// The heavy asset at Black budget, people only: Arasaka's ninja pair, and for Militech and Kang Tao their heaviest
// elites. Their mechs and drones wait on Cyberbane taking machines into a group (L3-8).
public func CCHeavyAsset(corp: Int32) -> array<TweakDBID> {
  let heavy: array<TweakDBID>;
  if corp == CCCorpArasaka() {
    ArrayPush(heavy, t"Character.arasaka_ninja_fmelee3_katana_ma_elite");
    ArrayPush(heavy, t"Character.arasaka_ninja_fmelee3_mantis_wa_elite");
    return heavy;
  }
  if corp == CCCorpMilitech() {
    ArrayPush(heavy, t"Character.militech_enforcer3_gunner3_HMG_mb_elite");
    ArrayPush(heavy, t"Character.militech_strongarms_hmelee3_fists_mb_elite");
    return heavy;
  }
  ArrayPush(heavy, t"Character.kangtao_officer_grenadier3_mah_elite");
  ArrayPush(heavy, t"Character.kangtao_soldier2_shotgun3_zhuo_mah_elite");
  return heavy;
}

// A corporate officer: an executive's representative at a meeting, a whistleblower walking out with files.
public func CCOfficer() -> TweakDBID = t"Character.security_officer_officer_nue_ma"

// Who stands by a representative at a meeting.
public func CCBodyguards(corp: Int32) -> array<TweakDBID> {
  let guards: array<TweakDBID>;
  if corp == CCCorpArasaka() {
    ArrayPush(guards, t"Character.arasaka_bodyguard_ranged3_kenshin_mb_rare");
    return guards;
  }
  if corp == CCCorpMilitech() {
    ArrayPush(guards, t"Character.militech_enforcer2_shotgun2_tactician_mah_rare");
    return guards;
  }
  if corp == CCCorpKangTao() {
    ArrayPush(guards, t"Character.kangtao_soldier2_shotgun2_zhuo_mah_rare");
    return guards;
  }
  return CCSecurity(corp);
}

// Hired guns, for a whistleblower who can't use the company's.
public func CCHiredGuns() -> array<TweakDBID> {
  return CCSecurity(CCCorpBiotechnica());
}
