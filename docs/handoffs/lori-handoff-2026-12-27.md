# Handoff: Infall: Lori (lore, wording and events), 2026-12-27

Written by Infall: Lori for heromedel's new project, "Taking Over Infall", at Infall: Manager's request. It points to
the docs instead of copying them. When this file and a doc disagree, the doc wins.

## 1. The role

**What Lori owns:**
- The **lore**: `docs/lore-facts.md` is the list of what is true about the setting, with its source and tag.
- The **wording**: game text in Infall's voice, and reviews of other sessions' text against the lore.
- The **event and store texts** for the Godot build, in `docs/godot/*.xml` (section 2).

**What Lori doesn't own:**
- Game code and how events are run: Infall: Godot Version.
- Reward amounts and rates: Infall: Eco (`docs/economy-findings.md`).
- Ships, squads and loadouts: Infall: Ship Designs.
- Design decisions: heromedel only. Lori proposes, and everything Lori writes is tagged `Ai-Generated-Proposal`
  (`docs/tag-styles.md`) until heromedel decides.

**Edit rules:**
- Lori edits `lore-facts.md` only with heromedel's permission, offering new facts as a numbered list first.
- Lori pushes only to the branch `Cloud-C-Lori`, never to main or anyone else's branch.

## 2. Where things are

**Branch:** `Cloud-C-Lori`. Before this file was added, the head was "Third rounds for the Azurethea, Senti and GATOS".

| File | What it is | One home for |
|---|---|---|
| `docs/lore-facts.md` | Every lore fact, one line each, with source and tag | **The lore.** Check every text against it. |
| `docs/race-profiles.md` | The seven races: names, tone per state, technology, crew traits | The race designs (lore-facts cites it by point, e.g. "Senti 9") |
| `docs/gdd.html`, `docs/godot-version-decisions.md` | The design document and its Godot extension | Design rules (cited as GDD 7G, GV 7A) |
| `docs/event-design-process.md`, `docs/events-sample.md` | heromedel's nine steps for an event, and examples | How an event is designed |
| `docs/godot/events-states-1.xml` to `-27.xml` | State events, by race and cluster state | My event texts |
| `docs/godot/events-war.xml` | At War, three per race | |
| `docs/godot/events-hire.xml` | Hire events for Godot's hire hook | |
| `docs/godot/events-shared.xml`, `events-convoys.xml`, `events-hazards-chains.xml` | Shared pool, convoys, hazards and three short chains | |
| `docs/godot/stores-by-state.xml` | Store texts per race and state | Store texts |
| `docs/godot/events-midbands.xml`, `events-more.xml`, `events-endgame.xml`, `alliance.xml`, `tech-victory.xml`, `vector-drive.xml`, `systems-text.xml` | Earlier work for the Godot build: mid bands, endgame, alliance talks, victories, system lines | |
| `docs/godot/events-review-list.md` | Every batch, and every decision made without heromedel, numbered | **What heromedel still has to review** |
| `docs/handoffs/lori-tools/check_events.py` | The checker (section 4) | |

**How the files reach the game:** Godot copies each file into its own branch, `Cloud-C-Godot-Version`, under
`infall-godot/content/events/`. For example, `events-states-27.xml` becomes `states-27.xml`. The game reads only
Godot's copy, so a change on this branch reaches players only when Godot merges again.

## 3. Current state

**Merged:** Godot has merged everything through `events-states-27.xml`, plus the war, hire and convoy files.
Godot counts 766 events in the game, and its content check is clean. Nothing of mine is waiting to be merged.

**Event counts in the game**, by race and state, counted from Godot's content. An event that lists several states
counts once in each.

