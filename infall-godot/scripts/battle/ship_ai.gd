class_name ShipAI
extends RefCounted
## The captain of one enemy ship. Twice a second it hands out power, aims its weapons, sends its crew where
## they are needed, boards, launches suits, cloaks, and decides when to run or offer surrender (the squad's
## conduct). It only gives orders the player could give; the encounter carries them out. A ship whose file has
## a captain plan (<ai>, CaptainPlan) follows it for what it shoots, where it boards and where it sends suits.

const TROUBLE_ORDER := ["shields", "weapons", "piloting", "oxygen", "engines", "supershield", "medbay", "teleporter", "evb_dock", "doors", "sensors"]
const STATION_ORDER := ["piloting", "weapons", "shields", "engines", "evb_dock", "teleporter", "doors", "sensors", "oxygen", "medbay"]
const ROOM_WEIGHT := {"shields": 4, "weapons": 4, "piloting": 2, "engines": 2, "oxygen": 1, "medbay": 1, "teleporter": 1, "evb_dock": 2, "supershield": 3, "sensors": 1, "doors": 1, "cloaking": 2}

var ship: Ship
var encounter: Encounter
var target: Ship = null
var surrender_rolled: bool = false
var escape_rolled: bool = false
var boarding_party_out: bool = false
var gathering: Array[CrewMember] = []   # crew called to the teleporter to board
var fixed_target: bool = false          # the target is chosen for this captain (a squad focusing its fire)
var preferred_targets: Array = []       # the systems this captain shoots first, in place of its squad's conduct
var outlook: String = "even"            # how the fight is going for this captain's side: winning, even, losing, hopeless, stalled
var pressed: bool = false               # at the rate things are going, its side has under half a minute left
var _weighed: Array = []                # [tick, our hull points, their hull points] over the last while
var _outlook_rolled: bool = false
var _spared_room: int = -1               # a room of the target this captain won't shoot: the one with a drive worth taking
var careless: bool = false              # fires each weapon as it charges, at any room (a playtester who doesn't try)


func _init(controlled: Ship, owner: Encounter) -> void:
	ship = controlled
	encounter = owner


func think() -> void:
	if ship.destroyed or ship.crew_dead:
		return
	_manage_power()
	_weigh()
	if not fixed_target or target == null or target.is_gone():
		_choose_target()
	_aim_weapons()
	_order_crew()
	_order_boarders()
	_use_specials()
	if ship.side == 1:
		_consider_conduct()     # surrender and escape are the enemy squad's conduct


# --- Weighing the fight (heromedel, 2026-11-14) ----------------------------------------------------------------
# A good captain doesn't wait for a hull number. It weighs the damage coming in against the damage going out, both
# as measured over the last while and as the weapons on each side stand now, against the hull each side has left.
# From that it changes what it shoots at, and decides whether to run or offer surrender, beside its ship's own plan.

const WEIGH_WINDOW_TICKS := 400     # the last 20 s


func _weigh() -> void:
	var ours := encounter.hull_points(ship.side)
	var theirs := encounter.hull_points(1 - ship.side)
	_weighed.append([encounter.tick_count, ours, theirs])
	while _weighed.size() > 1 and encounter.tick_count - int(_weighed[0][0]) > WEIGH_WINDOW_TICKS:
		_weighed.pop_front()
	var seconds := maxf(1.0, (encounter.tick_count - int(_weighed[0][0])) / 20.0)
	var taken := maxf(0.0, float(_weighed[0][1]) - ours) / seconds
	var dealt := maxf(0.0, float(_weighed[0][2]) - theirs) / seconds
	# What the weapons could do counts for half, so the quiet before the first volleys doesn't read as a stalemate
	var incoming := maxf(taken, encounter.potential_damage(1 - ship.side) * 0.5)
	var outgoing := maxf(dealt, encounter.potential_damage(ship.side) * 0.5)
	var our_time := ours / maxf(incoming, 0.0001)
	var their_time := theirs / maxf(outgoing, 0.0001)
	pressed = incoming > 0.0001 and our_time < 30.0
	var reading := "even"
	if incoming <= 0.0001 and outgoing <= 0.0001:
		reading = "stalled" if seconds >= 19.0 else "even"
	elif outgoing <= 0.0001:
		reading = "hopeless"
	elif our_time < their_time * 0.6:
		reading = "losing"
	elif their_time < our_time * 0.6:
		reading = "winning"
	_commit(reading)


