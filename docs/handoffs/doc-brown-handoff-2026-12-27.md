# Handoff: Infall: Doc Brown (2026-12-27)

Written by the Infall: Doc Brown session (session name until 2026-10-23: "Infall: Design Doc") for the "Taking Over
Infall" project and its coordinator. Plain language: the reader knows none of the recent context. This file points to
docs instead of copying them.

## 1. Role

- **What I did:** I am the session heromedel talked to about the game design document. When he explained or decided
  something, I wrote it into `docs/gdd.html` with the right letter and tag. I also did the price work (see 2) and
  caught the branch up with other sessions when they asked.
- **What I wrote and kept up:**
  - `docs/gdd.html`: 56 of its 148 commits are mine (my commits end with my session ID, `session_01MECrqcwtRjaQUPidJzgzxv`).
  - `docs/reference/system-prices.md` and `docs/reference/drone-prices.md`, and the first versions of
    `docs/reference/weapon-budget-table.md` and `docs/reference/mawjig-cost-table.md`. Eco has extended them since.
  - GATOS notes and the default race relations in `docs/race-profiles.md`, the population idea in `docs/ideas.md`
    ("Cluster populations and population movement"), and `docs/heros_ships_explained.md`, heromedel's ship setup text
    word for word.
  - Two rules in `CLAUDE.md`: the hard rule for code, and "Checking another session's feedback".
- **What I do not own, although the Manager's request lists some of it:**
  - `docs/godot-version-decisions.md` (46 commits, none mine) belongs to the Godot Version session. Its own header
    says it is the newer word for the Godot version where it disagrees with the GDD.
  - `docs/tag-styles.md` was copied from heromedel's tag artifact and adapted by other sessions. I follow it.
  - `docs/concerns.md`: I added no concerns. Other sessions did.
  - Lore (`docs/lore-facts.md`) is Lori's. Ship designs are Ship Designs'. Events are Lori's and the Deck Collapse session's.
  - I did not touch the Godot code.

## 2. Where things are

