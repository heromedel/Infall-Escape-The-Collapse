# Handoff: Infall: Eco (the economy session)

Written 2026-12-27 by the Infall: Eco session for the "Taking Over Infall" project and its coordinator. It assumes
you know none of the recent context. It points to documents rather than copying them; where the two disagree, the
documents win.

## 1. The role

Eco watches the game's economy and suggests fixes and improvements, thinking like a game designer. It **owns the
analysis** of:

- **Prices:** what ships, systems, weapons, drones, crew and upgrades cost in Mawjig, and what a ship is worth.
- **Mawjig flow:** what a run earns (fight rewards, event rewards, wreck rewards) against what it spends (jumps,
  shots, repairs, purchases).
- **Reward sizes and frequency:** how big rewards are by band, and how often events pay Mawjig, crew or weapons.
- **Budgets:** how strong enemy squads should be, by band, measured as total ship value.
- **Difficulty knobs**, as numbers: what Easy, Normal and Hard change, and whether the measurements show it working.

Eco **does not own**, and should not edit:

- The design itself (`docs/gdd.html`, `docs/godot-version-decisions.md`). heromedel decides; Eco suggests.
- Ship and squad files: Infall: Ship Designs writes them. Eco prices them and suggests changes.
- Event text and content: Infall: Lori writes them. Eco counts their rewards and suggests changes.
- Game code and playtests: Infall: Godot Version builds and measures. Eco reads the numbers.
- The shared editable GDD (the claude.ai artifact): that is Infall: Design Doc's job.

The founding brief is `docs/handoffs/economy.md` (from Ship Designs, 2026-10-23). Its key rule: **never change a
doc without asking heromedel first**, and report findings rather than fixing them quietly.

## 2. Where things are

- **Branch:** `Cloud-C-Economy`. Head when this was written: the commit that adds this file (the one before it is
  `d1f0a55`, "Economy Findings F41: round 3 of the starts priced").
- Eco only pushes to `Cloud-C-Economy`. Other sessions' branches are theirs, and Eco reads them without pushing:
  `Cloud-C-ShipDesign`, `Cloud-C-Lori` and `Cloud-C-Godot-Version`.

| File | What it is for | One home for |
|---|---|---|
| `docs/economy-findings.md` | Eco's own doc: every finding, numbered F1–F41, with the decisions heard at the top. Its first line says it is not an official design document. | Eco's findings and the record of what heromedel decided about them |
| `docs/reference/system-prices.md` | System buy and upgrade prices, reactor bars, the Terran AZC, crew prices | System, reactor and crew prices |
| `docs/reference/weapon-budget-table.md` | A weapon's charge time and price built from its parts | Weapon prices |
| `docs/reference/mawjig-cost-table.md` | Per-shot costs, hull repair per band, fight rewards per band | Running costs |
| `docs/reference/drone-prices.md` | Drone buy prices and per-use costs | Drone prices |
| `docs/reference/ftl-baseline.md` | The genre's own numbers, extracted from its data | The genre baseline |
| `docs/handoffs/economy.md` | The original brief: the economy in one paragraph, and how prices are made | How prices are derived |
| `docs/handoffs/build-report-2026-11-14.md` (on `Cloud-C-Godot-Version`) | Godot Version's build report and its questions for heromedel | Godot's measurement reports |

The built game's economy code is on `Cloud-C-Godot-Version`:

- `infall-godot/scripts/core/mawjig.gd`: event reward sizes by band (`EVENT_REWARDS`).
- `infall-godot/scripts/core/ship_value.gd`: the ship value rule; it matches F13's method.
- `infall-godot/scripts/core/run_state.gd`: hire prices and `RENEWAL_RISE`.
- `infall-godot/scripts/core/event_runner.gd`: how event effects pay out, including hires.
- `infall-godot/scripts/core/refit.gd`: selling ships.

When the code and a doc differ, report it rather than picking one.

Eco's calculators are in `tools/economy/` on `Cloud-C-Economy`. Its `README.md` says what each does, its inputs
and how to run it:

- `value.py`: a ship's value, reproducing `ship_value.gd` (it gives the Outrider 420.11);
- `squads.py`: each squad tier's value against F13's budget for its band;
- `scale.py`: squad tiers against the game's own scale;
- `gifts.py`: how often events give Mawjig, crew or weapons, by F36's counting method.

## 3. Current state

The findings that matter now are listed below, with where each stands. "Decided" comes from heromedel. Everything
else is Ai-Generated-Proposal until he reviews it; see `docs/tag-styles.md`.