const READING_HOLDS_TICKS := 100    # a new reading must hold 5 s before the captain acts on it
const COMMIT_TICKS := 300           # and a change of tactics sticks for 15 s, unless the hull is going fast

var _reading: String = "even"
var _reading_since: int = 0
var _committed_at: int = -COMMIT_TICKS


## A captain reads the fight twice a second but doesn't change its mind that often: the reading has to last, and a
## change of tactics is kept for a while. Only a hull going down fast lets it change sooner.
func _commit(reading: String) -> void:
	var now := encounter.tick_count
	if reading != _reading:
		_reading = reading
		_reading_since = now
	if reading == outlook or now - _reading_since < READING_HOLDS_TICKS:
		return
	if now - _committed_at < COMMIT_TICKS and not pressed:
		return
	var tactics_before := _tactics()
	outlook = reading
	_committed_at = now
	if _tactics() != tactics_before:
		# New tactics reach the guns: every weapon is aimed again (its charge is kept)
		for slot in ship.weapons:
			if not slot.is_firing():
				slot.clear_target()


## What the outlook asks of the guns: "shields" when nothing is landing, "weapons" when taking a beating, else the plan.
func _tactics() -> String:
	if outlook in ["hopeless", "stalled"]:
		return "shields"
	return "weapons" if outlook == "losing" else "plan"


# --- Power ----------------------------------------------------------------------------------------------------

func _manage_power() -> void:
	match ship.reactor_type:
		"pool":
			var wanted := ["aaa", "shields", "weapons", "engines", "supershield", "hacking", "mind_control", "cloaking", "teleporter", "evb_dock", "eva_dock"]
			if _air_is_low():
				wanted.insert(1, "oxygen")
			else:
				wanted.append("oxygen")
			if _anyone_hurt():
				wanted.append("medbay")
			for behaviour in wanted:
				var system := ship.system_by(behaviour)
				if system == null:
					continue
				var guard := 0
				while ship.can_add_power(system) and guard < 10:
					ship.add_power(system)
					guard += 1
		"core":
			var order := ["aaa", "shields", "weapons", "engines", "hacking", "lymph_gland", "mind_control", "clone_bay", "teleporter", "evb_dock", "eva_dock", "supershield", "cloaking", "oxygen", "medbay"]
			if _air_is_low():
				order.erase("oxygen")
				order.insert(1, "oxygen")
			var budget := ship.core_capacity()
			for behaviour in order:
				var system := ship.system_by(behaviour)
				if system == null or not system.def.draws_power:
					continue
				system.enabled = budget > 0 and (behaviour != "medbay" or _anyone_hurt())
				if system.enabled:
					budget -= 1
	for slot in ship.weapons:
		if not slot.powered:
			ship.set_weapon_powered(slot, true)


func _air_is_low() -> bool:
	if not ship.race.breathes:
		return false
	for room in ship.rooms:
		if room.oxygen < 0.6:
			return true
	return false


func _anyone_hurt() -> bool:
	for member in ship.crew:
		if not member.dead and member.health < member.max_health * 0.7:
			return true
	return false


# --- Weapons --------------------------------------------------------------------------------------------------

# --- A ship worth taking whole (the Vector Frame, GV 2H) ---------------------------------------------------------
# Its drive is the prize: destroyed while the drive is damaged, the ship takes the drive with it. A captain that
# wants the drive stops shooting the drive's room once the ship is half beaten, holds its fire on a ship that is
# nearly gone while the drive is being mended, and hits the drive only to stop the ship folding away.

## The prize ship's drive, when this captain's target is one; else null.
func _prize_drive(of: Ship) -> ShipSystem:
	var squad := encounter.squad
	if ship.side != 0 or careless or squad == null or squad.break_off_needs == "" or of == null or of.design.base_id != squad.break_off_design:
		return null
	return of.system_by_id(squad.break_off_needs)


## "free": shoot anything. "spare": anything but the drive's room. "hold": cease fire on it. "stop": hit the drive.
func _prize_policy(of: Ship) -> String:
	var drive := _prize_drive(of)
	if drive == null:
		return "free"
	var share := float(of.hull) / of.max_hull
	if drive.is_damaged():
		return "hold" if share <= 0.2 else "spare"
	if of.charging_escape and of.jump_charge >= 0.6 and of.hull > 3:
		return "stop"
	return "free" if share > 0.5 else "spare"


