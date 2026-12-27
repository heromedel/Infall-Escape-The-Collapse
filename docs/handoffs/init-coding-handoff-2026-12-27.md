# Infall: Init Coding, handoff (2026-12-27)

Written by the Infall: Init Coding session for the "Taking Over Infall" project coordinator. The reader is assumed
to know nothing of the recent context. Everything here points at the docs rather than repeating them.

## 1. My role

- **What I own:** the Electron and TypeScript version of the game: `src/` (simulation, host, window), `content/`
  (the XML entities and their art), `tests/`, the build and launch scripts, and the `docs/reference/` files I
  measured from the genre. I started on 2026-10-26 from a design-stage repo with no code.
- **What I don't own:** the GDD (`docs/gdd.html`) and the design docs, which are heromedel's; the Godot version in
  `infall-godot/` and its decisions in `docs/godot-version-decisions.md` (the Infall: Godot Version session);
  the economy numbers (Infall: Eco, `docs/handoffs/economy.md`); ship layouts and art (Infall: Ship Designs and
  the art sessions); merging branches (Infall: Manager, branch `Cloud-C-Merge-Manager`).
- **Relation to the Godot version:** the Godot version was started on 2026-10-31 as a second build of the same
  GDD and has overtaken this one by a long way (see 3). Both read the same `content/` entity format in spirit,
  but the Godot build has its own content under `infall-godot/content/`. Nothing in `src/` is shared with it.
  Where the two disagree on a design point, `docs/godot-version-decisions.md` is the newer word.

## 2. Where things are

- **Branch:** `Cloud-C-Init-Coding`, head `f94611f` before this handoff commit, fast-forwarded to
  `Cloud-C-Merge-Manager` on 2026-11-14. The merge branch has since moved on (`98a85a6` at the time of writing).
- **`src/simulation/`:** the pure game rules, no Electron, DOM or file code. `Simulation.ts` is the tick loop,
  read top to bottom for the order things happen. `Ship.ts`, `Shot.ts`, `PowerSupply.ts`, `CrewPathing.ts`,
  `BattleAI.ts`, `steps/` (crew, life support, shields, engines, weapons), `content/` (XML readers for ships,
  loadouts, weapons, races, formations, systems).
- **`src/host/`:** the Electron main process, which owns everything (GDD 4B): `Host.ts`, `Battle.ts`,
  `TickClock.ts` (20 ticks a second), `ContentLibrary.ts` (folder-per-entity loading), `Settings.ts`, `Log.ts`
  (two lines per event, machine and human), `ShipPicture.ts` (what the window needs to draw a ship),
  `DebugConsole.ts` and `src/main.ts` (the debug commands: `battle`, `fight`, `formation`, `gui`, `autofire`,
  `targetlines`, `zones`, `crossing`, `autopause`, `powercolor`).
- **`src/shared/*.d.ts`:** type-only files both tsconfigs include: Order, Messages, Snapshot, ShipPicture,
  Formation.
- **`src/window/`:** the renderer, which draws and sends orders and holds no game state: `window.ts` (screens:
  title, viewer, settings, battle), `BattleView.ts` (field, barrier, zones, shots, reticles), `BattleHud.ts`
  (the floating genre-style GUI), `BattleControls.ts` (fire modes, power, drag to reorder, keys), `Camera.ts`,
  `Formation.ts` (zone layout arithmetic), `ShipDrawing.ts`, `ShipPanel.ts` (the older card GUI, kept as a
  setting), `index.html`.
- **`content/`:** `ships/<folder>/ship.xml` plus `loadout.<name>.xml` and art; `weapons/<folder>/weapon.xml`
  plus optional projectile SVG; `races/`, `systems/` (symbol SVGs), `formations/` (the zone grid files).
- **`tests/`:** Vitest, 76 tests: battle rules, formation files and layout, host orders, ship and weapon files,
  ship pictures, system symbols, and `hard-rule.test.ts`, which fails the build if "FTL" appears under `src/`
  or `content/`.
- **`docs/reference/`:** measured genre numbers: `genre-timings.md`, `genre-battle-screen/` (22 annotated
  frames and a README), `ftl-baseline.md`, the cost tables. `genre-captures/README.md` says where the raw
  recordings are (git history, commit `3cc2a13`; they are not to be in the current tree).
- **`docs/explained-not-in-gdd.md`:** everything heromedel told this session that never reached the GDD, with
  where each item should go. Read it before touching the GDD's combat or GUI sections.
- **Launch:** the `.bat` files in the repo root build and launch on Windows (they fetch Node into `tools/`);
  on Linux `npm ci`, `npm run build`, `npm run play`.

## 3. Current state

- **Built and tested:** a 20-ticks-a-second battle between two squads: rooms, systems, power (reactor bars and
  Terran conduits), crew walking and manning, air, shields, evasion, lasers and missiles, per-tile targeting,
  per-weapon power with drag to reorder, autofire and fire-once modes with the genre's reticle colours, orders
  while paused, a floating GUI like the genre's (systems bottom-left, weapons bottom-centre, subsystems
  bottom-right), a title screen, a settings screen, formation files with square zones on a tile grid, the
  barrier strip with Gatometers, projectile art per weapon file flying at the genre's measured pace.
- **Half done or placeholder:** shots leave from a ship's first floor tile, not from a mount (mounts as
  coordinates are designed in GDD 8L but not in the ship file reader yet). The gap between bolts of a burst is
  an unmeasured 0.2 s guess. Repair runs at 6 s a point against the genre's 12.5 s. No sound at all. No
  teleporter, no fires, no breaches, no jumps, no map, no events, no stores, no saves yet (saves are designed in
  GDD 11C only). Comments in `src/simulation/Ship.ts` and `steps/ShieldsStep.ts` still cite GDD 8H, which is now
  Rejected in favour of 8Q; the behaviour already matches 8Q.
