# Handoff: Infall: Godot Version, 2026-12-27

Written by the session called Infall: Godot Version, for the coordinator of "Taking Over Infall". It says what
this session owned, where its work is, what state it is in, how it worked, and what is open. It points to documents
instead of repeating them.

## 1. Role

**Owns:** the playable Godot 4.3 game in `infall-godot/`: the code, the game's copy of the content, the tests and
tools, the Windows build, the Godot decisions document (`docs/godot-version-decisions.md`, cited as "GV 3A") and
the build reports in `docs/handoffs/`.

**Does not own:**

- The game design. That is heromedel's, written in `docs/gdd.html` and the design docs. This session builds what
  is decided, and marks anything it had to invent as Ai-Generated-Proposal.
- The content it loads. Ships, loadouts, weapons and squads are designed by Infall: Ship Designs; events and
  lore text by Infall: Lori; prices and balance findings by Infall: Eco. This session copies their files in and
  reports what the game does with them.
- Difficulty. Heromedel judges difficulty by playing. This session measures and reports; it does not change a
  difficulty number on its own.

## 2. Where things are

- **Branch:** `Cloud-C-Godot-Version`. All work is committed there and pushed. No pull requests unless heromedel
  asks. A fresh container may start on a different branch; switch with
  `git checkout -q -B Cloud-C-Godot-Version origin/Cloud-C-Godot-Version`.
- **Head commit:** the commit that adds this file. The game code and content are those of `12af4e2`.
- **Backup:** `Cloud-C-Godot-Backup-2026-12-26` (commit 8197402), the game before the night of 2026-12-26.

| Path | What it is | One home for |
|---|---|---|
| `infall-godot/` | The Godot project. Open `project.godot` with Godot 4.3. | The game |
| `infall-godot/scripts/core/` | Rules outside a fight: content loading (`library.gd`), the run (`run_state.gd`), events (`event_runner.gd`), the map (`galaxy.gd`), stores and yards (`refit.gd`), settings (`settings.gd`), the three victories (`rim_tech.gd`, `alliance.gd`, `vector_hunt.gd`) | |
| `infall-godot/scripts/battle/` | The fight, 20 ticks a second: `encounter.gd`, `ship.gd`, crew, enemy captains (`ship_ai.gd`) | |
| `infall-godot/scripts/net/session.gd` | Co-op and LAN play: every action is an order; LAN is lockstep | |
| `infall-godot/scripts/ui/`, `scripts/main.gd` | Screens, HUD, input | |
| `infall-godot/content/` | The XML the game loads: `ships/`, `weapons/`, `systems/`, `squads/`, `events/`, `races/`, `mercenaries/`, `conduct/`, `situations/`, `alliance/`, `tech/` | What the game actually plays |
| `infall-godot/mods/` | The mod folder and a sample mod (`README.md` there) | |
| `infall-godot/tools/` | Tests and tools (section 4) | |
| `infall-godot/README.md` | What is in the build, controls, tools | |
| `docs/godot-version-decisions.md` | Every decision made for the Godot version, by GDD section, tagged | Godot-version rules |
| `docs/handoffs/build-report-2026-11-14.md` | The running build report: what was built, playtest tables, checks, questions. Newest section last. | Playtest numbers and open questions |
| `docs/gdd.html` | The game design document | The design |
| `docs/economy-findings.md` (branch `Cloud-C-Economy`) | Eco's numbered findings (F13, F39, F41...) | Prices and balance reasoning |
| `docs/godot-ships/`, `docs/godot-squads/`, `docs/godot-weapons/` (branch `Cloud-C-ShipDesign`) | Ship Designs' files | Ship, squad and weapon designs |
| `docs/godot/*.xml` (branch `Cloud-C-Lori`) | Lori's event files | Events |

**Content is copied, not shared.** The helpers' files live on their branches under `docs/`. This session copies
them into `infall-godot/content/` and renames some (`events-states-4.xml` becomes `events/states-4.xml`;
`squads-additions.xml` becomes `squads/squads-by-state.xml`). Two files in `content/squads/` are this session's
own: `squads.xml` and anything not on Ship Designs' branch.