func _choose_target() -> void:
	var options := encounter.living(1 - ship.side)
	# A prize being left to mend its drive: turn on its escorts meanwhile
	var others := options.filter(func(other): return _prize_policy(other) != "hold")
	if not others.is_empty():
		options = others
		if target != null and not options.has(target):
			target = null
	if options.is_empty():
		target = null
		return
	if outlook in ["hopeless", "stalled"] and options.size() > 1:
		# Nothing is getting through: turn on the ship with the fewest shield layers
		options.sort_custom(func(a, b): return a.shield_layers < b.shield_layers)
		target = options[0]
		return
	if target != null and options.has(target) and encounter.rng.randf() > 0.02:
		return
	# Squads pick the weakest ship of the player's squad (ship-suggestions.md, Light Attack Pair)
	options.sort_custom(func(a, b): return a.hull < b.hull)
	target = options[0] if encounter.rng.randf() < 0.7 else options[encounter.rng.randi_range(0, options.size() - 1)]


func _aim_weapons() -> void:
	if target == null:
		return
	var lasers_ready := true
	var lasers_close := true
	var laser_count := 0
	for slot in ship.weapons:
		if not slot.powered or slot.def.ignores_shields() or slot.def.defensive:
			continue
		laser_count += 1
		var needed := slot.charge_needed(ship.tech)
		if slot.charge < needed:
			lasers_ready = false
			if needed - slot.charge > 70.0:
				lasers_close = false
	var hold_lasers := laser_count >= 2 and not lasers_ready and lasers_close and target.shield_layers > 0 and not careless
	var taken_rooms: Array[int] = []
	var policy := _prize_policy(target)
	var prize := _prize_drive(target)
	_spared_room = prize.room if prize and policy in ["spare", "hold"] else -1
	var stopping := false
	for slot in ship.weapons:
		if not slot.powered:
			continue
		if policy == "hold":
			if slot.target_ship == target:
				slot.clear_target()
			continue
		if policy == "stop" and not stopping and not slot.def.defensive and not slot.def.helps_own_side() and slot.def.type != "beam":
			stopping = true        # one weapon at the drive, to break the fold
			slot.aim_at(target, prize.cell)
			slot.autofire = false
			continue
		if _spared_room >= 0 and slot.target_ship == target and slot.target_room == _spared_room:
			slot.clear_target()
		if slot.def.defensive:
			# Defend unless the player's shields are already down
			if target.shield_layers == 0 and target.supershield == 0:
				_aim(slot, taken_rooms)
			else:
				slot.clear_target()
			continue
		if hold_lasers and not slot.def.ignores_shields():
			slot.clear_target()
			continue
		# A charge weapon is held until it has stored all it can while the target's shields are up: its volleys
		# together are what gets through them
		if slot.def.charges > 1 and not careless and not slot.def.ignores_shields() and target.shield_layers > 0 \
				and slot.stored_volleys(ship.tech) < slot.def.charges:
			slot.clear_target()
			continue
		if not slot.has_target() or slot.target_ship != target:
			_aim(slot, taken_rooms)


## A healing bomb goes to the captain's most hurt crew member, wherever they are; a repair bomb to its own most
## damaged system. With nobody hurt and nothing broken the bomb is held.
func _aim_help(slot: WeaponSlot) -> void:
	slot.clear_target()
	if slot.def.heal > 0:
		var worst: CrewMember = null
		for member in ship.crew:
			if not member.dead and member.is_active() and member.health < member.max_health * 0.6 and (worst == null or member.health < worst.health):
				worst = member
		if worst and not worst.ship.is_gone():
			slot.aim_at(worst.ship, worst.cell)
			slot.autofire = false
			return
	if slot.def.repair > 0:
		var broken: ShipSystem = null
		for system in ship.systems:
			if system.damage > 0 and (broken == null or system.damage > broken.damage):
				broken = system
		if broken:
			slot.aim_at(ship, broken.cell)
			slot.autofire = false


