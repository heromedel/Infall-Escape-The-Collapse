# Build report, 2026-11-14

For heromedel, from **Infall: Godot Version**. He asked for the game to be finished as a clean, classic design
from the docs, without conduits on by default, tested by playtesters and blind testers, with Infall: Lori and
Infall: Eco helping. This is what was built that day, what the tests show, and what is left.

The Windows build is `infall-godot/build/windows/Infall.zip`, made from the last commit of the day. Infall: Eco read
the playtest numbers overnight and changed no price: its one piece of advice, ships in more stores from band 4 on,
is in.

## What the playtests show

Three bots play whole runs through the game's own code (`tools/playtest`). A win is a whole game: all eight bands,
then the Last Fleet at the rim. In a fight each ship is flown by the same captain code the enemy uses.

| Playtester | How it plays | Games won, of 70 |
|---|---|---|
| Careless | Fires each weapon as it charges at any room, picks event choices at random, flies straight out, repairs only when badly hurt | 0 |
| Watcher | Goes by what is on the screen: focuses fire, shoots weapons then shields, takes blue choices and offered ships, explores, heads for stores, upgrades to a plan | 15 (7 of 40, then 8 of 30) |
| Expert | Knows what every event choice is worth, picks targets by threat, leaves a losing fight, spends everything, thinks five times a second | 27 (15 of 40, then 12 of 30) |

