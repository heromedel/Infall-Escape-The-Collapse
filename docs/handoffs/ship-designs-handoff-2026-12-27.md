# Handoff: Infall: Ship Designs (2026-12-27)

Written for the coordinator of "Taking Over Infall". It assumes no recent context. Points to docs rather than
copying them. Session: Infall: Ship Designs (session_01QugZjicQ1gy5ZCRMWGD3iQ).

## 1. Role

**What I own:** the designed content of ships, as the game's XML content:
- **Hulls** (`ship.xml`): room layout, systems and where they sit, doors and airlocks, weapon mounts, base weapons,
  crew, and the enemy captain's plan (`<ai>`).
- **Loadouts** (`loadout.<hull>.<id>.xml`): variants of a hull, written as patches.
- **Squads**: which ships each race fields in each band, conduct (surrender and escape), and where they appear.
- **Weapons** designed from parts, and their prices.
- **Starting ships** for the player, and what unlocks them.
- **The enemy ships' strategies:** captain plans live inside each ship file, nowhere else (heromedel's rule).

**What I don't own:**
- Game code, and merging into the game: Infall: Godot Version.
- Prices and economy: Infall: Eco (it checks my numbers; I don't set the economy).
- Art: Infall: Arty.
- Events: Lori.
- Coordination: Infall: Manager.
- Design decisions: heromedel.

## 2. Where things are

**Branch:** `Cloud-C-ShipDesign`. The head at the time of writing is the commit that adds this file. My last content
commit is `f7043e1` (squads: Collapsing becomes Doomed).

| Path | What it is | One home? |
|---|---|---|
| `docs/godot-ships/<hull>/ship.xml` | Hull: layout, systems, mounts, crew, captain plan | **Yes, for layouts**: the ship XML is the only home of a layout. |
| `docs/godot-ships/<hull>/loadout.<hull>.<id>.xml` | Loadouts, patched over the hull | Draft; the game's copy is the home once merged. |
| `docs/godot-ships/*-band-ranges.md` | Per race: which hull or loadout flies in which bands | Yes, for band placement intent. |
| `docs/godot-ships/start-unlocks.md` | Starts and what unlocks each | Yes. |
| `docs/godot-ships/alpha-set-count.md` | Counts for Production's alpha goal | Snapshot. |
| `docs/godot-ships/morning-review-2026-12-26.md` | **The list of everything awaiting heromedel's review**, points 1-18 | Yes, for open review items. |
| `docs/godot-squads/*.xml` | Squads by race (`<race>-squads.xml`, `-2.xml`), neutral convoys, final fight variants, mercenaries, conduct by state | Drafts; the game's `infall-godot/content/squads/` is the home once merged. |
| `docs/godot-weapons/<id>/weapon.xml` | Weapons I designed | Drafts, as above. |
| `docs/godot-weapons/alpha-weapons-2026-12-26.md` | The 7 alpha weapons: role, price and which loadout carries each | Yes, for that batch. |
| `docs/ship-design-process.md` | **The rules for designing a ship**: band rules, shield check, power, placement | Yes. Read it first. |
| `docs/reference/weapon-budget-table.md`, `mawjig-cost-table.md`, `system-prices.md`, `drone-prices.md` | Building a weapon or system's charge time, price and cost per shot from its parts | Yes, for prices. |
| `docs/race-profiles.md` | Each race's tech tiers, naming style, crew traits and behaviour | Yes, for race facts. |
| `docs/gdd.html`, `docs/godot-version-decisions.md` | The design document and its Godot extension | Yes, for decisions. |
| `docs/handoffs/ship-designs-tools/` | My three check scripts (section 4) | Copies; they lived in a scratchpad. |

**In the game** (`Cloud-C-Godot-Version`, `infall-godot/content/`): ships, weapons and squads load from there.
That is what the game plays.

## 3. Current state

**Counts on my branch:**
- 25 hull folders.
- 67 hull and loadout files, all merged into the game and identical there.
- 94 squads across my squad files. The game also has its own 16 in `squads.xml`.
- 64 weapons in the game. 22 weapon folders are mine, including the 7 alpha weapons of 2026-12-26.

**Merged into the game:**
- All ship and loadout files.
- All weapons. The game's copies of 15 older weapons have since been edited by Godot Version (comment wording), so
  my drafts differ.
- The squad files, mercenaries, and the final-fight variants.

**Not merged:**
- **`f7043e1`:** "Collapsing" becomes "Doomed" in 13 squads' `where_states`. Godot asked for it; the game still says
  "Collapsing", which it treats as Doomed.
- **F39 trim (`ed14ce6`):** in 31 tiers of bands 3–6 it makes the second ship optional.
  - heromedel's decision: Normal and Hard keep tonight's full squads; Easy leaves those second ships out.
  - ed14ce6 is only the list of which ships are optional. Godot Version has already built Easy into the game as
    `easy="0"`/`easy="1"` attributes on the full counts.
  - So my squad files at the branch head carry `count="0-1"` where the game has `count="1" easy="0"`. Don't merge my
    squad files over the game's as they are: the game's are the home.
- **Draft fragments, never meant to merge as files:** `final-vector-short.xml`, `conduct-by-state.xml` and
  `squads-additions.xml`.
  - Godot folded the squads from `squads-additions.xml` into its own files.
  - `mercenaries.xml` was merged to a different place (the hire hook).

**Starts, round 3 results** (12 expert games each; the last round, set by Manager):
- **Survey Picket:** 1 win. Meets the aim.
- **Mayfly:** 0 wins, but much further than before: 3 runs reached band 8.
- **Lykario Prowler:** 0 wins.

The Mayfly and Prowler go to heromedel as hard starts the playtesters didn't win. Details are in morning-review
points 15–18.

## 4. How I work

**Docs to read first:**
1. `CLAUDE.md`.
2. `docs/ship-design-process.md`.
3. `docs/race-profiles.md`, for the race you're designing.
4. `docs/reference/weapon-budget-table.md` and `mawjig-cost-table.md`.
5. `docs/tag-styles.md`.
6. The race's `*-band-ranges.md`.
7. The game's existing ships for that race in `infall-godot/content/ships/`. Read real files; don't assume a format.

**Process for a ship or loadout:**
1. Find the role: what the race profile says the race fields at that tech tier, and which band it's for.
2. Lay it out in the hull XML:
   - Every system needs a tile of its own on the floor.
   - No console on a door tile.
   - A Med Bay shares a room only with unmanned systems.
   - Every ship has an airlock.
   - An EVA or EVB Dock sits on an airlock tile, or in a room whose airlock tile is free.
   - Mounts are coordinate points on the hull edge.
3. Arm it, then check power: the weapon system's level must be at least the sum of its weapons' power.
4. **Shield check:** can it get through the shields it will meet in its bands? Shields count in bars: level 2 is one
   layer, so an odd level wastes a bar. The Senti's Shield Projector is 1 bar per layer.
5. **Band rules:**
   - Each weapon's own `bands` attribute must cover the tiers that carry it.
   - No non-vanilla weapon types in band 1 (pierce, infection, chain, spores, lockdown, repair and the like).
   - No EVB suits in band 1.
   - Likely rule: nothing complicated in band 2, e.g. EVB docks.
   - Terran conduit damage is treated as vanilla Terran tech; that's an open question for heromedel.
6. Write the captain plan: target, hack and board lines, with weapon names matched to the game's display names.
7. Tag new design **Ai-Generated-Proposal** in the file's comment, and list it in the morning-review doc.
8. Run the checks below, commit, push, then message Godot Version (paths) and Eco (for pricing), copying Manager.

**Scripts** (`docs/handoffs/ship-designs-tools/`, run from the repo root):
- `layout.py <ship.xml>…`: overlaps, systems off the floor, consoles on door tiles, the Med Bay rule, airlocks,
  connectivity, and mounts inside rooms.
- `check.py`: every squad's designs exist, and plan weapon names match. Its one known false alarm is "Gat 2.1
  Twinshot", which the game accepts (name plus nickname).
- `self.py`: merges each loadout with its hull and checks power, odd shields, weapon bands against tiers, and the band
  1 and band 2 rules. About 45 lines of known noise:
  - the game's own squads;
  - conduit in band 1;
  - final fights, whose tiers cover bands 1–8.

  Diff its output before and after a change; never read the raw count.

**Conventions:**
- **Weapon names per race (race profiles):**
  - Terran: "Gat" codes plus a nickname.
  - Mecha: descriptive codes, e.g. HB-DR Heavy Beam.
  - Senti: number codes, e.g. 2L 01 B1.
  - Tentauri: tentacle words, not ocean ones.
  - Azurethea: insect parts.
  - Lykario: hunting words for their own guns; stolen guns keep their maker's name.
  - Malphen: named grimly by those who face them.
- Ship names follow each race's style too.
- Settings are written default first, e.g. `A: On > Off`.
- File formats are in section 2 and the game's existing files.

## 5. Who I worked with

- **Infall: Godot Version** (session_01TQ4qhujdUDh59Vp7VzLUu7).
  - I send paths and commits; it merges, measures with bot playtesters and squad duels, and reports win rates and
    causes of death.
  - It decides what merges, and asks for fixes (e.g. Collapsing → Doomed).
- **Infall: Eco** (session_01G3BUqXUfuSz6ffxJucQR68).
  - Prices every new weapon and loadout against the budget tables and flags anything off-scale.
  - Its findings are numbered in `economy-findings.md` on `Cloud-C-Economy` (F35, F37, F39, F41…). I apply them or
    explain why not.
  - Its rule: fix weakness with guns, hull or systems, never with more starting Mawjig.
- **Infall: Manager** (session_01LJ17ReKgHu92zGYaSduYc9). Queues work, relays heromedel's decisions and
  approvals, and gets a copy of every batch.
- **Lori** (events) trims events; I don't exchange with Lori directly. Eco and Godot relay what touches squads.

Messages cross often. When two sessions disagree, the latest relayed decision from heromedel wins. Ask Manager when
it's unclear, and don't flip files back and forth (see section 6).

## 6. Rules, lessons and pitfalls

**heromedel's rules I follow:**
- **No FTL in code:** no FTL names, code, art or text in code or content files (`CLAUDE.md`, hard rule). Cite "the
  genre baseline in docs/reference" instead. Note the file name `ftl-baseline.md` itself: Godot strips it from game
  comments, and my weapon drafts still cite it.
- **Mounts:** they are coordinate points on the hull edge, not hull art (`CLAUDE.md`, "Checking another session's
  feedback").
- **Make ships without asking:** when asked to make ships, weapons or similar content, do it and report. Discussion
  points and design rules wait for heromedel's approval; don't write them while still discussing.
- **Ship strategies stay in the ships:** put them in the ship files' captain plans, and write no separate AI
  documents.
- **Floor plans from Arty:** refuse any with systems bigger than one tile, or with an EVA or EVB dock not at an
  airlock.
- **Docks and airlocks:** a dock sits at an airlock (GDD 5D, Decided), and all ships have an airlock.
- **The Creative 3-6 Rule** (`CLAUDE.md`).
- **Number discussion points**, and work one high-level question at a time.

**Mistakes made and fixed (what a newcomer is likely to get wrong):**
- **Plan weapon names:** using a weapon's id or a guess instead of its in-game name (Hornet is "Mandible",
  Lanternfly is "Ocellus"). A wrong name silently does nothing. Run `check.py`.
- **Power:** under-powering weapon systems, especially self-powered pods (`own_power`). Run `self.py`.
- **Doors:** putting a Doors console on a door tile.
- **Labelled weapon systems:** forgetting `system="A"`/`"B"` labels on hulls with two weapon systems.
- **Weapon bands:** placing a loadout in squad tiers below its weapons' `bands`.
- **Duplicate weapons:** copying an existing weapon's numbers. The first Antenna was the Tentauri Grasp exactly.
- **Weak builds:** designing too weak and calling it right before measuring. My first Short-run final fight was won 20
  of 24 by playtesters and was withdrawn.
- **Flipping a pushed change:** I pushed the F39 trim, reverted it, and re-applied it within minutes while messages
  crossed. Wait for a settled decision before pushing anything that changes difficulty.
- **git:** `git revert -q` and `git cherry-pick -q` are not valid options. With `&&` chains a failed command can let a
  later `--amend` rewrite the wrong commit. Check `git log` after any history edit.
- **Trusting another session:** don't take another session's claim about how the genre or the game works without
  checking the source (`CLAUDE.md`).

## 7. Open items

**For heromedel** (all in `docs/godot-ships/morning-review-2026-12-26.md`):
- **Points 1–14:** tonight's designs for review, all tagged Ai-Generated-Proposal: new hulls (Lykario Whelp, Lykario
  Den, Senti Index), the alpha loadouts and squads, the 7 alpha weapons, and the first EVA Dock design (the Lykario
  Leaper).
- **Point 12:** whether Terran conduit damage counts as vanilla in band 1.
  - The final fights' tiers cover bands 1–8, so a Short run meets a band 3+ weapon at band 4.
  - The Mecha raider squad's EVB dock in band 2 has since been moved by Godot.
- **Point 15:** Eco's suggestions, not done: stronger Thistledown guns (2 damage a volley against the Outrider's 4),
  and a third mount on the Nodule so stores have something to sell it.
- **Point 17:** hull 40 on two starts breaks Eco's F20 rule of hull 30 for starts. If kept, a shield level could
  replace it at the same value.
- **Point 18:** the Mayfly and Prowler stay as hard starts. If the Prowler should be winnable, the fix is likely fewer
  crew sent across (piloting or playtester behaviour) or crew that survive boarding, not more systems.

**For Godot Version:**
- Merge `f7043e1` (Collapsing → Doomed).
- The Malphen Growth squad sends two ships in band 1 against Eco's one-ship rule (Godot's own `squads.xml`, its call).

**Next steps for whoever takes this on:**
1. Read section 4's docs.
2. Re-run `self.py` and `layout.py` on anything you touch.
3. Take new work from the coordinator, and keep sending every batch to Godot and Eco.
