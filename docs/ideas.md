# Infall: Ideas

Ideas that are not yet in the game design document. Nothing here is decided. An idea moves into `gdd.html`
once it has been discussed.

## Victory paths (2026-10-21)

Multiple ways to escape, like the win conditions in Sid Meier's Civilization. Not every path needs the whole colony
ship (GDD 1D) to escape.

| Path | Idea |
|---|---|
| Tech | Requires multiple best-possible systems from multiple races to shield, reinforce, power and then drive the ship so it can make the jump. Victory as long as one ship makes the jump carrying at least one male and one female crew member of your core race, or some kind of Mass Genetic Storage bank. This is what sets it apart from Collection. Components, one from each core race: GATOS power core, Azurethea engine (most agile), Mecha ship reinforcements, Tentauri shield, Senti-GPH information archive, Lykario autopilot, Malphen clone bay. Requirement idea: one from each pair: power core or clone bay (without the power, you store your genetic data in the clone bay for the periods when the ship loses power); engine or autopilot; shield or reinforcements; archive or genetic diversity (maybe 3 males and 3 females of your core race). Each component must be that race's own version (e.g. the clone bay must be a Malphen clone bay; the power core must be a Terran AZC); any single one of that version counts. Near-Terran races, such as the Senti-GPH, may have slightly worse cores. |
| Alliance | Get enough races to cooperate to build a colony ark that multiple colony ships can migrate their people onto, for the multi-generational voyage to another galaxy through hyperspace. |
| Exploration | Assemble the mysterious pieces of an ancient artifact known as the Orb of Chullack, which opens a giant space gate sending the ship to another dimension where the collapse never happened. |
| Collection | Amass enough wealth and upgrades to prepare the colony ship to slingshot around the collapse, which distorts space and time and flings it to another galaxy. |
| ??? (secret) | Fly into the collapse. Ships take significant damage or are destroyed. Once 3 beacons deep, escape becomes impossible, but they can meet a mysterious hostile alien race that seems to live in the collapse. About 8 or more jumps deep, they may find out this race is the cause of the collapse and destroy its command ship. Where the race comes from is probably never explained. The colony ship is not taken into the collapse. |

**Proposed (heromedel, 2026-11-14), Tech victory:** the pieces are goals, not destinations. Each is that race's own
version of a real system, so it can come from any of that race's ships (bought, salvaged, demanded in a surrender,
stolen), its stores or its events; with luck all seven could be bought along the way. The goal starts late in a run,
when an event finds that this might be a way out but the squad has to find the tech itself, possibly leaving The
Colony Ship behind. The squad can then check what it is missing and get pointers to regions that might have it. Not
fixed places on the map, since the collapse keeps moving. Text: `docs/godot/tech-victory.xml`.

### Alliance victory, first plan (2026-11-14)

**Proposed (heromedel, 2026-11-14):** get enough races to agree to build a Colony Ship convoy, escorting each other on
a long caravan journey through hyperspace. The squad still gets to the rim, though the final battle could be
different: maybe a battle against the races who refused and were not included, or, if somehow all were, a rogue
Malphen ship. Races are convinced through stations and events, especially as their home worlds are lost, and
especially through blue text events. His example: a Senti crew member on a ship with a databank (the Armoured Avatar
Array) could have a blue response to a certain group of events: "We have our data backed up. Give us yours, prepare a
data ship of your own to follow our colony ship, and we can escort many races through hyperspace and still have
their data if they die along the way." Which events can start an alliance, how and when, needs thought, then a check
by Infall: Lori.

**Ai-Generated-Proposal (2026-11-14), Infall: Godot Version**, a first plan to correct; none of it is agreed:

1. **A pledge per race.** A race joins the convoy once, by an alliance event in its own space. The squad's own race
   is pledged from the start: The Colony Ship is the convoy's first ship.
2. **The collapse does half the persuading.** How a race answers depends on the state of the cluster it is asked in.
   Doing Fine: it refuses, or names a high price. Struggling: a favour or a fair price. Doomed or Refugee: it
   agrees for passage. So the squad looks for each race where it is losing its space.
