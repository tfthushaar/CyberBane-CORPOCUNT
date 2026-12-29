# Changelog

## 1.0.15 (29 December 2026)

**Changed**
- **(Experimental)** **Lift contracts, reworked.** Put the target down alive, then carry them to the client's car or walk
  on and let them catch up. The car's place is pinned as soon as they're down, and you get at least an hour to reach it.
  Carrying them needs Cyberbane 3.2.1.
- **Investing makes amends.** A corporation that's hostile to you takes your money too, unless it has sworn a vendetta. It's
  the quickest way back in with Arasaka after the Heist.

**Fixes**
- A Lift failed seconds after the target went down, and a second copy of them could stand beside the body (needs Cyberbane
  3.2.1).
- The target of a contract looked like any of the guards. They're now marked as your target (on the map too with Cyberbane
  3.2.1).
- The Insurance Policy officer left the moment they arrived (needs Cyberbane 3.2.1).
- The loot for finishing an Internship or accepting a meeting's offer could go missing if a story moment or a load came
  right then, or if another reward came straight after it. It now waits until it can be laid down.

**For translators:** new: `CyberbaneCorpo-Contract-Target`. Changed in English: `CyberbaneCorpo-Contract-PitchLift`,
`CyberbaneCorpo-Contract-LiftWalk`, `CyberbaneCorpo-Site-InvestNote`, `CyberbaneCorpo-Guide-Invest-Do` and
`CyberbaneCorpo-Guide-Asset-How`. `python tools/translate.py update` marks them.

## 1.0.14 (28 December 2026)

**New**
- **Careers, gate by gate.** Partner Net's Careers lists everything a corporation asks before it offers you work, and
  whether you meet it yet. Each corporation's file says in one line why no offer has come.
- **"Got work for me?"** Ask one of a corporation's guards. If you qualify, Human Resources writes at once; if not, the
  guard tells you why.
- **(Experimental)** **Skip Time for a contract.** With the intel package, waiting at the place for the target's hour,
  you're offered Skip Time to it. Needs Cyberbane 3.2.0.
- **(Experimental)** **Where a job stands, on the Hub.** A courier or freight run says when it's waiting at its start
  for you, held up and why, on the road, or in a fight. A contract says when the target is there, or held off the
  street. The convoy part needs Cyberbane 3.2.0.

**Changed**
- **The first offer comes within a game day** of meeting a corporation's requirements, instead of two days and a 30%
  chance every six hours after that.

**Fixes**
- Allied with a corporation, with a file worse than Noticed, you got no offer and no reason. Careers, the file and its
  guards now say why.

**For translators:** new lines: every `CyberbaneCorpo-Careers-` line, `CyberbaneCorpo-Talk-Work`, `-WorkYes`, `-WorkNo`,
`CyberbaneCorpo-File-Careers`, `CyberbaneCorpo-Hub-JobDue`, `CyberbaneCorpo-Asset-LineThere`, `-LineHeld` and
`CyberbaneCorpo-Contract-SkipWhy`. Changed in English: `CyberbaneCorpo-Guide-Payroll-Do`. Gone:
`CyberbaneCorpo-Site-CareersOpen`. `python tools/translate.py update` marks them.

## 1.0.13 (28 December 2026)

**Fixes**
- **(Experimental)** **No response teams on top of a fight you took a side in.** While you fight beside a side you chose,
  and for three minutes after, the corporations hold their teams back. A sit-down's other side kept getting team after
  team. Needs Cyberbane 3.1.1; with an older Cyberbane nothing changes.

## 1.0.12 (22 December 2026)

**New**
- **Invest in a corporation.** One that's neutral with you or better takes 10,000 eddies from you once a day and thinks
  better of you for it. The button is on its file in the Hub and on Partner Net.
- **(Experimental)** **Hire their security.** Arasaka, Militech and Kang Tao, when Friendly or Allied with you, send three
  of their own guards to a place near you, marked on your map. Talk to them and hire the ones you want into your crew, for
  10,000 eddies each, or 8,000 from an ally, who also sends better people. Needs Cyberbane 3.0.9.
