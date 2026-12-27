# Events of 2026-12-26: for heromedel's review

Infall: Lori wrote these overnight, at the Manager's request, for Infall: Godot Version. Everything in them is tagged
Ai-Generated-Proposal (2026-12-26). This list gives the decisions made without you, so you can check them by number.

## The files (all in `docs/godot/`)

1. `events-states-1.xml`: the GATOS in six states (Struggling, Doomed, Border, Refugee, Occupied, Abandoned), two
   events each. Also four stores behind a fight.
2. `events-states-2.xml`: the Azurethea and the Tentauri, the same six states.
3. `events-states-3.xml`: the Senti and the Lykario.
4. `events-states-4.xml`: the Mecha and the Malphen.
5. `events-hazards-chains.xml`: hazard events, three short chains, and the collapse by distance.
6. `stores-by-state.xml`: 32 store texts, one for each race and state that had none, written to Eco's store stock
   table (F21): Core full, Doomed nearly empty with crew wanting out, Refugee with crew to hire, At War weapons first.
7. `events-shared.xml`: 24 events for the shared pool (items, unclaimed and abandoned clusters, distress) and four
   mercenary encounters in Azurethea and Malphen space.
8. `events-states-5.xml` to `events-states-8.xml`: a second round of state events, two more per race and state,
   lowest-count races first (Malphen and Lykario, then Azurethea and Tentauri, then Senti and GATOS, then Mecha).
9. `events-convoys.xml`: 8 convoy events for the new unarmed convoy squads. Attacking a convoy pays nothing.
10. `events-states-9.xml`: 12 Malphen events for Doing Fine and Core (and their 2 follow-ups), the states they
    had almost none in. The Malphen stay wordless and patient. Three pay Mawjig, one gives a crew member.
11. `events-states-10.xml`: 12 Lykario events for Doing Fine and Core (and their 2 follow-ups): raids for fun,
    dens hunting each other, ships left on autopilot. Three pay Mawjig, one gives a crew member.
12. `events-states-11.xml`: 12 Tentauri events for Doing Fine and Core (and a follow-up): calm shielded regions,
    polite passage that they force when refused, a lone Tentauri whose other is gone. Two pay Mawjig, one gives crew.
13. `events-states-12.xml`: 12 Azurethea events for Doing Fine and Core (and a follow-up): explorers at the tips
    of the veins, quick surrenders, a pilot outside without a suit. Three pay Mawjig, one gives crew.
14. `events-states-13.xml`: 12 Senti events for Doing Fine and Core (and a follow-up): relays that want to record
    everything, a slow learner, an archive where nothing may leave. Three pay Mawjig, one gives crew (with an AAA).
15. `events-states-14.xml`: 12 GATOS events for Doing Fine and Core (and a follow-up): patrols, gangs arguing over
    turf, a bounty board, a station with room for every race, a core that won't believe in the collapse. Three pay
    Mawjig, one gives crew.
16. `events-war.xml`: 21 At War events, three for each race (and 6 follow-ups), from the side that holds the
    cluster. The enemy is never named and its fights name no squad, so the game sends the other side's ships.
    Six pay Mawjig, two give crew, one gives a weapon.
17. `events-states-15.xml`: 12 more Malphen events, for Struggling (hungry), Border (growing into the
    neighbours) and Refugee (other people passing through), and 4 follow-ups. Three pay Mawjig, one gives crew.
18. `events-states-16.xml`: 12 more Lykario events, for Struggling (denial), Doomed (vicious but cheerful),
    Refugee and Abandoned, and 2 follow-ups. Three pay Mawjig, one gives crew. Twelve new titles were also changed so
    that no two events share a title.
19. `events-states-17.xml`: 12 more Tentauri events, for Struggling, Doomed, Unclaimed (lone Tentauri far from
    home, the state they had one event in) and Abandoned, and 3 follow-ups. Three pay Mawjig, one gives crew.
20. `events-states-18.xml`: 12 more Azurethea events, for Struggling (open to trade at last), Border, Unclaimed
    (they had none) and Abandoned. Three pay Mawjig, one gives crew.
21. `events-states-19.xml`: 12 more Senti events, for Unclaimed (they had none), Struggling, Border and
    Abandoned, and a follow-up. Three pay Mawjig, one gives crew (with an AAA), one gives a weapon.
22. `events-states-20.xml`: 12 more GATOS events, for Struggling (hopeful), Doomed (blame and black paint),
    Border and Unclaimed. Three pay Mawjig, one gives crew.
