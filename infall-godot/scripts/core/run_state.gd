class_name RunState
extends RefCounted
## One run: the seed, the galaxy and where the squad is in it, the squad's ships and their shared Mawjig pool
## (GDD 4E), spare weapons, what has happened, and the run's log. Saved as hand-readable JSON text with the
## seed (coding rule 11).

const SAVE_PATH := "user://saves/run.json"
const START_MAWJIG := 12.11

var seed_value: int = 0
var rng := RandomNumberGenerator.new()
var galaxy: Galaxy
var current: int = 0
var jumps: int = 0
var mawjig: int = 1211
var squad: Array[Ship] = []
var cargo: Array[String] = []        # weapons carried but not fitted
var left_commands: Dictionary = {}   # a player who left (id) -> what they commanded, for the Admiral to restore
									 # (GDD 4F): {"ships": {Ship: assigned}, "crew": {CrewMember: [assigned, own]}}
var tech: Array[String] = []         # the Tech victory's pieces in the hold, by race (content/tech/tech.xml)
var alliance_goal: bool = false      # The Colony Ship has proposed the convoy (the ALLIANCE_PROPOSED event)
var pledge_on_win: String = ""       # the race that pledges if the fight an event just started is won
var pledges: Array[String] = []      # races pledged to the convoy, besides the squad's own (content/alliance)
var tech_goal: bool = false          # the search for the seven pieces has begun (the TECH_GOAL_FOUND event)
var victory: String = ""             # how a won run was won: "escape", "tech", "alliance", "vector" or "fold"
# The Vector Drive victory (VectorHunt, GV 2H)
var vector_goal: bool = false        # the squad has heard of the Vector Frame (the VECTOR_FIRST_WORD event)
var vector_trail: int = 0            # how much of its trail the squad has found
var vector_parts: int = 0            # parts of it the squad took before it was finished
var vector_at: int = -1              # the cluster it waits at; -1 until it takes its place near the rim
var vector_met: int = 0              # fights with it so far
var vector_escapes: int = 0          # times it folded away
var vector_hull: float = 1.0         # the share of its hull it has
var vector_crew: int = -1            # the crew it has left; -1 for all of them
var vector_squad: Array = []         # its squad as the last meeting left it: [{design, hull (share), lost}], the frame first
var vector_drive: String = ""        # "" while it is at large, then "whole", "scarred", "lost" or "fitted"
var vector_ship: String = ""         # what the drive was fitted to
var preyed: Dictionary = {}          # race -> its own ships the squad destroyed in fights it chose to start (GDD 9D: a reputation)
var after_fight_event: String = ""   # the event that plays once the fight an event started is won
var fight_terms: Dictionary = {}     # how the event that started a fight changes it: first_strike, hold_back, allies, no_escape
var used_events: Array[String] = []
var stats := {"ships_destroyed": 0, "crews_killed": 0, "jumps": 0, "mawjig_earned": 0, "events": 0, "ships_lost": 0}
var over: bool = false
var won: bool = false
var difficulty: String = "Normal"
static var saves_here := true        # false on a machine that joined another's game
var next_contract_id: int = 1
var pending_fight: String = ""      # the squad being fought, if the run was saved mid-fight
var log_book: LogBook


const START_HULL := 30      # the genre's player hull


static func start(seed_number: int, ship_id: String) -> RunState:
	var run := RunState.new()
	run.seed_value = seed_number
	run.rng.seed = seed_number
	run.difficulty = Settings.get_value("difficulty", "Normal")
	var band_count := 4 if Settings.get_value("run_length", "Standard") == "Short" else 8
	run.galaxy = Galaxy.generate(seed_number, band_count, Library.ship(ship_id).race)
	run.current = run.galaxy.start_index
	run.galaxy.clusters[run.current].visited = true
	run.mawjig = Mawjig.amount(START_MAWJIG + (6.03 if run.difficulty == "Easy" else 0.0))
	var ship := Ship.from_design(Library.ship(ship_id), 0, run.rng, Settings.get_value("terran_conduits", false))
	# A starting ship has a player's hull, whatever the design it is taken from carries as an enemy (Infall: Eco, F20:
	# the Patrol Cutter start, an enemy design of 13 hull, ran short of Mawjig three times as often as the Outrider)
	ship.max_hull = maxi(ship.max_hull, START_HULL)
	ship.hull = ship.max_hull
	run.squad.append(ship)
	run.log_book = LogBook.open_for_run(seed_number)
	run.log_book.write("run_started", {"seed": seed_number, "ship": ship_id, "bands": band_count}, "A new run begins with the %s. Seed %d." % [ship.name, seed_number])
	return run