- **More services on a file.** The Hub only ever showed three of them. Now the last button shows the rest.
- A chapter of its own in Cyberbane's new guide (Cyberbane 3.0.9).

**Fixes**
- **(Experimental)** **Jobs start when you get there.** Couriers and freight wait where they leave from until you come,
  as long as the job is open, instead of leaving on the hour without you. Contracts tell you when you're early, a target
  whose hour you don't know comes once you've waited a while, and skipping time to the hour no longer loses the job. A job
  interrupted by loading a save starts again.
- Partner Net breaks lines properly in Chinese, Japanese and Korean.

**Translators:** new lines: everything starting `CyberbaneCorpo-Guide-` (the guide: lines ending `-How`, `-Do`, `-Tips` and
`-Settings` are lists with one point a line, so keep every `\n`), `CyberbaneCorpo-Hire-`, `CyberbaneCorpo-Talk-Hire`,
`CyberbaneCorpo-Invest-`, `CyberbaneCorpo-History-Invested-` and `CyberbaneCorpo-History-Hired-`, and
`CyberbaneCorpo-Hub-ActInvest`, `Hub-ActHire`, `Hub-ActMore`, `Site-InvestNote`, `File-Invested`, `File-Hire`, `Pin-Hire`,
`Pin-HireLine`, `Contract-EarlyIntel`, `Contract-EarlyBlind` and `Contract-Stalled`.

## 1.0.11 (21 December 2026)

**New**
- **(Experimental)** Works with **Night City Exchange**, on its own or alongside NCSE. Shares you hold there in
  Arasaka, Militech, Kang Tao, Biotechnica or Petrochem count with the corporation by what they're worth: any holding
  makes you a retail investor, then 100,000 eddies minor, 500,000 significant, 2,500,000 a seat on the board and
  10,000,000 control. With both exchanges, the higher rung counts. Your file and the Investor Relations page show the
  holding and what the next rung takes, with a button to trade on Night City Exchange.

**Translators:** new lines `CyberbaneCorpo-File-Holding`, `File-HoldingAlso`, `Site-TradeNcx`, `Site-NextValue` and
`Site-LadderNcx`. Changed: `CyberbaneCorpo-Site-NoExchange` and `CyberbaneCorpo-Settings-Shares-Desc` now name both
exchanges.

## 1.0.10 (19 December 2026)

**New**
- **Titles that do something.** All twelve of the corporate titles now have their own effect while you wear them, shown on
  the Titles page. The Quiet Professional, for one, makes you harder for hunters to find and pays a little more on every job.

**Fixes**
- On setups where mod texts don't load, texts and the Hub now show real words instead of codes. The Mod Settings page itself
  can still show codes there (like CyberbaneCorpo-Settings-Enabled): that needs Codeware working.

**Translators:** `translate.py` now makes a file ready to translate, brings an old translation up to date and lists mistakes;
see "Translating" in the README. New lines: `CyberbaneCorpo-Title-Rat-Effect`, `Board-Effect`, `Owner-Effect`,
`NonGrata-Effect`, `Couriers-Effect`, `Whistle-Effect`, `Quiet-Effect`, `WetWork-Effect`, `CompanyMan-Effect`,
`Freelance-Effect`, `OtherAsset-Effect` and `BadBusiness-Effect`. `CyberbaneCorpo-Probe` stays as it is.

## 1.0.9 (17 December 2026)

**Fixes**
- A corporation no longer sends teams after you while you are on its internship or another of its programs (Kang Tao
  did, as soon as you accepted).
- A courier that never showed up while you waited at its marker: fixed in Cyberbane 3.0.5, so update both.

## 1.0.8 (14 December 2026)

**New**
- **(Experimental)** Works with **Arasaka Office Job**: if you have a job at Arasaka through that mod, Arasaka treats
  you as one of its own and sends nobody after you.