3. **Each race asks in its own way.** GATOS: a contract. Azurethea: their refugees carried or protected. Mecha: a
   deal that profits them. Tentauri: a joint operation flown beside them. Senti: records traded for records.
   Lykario: a fair hunt, won. Malphen: no words, only matter given to it.
4. **Blue text from the races already aboard (heromedel's example).** A crew member of a race, with the system
   that race is known for on the same ship, opens a blue choice in the other races' alliance events. Senti with an
   Armoured Avatar Array: "we will keep your people's records". Tentauri with a Supershield: "we will fly beside
   you". Mecha: "here is what you gain". Azurethea with a Medbay: they tend the other race's wounded. Lykario: they
   vouch for the hunt. GATOS: a hired escort. Each ally makes the next one easier to win.
5. **When.** The Colony Ship proposes the convoy once the collapse is known and the squad has met a second race;
   pledges can be won from then on, so this victory is worked at through most of a run.
6. **Enough.** Four races of the seven, the squad's own among them.
7. **At the rim.** Each pledged race sends a ship that fights beside the squad. The enemy is a squad of the races
   that refused or were never asked. With all seven pledged, it is a rogue Malphen ship (heromedel).
8. **A broken pledge.** A pledge is lost if the squad destroys that race's ships after it was given.

**Infall: Lori's check (2026-11-14), against the lore and the race profiles, by point:**

1. A race must also be winnable outside its own space, since its space may be swallowed: at its refugee convoys,
   its stations and its ships elsewhere, and at its stores as well as in events.
2. Not every race is easiest when doomed. The GATOS run the other way: doing well or struggling they come
   together easily, doomed they turn on outsiders and refuse. Doomed Senti pledge data only. The Lykario pledge to
   hunt for the convoy, not to ride in it; doomed is still their easiest state. The Mecha never join for passage
   alone. The Azurethea and Tentauri fit the point as written.
3. The GATOS doing fine or struggling ask "show us who else has joined". No race takes the Malphen in: a Malphen
   pledge is best read as letting the convoy pass, or following at a distance. Open for heromedel: whether
   pledging the Malphen should cost the Azurethea or Tentauri some goodwill.
4. The Azurethea offer is breathable air for the other race's refugees, not a Medbay. The GATOS pair with the AZC,
   the Lykario with Cloaking or the Crew Teleporter, the Mecha with the Cybernetic Servicing Core or the EVB Dock.
   A blue choice should come only from a race on decent terms with the one being asked: a Lykario vouching to the
   Azurethea should not help.
8. Only for attacking that race's own ships first: not for defending against its pirates, raiders or mercenaries.

**Proposed (heromedel, 2026-11-14, later the same day), changes to the Alliance victory:**

- The Alliance victory was meant to be all seven races. Each contributes something that lets the convoy survive the
  insanely long, multi-generational voyage between galaxies, since they would not be jumping there. It is the
  peaceful victory, more or less.
- Each race should be a little different, and some refuse under certain circumstances.
- Every "with X aboard" option should come with a challenge or a second condition, or be reconsidered.
- **Mecha:** they have to be struggling or doomed, and see a profit in it.
- **Senti:** when doomed they are trying to kill the squad for its data. There can still be a store, but with a fight
  to get to it, and several fights if it is a cluster or more deep in their territory. The squad can ask, but it
  must buy or have the Senti databank (the Armoured Avatar Array) and agree to let them record all of its data,
  biological data included.
- **Malphen:** a system is mandatory to communicate with them at all, crudely, through pheromones, scent or organic
  reactions: one Azurethea system (the Pheromone Gland) or one Malphen system (the Lymph Gland, GDD 8S), bought at a
  Malphen or Azurethea store or on a ship the squad got somehow. Then the squad sends them resources or negotiates.
- Asking at stores makes it semi-predictable, which may be better than not finding a way to do it.
- **The last fight:** with every race in the convoy, a rogue Malphen squad opposes everyone. Maybe it does not even
  know what it is doing: it sees a line of colony ships passing and wants to eat or infect them, out of instinct. A
  Malphen Cancer Growth, or Cancer squad. **Ai-Generated-Proposal:** the name Malphen Metastasis.

### A setting for every victory (2026-11-14)

**Proposed (heromedel, 2026-11-14):** every victory should have a setting for whether it is allowed. The fallback
victory shows as the Vector Drive victory by default and can be toggled to the old Last Fleet victory.

Built in the Godot version: `docs/godot-version-decisions.md`, GV 2F to 2H.

### Vector Drive victory (2026-11-14)

**Proposed (heromedel, 2026-11-14):** this replaces the plain victory (reach the rim and beat the Last Fleet).

- The Mecha have collected, or are collecting, the tech a single ship needs to jump to another galaxy: a special
  **Mawjig Vector Drive**, which folds space.
- If the squad can track that ship down and kill its crew, or defeat the ship and hope it did not destroy the drive,
  it can take the drive and rig it to one of its own ships to jump to another galaxy.
- **Catch 1:** if the ship's engine, the Vector Drive, is damaged when the ship is destroyed, the drive is destroyed
  and can't be recovered. If it was repaired before the ship was destroyed, it can be recovered (and may still need
  repair after it is installed).
