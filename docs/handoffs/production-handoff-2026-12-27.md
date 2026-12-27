# Production handoff (Infall: Production, 2026-12-27)

For the coordinator of "Taking Over Infall". Written by the session called Infall: Production, which heromedel set up
on 2026-10-23 to count the game's content and hand out content work. The reader is assumed to know nothing of what
happened since October. Paths are repository paths; "the Godot build" is the playable game in `infall-godot/`.

## 1. Role

**Owned:** the production ledger. How much content the game needs per goal (prototype, playable, alpha, beta), how
much exists, what is missing in what order, and which session each missing piece belongs to. Also the handoff
process for content tasks (timestamped task files, one open task per session, a done folder), and
`docs/coding-rules.md`, which heromedel dictated and I wrote down.

**Not owned:** design decisions (heromedel, in `docs/gdd.html` and `docs/godot-version-decisions.md`), merging
(Infall: Manager owns `Cloud-C-Merge-Manager`), code (Infall: Godot Version), ships and squads (Infall: Ship
Designs), events and lore text (Infall: Lori), prices and balance (Infall: Eco), art (Infall: Arty). I report to
heromedel, not to the Manager; the Manager relays and merges.

## 2. Where things are

Branch `Cloud-C-Production-Flow`, head commit named in the Manager's collection note (this file is its last commit).
The branch is behind `Cloud-C-Merge-Manager` and far behind `Cloud-C-Godot-Version`; it cannot fast-forward to the
Manager's head, so the next catch-up is a merge. Nothing on it is needed by the build; everything on it is docs.