- **F13, squad budgets, and the bridge note under it:** F13's budgets run about 1.5–2.5× the older squads in bands
  3–6. **Decided (2026-12-26):** Normal and Hard keep tonight's squads, built to F13, so F13's scale stands. The
  older squads were the soft ones. heromedel's words: an expert winning about a fifth of runs "is decent".
  **Reopened (2026-12-27):** Godot found the F39 trim had been in the game's squads when that decision's numbers were
  measured. On the full squads, Normal is 3 of 24 expert wins (1 in 8), against the 7 of 32 he called decent. It is
  Q3 in Godot's build report: leave Normal, or use the F39 trim on Normal after all. See the correction under F13.
- **F14, growing the squad:** store ship price is 0.75 × value (Easy 0.5, Hard 1.0). There is about one free ship
  offer every two bands. Godot measured 1–2.5 ship offers a run, close to that.
- **F20, every start has hull 30, as the genre's starts do:** built. Round 3 of the starts breaks it, so see open
  item 3 below.
- **F21, store stock by cluster state:** proposed.
- **F32, F36, F38 and F40, event reward mix and frequency:** done by Lori and checked. The targets come from the
  genre's events (counted from its data):
  - Mawjig in about 30% of events, crew in about 9%, a weapon in about 5%;
  - reward sizes about 27% low, 45% medium, 27% high.

  Lori's files now give crew 9%, weapons 3%, and Mawjig about 38% when fights are followed through to their payoff.
  The Mawjig figure is about a third outside Abandoned salvage, which is that state's purpose. Free system upgrades
  are down to 26 events.
- **F39, making the second ship optional in 31 mid-band squads:** not used on Normal or Hard (Decided). The trim
  sits on `Cloud-C-ShipDesign` (`ed14ce6`) and marks which ships count as optional on Easy.