# --- The squad's pool -----------------------------------------------------------------------------------------

## Pays from the squad's pool. Returns false, and pays nothing, when there isn't enough.
func spend(cents: int) -> bool:
	if cents > mawjig:
		return false
	mawjig -= cents
	return true


# --- The Alliance victory's pledges (GV 2G) --------------------------------------------------------------------

## Whether a race is in the convoy: the squad's own always is, once the convoy is proposed.
func has_pledge(race: String) -> bool:
	return alliance_goal and (race == galaxy.home_race or pledges.has(race))


func pledge(race: String) -> bool:
	if has_pledge(race) or not Alliance.races.has(race):
		return false
	pledges.append(race)
	if log_book:
		log_book.write("pledge", {"race": race, "pledged": pledge_count()}, "The %s pledged to the convoy (%d of %d)." % [Library.race(race).name, pledge_count(), Alliance.needed])
	return true


func pledge_count() -> int:
	return Alliance.races.filter(func(race): return has_pledge(race)).size()


func alliance_ready() -> bool:
	return alliance_goal and pledge_count() >= Alliance.needed and Settings.get_value("alliance_victory", true)


# --- The Tech victory's pieces --------------------------------------------------------------------------------

## Whether the squad has a race's piece anywhere: in the hold, or fitted to one of its ships.
func has_tech(race: String) -> bool:
	return tech.has(race) or own_ships().any(func(ship: Ship): return tech_on(ship).has(race))


## The races whose piece is fitted to a ship.
func tech_on(ship: Ship) -> Array[String]:
	var fitted: Array[String] = []
	for race in RimTech.order:
		if ship.systems.any(func(system: ShipSystem): return RimTech.is_piece(system, race)):
			fitted.append(race)
	return fitted


## Whether a ship carries what one of the crossing's needs asks for (RimTech.groups).
func group_done_on(ship: Ship, group: Dictionary) -> bool:
	var fitted := tech_on(ship)
	if group.races.any(func(race): return fitted.has(race)):
		return true
	if int(group.own_crew) > 0:
		var own := 0
		for member in ship.crew:
			if not member.dead and member.race.id == galaxy.home_race:
				own += 1
		return own >= int(group.own_crew)
	return false


func tech_score(ship: Ship) -> int:
	var score := 0
	for group in RimTech.groups():
		if group_done_on(ship, group):
			score += 1
	return score


## The ship that would make the crossing (heromedel, 2026-11-14: the pieces must all be on one ship): the squad's
## own ship that carries the most of what is needed.
func crossing_ship() -> Ship:
	var best: Ship = null
	for ship in own_ships():
		if best == null or tech_score(ship) > tech_score(best):
			best = ship
	return best


func tech_count() -> int:
	var ship := crossing_ship()
	return tech_score(ship) if ship else 0


func tech_total() -> int:
	return RimTech.groups().size()


## Puts a race's piece in the hold. False when the squad already has it, or there is no such piece.
func give_tech(race: String, how: String = "") -> bool:
	if has_tech(race) or not RimTech.pieces.has(race):
		return false
	tech.append(race)
	if log_book:
		log_book.write("tech", {"race": race, "how": how}, "The squad has the %s in its hold." % RimTech.name_of(race))
	return true


func has_all_tech() -> bool:
	return tech_total() > 0 and tech_count() >= tech_total()


## The races whose piece is still worth finding: those of each need the one ship lacks and the squad has nowhere.
func missing_tech() -> Array[String]:
	var missing: Array[String] = []
	var ship := crossing_ship()
	for group in RimTech.groups():
		if ship and group_done_on(ship, group):
			continue
		if group.races.any(func(race): return has_tech(race)):
			continue
		for race in group.races:
			missing.append(race)
	return missing


func earn(cents: int) -> void:
	mawjig += cents
	if cents > 0:
		stats.mawjig_earned += cents