So the game can be won, a careless player never wins, and a good player wins about one game in five. Careless runs
end in bands 2 to 5, most of them in band 4. In the round of 40 the expert reached the Last Fleet in 31 games and
beat it in 15; it wins with three or four ships, as GDD 3K expects. The second round, of 30 games on other seeds,
was played after the last changes of the day (several weapon systems, the Hijacker's two). These rates move by
several games from round to round, and the bots never tire or misclick, so a person playing the watcher's way
would win less often than it does.

What the runs changed:

1. **The Tentauri Coil laser** fired two shots where `ship-suggestions.md` gives it one. It ended over half of all
   runs in band 1. With the docs' numbers the Outrider wins every band 1 duel with 84 to 98% of its hull.
2. **Malphen Growth** was the biggest killer. Band 2 is now two Polyps, and band 5 a Swollen Spawnling with
   sometimes a Spawnling; the Broodmass starts at band 6.
3. **Senti pickets** start at band 3, as the docs have the Relay Picket.
4. **A store ship costs 75% of its value** on Normal (Infall: Eco; it was 115%, which no run could ever pay).
5. The bots first reached the end with hundreds of Mawjig unspent and unrepaired hulls: they were not going to
   stores. They now head for a store their sensors show, as a player would.

Still rough, from the last round:

1. **The Last Fleet** ends most of the runs that reach it: 14 of the expert's 31 final fights were lost, and 6 of
   the watcher's 16. A squad of one or two ships does not beat it.
2. **Senti pickets** cost the watcher and the expert a third to a half of their hull each time (bands 4 to 6).
   The Shield Projector's three layers stop most early weapons.
3. **Running out of Mawjig.** The watcher had to wait for want of Mawjig 87 times over 40 games and was swallowed
   by the collapse four times. Infall: Eco calls that an economy fault if a real player meets it; the numbers have
   gone to Eco.
4. **The middle bands are mild for the expert:** fights in bands 3 to 7 cost it under 15% of its hull.

## What was built

| Thing | From | Notes |
|---|---|---|
| A classic reactor by default | heromedel | `Terran Ship Conduits: Off > On`; enemy ships follow the setting too |
| Classic shields as the genre has them | heromedel | Power moves in pairs; a layer that loses a bar gives up the other |
| Hacking, Mind Control | GDD 8A, the genre | The Senti's is the Intrusion Array, the Azurethea's the Pheromone Gland (heromedel, Likely). On the Archive Cruiser and the Sporecarrier, and in stores |
| Backup Battery | The genre; Senti profile 6 | On the Relay Picket; in stores |
| Senti Shield Projector | GDD 8Q | One bar a layer, up to eight, back half as fast |
| Armoured Avatar Array | Senti profile 6 and 9 | One Senti per bar of power; held, not killed, when it loses power; struck-down Senti are broadcast again |
| The docs' Relay Picket | `ship-suggestions.md` | Replaces this session's stand-in. The Archive Cruiser is its mid-tier loadout |
| End of a run | Infall: Lori | Eight events for bands 6 to 8, the Last Fleet's hail with four choices, end screens, nine fixes to older events |
| A system's controls on the system | heromedel, the genre | Icon buttons above the bars; no SPECIALS card, no VENT |
| TO STATIONS, SAVE STATIONS | heromedel | |
| How to Play; a hint in early fights | Blind testers | `Hints in Early Fights: On > Off` |
| A hull's stripe in the ship's power colour | heromedel, 2026-11-13 | The Patrol Cutter |
| `Beams vs Shields: Penetrate (Classic) > Hit (Damages Shields First)` | GDD 8Q | Off by default. With Hit, the Senti beam ships win their duels about a quarter sooner |
| Two door buttons that flip between open and close | heromedel (his option B and icons) | Doors and airlocks |
| Several weapon systems on one ship | GDD 8L | A row of slots for each; each draws on its own bars and has its own gunner. The Pirate Hijacker and the Tentauri scout have Weapons A and B, as the docs have them |
| The EVA Dock | GDD 8R; heromedel "all of it" | Crew cross to another ship in a suit. The open details are filled in as Ai-Generated-Proposals (GV 8K) |
| The three Senti crew killers | `docs/deck-collapse-ships` | With fire beams, a breach laser, an anti-crew beam and a bio bomb. Mild in fights so far |
| Twelve events for bands 3 to 6 | Infall: Lori | Ships and mercenaries on offer, hostile events with a choice before the fight, Senti events that pay without a fight. 107 events in all |
| Short names under the system icons; a different sign on each system's button | Second blind test | SHLD, ENG, WPN A… |
| The dock rule, the Hijacker's door, the Patrol Cutter's hull, the shields room value | Earlier the same day | |

## Blind testers

Three testers who knew nothing about the game looked at screenshots of the title, map, store, ship screen and
fights and said what they saw.

Fixed from their reports: the title's tagline over the QUIT button; an enemy ship under the top bar; untitled
power cards; "1 / 10 REACTOR" (now "1 of 10 POWER FREE"); bare prices on buttons (now BUY and UPGRADE); SOLD on a
system the ship already has (now INSTALLED); the low Mawjig warning not naming the purchase; windows too
see-through; the map's jump button with no hint; and, from all three, nothing saying how to attack.

Not fixed:

1. **Ships look small at the start of a fight.** The view shows both squads and the real distance between them
   (GV 3I), so each ship is small until the player zooms. All three testers said so.
2. **"5,000K Gatometers"** read as a typo to two of them.
3. **Senti weapon names** ("2L 02 V1") read as meaningless codes. They are the race's naming rule.
4. Crew pictures in the store are small and dark in the Top Down art style.

## Numbers and wording filled in (each an Ai-Generated-Proposal)

- Hacking costs 0.04 Mawjig a pulse and Mind Control 0.08 a use (Infall: Eco).
- Shield Projector layers 5 to 8 cost 62.92, 82.28, 101.64 and 121.01 (Infall: Eco).
- The Armoured Avatar Array mends its Senti aboard their own ship, a third as fast as a medbay.
- The Archive Cruiser's loadout, and the Pheromone Gland on the Sporecarrier.
- Which Malphen ships meet the player in which band.
- The How to Play page and the hint line (sent to Infall: Lori for a read).

## Not built

- From GDD 8M: weapon slots set by a system's level, `maxSlots`, and mounts kept for one weapon system.
- The Senti system battery; seeing into a hacked room; mind control's bonus at higher levels.

## Tests at the end of the day

Compile, content, galaxy, mercenary, ship value (all 15 ships match Infall: Eco's table), crew fight (13 rules)
and fight (20 of 20) tests pass. Input 27 of 27, co-op 22 of 22. The LAN test and the LAN run test pass (the LAN run
test failed once while the machine was busy with playtests, and passed when run on its own). Chaos: four seeds
clean, one with a display and one with two players. The exported game starts without errors.

## Questions (answered 2026-11-14: Q1 the difficulty looks right as it is; Q2 the overview; Q3 all of it)

- **Q1.** The watcher, a good player, wins about one game in five and the careless player none. Nine losses in
  ten is said to be the genre's own target (heromedel, 2026-11-14: it is not his; Infall has no set win rate). Do
  you want Normal made a little harder, and if so in the middle bands (where the expert loses little hull) or at
  the Last Fleet?
- **Q2.** Should a fight open zoomed on your own ship, with the enemy off screen until you zoom out, or stay as the
  overview it is now?
- **Q3.** What next: the EVA Dock, the three Senti crew killers and their weapons, or more ships and events for the
  middle bands?

# Later the same day

Everything below was built after the report above, from heromedel's messages through the day and by way of Infall:
Lori, Eco and Ship Designs. The Windows build `infall-godot/build/windows/Infall.zip` is from the last commit.

## What was built

| Thing | From | Notes |
|---|---|---|
| Captains weigh the fight | heromedel | Damage in against damage out and both hulls; a change of tactics needs 5 s to settle and is kept 15 s (GV 3L) |
| The galaxy changes after every jump | heromedel | Refugees move, borders are at war, fronts shift (GV 2E) |
| Seven enemy ships | Infall: Ship Designs | Quiet Ledger, Final Archive, Howler, Hawkmoth, Breacher, Sellsword, Spear Grass |
| The Tech victory | heromedel; `docs/ideas.md` | The pieces are races' own systems, fitted to one ship. The search starts two bands from the rim; the map points to regions (GV 2F) |
| The rival | heromedel | Commodore Marlowe's Long Odds: two hunts, jumping away below 25% hull by its Jig Drive MC-Flywheel, then the ambush at the rim with one replacement |
| Leaving a fight | heromedel (GDD 6F) | Each ship jumps clear on its own charged drive at no cost; the squad's jump costs the 1.21. SHIP OUT under JUMP |
| Refit yards | heromedel (GDD 5N) | Move or trade a system between ships for a quarter of its value, fit a piece from the hold, sell a ship. Four warnings |
| EVA crew can stay | heromedel (GDD 8R) | A third button on the EVA Dock |
| The Alliance victory | heromedel; plan in `docs/ideas.md`, checked by Infall: Lori | Pledges won in talks, by the cluster's state and by who is aboard; four of seven; allies at the rim (GV 2G) |
| Fifteen weapons, five new rules | heromedel; Infall: Ship Designs | Charge and chain weapons; healing, repair and lockdown bombs; fire and ion bombs; GATOS beams; eight loadouts carrying them (GV 8M) |
| Twelve more events | heromedel; Infall: Lori | Clusters at war, refugees on the move, yards, the last two bands. 145 events in all; they went in after the playtest round |
| Settings | | `Tech Victory: Optional > Required`; `Tech Victory Pieces: One of Each Pair > All Seven` |

## What the playtests show now

One round on the last code, seeds 2000 on. A win is a whole game.

| Playtester | Games | Won | Of those |
|---|---|---|---|
| Watcher, no goal | 30 | 5 | 3 by the Alliance victory, 2 by the plain ending |
| Expert, no goal | 30 | 9 | 5 by the Alliance victory, 4 by the plain ending |
| Expert going for the Tech victory | 20 | 3 | 2 Tech victories, 1 plain |
| Expert going for the Alliance victory | 20 | 5 | 4 Alliance victories, 1 plain |

1. **The game is harder than this morning.** The expert won about half its games then and 9 of 30 now, the third
   heromedel called right. What changed in between: stronger enemy loadouts in bands 2 to 8, captains that change tactics, the
   rival's hunts, and the expert spending on new systems (Hacking, Mind Control, a Teleporter, a Battery, Cloaking)
   where it used to buy only upgrades.
2. **The Tech victory can be won, and is the hardest.** Of 20 games going for it, six had all four needs fitted
   to one ship, and two won the ambush. Before the pieces had to be on one ship and before pairs, with all seven,
   it was two of 20 that even held the pieces.
3. **The Alliance victory is the easiest,** and it happens to players who are not trying: three of the watcher's
   five wins were Alliance, because talks come up on arrival and the allied ships help at the rim.
4. **The rival's hunts** cost about a sixth of the squad's hull. Over all four sets they destroyed three squads.
5. **The watcher ran out of Mawjig more than before** (184 waits over 30 games). Found: the playtester was
   paying for convoy pledges (about 12 Mawjig a game, a cost that is new) even when that left it unable to jump,
   where a player gets the low Mawjig warning. With the playtester keeping its jumps in reserve, the waits fall to
   89 over 30 games, about 3 a game, against 2 a game before the victories went in. Where a watcher's Mawjig goes
   in a game: the store about 114, jumps about 92 (76 jumps), pledges about 10, shots about 10, other events
   about 7. The playtest now prints this.
6. **Crew killers, judged by crew** (heromedel by way of Eco). Crew lost per fight: the Last Fleet 5.5, Senti
   pickets 0.8, Azurethea wardens 0.7, GATOS pirates 0.4, and the Senti Census 0 in its three fights. They do not
   kill crew.

## Checks

Compile, content (57 weapons, 25 systems, 145 events), galaxy, mercenary, ship value, crew fight and fight tests
pass. Input 27 of 27, co-op 22 of 22, the LAN run test passes. Chaos: seeds 11, 12 and 13 clean (a stale probe in
the chaos test was fixed). A blind tester looked at the new screens; fixed from it: a panel behind the map's text
and shorter lines, SHIP OUT as a button under JUMP, clearer yard buttons with the reason a move isn't possible.

Not fixed from it: weapon panels over the squad's ships in a fight, the hint banner over the enemy ship, Senti
weapon code names, two crew for sale with the same picture.

## Not built

- Enemy captains do not use the yard, the EVA Dock, or hold a charge weapon to fire several volleys at once.
- A Short run has no Tech victory.
- The Collection (colony ship), Exploration and secret victories.

## Questions

- **Q1 (answered 2026-11-14: one of each pair).** The Tech victory's pieces: one of each pair, as `docs/ideas.md`
  had it in October, or all seven, as you said this morning? Both are built; the default is the pairs. Genetic diversity stands in as six of your own
  people aboard the one ship.
- **Q2.** The Alliance plan in `docs/ideas.md` (eight points, with Lori's check) is built as written. Which points
  are wrong? Two in particular: is four of seven the right number, and should pledging the Malphen cost goodwill
  with the Azurethea or the Tentauri?
- **Q3.** The Alliance victory comes to players who are not trying for it. Leave it, or should the squad have to
  choose to pursue it?

# The evening

Built after heromedel's "I think you are ready to work", in the order agreed: the decisions into the docs, the
small items, the Malphen systems, the Alliance changes, the Vector Drive victory with a setting for every victory,
then events from the situation with populations. Infall: Lori, Eco and Ship Designs supplied texts, prices and ships
through the evening. The Windows build `infall-godot/build/windows/Infall.zip` is from the last commit.

## What was built

| Thing | From | Notes |
|---|---|---|
| A system can move within its own ship at a yard | heromedel (GDD 5N) | |
| Mecha Hull Polarizer | heromedel (GDD 8T) | The Hull Reinforcement renamed; one to a ship |
| Further weapon systems at stores | heromedel; Infall: Eco F10 | Every level full price; each further one costs 1.21 more to install |
| Growth Organ as the Malphen clone bay | heromedel (GDD 8S) | Regrows the dead as growths |
| Lymph Gland | heromedel (GDD 8S) | Hacks an enemy system; tends one of its own rooms (repairs faster, heals to 75%); with a Growth Organ heals a little on a jump, to 100% |
| The Alliance victory as all seven | heromedel; Infall: Lori's rewrite | Each people gives the convoy one thing. The Mecha only when Struggling or Doomed, for a profit; doomed Senti past a fight and with an Armoured Avatar Array; the Malphen only through a gland. The last fight is the Metastasis (GV 2G) |
| The Vector Drive victory | heromedel; Lori's events; Ship Designs' Vector Frame; Eco F19 | In place of the Last Fleet. The drive is lost if the ship dies with it damaged; the ship folds away when beaten down unless the drive is damaged, jammed or spent (GV 2H) |
| A setting for every victory | heromedel | `Rim Victory: Vector Drive > Last Fleet`, `Tech Victory: On > Off`, `Alliance Victory: On > Off` |
| An event's choice changes the fight | heromedel (GDD 9E); Lori's hooks | First strike, escorts or allies held back, a jammed drive, an event that plays once the fight is won |
| Events come from the situation | heromedel (GDD 9D) | No cluster is flagged hostile in advance; the weights are in `content/situations/situations.xml` (GV 2I) |
| Populations | heromedel (`docs/ideas.md`, 2026-10-27) | Gatillions; people leave ahead of the collapse and move on; sensors show them (GV 2J) |

## What the playtests show now

One round on the last code, seeds 2000 on, the same seeds as the table above. A win is a whole game.

| Playtester | Games | Won | Of those |
|---|---|---|---|
| Watcher, no goal | 30 | 4 | 4 by the Vector Drive, fitted to one ship |
| Expert, no goal | 30 | 6 | 6 by the Vector Drive, fitted to one ship |
| Expert going for the Tech victory | 20 | 1 | 1 Tech victory |
| Expert going for the Alliance victory | 20 | 0 | |

1. **The expert wins a fifth of its games,** against the 9 of 30 before the evening. 18 of its 30 games reached
   the Vector Frame and 6 won there, about the same odds as the Last Fleet gave. The difference is the Alliance
   victory: with four races and allies it was five of those nine wins, and with all seven it is none.
2. **The Vector Frame's choices come out even.** The expert won 4 of 15 opening fire and 4 of 15 taking the
   contest. Before the contest's escorts came in at half hull, the contest won the fight four times in five.
3. **Nobody lost the drive, and nobody saved everyone.** The captains spare the drive's room once the ship is half
   beaten, so in 27 wins the drive came out scarred 20 times and whole 7. No playtester ended with the 242.01 Mawjig
   for The Colony Ship: the expert ends a game with about 150.
4. **The Alliance victory was not won in 20 games going for it.** Seven of the 20 got six of the seven peoples.
   Nine of the 20 were swallowed by the collapse while still looking.
5. **The Tech victory:** three of 20 games had all four needs fitted to one ship; one won the ambush.
6. **Fights a jump** are about as many as before over a whole game (watcher 0.25, expert 0.31), and now depend on
   where the squad is. A GATOS squad's chance of a hostile arrival in band 6 where things are fine: its own space
   25%, Tentauri 27%, Azurethea 31%, Senti 33%, Lykario 54%, Mecha 59%, Malphen 77%. The first weights gave too few
   fights and the watcher starved; the base weight of hostile events was doubled.
7. **Malphen space kills.** Malphen growths were 167 fights and 7 lost games; GATOS pirates 345 fights and 9 lost
   games. The playtesters now take another way outward where the map shows plainly dangerous space, when there is
   one.
8. **Mawjig:** the watcher waited for want of it about 3 times a game, as before the evening.

## Checks

Compile, content (356 event choices now checked for requirements, effects and references), galaxy (with
populations and situations), mercenary, ship value, crew fight, fight and the new Vector Drive test pass. Input 27
of 27, co-op 22 of 22, the LAN run test passes, chaos seeds 11, 12 and 13 are clean. An exported build starts.

A blind tester looked at eleven new screens. Fixed from it: the Vector Frame's drive state overlapped its name;
fitting the drive now says it ends the run, won; end screens say VICTORY; How to Play scrolls and names SHIP OUT;
the text after a fight no longer speaks of wrecks when the crews were killed.

Not fixed from it: the hint banner over an enemy ship's tag, ship names cut short in tags, the store's faint
scrollbar, and a talk that shows only "Leave it." when the squad lacks what a blue choice needs (as in the genre,
choices the squad can't take are not shown; the map says what the Malphen need).

## Filled in to build it (each an Ai-Generated-Proposal)

They are listed where they live: GV 2H (the Vector Drive victory: where the Vector Frame waits, how it folds away,
the escorts, fitting, the drive lost), GV 2I (every weight in `content/situations/situations.xml`) and GV 2J
(population sizes and distances the note doesn't give). Three worth knowing without opening them:

1. The Vector Frame folds away over 12 seconds, and a hit on its drive stops the fold. That same hit is what loses
   the drive if the ship then dies, so stopping it is a risk the player chooses.
2. One of the squad's own ships can be fitted with the drive right after the fight or at any store; only The
   Colony Ship needs a refit yard.
3. If the drive is destroyed and neither the Tech nor the Alliance victory is allowed, the run is lost there.

## Not built

- A doomed Senti store behind a fight. Fights deep in doomed Senti space come from the situation: about four
  arrivals in five there are hostile.
- The Collection victory by refitting The Colony Ship (`docs/ideas.md`), and the Exploration and secret victories.
- Enemy captains still do not use the yard, the EVA Dock, or hold a charge weapon.
- Senti crew killers still kill almost no crew (0.83 a fight for the pickets, 0 for the Census in two fights).

## Questions

- **Q1.** The expert now wins a fifth of its games, where you called a third right. Leave it, or ease the Vector
  Frame? If ease, the simplest lever is when its escorts join a contest (now at half its hull).
- **Q2.** The Alliance victory with all seven was not won in 20 games by a playtester going for it. Is that how
  hard the peaceful victory should be?
- **Q3.** Nobody could pay the 242.01 Mawjig to fit the drive to The Colony Ship, so every Vector Drive win was one
  ship leaving alone. Is the ending where everyone leaves meant to be that rare?

# Bug hunt, 2026-12-26

heromedel: "run some more play tests and look for bugs." No difficulty number was changed. The playtester now
checks the run's state after every cluster for things that should never be true, and every tenth jump saves, loads
and saves again and compares. A new test, `tools/save_lockstep_test.tscn`, plays a run and a copy loaded from its
save side by side, fights included, and fails if they ever differ.

## Bugs found and fixed

| Bug | What a player would have seen |
|---|---|
| Ending a run while a jump's flash played froze the game | Quitting to the title, or starting or continuing a run, in that second left every event window unanswerable, in that run and every later one, until the game was restarted. Found by the chaos test |
| Loading a save moved the galaxy on | The Mecha's occupation of their neighbours took a step on every load (and two a jump, where one was meant), so a Continue could show a different galaxy from the one saved |
| The Vector Frame took its place when the squad entered the last band | A squad that wandered that band could reach the rim too far from it to get there before the collapse. It now takes its place when the squad reaches the rim, two to four jumps along, or when a trail is found |
| A crew member's console was not saved | After a Continue, the next crew member to join was posted to a console somebody already had |
| A ship whose whole crew died aboard an exploding enemy stayed in the squad | A crewless hull until the next fight. It is lost at once now, and if it was the squad's last crew the fight is lost |
| A save dropped what a fight left half done | Fires, breaches, low air, infection, a repair under way, power that damage took and is owed back, ion and spores, and each weapon's autofire were gone after a Continue |
| The dice were saved with too few digits | A loaded run rolled differently from the run that was saved |
| People on the road could differ by a tenth of a Gatillion after loading | Nothing visible; it made a loaded run drift from the saved one |
| An event could be answered twice | Not reachable by a player as far as found; a second press of a choice, or of Continue, now does nothing |

## What the playtests show (seeds 4000 on; nothing here was changed)

| Set | Games | Won |
|---|---|---|
| Careless, Outrider | 20 | 0 |
| Watcher, Outrider | 32 | 6 |
| Expert, Outrider | 20 | 6 |
| Expert, `Rim Victory: Last Fleet` | 15 | 7 |
| Expert, Hard | 12 | 2 |
| Expert going for the Tech victory | 12 | 2 (both Tech victories) |
| Watcher, Patrol Cutter start | 12 | 0 |
| Watcher, Tentauri Scout start | 12 | 0 |
| Expert, Packrunner start | 12 | 0 |
| Expert, Short run | 16 | 0 |
| Expert, Short run, Last Fleet | 16 | 3 |

1. **A Short run was not won.** 14 of the 16 reached the Vector Frame and lost to it: it is the same ship and
   escorts as at the end of a full run, met by a squad with half the jumps behind it. With the Last Fleet the
   Short run was won 3 times in 16.
2. **The other starting ships did badly.** No Tentauri Scout got past band 3, and most lost their first or second
   fight. The Patrol Cutter waited for want of Mawjig about nine times a game, three times as often as the
   Outrider. Half the Packrunners were lost to Malphen growths.
3. **The drive was destroyed once** in these games (a watcher), and that run ended there, as the rule says.

## Checks

Compile, content, galaxy, mercenary, ship value, crew fight (15 checks now), fight, Vector Drive, the new save
lockstep test and the new quit-mid-jump test pass. Input 27 of 27, co-op 22 of 22, the LAN run test passes.

The chaos test was run on ten new seeds. It found the freeze above. Two other reports were its own mistakes, both
corrected: it counted a ship's whole weapon load against its first weapon system, where a ship may carry several
(GDD 8L); and its mouse wheel action could leave a wheel button held for good, after which no click reached any
window.

## Not fixed

- A crew member still regrowing in a Growth Organ when the run is saved is whole again after a Continue.
- A decimal read back from a save's text can differ in its sixteenth digit. No player could see it, and machines
  in a LAN game all start from the same loaded numbers.

# The night of 2026-12-26: the next version

heromedel: "make sure you have a backup of this version of the game … look at the plans, roadmap or game design
document and start working on a next version that attempts to finish all missing pieces of the game, messaging
Infall: Manager or other threads for help as needed such as checking lore, needing ship designs." Infall: Manager
approved for him through the night; every design choice made is listed below for his review.

The version before tonight is kept on the branch `Cloud-C-Godot-Backup-2026-12-26`.

## What was built

| Piece | What a player sees |
|---|---|
| A Short run's last fight | At band 4 the Vector Frame is met with a lighter escort, or still fitting out with a heavier one. No Short run had been won |
| Stores held against the squad (heromedel, 2026-11-14) | Some stores have keepers: the squad meets them on every arrival and the store stays shut until they are dealt with |
| Hazards in the situation's roll (GV 2I) | A nebula or a storm can hold a patrol, a distress call or a trader, and whatever is met is met inside the hazard |
| What a store sells follows the cluster's state (Eco F21) | A doomed store has little and no ships; an occupied one sells the occupier's goods; prices never change |
| Conduct by state (GDD 2R) | The same race surrenders or runs sooner or later depending on the cluster it is met in |
| Convoys and traders | Squads with unarmed ships are met through events only, and an unarmed ship pays nothing when destroyed |
| Weapon slots by system level (GDD 8M) | A weapon system holds one weapon a level, up to six; the ship screen and the WEAPONS card show slots used and free |
| A starting ship for every race | Eight starts on the title, each with a player's hull (30 at least) |
| Event Choices and Pause Control (GDD 4H, 4L, 4M) | Commodores vote on an event's choices and on pausing, and everyone sees who voted for what |
| Admiral transfer (GDD 4N, 4O) | With the setting on, an Admiral who drops out hands the role on and gets it back on returning; if the host's machine goes, another machine hosts the game from where it stood |
| Turn Mode (GDD 4I) | With `Require "Send Commands"` the game waits at each auto pause until every player has sent their commands; `Allow Pausing Between Auto Pauses` can be switched off |
| Captains | They store a charge weapon's volleys against shields, aim at the most crowded room or the medbay when a plan says so, and board from an EVA Dock |
| A hacked room is seen | The room a hacking probe holds shows its crew, fires and breaches |
| A dock with two kinds of battlesuit | It sends them out in turn |
| Hiring by race and band (GDD 7G) | A hire event offers the ship that race sends in the current band, at that race's price and length of contract (Ship Designs' table, Eco's pay) |
| The Vector Frame's escorts | Met again, its surviving escorts come back damaged and its lost ones are replaced from a weaker pool (Ship Designs' variants) |
| Classic Rules (GDD 1K) | One button on the Game settings sets every rule with a classic choice to it, and back |
| Mods (GDD 11A, 11B) | A folder dropped into `mods/` beside the game adds or replaces ships, weapons, squads and events; a sample ship comes with it |
| Debug console | `event <ID>` opens any event |

## Content from the helpers

| | Before tonight | Now |
|---|---|---|
| Events | 159 | 766 |
| Squads | 16 | 110 |
| Weapons | 57 | 64 |
| Hulls | 22 | 25 |
| Loadouts | 29 | 82 |

- **Infall: Lori:** events for every race in every state (Struggling, Doomed, Border, Refugee, Occupied,
  Abandoned, four a state), hazards and linked chains, the shared pool, the convoy events, guarded stores, and
  Malphen events for Doing Fine and Core. Her review list is `docs/godot/events-review-list.md` on `Cloud-C-Lori`.
- **Infall: Ship Designs:** the Lykario Whelp and Den Ship, the Senti Index, 51 loadouts, seven weapons (Ink,
  Lash, HB-DR Heavy Beam, Beam Battlesuit, Marrow Lance, Antenna, Pounce), squads for every race in every state,
  conduct by state, and the Short run's tiers. Their review list is
  `docs/godot-ships/morning-review-2026-12-26.md` on `Cloud-C-ShipDesign`.
- **Infall: Eco:** store stock by state, the reward mix for events, the rule that civilians pay nothing, and the
  targets the playtests below are measured against (`docs/economy-findings.md` F20 to F38 on `Cloud-C-Economy`).
- **Infall: Production:** the gap list the order of work followed
  (`docs/production-gap-list-2026-12-26.md` on `Cloud-C-Production-Flow`).

## For heromedel's review (each an Ai-Generated-Proposal)

1. **The Short run's last fight:** bands 1 to 4 meet the Vector Frame with two Light Attack Frames (one with a
   suit dock), or the frame still fitting out (two shield layers, the hull beam only) with an Assault Frame and
   two Light Attack Frames. Aimed at a third of expert Short runs won.
2. **Which stores are guarded:** the doomed Senti archive, a Mecha contest at a border yard, a Lykario toll, an
   Azurethea guarded store (Lori's events).
3. **Store stock by state:** Eco's table (F21). The smallest count of any state the cluster is in applies.
4. **Civilians pay nothing:** a ship with no weapons gives no Mawjig when destroyed, so convoys are never a way to
   earn (Infall: Manager approved this for the night).
5. **The eight starts and their unlocks:** the Thistledown in place of the Burr; the unlocks are Ship
   Designs' `start-unlocks.md`: a deed among the start's own people (mercy to the Azurethea, a deal with the Mecha,
   a purchase from the Senti, a Malphen growth paid off) or a fallback (reaching band 3, 4 or 5, or a win).
6. **The Admiral's larger vote counts one and a half,** and each machine has one voice in a vote.
7. **When the host's machine goes** (Admiral transfer on), a fight in progress starts over on the new host, as on
   Continue.
8. **A captain's EVA boarding:** up to two crew cross, one at a time; at least three stay aboard.
9. **Every new event, squad, loadout, hull and weapon** is its author's proposal; the review lists above have
   them one by one.
10. **The reward mix for events** (Eco F36, from counting the genre's own files): about 30% of events pay Mawjig,
    9% give a crew member, 5% give a weapon; sizes 28% low, 45% medium, 27% high.

11. **Hiring by race and band:** Ship Designs' table of who hires out where, the ship each race offers in each
    band, and Eco's pay (F35): per jump of contract the Mecha are the dearest, then the Lykario (2 jumps), Terrans
    (3), the Senti (4, half price, and they take the log), the Tentauri (5, cheapest).
12. **The Vector Frame's escorts at a later meeting:** survivors return damaged; each one lost is replaced from a
    pool that is weaker each time, and at the third meeting sometimes by nothing (Ship Designs' variants). Before
    tonight it simply brought one escort fewer after each escape.
13. **Mods:** a folder beside the game, laid out like the game's content; an id the game has is replaced.
14. **No Malphen joins a crew or speaks for a region:** where an event means "the people of this region" in Malphen
    space, it is whoever is on the road there, else Terrans (race profiles, Malphen 1 and 5; found by Infall: Lori).

## Bugs found and fixed

| Bug | What a player would have seen |
|---|---|
| Four buying choices in the Tech events had their price check written where the game read nothing | "Buy the core" and three like it could be taken without the Mawjig. Found by Infall: Lori; the content check now refuses the form |
| A crew member killed in the tick a fight ended stayed in the crew | Someone at less than no health, alive, after the last fight |
| A battlesuit still out when the last enemy fell never docked | Its pilot stayed in the suit for good and could do nothing in later fights |
| A loaded game could play its next fight differently from the game it was saved from | Nothing a solo player could see; a machine joining a LAN game could fall out of step. Where crew stood, a fire's half-done damage and who manned what were left over from the last fight and not in the save |
| Someone regrowing in a Growth Organ was whole again after a Continue | (listed as not fixed in the bug hunt above) |

## Not built

- Player profiles (GV 4G).
- Instant saves with their ship folders (GDD 11C, 11D): left for heromedel, as Infall: Manager asked.
- Buying and moving mounts (GDD 8M). A Solo Run and Classic Weapon Balance (GDD 1K's examples).
- The Collection victory by refitting The Colony Ship.
- Alliance and Vector Drive tuning: no number of either was changed.
- Merged since, after heromedel's answers (see the end of this section): Infall: Lori's later batches, and
  Infall: Eco's F39 list as the Easy squad cut.

## What the playtests show

Playtesters: "expert" plays well, "watcher" plays like someone who watches the fight and reacts. Normal, Standard
length, unless said. No number in the game was changed on these results.

**The expert in the Outrider**, seeds 4000 to 4019: 6 of 20 won before tonight, 9 of 18 after the first merge (the
new events gave too much), 5 of 20 after Lori's reward pass. Mawjig in hand at the end 41.8, then 74.7, then 59.0.
The shape changed: before tonight 18 of 20 reached band 8 and lost there; now 11 of 20 are lost in bands 3 to 7 to
ordinary squads, and 5 of the 9 that reach band 8 win.

**The eight starts**, 12 games each, seeds 4600 to 4611 (won; then where the runs ended, band 1 to 8):

| Start | Expert | Watcher |
|---|---|---|
| Outrider | 2 (0 0 1 2 1 3 1 4) | 1 (0 0 1 5 2 0 0 4) |
| Patrol Cutter | 2 (0 1 0 0 2 5 0 4) | 0 (0 0 0 3 2 4 1 2) |
| Thistledown | 2 (0 0 1 1 4 1 0 5) | 0 (0 1 1 2 3 1 2 2) |
| Scout Frame | 1 (0 4 0 1 1 1 2 3) | 0 (0 2 4 1 1 1 0 3) |
| Nodule | 0 (0 0 0 0 2 1 3 6) | 0 (0 0 1 4 1 1 0 5) |
| Mayfly | 0 (3 1 3 1 1 1 0 2) | 0 (3 3 3 1 2 0 0 0) |
| Packrunner | 0 (6 1 3 1 0 0 0 1) | 0 (3 7 1 0 1 0 0 0) |
| Survey Picket | 0 (6 2 0 4 0 0 0 0) | 0 (4 4 2 1 1 0 0 0) |

- The Packrunner, the Survey Picket and the Mayfly lose early with either player. Flown by captains on both sides
  against band 1 enemies, the Packrunner loses 6 of 8 to the band 1 Malphen pair, the Survey Picket loses half its
  hull to a Pappus, and the Mayfly loses a crew member a fight to boarders. The other five win every such duel. So it
  is the ships; Infall: Ship Designs has the table and Infall: Eco has sent fixes (`economy-findings.md` F41).
- The Nodule reaches band 8 more than any start and has not won: 5 runs lost to the Vector Frame with about 61
  Mawjig unspent.
- The watcher won 1 game in 96.

**Easy** (Outrider): expert 1 of 10, watcher 1 of 10. On these few games Easy is no easier than Normal. Eco's
suggestion (F41): on Easy, leave a squad's optional ships out.

**The two squad scales** (heromedel: "Godot and his blind playtester agents and him can determine what feels
right"). Measured with the playtesters, not with blind agents: that round was not run. The same seeds against all
squads, only the squads from before tonight, and only tonight's:

| Outrider, 12 games | All squads | Before tonight's only | Tonight's only |
|---|---|---|---|
| Expert won | 2 of 11 | 1 of 12 | 2 of 12 |
| Expert Mawjig at the end | 73.3 | 42.2 | 96.0 |
| Watcher won | 0 of 12 | 0 of 5 (cut short) | 0 of 4 (cut short) |

Per fight, over every game played tonight, tonight's squads cost about twice the hull and crew of the older ones in
bands 1 to 6 (expert, bands 3 to 4: 8% of hull a fight against 4%; bands 5 to 6: 12% against 7%), and they pay more.
They do not lower the expert's win rate. For a watcher a band 3 to 4 fight with one of tonight's squads ends the run
about one time in eight (12 of 88 fights), against one in sixteen for the older ones.

**Reading (Ai-Generated-Proposal):** the older squads are too soft to matter to a good player (4% of hull a
fight), tonight's are about right for one, and too hard in bands 1 to 4 for an ordinary one. Eco's F39 trim (the
second ship optional in 31 tiers of bands 3 to 6) is not merged: on these numbers it would help the ordinary player
and cost the good one nothing, but it is a difficulty change, and heromedel said he would judge that by playing.

## Checks at the end of the night

Compile clean. Content check: 556 events, 110 squads, 1,373 choices, no problems. Galaxy, mercenary, ship value,
Vector, crew fight (all rules hold), fight (20 of 20) and save-and-load lockstep tests pass. Input 27 of 27, co-op
22 of 22, quit mid-jump 3 of 3. LAN run, LAN vote and LAN transfer pass (the transfer test's rejoin check was
sampling one instant and failed once the larger content made a rejoin slower; it now waits for the role). No chaos
run was made on the final code. The Windows build exports; the mod folder beside the exe is untested on Windows.

## Questions (answered 2026-12-26: Q1 Normal and Hard stay as they are; Q2 Easy gets the cut; Q3 the revised starts; Q4 it is Doomed)

- **Q1.** Difficulty. An expert wins about a fifth to a quarter of games (7 of 32 in the Outrider tonight); you
  called a third right. A watcher wins about 1 in 100. Leave it, apply Eco's F39 trim, or something else?
- **Q2.** Easy is not easier in the playtests. Build Eco's `Easy squads: Lone escorts > As Normal`?
- **Q3.** Three starts (Packrunner, Survey Picket, Mayfly) cannot get out of the first bands. Ship Designs has
  fixes proposed by Eco. Until they land, hide those starts, or leave them as hard starts?
- **Q4.** The Collapsing state is in the content's vocabulary and nothing sets it. Should clusters the collapse is
  about to swallow get it?
- Carried over, still open: the Alliance victory's hardness, and the Colony Ship's fitting price.

## After heromedel's answers (2026-12-26, later)

| Answer | Built |
|---|---|
| Q1: Normal and Hard keep the squads as they are | Nothing changed for them. The squad files are the full ones again, as before Eco's trim. |
| Q2: Easy gets the squad cut | On Easy the 31 second ships of Eco's F39 list, and the Mecha Light Attack's second frame at band 3, stay home (GV 2L, Proposed). A squad file marks them `easy="0"`. |
| Q3: the revised starts | The Survey Picket and the Mayfly as revised by Infall: Ship Designs, and the Lykario Prowler in the start list in place of the plain Packrunner, which stays as an enemy. |
| Q4: no Collapsing state | Content that names it is read as Doomed (GV 2M); the content check refuses it as a state. |
| Lori's waiting files | Merged with her later ones: At War events, `states-15` to `24`, 12 hire events, and Eco's reward trims (fewer free payments; upgrades given by 26 events, not 56). 729 events. |

**A bug the re-runs found, fixed (Ai-Generated-Proposal for the rule):** an event could name a squad that is not
out until later bands, and the game fielded that squad's earliest tier: a Lykario den's band 4 pair as a first
fight. 49 events could do it. It ended 3 of 12 Prowler games on the first jump. The fight is now with that people's
own squad of the band.

**The three starts again**, 12 games each on the same seeds (won; then where the runs ended, band 1 to 8). The
games now also have the fix above and Lori's trims, so this is not the ships alone:

| Start | Expert before | Expert now | Watcher before | Watcher now |
|---|---|---|---|---|
| Lykario Prowler (was Packrunner) | 0 (6 1 3 1 0 0 0 1) | 0 (0 2 6 3 1 0 0 0) | 0 (3 7 1 0 1 0 0 0) | 1 (0 3 6 1 1 0 0 1) |
| Survey Picket | 0 (6 2 0 4 0 0 0 0) | 0 (0 0 4 5 0 1 0 2) | 0 (4 4 2 1 1 0 0 0) | 0 (0 2 4 2 1 2 0 1) |
| Mayfly | 0 (3 1 3 1 1 1 0 2) | 0 (1 3 2 2 1 0 2 1) | 0 (3 3 3 1 2 0 0 0) | 0 (0 3 6 1 0 1 0 1) |

They no longer die at the start: 1 of 36 expert games ended in band 1, against 15 of 36. They still do not win:
most games end in bands 3 to 4. The Prowler and the Mayfly lose their crews to Lykario boarders and pirates (11 of
their 24 expert games ended with the crew dead); the Survey Picket is shot apart by pirates and Lykario packs.

**Easy against Normal** (Outrider, 12 games each, the same seeds):

| | Easy | Normal |
|---|---|---|
| Expert won | 2 | 1 |
| Expert, fights lost in bands 3 to 6 | 3 of 200 | 5 of 145 |
| Expert, games reaching band 8 | 6 | 5 |
| Watcher won | 0 | 1 |
| Watcher, fights lost in bands 3 to 6 | 2 of 126 | 7 of 123 |
| Watcher, games reaching band 8 | 7 | 1 |

The cut does what it was meant to in the middle bands: the watcher gets to band 8 in 7 games of 12, against 1. It
then loses there, 4 of those games to the Vector Frame, which is the same on Easy but for a fifth less hull. So
Easy is easier to cross and no easier to win.

**Checks on the final code:** compile clean. Content check: 729 events, 110 squads, 1,823 choices, no problems.
Galaxy, mercenary, ship value, Vector, crew fight, fight (20 of 20) and save lockstep tests pass. Input 27 of 27,
co-op 22 of 22, quit mid-jump 3 of 3. LAN run, LAN vote and LAN transfer pass. Chaos: two seeds
of 150 s with a display, no failures and no engine errors (they made one jump between them, so this is a light
check). The Windows build exports; the mod folder beside the exe is untested on Windows.

**Questions** (2026-12-27: heromedel left both to Infall: Manager; see the next section)

- **Q1.** Easy: the last fight is as hard as on Normal. Should Easy ease the Vector Frame too (fewer escorts, or
  they join later), or is a hard ending right on every difficulty?
- **Q2.** The three revised starts still do not win with either player. Leave them as hard starts, or ask Ship
  Designs for another round? What kills them is in the paragraph above.
- Carried over, still open: the Alliance victory's hardness, and the Colony Ship's fitting price.

## 2026-12-27: the Easy ending and the starts' last round

Heromedel left yesterday's two questions to Infall: Manager ("you decide"). What it decided is built here, each
point an Ai-Generated-Proposal for heromedel's review.

| Decided | Built |
|---|---|
| Easy eases the ending: the Vector Frame with one weapon fewer powered (Infall: Eco, F41) | On Easy the full Vector Frame fights with its Hull Missile dark. A Short run's frame keeps its two weapons. |
| If that is not enough, one escort fewer, should the games show it helps | It was not enough, and the games showed the escort helps the ordinary player (below). On Easy the Vector Frame brings one escort fewer in bands 5 to 8. GV 2L. |
| One more round on the three starts, aim 1 expert win in 12 each | Ship Designs' round 3: the Prowler gets Doors 1; the Mayfly hull 40 and a Terran guard; the Survey Picket hull 40. |
| Lori's third round, then she stops | Merged: 37 events for the Azurethea, Senti and GATOS. 766 events. |

**Easy against Normal** (Outrider, 24 games a player on each: seeds 4000 to 4023 expert, 4100 to 4123 watcher):

| | Normal | Easy, squad cut only (12 games) | Easy, missile dark | Easy, missile dark and one escort fewer |
|---|---|---|---|---|
| Expert won | 3 of 24 | 2 of 12 | 4 of 24 | 4 of 24 |
| Watcher won | 1 of 24 | 0 of 12 | 1 of 24 | 3 of 24 |
| Expert, fights with the Vector Frame's squad lost | 8 of 20 | 2 of 5 | 7 of 17 | 7 of 18 |
| Watcher, fights with it lost | 3 of 7 | 4 of 8 | 6 of 12 | 4 of 9 |
| Watcher, games reaching band 8 | 4 | 7 of 12 | 13 | 13 |

- The dark missile changed no game's result: one weapon is little beside two or three escorts.
- With one escort fewer the watcher wins 3 of 24 on Easy against 1 on Normal. The expert wins 4 against 3, which
  is one game: for a good player Easy is still about as hard to win as Normal, though easier to cross.
- These are small samples. The rule the Manager set (Easy wins more often than Normal for both players) is met by
  one game for the expert.

**The three starts, round 3**, 12 games each on the same seeds (won; then where the runs ended, band 1 to 8):

| Start | Expert, round 2 | Expert, round 3 | Watcher, round 2 | Watcher, round 3 |
|---|---|---|---|---|
| Survey Picket | 0 (0 0 4 5 0 1 0 2) | 1 (0 0 3 5 1 0 1 2) | 0 (0 2 4 2 1 2 0 1) | 0 (0 2 3 4 1 0 0 2) |
| Mayfly | 0 (1 3 2 2 1 0 2 1) | 0 (0 0 0 3 2 3 1 3) | 0 (0 3 6 1 0 1 0 1) | 0 (0 0 3 3 3 1 1 1) |
| Lykario Prowler | 0 (0 2 6 3 1 0 0 0) | 0 (1 4 4 1 0 1 0 1) | 1 (0 3 6 1 1 0 0 1) | 0 (1 1 6 3 0 0 0 1) |

- The Survey Picket meets the aim. The Mayfly gets much further (3 expert games reached band 8; crews lost in 2
  games, were 5) and did not win. The Prowler is no better: half its expert games end with the crew dead.
- Duels, the start as built against the squads that ended its games (8 fights each, captains on both sides): all
  three beat a lone Scrap-Hound without losing crew. Against the Lykario pair of bands 3 to 4 (a Chaser and a
  Scrap-Hound, four boarders) the Prowler and the Mayfly lose every fight with the whole crew dead and the hull
  barely touched; the Survey Picket wins none and loses 3 of 8.
- As the Manager set it, this was the last round: **the Mayfly and the Prowler stay in as hard starts that the
  playtesters did not win in 12 games.**

**A correction:** the duel table of 2026-12-26 called a line "squad crew who boarded". It counted the enemy's crew
aboard the start. The tool now counts both and names them rightly.

**A second correction, which bears on difficulty:** Eco's F39 trim was in the game's squad files from the third
helpers' merge (commit 1369ecc) until the full squads were put back (56fd33d), while the report above called it
unmerged. The table "The two squad scales" was measured on a copy with the trim in, so its "tonight's squads" were
the trimmed ones. The eight-starts table was measured on a copy without it. The Normal games played since, on the
full squads and after Lori's reward trims, are the ones to go by: **the expert won 3 of 24 in the Outrider (1 in
8), the watcher 1 of 24.** Heromedel's answer that an expert winning about a fifth "is decent" was given on the
earlier figure of 7 of 32.

**Checks on the final code:** compile clean. Content check: 766 events, 110 squads, 1,918 choices, no problems.
Galaxy, mercenary, ship value, Vector, crew fight, fight (20 of 20) and save lockstep tests pass. Input 27 of 27,
co-op 22 of 22, quit mid-jump 3 of 3. LAN run, LAN vote and LAN transfer pass. Chaos: two seeds of 150 s with a
display, no failures (two jumps and a purchase between them: a light check). The starts' games were played before
Lori's last 37 events were merged, and the Easy games before the starts and those events were.

**Questions**

- **Q1.** Easy now: a fifth less enemy hull, the second ships of the mid-band squads left out, and at the end
  the Hull Missile dark and one escort fewer. An ordinary player wins about 1 game in 8 on it, a good one 1 in 6.
  Is that the Easy you want, or should it go further?
- **Q2.** The Mayfly and the Prowler: keep them as hard starts, or hide them until they can be won?
- **Q3.** Normal: on the full squads the expert wins 1 game in 8, not the fifth you called decent (see the second
  correction). Leave it, or use Eco's F39 trim on Normal after all?
- Carried over, still open: the Alliance victory's hardness, and the Colony Ship's fitting price.