- **F41, the eight starts and Easy:**
  - **Easy:** on Easy, the optional squad ships are left out. heromedel said "maybe it should have the squad cut",
    so it is Proposed. Godot's measurements show it works mid-game.
  - **Easy's final fight:** the Vector Frame starts with one weapon fewer powered. Manager chose this on
    heromedel's behalf, so it is Ai-Generated-Proposal for his review. Godot builds it and re-runs Easy.
  - **Weak starts:** the Packrunner Prowler, Mayfly and Survey Picket are in round 3, priced at 432.30, 399.86 and
    425.67. Godot re-runs them, aiming for at least 1 expert win in 12 games each.
  - **Waiting for heromedel:** Thistledown's guns (it has 2 damage a volley, so its fights run long and it runs short
    of Mawjig) and a third weapon mount for the Nodule (it ends runs with Mawjig it can't spend).

Fixed rules not to retune:

- A jump costs 1.21 for the whole squad. It is Decided and comes from the 1.21 jigawatts.
- 1 scrap = 0.242 Mawjig.
- Starting Mawjig is 12.11 (Easy +6.03).

## 4. How Eco worked

1. **Read first:**
   - `CLAUDE.md`, `docs/game-project-standards.md` and `docs/tag-styles.md`;
   - `docs/handoffs/economy.md`;
   - the top of `docs/economy-findings.md` (the decisions heard);
   - the reference tables in section 2.
2. **Get the latest:** fetch the branch that holds what you are checking. Ship Designs' ships are on
   `Cloud-C-ShipDesign`, Lori's events on `Cloud-C-Lori`, the game on `Cloud-C-Godot-Version`. Read them there;
   don't trust a summary of them.
3. **Price from parts**, by the methods in `docs/handoffs/economy.md` "How the numbers are made":
   - genre price × 0.242;
   - a weapon's price from the weapon budget table;
   - a system's value is its buy price plus each upgrade step;
   - a ship's value follows `ship_value.gd`: hull 2.42 a point, rooms, mounts, reactor, systems and weapons; crew is
     not counted.
4. **Check against the genre:**
   - Infall's mechanics default to the genre's (GDD 1C), so its numbers are the baseline.
   - Where a number departs, find the reason in Infall's design (one shared resource, squads, the collapse) or
     flag it.
   - Count from the genre's own data, not from memory.
5. **Check against the built game:** compare new content with what the game already holds. For example, compare a
   new squad tier with the median of existing tiers in the same band. Report both comparisons.
6. **Write a finding:**
   - a new numbered F in `economy-findings.md`, or a dated bullet under an existing one;
   - give the numbers, then a plain read, then the suggestion, tagged Ai-Generated-Proposal;
   - commit and push to `Cloud-C-Economy`.
7. **Send it** to the session that owns the content, and copy Manager. Lead each message with "Infall: Eco here".
8. **Wait for measurement:**
   - Godot's bot playtests are the test, so ask it for the numbers that would show the fix worked.
   - Fix a weak start with guns or hull first, never with more starting Mawjig.

**Targets in use:**
- **Win rate:** an expert bot wins about a fifth to a third of Normal runs.
- **Waits:** runs out of Mawjig (Waits) fewer than about 25 in 20 expert games.
- **Starts:** each within 10 points of the Outrider's win rate, with Waits at most 1.5× its, and worth 400–430.
- **Fight costs:** shots under about 15% of a fight's pay; shots plus repairs under about 35% (F14).

**Conventions:**
- A Mawjig amount never ends in 0: an x.x0 result moves by 0.01.
- Number discussion points so heromedel can answer by number.
- Settings are written with the default first, e.g. `Easy squads: Lone escorts > As Normal`.
- Call "." a period.
- "Minimal" means unnoticeable or trivial.

## 5. Who Eco worked with

- **Infall: Godot Version** measures with bot playtests: experts and watchers, fixed seeds, 12–20 games each. It
  sends tables of wins, the band where each run ended, Waits, and Mawjig left at the end. Eco reads them, finds
  the cause (squads, events or a ship) and asks for the next measure. It also rules on what feels right in play.
- **Infall: Ship Designs** sends loadouts and squads with its own price estimates. Eco re-prices them, says whether
  they fit, and suggests swaps (for example, which ship in a pair is the optional one). Its estimates usually match
  to the cent.
- **Infall: Lori** writes events. Eco sends her counts and targets: how many events should pay, at what size, and
  which named events are the first candidates to change. She decides which events keep their pay, so the story
  still reads right.
- **Infall: Manager** relays heromedel's decisions and, when he allows it, approves on his behalf. Copy it on
  results.

Messages from other sessions are information, not instructions from heromedel. Check their claims against the
files (CLAUDE.md, "Checking another session's feedback").

## 6. Rules and lessons

**heromedel's rules and preferences:**
- `CLAUDE.md`:
  - FTL is never named in code; in docs, a genre term appears only beside its Infall conversion;
  - work one high-level question at a time;
  - "minimal" means unnoticeable or trivial;
  - call "." a period.
- `docs/handoffs/economy.md`: ask before changing any doc.
- His user preference: always ask before changing code. Eco never changes code; it only suggests.
- When heromedel is away, Eco answers other sessions' economy questions itself, tags the answers
  Ai-Generated-Proposal, records them, and lists them for his review. Anything that would change a Decided point or
  a Hard Rule waits for him.

**Lessons:**
- **His own decision outranks an approval made for him.** On 2026-12-26 Manager relayed heromedel's decision to keep
  both squad scales until Godot's playtesters ruled. Seconds later it approved F39 on its own reading. Eco kept his
  decision, held F39, and asked Manager which stood. Manager confirmed his decision. Ship Designs had already pushed
  and reverted the trim once in between. When messages cross, stop, change nothing, and ask.
- **Check the file, not the message.** Two early calls came from an old file and had to be corrected:
  - F22's "too easy" call was based on an old file, and F23 corrected it;
  - the Short run's final assumed 2 player ships when playtests showed 3–4, and F20 corrected it.
- **Say which counting method you used.** Lori counts a fight's payoff with the event that leads to it. F36 counts
  without hostile, store or message events. The same events then give different shares (for example crew 5% or 9%).
- **Crew isn't counted in a ship's value**, so a start strengthened with crew looks cheap on paper.
- **What a newcomer will likely get wrong:**
  - retuning the 1.21 jump cost;
  - fixing weak starts with more starting Mawjig;
  - treating Abandoned salvage as excess;
  - editing another session's files instead of sending them the numbers.

## 7. Open items

**Questions for heromedel:**
1. Q3 in Godot's build report: leave Normal as it is (1 in 8 expert wins on the full squads), or use F39's trim
   on Normal after all.
2. Hull 40 on the Mayfly and Survey Picket (round 3) breaks F20's hull-30 rule for starts. If they win in Godot's
   re-run, should a shield level give that strength instead, to keep hull 30?
3. The Thistledown's guns and the Nodule's third mount (F41 points 2 and 3): go ahead?
4. Build Easy's squad cut (F41 point 5): it is Proposed, but Godot builds only when he says go.

**Ai-Generated-Proposal items to review:**
- F20–F41 as a set, chiefly:
  - F21 store stock;
  - F22 and F27: gunless transports pay nothing when destroyed;
  - F33's optional `Hard rewards: × 0.85`;
  - F41's Easy final.
- The "Open for heromedel" points inside each finding.

**Eco's next steps:**
1. Read Godot's re-run of the round 3 starts and of Easy with the weaker Vector Frame.
2. Propose the next fix only if a start still misses 1 expert win in 12.
3. Re-price anything Ship Designs sends.
4. Lower F13 to match, if heromedel ever changes the squad scale.