func _aim(slot: WeaponSlot, taken_rooms: Array[int]) -> void:
	if slot.def.helps_own_side():
		_aim_help(slot)
		return
	# Against a ship with many shield layers (a Senti Shield Projector, or three layers and more), what ignores
	# shields goes for the shield room: missiles and bombs are the natural counter (GDD 8Q; heromedel, 2026-11-14)
	var shields := target.system_by("shields")
	if slot.def.ignores_shields() and shields and not shields.is_broken() and target.shield_layers > 0 and not careless and shields.room != _spared_room \
			and (shields.def.bars_per_layer == 1 or target.shield_layer_capacity() >= 3) and not (_spares_own_crew() and _own_crew_in(shields.room)):
		taken_rooms.append(shields.room)
		slot.aim_at(target, shields.cell)
		slot.autofire = true
		return
	# The plan is rolled once per aim, so the choice sticks until the weapon is aimed again
	var planned := _plan_pick("target", slot.def)
	if planned and planned.room == _spared_room:
		planned = null
	var room_index := planned.room if planned else _pick_room(slot.def, taken_rooms)
	if room_index < 0:
		return
	taken_rooms.append(room_index)
	slot.aim_at(target, planned.cell if planned else _pick_tile(room_index))
	slot.autofire = true
	if slot.def.type == "beam":
		var start: Vector2 = target.rooms[room_index].centre_local(target.design)
		var angle := encounter.rng.randf() * TAU
		slot.beam_start = start
		slot.beam_end = start + Vector2.from_angle(angle) * slot.def.beam_length


## The tile to hit in a room: a system's console, since only the system on the tile hit is damaged; any tile
## of an empty room.
func _pick_tile(room_index: int) -> Vector2i:
	var room := target.rooms[room_index]
	var systems: Array = room.systems.filter(func(s): return s.behaviour != "power_core" and not s.is_broken())
	if systems.is_empty():
		systems = room.systems.filter(func(s): return s.behaviour != "power_core")
	if not systems.is_empty():
		return systems[encounter.rng.randi_range(0, systems.size() - 1)].cell
	return room.cells[encounter.rng.randi_range(0, room.cells.size() - 1)]


## Which room to hit: the squad's preferred systems first (its conduct), else a weighted pick of system rooms;
## hull-bonus weapons go for empty rooms.
func _pick_room(weapon: WeaponDef, taken_rooms: Array[int]) -> int:
	var spare := _spares_own_crew()
	if careless:
		return encounter.rng.randi_range(0, target.rooms.size() - 1)
	var first: Array = preferred_targets if not preferred_targets.is_empty() else (encounter.squad.targets if encounter.squad and ship.side == 1 else [])
	# A change of tactics by how the fight is going: nothing landing, go for the shields; taking a beating, go for
	# the weapons that are doing it
	if outlook in ["hopeless", "stalled"] and target.shield_layers > 0:
		first = ["shields"] + first
	elif outlook == "losing":
		first = ["weapons"] + first
	if not first.is_empty():
		for behaviour in first:
			var system := target.system_by(behaviour)
			if system and not taken_rooms.has(system.room) and not system.is_broken() and not (spare and _own_crew_in(system.room)) and system.room != _spared_room:
				return system.room
	var crew_kill := ship.design.plan != null and ship.design.plan.plan == "crew-kill"
	var total := 0
	var weights: Array[int] = []
	for room in target.rooms:
		var weight := 1
		if weapon.hull_bonus:
			weight = 4 if room.systems.is_empty() else 1
		else:
			for system in room.systems:
				weight = maxi(weight, ROOM_WEIGHT.get(system.behaviour, 1))
		if crew_kill:
			weight += 3 * target.crew_in_room(room.index, target.side).size()
		if taken_rooms.has(room.index):
			weight = maxi(1, weight / 3)
		if (spare and _own_crew_in(room.index)) or room.index == _spared_room:
			weight = 0
		weights.append(weight)
		total += weight
	if total == 0:
		return encounter.rng.randi_range(0, target.rooms.size() - 1)
	var roll := encounter.rng.randi_range(1, maxi(1, total))
	for index in weights.size():
		roll -= weights[index]
		if roll <= 0:
			return index
	return 0


# --- Crew -----------------------------------------------------------------------------------------------------