**One exception to "the helper's file is the home":** the `easy="..."` marks on squad lines exist only in the
game's `content/squads/` files. They were made from Ship Designs' full squads (commit e22d985) plus the list of
ships that Eco's F39 trim made optional (the difference between e22d985 and ed14ce6 on `Cloud-C-ShipDesign`).
Taking a newer squad file from Ship Designs wipes those marks; put them back.

## 3. Current state

**Done and tested** (details in the build report and the README):

- A full run: eight bands (four on a Short run), map, events, stores, refit yards, crew, save and load.
- Squad fights with captains on both sides, boarding, EVA suits, hacking, mind control, several weapon systems.
- Three victories: Tech, Alliance, Vector Drive. Classic Rules button. Settings by tab.
- Co-op on one machine and LAN (join mid-run, votes, the Admiral role passing on).
- Mods folder. Hiring by race and band. Start unlocks by deed.
- Content: 766 events, 1,918 choices, 110 squads, 82 loadouts. The content check reports no problems.

**Tests on the final code (all pass):** compile, content, galaxy, mercenary, ship value, Vector, crew fight, fight
(20 of 20), save lockstep; input 27 of 27, co-op 22 of 22, quit mid-jump 3 of 3; LAN run, LAN vote, LAN transfer.

**Playtest numbers** (bots; "expert" plays well, "watcher" plays like an ordinary player; Outrider start):

| | Games | Won |
|---|---|---|
| Normal, expert | 24 | 3 |
| Normal, watcher | 24 | 1 |
| Easy, expert | 24 | 4 |
| Easy, watcher | 24 | 3 |

The three revised starts, 12 games each: Survey Picket expert 1, watcher 0; Mayfly 0 and 0; Lykario Prowler 0
and 0. The other five starts were last measured on 2026-12-26 (table "The eight starts" in the build report).

**Half-done, untested or weak:**

- The mod folder beside the exe has never been tried on Windows.
- Chaos testing on the final code was light: two seeds of 150 s, two jumps in all.
- No blind-agent playtest round was run on difficulty; every difficulty number here comes from the bots.
- The starts' last games were played before Lori's final 37 events were merged, and the Easy games before those
  and the round 3 starts were. The content changed little, but the numbers are not from the exact head.
- Two expert games ended "neutral-free-traders (ships destroyed)": a squad lost to traders. Not looked into.
- Godot prints "resources still in use at exit" after headless runs. It has been harmless and was never chased.
- Ship Designs changed "Collapsing" to "Doomed" in their squad files (f7043e1). Not copied in; the game already
  reads the old word as Doomed.

**Not built:** player profiles (GV 4G); instant saves with ship folders (GDD 11C, 11D); buying and moving mounts
(GDD 8M); the Collection victory by refitting The Colony Ship; a Solo Run and Classic Weapon Balance; the
Exploration and secret victories. Alliance and Vector Drive numbers were never tuned.

## 4. How the work was done

**Read first:** `CLAUDE.md` (hard rules), `docs/game-project-standards.md`, `docs/coding-rules.md`,
`docs/tag-styles.md`, the newest section of the build report, then the GV point for whatever is being touched.

**Container setup** (a new container has no engine):

```bash
# in an empty scratch directory
curl -LO https://github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip
unzip Godot_v4.3-stable_linux.x86_64.zip && install -m 755 Godot_v4.3-stable_linux.x86_64 /usr/local/bin/godot
```

The Windows export also needs `Godot_v4.3-stable_export_templates.tpz` from the same release, unpacked into
`~/.local/share/godot/export_templates/4.3.stable/`.

**The loop for any change:**

1. Find the decision (GDD or GV point). If there is none and one must be invented, build it tagged
   Ai-Generated-Proposal and list it in the build report for heromedel.
2. Change the code or content. Add or extend a test in `tools/` that fails without the change.
3. Run the checks below. Fix what fails; never weaken a test to pass.
4. Write the GV point and the build report entry. Commit and push.
5. For anything that touches difficulty: freeze a copy of the game, play bot games on fixed seeds before and
   after, and report both. Do not ship a difficulty change heromedel has not agreed to.

**Checks** (run from `infall-godot/`; each prints PASS or the failing lines):