func living_ships() -> Array[Ship]:
	var list: Array[Ship] = []
	for ship in squad:
		if not ship.is_gone():
			list.append(ship)
	return list


## Removes ships that were lost, so the squad only holds what still flies.
func clear_lost_ships() -> void:
	var kept: Array[Ship] = []
	for ship in squad:
		if ship.is_gone():
			stats.ships_lost += 1
			log_book.write("ship_lost", {"ship": ship.name}, "The %s is gone." % ship.name)
		else:
			kept.append(ship)
	squad = kept


# --- The map --------------------------------------------------------------------------------------------------

func cluster() -> Dictionary:
	return galaxy.clusters[current]


func band() -> int:
	return int(cluster().band)


## The reward multiplier by band (GDD 8I): x1.0 in band 1 up to x1.7 in band 8.
func band_adjustment() -> float:
	return 1.0 + 0.1 * (band() - 1)


func can_jump_to(index: int) -> bool:
	return cluster().links.has(index) and not galaxy.is_swallowed(index)


func jump_to(index: int) -> void:
	mawjig -= Mawjig.JUMP_COST
	var from := current
	current = index
	jumps += 1
	stats.jumps += 1
	galaxy.advance_collapse(jumps)
	VectorHunt.keep_ahead_of_the_collapse(self)
	for ship in living_ships():
		ship.jump_heal()      # a Lymph Gland with a Growth Organ (GDD 8S)
	_count_contract_jump()
	var arrived: Dictionary = cluster()
	arrived.visited = true
	log_book.write("jump", {"from": from, "to": index, "band": arrived.band, "mawjig": mawjig, "collapse": int(galaxy.collapse_radius)},
			"Jumped to %s (band %d). Mawjig left: %s." % [arrived.name, arrived.band, Mawjig.format(mawjig)])


## Waiting gathers 0.25 Mawjig for the whole squad while the collapse moves on (GDD 6B).
func wait() -> void:
	earn(Mawjig.WAIT_GAIN)
	jumps += 1
	galaxy.advance_collapse(jumps)
	VectorHunt.keep_ahead_of_the_collapse(self)
	_count_contract_jump()
	log_book.write("wait", {"cluster": current, "mawjig": mawjig}, "The squad waited at %s and gathered 0.25 Mawjig." % cluster().name)


# --- Mercenaries (GV 7C) --------------------------------------------------------------------------------------

## Each renewal costs a quarter more than the term before (Ai-Generated-Proposal: "a price that rises each time").
const RENEWAL_RISE := 1.25


## The squad's own ships: mercenaries fly with it but don't keep a run alive (GDD 7G).
func own_ships() -> Array[Ship]:
	return living_ships().filter(func(ship: Ship): return not ship.is_mercenary())


## Signs a ship on as a mercenary for some jumps, having been paid `pay` cents; its crew are on the contract too.
func hire(ship: Ship, jumps_long: int, pay: int) -> void:
	ship.contract = {"id": next_contract_id, "jumps": jumps_long, "jumps_left": jumps_long, "pay": pay, "crew_at_start": ship.crew.size()}
	next_contract_id += 1
	for member in ship.crew:
		member.contract_id = ship.contract.id
	log_book.write("hired_ship", {"ship": ship.name, "jumps": jumps_long, "pay": pay}, "The %s signed on for %d jumps." % [ship.name, jumps_long])


## What a mercenary asks at this band (Infall: Eco, 2026-11-13): the event's price times the band adjustment, as
## wreck rewards rise (GDD 8I), so a hire keeps costing about a fight's pay.
func hire_price(base: float) -> int:
	return Mawjig.amount(base * band_adjustment())


func renewal_price(ship: Ship) -> int:
	return roundi(int(ship.contract.get("pay", 0)) * RENEWAL_RISE)


func renew(ship: Ship) -> void:
	var price := renewal_price(ship)
	mawjig -= price
	ship.contract.pay = price
	ship.contract.jumps_left = ship.contract.jumps
	log_book.write("renewed", {"ship": ship.name, "pay": price}, "The %s's contract was renewed." % ship.name)


## Mercenary ships whose contract has run out.
func contracts_due() -> Array[Ship]:
	return living_ships().filter(func(ship: Ship): return ship.is_mercenary() and int(ship.contract.jumps_left) <= 0)


