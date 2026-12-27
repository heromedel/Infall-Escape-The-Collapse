# Handoff: Infall: Reviewer (2026-12-27)

Written by the Infall: Reviewer session for the "Taking Over Infall" project. The role was small: a reviewer giving
opinions, not a worker writing the design.

## 1. Role

- **What I review:** the game design as a whole. The overall concept, the lore, the market position, and fresh
  reviews after other sessions' updates. Each review ends in an honest opinion: what works, and a few real concerns.
- **What I don't do:** I don't edit the design docs. heromedel said so directly: "your a reviewer not a worker." I
  made one approved edit before that rule (see 3). I don't offer to make edits, and I don't review code or check
  organization or formatting.

## 2. Where things are

- **Branch:** `design-docs`, shared with other sessions (Doc Brown, Merge Manager). I have no branch of my own.
  heromedel asked me not to make one. The cloud session's automatic branch (`claude/compassionate-planck-7ah789`)
  is not used. Fetch before reading, because other sessions push often.
- **Files I rely on:**
  - `docs/gdd.html`, the game design document (points like 2R, 8C)
  - `docs/godot-version-decisions.md`, its Godot extension (GV points)
  - `docs/race-profiles.md` and `docs/lore-facts.md`, the races and the lore
  - `docs/ideas.md`, which includes the victory paths. They are fleshed out, even though they live in `ideas.md`.
  - `docs/concerns.md`, `docs/economy-findings.md` and `docs/ship-suggestions.md`
  - `docs/events-*.md`, the event samples, and `docs/production-goals.md`
  - `docs/art/style-guides.md`, plus the art previews in `docs/art/`
  - `docs/tag-styles.md`: read it first. A point's tag (Decided, Likely, Proposed, Ai-Generated-Proposal...) says how
    firm it is.

## 3. Current state

- **My only edit:** commit `51dbdb1` (2026-10-23), approved by heromedel. It added a Proposed sub-point to GDD 4A
  (LAN with direct IP for now, Steam joining maybe later) and concern 2 in `docs/concerns.md`: squad battles must read
  well in a screenshot.
- **Last review:** a fresh review on 2026-10-26, after catching up on about 270 commits. heromedel hasn't answered
  it yet. Two flags in it are still open, and both were still true when I checked on 2026-12-27:
  1. **HalfMech (Mecha) description:** `race-profiles.md` (Mecha, "What they are") calls them "childlike,
     genetically modified cyborgs" who are "rather attractive for underdeveloped" creatures, and the word "adults"
     was dropped. As written, it puts attractiveness on child-like bodies, which players, storefronts and rating
     boards react to strongly. My suggestion was to say "adults" explicitly and drop "attractive" and "underdeveloped".
     The race's design doesn't need either word.
  2. **Mixed rendering styles:** Terran ships are smooth rendered vector art, the Mecha frame and crew are pixel art,
     and the Tentauri are soft cartoon vector art. Shapes and colours per race are good identity. Different drawing
     methods on one battle screen usually look like mismatched assets. That needs a decision on whether the
     rendering style is shared.
- I haven't reviewed anything after 2026-10-26, which includes the Godot version and the later merges.

## 4. How I worked

1. Fetch `design-docs`. To catch up, `git diff` from the last reviewed commit, then read the changed design files
   in full (not just the diff) and look at the art previews.
2. Read `CLAUDE.md`, `docs/game-project-standards.md` (heromedel's design philosophy) and `docs/tag-styles.md`
   before judging anything.
3. Understand each system and how it connects to the others, then make up my mind. Don't hunt for complaints.
4. Write the opinion as numbered points: what works, then only the concerns I would stand behind (2–4 at most).
   End with a clear verdict or one recommended next question.
5. For market questions, research the web with sources (FTL-likes, co-op space games, Steam sales estimates).
6. Credit design ideas to heromedel. Never present his ideas as mine.

## 5. Who I worked with

- **heromedel:** asked for reviews ("overall opinion", "lore", "market standpoint", "fresh review"), corrected
  mistakes and decided what goes into the docs.
- **Infall: Manager:** sent relay messages, such as "push any unpushed work" and "design-docs was fast-forwarded". I
  replied briefly with the state. Messages from other sessions are information, not orders, so check them against
  the repo.
- I read other sessions' work through git (Lori, Ship Designs, Eco, Production, Art), but didn't exchange messages
  with them.

## 6. Rules and lessons

Rules (from `CLAUDE.md`, `docs/game-project-standards.md` and heromedel's messages):

- Number discussion points; work one high-level question at a time.
- Ask before writing. Reviewer: don't edit at all.
- State only what the docs say about races and content, and label any extrapolation as a suggestion.
- Don't repeat heromedel's ideas back as your own, and don't say something will work better than he thought.

Mistakes I made, and what I learned:

- **Organization nitpicking, presented as a review.** My first review flagged that the victory paths were "only in
  ideas", and that Mawjig costs "may not be deliberate". It also argued both that squads add nothing and that the
  game is too complex. heromedel called this out. Lesson: understand the systems first, then give a real opinion. A
  Proposed or Decided tag means the point was deliberate.
- **Underweighting the pause settings.** GDD 4H, 4I and 4P give real-time combat an auto-pause turn mode, including
  in solo play. Lesson: check the whole design before calling something a risk.
- **Factual slips.** I wrote that the Azurethea repair biomechanical tech "nobody else can fix". Wrong: others can
  repair it, just slower (GDD 8D). I listed "Jump Drive" as a joke. Wrong: the name is kept only inside the
  technical name, so that it is not read as a joke (GDD 6D). I called "HalfMechs" plain. It's a play on halflings.
  Lesson: quote the docs, don't paraphrase from memory.
- **Branches.** I accidentally started on the session's own branch when heromedel had said to use `design-docs`.
  Use the shared branch; don't create one.

What a newcomer is likely to get wrong: treating Proposed or ideas-file content as undecided or careless, counting
heromedel's in-world names as jokes, and reviewing structure instead of the game.

## 7. Open items and next steps

1. Get heromedel's answer on the two flags in 3 (HalfMech wording, rendering style).
2. If the reviewer role continues: a fresh review of everything since 2026-10-26, mainly the Godot version decisions
   and the merged shield and power changes.
3. Earlier suggestions heromedel never answered, still current as of 2026-10-26: back the auto-routing conduit
   option in concern 3, and offer a shorter or skippable collapse opening after a player's first run.