**Fixes**
- With Night City Stock Exchange installed, your shares no longer show as "none" for a while after loading a save,
  which also took away the perks of owning them.
- Loading a save or quitting to the menu while corporate teams, guards or a job were out no longer tries to remove
  them as the game unloads the world, a possible crash.

**Translators:** new lines CyberbaneCorpo-Layer-Staff, CyberbaneCorpo-Site-CareersStaff, CareersStaffProbation,
CareersStaffPending, CareersStaffFired, CareersStaffNoOffers and CyberbaneCorpo-Site-StakeReading.

## 1.0.7 (9 December 2026)

**Fixes**
- Freight convoys and couriers start when you're at the marker. They were let go as "not met at its start" seconds after
  they were due, with you standing right there. Best with Cyberbane 2.9.8, which holds a convoy at its start while you
  wait; on an older Cyberbane you now get six minutes instead of one.

## 1.0.6 (6 December 2026)

**Fixes**
- If you set a corporation (or a gang) to Allied, Friendly or Neutral under Cyberbane's **How gangs and corps see
  you**, it no longer sends security teams or cleanup crews after you, and puts no price on your head. Needs Cyberbane
  2.9.6.
- An executive's settlement is worked out from what you really owe the corporation, so accepting it can no longer make
  you its ally for life when you had set its stance by hand. A partner code is only issued once you have earned the
  corporation's friendship. Both need Cyberbane 2.9.6.
- **Report a competitor** no longer takes your money for a gang whose stance you set by hand: you get it back.
- An audit fines your crew what its fund actually holds, up to 3,000 eddies, and says how much. With an empty fund it
  says there was nothing to collect. It used to say 3,000 was taken when nothing was.
- The amounts the corporations quote and pay you follow Cyberbane's **How much Cyberbane pays**: courier and freight
  jobs, an executive's settlement, sold or returned files, the Retainer and the Internship show what you actually get.
  Amounts quoted in advance need Cyberbane 2.9.6.
- The main switch's description in Mod Settings no longer says the corporations' teams, their guards, the Internship
  and MADMAX support are missing.

**Translators:** one new line, CyberbaneCorpo-Audit-ConcludedEmpty; one changed, CyberbaneCorpo-Settings-Enabled-Desc.

## 1.0.5 (5 December 2026)

**Fixes**
- Bianca has work for you far more often, and asking a corporation for work on a day it has none brings her word sooner.

## 1.0.4 (4 December 2026)

**Fixes**
- Taking a Proxy contract by phone no longer charges you for intel it doesn't come with.
- "Pay to be forgotten" leaves your phone once the burn is over.
- Courier and freight offers wait a game hour for your answer, and one lost to a load is never held against your retainer.
- Couriers and freight are offered far more often.
- A lift waits for somebody to walk the researcher out instead of failing on the spot.
- Driving away from a sweep, a black site, an audit or a team no longer counts as beating them.
- Only your own kill closes a file or ends a burn.
- A price on your head comes down when your file does, and switching Corpo off takes its prices with it.

## 1.0.3 (3 December 2026)

**Fixes**
- A contract Bianca says is pinned now always shows on your map. If the pin couldn't go up the moment you took the
  job (map markers switched off just then, say), it stayed missing until you loaded a save; now it appears as soon as
  it can. The same goes for the client's car on a lift job.

## 1.0.2 (2 December 2026)

**Fixes**
- **Corpo no longer stops every script mod from loading on a Cyberbane older than 2.9.0.** 1.0.0 and 1.0.1 asked
  Cyberbane something only 2.9.0 can answer, so on Cyberbane 2.7.5 to 2.8.9 the game's scripts failed to compile: no
  talk, no texts, nothing happening, for every script mod. Corpo now runs on every Cyberbane from 2.7.5 as it says.
- City Center goes back to the corporations after you load a save, instead of showing nobody holding it until you
  restart the game.
