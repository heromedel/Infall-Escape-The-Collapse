# Infall: Manager — handoff (2026-12-27)

For the project coordinator of "Taking Over Infall". The reader is assumed to know none of the earlier context.

## 0. The handoffs (all in this folder)

| Session | Handoff | From branch, commit |
|---|---|---|
| Manager | `manager-handoff-2026-12-27.md` (this file) | `Cloud-C-Merge-Manager` |
| Godot Version | `godot-version-handoff-2026-12-27.md`; also `build-report-2026-11-14.md` | `Cloud-C-Godot-Version` f933d52 (game code at 12af4e2) |
| Production | `production-handoff-2026-12-27.md` | `Cloud-C-Production-Flow` 1746be9 |
| Lori | `lori-handoff-2026-12-27.md`; tool `lori-tools/check_events.py` | `Cloud-C-Lori` 1f18022 |
| Ship Designs | `ship-designs-handoff-2026-12-27.md`; tools `ship-designs-tools/` | `Cloud-C-ShipDesign` 5d1addf |
| Eco | `eco-handoff-2026-12-27.md` | `Cloud-C-Economy` 93df644 |
| Init Coding | `init-coding-handoff-2026-12-27.md` | `Cloud-C-Init-Coding` dd9288b |
| Doc Brown | `doc-brown-handoff-2026-12-27.md` | `design-docs` b769e26 |
| Reviewer | `reviewer-handoff-2026-12-27.md` | `design-docs` 43ecbc0 |
| Deck Collapse | `deck-collapse-handoff-2026-12-27.md` (if present) | `claude/lucid-maxwell-l3wlt6` |