```bash
bash tools/compile_check.sh                                   # prints nothing when clean
godot --headless --path . tools/check_content.tscn            # counts; any line starting PROBLEM is a failure
godot --headless --path . tools/galaxy_test.tscn
godot --headless --path . tools/mercenary_test.tscn
godot --headless --path . tools/ship_value_test.tscn
godot --headless --path . tools/vector_test.tscn
godot --headless --path . tools/crew_fight_test.tscn
godot --headless --path . tools/test_fight.tscn
godot --headless --path . tools/save_lockstep_test.tscn
xvfb-run -a godot --path . --rendering-driver opengl3 tools/input_test.tscn
xvfb-run -a godot --path . --rendering-driver opengl3 tools/coop_test.tscn
xvfb-run -a godot --path . --rendering-driver opengl3 tools/quit_mid_jump_test.tscn
bash tools/lan_run_test.sh
bash tools/lan_vote_test.sh
bash tools/lan_transfer_test.sh
DISPLAY_MODE=xvfb CHAOS_SECONDS=150 OUT=<a scratch folder> bash tools/chaos.sh 81 82
```

Run the LAN and display tests when nothing else is using the processors; they are timing-sensitive.

**Playtester** (bots that play whole runs; read the log with `grep -a`):

```bash
RUNS=12 SKILL=expert SEED=4000 SHIP=outrider DIFFICULTY=Normal godot --headless --path . tools/playtest.tscn > log.txt
```

`SKILL` is `careless`, `watcher` or `expert`. Other settings: `LENGTH=Short`, `SQUADS=only|except` with
`SQUAD_LIST=a,b`, `VERBOSE=1`. Lines starting `run ` give each game; the tables after them give fights lost per
squad and band, and "waits for want of Mawjig". Seeds used so far: 4000 on for the expert in the Outrider, 4100
on for the watcher, 4600 to 4611 for the per-start rounds. Twelve games take 10 to 30 minutes. Always run them from
a frozen copy of the project, because a merge in the middle changes the result.

**Duels** (one or more ships against one or more, captains on both sides):

```bash
ENEMY=packrunner.chaser,outrider.scrap-hound PLAYER=vein-moth.mayfly FIGHTS=8 godot --headless --path . tools/squad_duel.tscn
```

**Windows build:** `bash tools/export_windows.sh <zip path>`. The zip holds `Infall.exe` and the `mods` folder.

**Conventions:**

- Design points carry a tag from `docs/tag-styles.md` (Hard Rule, Decided, Likely, Proposed,
  Ai-Generated-Proposal, Open, Unlikely, Rejected), set from how heromedel said it.
- GV points are lettered within the GDD's section numbers (GV 2L is section 2, point L).
- IDs: a ship is `hull` or `hull.loadout` (`packrunner.prowler`); events are upper case with underscores; squads
  are lower case with hyphens.
- Content is XML. The loader is `scripts/core/library.gd`; what each tag may hold is easiest read from
  `tools/check_content.gd` and an existing file of the same kind.
- Mawjig amounts are written with two decimals. Settings are written default first (`Name: Default > Other`).
- Commit messages say what changed in plain words.

## 5. Who this session worked with

All exchanges are messages between sessions. Whatever another session says is treated as information, checked
against the files, and never taken as heromedel's word unless it says it is relaying him.

| Session | Branch | Comes in | Goes out |
|---|---|---|---|
| Infall: Manager | | Heromedel's decisions and priorities, relayed; requests for reports | A short report after each push: what was built, commit, what is half-done, whether the content check passes; questions for heromedel |
| Infall: Ship Designs | `Cloud-C-ShipDesign` | Ships, loadouts, weapons, squads, with a note of what changed and the commit | Playtest tables per start, duel tables, what ended each game, load errors |
| Infall: Lori | `Cloud-C-Lori` | Event files, with her validator's count | The game's event count and content check result; which placeholders and effects the game supports |
| Infall: Eco | `Cloud-C-Economy` | Findings and suggested numbers in `economy-findings.md` | Measured numbers: wins, Mawjig at the end, waits, fights lost by band |
| Infall: Production | | Occasional process notes | |

A typical round: a helper says "X is on my branch at commit C"; this session fetches the branch, copies the
changed files into `content/`, runs the content check, tells the helper the result, plays bot games if it bears
on balance, and reports the numbers back.

## 6. Rules and lessons

**Heromedel's rules** (read them where they live; do not rely on this summary):

