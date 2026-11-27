# CyberBane - Corpo Expansion

An expansion for [Cyberbane](https://github.com/tfthushaar/CyberBane) that turns Night City's corporations into
institutions. Arasaka, Militech, Kang Tao, Biotechnica and Petrochem each keep a file on what you cost them. Their
departments write to you as the file grows, their customer service lines answer when you text back, and when the file
gets too thick they send their own people. They also hire you, pay you, and, if you buy enough of their stock, give you
a seat on the board.

**Version 0.1.0**, the first release. Needs **Cyberbane 2.7.5** or later; most of what is below needs **Cyberbane
2.8.1** or later, and each part says so. Works on Cyberpunk 2077 **2.5** and **2.31**, like Cyberbane. What changed in
each version: [CHANGELOG.md](CHANGELOG.md).

## What it does

### Your file

- **A file at every corporation**, from Nobody through Noticed, Flagged, Liability and Termination to Black budget. It
  grows when you kill their people (their elites and officers count for more), stop their couriers or take a site from
  them, and it fades while you stay out of their way. Their standing with you is Cyberbane's and moves on its own, so a
  corporation can rate you as a contractor and still have a thick file on you after a bad week.
- **Departments.** A small file is Client Relations' business. As it grows it moves to Legal, then Asset Recovery, then
  Special Projects, and each desk writes in its own voice when it takes your file over. Nobody above Client Relations
  takes an interest in you before your Street Cred reaches 30.
- **Where you came from counts.** A Corpo starts with a file at Arasaka, and Militech or Kang Tao has an early job for
  you once your name is known. A Nomad starts noticed by every corporation. A Street Kid starts with no file anywhere.
- **Biotechnica and Petrochem** join Cyberbane as corporations. They have no soldiers of their own in the city, so their
  couriers ride with hired security, and they offer you work against each other.

### What they send (Cyberbane 2.8.1)

- **Their own security.** Once a file reaches Liability the corporation sends its own team after you, and from
  Termination its Special Projects people; at Black budget the heavy asset comes with them. Cyberbane's own crews for
  that corporation stand down meanwhile. Beat enough of their teams and they think again.
- **A price on your head.** From Flagged, Legal puts a price on you through Cyberbane's own bounty, and takes it down
  when the file drops.
- **Dearer in City Center.** City Center's shops charge you a little more for each corporation with a file on you.

### Customer service

Each corporation has its own line on your phone: Arasaka Client Relations, Militech Partner Support, Kang Tao Customer
Care, Biotechnica Grower Services and Petrochem Partner Desk. When they text you, you can answer:

- **Settle the account.** Pay to bring your file down a tier. The price grows with the file. Settling also eases a
  corporation's hostility towards you, never past neutral. Arasaka does not settle once your file reaches Termination.
- **Request work** and **Ask about threats**, once you hold that corporation's partner code. A risk briefing tells you
  who is hostile to you, which of your Rivals are still breathing, who has a price on you, and what the other
  corporations have on you.
- **The partner code** comes once a corporation counts you as Friendly. It makes settling cheaper, and opens work on
  request and risk briefings. It is rotated if your file with them gets as far as Liability.

### Working for them (Cyberbane 2.8.1)

- **The Temporary Internship Program.** Seven days with a corporation, paid on completion. Human Resources asks things
  of you now and then, harming their staff is a breach of contract, and every gang that knows your name sits a little
  colder while you wear the badge. Your Insurance Policy sends an officer when someone else comes for you.
- **The Retainer**, for those a corporation counts as allies with a clean file: a week on call, paid up front. Leave two
  calls unanswered and it ends, with a note on your file.
- **Severance.** Resign through Human Resources and there is no breach, but an exit interview team comes a day later.

### Work in the city

One job at a time, never in the Badlands except where it says so:

- **Data couriers.** A corporation pays you to stop a rival's courier crossing the city. Be where it leaves from when it
  leaves, and stop it before it gets where it is going.
- **Hostile takeovers.** Two corporations' security fight over a site near you, and you choose a side (before Cyberbane
  2.8.1, the side that asked you). Help it hold the
  site and it thinks better of you, while the other side's file on you grows. It happens whether you come or not.
- **Whistleblowers** (Cyberbane 2.8.1). A corporation whose partner code you hold tips you off to a rival's officer
  walking out with files. Take the files and sell them to the highest bidder, or send them back to their owner. Or let
  the whistleblower go.
