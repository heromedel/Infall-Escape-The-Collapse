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
| Systems | 27, every GDD 8 system in play but the Senti battery (Backup Battery exists) | all |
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
2. **The Senti system battery** (GDD 8; README). Godot; Eco prices it.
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
4. **Mercenary events for every race** (GDD 7G): Lykario, Mecha, Tentauri, Senti and Terran exist; Azurethea and
   Malphen do not. Lori.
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