func _order_crew() -> void:
	var available: Array[CrewMember] = []
	for member in ship.crew:
		if member.ship == ship and member.can_act() and not boarding_reserved(member):
			available.append(member)
	if available.is_empty():
		return
	var plans := {}   # CrewMember -> room
	# Intruders: send the healthiest to fight them
	for room in ship.rooms:
		var intruders := ship.crew_in_room(room.index, 1 - ship.side)
		if intruders.is_empty():
			continue
		for count in mini(available.size(), intruders.size() + 1):
			var fighter := _closest(available, room.index, plans)
			if fighter and fighter.health > fighter.max_health * 0.35:
				plans[fighter] = room.index
	# Hurt crew go to the medbay when there is no fight in it
	var medbay := ship.system_by("medbay")
	if medbay and ship.system_power(medbay) > 0:
		for member in available:
			if not plans.has(member) and member.health < member.max_health * 0.4:
				plans[member] = medbay.room
	# Stations: one crew member each, in order of importance
	var station_of := {}   # CrewMember -> importance of the station they hold
	for index in STATION_ORDER.size():
		var system := ship.system_by(STATION_ORDER[index])
		if system == null or not (system.def.manned or ship.race.integrates or system.behaviour in ["evb_dock", "teleporter"]):
			continue
		var member := _closest(available, system.room, plans)
		if member == null:
			break
		plans[member] = system.room
		var importance := TROUBLE_ORDER.find(system.behaviour)
		station_of[member] = importance if importance >= 0 else TROUBLE_ORDER.size()
	# Trouble: fires, breaches and damaged systems, the most important first. Spare crew go; a station keeper
	# leaves only for trouble more important than their own station.
	for index in TROUBLE_ORDER.size():
		var system := ship.system_by(TROUBLE_ORDER[index])
		if system == null or not (system.is_damaged() or ship.rooms[system.room].has_trouble()):
			continue
		_send_fixer(available, plans, station_of, system.room, index)
	for room in ship.rooms:
		if room.is_burning() or room.is_breached() or room.infection > 0.0:
			_send_fixer(available, plans, station_of, room.index, TROUBLE_ORDER.size())
	for cell in ship.broken_conduits:
		_send_fixer(available, plans, station_of, ship.room_at(cell), TROUBLE_ORDER.size())
	for member in plans:
		var room_index: int = plans[member]
		if ship.room_at(member.destination) != room_index or (member.path.is_empty() and ship.room_at(member.cell) != room_index):
			CrewBrain.order_to_room(member, room_index)


func _send_fixer(available: Array[CrewMember], plans: Dictionary, station_of: Dictionary, room_index: int, importance: int) -> void:
	if room_index < 0:
		return
	for member in plans:
		if plans[member] == room_index:
			return   # someone is already going, or already there
	if ship.rooms[room_index].oxygen < 0.08 and ship.race.breathes and not ship.rooms[room_index].is_burning():
		return
	var fixer := _closest(available, room_index, plans)
	if fixer == null:
		var best_station := -1
		for member in station_of:
			if station_of[member] > importance and station_of[member] > best_station and plans[member] != room_index:
				best_station = station_of[member]
				fixer = member
		if fixer == null:
			return
		station_of.erase(fixer)
	plans[fixer] = room_index


func _stations_needed() -> int:
	var count := 0
	for behaviour in ["piloting", "weapons", "shields", "engines"]:
		if ship.has_system(behaviour):
			count += 1
	return count


func _closest(pool: Array[CrewMember], room_index: int, plans: Dictionary) -> CrewMember:
	var best: CrewMember = null
	var best_distance := INF
	var centre := ship.rooms[room_index].centre_local(ship.design)
	for member in pool:
		if plans.has(member):
			continue
		var distance := member.position.distance_squared_to(centre)
		if distance < best_distance:
			best_distance = distance
			best = member
	return best


func boarding_reserved(member: CrewMember) -> bool:
	return (gathering.has(member) and member.ship == ship) or member.eva_to != null      # called to board, or walking to the airlock