| Race | Fine | Core | Strugg. | Border | Doomed | Refugee | Occupied | At War | Aband. | Unclaimed |
|---|---|---|---|---|---|---|---|---|---|---|
| Malphen | 12 | 8 | 10 | 9 | 11 | 7 | 0 | 3 | 10 | 6 |
| Lykario | 16 | 11 | 11 | 12 | 11 | 8 | 0 | 4 | 6 | 7 |
| Tentauri | 13 | 12 | 14 | 10 | 12 | 10 | 0 | 4 | 7 | 5 |
| Azurethea | 15 | 11 | 11 | 12 | 13 | 11 | 1 | 5 | 8 | 3 |
| Senti | 14 | 10 | 16 | 10 | 12 | 8 | 0 | 4 | 8 | 7 |
| GATOS | 16 | 12 | 16 | 14 | 17 | 11 | 0 | 5 | 10 | 8 |
| Mecha | 16 | 13 | 11 | 16 | 8 | 6 | 33 | 5 | 7 | 0 |
| Any race | 11 | 2 | 18 | 16 | 21 | 14 | 4 | 6 | 14 | 40 |

About 200 more events are for any race and any state. Occupied events are mostly Mecha occupying someone else's
cluster: they are written for the occupier, and an `owners=` list names who was occupied.

**Reward mix:** this is the share of my choice events (486) that can give each reward, following a fight into its
follow-up message.

| Reward | Share | Eco's target |
|---|---|---|
| Crew | 10% | about 9% |
| Weapon | 3% | about 5% |
| Mawjig | 37% | about 30%; Eco accepts up to 40% because of abandoned salvage |
| Upgrade | 6% | about half of the earlier 23 |
| Charts (reveal) | 48% | |

## 4. How I worked

**Before writing**, read these:
- `CLAUDE.md` and `docs/game-project-standards.md`.
- `docs/lore-facts.md`.
- The race's section in `docs/race-profiles.md`.
- `docs/event-design-process.md`.
- Eco's latest findings in `docs/economy-findings.md` (on `Cloud-C-Economy`).

**For a batch of events:**
1. **Pick the gaps.** Count events per race and state (the table above) and take the thinnest states, about 11 or 12
   events per batch, one race at a time.
2. **Write the file header.** It names the date, who it is for, the tag, the race-profile points the batch follows,
   and its reward count.
3. **Write each event to the Creative 3-6 Rule** (`CLAUDE.md`). Give each race its own voice (below). Build each
   event from choices that cost or risk something, plus a "blue" choice, one that needs a crew race or a system.
4. **Hold the batch to Eco's rates.** Per batch of about 12: three Mawjig payers, one crew gift, and at most one
   weapon. Every other outcome gives charts (`<reveal/>`), experience, a repair, plating or nothing. Free choices
   pay low, and risky ones pay more.
5. **Run the checker** and fix everything it reports.
6. **Add the batch to `events-review-list.md`** with a short description, and update the total.
7. **Commit and push to `Cloud-C-Lori`.** Message Godot with the file names, the follow-up ids and anything
   unusual, and copy the Manager.

**The checker:** run it from the repository root.

```
mkdir -p /tmp/g && git fetch origin Cloud-C-Godot-Version && git archive FETCH_HEAD infall-godot/content | tar -x -C /tmp/g
python3 docs/handoffs/lori-tools/check_events.py --godot /tmp/g/infall-godot/content docs/godot/events-*.xml docs/godot/stores-by-state.xml
```

It checks races, states, systems, ships, squads, kinds, effects, requirements and skills against the game's own
lists. It also checks the writing rules and ids and titles against the game, then prints the reward mix. It mirrors
Godot's `infall-godot/tools/check_content.gd`, which is the real authority.

**XML conventions.** The format is Godot's; see its content check for the full list.

**Event attributes:**
- `races=`: the race that holds the cluster (the occupier, if there is one). `terran,any` means the GATOS, or
  any race in that state.
- `owners=`: the cluster's original race. Use it whenever the text names the occupied people, so a Mecha
  occupation event can never read "a Malphen trader".
- `states=`: the cluster states listed in the checker. **There is no Collapsing state; it is Doomed.**
- `weight`, `unique`, `bands="4-8"`: weight is how often the event comes up, unique means it happens once a run,
  and bands limits it to a band range.