- **Black sites.** When a corporation's file on you reaches Termination, a rival tells you where it keeps a guarded site
  with a prototype inside.
- **Executive meetings** (Cyberbane 2.8.1). Beat enough of a corporation's teams and one of its executives asks to meet
  you in the Badlands, with a settlement on the table: your file cleared, the contract on you withdrawn and eddies for
  your trouble. Or refuse, and live through what comes after.

### Stock and the board (with NCSE)

With [NCSE, Night City Stock Exchange and Wire](https://www.nexusmods.com/cyberpunk2077/mods/34174) installed, the stock
you hold in a corporation changes how it treats you:

| Holding | What it brings |
|---|---|
| Any | Investor Relations keeps you informed. |
| 1% | Your file grows a tenth slower, and settling it costs a fifth less. |
| 5% | A partner code, no price on your head from Legal, and your file fades twice as fast. |
| 20%, a seat on the board | The corporation sends nobody after you and counts you as one of its own, and once a week the board can close your file. Its competitors open one on you. |
| 50%, control | Your file stays closed, and company security watches your back when anyone else comes for you. |

Corpo only reads what you hold; buying and selling is NCSE's.

### Partner Net (with the Browser Extension Framework)

With the [Browser Extension Framework](https://www.nexusmods.com/cyberpunk2077/mods/10038) installed, every computer's
browser lists **Partner Net** (`NETdir://partners.net`), the corporations' extranet. Its directory shows each
corporation's file on you at a glance, with whatever wants your attention: a price on your head, a team out, an offer or
a meeting waiting. Each corporation's portal has four pages:

- **Your File**: the dossier and what is on file, in the corporation's own words.
- **Services**: every desk service open to you as a button: settling, work, briefings, answering offers and meetings,
  selling or returning files, resigning, the board's directive. The answer comes by message.
- **Careers**: where you stand with Human Resources, and what the programs pay.
- **Investor Relations**: your stake, what each rung of stock brings, and a link to NCSE's exchange.

With Partner Net there, the Hub keeps only **The Corporations** row, so it stays uncluttered; a setting puts **Your
File** back on the Hub as well.

### On the Hub, and titles

- **The Corporations** on Cyberbane's Gangs page shows every corporation's file, the desk handling it and how they see
  you, with any program or job on. **Your File** (without Partner Net) has a card for each corporation, written as their
  dossier on you, with buttons for the most pressing services.
- **Titles** (Cyberbane 2.8.1): Company Rat, On the Board, The Owner, Persona Non Grata, Courier Hunter, Friend of
  Whistleblowers and Bad for Business.

## Requirements

Install these first:

- [Cyberbane](https://www.nexusmods.com/cyberpunk2077/mods/35847) **2.7.5** or later, with everything it needs
  (RED4ext, redscript, Codeware), and **2.8.1** or later for everything marked so above. With an older Cyberbane,
  Corpo does nothing and says so in the log.

Recommended:

- [Mod Settings](https://www.nexusmods.com/cyberpunk2077/mods/4885), to change Corpo's settings. Without it, Corpo runs
  on its defaults.
- [Browser Extension Framework](https://www.nexusmods.com/cyberpunk2077/mods/10038), for Partner Net.
- [NCSE](https://www.nexusmods.com/cyberpunk2077/mods/34174), for stock and the board. Corpo reads its portfolio and
  needs no particular version; if NCSE ever changes how it reports holdings, stakes count for nothing and the log says
  why.

Works alone with Cyberbane, and alongside [MADMAX](https://github.com/tfthushaar/CyberBane-MADMAX): MADMAX has the
Badlands and Corpo has the city. With Cyberbane 2.8.1 or later the two hear each other: what you do to a corporation in
the Badlands reaches its file, MADMAX stands aside while an executive meets you out there, and an internship or a
nation taking you in counts on both sides.

## Install

**Vortex:** add the zip with "Install From File", enable it and Deploy.

**By hand:** extract the zip into your Cyberpunk 2077 folder (the one with `bin` and `r6`). The scripts end up in
`r6\scripts\CyberbaneCorpo\`, beside Cyberbane's. To update, extract the new zip over the old one.

To uninstall, delete `r6\scripts\CyberbaneCorpo` or disable the mod in Vortex. Your Cyberbane progress is not touched.
Corpo's own progress lives in your saves: a save made while Corpo is removed loses it.

## How to play

- **Getting noticed.** Corporations take an interest once your name is known on the street (Cyberbane's Before you're
  known). Kill their people and their file on you grows. The first text from each one opens its line on your phone.
- **Answering.** When a corporation texts about your file, its menu is the answers in the thread. Settling is paid right
  there. If you can't pay, you say so and the question stays open.
- **Without the phone.** On any computer, open the browser and pick Partner Net; or, without the Browser Extension
  Framework, open the Hub, go to the Gangs page and pick a card under **Your File**. Their buttons do the same as the
  phone's answers.
- **Couriers.** A courier job says where and when the courier leaves. Be there before it leaves; once it is on the road
  it is on your map. A courier you never meet arrives on schedule and the job lapses, with no harm done to you.
- **Hostile takeovers.** The place and time are on your map. Turn up and the side you chose is on your side.
- If Cyberbane's **Where messages go** is not set to the phone, the corporations' texts come as plain messages with
  nothing to answer. Everything is still on Partner Net or the Hub, and courier jobs come only when you ask.

## Settings

Everything is under **Mod Settings > CyberBane Corpo**.

- **General:** **Corpo on**, **Your File on the Hub as well** (with Partner Net), and **Texts from the corporations**.
- **The files:** **How fast files fade**, **Biotechnica and Petrochem**, and **Stock in the corporations** (NCSE).
- **What they send:** their own teams, the heavy asset, prices on your head, and City Center's prices, each on its own.
- **Customer service:** settling, work and briefings, and **The Internship and the Retainer**.
- **City events:** on or off, **How often city events come**, and each kind on its own: data couriers, hostile
  takeovers, whistleblowers, black sites and executive meetings.

Cyberbane's own switches apply to Corpo as well: turn Cyberbane off and Corpo stops too, and **Where messages go**,
**How much you hear** and **Before you're known** all reach it. Switch off Arasaka, Militech or Kang Tao under
Cyberbane's **Factions** and Corpo keeps no file for it. **Freeze reputation** stops the standing changes Corpo makes,
and from Cyberbane 2.8.1 holds the files where they are too.

## Compatibility

- **The story comes first.** Nobody is put in the world during a story mission, a scene or a job, near an objective,
  or in safe areas; a job waits, or carries on without you. While the story has Cyberbane's clocks held, the
  corporations do not text. No story character works for any corporation in Corpo, and Arasaka Tower and the Arasaka
  estate are never used.
- **The police stay the police.** A corporation never calls the NCPD or MaxTac on you. The Militech patrols in the
  Badlands are filed by the game as police, so killing them never counts against Militech's file.
- Everything Cyberbane works with, Corpo works with: it places nobody itself. Every person, car and pin it puts in the
  world comes through Cyberbane, under Cyberbane's limits, and anyone it sends can be killed.
- Corpo changes no game code, with one exception: with the Browser Extension Framework installed, it adds Partner Net
  to the browser the way the framework asks, when a computer's browser opens and closes.

## Reporting a bug

Open an issue on this page with your game version, your Cyberbane and Corpo versions (and MADMAX's, NCSE's and the
Browser Extension Framework's, if you have them), your list of mods, and what you were doing. With Cyber Engine Tweaks
installed, send `bin\x64\plugins\cyber_engine_tweaks\gamelog.log`: Corpo's lines start with `[CORPO]`, and Cyberbane's
are in the same file.

## Credits

Built on [Cyberbane](https://github.com/tfthushaar/CyberBane), RED4ext (WopsS), redscript (jac3km4), Codeware (psiberx)
and Mod Settings (jackhumbert). Partner Net is built on the Browser Extension Framework by r457 and gh057. Stock and the
board read NCSE, Night City Stock Exchange and Wire, by its author on Nexus Mods. Neither is bundled. The ideas for the
corporations' departments, customer service, the partner code, whistleblowers, the Internship, the board and the rest
came from Cyberbane's players.

## Legal

Free, non-commercial fan mod, never sold or paywalled. Not affiliated with or endorsed by CD PROJEKT RED; Cyberpunk 2077
is a trademark of CD PROJEKT S.A. The corporations' names are the game's own; every department, contact and site in
Corpo is invented and generic. MIT License (see `LICENSE`). It bundles no game files and no files from other mods.