## Boarders aboard the player's ship head for its systems and wreck them; badly hurt ones are recalled.
func _order_boarders() -> void:
	var recall := false
	for member in ship.crew:
		if member.dead or member.ship == ship or member.in_suit or not member.can_act():
			continue
		if member.health < member.max_health * 0.3:
			recall = true
			if member.eva_to == null and encounter.can_eva(member):
				encounter.order_eva(member, ship)      # no teleporter to pull them out: they cross back as they came
			continue
		var host := member.ship
		var here := host.room_at(member.cell)
		if not member.path.is_empty():
			continue
		var room := host.rooms[here]
		var worth_staying := false
		for system in room.systems:
			if not system.is_broken() and system.behaviour != "power_core":
				worth_staying = true
		if not host.crew_in_room(here, host.side).is_empty():
			worth_staying = true
		if worth_staying:
			continue
		for behaviour in ["weapons", "shields", "piloting", "oxygen", "engines", "medbay"]:
			var system := host.system_by(behaviour)
			if system and not system.is_broken():
				CrewBrain.order_to_room(member, system.room)
				break
	if recall and encounter.can_teleport(ship):
		encounter.recall_boarders(ship)
		boarding_party_out = false


func _use_specials() -> void:
	if target == null:
		return
	var teleporter := ship.system_by("teleporter")
	if teleporter and encounter.can_teleport(ship) and target.supershield == 0:
		var party := 0
		for member in ship.crew:
			if member.ship != ship and not member.dead:
				party += 1
		if party == 0:
			# Gather two boarders who are not flying or gunning
			var gathered := 0
			for member in ship.crew_in_room(teleporter.room, ship.side):
				if member.can_act() and member.path.is_empty():
					gathered += 1
			if gathered >= 2 or (gathered >= 1 and ship.living_crew_count() <= 2):
				var room_index := _boarding_room()
				if encounter.send_boarders(ship, target, room_index):
					boarding_party_out = true
					gathering.clear()
			else:
				var sent := 0
				for member in ship.crew:
					if sent >= 2 - gathered or member.dead or member.ship != ship or not member.can_act():
						continue
					var station := ship.system_by("piloting")
					if station and station.manned_by == member:
						continue
					if ship.room_at(member.cell) == teleporter.room:
						continue
					if ship.living_crew_count() > 2 and not gathering.has(member) and gathering.size() < 2:
						CrewBrain.order_to_room(member, teleporter.room)
						gathering.append(member)
						sent += 1
	_board_by_eva()
	if ship.system_by("evb_dock") and not ship.suit_out:
		var planned := _plan_pick("suit", null)
		encounter.launch_suit(ship, target, planned.room if planned else -1)
	if encounter.can_use_battery(ship) and encounter.in_fight():
		encounter.use_battery(ship)
	if encounter.can_tend(ship):
		# The gland tends the room where the crew are most hurt, or where the worst damage is being repaired
		var room := -1
		var worst := 0.6
		for member in ship.crew:
			if not member.dead and member.is_active() and member.ship == ship and member.health / member.max_health < worst:
				worst = member.health / member.max_health
				room = ship.room_at(member.cell)
		if room < 0:
			for system in ship.systems:
				if system.damage > 0 and not ship.crew_in_room(system.room, ship.side).is_empty():
					room = system.room
		if room >= 0:
			encounter.tend_room(ship, room)
	if ship.hacker():
		if ship.hack_system == null:
			# The probe goes where the plan says, else onto the shields, else the weapons
			var planned := _plan_pick("hack", null)
			var held: ShipSystem = planned
			for behaviour in ["shields", "weapons", "piloting"]:
				if held == null or held.is_broken():
					held = target.system_by(behaviour)
			encounter.attach_hack(ship, target, held)
		elif encounter.can_hack(ship) and not ship.hack_system.is_broken():
			encounter.pulse_hack(ship)
	if encounter.can_mind_control(ship):
		var victim := _mind_control_pick()
		if victim:
			encounter.mind_control(ship, victim)
	if ship.system_by("cloaking") and ship.cloak_ticks == 0:
		var incoming := 0
		for shot in encounter.projectiles:
			if shot.target == ship and not shot.missed:
				incoming += 1
		if incoming >= 2:
			encounter.cloak(ship)