## Mercenary ships that lost any of their own crew in the last fight.
func mercenaries_with_losses() -> Array[Ship]:
	return living_ships().filter(func(ship: Ship): return ship.is_mercenary() and _contract_crew(ship).size() < int(ship.contract.crew_at_start))


## Called as a fight starts, so losses can be told apart from crew who left earlier.
func count_mercenary_crew() -> void:
	for ship in living_ships():
		if ship.is_mercenary():
			ship.contract.crew_at_start = _contract_crew(ship).size()


## Crew who join the squad between encounters get their subtype at once (GV 7F); the rest get theirs when an
## encounter is set up.
func dress_crew() -> void:
	CrewSkins.dress(squad, rng)


## The mercenaries leave: their ship, and their crew wherever they are. Anyone of yours aboard comes back first.
func release(ship: Ship) -> void:
	var id := int(ship.contract.id)
	var others := own_ships()
	for member in ship.crew.duplicate():
		if member.contract_id != id and not member.dead and not others.is_empty():
			ship.crew.erase(member)
			var fewest: Ship = others[0]
			for other in others:
				if other.crew.size() < fewest.crew.size():
					fewest = other
			fewest.add_crew(member)
			fewest.assign_stations()
	for other in living_ships():
		if other != ship:
			for member in other.crew.duplicate():
				if member.contract_id == id:
					other.crew.erase(member)
	squad.erase(ship)
	log_book.write("released", {"ship": ship.name}, "The %s left the squad." % ship.name)


func _contract_crew(ship: Ship) -> Array:
	var found: Array = []
	for each in living_ships():
		for member in each.crew:
			if member.contract_id == int(ship.contract.id) and not member.dead:
				found.append(member)
	return found


func _count_contract_jump() -> void:
	for ship in living_ships():
		if ship.is_mercenary():
			ship.contract.jumps_left = int(ship.contract.jumps_left) - 1


func collapse_distance() -> float:
	if galaxy.collapse_radius <= 0.0:
		return INF
	return float(cluster().radius) - galaxy.collapse_radius


## How close the collapse is, 0 far to 1 at the horizon, for the backdrop's glow.
func collapse_nearness() -> float:
	var distance := collapse_distance()
	if distance == INF:
		return 0.0 if jumps < 2 else 0.1 * jumps
	return clampf(1.0 - distance / 900.0, 0.1, 1.0)


func sensor_range() -> int:
	var best := 0
	for ship in living_ships():
		var sensors := ship.system_by("sensors")
		if sensors:
			best = maxi(best, sensors.usable_bars())
	return best


# --- Saving ---------------------------------------------------------------------------------------------------

func vector_to_save() -> Dictionary:
	return {"goal": vector_goal, "trail": vector_trail, "parts": vector_parts, "at": vector_at, "met": vector_met, "escapes": vector_escapes,
			"hull": vector_hull, "crew": vector_crew, "squad": vector_squad.duplicate(true), "drive": vector_drive, "ship": vector_ship, "after": after_fight_event, "terms": fight_terms.duplicate()}


func vector_from_save(data: Dictionary) -> void:
	vector_goal = bool(data.get("goal", false))
	vector_trail = int(data.get("trail", 0))
	vector_parts = int(data.get("parts", 0))
	vector_at = int(data.get("at", -1))
	vector_met = int(data.get("met", 0))
	vector_escapes = int(data.get("escapes", 0))
	vector_hull = float(data.get("hull", 1.0))
	vector_crew = int(data.get("crew", -1))
	vector_squad = (data.get("squad", []) as Array).duplicate(true)
	vector_drive = String(data.get("drive", ""))
	vector_ship = String(data.get("ship", ""))
	after_fight_event = String(data.get("after", ""))
	fight_terms = data.get("terms", {})


func to_save() -> Dictionary:
	var ships: Array = []
	for ship in squad:
		if not ship.is_gone():
			ships.append(ship.to_save())
	return {
		"game": "Infall: Escape The Collapse", "version": 2, "seed": seed_value, "current": current, "jumps": jumps,
		"mawjig": mawjig, "cargo": cargo.duplicate(), "tech": tech.duplicate(), "tech_goal": tech_goal, "alliance_goal": alliance_goal, "pledges": pledges.duplicate(), "vector": vector_to_save(), "preyed": preyed.duplicate(), "used_events": used_events.duplicate(), "stats": stats.duplicate(),
		"difficulty": difficulty, "pending_fight": pending_fight, "next_contract_id": next_contract_id, "squad": ships, "galaxy": galaxy.to_save(), "rng_state": str(rng.state),      # as text: a save's numbers can't hold all 64 bits of it
	}