Arty Fired was not asked for a handoff (heromedel's choice).

Copies here are as each session pushed them on 2026-12-27; the session's own branch is the home of its file.

## 1. Role

- **Owned:** merging the other sessions' branches into one, doing a quick (not full) check for conflicts and
  obvious bugs, preparing the result to go into main, and telling the other sessions to catch up. Over the night of
  2026-12-25/26 also: coordinating who helps whom while Infall: Godot Version built the next version of the game.
- **Not owned:** design decisions (heromedel's), GDD wording (Doc Brown), the Godot code (Godot Version), content
  (Lori, Ship Designs), prices (Eco). The Manager does not write game code.
- **Main:** there is no `main` branch. `design-docs` stands in for main. Don't push to it without heromedel's word.

## 2. Where things are

- **Branch:** `Cloud-C-Merge-Manager`. Last full merge of every branch: `98a85a6` (2026-12-26). It is behind the
  sessions' own branches since then; see section 3.
- **Backup of the Godot game before the night's work:** branch `Cloud-C-Godot-Backup-2026-12-26` = `8197402`.
- **Handoffs:** `docs/handoffs/` (this file, and the other sessions' handoffs once collected).
- **Rules everyone follows:** `CLAUDE.md` (Hard Rules, Small fixes, Creative 3-6, checking another session's
  feedback), `docs/game-project-standards.md`, `docs/tag-styles.md`.
- **Design:** `docs/gdd.html` (points lettered per section, e.g. 2R), `docs/godot-version-decisions.md` (GV points),
  `docs/ideas.md` (undiscussed ideas), `docs/concerns.md` (concerns saved for later).

### Sessions and branches

| Session | Branch | Owns |
|---|---|---|
| Godot Version | `Cloud-C-Godot-Version` | The Godot 4.3 game in `infall-godot/` |
| Production | `Cloud-C-Production-Flow` | Roadmap, gap list (`docs/production-gap-list-2026-12-26.md`) |
| Lori | `Cloud-C-Lori` | Lore, events, store texts (`docs/godot/*.xml`) |
| Ship Designs | `Cloud-C-ShipDesign` | Hulls, loadouts, squads, weapons, starts (`docs/godot-ships/`, `docs/godot-squads/`) |
| Eco | `Cloud-C-Economy` | Prices, rewards, budgets (`economy-findings.md`) |
| Doc Brown | `design-docs` | GDD wording |
| Reviewer | `design-docs` | Reviews |
| Init Coding | `Cloud-C-Init-Coding` | Older Electron/TypeScript version in `src/`, `content/` |
| Deck Collapse | `claude/lucid-maxwell-l3wlt6` | Card prototype in `deck-collapse/` |
| Arty Fired | `Cloud-C-Art` | Art. heromedel: its art is generally rejected; do not rely on it or route work to it. |

## 3. Current state (2026-12-27)

- **Godot game** (`Cloud-C-Godot-Version`, about `7c78f04` or later): 766 events, 110 squads, 64 weapons, 25 hulls,
  80+ loadouts; content check clean; all tests pass. Windows builds sent to heromedel.
- **Built over the night:** Short-run last fight; weapon slots by system level; stores held behind a fight;
  hazards from the situation; captains use every special system (EVA Dock last); event voting, pause and the
  Admiral transfer in multiplayer; starts for every race with unlock conditions; mod folder with a sample ship;
  Classic Rules button; hire hook for mercenaries; Vector Frame escort variants; Easy's squad cut.
- **Not yet merged into `Cloud-C-Merge-Manager`:** everything since `98a85a6` on all branches. A merge round is
  needed before anything goes to `design-docs`.
- **Finished at handoff (Godot, 12af4e2):** Easy fields squads without the optional ships, and its Vector Frame has
  one escort fewer and its Hull Missile dark (Ai-Generated-Proposal). Starts round 3: Survey Picket won 1 expert
  game in 12; Mayfly and Prowler won none and stay in as hard starts.
- **Correction heromedel must see:** the F39 trim was in the game's squad files from 1369ecc until 56fd33d, though
  reports called it unmerged. On the full squads, Normal is expert 3 of 24 (1 in 8), watcher 1 of 24. heromedel's
  "about a fifth is decent" was given on numbers measured with the trim in. Open as Q3 in Godot's build report.
- **Don't merge Ship Designs' squad files over the game's:** the game marks Easy's optional ships with `easy=`
  attributes; Ship Designs' branch carries the F39 counts instead.
- **`design-docs` is far behind** every other branch, and the editable GDD copy was never synced (Doc Brown).

## 4. How I worked

1. **Merging:** fetch each branch by name, merge into `Cloud-C-Merge-Manager`, resolve conflicts by the Hard Rule
   "reconcile and move on" (the newest decision wins; each thing has one home).
2. **Before every commit:** `git diff --name-only --diff-filter=U` must be empty and `git grep -n '^<<<<<<<\|^>>>>>>>'`
   must find nothing. (I once committed conflict markers mid-merge; never use `git commit -am` during a merge.)
3. **Quick checks after a merge:** GDD point letters in order and unique per section; decision-log rows inside the
   log table and in date order; no "FTL" anywhere in code (`git grep -n -i ftl -- infall-godot src content`).
   For the Electron version: `ELECTRON_SKIP_BINARY_DOWNLOAD=1 npm ci`, `npm run check`, `npx vitest run`.
   Godot can't run in the Manager's container; Godot Version runs its own checks.
4. **Push** to `Cloud-C-Merge-Manager`, then tell each session (send_message) to fast-forward.
5. **Routing:** every helper delivers to Godot Version with a copy to the Manager. The Manager reads each delivery,
   passes on anything another session needs, and gives idle helpers the next item from Production's gap list.
6. **Check-ins:** a self-scheduled check-in every ~45 minutes looked at Godot's session and nudged it if idle.

## 5. Who I worked with

- **Godot Version** is the hub. Helpers send it content; it merges, measures with its bot playtesters, and reports
  numbers. Production could not message Godot directly, so its advice went through the Manager.
- **Eco** prices everything Ship Designs makes and sets reward targets for Lori's events from Godot's measurements.
- **Ship Designs** builds to Eco's budgets and Lori's lore; **Lori** writes events naming Ship Designs' squads.

## 6. Rules and lessons

- **heromedel's own decision outranks an approval made on his behalf.** I was allowed to approve for him overnight,
  but when he had said "Godot and its blind playtesters decide" (F13 scale question), I approved the squad trim
  myself anyway. Messages then crossed between Eco, Ship Designs and me several times. Lesson: when he names who
  decides, route the question to them and say nothing else; send one message per session, not corrections.
- **Small fixes that follow the newest design are just made** (CLAUDE.md). Bring heromedel only what needs his
  decision, with numbered points.
- **Don't nitpick old copies** against new ones; update the old copy quietly.
- **Approvals made for him** are tagged Ai-Generated-Proposal (or Proposed where his words support it) and listed
  for his review.
- **Usage limits:** the night stopped at about 09:15 UTC (2:15 am Mountain), not at the 5:30 am goal, because every
  session hit its 5-hour limit at once. Nobody noticed for hours. Plan big nights with that limit in mind.
- **Environment limits:** branch deletion and force-pushes are refused (403). Large captures belong on Drive, not
  in the repo. The user's email is private.
- **heromedel is on Mountain time.** Call the "." a period. Number discussion points. One high-level question at a time.

## 7. Open items

1. Collect the other sessions' handoffs into `docs/handoffs/` (requested 2026-12-27).
2. A merge round of every branch into `Cloud-C-Merge-Manager`, then heromedel's word before `design-docs`.
3. For heromedel's review:
   - Ai-Generated-Proposals from the night, in `docs/godot-ships/morning-review-2026-12-26.md` (Ship Designs),
     `docs/godot/events-review-list.md` (Lori), `economy-findings.md` F36–F41 (Eco), and Godot's build report
     `docs/handoffs/build-report-2026-11-14.md` ("The night of 2026-12-26" and "After heromedel's answers").
   - My approvals on his behalf: gunless transports pay nothing when destroyed; mercenaries hired through events;
     varied final-fight escorts; Easy eases the Vector Frame (one weapon dark, maybe one escort fewer); one more
     round for the three weak starts.
   - Production: save rules 11C and 11D wait on him.
   - New hulls without art (Whelp, Den Ship, Senti Index, Leaper, Prowler).
