# Gap list: what the Godot build still needs for a complete game

Written by Infall: Production on 2026-12-26 at heromedel's word, relayed by the Manager, for Infall: Godot Version
and the Manager. Measured from `origin/Cloud-C-Godot-Version` at 8197402 (the 2026-12-26 bug hunt) against the GDD,
`docs/godot-version-decisions.md`, `docs/production-goals.md` (Goals P to D), the build reports in `docs/handoffs/`,
`docs/items-needing-second-opinion.md` and the build's own README. Everything here is **Ai-Generated-Proposal
(2026-12-26)** except where a point or heromedel is cited. "Complete game" means Goal C (alpha) with Goal D's
balance, onboarding and settings rows; sound, key art and event art stay out, as heromedel's art note asks.

## What the build has (so nobody rebuilds it)

| Area | In the build | Goal C target |
|---|---|---|
| Races | all 7, with traits, XP rates, systems and crews | 7 |
| Ships | 22 hulls, 30 loadouts (Terran 6, Azurethea 4, Malphen 3, Mecha 3, Tentauri 3, Senti 2, Lykario 1) | about 25 hulls, 80 loadouts |
| Squads | 16, one scaling squad per faction plus pirates, scrappers, checkpoint, census, hunt and four finals | about 105, several per race and state |
| Weapons | 57 (Terran 16, Senti 11, Mecha 8, Azurethea 6, Tentauri 6, Lykario 5, Malphen 5) | 64 |
| Systems | 27, every GDD 8 system in play; the Senti battery is the Backup Battery | all |
| Events | 159 in 13 files, 121 blue choices | about 770 |
| Victories | the rim and the Last Fleet, Tech (one of each pair, a rival), Alliance (all seven), Vector Drive | Tech in full; the others heromedel keeps |
| Multiplayer | server and clients, LAN by IP, split screen to six, assignments remembered | every section 4 setting |
| Rest | 8 bands, all 2R states and At War, saves that reload exactly, logs, settings in six tabs, difficulty Normal > Easy > Hard, three playtesters, chaos and lockstep tests | |

## The gaps, in order

Order: first what makes the game wrong, then what the design decided and the build lacks, then enemies that fight
as players do, then content depth, then balance, then onboarding and modding. Each row names the session whose work
it is; "Godot" alone means no other session is needed. Help rows go through the Manager.

### 1. Known wrong (Godot)

1. A crew member regrowing in a Growth Organ is whole after a Continue (bug hunt, Not fixed).
2. Senti crew killers kill almost no crew: 0.83 a fight for the pickets, 0 for the Census (build report 2026-11-14,
   Not built). Either the weapons or the captains' use of them is off. Ship Designs checks the numbers if the
   weapons are at fault.
3. The save's sixteenth-digit drift (Not fixed): harmless by the report, so last.

### 2. Decided or Likely in the design, missing from the build

1. **Weapon slots by system level and one system per mount** (GDD 8M; README, Not in this build yet). Godot;
   Ship Designs rechecks each ship's mounts once the rule is in.
2. ~~The Senti system battery~~ Corrected by Godot Version 2026-12-26: built as the Backup Battery system, on Senti ships since 2026-11-14. The README's "Not in this build yet" line is stale.
3. **Vote and lock-in settings and player profiles** (GDD 4L, 4M; GV 4G; README). Godot.
4. **Admiral transfer when the host quits** (GDD 4N, 4O; GV road map). Godot.
5. **Turn Mode** (GDD 4I): not seen in the scripts. Godot, after 3.
6. **Instant saves at the end of a changed tick, no save button** (GDD 11D, Proposed) and **saves carrying their
   own copy of the ship folders** (11C, Proposed): the build saves hand-readable JSON on demand. Godot; heromedel
   says whether 11C and 11D are wanted now.
7. **Events come from the situation and choices matter** (GDD 9D, 9E, heromedel 2026-11-14): built for arrivals;
   the doomed Senti store behind a fight is the listed gap. Godot with Lori.
8. **The Classic group of settings** (GDD 1K, Likely): the classic choices exist (Terran Ship Conduits off, Beams vs
   Shields, classic Generator) but sit in Game and Battle, not in one group. Godot, small.