func save_to_disk() -> void:
	if not saves_here:
		return   # a machine that joined another's game: only the host keeps the save (GV 4A)
	if over:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://saves"))
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(to_save(), "\t", true, true))      # every digit of every number: a loaded run is the saved run exactly


static func has_save() -> bool:
	var data = _read_save()
	return typeof(data) == TYPE_DICTIONARY and int(data.get("galaxy", {}).get("version", 1)) >= 2


## The save file's contents, or null when there is none or it is empty (a save cut short).
static func _read_save() -> Variant:
	if not FileAccess.file_exists(SAVE_PATH):
		return null
	var text := FileAccess.get_file_as_string(SAVE_PATH)
	return null if text.strip_edges().is_empty() else JSON.parse_string(text)


static func load_from_disk() -> RunState:
	var data = saved_data()
	return from_data(data) if data != null else null


## The save as it was written, or null when there is none this build can read.
static func saved_data() -> Variant:
	var data = _read_save()
	if typeof(data) != TYPE_DICTIONARY or int(data.get("galaxy", {}).get("version", 1)) < 2:
		return null   # unreadable, or from a build with the old map
	return data


## A run from save data: the host's own save, or the host's sent to a machine joining (the same data, so both build
## the same run).
static func from_data(data: Dictionary) -> RunState:
	var run := RunState.new()
	run.seed_value = int(data.seed)
	run.rng.seed = run.seed_value
	run.rng.state = String(data.get("rng_state", "0")).to_int() if data.get("rng_state", 0) is String else int(data.get("rng_state", 0))
	run.current = int(data.current)
	run.jumps = int(data.jumps)
	run.mawjig = int(data.mawjig)
	run.cargo.assign(data.get("cargo", []))
	run.tech.assign(data.get("tech", []))
	run.tech_goal = bool(data.get("tech_goal", false))
	run.alliance_goal = bool(data.get("alliance_goal", false))
	run.pledges.assign(data.get("pledges", []))
	run.vector_from_save(data.get("vector", {}))
	for race in data.get("preyed", {}):
		run.preyed[race] = int(data.preyed[race])
	run.used_events.assign(data.get("used_events", []))
	for key in data.get("stats", {}):
		run.stats[key] = int(data.stats[key])
	run.difficulty = data.get("difficulty", "Normal")
	run.pending_fight = data.get("pending_fight", "")
	run.next_contract_id = int(data.get("next_contract_id", 1))
	run.galaxy = Galaxy.from_save(data.galaxy)
	for ship_data in data.squad:
		run.squad.append(Ship.from_save(ship_data, 0))
	run.log_book = LogBook.open_for_run(run.seed_value)
	run.log_book.write("run_loaded", {"seed": run.seed_value}, "The run was loaded from its save.")
	return run


## Writes what happened in a fight to the run's log (coding rule 10: a machine line and a readable line).
func log_note(note: Dictionary) -> void:
	if log_book == null:
		return
	var ship: Ship = note.get("ship") if note.get("ship") is Ship else null
	var ship_name := ship.name if ship else ""
	match note.kind:
		"hit":
			log_book.write("hit", {"ship": ship_name, "room": note.room, "damage": note.damage}, "%s took a hit for %d damage." % [ship_name, note.damage])
		"ship_destroyed":
			log_book.write("ship_destroyed", {"ship": ship_name}, "%s was destroyed." % ship_name)
		"crew_died":
			var member: CrewMember = note.crew
			log_book.write("crew_died", {"crew": member.name, "race": member.race.id}, "%s died." % member.name)
		"fight_over":
			log_book.write("fight_over", {"outcome": note.outcome}, "The fight ended: %s." % note.outcome)
		"skill_up":
			var member: CrewMember = note.crew
			log_book.write("skill_up", {"crew": member.name, "skill": note.skill}, "%s improved at %s." % [member.name, note.skill])