- **Catch 2:** at a refit yard it could be fitted to The Colony Ship for a large amount of Mawjig, like buying a
  very expensive system, so that The Colony Ship can make the jump, with the scouts docking and going aboard.
- It pits the Mecha as if they were the original enemies, though they are not evil, and the Terrans as the
  aggressor. The goal of finding their ship can be mentioned early in a run, and again when the "how do we get out,
  maybe with the right techs" event comes.
- If the squad ends up fighting the Vector Drive ship several times, the ship recovers only some of its hull, not
  all of it, and ships its squad lost are not always replaced with identical ones. Some variation in final fights
  would be good.

Built in the Godot version: `docs/godot-version-decisions.md`, GV 2H, which lists what was filled in to build it.

### Collection victory by refitting The Colony Ship (2026-11-14)

**Proposed (heromedel, 2026-11-14):** a possible route for the Collection victory, which should really be named the
colony ship victory: refitting systems to The Colony Ship. A rough idea: the same systems as the Tech victory, but a
refit to The Colony Ship costs the full system price and it needs about two of each. That is about eight times more
expensive, and it weakens the squad. If events that affect The Colony Ship are ever added, knowing what systems it
has can affect them. Colony ship upgrades have otherwise not been planned or discussed.

### ??? victory, alternate version (2026-10-21)

Getting powerful enough to survive inside the collapse requires getting nearly to the rim, then becoming powerful
enough to enter the collapse and travel back to the core.

Problem: what are you jumping between if all the star systems have collapsed? Options (can be combined, e.g.
remnants near the edge, alien structures deeper in):

1. **Frozen remnants:** near a black hole time slows dramatically, so things falling in appear frozen at the
   moment they fell. Swallowed star systems remain as distorted, frozen echoes: wrecks, stalled fleets,
   half-crushed planets.
2. **The aliens' own structures:** the hostile race lives in the collapse, so its stations, gates and waypoints
   are the nodes. Following its infrastructure leads to its command ship.
3. **Pockets of stable space:** bubbles or eddies where space hasn't fully collapsed yet.

Run length: rim and back would be very long. If space inside the collapse is compressed, each jump covers a huge
distance, so the way back is short, but every jump does damage (attrition).

### Default final enemy (2026-10-21)

The stage 7 rival who wants your escape route could by default be a band of doomed, criminal Terrans (GATOS).

## Clusters

### Cluster populations and population movement (2026-10-27)