23. `events-states-21.xml`: 12 Mecha events for Doing Fine and Core (and 3 follow-ups), all with owners="mecha"
    so they happen only in the Mecha's own space: territory, greed, contests and their core yards. Three pay
    Mawjig, one gives crew.
24. `events-states-22.xml`: a third round of 12 Malphen events, for Doomed, Unclaimed, Abandoned, Border and
    Core, and 2 follow-ups. Infected debris shows its risk to the player. Three pay Mawjig, one gives crew.
25. `events-states-23.xml`: a third round of Lykario events, 11 for Unclaimed, Border, Core and Doing Fine, and 3
    follow-ups. Three pay Mawjig, one gives crew, one gives a weapon. In `events-states-16.xml` an abandoned den that
    was too close to an older one became a den still cloaked.
26. `events-states-24.xml`: a third round of Tentauri events, 11 for Border, Refugee, Core, Doing Fine and
    Unclaimed, and a follow-up. Three pay Mawjig, one gives crew.
27. **Rewards, Eco's later counts (F38, F40).** Seven no-risk payments in `events-states-4`, `5` and `7` became
    charts, experience, plating or nothing, and one safe betrayal was lowered. Upgrades were cut from 56 events to 26
    (6%): free and blue-choice upgrades became experience, charts or repairs; those bought for Mawjig or won in a
    fight stay. A Lykario line that explained Animal Senses ("sniffs the air") was rewritten.
28. `events-hire.xml`: 12 hire events for Godot's hire hook, two for each race that hires out (GATOS, Mecha,
    Tentauri, Lykario, Senti) and a hiring board for whoever holds the cluster. The texts never describe the ship,
    since it changes with the band. None for the Azurethea or the Malphen (GDD 7G).
29. `events-states-25.xml`: Azurethea, round three (13 events): Refugee, Doomed, Core, Doing Fine, Border and
    Abandoned. Refugees who are happy to leave and won't let violent people in, a doomed vengeance hunt joined only
    by peaceful ships, the elders arguing over whether to share their growing, and a yearly night bloom.
30. `events-states-26.xml`: Senti, round three (12 events): Refugee, Unclaimed, Abandoned, Doomed and Core. An
    ark offering to keep refugees' records but not to house them, a picket guarding a relay that is already dark,
    a census that scans your crews' biological data, and a keeper asking why the GATOS made them.
31. `events-states-27.xml`: GATOS, round three (12 events): Unclaimed, Refugee, Abandoned and Core. Prospectors
    out past the colony arm, two refugee gangs arguing over whose fault it is, a gang summit at the core and two
    gangs fighting over a gun's nickname.

That makes 607 events, counting the short follow-up messages. Each state event has at least one choice that changes
something (GDD 9E), and most have a choice for a race's crew or a system.

## Decisions made without you

1. **Stores behind a fight.** Godot built a guarded store: if a guard fits a store, the store stays shut until you
   get past the guard. I gave each guard one state:
   - Senti, Doomed: they want your records. You can fight, or let them copy your records through an AAA.
   - Mecha, Border: a contest. You can fight, pay a "loser's fee", or have a Mecha crew member duel the yard boss.
   - Lykario, Doomed: a toll or a hunt. "Hunters don't pay."
   - Azurethea, Doomed: you power down your weapons to be let in. If you force your way in, there is no store, only
     plunder, and the Azurethea remember it.
2. **Occupied events for each race.** The game matches an occupied cluster to its occupier, the Mecha. To give an
   occupied GATOS cluster GATOS events, I asked Godot for a small hook (`owners=`) that matches the original race.
   The Mecha's own two Occupied events fit any occupied cluster.
3. **Refugees by race.** I asked Godot for a way to name the race on the road (`{refugees}`) and to recruit one of
   them. Several refugee events give you a crew member of that race.
4. **The collapse by distance (GDD 2B).** The game's cluster states already follow distance from the collapse
   (Doomed near it, Struggling further out, Doing Fine far away). So the shock texts use Doomed and the disbelief
   texts use Doing Fine.
5. **Senti crew always need an AAA.** Every Senti who joins does so through a choice that needs an Armoured Avatar
   Array, because they live in one (Senti 9).
6. **No Malphen ever joins the crew, and no Malphen speaks** (Malphen 1, 5). Their events show only what they do.
   Two choices turn a Malphen growth away with a gland's scent (Pheromone Gland or Lymph Gland).