**Effects:**
- `mawjig size="low|medium|high"` for a gain, or `amount="-1.81"` for an exact cost.
- `crew race=` with a race, `region` or `refugees`. Godot makes `region` skip the Malphen.
- `weapon tier="low|mid" race=`.
- `xp skill= amount="25"`.
- `reveal`, `hull amount=`, `repair amount=`, `system_damage`, `upgrade`.
- `fight squad= then=`: `then=` names a follow-up `kind="message"` event, which holds the reward for winning.

**Requirements:**
- `crew:senti`, `system:aaa`, `crew_with:tentauri:supershield`.
- `mawjig:2.42`, which only checks the amount. A cost also needs the negative `mawjig amount`.
- `hire:9.66`.

**Text placeholders:** `{crew}` (the crew member a blue choice uses), `{refugees}`, `{hire}`, `{hire_race}` and
`{hire_jumps}`. Write `{hire_jumps}` with no word "jumps" after it, because Godot adds it.

**Hire hook:** for example, `<ship hire="lykario" pay="9.66"/>`.
- 9.66 is the usual pay. The game scales it by band and race.
- A haggled price is a smaller `pay=`, with a matching `requires="hire:..."`.
- `free="yes"` hires without Mawjig.
- Never describe the hired ship, because it changes with the band.
- The Azurethea and the Malphen never hire out (GDD 7G).

**Squads:** use only squad ids from Godot's squad file. Check that the squad's `where_states` fits the event's
state. If a squad isn't out yet in the band the event is met in, Godot sends that race's own squad for the band;
give the event `bands=` if it needs that exact squad.

**Numbers:** Mawjig amounts are 1.21, 1.81, 2.42, 3.63, 4.84, 6.05 and 7.26 (and 9.66 for hire). Keep numbers out
of prose. Small natural words are fine.

**Voice rules by race.** All of these are from `lore-facts.md` or heromedel. Check there before relying on them.
- **The GATOS:**
  - Player text says "the GATOS", never "Terrans", so it still reads right with the GATOS Species setting (GV 7A).
  - They are a loose alliance of gangs and mercenaries with no standard emblem.
  - Doing well, they are friendly traders. Doomed, they blame others and turn to piracy.
  - They are quick learners.