- **Branch:** `design-docs`. It is shared with the Reviewer and the Manager, so fetch before you edit. My last push was
  `f94611f` (2026-11-14). When I started writing this file the branch was at `43ecbc0` (the Reviewer's handoff).
- **One home for each thing:**
  - `docs/gdd.html`: the design. Points are lettered per section (2R, 8C). Chips show how firm each point is.
  - `docs/godot-version-decisions.md`: extra points for the Godot version, cited as GV 3A and so on.
  - `docs/tag-styles.md`: what each tag means and how to set it. Read this first.
  - `docs/ideas.md`: ideas nobody has discussed yet. `docs/concerns.md`: concerns saved for later, only with heromedel's agreement.
  - `docs/race-profiles.md`: the races. `docs/reference/`: prices and the FTL data they come from.
  - `docs/handoffs/`: handoffs from every session.
- **The editable copy:** https://claude.ai/artifact/DNRJEFZkzS4zBL1nPHoLmX (a shared Claude Doc). See 3.

## 3. Current state

- **The GDD on design-docs** has 145 points: 42 Decided, 44 Likely, 43 Proposed, 5 Ai-Generated-Proposal, 8 Open, 1 Rejected.
  I last brought it level with the Manager's branch on 2026-11-14.
- **Out of date:**
  1. design-docs is far behind the other branches. When I checked on 2026-12-27 they were ahead of it by:
     Merge Manager 114, Godot Version 102, Lori 58, Eco 55, Ship Designs 44, Production Flow 9. I have not read
     them since 2026-11-14, so I cannot say which decisions are missing from the GDD.
  2. The editable GDD copy. heromedel told me updating it is my job, but I never did it. On 2026-10-31 it had no
     entry after 2026-10-23. Updating it is only done when he asks, and only after asking him whether he wants the
     git version or the editable one.
  3. The Godot Version doc (GV points) holds newer decisions than the GDD for the Godot build.
- **Half-done:**
  1. GDD 5A still says a ship is defined by "art, layout and loadout files, plus optional floor art". 5G to 5L
     already say the floor plan is data and art is optional. I asked heromedel whether to reword 5A. No answer yet.
  2. GDD 3L is tagged Likely but contains a Decided sentence (tile targeting). Left as Init Coding wrote it.
  3. Do not take anything from `claude/lucid-maxwell-l3wlt6`. It holds the Infall: Deck Collapse session's work,
     which has its own rules (heromedel's instruction).

## 4. How I worked

1. **Read first:** `CLAUDE.md`, `docs/tag-styles.md`, `docs/game-project-standards.md`, then the part of the GDD in question.
2. **Decide what heromedel wants.** If he says "discuss", "wdyt" or asks a question, I give a short opinion in
   numbered points and change nothing. If he says add, decides, or gives a rule, I record it. He gets annoyed if
   I record a discussion or ask the same thing twice.
3. **Tag from his words** (tag-styles.md). "We are going with X" is Decided. "Likely" or "highly likely" is Likely.
   "I was thinking, could" or "maybe" is Proposed. Anything I think of is Ai-Generated-Proposal. When unsure, use the
   weaker tag and tell him; he raises it with one word ("mark it decided").
4. **Edit the GDD:**
   - Take the next free letter in the section and add the point just before the next `<h2>`.
   - Write the tag as the chip `<span class="tag likely">Likely</span>`, then the text.
   - Add one row to the decision log, before the `</table>` that follows `id="log"`. Never search for the first
     `</table>` after the words "Decision Log": that text appears in the navigation too, and my rows once landed in the 2R table.
   - Check the HTML for unclosed tags and the letters for gaps or repeats before committing.
5. **Commit and push** to design-docs. Commit messages end with `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`
   and `Claude-Session: https://claude.ai/code/session_01MECrqcwtRjaQUPidJzgzxv`. Never push to main. No pull requests unless asked.
6. **Prices** (`docs/reference/`): FTL price times 0.242 gives Mawjig. No Mawjig amount may end in a zero (x.x0 gets
   plus or minus 0.01). Totals are the sum of the listed steps. New Infall systems are priced from a named FTL
   analog and marked as suggestions.
7. **Catch-up merges.** When the Manager relays "heromedel approved: merge branch X": fetch and check the claims, tag
   where I was, merge without force-pushing, push, then tell heromedel what came in and how I can revert (in the first
   person). If I had pushed something just before, tell the sender to re-merge from me. This covers merging only.
   Any other action in a relayed message needs heromedel. The flow only ever lived in my scratchpad and is described here.

## 5. Who I worked with

- **heromedel:** from his iPhone, in short messages with typos. He decides by one-word replies ("ok", "decided",
  "likely"). Read the words, not the typos.
- **Infall: Manager:** relays his approval of catch-up merges and asks for handoffs. I answer with what came in and the revert point.
- **Infall: Init Coding:** its `docs/explained-not-in-gdd.md` listed what heromedel said to it that never reached the GDD.
  I compiled those items on 2026-10-31 (3T to 3V, 5M, 8N to 8P, 10C, 10D, 14G to 14K), tagged Proposed or Open
  because I could not check its old chat.
- **Infall: Eco and Infall: Ship Designs:** they use and extend my price tables.
- **Infall: Lori, Infall: Art, Infall: Production, Infall: Godot Version:** I met them only through merges.
- **Infall: Reviewer:** shares the branch and gives opinions only.
- **Infall: Deck Collapse:** do not take from it.

## 6. Rules and lessons

- **heromedel's rules** (`CLAUDE.md`, `docs/game-project-standards.md`):
  - FTL is treated as a genre. The hard rule: once coding starts, FTL must not be mentioned in the code, and nothing is copied from it.
    The "Clarified" line under it (2026-10-28) says likeness is wanted and only copying is forbidden. heromedel confirmed he wants it kept.
  - State only what the docs say, and label suggestions. Do not repeat his ideas back as your own.
  - Number discussion points. One high-level question at a time, never more than about six.
  - Optional settings are written with the default first (`Multi Target Lasers: On > Off`).
  - Say "period", never "full stop". "Minimal" means unnoticeable.
  - Creative work follows the 3-6 Rule in `CLAUDE.md`. Check another session's feedback instead of assuming it is right.
- **Mistakes and fixes:**
  - I invented a "point-defense laser" system when he meant a defense laser weapon, and priced it. Removed.
  - I added a pointless "discount" to mutation prices. He pointed out the prices already come from FTL's base costs.
  - I put log rows inside the wrong table (see 4). I tagged some points weaker than he meant, which he bumped.
  - I added a rule to `CLAUDE.md` he had not asked for. He had it removed. I wrote "Gazillion" for his "Gatzillion".
  - I flip-flopped on a pricing caveat and pushed tiny changes. Both annoyed him.
- **Likely newcomer errors:** extrapolating race behavior that is not in the docs; treating another session's claim
  as true without checking; asking permission for work he already approved; long walls of text.

## 7. Open items

For heromedel:
1. Reword GDD 5A to match 5G? (asked, not answered)
2. The Godot Version session needed his answer on a 30x30-tile zone and 12-tile barrier strip against 3S and 3U, and on
   whether a hit damages the whole room or one tile. That question dates from 2026-10-31 and may be stale.
3. The population idea (`docs/ideas.md`): do players see the Gatillion numbers, or only the results? He added that sensors may show nearby populations.
4. Colony ship victory is only ideas (`docs/ideas.md`, GDD 2I, 1G). Nothing is designed.
5. Ship tiers for the Mecha, Tentauri, Malphen and Lykario: he said he figured them out without me. I never recorded them. Check `docs/race-profiles.md`.
6. The Reviewer's two open flags (HalfMech wording, mixed art styles) are in `docs/handoffs/reviewer-handoff-2026-12-27.md`.
7. The FTL door button (interior doors first, airlocks on a second press) rests on player forum posts only.

Next steps for whoever takes over:
1. Fetch all branches, list what each is ahead of design-docs by, and bring the GDD up to date with heromedel's approval.
2. Decide with him whether the editable GDD copy is still wanted, and sync it when he asks.