### 3. Enemies that fight as the player can (Godot, Ship Designs for conduct)

1. Enemy captains use the yard, the EVA Dock and charge weapons (build report, Not built).
2. Enemy captains use the Lymph Gland, Hacking, Mind Control and the Hull Polarizer where their ships carry them
   (unchecked; the systems are new).
3. Squad conduct per state (GDD 2R): who surrenders, flees or fights to the death by Doing Fine, Struggling,
   Doomed, Refugee, Occupied, Abandoned. The build has conduct per squad. Ship Designs writes the table; Godot
   reads it.

### 4. Content depth (the long tail)

Per race, measured against `production-goals.md` section 2 (the per-race set). Ship Designs for ships, loadouts
and squads; Lori for events; Eco prices each batch. Batches of one race at a time, Terran first since the player
starts there.

| Race | Ships now | Loadouts now | Wanted | Events gated to the race | Wanted |
|---|---|---|---|---|---|
| Terran (GATOS) | 6 | 9 | 3 to 4 hulls with bands 1–3, 4–6, 6–8 loadouts each | 16 | 93 |
| Mecha | 3 | 5 | same | 14 | 93 |
| Senti-GPH | 2 | 2 | same | 10 | 93 |
| Tentauri | 3 | 4 | same | 8 | 93 |
| Azurethea | 4 | 4 | same | 8 | 93 |
| Lykario | 1 | 2 | 2 more hulls | 7 | 93 |
| Malphen | 3 | 4 | same | 5 | 93 |

Event counts are the files' `races=` gating: 68 events name a race (18 of them "any" as well), 92 name none and
serve as the shared pool, against 120 wanted there. So the race pools are the thinner side: about 70 of 650. The per-race set also asks for 15 squads a race; the
build's one scaling squad per faction can stand until the state conduct of 3.3 exists, then each state gets its
own squad rows.

Specific holes before the counts:

1. **Loadouts by band range** (GDD 5J; heromedel 2026-10-23): most hulls have one loadout. Every hull needs its
   bands 1–3, 4–6 and 6–8 version, or a stated reason it only appears in one range. Ship Designs.
2. **Blue choices for every race's crew and tech** (Goal C): 121 exist; a pass so each race's trait and each
   race system appears in at least three events. Lori with Ship Designs' system list.
3. **Convoys and neutral squads** (Goal B): none. Ship Designs.
4. ~~Mercenary events for every race~~ Corrected by Lori 2026-12-26: GDD 7G's table says the Azurethea and Malphen
   are not hireable, so the five mercenary races are complete. Lori's four new mercenary events are other races'
   mercenaries met in Azurethea and Malphen space, flagged for heromedel.