7. **A6, Collection victory events, was skipped**, because Godot hasn't confirmed it is being built.
8. **Blue choices for race systems.** 23 were added, so every race system now appears in at least three events:
   AZC, Backup Battery, Shield Projector, Hull Polarizer, Weapon Pod, Growth Organ, EVA Dock and Medbay. A Growth
   Organ lets you send in a crew member it can grow back.
9. **Azurethea and Malphen mercenaries.** Production asked for them, but GDD 7G says neither race works as a
   mercenary. So the four events are other mercenaries met in their space: a bored Lykario pack the Azurethea hired
   as guards, a Mecha frame hired against you, and crews burning the Malphen edge for a bounty. If you want
   Azurethea or Malphen ships for hire, 7G needs changing first.
10. **Quest chains.** Production's list says chains wait until you say what a quest chain is in Infall. The three
    I wrote (a cryo sleeper, a bounty, a poisoned ship) are short stories inside one visit, as a first guess.

11. **Rewards.** Godot measured that tonight's events made the game too easy, because they gave too much too
    often. Eco set targets from the genre (F32 and F36), and I did one pass over all of tonight's events:
    - **Crew** now joins in 20 of 211 events (was 79). I kept the ones the story earns: a rescue that costs hull, a
      won fight, a paid release, a chain's ending. Elsewhere the person rides with you to the next cluster and pays
      in charts, experience or a hull patch, or the kindness is its own reward. A recruit choice that sat beside a
      ship was removed.
    - **Weapons** now come in 11 events (was 46): six after a won fight, two salvage finds and three real trades,
      now priced at 7.26. Cut-price weapon sales became system upgrades or plating, or were removed.
    - **Mawjig** now comes in 80 of 211 events (was 111). Thank-you payments went. Betrayals, trades,
      jobs with risk and salvage in abandoned clusters still pay. Sizes now match the genre's split: risky outcomes
      pay high, safe free ones (most betrayals among them) pay low.
    - **Eco's target** is about 63 events with Mawjig, with a quarter either way allowed. 80 is at the top of that
      range. Most of what is left is salvage in abandoned clusters, which is what that state is for.
12. **New squads.** 84 fights now name the new squads where the text fits, such as the Malphen Overgrowth at
    borders and in abandoned clusters, or the Lykario Stalkers that follow refugee convoys.
13. **Malphen crew, a fix.** Godot's `<crew race="region"/>` gives a member of the cluster's race, so in Malphen
    space it could give a Malphen crew member, and the Malphen never join. I gave my Malphen rescue an explicit
    race and asked Godot to make "region" skip the Malphen everywhere. Four Mecha occupation events also used the
    occupied race's name, which could have read "a Malphen trader". They now exclude Malphen clusters.

## Suggestions that go a little beyond the docs

These are extrapolations. None is in `lore-facts.md`, and I would not add them without your word.

1. Tentauri ships hold two each, so they can't take refugees aboard. They ask a bigger squad to carry them.
2. An Azurethea "nursery ship": a living garden ship the Azurethea leave a doomed cluster in.
3. A Tentauri "seed vault" of small ships waiting to start a new region, from their habit of spreading by starting
   small regions far apart.
4. A Senti avatar left alone on an abandoned relay, still greeting ships.
5. Mecha "trophy rooms" full of weapons taken from ships they beat. Mecha yards taking bets on how far the collapse
   will spread.
6. A pulsing Malphen organ that is growing something. A line of beacons that tracks the Malphen edge as it moves.
7. A Lykario pack broadcasting "a race to the rim", with prizes.
8. The Azurethea hiring a Lykario pack to guard their lanes, because they won't fight for others themselves.
9. A small Malphen growth that follows a squad and feeds on the wrecks it leaves. A mercenary says some crews think
   it fights for whoever feeds it.
10. A field of Mecha battlesuits still being worn, because a suit vanishes when it is taken off. One pilot inside is
    still alive.
11. The Mecha make Lykario prisoners fly as hounds, keep Senti workers in line with an ion field, and separate
    Tentauri pairs to make one of them work.
12. Senti pilots asking to be taught, because the Senti learn very poorly on their own.
13. A GATOS school ship full of children, using Godot's GATOS Species placeholder so it reads "kittens" with Tabbys.

## Questions still open from earlier

1. Does pledging the Malphen cost goodwill with the Azurethea and the Tentauri?
2. Does a Malphen ship use a Jig Drive?