- **Proposed (2026-10-27):** each cluster has a racial population, measured in **Gatillions**.
- **Proposed (2026-10-27):** 1,000 Gatillion is 1 **Gatzillion**.
- **Proposed (2026-10-27):** different races have different thresholds for mobility. For example, the Lykario are
  highly likely to start migrating when within one band of the collapse, and the Tentauri are likely to start a
  minor migration, and to send out additional scouts, even as far as two bands from the collapse.
- **Proposed (2026-10-27):** wars, refugee situations and similar events can also push populations.
- **Proposed (2026-10-27):** a large established population struggles to get even a low percentage, such as up to
  10%, to become migratory. Once a population has become mobile, it is much easier for it to move again.

**Example (an illustration of the idea, not a rule):**

1. A Gatos border cluster with 100 Gatillion people is threatened by the collapse. In response, 10 Gatillion of them
   migrate away, into an Azurethea cluster of 50 Gatillion Azurethea.
2. The Azurethea are friendly and welcome them in, but things become tense: 10 Gatillion against 50 is quite a lot
   of pressure. The collapse moves closer, and the doomed and potentially starving Gatos turn to crime. That raises
   the likelihood of meeting Gatos pirates or criminals, and of events with the Azurethea struggling, or trying to
   chase down or arrest Gatos ships.
3. As the collapse approaches, between 1 and all 10 Gatillion Gatos flee to still further clusters, now with
   around 5 Gatillion Azurethea, more or less, also fleeing.
4. If that is a border cluster to some Tentauri, then suddenly something like 8 Gatillion Gatos and 6 Gatillion
   Azurethea push in on the Tentauri. The Tentauri tend to have lower populations (a border cluster might only have
   30 Gatillion), so they can't support this many refugees. (More likely the Tentauri are already abandoning the
   cluster, and have been for some time.)
5. The refugees might instead go deeper into Azurethea territory, maybe eventually to a core cluster. The 8 to 10
   Gatillion Gatos would then meet a larger Azurethea population, maybe 250 Gatillion plus the arriving Azurethea
   migrants. That cluster has a much better chance of supporting the refugees and actually reducing crime and
   incidents.
6. But it is now getting close to the collapse, and the Azurethea react to being doomed. They are far less likely to
   tolerate criminals and far more likely to fight back against enemies like the Mecha.
7. They might not let 10 Gatillion Gatos who have been committing crimes all the way to their deep clusters. Not
   letting them in means the Gatos die, and might lead to war at those clusters. And if the Azurethea are busy
   evacuating themselves, they might not be able to stop them.

- **Proposed (2026-10-27):** this has only three effects: numerical population movements with semi-random
  outcomes; state changes on the cluster (see GDD 2L and 2R); and changing the event pools based on race,
  population, situation and so on.
- **Proposed (2026-10-27):** with the right sensors, a player may be able to see the population of nearby clusters
  before jumping to them (see GDD 2E for sensor range).

Built in the Godot version (2026-11-14): `docs/godot-version-decisions.md`, GV 2J, with the numbers in
`infall-godot/content/situations/situations.xml`.

## Resources

### Material and Energy (2026-10-21) — superseded by Mawjig (GDD 8C)

Instead of FTL's scrap, missiles and drone parts, two resources: **Material** and **Energy**. Basic systems
consume little to no energy beyond whatever energy they gain; powerful energy weapons consume energy; missiles
consume material. (Keeping scrap is also acceptable.)

## Races

When races are discussed, separate two layers:

- **Crew traits:** what one crew member can do, as in FTL (Mantis fight well, Engi repair fast).
- **Faction behaviour:** how that race's ships and factions act in events and encounters.

### Crew sex (2026-10-21)

The Tech victory (one male and one female crew member of your core race) would make crew sex a real gameplay
attribute, which FTL mostly lacks.

### Crew abilities taken from FTL ship mechanics (2026-10-21)

Abilities that exist in FTL as ship or system mechanics, but that no race has:

| Ability | Notes |
|---|---|
| Self-teleport | Crew could hop between ships in their own squad mid-fight to repair, reinforce or flee. Needs a cooldown and probably a range limit. |
| Fire at a ship without a weapon system | A weak attack that still works when weapons are down. Could require standing in a specific room (airlock, hull-facing room). |
| Leave the ship like a drone | Repair hull or wall breaches from outside, or cross to a squad-mate's ship. Limited by air or time outside; vulnerable to anti-drone fire. |
| Produce oxygen | The mirror of FTL's Lanius, who drain oxygen. Less reliance on the oxygen system; stacks with more crew. |
| Run two systems at once | E.g. an octopus or squid-like race reaching systems in one room (see GDD 5B) or adjacent rooms. Fewer crew doing more; suits a low-population race. |

### Nina's race ideas (from the Google Doc)

Both describe faction behaviour more than crew traits, so they would need adapting to fit an FTL-style game.

1. **Solo race (unnamed):** 1–2 ships, minimal crew. They like to work alone and are hard to trade with or
   talk to. Fast workers. "Fast workers" could become a crew trait (faster repairs or system operation).
2. **Ant-like race:** lots of ships; they coordinate and work well with others; their tech needs multiple
   people. "Tech needs multiple people" could become a crew trait (a bonus when several share a room, or
   systems that need two or more of them to operate).

### Crew skills (2026-10-21)

Better normalize skill gain requirements and increments than FTL does (in FTL, the experience needed and the
bonus per level vary between skills).

Decided in GDD 7H (2026-10-23).

### HalfMechs description setting (2026-10-23)

**Unlikely (2026-10-23):** a setting for how the Mecha (HalfMechs) are described outside their suits:
`HalfMechs: Enhanced Underdeveloped but Attractive Adult Bodies > Disgusting little Snot Nosed Twerps`.

### GATOS colours and emblems by region and role (2026-10-23)

- **Proposed (2026-10-23):** GATOS regions have slightly different colour schemes and emblems. This fits there
  being no standard GATOS emblem (race profiles, Terrans 1).
- **Proposed (2026-10-23):** the Outrider's blue-and-white chevron roundel is used by some doing-well GATOS
  vessels: perhaps light vessels, scouts, ships not at war, or forward vessels.

### Power cores and Wait (2026-10-23)

- **Proposed (2026-10-23):** lore: every ship somehow produces enough power to gain some on Wait (GDD 6B), and after
  five Waits it has at least 1.21 Jigawatts (enough for one jump).
- **Proposed (2026-10-23):** idea, maybe: different power cores and levels provide it faster. Risky for game balance;
  it can only be gained on Wait, and never more than about 1.25 Jigawatts per Wait.

### Mecha mech upgrades away from a Cybernetic Servicing Core (2026-10-23)

- **Proposed (2026-10-23):** some stations or stores could upgrade a Mecha's mech for squads that have no Cybernetic
  Servicing Core, so Mecha crew stay useful in other races' squads.