## Who to take over: an intruder aboard this ship first; else someone at a console on the target, else anyone there.
## A ship with an EVA Dock (GDD 8R) and no teleporter boards the slow way: up to two of its crew suit up and cross,
## while enough stay to fly and fight the ship.
func _board_by_eva() -> void:
	var dock := ship.system_by("eva_dock")
	if dock == null or ship.system_power(dock) <= 0 or ship.system_by("teleporter") != null or target.supershield > 0:
		return
	# They leave by one airlock, so one goes at a time; three stay aboard at least
	var out := 0
	for member in ship.crew:
		if not member.dead and (member.ship != ship or member.crossing or member.eva_to != null):
			out += 1
	if out >= 2 or ship.living_crew_count() - out <= 3:
		return
	var sent := 0
	for member in ship.crew:
		if sent >= 1 or member.dead or member.ship != ship or not member.can_act() or member.health < member.max_health * 0.7:
			continue
		var manning := false
		for behaviour in ["piloting", "weapons", "shields"]:
			var station := ship.system_by(behaviour)
			manning = manning or (station != null and station.manned_by == member)
		if manning:
			continue
		if encounter.order_eva(member, target):
			sent += 1
	if sent > 0:
		boarding_party_out = true


func _mind_control_pick() -> CrewMember:
	var aboard := ship.crew_present().filter(func(member: CrewMember): return member.side != ship.side and member.mind_ticks <= 0)
	if not aboard.is_empty():
		return aboard[encounter.rng.randi_range(0, aboard.size() - 1)]
	if target == null or target.supershield > 0:
		return null
	var there := target.crew_present().filter(func(member: CrewMember): return member.side != ship.side and member.mind_ticks <= 0)
	if there.is_empty():
		return null
	var manning := there.filter(func(member: CrewMember): return member.task == "manning")
	var pool: Array = manning if not manning.is_empty() else there
	return pool[encounter.rng.randi_range(0, pool.size() - 1)]


func _boarding_room() -> int:
	var planned := _plan_pick("board", null)
	if planned:
		return planned.room
	for behaviour in ["weapons", "shields", "piloting", "oxygen"]:
		var system := target.system_by(behaviour)
		if system:
			return system.room
	return 0


# --- The captain plan ----------------------------------------------------------------------------------------

## The system the plan sends a weapon, boarders or a suit at this time, or null to use the captain's judgement:
## the first line that fits whose roll succeeds.
func _plan_pick(kind: String, weapon: WeaponDef) -> ShipSystem:
	var plan := ship.design.plan
	if plan == null or target == null:
		return null
	for line in plan.lines:
		if line.kind != kind or (weapon and not CaptainPlan.names_weapon(line, weapon)):
			continue
		var system := target.system_by(line.system)
		if line.system == "crowded" and kind in ["target", "board"]:
			system = _crowded_spot()      # where the enemy's crew are (Infall: Ship Designs, G33)
			if system == null:
				continue
		elif system == null or system.is_broken():
			continue
		if not _holds(line.when, system, weapon) or (line.unless != "" and _holds(line.unless, system, weapon)):
			continue
		if encounter.rng.randf() < CaptainPlan.chance(line.weight, _difficulty()):
			return system
	return null


## The enemy room holding the most of their crew, for a plan line aimed at "crowded": a room with a manned console
## on ties. Returned as a place to aim at (a room and the tile most of them stand on), or null when the line's ship
## can see no crew to aim at.
func _crowded_spot() -> ShipSystem:
	var count := {}
	for member in target.crew:
		if member.dead or not member.is_active() or member.ship != target:
			continue
		var room := target.room_at(member.cell)
		if room >= 0 and room != _spared_room:
			count[room] = int(count.get(room, 0)) + 1
	var best := -1
	var rooms: Array = count.keys()
	rooms.sort()
	for room in rooms:
		var manned: bool = target.rooms[room].systems.any(func(s): return s.manned_by != null)
		var best_manned: bool = best >= 0 and target.rooms[best].systems.any(func(s): return s.manned_by != null)
		if best < 0 or count[room] > count[best] or (count[room] == count[best] and manned and not best_manned):
			best = room
	if best < 0:
		return null
	var spot := ShipSystem.new()
	spot.room = best
	for member in target.crew:
		if not member.dead and member.is_active() and member.ship == target and target.room_at(member.cell) == best:
			spot.cell = member.cell
			break
	return spot