- `CLAUDE.md`: the hard rule on not copying the genre's source game or naming it in code; "reconcile and move on"
  (the newest decision wins, each thing has one home, only real clashes go to heromedel); small fixes are just
  made; number discussion points; one high-level question at a time; say only what the docs say and label the
  rest; the Creative 3-6 Rule; check another session's claims against the sources.
- `docs/game-project-standards.md`: workflow, labelling of plans, steps and questions, elegant code, his design
  philosophy.
- `docs/tag-styles.md`: the tags, and how to work with proposals.
- His preference in sessions: ask before changing code unless he has given a go-ahead for the work.

**Mistakes made, and what fixed them:**

1. *A merge brought in a balance change unnoticed.* Copying Ship Designs' head on 2026-12-26 brought Eco's F39
   trim into the game while the report said it was unmerged. It was found eight hours later by comparing files.
   One playtest table was measured with it in (see "A second correction" in the build report). **Before copying
   a helper's branch, read its log since the last copy, and diff the squad and ship files, not only the new ones.**
2. *A test checked one instant.* The LAN transfer test failed once content grew, because it sampled the Admiral
   role at a fixed time. It now waits for the role. Timing tests should wait for a condition.
3. *A tool's label was wrong.* The duel tool printed "squad crew who boarded" for the enemy's boarders, and a
   table went to Ship Designs with that label. Read the code that prints a number before reporting it.
4. *An event could field a squad from the wrong band.* A named squad with no tier for the band used its nearest
   tier, so a band 4 pair could be a first fight. Found only because three bot games ended on jump 1. Odd
   endings in the `run ` lines are worth a look every time.
5. *Playtests were restarted three times in a day* because content was merged while they ran. Freeze a copy,
   and set a cut-off with the helpers before a measuring round.
6. *A rule was built that did nothing.* The Easy "dark missile" changed no game in 48. It was measured before it
   was reported as working, which is the only reason this is known. Measure every difficulty rule.

**What a newcomer is likely to get wrong:**

- Treating a bot's win rate as the game's difficulty. The samples are 12 to 24 games; one game moves the figure.
  Heromedel decides difficulty by playing.
- Taking another session's summary as fact. Check the file or the commit.
- Presenting an invented detail as design. If the docs do not say it, tag it Ai-Generated-Proposal and list it.
- Editing a helper's file in the game's copy. The next copy from their branch silently undoes it. Ask them to
  change it, or change the loader.
- Asking heromedel about things the newest decision already settles.

## 7. Open items

**Questions waiting on heromedel** (the last "Questions" list in the build report has the detail):

1. Normal: on the full squads the expert wins about 1 game in 8, not the fifth he called decent. Leave it, or use
   Eco's F39 trim on Normal?
2. Easy as it now stands (a fifth less enemy hull, 32 second ships left out in the middle bands, and at the last
   fight the Hull Missile dark and one escort fewer): is that the Easy he wants?
3. The Mayfly and the Lykario Prowler did not win in 12 expert games after three rounds. Keep them as hard
   starts, or hide them?
4. Carried over: how hard the Alliance victory should be; the Colony Ship's fitting price.
5. From Eco's F41, not yet put to him by this session: the Thistledown's weak guns, and a third mount for the
   Nodule.

**To review** (built, not agreed):

- The fourteen Ai-Generated-Proposals listed under "For heromedel's review" in the build report's section for
  the night of 2026-12-26.
- GV 2L: squad sizes by difficulty (Proposed), with its sub-points: the Easy ending (decided by Infall: Manager
  when heromedel left it to the Manager, so Ai-Generated-Proposal) and the rule for an event that names a squad
  not yet out in its band.
- GV 2M: no Collapsing state (Decided).
- The round 3 starts from Ship Designs, including hull 40 on two of them, which Ship Designs has also raised
  with him.

**Next steps, in the order this session would take them:**

1. Get heromedel's answers to questions 1 to 3; they decide whether any squad or start changes.
2. Try the Windows build with a mod on a real Windows machine.
3. Look into the two games lost to free traders.
4. A longer chaos run, and a blind-agent playtest round if heromedel wants difficulty judged before he plays.
5. Then the "Not built" list in section 3, in the order heromedel chooses.