- **Ai-Generated-Proposal (2026-10-23):** a small markup there, e.g. × 1.5 (0.37 for level 1 and 0.56 for level 2,
  per skill, against the Core's 0.25 and 0.37; `economy-findings.md` F5), so owning the Core still pays off.

## Ships

### Ship interior art (2026-10-23)

- **Proposed (2026-10-23):** Terran power conduits, when not broken, either vanish when the ship isn't selected, or
  are drawn as metal conduits that blend into the floor unless broken. Mocked up in the Outrider's floor layout
  test 4 (`docs/art/terran/outrider/floor-layout-tests/test-4/`): glowing when selected, metal when not.
  - **Proposed (2026-10-23):** the glowing green power flow appears when the player selects the power core itself.
- **Proposed (2026-10-23):** the system symbols are fine for now, but final art may make systems look more like
  computers, terminals or small machines (like the power core). A system is two things: a nice blended graphic,
  and a small symbol on that graphic in one of the ship's colours. Tried in floor layout test 4 as a pale wall desk
  with the symbol on its screen in the ship's blue.
  - **Proposed (2026-10-23):** the symbol's colour shows whose system it is and its state: a powered player system
    is green, a powered pirate (enemy) system is orange, and a damaged system on either side is a distinct red. This
    replaces the ship-colour symbol above. It sits beside GDD 14B (power systems coloured like FTL's, Proposed), which
    would need to fit with it. Mocked up in `docs/art/mockups/system-symbol-colours/`; heromedel: it works, because
    orange makes enemy ships read as a caution or enemy colour.
    - **Decided (2026-10-25):** the green is **power green, `#66FF66`** (`docs/art/palette.md`): every powered system,
      powered power bar, and the symbol on an intact player system uses it.
    - **Decided (2026-10-25):** enemy ships show their own race's power colour: Mecha power purple (`#AA28EB`) on
      Mecha ships, pirate power orange on pirate ships, for symbols, conduits and the core glow.
    - **Decided (2026-10-25):** pirate power orange, `#FF8500` (`docs/art/palette.md`), made to look as vivid as power
      green, is the orange for a powered pirate system.
- **Proposed (2026-10-23):** each race can have its own system look instead of computer monitors, as long as every
  system carries the standard system symbol, legible at ship view without distracting from the art. The form can
  differ per system. Tentauri (heromedel's sketch): small organic forms rising from a soft pad, with the symbol lit in
  a bulb. First used on the Tentauri scout (`docs/art/tentauri/scout/`), one base per system, shaped by what it does:
  a grasp for Sensors, a hood for Piloting, a carapace on a stand for Shields, a trigger grip for Weapons, pipes for
  Engines, an iris for Doors, air sacs for Life Support, a bud for Medbay and a halo for the Supershield Generator.
  - **Proposed (2026-10-25):** when a Tentauri uses a Tentauri system, it plays a grasping animation instead of
    typing.

### EVA Dock and EVA suits (2026-10-21)

In real life a spacewalk is an EVA (extravehicular activity). Working names: **EVA Dock** for the system,
**EVA suit** for the suit.

Crew suit up at the EVA Dock and leave the ship: a slower, riskier alternative to the teleporter, for boarding
enemies or reaching squad-mates.

- **System levels:** only add suit time/oxygen. More time means reaching farther ships.
- **Distance matters:** crossing time depends on the gap between ships, so formation depth and spacing
  (GDD 3H) become tactical.
- **Risk in transit:** crew outside can be hit by defence drones or anti-personnel fire.
  - **heromedel, 2026-11-13:** only by accident, or maybe by an EVB battlesuit; ships do not target them.
- **heromedel, 2026-11-13:** an EVA Dock lets a crew member go from ship to ship without any special drone-type
  abilities or weapons: to join another ship, help with its repairs, fight its boarders, or board it. An EVB Dock
  is an EVA Dock with battlesuits. No ship has an EVA Dock yet.
- **Out of air:** to decide. Leaning toward damage over time until they reach a ship, like FTL suffocation,
  rather than instant death.
- A race that survives outside without a suit would be a stronger version of the same mechanic.
- Variant: the **EVB Dock** (Extra Vehicular Battle Dock, from the Mecha): battle EVA suits that need a
  battlesuit type, like a drone bay needs a drone type, and likely cost material to launch. Any race can use one
  if acquired.
  - **EVB cost (2026-10-22):** a suit has an oxygen timer. The timer and the suit's weapon type set the maximum
    shots per sortie (travel there, shots, travel back), and the Mawjig cost per suit follows from that, e.g. a
    laser suit with 10 shots ≈ 10 × 0.02 = 0.21. Farther targets leave fewer shots; a higher dock level means more
    oxygen, so more shots and a pricier launch. Possibly paid up front per launch, like loading a magazine.

### XML injection in loadouts (2026-10-26)

- **Proposed (2026-10-26, heromedel):** a tag or option letting a loadout XML inject raw XML into its ship, beyond
  Patch and Replace (GDD 5J). Held back for now: it is mainly a modding feature and needs its own rules; Patch and
  Replace cover every ship designed so far. Revisit when modding comes up.

### Stations as enemies (2026-10-23)

**Open (2026-10-23):** stations that can fight like a ship, e.g. the doomed Senti relay station in
`events-sample.md` that attacks when refused. It depends on whether stations are made at all. Without them, a Senti
ship guarding the station does the fighting.

## Weapons

### Multi-room targeting lasers (2026-10-21)

Multi-shot lasers (like FTL's dual laser) that can aim each shot at a different room, unlike FTL, where every
shot from one weapon goes to the same target room.

- Possibly targeting rooms on different ships in the enemy squad too, to decide.
- Could be an optional setting: `Multi Target Lasers: On > Off` (default first), so players can keep FTL's behaviour.

### Weapons that hurt the whole room (2026-10-31)

- **Proposed (2026-10-31):** shots hit a single tile: the tile and the system there take the hit, not the whole room.
  Some weapons, such as missiles or a specific variety, maybe the ones that cause fire, could hurt crew in the whole
  room instead.

### Area weapons: Blast (2026-10-31)

- **Proposed (heromedel, 2026-10-31):** a weapon special that hits an area if it hits: a 2×2 block of tiles, like
  one of the genre's rooms, for missiles, bombs and lasers but not beams. It would cost more per shot; how much
  still needs consideration and discussion.
  - **Ai-Generated-Proposal (2026-10-31):** call it Blast, since Burst is the genre's word for flak. The hull takes
    the damage once and only the tile effects spread, so it would be worth well under 4× a plain shot (Eco to
    price); fire and breach roll once and land on one of the four tiles; a block across a wall hits both rooms.

### Point-defense laser (2026-10-21)

**Unlikely (2026-10-23):** an actual defence laser system that shoots down incoming missiles, like a defence drone
but without needing to be a drone. The Tentauri Defense Laser (`ship-suggestions.md`) does this as a weapon
instead.

### Weapon direction (2026-10-22)

FTL's weapons have no real problems; the plan is to scrap drones, customize per race, theme weapons around each
race, and expand rather than replace. Crystal weapons need to change. Weapon costs use Mawjig (GDD 8C), which
replaced Material and Energy. Don't keep FTL's names; some weapons could have biological names.

New weapon ideas:

- **Multi-target lasers** (above).
- **Rapid single-room beam:** hits a single room multiple times with a slight delay; similar to a laser but
  without pausing between hits.
- **Ship-to-ship sweeping beam:** sweeps from one enemy ship to another.
- **Frequency-shifting lasers:** alternate their frequency for a percentage chance to bypass a shield, at the cost
  of charging slower or taking more power.

## Battle screen

### Split battle view (2026-10-31)

- **Unlikely (2026-10-31):** a setting `Battle View: One Field > Split`. Split would show the enemy squad in its own
  framed window at the side of the screen, the genre's way, instead of both squads on one battlefield with the
  barrier between them. It works against space feeling vast, so it would only ever be an option.

### Step saved: distance from the barrier by the largest ship (heromedel, 2026-10-26)

Instead of a fixed gap between each squad's front line and the barrier, reserve the space the largest ship in the
genre's size range needs (the biggest hull, with a slight margin) and anchor every ship at the same point on the
far side of that space. A ship that big just fits; a small ship anchored at the same point has much more room to
the barrier. Not done yet: saved as a battle screen step to do after the current GUI passes.

### Battle formations chosen before a battle (heromedel, 2026-10-28)

Before a battle begins the player could choose the squad's formation: attack, spear, block, wing, curve and so on,
from the formation files of GDD 3S. Some surprise battles could flip the player's formation.

### A larger battle area (heromedel, 2026-10-28)

Advanced: a larger battle area that allows flank and pincer attacks.

## Mercenaries

### Mercenaries escorting The Colony Ship (2026-10-31)

- **Proposed (heromedel, 2026-10-31):** instead of, or as well as, mercenaries joining the squad (GV 7C), the squad
  could hire mercenaries to follow behind and protect The Colony Ship and the scout ships. That would unlock new
  blue choices or new events.
