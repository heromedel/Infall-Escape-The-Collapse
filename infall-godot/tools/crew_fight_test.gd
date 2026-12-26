extends Node
## Checks the rules of a crew fight (GV 7G) on the Outrider's bridge, with no captain giving orders.
## Run: godot --headless --path . tools/crew_fight_test.tscn

var failed := 0
var encounter := Encounter.new()
var player: Ship
var enemy: Ship


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	player = Ship.from_design(Library.ship("outrider"), 0, rng)
	enemy = Ship.from_design(Library.ship("pirate-hijacker.cutpurse"), 1, rng)
	encounter.wallet = RunState.new()
	encounter.setup([player], [enemy], 3)
	var bridge := 0
	var pilot: CrewMember = player.crew[0]
	var walker: CrewMember = player.crew.back()
	var boarder: CrewMember = enemy.crew[0]

	encounter._land(boarder, player, bridge)
	check("a boarder lands on a tile with none of ours on it", player.standing_on(boarder.cell, 0) == null)
	run(Encounter.TELEPORT_TICKS + 100)
	check("a fighter with nobody on their tile shoots", boarder.melee_with == null and pilot.melee_with == null and boarder.aim_at != null)
	check("shots hurt both sides", boarder.health < boarder.max_health and pilot.health + player.crew[1].health < pilot.max_health + player.crew[1].max_health)
	var before := pilot.health + player.crew[1].health
	run(200)
	var lost := before - (pilot.health + player.crew[1].health)
	var each := CrewBrain.HIT_DAMAGE * boarder.race.melee
	check("one shooter lands a hit a second (%.1f health in 10 s, a hit is %.1f)" % [lost, each], absf(lost - 10.0 * each) <= each + 0.01)

	boarder.health = boarder.max_health * 50.0     # so the fight outlasts the checks
	for member in player.crew:
		member.health = member.max_health * 50.0
	CrewBrain.order_to_room(walker, bridge)
	check("whoever walks in heads for a foe's tile", walker.destination == boarder.cell)
	run(200)
	check("the two on a tile punch each other", walker.cell == boarder.cell and walker.melee_with == boarder and boarder.melee_with == walker)

	var spare := free_tile(bridge)
	CrewBrain.walk_to(walker, spare, true)
	run(120)
	check("the enemy follows a player's crew member moved to another tile", walker.cell == spare and boarder.cell == spare and boarder.melee_with == walker)

	var elsewhere := free_tile(bridge)
	CrewBrain.walk_to(boarder, elsewhere)
	run(120)
	check("a player's crew member does not follow, and shoots", walker.cell == spare and boarder.cell == elsewhere and walker.melee_with == null)

	CrewBrain.order_to_room(walker, bridge, true)
	run(120)
	check("sent back into the room, they pair again", walker.cell == boarder.cell)
	CrewBrain.order_to_room(walker, player.rooms.size() - 1, true)
	run(200)
	check("the enemy does not follow out of the room", player.room_at(boarder.cell) == bridge and player.room_at(walker.cell) != bridge)

	# Two boarders on the bridge, shooting it out with the two at their stations
	var second: CrewMember = enemy.crew[1]
	second.health = second.max_health * 50.0
	CrewBrain.order_to_room(boarder, bridge)
	encounter._land(second, player, bridge)
	run(Encounter.TELEPORT_TICKS + 200)
	var gunner: CrewMember = player.crew[1]
	var held := [pilot.aim_at, gunner.aim_at, boarder.aim_at, second.aim_at]
	var changes := 0
	for tick in 300:
		run(1)
		if [pilot.aim_at, gunner.aim_at, boarder.aim_at, second.aim_at] != held:
			changes += 1
			held = [pilot.aim_at, gunner.aim_at, boarder.aim_at, second.aim_at]
	check("a shooter stays on one foe (%d changes of target in 15 s)" % changes, changes == 0 and pilot.aim_at != null)
	pilot.aim_at = boarder
	boarder.aim_at = gunner
	CrewBrain._hit(second, pilot, encounter)
	check("hit by another foe while their own is busy elsewhere, they turn on the one who hit them", pilot.aim_at == second)
	pilot.aim_at = boarder
	boarder.aim_at = pilot
	CrewBrain._hit(second, pilot, encounter)
	check("hit by another foe while their own is shooting at them, they stay on their own", pilot.aim_at == boarder)

	# A whole crew aboard an enemy ship that blows up under them: their own ship is gone with them (GDD 1F)
	for squad_size in [2, 1]:
		var rng2 := RandomNumberGenerator.new()
		rng2.seed = 5
		var ours: Array = []
		for index in squad_size:
			ours.append(Ship.from_design(Library.ship("outrider"), 0, rng2))
		var theirs := Ship.from_design(Library.ship("pirate-hijacker.cutpurse"), 1, rng2)
		var fight := Encounter.new()
		fight.wallet = RunState.new()
		fight.setup(ours, [theirs], 5)
		var away: Ship = ours.back()
		for member in away.crew:
			fight._land(member, theirs, 0)
		theirs.damage_hull(999)
		fight.step()
		if squad_size == 2:
			check("a ship whose whole crew died aboard an exploding enemy is lost with them", away.crew_dead and fight.outcome == "won")
		else:
			check("and if they were the squad's last crew, the fight is lost", away.crew_dead and fight.outcome == "lost")
	# A battlesuit still out when the last enemy falls docks: its suit_pilot is not left in the suit for good
	var rng3 := RandomNumberGenerator.new()
	rng3.seed = 7
	var carrier := Ship.from_design(Library.ship("light-attack-frame.scout-frame"), 0, rng3)
	var prey := Ship.from_design(Library.ship("pirate-hijacker.cutpurse"), 1, rng3)
	var suit_fight := Encounter.new()
	suit_fight.wallet = RunState.new()
	suit_fight.setup([carrier], [prey], 7)
	var launched := false
	for tick in 400:
		suit_fight.step()
		if not launched and suit_fight.launch_suit(carrier, prey):
			launched = true
			break
	var suit_pilot: CrewMember = null
	for member in carrier.crew:
		if member.in_suit:
			suit_pilot = member
	prey.damage_hull(999)
	suit_fight.step()
	check("a battlesuit out when the last enemy falls docks, and its suit_pilot is out of the suit", launched and suit_pilot != null and suit_fight.outcome == "won" and not suit_pilot.in_suit and suit_pilot.ship == carrier and not carrier.suit_out)
	# An enemy captain whose ship has an EVA Dock sends two of the crew across, and the rest stay to fly the ship
	var rng4 := RandomNumberGenerator.new()
	rng4.seed = 11
	var defender := Ship.from_design(Library.ship("outrider"), 0, rng4)
	var crosser := Ship.from_design(Library.ship("pirate-hijacker.cutpurse"), 1, rng4)
	var eva_def := Library.system("eva-dock")
	var eva_room := -1
	for room in crosser.rooms:
		if eva_room < 0 and ShipOutfitter.install_refusal(crosser, eva_def, room.index) == "":
			eva_room = room.index
	var fitted := eva_room >= 0 and ShipOutfitter.install_system(crosser, eva_def, eva_room) != null
	var teleporter := crosser.system_by("teleporter")
	if teleporter:
		ShipOutfitter.remove_system(crosser, teleporter)
	while crosser.living_crew_count() < 5:
		crosser.add_crew(CrewMember.create(Library.race("terran"), "Extra %d" % crosser.crew.size()))
	var eva_fight := Encounter.new()
	eva_fight.wallet = RunState.new()
	eva_fight.setup([defender], [crosser], 11)
	var aboard := 0
	var most_away := 0
	for tick in 4000:
		eva_fight.step()
		aboard = crosser.crew.filter(func(member): return not member.dead and member.ship == defender).size()
		most_away = maxi(most_away, crosser.crew.filter(func(member): return not member.dead and (member.ship != crosser or member.crossing)).size())
		if aboard >= 2 or eva_fight.outcome != "":
			break
	check("an enemy captain with an EVA Dock sends two crew across (fitted %s, most away %d)" % [fitted, most_away], fitted and most_away == 2)
	# Someone regrowing in a Growth Organ when the run is saved is still regrowing after a Continue
	var grower := Ship.from_design(Library.ship("spawnling.nodule"), 0, RandomNumberGenerator.new())
	var regrown: CrewMember = grower.crew[0]
	grower.take_back_growth(regrown)
	var reloaded := Ship.from_save(grower.to_save(), 0)
	var again: CrewMember = reloaded.crew[0]
	check("a crew member regrowing in a Growth Organ is still regrowing after a save and load", again.regrowing and again.offline and again.rebroadcast_ticks == regrown.rebroadcast_ticks and not again.is_active())
	print("crew fight rules: %s" % ("all hold" if failed == 0 else "%d FAILED" % failed))
	get_tree().quit(failed)


func run(ticks: int) -> void:
	for tick in ticks:
		for member in player.crew_present():
			CrewBrain.tick(member, encounter)


## A bridge tile nobody stands on or is heading for.
func free_tile(room_index: int) -> Vector2i:
	for cell in player.rooms[room_index].cells:
		if not player.cell_is_claimed(cell, 0) and not player.cell_is_claimed(cell, 1):
			return cell
	return Ship.NO_CELL


func check(what: String, holds: bool) -> void:
	print("%s  %s" % ["ok  " if holds else "FAIL", what])
	if not holds:
		failed += 1