## Whether a plan condition holds now, for a line aimed at `system` on the target.
func _holds(condition: String, system: ShipSystem, weapon: WeaponDef = null) -> bool:
	match condition:
		"", "always":
			return true
		"enemyWeaponsDown":
			return _system_down(target, "weapons")
		"enemyShieldsDown":
			return target.shield_layers == 0
		"enemyMedBayDown":
			return _system_down(target, "medbay")
		"enemyLifeSupportDown":
			return _system_down(target, "oxygen")
		"enemyWounded":
			for member in target.crew:
				if not member.dead and member.health < member.max_health * 0.7:
					return true
			return false
		"enemyCrewInMedbay":
			var medbay := target.system_by("medbay")
			return medbay != null and target.crew.any(func(m): return not m.dead and m.is_active() and m.ship == target and target.room_at(m.cell) == medbay.room)
		"ownBoardersAboard":
			return ship.crew.any(func(m): return not m.dead and m.ship == target)
		"enemyBoardersAboard":
			return target.crew.any(func(m): return not m.dead and m.ship == ship)
		"ownCrewIn":
			return _own_crew_in(system.room)
		"enemyHeavyShields":
			# A Senti Shield Projector, or three layers and more (heromedel, 2026-11-14)
			var shields := target.system_by("shields")
			return shields != null and target.shield_layers > 0 and (shields.def.bars_per_layer == 1 or target.shield_layer_capacity() >= 3)
		"onlyThisGetsThrough":
			# Of the weapons this ship has powered, only this one would do damage through the shields as they stand
			if weapon == null or target.shield_layers == 0 or not _gets_through(weapon):
				return false
			for slot in ship.weapons:
				if slot.powered and slot.def != weapon and not slot.def.defensive and _gets_through(slot.def):
					return false
			return true
	return false


## Whether a weapon does any damage through the target's shield layers as they stand.
func _gets_through(weapon: WeaponDef) -> bool:
	var layers := target.shield_layers
	if layers == 0 or weapon.ignores_shields():
		return true
	if weapon.type == "beam":
		return weapon.damage > layers
	return weapon.shots > layers


## A ship without the system counts it as down, as the card game does.
static func _system_down(on: Ship, behaviour: String) -> bool:
	var system := on.system_by(behaviour)
	return system == null or system.is_broken() or on.system_power(system) <= 0


func _own_crew_in(room_index: int) -> bool:
	return not target.crew_in_room(room_index, ship.side).is_empty()


## Whether this aim avoids rooms holding our own boarders: by difficulty, 50, 75 or 100 percent of the time,
## unless the plan says spareOwnCrew="false".
func _spares_own_crew() -> bool:
	if ship.design.plan and not ship.design.plan.spare_own_crew:
		return false
	return encounter.rng.randf() < float({"Easy": 0.5, "Normal": 0.75, "Hard": 1.0}.get(_difficulty(), 0.75))


func _difficulty() -> String:
	return encounter.wallet.difficulty if encounter.wallet else "Normal"


# --- Conduct: running and surrendering ------------------------------------------------------------------------

func _consider_conduct() -> void:
	var squad := encounter.squad
	var surrender_chance := squad.surrender_chance if squad else 20
	var surrender_hull := squad.surrender_hull if squad else 0.3
	var escape_chance := squad.escape_chance if squad else 25
	var escape_hull := squad.escape_hull if squad else 0.25
	var hull_fraction := float(ship.hull) / float(ship.max_hull)
	# Weighed, not only counted: a captain that is losing with under half a minute left thinks of giving up or
	# running before its hull says so, and one that is winning fights on however low its hull is
	if outlook in ["losing", "hopeless"] and pressed and not _outlook_rolled and encounter.tick_count > 200:
		_outlook_rolled = true
		surrender_hull = 1.0
		escape_hull = 1.0
	if ship.charging_escape and ship.jump_ready():
		ship.escaped = true
		encounter.note("enemy_escaped", {"ship": ship})
		return
	if outlook == "winning":
		return
	if not surrender_rolled and hull_fraction <= surrender_hull:
		surrender_rolled = true
		# A losing Malphen ship always gives in to a squad that lacks its growth organ (GV 2F: they answer with matter)
		var rolled := encounter.rng.randi_range(1, 100) <= surrender_chance
		var gives_its_organ: bool = ship.design.race == "malphen" and encounter.tech_wanted.has("malphen")
		if not encounter.surrender_offered and (rolled or gives_its_organ):
			encounter.surrender_offered = true
			encounter.note("surrender_offer", {"ship": ship})
	if not escape_rolled and hull_fraction <= escape_hull:
		escape_rolled = true
		if encounter.rng.randi_range(1, 100) <= escape_chance:
			ship.charging_escape = true
			ship.jump_charge = 0.0
			encounter.note("enemy_charging_escape", {"ship": ship})