| File | What it is | One home for |
|---|---|---|
| `docs/production-goals.md` | The ledger. FTL as the measuring stick (section 1), how Infall counts content as race × cluster state × band (2), the shared pool (3), Goals P, A, B, C, D with a Built column from a 2026-11-14 audit (4), the decisions the counts depend on (5) | content targets per goal |
| `docs/production-gui-goals.md` | Screens, flows and assets per goal, with the same Built column | GUI and asset targets |
| `docs/production-gap-list-2026-12-26.md` | What the Godot build lacked on 2026-12-26 in six ordered groups, the helpers' batches (L, S, E), what needs heromedel first, the night's corrections and progress, and a fresh count at 02:20 MST. Its counts are now stale (section 3) | the gap list and the batch plan |
| `docs/coding-rules.md` | 17 rules for code, Proposed unless heromedel says otherwise. 1 to 13 are heromedel's from 2026-10-26; 14 to 17 were added by Init Coding and Eco | coding rules |
| `docs/handoffs/done/2026-10-23-*.md` | The three content handoffs I ran in October (Mecha Light Attack squad, Lori's opening and store texts, the low pirate loadout), each with a timestamped log and marked done | the handoff format |
| `docs/handoffs/economy.md` | Eco's handoff, pre-existing | Eco's |

Not mine but read daily: `docs/gdd.html` (points lettered per section, tagged per `docs/tag-styles.md`),
`docs/godot-version-decisions.md` (GV points extend the GDD for the build), `docs/ship-suggestions.md`,
`docs/race-profiles.md`, `docs/lore-facts.md`, `docs/items-needing-second-opinion.md`, the build reports in
`docs/handoffs/` on `Cloud-C-Godot-Version`, and `infall-godot/README.md`.

Lost: my research notes on FTL's numbers (event list sizes, store rules, reward tables, timings) lived in the
session scratchpad, which the cloud container discarded on 2026-12-26. The GDD, the Godot build's GV document and
`infall-godot/content/` now carry those numbers where they were used, and the Godot build has its own genre
captures (kept in history, moved to Drive by heromedel).

## 3. Current state

Recounted from `Cloud-C-Godot-Version` at 12af4e2 (2026-12-27), reading the content files, not the reports:

| Content | 2026-12-26 start | Now | Alpha target (Goal C) |
|---|---|---|---|
| Hulls | 22 | 25 | about 25 |
| Loadouts | 30 | 82 | about 80 |
| Squads | 16 | 110 | about 105 |
| Weapons | 57 | 64 | 64 |
| Systems | 27 | 27 | all of GDD 8 |
| Events | 159 | 771 in 46 files, 543 blue choices, 538 gated to a race, 555 to a cluster state | about 770 |

So the alpha content counts are met on paper after one night (2026-12-26 to 27). What that leaves:

- **Done:** Goals P and A; Goal B in full; Goal C's counts. The Godot build has every race, every band, every
  cluster state, LAN and split screen, saves, stores by state, conduct by race and state, four victories (rim,
  Tech, Alliance, Vector Drive), playtesters and tests.
- **Half-done:** quality of the content. Most of it was written in one night by three sessions as
  Ai-Generated-Proposals for heromedel's morning review; the review has not happened. `items-needing-second-opinion.md`
  and the build reports' "Questions" sections hold the backlog. Enemy captains' use of the newer systems (yard, EVA
  Dock, Lymph Gland, Hacking, Mind Control, Hull Polarizer) was partly built; the Senti crew killers' low kill rate
  was not confirmed fixed. Goal D's rows (balance per starting race, onboarding, settings toggles, modding sample)
  are open; sound is synthesized placeholders; art for most content is the GDD 5K and 8J fallback.
- **Out of date:** the Built columns in `production-goals.md` and `production-gui-goals.md` (audited 2026-11-14),
  and the gap list's counts (02:20 MST on 2026-12-26). Goal C's event count assumed 93 per race and 120 shared;
  the build's gating is finer (race and state on the same event), so the per-race figures in those docs are a
  guide, not a measure. The gap list's section 1 and 2 rows need rechecking against the files: two rows there came
  from a stale README line and from my misreading of GDD 7G, both corrected the same night.

## 4. How I worked

1. **Read first, in this order:** `CLAUDE.md`, `docs/game-project-standards.md`, the GDD's decision log (section 16),
   then the points a task cites, `docs/tag-styles.md`, the race profiles, `lore-facts.md`. For the build:
   `infall-godot/README.md`, the GV document's "Next build" and "Not built" sections, the latest build report.
2. **Count from files, never from reports.** Hulls are `ship.xml` files, loadouts are `loadout.*.xml`, squads are
   `<squad ` elements across every file in `content/squads/`, events are `<event ` elements across
   `content/events/`, blue choices are `requires=` attributes, race and state gating are `races=` and `states=`.
   The one-line shell counts are in the gap list's commit messages and can be rerun with `git show` against any
   branch without checking it out. When a report and a file disagree, the file wins and the report is stale.
3. **Measure against the ledger**, then write the result into the ledger as a dated status or Built column, never
   by rewriting the targets. Targets change only when heromedel changes the design.
4. **Tag everything I add** as Ai-Generated-Proposal with the date unless heromedel said it; cite the GDD point
   (2R, 5J, 8M) for every row so the reader can check the source.
5. **Hand out work in small batches**: one open task per session, about a dozen events or one race's ships, as a
   dated handoff file (`docs/handoffs/YYYY-MM-DD-HHMM-session-task.md`) with a log of each exchange and a final
   "done" line, then moved to `docs/handoffs/done/`. Check returned work by recomputing its numbers against the
   cost tables before accepting it (this caught a level 1 weapon pod powering a 2-power weapon in October).
6. **Ask before editing**, and when heromedel says "tell me, don't message", issues go to him only. Edits are made
   with small scripted replacements that fail loudly if the text has moved, then one commit per change with a plain
   subject line.
7. **Catch up when told.** The Manager sends "approved by heromedel: catch up to X"; I fetch, fast-forward or
   merge, push, and reply with the head. I do not pull other branches on my own.

## 5. Who I worked with

- **heromedel** (the designer): direct messages in this session. He numbers questions and answers by number; he
  wants one high-level question at a time; he rejects anything that invents design ("nothing is taken from a
  ship" was not a concept); he decides, I record.
- **Infall: Manager** (`session_01LJ17ReKgHu92zGYaSduYc9`): the only session I can message. Sends catch-up
  requests, relays heromedel's words, routes my batch plans to the helpers, and brings corrections back. Every
  exchange is "From Infall: Production, …" with the branch, commit and file named, so it can be forwarded as is.
- **Infall: Godot Version** (`session_01TQ4qhujdUDh59Vp7VzLUu7`): never reached directly; my messages to it were
  blocked by this session's permission mode on 2026-12-26, and heromedel said "work with manager". Everything to
  or from it went through the Manager, including its two corrections to the gap list.
- **Infall: Ship Designs, Lori, Eco, Arty:** in October I messaged Ship Designs and Lori directly with handoff
  files and checked their returns; since the Godot build they take work from Godot Version and the Manager, and I
  only size and order it.

## 6. Rules and lessons

Rules heromedel set, and where they live:

- The hard rule on FTL: `CLAUDE.md` (likeness wanted, copy and paste forbidden, clarified 2026-10-28).
- FTL is the measuring stick for every count: `production-goals.md` section 1, from his answer of 2026-10-23.
- Content is counted by value budgets, not ship counts (economy F6; "the count of ships is not the measure"):
  `production-goals.md` section 2.
- Loadouts by band range 1–3, 4–6, 6–8 with deliberate overlap: GDD 5J and `production-goals.md` per-race set.
- Ships load from XML with optional art; the game handles missing art: GDD 5F to 5L, 8J, 12D; coding rules 5 and 9.
- Coding rules are Proposed, names first, code blocks for approval, vanilla behaviour as a setting, two-line logs,
  hand-readable saves with the seed: `docs/coding-rules.md`.
- Settings written default first; a departure from FTL can be a toggle: `CLAUDE.md`, GDD 1K.
- "Minimal" means unnoticeable; the "." is a period; number discussion points: `CLAUDE.md`.
- Check another session's feedback against the sources before agreeing: `CLAUDE.md`.
- Reconcile and move on: newest decision wins, one home per thing, only real clashes go to heromedel: `CLAUDE.md`
  on the Manager's branch (2026-11-14).
- Art stays off the critical path; list true art needs separately for him: his note of 2026-12-26 in the gap list.

Mistakes I made and what fixed them:

- Called the victory paths "undiscussed" when they had been discussed at length. Fix: read the decision log before
  describing anything as open.
- Sized the smallest goal as a minimum game, not a minimum prototype. Fix: Goal P, added at his word; he said the
  coder may not follow it, "but might as well have it".
- Listed the Senti battery and Azurethea and Malphen mercenaries as gaps. The first came from a stale README line,
  the second from not reading GDD 7G's table. Fix: count from files and read the cited point before writing a row.
- Described a session's wording ("taken ship") as if it were design. Fix: state only what the docs say and label
  the rest a suggestion.

What a newcomer is likely to get wrong:

- Treating the reports or the README as the state of the build. They lag the files by days.
- Rewriting targets to match what exists. The targets are the design's; the Built column is what moves.
- Messaging Godot Version directly from a session whose permissions block it, then stalling. Route through the
  Manager and say so.
- Reading "Decided" in the GDD as built, or "built" in a report as decided. Both tags exist for a reason.
- Taking "Ai-Generated-Proposal" content as reviewed. Nearly all of the 771 events and 110 squads await heromedel.

## 7. Open items

Waiting on heromedel:

1. GDD 11C and 11D (saves carrying their ship folders; instant saves at the end of a changed tick): wanted now or not.
2. Alliance and Vector Drive difficulty intent (Alliance unwon in 20 playtests, the Vector Drive's 242.01 never
   paid) before Eco tunes them.
3. Which races get starting ships at alpha; four were built as proposals on 2026-12-26 for his review.
4. What a quest chain is in Infall; they were built as linked events for his review.
5. Five lore facts Lori offered in October (colony ship bridge voice; astronomers knew only that something was
   wrong; inner relays went quiet at once; "Clean hulls and clear lanes"; patrol scans politely): never answered.
6. The Mecha integration engage and disengage timing; GDD 3P (friendly fire, taking over enemy ships), still Open.

To review: everything tagged Ai-Generated-Proposal in `infall-godot/content/` since 2026-12-26;
`docs/items-needing-second-opinion.md`; the "Questions" sections of the build reports.

My next steps, had I continued: merge `Cloud-C-Merge-Manager` into my branch; re-audit the Built columns of both
goals docs against the files at the current Godot head; rewrite the gap list's sections 1 to 3 from the files;
then move the ledger from counts to quality (per race: events reviewed, squads playtested, weapons priced), since
the counts are met.