5. **Items needing a second opinion**, still open: two weapon systems on the Hijacker and Burr (now possible under
   8L), the Polyp's growth organ growing crew, ship values from parts, the growth organ's placeholder price, 15 crew
   damage a hull point, mercenary prices, and the event reward mix (Eco: 17 low, 6 medium, 2 high, 4 tiny against
   the genre's lean to medium and high). Ship Designs and Eco.

### 5. Balance (Eco, with Godot's playtesters)

1. The expert wins a fifth of its runs against heromedel's third (build report Q1).
2. The Alliance victory went unwon in 20 tries (Q2); the Vector Drive's 242.01 for The Colony Ship was never paid
   (Q3). Both need heromedel's intent before Eco tunes them.
3. Difficulty settings exist (Normal > Easy > Hard); what each changes should be written in GV and checked over
   whole runs per race start (Goal D, Balance).
4. Hidden band tuning (GDD 2H) and the reward curve in bands 7–8 (economy findings F4).

### 6. Onboarding, settings, modding (Godot)

1. Band 1 teaches through play (standards): hints exist; a pass with the careless playtester's first-fight log.
2. Mod loading from a folder beside the game, tested with a sample mod (Goal D; GDD 11A, 11B). The loader already
   reads plain images for mods; a `mods/` folder and one sample ship folder would close it.
3. Logs and debug commands listed in one doc (coding rule 10).
4. A Windows build after each milestone (overnight report Q9).

## Needs new art (for heromedel, off the critical path)

Everything below runs today on the GDD 5K and 8J fallbacks or on existing art; none blocks a row above.

1. Hulls for the 17 ships drawn from their floor plans (all but the Outrider, Hijacker and Cutpurse, Light Attack
   Frame, Patrol Cutter and Tentauri scout).
2. Crew sheets for the Azurethea, Senti, Lykario and Malphen (GV 7F lists what is filled in); tokens stand in.
3. Weapon tiles for the roughly 50 weapons without art.
4. Map region art, backgrounds per hazard, event images, race portraits for the hail window (GUI goals).
5. The game's visual identity and title art (GDD 10B, Open).

## Suggested first night

Rows 1.1, 1.2, 2.1, 2.3, 3.1 and 6.2, then the Terran batch of 4 (loadouts by band range for the six Terran
hulls, with Eco's prices) if Ship Designs is awake. Those are the pieces that make the game right and open the
pipeline for the long tail; everything else is content that can arrive in any order.

## Batches for the helpers (added 2026-12-26, for the Manager to route)

Godot Version's own list agrees with section 4 above: the biggest gap is content. These are the batches, sized so
each helper has one open at a time (about 12 events, one race's loadouts, one table). Order within a helper is the
order to send them. Each batch lands as files in the Godot content format, since that is now the form a coder
builds from; Eco prices every Ship Designs batch before it goes in.

### Lori: events and quest text (per-race set: Doing Fine 45, other states 48 per race; shared pool 120)

| Batch | What | Count |
|---|---|---|
| L1 | Terran Doing Fine: hostile, neutral, distress, items, with GATOS blue options; fills the base set the build's 16 Terran events started | 12 |
| L2 | Terran Struggling and Doomed: raiders, fleeing bands, what a doomed GATOS cluster offers and asks | 12 |
| L3 | Terran Refugee, Occupied (as occupied by the Mecha) and Abandoned | 12 |
| L4 | Mecha Doing Fine and Border, with Mecha blue options (integration, suits) | 12 |
| L5 | Mecha Occupied (as occupier), Struggling, Doomed | 12 |
| L6–L15 | Tentauri, Azurethea, Senti-GPH, Lykario, Malphen: two batches each, Doing Fine then the other states | 12 each |
| L16 | Shared pool: hazards to 2 per hazard (6 more), the 8 collapse distance texts (2B), nothing texts to 6 | 12 |
| L17 | Shared pool: generic distress and items to the section 3 counts | 12 |
| L18 | Shared pool: neutral and unclaimed clusters, generic abandoned; mercenaries met in Azurethea and Malphen space are other races' (7G) | 12 |
| L19 | Quest chains: 6 generic chains (section 3) and 3 per race, once heromedel says what a quest chain is in Infall (not in the GDD yet; Godot Version's list names them) | 6 chains first |
| L20 | Store texts: 4 per race per state where the stock changes (with Eco's E1) | as E1 needs |

### Ship Designs: squads, loadouts, starting ships

| Batch | What |
|---|---|
| S1 | Squad conduct per cluster state (GDD 2R): one table, who surrenders, flees, fights to the death, hails how, by state; Godot reads it for every squad |
| S2 | Terran loadouts by band range (5J): the six Terran hulls, each with bands 1–3, 4–6, 6–8 or a reason it stays in one range; alternates where pirates have them |
| S3 | Terran squads per state (15 per the per-race set): patrol, convoy with escort, lone ship, raiders, hijackers, fleeing band, border group, refugee convoys, occupier patrol and resistance, scavengers; filled to Eco's F6 budgets |
| S4 | Mecha loadouts and squads per state, same shape |
| S5–S9 | Tentauri, Azurethea, Senti-GPH, Lykario (plus 2 more hulls), Malphen: loadouts and squads per state, one race a batch |
| S10 | Starting ships for the other four races (7C): one starting ship each for the Tentauri, Azurethea, Senti-GPH and Lykario (Mecha and Malphen as heromedel decides), with its unlock condition; each goes to heromedel for approval, as the Patrol Cutter did |
| S11 | Neutral convoys (2) and the open second-opinion items: two weapon systems on the Hijacker and Burr, the Polyp's growth organ |

### Eco: store stock and prices

| Batch | What |
|---|---|
| E1 | Store stock by race and cluster state (2R, per-race set Store row): a weight table per state, what sells doing fine, struggling, as occupier, when refugees; Abandoned has no store (built) |
| E2 | Price each Ship Designs batch as it lands (S2 onward); the growth organ's table price; mercenary prices; 15 crew damage a hull point |
| E3 | The event reward mix against the genre's lean to medium and high, applied to Lori's batches as they land |
| E4 | Whole-run balance per starting race once S10 exists; difficulty levels written up; bands 7–8 rewards (F4) |

### Needs heromedel before a batch can start

1. What a quest chain is in Infall (L19).
2. Which races get starting ships at alpha, and whether the Mecha and Malphen do (S10).
3. The Alliance and Vector Drive intent (section 5) before Eco tunes them.
4. GDD 11C and 11D saves (section 2.6).

**Routing (Manager, 2026-12-26, approving for heromedel tonight):** Godot Version's own asks to Lori, Ship Designs and
Eco were already out, grouped by cluster state across races; the Manager added S1 and E1 and told Ship Designs to do
loadouts by band range one race at a time, Terran first. For tonight, quest chains are built as linked events and
the four new starting ships as Ai-Generated-Proposals for heromedel's morning review. Alliance and Vector Drive
tuning and GDD 11C and 11D wait for heromedel.

**Progress (Godot Version via the Manager, 2026-12-26 01:35 MST):** done tonight so far: the store held against the
squad (doomed Senti store first, 2.7), hazards in the situation's roll, weapon slots by system level with mounts per
system (2.1), Ship Designs' four new starting ships and the Thistledown, Eco's 30-hull minimum for starting ships.
Next: Growth Organ on Continue (1.1), vote and lock-in (2.3), enemy captains using the newer systems (3.2), Eco's
store stock table (E1).

**Progress (Manager, 2026-12-26, about 01:50 MST):** Lori 140 state, hazard and chain events, 32 store texts, 23 blue
choices and 24 shared events (`docs/godot/events-shared.xml` on Cloud-C-Lori); Ship Designs loadouts and squads by
state for all seven races, neutral convoys and start unlocks; Eco findings F20 to F33. If those land, the event count
goes from 159 to about 320 and the squads past 105 in one night.

## Fresh count (Production, 2026-12-26 about 02:20 MST, from Cloud-C-Godot-Version at b9320e9)

| Content | Was (8197402) | Now | Alpha target |
|---|---|---|---|
| Hulls | 22 | 24 in the build; 25 with Ship Designs' Senti Index (`docs/godot-ships/alpha-set-count.md`, not yet merged) | 25 |
| Loadouts | 30 | 55 in the build; 80 with Ship Designs' last batch of 25 | 80 |
| Squads | 16 | 63 in 10 files: by race 35, by state 10, convoys 2, the original 16 | about 105 |
| Weapons | 57 | 57 | 64 |
| Systems | 27 | 27 | all |
| Events | 159 | 338 in 20 files; 257 blue choices; 194 gated to a race (Mecha 46, Terran 32, Senti 27, Tentauri 25, Azurethea 24, Lykario 24, Malphen 17), 144 shared; 205 gated to a cluster state | about 770 |

Rows closed tonight by the build: 2.1 weapon slots by level, 2.3 votes and the vote indicator (Event Choices and
Pause Control settings), 2.7 the doomed Senti store behind a fight, 3.3 conduct by race and state, 1.1 regrowth
across Continue, E1 store stock by state, part of 3.1 (captains store charge weapons). Still open from the first six:
1.2 the Senti crew killers (no fix seen in the log), 2.4 Admiral transfer, 2.5 Turn Mode, 2.6 saves 11C and 11D,
3.1 captains using the yard and EVA Dock, 3.2 captains using the Lymph Gland, Hacking, Mind Control and Hull
Polarizer, 6.2 the mod folder. Weapons stay at 57 of 64.