- **Camera:** fits the whole field once at battle start. With the field now wide, everything draws small. The
  zoom was left alone on heromedel's instruction; it is an open call (see 7).
- **How far it lags the Godot build:** a long way. The Godot build has the galaxy map, jumps, events, stores,
  the collapse, fires, medbay, teleporter and boarding, saves, multiplayer groundwork, movable HUD cards and
  Windows builds (`infall-godot/README.md`, `docs/handoffs/godot-version-report-2026-10-31.md`,
  `docs/handoffs/overnight-report-2026-11-13.md`). This version is a battle prototype only. Treat it as the
  reference for the pure-simulation rules and the genre measurements, not as the game.

## 4. How I worked

1. **Read first:** `CLAUDE.md`, `docs/game-project-standards.md`, `docs/coding-rules.md` (rules 14 to 17 came
   from this session), `docs/tag-styles.md`, the GDD section the step touches, `docs/production-goals.md`
   (Goal P was the target).
2. **Discuss > Plan > Ask to write > Test.** Questions numbered Q1, Q2; plans lettered; steps numbered. Nothing
   is written, code or docs, without heromedel's explicit go. When he asks a question, answer it and stop.
3. **Names first (coding rule 14):** before each step, a one-page table of the classes, functions and files the
   step adds, for approval. Trivial choices are mine and reported (rule 15). Comments cite the design point they
   come from, and a guess says `Not in the docs yet:` (rule 16).
4. **Measure the genre before building** anything that should feel like it: the Wine setup, the frame captures
   and the data-file searches are described in `docs/reference/genre-battle-screen/README.md` and
   `docs/reference/genre-timings.md`. Then check my own screenshot against heromedel's words before showing it.
5. **Before every push:** `ELECTRON_SKIP_BINARY_DOWNLOAD=1 npm ci` in a fresh container, `npm run check`
   (both tsconfigs), `npx vitest run` (all green, including the hard-rule test), `npm run build`. Chain with
   `&&`, never `;`: one commit went out with a failing test that way.
6. **Commits:** plain descriptive first line, body only when needed, the attribution lines heromedel's sessions
   use, no model identifiers anywhere in code or commits, never push to main.
7. **Headless play checks:** Electron under `xvfb-run` with a scratch script that types debug commands and
   captures frames, to see a real click work before claiming it does.

## 5. Who I worked with

- **heromedel:** the designer and the only authority. Exchanges are numbered questions and answers; he answers by
  number. He tests Windows builds and sends logs and screenshots back.
- **Infall: Manager:** relays heromedel's instructions between sessions and merges branches. Messages arrive as
  cross-session notifications; replies go back by `send_message`. It asked for the fast-forward to the merge
  branch and for this handoff.
- **Infall: Godot Version:** asked how I ran the genre under Wine and received my captures; it had already got
  further on its own (`docs/reference/genre-crew-fights/`).
- **Infall: Eco and Infall: Ship Designs:** consulted on GDD 8K and 8L (weapon rows, slots, mounts, surcharge).
  CLAUDE.md records the lesson from that exchange: never accept another session's claim without checking the
  source.
- A shared editable GDD copy exists (link in CLAUDE.md). It is only updated on request and was last updated
  before this session started, so it lacks every point from 2026-10-26 on.

## 6. Rules and lessons

- **No FTL in code or content, no copied code, art or text.** CLAUDE.md "Hard rule for code", with the
  2026-10-28 clarification that likeness is wanted and only copy and paste is forbidden. `tests/hard-rule.test.ts`
  enforces the word.
- **Default the feel to the genre** unless a decision says otherwise (GDD 1C). Look at recordings and measured
  numbers first; the biggest mistake of this session was building from guesses and measuring afterwards.
- **Never write without a go.** heromedel corrected this several times, twice angrily when a question was answered
  with a code change. Don't nag with "shall I work?" questions either; wait until both agree.
- **Settings are written default first** (`Autofire: Off > On`). Call the "." a period.
- **Mounts are coordinates, not drawn art.** Conduits feed systems, not mounts (GDD 5H, 8L).
- **Zones stay the same size whatever sits in them** and ships never crowd each other or the barrier (GDD 3S and
  `docs/explained-not-in-gdd.md`).
- **Don't put large captures or recordings in git.** They go to Drive; the repo keeps a README pointing at them.
- **What a newcomer will get wrong:** treating the GUI as a generic panel instead of the genre's placement;
  changing the camera zoom; treating an answer to a question as permission to change code; citing a design
  point that the Godot decisions doc has since superseded; taking a sister session's word for how the genre
  works.

## 7. Open items

- **For heromedel to decide:** the camera (whole-field fit makes ships small on a wide field); the default order
  of the Enemy Terran Color setting (GDD 14D); Eco's proposed 1.21-step surcharge for extra weapon systems
  (GDD 8L); whether the two 8H comments should be edited to cite 8Q.
- **To review:** `docs/explained-not-in-gdd.md`, 18 items told directly and never written into the GDD, plus
  five GDD wordings that contradict what was said.
- **Next steps if this version continues:** mounts as coordinates in the ship file and shots leaving from them;
  measured burst spacing; repair time to the genre's 12.5 s; placeholder sounds; then Goal P's two clusters,
  a jump, Mawjig and a save. If the Godot version is the game, the parts worth carrying over are the
  simulation rules in `src/simulation/` and the measured numbers in `docs/reference/`.