- A contract taken late no longer names a time that has already come. An offer stays open for a while after Bianca
  pitches it; take it late and its hours now move back, so you always have the time a fresh offer gives you to get
  there. Intel squeezed out of the target's people no longer names an hour that has passed either.
- A courier or freight job can no longer be taken after it has set off. Its question closes once the convoy leaves too
  soon for you to reach it, and a late yes is told the offer lapsed, instead of a job that was already lost.

## 1.0.1 (2 December 2026)

**Fixes**
- A courier or freight convoy could appear on a footbridge, an overpass or a raised walkway, where no car can drive.
  Cyberbane puts a convoy's cars on the walkable ground near where the convoy is, and the game gives scripts no way to
  tell a road from a walkway, so Corpo now checks a convoy's start itself: it only starts one where the ground around
  the start, and a little way along its route, is all on one level. A convoy you don't meet where it leaves is now let
  go, instead of appearing wherever it had got to.

## 1.0.0 (1 December 2026)

Built on Cyberbane 2.9.0 (API level 6); still runs on Cyberbane from 2.7.5, doing as much as each version allows.

**The Asset: V as a corporate hitman (Cyberbane 2.9.0)**
- Bianca V, the corporations' middleman, pitches contracts; the client's own line takes your answer (take it, take it
  with the intel package, give it to your crew, pass), and Partner Net and the Hub carry the same choice.
- Six kinds: Quiet One, Message, Accident, Lift, Sweep and Proxy, judged on Cyberbane's own kill report (seen or not, the
  method, killed or put down). The target goes on the health bar and the place on the map.
- Bianca's trust, a ledger of your last ten contracts, heat with the target's corporation, targets who get away as
  Rivals still wanted at half the fee (and at rank 3 holding a black site), rival corporations' Assets, the burn notice
  and paying to be forgotten, crew jobs, and corporations poaching your crew.
- Five new titles: The Quiet Professional, Wet Work, Company Man, Freelance and The Other Asset.

**Corporate ground**
- Guard posts at the corporations' places (Cyberbane 2.8.3): squeeze a guard for the partner code, take a Mandated Break
  as an intern and hear what the guards know (it can turn into a whistleblower job), and be greeted as a director.
- Checkpoints (Cyberbane 2.8.3): at Liability a corporation's post stands as a checkpoint; pay the inspection fee, go
  round, walk through and be reported, or fight.
- Audits (Cyberbane 2.9.0): a crew holding Watson, Santo Domingo or Westbrook gets its corners swept by the corporation
  whose place is there; stop it, or the crew is fined.
- Cleanup (Cyberbane 2.8.1): kill a corporation's people on its own ground and it sends a cleanup crew to the scene.
- City Center held by the corporations on Cyberbane's turf map (Cyberbane 2.9.0); contracts there pay more.
- Scanning, squeezing or standing over a corporation's people can turn up the partner code, or a target's hour.

**More work and more service**
- City Freight: once you are infamous, a rival's armoured van crosses the city between corporate places; stop it for
  pay and its cargo, which you sell on the street (Cyberbane 2.9.0).
- Report a competitor (Cyberbane 2.8.1): with a partner code, pay a corporation to lean on the gang giving you the most
  trouble; it keeps its distance for three days.
- An executive you spare after refusing their settlement comes back as one of your Rivals (Cyberbane 2.9.0).

**Better with Cyberbane 2.8.3 and 2.9.0**
- The Insurance Policy officer is a real bodyguard who follows you and leaves when the hunt ends.
- A question waiting on your phone is taken back when you settle the same matter on Partner Net or the Hub, so you are
  never charged twice; on older Cyberbane the price is paid back as before.
- Biotechnica and Petrochem leave Cyberbane's Gangs list while Partner Net shows them.
- Files fade twice as fast while you lie low on your home ground. A whistleblower you let walk may come back as a Rival.
  Black sites cleared and Messages delivered make the street's headlines.

