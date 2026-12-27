# For heromedel's morning review (2026-12-26)

Infall: Ship Designs' overnight work for the Godot finish (Manager's list B1–B5). Everything below is
**Ai-Generated-Proposal**; files are in `docs/godot-ships/` and `docs/godot-squads/`.

1. **B1, Short run.** `vector-frame/loadout.vector-frame.short.xml`, the "Unfinished Vector Frame": the same rooms and drive,
   hull 18, two shield layers, a hull missile and a light laser, no Hull Polarizer. `godot-squads/final-vector-short.xml`:
   it meets a Short run's band 4 with one Light Attack Frame; the full frame and two escorts stay for bands 7–8.
2. **B4, Tentauri start.** `tentauri-scout/loadout.tentauri-scout.thistledown.xml`, "Thistledown". The Burr is an enemy design
   (hull 8, two Defense Lasers that land 1 damage a volley through one layer). Thistledown: hull 30, a Siphon (missile with
   ion) and a Coil, the Supershield, 3 crew.
3. **B3, starting ships.** Mecha **Scout Frame** (the battle-cross with its Hull Laser and an EVB Dock), Azurethea **Mayfly**
   (the Vein Moth), Senti **Survey Picket** (the Relay Picket, AAA 3), Malphen **Nodule** (the Cyst with Flesh Mortar, Bone
   Flak and a Lymph Gland). Each has hull 30 and 3 crew.
4. **B2, squads.** `godot-squads/squads-additions.xml`: 10 squads filling the race × state gaps (its table shows what was
   already covered), plus three gunless refugee transports. No convoy for the Mecha, Lykario or Malphen and no Tentauri
   convoy of their own, as the race profiles say; Tentauri escort other races' convoys instead. Pirates: only the Mecha
   (new `mecha-pirates`) and Lykario (the existing Pack) turn to crime in the profiles.
5. **B5, Senti crew killers.** A hit hurts only the crew on the tile it lands on, and their plans aimed at the Med Bay and
   Life Support, usually empty. Now their crew weapons aim at the room with the most enemy crew (new plan target
   `crowded`, G33) and at the Med Bay only while crew are in it (new condition `enemyCrewInMedbay`, G34). The Census
   Picket trades its 1B 02 V1 for the anti-bio beam; the Quiet Ledger adds a bio bomb (4 missiles).

Judgment calls: hull 30 and 3 crew on every start; the start names (Thistledown, Mayfly, Nodule from the naming themes;
Scout Frame, Survey Picket descriptive); a bomb on the Quiet Ledger (Senti "occasionally" use bombs, 2026-10-30).

## Added later in the night