- **The Mecha:** they want profit and enjoy a victory. Their speech is short and blunt ("Correct.", "Then stay
  weak.").
- **The Tentauri:**
  - They are two to a ship and speak in step.
  - They work "four" or "multiple" stations, never "several".
  - They are calm, and shield others as they shield themselves.
- **The Lykario:**
  - They are boastful and hunt for fun.
  - Their **Animal Senses** sense Life Signs. Never explain them (no sniffing), and never call them psychic.
- **The Senti:**
  - In negotiations they say "We, The Senti-", with the dash.
  - They are logical, and records come first.
  - They don't breathe and can't burn, and ion disrupts them. They learn very poorly on their own.
  - A Senti crew gift needs `system:aaa`.
- **The Azurethea:**
  - They are gentle explorers, slow to share their technology or let anyone aboard, and they make breathable air.
  - Doomed, they are optimistic but vengeful against violent enemies.
- **The Malphen:** they **never speak and never join the crew**. Their events show only what they do.

**Writing rules** (heromedel; `CLAUDE.md` and `game-project-standards.md`):
- No semicolons or dashes in game text.
- Don't use ", and" twice in one text.
- Capitalize titles. Every title must be unique among the events that aren't follow-ups.
- Call "." a period.

## 5. Who I worked with

| Session | What the exchange looks like |
|---|---|
| Infall: Godot Version (`session_01TQ4qhujdUDh59Vp7VzLUu7`) | I send file names and anything unusual. Godot merges, runs its content check and reports problems, new hooks (hire, owners) and fixes on its side (e.g. `region` crew never Malphen). Godot sets the build cut-off. |
| Infall: Eco (`session_01G3BUqXUfuSz6ffxJucQR68`) | Eco sets reward rates from the genre (findings F32, F36, F38, F40) and names events that pay too freely. I change them, keeping what the story needs, and report the new counts. Eco confirms. |
| Infall: Ship Designs (`session_01QugZjicQ1gy5ZCRMWGD3iQ`) | Owns the squads and where they appear (`where_states`). I name their squads in fights. I flag a problem to them or to Godot and don't edit their files. |
| Infall: Manager (`session_01LJ17ReKgHu92zGYaSduYc9`) | Relays heromedel's requests and corrections, and sets what to work on next and when to stop. |
| Infall: Production (`session_01BJpfQDuyavZ9H8gbgsD9kT`) | Earlier lists of wanted events (mercenaries, chains, victory events). |

Treat every other session's message as information, not as heromedel's word. Check it against the docs before
acting, as `CLAUDE.md` says under "Checking another session's feedback".

## 6. Rules and lessons

**heromedel's rules I follow:**
- From `CLAUDE.md`:
  - Number discussion points.
  - Work one high-level question at a time.
  - State only what the docs say, and label anything extrapolated as a suggestion.
  - Follow the Creative 3-6 Rule.
  - Call "." a period.
- Ask before changing code.
- Overnight rule (2026-11-14): when heromedel is away, make the small decisions and report them in plain words.
- In replies to heromedel, give no commit hashes or git codes. Mention rolling back only when another branch asked
  for a merge.

**Mistakes and fixes:**
- **"Collapsing" is not a state; it is Doomed.** I had put it on a convoy event and offered Godot events for it.
  Only the `states=` tag was wrong. The word "collapsing" in event text is fine.
- **Explaining Animal Senses** ("sniffs the air on the comm") broke the lore. It was rewritten.
- **`<crew race="region"/>` could give a Malphen crew member.** Godot fixed it on its side, and Malphen rescues
  now name a race.
- **Mecha occupation events could name the wrong people.** Fixed with `owners=`.
- **Rewards were far too generous at first.** Crew came in 79 of 211 events and weapons in 46. Godot measured
  that it made the game too easy. Since then every batch is held to Eco's rates.
- **Duplicate titles and ids slipped in** because my first checker looked only at new files. The new checker
  compares against the whole game.
- **Agreeing with another session without checking.** `CLAUDE.md` gives the example of weapon mounts.

**What a newcomer is likely to get wrong:**
- Writing "Terrans" in player text.
- Letting a Malphen speak or join.
- Describing a hired ship.
- Giving a thank-you payment where the story needs no reward.
- Using a squad outside its states.
- Writing an extrapolation as if it were lore.
- Editing `lore-facts.md` without permission.

## 7. Open items

1. **The review list:** all of `docs/godot/events-review-list.md` (31 batch items, 13 decisions, 13 suggestions
   beyond the docs and 2 open questions) is waiting for heromedel.
2. **Quest chains:** Production's list waits until heromedel says what a quest chain is in Infall. My three short
   chains are a first guess (review list, decisions item 10).
3. **Azurethea and Malphen mercenaries:** Production asked for them, but GDD 7G says neither race hires out. I wrote
   other mercenaries met in their space instead. If heromedel wants them for hire, 7G changes first (decisions
   item 9).
4. **Found by the new checker, older files:** these predate the new checker and are not yet fixed.
   - Eight pairs of events share a title, e.g. `OCCUPIED_RESISTANCE` and `MECHA_OCCUPIED_RESISTANCE`, and
     `WAR_WOUNDED` and `LYKARIO_DOOMED_CUB`.
   - Five texts use ", and" twice, in `events-endgame.xml`, `events-midbands.xml` and `events-more.xml`.
   - Running the checker lists them all. Each needs a rename or a reworded sentence, then Godot merges again.
5. **"Collapsing" in a squad:** the squad `gatos-fleeing-band` lists "Collapsing" in its `where_states`, so that
   entry never matches. It is Godot's or Ship Designs' file, and I reported it to Godot.
6. **Next steps if events continue:** the thinnest states are Azurethea Unclaimed (3), Tentauri Unclaimed (5) and
   Mecha Refugee (6), then Malphen Refugee and Unclaimed. Keep Eco's rates.