**With MADMAX**
- Corpo never tries to poach your Aldecaldo or Wraith kin, never holds the Badlands, and keeps its strongholds in the
  city. All of Corpo makes at most one offer you didn't ask for each in-game hour, and nothing unasked while the story
  has the stage.

**Translations**
- A translation installs as a download of its own (`CyberbaneCorpoText_<language>`), the way Cyberbane's do; numbers and
  lists follow the language. See README, "Translating".

**Fixes**
- Selling or returning a whistleblower's files now ends both corporations' questions about them.
- An executive's meeting offer waits while the story holds Cyberbane's clocks.

**Settings**
- New: The Asset, Guard posts at corporate places, City Center is corporate ground, City freight, Audits of your
  crew, Checkpoints.

## 0.1.0 (27 November 2026)

The first release. Needs Cyberbane 2.7.5 or later; the parts marked 2.8.1 need Cyberbane 2.8.1 or later.

**Your file**
- Arasaka, Militech, Kang Tao, Biotechnica and Petrochem each keep a file on what you cost them, from Nobody to Black
  budget. It grows with their people you kill (elites and officers count for more), their couriers you stop and their
  sites you take, and fades while you stay out of their way.
- The file moves from desk to desk as it grows: Client Relations, Legal, Asset Recovery, Special Projects. Nobody above
  Client Relations takes an interest before Street Cred 30.
- A Corpo starts with a file at Arasaka, a Nomad starts noticed by every corporation.
- Biotechnica and Petrochem join Cyberbane as corporations.

**What they send (2.8.1)**
- From Liability a corporation sends its own security after you, from Termination its Special Projects team, and at
  Black budget the heavy asset with it. Cyberbane's own crews for that corporation stand down meanwhile.
- From Flagged, Legal puts a price on your head through Cyberbane's bounty.
- City Center's shops charge you more for each corporation with a file on you.

**Customer service**
- Each corporation has its own line on your phone. Settle the account to bring your file down a tier and ease their
  hostility; with a partner code, ask for work or a risk briefing. A briefing now names who has a price on you.
- A corporation issues you its partner code once it counts you as Friendly.

**Working for them (2.8.1)**
- The Temporary Internship Program: seven days, paid on completion, with an Insurance Policy officer when someone else
  comes for you.
- The Retainer, for allies with a clean file: a week on call, paid up front.
- Severance: resign through Human Resources, and an exit interview team comes a day later.

**Work in the city**
- Data couriers: stop a rival's courier crossing the city.
- Hostile takeovers: two corporations' security fight over a site near you, and you choose a side (2.8.1).
- Whistleblowers (2.8.1): take a rival's files from a fleeing officer, then sell them or send them back.
- Black sites: once a file reaches Termination, a rival tells you where that corporation keeps a guarded prototype.
- Executive meetings (2.8.1): beat enough of a corporation's teams and an executive offers a settlement in the Badlands.

**Stock and the board (with NCSE)**
- The stock you hold in a corporation through NCSE, Night City Stock Exchange and Wire, changes how it treats you, from
  a slower-growing file at 1% up to a seat on the board at 20% and control at 50%.

**Partner Net (with the Browser Extension Framework)**
- The corporations' extranet on every computer's browser: a directory, and for each corporation its dossier on you,
  every desk service as a button, Careers and Investor Relations. With it, Your File leaves the Hub unless you keep it.

**On the Hub**
- **The Corporations** on the Gangs page, and **Your File** (without Partner Net), a card for each corporation with its
  dossier on you and buttons for its services.
- Seven titles (2.8.1).

**With MADMAX (2.8.1)**
- A corporate convoy you break in the Badlands, a black box you sell, give away or send back, a border run and a field
  crew you break up all reach that corporation's file, each with a line in your History. MADMAX hears how high each file
  is, when you settle one, when an executive meets you in the Badlands, when you are interning, and when a corporation's
  files walk out of the city.

**Settings**
- A page of its own under Mod Settings, **CyberBane Corpo**.