6. **B1 revised** after Godot Version's Expert playtests (Short-run squads reach the rim with 3–4 ships): target about a
   third of Expert Short runs won at the last fight (Production's goal; Infall: Eco, F20). Each band 1–4 line gets one
   more light escort (`godot-squads/final-vector-short.xml`); my lighter frame is withdrawn.
7. **S1, conduct by state.** `godot-squads/conduct-by-state.xml`: one table, race × cluster state (Doing Fine,
   Struggling, Doomed, Border, Refugee, Occupied), giving who surrenders, who flees, who fights to the death (only doomed
   Senti) and how each opens a hail (a new `mood`). Each row cites its race profile point; Border, Refugee and Occupied
   are extrapolated where the profiles are silent.
8. **S2–S9, every race by band range and cluster state** (Manager approved for tonight). Each race has a range table in
   `godot-ships/<race>-band-ranges.md` (bands 1–3, 4–6, 6–8, GDD 5J, or the reason a hull stays in one range) and a
   squads file in `godot-squads/<race>-squads.xml`:
   - **Terran:** Outrider Picket and Long Patrol, Scrapper Junker, Sellsword Hireling and Veteran; 9 squads (15 with
     the existing).
   - **Mecha:** Wingman Frame, Lancer Frame; 6 squads.
   - **Tentauri:** Bramble, Seedling, Thicket; 4 squads (one escorts other races' refugees).
   - **Azurethea:** Dragonfly, Emperor Moth, Hive Carrier; 4 squads.
   - **Senti:** Sounding Picket (lets the Senti appear from band 1), Curator; 4 squads.
   - **Lykario:** two **new hulls**, the Whelp (bands 1–3) and the Den Ship (bands 6–8), no art yet; 4 squads.
   - **Malphen:** Callus (a thick Polyp for bands 3–6); 4 squads.

   Judgment calls: which states get which squad, and the Border, Occupied and Refugee behaviour where the race profiles
   are silent. Names follow the naming themes (seeds, flying insects, growths) where a race has one.
9. **After pricing and playtests (later in the night).**
   - **Squads:** Eco's small fixes applied (lone-ship tiers, the Junker as a band 2–3 ship, Malphen Hunger and Last
     Passage trimmed); the bands 3–6 squad sizes are left until Godot measures them. Eco finds the new mid-band squads
     about 1.5× the game's existing squads, though within his budgets. **Which scale is right is yours to decide.**
   - **Starts revised:** the Mayfly (4 crew, Doors), Survey Picket (a laser in place of a beam) and Scout Frame (a light
     laser beside the Hull Laser) after losing early. The Thistledown and Nodule reach the last bands as they are.
   - **S11:** two neutral convoys (`godot-squads/neutral-convoys.xml`, a new "neutral" faction). Both second-opinion
     items are already done in the game and can close (`second-opinion-2026-12-26.md`).
   - **Start unlocks:** `start-unlocks.md`. Each new start unlocks by meeting its people as their profile describes
     (spare the Azurethea, deal with the Mecha, trade records with the Senti, feed a Malphen growth), with a band
     fallback.
10. **Alpha set reached: 25 hulls, 80 loadouts** (`alpha-set-count.md`), fewest-first. One new hull, the **Senti Index**
    (bands 5–8, no art yet). Final-fight variety: `godot-squads/final-vector-variants.xml`, escort replacement pools by
    meeting and run length (the game already mends only part of the Vector Frame's hull). Three earlier files were over
    power and are fixed (Wingman, Scout Frame, Nodule).
11. **Alpha squad set: 110 squads** (Production's goal about 105). 47 more (`godot-squads/<race>-squads-2.xml`),
    races with the fewest first (Lykario and Malphen 9, Tentauri, Azurethea and Senti 8, Mecha 5), using the new
    loadouts; one ship in bands 1–2 and pairs later, nearer the game's existing scale. Pirates: Lykario Pirates added;
    with the Terran and Mecha pirates, every race whose profile turns to crime now has them. **Mercenary ships**
    (`godot-squads/mercenaries.xml`): the ship each race hires out by band, per GDD 7G (none for Azurethea or Malphen),
    and a mercenaries squad for each hiring race.
12. **Self-check against `ship-design-process.md`** (Manager's suggestion), by a script that merges each loadout with
    its hull: weapon power against each weapon system's level, odd shield levels, each weapon's own `bands` against the
    tiers that carry it, the band 1 rules (no non-vanilla weapon types, no suits) and EVB docks in band 2 (Likely).
    Fixed: the Metastasis (weapons 4 → 5) and Tumour (Weapons B 2 → 3) were under power; the Abscess and Biter carried
    weapons below their bands (the Abscess now has Flesh Mortar in place of the Brood Swarm; the Biter is band 3);
    the Sounding Picket's shield-piercing laser became a breach laser for band 1; band 1 Malphen tiers no longer carry
    infection; EVB docks are out of band 2 in my squads; two lone light ships got an optional second ship.
    **Not changed, for your call:** Terran conduit damage on GATOS lasers (in band 1 throughout the game, so read as
    vanilla Terran tech); the final fights' bands 1–8 tiers (met only at the end); Godot Version's own band 2 suit-dock
    tiers (mecha-raiders).
13. **Alpha weapons: 7 new, 64 in all** (`godot-weapons/alpha-weapons-2026-12-26.md`): Ink and Lash (Tentauri),
    HB-DR Heavy Beam and Beam Battlesuit (Mecha), Marrow Lance (Malphen), Antenna (Azurethea), Pounce (Lykario), each
    for a role its race profile names but had no weapon for, priced from parts, each given to one loadout and shield-checked.
    Also Eco's F35 squad trims and mercenary pay applied (single ships in bands 1–2, optional second ships in the
    heaviest pairs, Mecha 3-jump contracts, Lykario and Tentauri pay).
14. **First EVA Dock design: the Lykario Leaper** (`packrunner/loadout.packrunner.leaper.xml`, bands 3–5): a
    Packrunner that stole an EVA Dock instead of a teleporter, five crew so two can cross while three fly it. In two
    Lykario squads at bands 3–4. The Malphen were not given one: their race profile has them board by a launch
    mutation, not a suit.
15. **Three weak starts revised** (Godot Version's duels and runs: none left the first bands; Eco F41: cheapest starts):
    - Survey Picket: Engines 2, and the 2L 01 B1 breach laser in place of the beam (weapons 4); reactor 10.
    - Mayfly: a fifth crew member, Med Bay 2 and Doors 2 against boarders; reactor 10.
    - Packrunner: a new start loadout, the **Lykario Prowler** (`packrunner.prowler`), so the enemy Packrunner is
      unchanged: the Pounce missile on a third mount (weapons 3), a fifth hunter, Med Bay 2, reactor 11. The start
      list would point at `packrunner.prowler` in place of `packrunner` (Godot Version's file).
    **For you, not done:** Eco also suggests the Thistledown's guns (2 damage a volley against the Outrider's 4: a
    two-shot Coil) and a third mount on the Nodule so stores have something to sell it.
    **Also for you (Godot's Q1):** the F39 mid-band trim is on this branch (ed14ce6), not merged; Godot's bot data says
    it would help an ordinary player and cost a good one nothing.
16. **heromedel's answers (relayed by Manager, 2026-12-26), Decided:**
    - Q1: Normal and Hard keep tonight's squads as built (an expert winning about a fifth is decent).
    - Q2: Easy gets the squad cut. The F39 trim (ed14ce6, 31 tiers of bands 3–6) marks which second ships are optional;
      Easy leaves them out, Normal and Hard keep them. So ed14ce6 is the list of optional ships, not the squads as played
      on Normal: when Godot Version builds it, the full counts stay for Normal and Hard.
    - Q3: the revised starts (Survey Picket, Mayfly, Lykario Prowler) are fine.
    Recording only; Godot Version builds when heromedel says go.
17. **Starts, round 3 (2026-12-27, Manager for heromedel):** Prowler + Doors 1 (432.30), Mayfly hull 40 and a Terran
    guard (399.86), Survey Picket hull 40 (425.67); Eco's prices. **For you:** hull 40 breaks Eco's F20 rule that
    starts have hull 30, as in the genre. If they win, Eco suggests a shield level for the same strength at the same
    value, which would bring them back to hull 30.
18. **Starts, round 3 results** (Godot Version, 12 expert games each, seeds 4600–4611); the last round, per Manager:
    - Survey Picket: 1 expert win, so it meets the aim.
    - Mayfly: 0 wins, but it gets much further (3 games reached band 8), and crew-killed endings fell from 5 to 2.
    - Prowler: 0 wins, no better. 6 of 12 ended with the crew killed, mostly by pirates; its own boarders leave three to
      defend against about four in duels.
    The Mayfly and Prowler go to you as hard starts the playtesters didn't win. **For you:** if you want the Prowler
    winnable, its likely fix is fewer of its crew sent across (a captain or playtester matter) or a crew that survives
    boarding, not more systems.
