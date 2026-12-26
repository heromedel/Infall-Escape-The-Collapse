class_name Encounter
extends RefCounted
## Everything happening at the current cluster, on fixed ticks of 0.05 s (GDD 3E): the player's squad, any
## enemy squad, the shots between them, battlesuits, teleports and hazards. It runs even when no one is
## fighting, so crew keep repairing between fights, as in the genre.
##
## Each tick changes state and returns. What happened is noted in `notes` for the screen to show and the log
## to write; nothing here draws or plays sound (coding rule 8).

const TICKS := 20
const DODGE_XP := 6.7
const SHIELD_XP := 1.8
const VOLLEY_XP := 1.5
const SUIT_AIR_SCALE := 15   # GV 8C: air for the real distance between the squads (10 to 20 times; 15 to start)
const SUIT_SPEED := 18.0   # pixels a tick
const TELEPORT_TICKS := 20
const SUIT_RETURN_REFUND := 2     # a battlesuit that comes home gives 0.02 Mawjig back (heromedel, economy-findings F5)
# The gap between the squads is real (GV 3I): the battlefield is 16,000 pixels from squad to squad and 9,000
# across, with the gap centred on y = 0 and the player squad below it. Shots fly it at their own speed. Each
# player's view draws the gap squeezed 1:10 into a bar, past a margin by each squad that is drawn full size.
const STANDARD_GAP := 5000.0
const MAX_GAP := 13000.0
const GAP_MARGIN := 6.0 * ShipDesign.TILE  # by each squad, drawn full size, as the margin by the barrier was
const BAR_SCALE := 10.0

var ships: Array[Ship] = []
var projectiles: Array[Projectile] = []
var suits: Array[Battlesuit] = []
var beams: Array = []              # {weapon, source, target, start, end (world), ticks, total, rooms_hit}
var bombs: Array = []              # {weapon, source, target, room, ticks}
var notes: Array = []              # what happened this tick, for the screen and the log
var tick_count: int = 0
var rng := RandomNumberGenerator.new()
var hazard: String = ""
var hazard_timer: int = 200
var squad: SquadDef = null
var band: int = 1
var ai: Dictionary = {}            # Ship -> ShipAI
var outcome: String = ""            # won, lost, surrendered, enemy_fled
var wallet: RunState = null         # pays for the player's shots (GDD 8C)
var fight_started: bool = false
var surrender_offered: bool = false
var no_mawjig_warned: bool = false
var gap: float = STANDARD_GAP         # this battle's distance between the squads' areas, in pixels
var tech_wanted: Array[String] = []     # races whose piece of the Tech victory the squad still lacks (GV 2F)
var preying: bool = false               # the squad chose this fight against ships that meant it no harm (GDD 9D: a reputation)
var no_escape: bool = false             # the Vector Frame's drive is jammed or spent: it can't fold out of this fight
var surrender_pays: bool = true         # false when a surrender was settled with a piece of tech in place of Mawjig
var reinforcements: Array[Ship] = []    # enemy ships waiting to jump in, one for each enemy ship lost (the rival's squad)
var cleared: Array[Ship] = []           # enemy wrecks a reinforcement has taken the place of; still paid for
var _replacing: Ship = null
var _replace_at: int = 0
const REINFORCE_DELAY_TICKS := 160      # 8 s after a ship is lost, so its end is seen first
var surrendered_boarders: Array[CrewMember] = []   # enemy boarders left aboard our ships when theirs was destroyed


func setup(player_ships: Array, enemy_ships: Array, seed_value: int) -> void:
	rng.seed = seed_value
	ships.clear()
	for ship in player_ships:
		ships.append(ship)
	for ship in enemy_ships:
		ships.append(ship)
		ai[ship] = ShipAI.new(ship, self)
	# Crew with no subtype yet get one here (GV 7F), each side as a squad, from numbers of their own so the fight's
	# numbers stay as they were.
	var dresser := RandomNumberGenerator.new()
	dresser.seed = seed_value
	CrewSkins.dress(player_ships, dresser)
	CrewSkins.dress(enemy_ships, dresser)
	for ship in ships:
		ship.event_sink = note
		ship.visitors.clear()
		ship.begin_encounter()
		ship.place_crew_at_stations()
	fight_started = not enemy_ships.is_empty()
	for ship in ships:
		ship.power_everything()
		ship.begin_encounter()


## A ship with a Jig Drive MC-Flywheel (the rival's lead ship) jumps away the moment its hull falls below a share of
## its full hull, whatever state its drive is in: it never stays to be destroyed (heromedel, 2026-11-14: "each time
## it escapes"; "when their hp is below like 25% the ship jumps").
## An ally that set out late arrives (an event's allies="late").
func _tick_late_allies() -> void:
	for ship in ships:
		if ship.late_ticks > 0:
			ship.late_ticks -= 1
			if ship.late_ticks == 0 and outcome.is_empty():
				ship.escaped = false
				note("ally_arrived", {"ship": ship})


## The side an event gave the first strike starts with its powered weapons charged.
func give_first_strike(side_index: int) -> void:
	for ship in ships:
		if ship.side == side_index and ship.late_ticks == 0:
			for slot in ship.weapons:
				if slot.powered:
					slot.charge = slot.charge_needed(ship.tech)


## A contest (an event's hold_back="escorts"): the squad's lead ship fights alone and its escorts watch from outside
## the fight. The Mecha enjoy a contest and enjoy winning more (race profiles, Mecha 7): once their ship is down to
## half its hull the escorts stop watching and come in.
const ESCORTS_JOIN_AT := 0.5

func hold_escorts_back() -> void:
	var enemies := enemy_ships()
	for index in range(1, enemies.size()):
		enemies[index].held_back = true
		enemies[index].escaped = true


func _tick_held_back() -> void:
	var lead: Ship = null
	var waiting := false
	for ship in ships:
		if ship.side == 1:
			if ship.held_back:
				waiting = true
			elif lead == null:
				lead = ship
	if not waiting or lead == null or lead.is_gone() or not outcome.is_empty() or lead.hull >= lead.max_hull * ESCORTS_JOIN_AT:
		return
	for ship in ships:
		if ship.held_back:
			ship.held_back = false
			ship.escaped = false
	note("escorts_join", {"ship": lead})


## Allies that are a long way behind: out of the fight until they arrive.
func hold_allies_back(allies: Array, ticks: int) -> void:
	for ship in allies:
		ship.late_ticks = ticks
		ship.escaped = true


func _tick_break_off() -> void:
	if squad == null or (squad.leave_after <= 0.0 and squad.breaks_off_at <= 0.0) or not outcome.is_empty():
		return
	for ship in living(1):
		if squad.break_off_design != "":
			if ship.design.base_id == squad.break_off_design:
				_tick_fold(ship)
			continue
		var hurt: bool = squad.breaks_off_at > 0.0 and ship.hull < ship.max_hull * squad.breaks_off_at
		var seen_enough: bool = squad.leave_after > 0.0 and tick_count >= int(squad.leave_after * TICKS)
		if hurt or seen_enough:
			ship.escaped = true
			note("enemy_escaped", {"ship": ship})


## The Vector Frame folds away on its drive (VectorHunt, GV 2H). Beaten down, it charges the fold for a while; the
## charge is lost, and starts again, whenever the drive is damaged, hacked or ionised, and it can't fold at all with
## its drive jammed or spent. The squad has that long to finish it, or to stop it by hitting the drive, which risks
## the drive: a ship destroyed with its drive damaged takes the drive with it.
const FOLD_TICKS := 240

func _tick_fold(ship: Ship) -> void:
	var drive := ship.system_by_id(squad.break_off_needs)
	var able: bool = not no_escape and drive != null and not drive.is_damaged() and drive.hacked_ticks <= 0 and drive.ion <= 0
	if not able or ship.hull >= ship.max_hull * squad.breaks_off_at:
		if ship.charging_escape:
			ship.charging_escape = false
			note("fold_stopped", {"ship": ship})
		ship.fold_ticks = 0
		return
	if not ship.charging_escape:
		ship.charging_escape = true
		ship.fold_ticks = 0
		note("enemy_charging_escape", {"ship": ship})
	ship.fold_ticks += 1
	ship.jump_charge = minf(0.99, float(ship.fold_ticks) / FOLD_TICKS)
	if ship.fold_ticks >= FOLD_TICKS:
		ship.escaped = true
		note("enemy_escaped", {"ship": ship})


## Every enemy ship of the fight, with the wrecks that reinforcements have replaced.
func all_enemy_ships() -> Array[Ship]:
	var list := enemy_ships()
	list.append_array(cleared)
	return list


## A lost enemy ship is replaced by the next one waiting, in the same place (heromedel, 2026-11-14: the rival's
## desperate squad "might even replace some of their losses with more powerful desperate Terrans").
func _tick_reinforcements() -> void:
	if reinforcements.is_empty() and _replacing == null:
		return
	if _replacing == null:
		for ship in ships:
			if ship.side == 1 and ship.destroyed:
				_replacing = ship
				_replace_at = tick_count + REINFORCE_DELAY_TICKS
				break
		return
	if tick_count < _replace_at:
		return
	var lost := _replacing
	_replacing = null
	if reinforcements.is_empty():
		return
	var arriving: Ship = reinforcements.pop_front()
	var centre := lost.world_position - Formation.hull_bounds(lost.design).get_center() if lost.facing_down else lost.world_position + Formation.hull_bounds(lost.design).get_center()
	arriving.facing_down = lost.facing_down
	arriving.world_position = centre + Formation.hull_bounds(arriving.design).get_center() if arriving.facing_down else centre - Formation.hull_bounds(arriving.design).get_center()
	ships.erase(lost)
	cleared.append(lost)
	ships.append(arriving)
	ai[arriving] = ShipAI.new(arriving, self)
	arriving.event_sink = note
	arriving.visitors.clear()
	arriving.begin_encounter()
	arriving.place_crew_at_stations()
	arriving.power_everything()
	note("reinforcement", {"ship": arriving, "replaces": lost})


func note(kind: String, data: Dictionary = {}) -> void:
	data["kind"] = kind
	data["tick"] = tick_count
	notes.append(data)


func player_ships() -> Array[Ship]:
	var list: Array[Ship] = []
	for ship in ships:
		if ship.side == 0:
			list.append(ship)
	return list


func enemy_ships() -> Array[Ship]:
	var list: Array[Ship] = []
	for ship in ships:
		if ship.side == 1:
			list.append(ship)
	return list


func living(side_index: int) -> Array[Ship]:
	var list: Array[Ship] = []
	for ship in ships:
		if ship.side == side_index and not ship.is_gone() and not ship.surrendered:
			list.append(ship)
	return list


## The hull points a side has left, over all its ships still in the fight.
func hull_points(side_index: int) -> float:
	var points := 0.0
	for ship in living(side_index):
		points += maxi(0, ship.hull)
	return points


## The hull damage a second a side's weapons could land as its systems stand now: each powered weapon's volley
## against the other side's shield layers and evasion, over its charge time. A captain weighs the fight with it.
func potential_damage(side_index: int) -> float:
	var foes := living(1 - side_index)
	if foes.is_empty():
		return 0.0
	var layers := 0.0
	var dodge := 0.0
	for foe in foes:
		layers += foe.max_shield_layers() + (1 if foe.supershield > 0 else 0)
		dodge += foe.evasion() / 100.0
	layers /= foes.size()
	dodge /= foes.size()
	var total := 0.0
	for ship in living(side_index):
		for slot in ship.weapons:
			if not slot.powered or slot.def.defensive or slot.def.type == "suit":
				continue
			var def := slot.def
			var volley := 0.0
			if def.ignores_shields():
				volley = def.shots * def.damage
			elif def.type == "beam":
				volley = maxf(0.0, def.damage - layers) * 2.0
			else:
				volley = maxf(0.0, def.shots - layers) * def.damage
			total += volley * (1.0 - dodge) / maxf(1.0, def.charge_ticks / 20.0)
	return total


func in_fight() -> bool:
	return fight_started and outcome.is_empty() and not living(1).is_empty()


# --- The tick -------------------------------------------------------------------------------------------------

func step() -> void:
	tick_count += 1
	var fighting := in_fight()
	_tick_hazard()
	for ship in ships:
		if ship.destroyed:
			ship.explosion_ticks += 1
			continue
		for member in ship.crew_present():
			CrewBrain.tick(member, self)
	_remove_the_dead()
	for ship in ships:
		ship.tick(fighting, rng)
		if not ship.destroyed and not ship.escaped:
			_tick_weapons(ship, fighting)
	if fighting and tick_count % 10 == 0:
		for ship in ai:
			if not ship.is_gone() and not ship.surrendered:
				ai[ship].think()
	_tick_reinforcements()
	_tick_break_off()
	_tick_late_allies()
	_tick_held_back()
	_tick_projectiles()
	_tick_bombs()
	_tick_beams()
	_tick_suits()
	_tick_eva()
	_remove_the_dead()      # again: a beam or a suit may have killed since the sweep above, and the fight may end this tick
	_check_crews()
	_check_outcome()


func _remove_the_dead() -> void:
	for ship in ships:
		for member in ship.crew:
			if not member.dead and not member.offline and member.health <= 0.0:
				if ship.holds_avatar(member):
					note("avatar_lost", {"ship": member.ship, "crew": member, "position": member.ship.design.cell_centre(member.cell)})
					ship.take_back_avatar(member)
					continue
				if ship.regrows(member):      # the Growth Organ regrows them (GDD 8S)
					note("avatar_lost", {"ship": member.ship, "crew": member, "position": member.ship.design.cell_centre(member.cell)})
					ship.take_back_growth(member)
					continue
				member.dead = true
				member.path.clear()
				note("crew_died", {"ship": member.ship, "crew": member, "position": member.ship.design.cell_centre(member.cell)})


func _check_crews() -> void:
	for ship in ships:
		if ship.is_gone():
			continue
		var anyone := false
		for member in ship.crew:
			if not member.dead:
				anyone = true
				break
		if not anyone:
			ship.crew_dead = true   # GDD 1F: a ship whose crew are all dead is gone; nobody keeps it
			note("crew_lost", {"ship": ship})


func _check_outcome() -> void:
	if not outcome.is_empty():
		return
	# A fight won the same moment the last ship jumps clear is won
	var beaten := fight_started and living(1).is_empty() and reinforcements.is_empty() and _replacing == null and enemy_ships().any(func(ship: Ship): return ship.destroyed or ship.crew_dead)
	if living(0).all(func(ship: Ship): return ship.is_mercenary()) and not (beaten and not jumped_out().is_empty()):
		# Ships of the squad's own that jumped out of the fight keep the run alive (GV 3N)
		if fight_started and jumped_out().any(func(ship: Ship): return not ship.is_mercenary()):
			outcome = "withdrew"
			leave_behind_away_crew()     # the ships that jumped clear are the squad now; crew still aboard the enemy are lost
			note("fight_over", {"outcome": outcome})
			return
		outcome = "lost"   # mercenaries fly with the squad but don't keep a run alive (GDD 7G)
		note("squad_lost")
		return
	if not fight_started:
		return
	var enemies_left := living(1)
	if enemies_left.is_empty() and (not reinforcements.is_empty() or _replacing != null) and enemy_ships().any(func(ship: Ship): return ship.destroyed):
		return      # more of them are on their way
	if enemies_left.is_empty():
		var any_fled := false
		var any_beaten := false
		var any_surrendered := false
		for ship in all_enemy_ships():
			any_fled = any_fled or ship.escaped
			any_beaten = any_beaten or ship.destroyed or ship.crew_dead
			any_surrendered = any_surrendered or ship.surrendered
		if any_beaten:
			outcome = "won"
		elif any_surrendered:
			outcome = "surrendered"
		else:
			outcome = "enemy_fled"
		_bring_boarders_home()
		bring_back_jumped_out()
		# A ship whose whole crew died aboard a ship that blew up under them is gone with them (GDD 1F), now and not
		# at the next fight. If that was the squad's last crew, the fight is lost, whatever became of the enemy.
		_check_crews()
		if living(0).all(func(ship: Ship): return ship.is_mercenary()):
			outcome = "lost"
			note("squad_lost")
			return
		note("fight_over", {"outcome": outcome})


# --- Jumping out of a fight (GV 3N; heromedel, 2026-11-14) -----------------------------------------------------
# A short jump inside the cluster needs only a charged drive: each ship jumps clear of the fight on its own. The long
# jump to another cluster is the squad's, by the map, and costs the squad a jump's Mawjig.

## Whether a ship of the squad can jump clear of the fight: its own drive charged.
func can_jump_out(ship: Ship) -> bool:
	return ship != null and ship.side == 0 and not ship.is_gone() and in_fight() and ship.jump_ready()


## The ship jumps clear of the fight. It waits there; its crew aboard other ships stay where they are.
func jump_out(ship: Ship) -> bool:
	if not can_jump_out(ship):
		return false
	ship.escaped = true
	ship.jump_charge = 0.0
	for slot in ship.weapons:
		slot.clear_target()
	note("jumped_out", {"ship": ship})
	return true


## The squad's ships that have jumped clear of this fight.
func jumped_out() -> Array[Ship]:
	var list: Array[Ship] = []
	for ship in ships:
		if ship.side == 0 and ship.escaped and not ship.destroyed and not ship.crew_dead and ship.late_ticks == 0:
			list.append(ship)
	return list


## The squad leaves with the ships that are clear: every ship still fighting is left behind and lost.
func abandon_the_rest() -> bool:
	if not in_fight() or jumped_out().is_empty():
		return false
	for ship in living(0):
		ship.hull = 0
		ship.destroyed = true
		note("left_behind", {"ship": ship})
	return true


## The ships that jumped out rejoin the squad: the fight is over, or the squad is leaving.
func bring_back_jumped_out() -> void:
	for ship in ships:
		if ship.side == 0 and ship.escaped:
			ship.escaped = false
			ship.late_ticks = 0


## When the squad jumps away, crew aboard other ships or out in battlesuits are left behind and lost, as in the
## genre.
func leave_behind_away_crew() -> void:
	bring_back_jumped_out()
	for ship in living(0):
		for member in ship.crew:
			# Crew aboard a squad-mate's ship jump with the squad; those aboard an enemy or outside in a suit are lost
			if not member.dead and not member.offline and (member.in_suit or (member.ship != ship and member.ship.side != ship.side)):
				member.dead = true
				note("crew_died", {"ship": ship, "crew": member, "position": Vector2.ZERO})
			elif member.ship != ship and not member.dead:
				_land(member, ship, member.station_room if member.station_room >= 0 else 0)
		ship.suit_out = false
	crossings.clear()
	suits = suits.filter(func(s): return s.side != 0)
	_check_crews()      # a ship that left its whole crew behind has nobody to fly it


## When a fight ends, crew still aboard other ships come home, unless the ship blew up under them. Enemy boarders
## whose own ship is gone have nowhere to go: they surrender, and may ask to join the winners (heromedel, 2026-10-31).
func _bring_boarders_home() -> void:
	for ship in ships:
		var surrendering: Array[CrewMember] = []
		for member in ship.crew:
			if member.dead or member.ship == ship:
				continue
			if member.ship.destroyed:
				member.dead = true
				note("crew_died", {"ship": member.ship, "crew": member, "position": Vector2.ZERO})
				continue
			if ship.side == 1 and ship.destroyed:
				surrendering.append(member)
				continue
			_land(member, ship, ship.system_by("teleporter").room if ship.system_by("teleporter") else ship.crew[0].station_room)
		for member in surrendering:
			member.ship.visitors.erase(member)
			ship.crew.erase(member)
			surrendered_boarders.append(member)
	_bring_those_outside_home()


## Battlesuits still flying and crew still crossing when the fight ends dock at their own ships. A pilot was left
## in their suit for good, able to do nothing in any later fight, when the last enemy fell while they were out.
func _bring_those_outside_home() -> void:
	for suit in suits:
		if not suit.gone:
			_suit_docks(suit)
			suit.home.evb_cooldown = 0      # the dock is ready again by the next fight (and a save does not keep the wait)
	suits.clear()
	for crossing in crossings:
		var member: CrewMember = crossing.member
		if member.dead:
			continue
		member.in_suit = false
		member.crossing = false
		member.eva_to = null
		if member.home.destroyed:
			member.dead = true
			note("crew_died", {"ship": member.home, "crew": member, "position": crossing.position})
			continue
		member.ship = member.home
		_land(member, member.home, member.station_room if member.station_room >= 0 else 0)
	crossings.clear()


# --- Weapons --------------------------------------------------------------------------------------------------

func _tick_weapons(ship: Ship, fighting: bool) -> void:
	for slot in ship.weapons:
		# Each weapon charges with the gunner at its own weapon system's console (GDD 8L)
		var weapons_system := ship.weapon_system_of(slot)
		var gunner: CrewMember = weapons_system.manned_by if weapons_system else null
		var rate := 1.0
		if gunner:
			rate += [0.1, 0.15, 0.2][gunner.skill_level("weapons")]
		slot.slide = move_toward(slot.slide, 1.0 if slot.powered else 0.0, 0.06)
		if slot.fired_flash > 0:
			slot.fired_flash -= 1
		var needed := slot.charge_needed(ship.tech)
		if slot.powered and not ship.is_cloaked():
			if fighting or slot.charge > 0.0:
				slot.charge = minf(needed * slot.def.charges, slot.charge + rate)     # a charge weapon stores several volleys
		elif not slot.powered:
			slot.charge = maxf(0.0, slot.charge - 3.0)
			slot.chain_count = 0
		# A chain weapon loses its run when it sits charged and silent
		if slot.def.chain and slot.chain_count > 0 and slot.charge >= needed and not slot.is_firing():
			slot.idle_ticks += 1
			if slot.idle_ticks > 60 or not fighting:
				slot.chain_count = 0
		else:
			slot.idle_ticks = 0
		if slot.is_firing():
			slot.shot_timer -= 1
			if slot.shot_timer <= 0:
				_fire_one_shot(ship, slot)
				slot.shots_left -= 1
				slot.shot_timer = WeaponSlot.SHOT_GAP_TICKS
			continue
		if not fighting or not slot.powered or slot.charge < needed or ship.is_cloaked():
			continue
		if slot.def.defensive and not slot.has_target():
			_defend(ship, slot)
			continue
		if slot.has_target():
			_start_volley(ship, slot, gunner)


func _start_volley(ship: Ship, slot: WeaponSlot, gunner: CrewMember) -> void:
	var volleys := maxi(1, slot.stored_volleys(ship.tech))      # a charge weapon fires all it holds
	if ship.side == 0 and wallet != null and not wallet.spend(slot.def.cost_per_volley * volleys):
		if not no_mawjig_warned:
			no_mawjig_warned = true
			note("no_mawjig", {"ship": ship})
		return
	slot.charge = 0.0
	if slot.def.chain:
		slot.chain_count = mini(3, slot.chain_count + 1)
	slot.volley_target_ship = slot.target_ship
	slot.volley_target_room = slot.target_room
	slot.volley_target_cell = slot.target_cell if slot.target_ship and slot.target_ship.room_at(slot.target_cell) >= 0 else _any_cell(slot.target_ship, slot.target_room)
	slot.volley_target_suit = slot.target_suit
	slot.fired_flash = 6
	if gunner and gunner.gain_xp("weapons", VOLLEY_XP):
		note("skill_up", {"crew": gunner, "skill": "weapons"})
	note("volley", {"ship": ship, "weapon": slot.def, "slot": slot})
	match slot.def.type:
		"beam":
			_start_beam(ship, slot)
		"flak":
			for shot in slot.def.shots * volleys:
				_fire_one_shot(ship, slot)
		_:
			slot.shots_left = slot.def.shots * volleys
			slot.shot_timer = 0
	if not slot.autofire:
		slot.clear_target()


func mount_world_position(ship: Ship, slot: WeaponSlot) -> Vector2:
	var mount := ship.design.mount_by_id(slot.mount_id)
	if mount.is_empty():
		return local_to_world(ship, ship.design.floor_rect().get_center())
	return local_to_world(ship, mount.position + mount.slide * 10.0 * slot.slide)


func _fire_one_shot(ship: Ship, slot: WeaponSlot) -> void:
	var weapon := slot.def
	var origin := mount_world_position(ship, slot)
	if slot.volley_target_suit != null:
		if slot.volley_target_suit.gone:
			return
		_launch(weapon, ship, null, Vector2i(999, 999), origin, slot.volley_target_suit.position, "laser", slot.volley_target_suit)
		return
	var target := slot.volley_target_ship
	if target == null or target.is_gone():
		return
	var cell := slot.volley_target_cell
	match weapon.type:
		"bomb":
			bombs.append({"weapon": weapon, "source": ship, "target": target, "cell": cell, "ticks": 14})
			note("bomb_away", {"ship": ship, "target": target, "room": target.room_at(cell)})
		"flak":
			# Flak scatters: each piece lands on a tile near the one aimed at
			var spread := Vector2(rng.randf_range(-45.0, 45.0), rng.randf_range(-45.0, 45.0))
			var landing := _tile_near(target, target.design.cell_centre(cell) + spread)
			var aim := local_to_world(target, target.design.cell_centre(landing))
			_launch(weapon, ship, target, landing, origin, aim, "flak")
		_:
			var aim := local_to_world(target, target.design.cell_centre(cell) + Vector2(rng.randf_range(-5, 5), rng.randf_range(-5, 5)))
			_launch(weapon, ship, target, cell, origin, aim, "missile" if weapon.type == "missile" else "laser")
	note("shot", {"ship": ship, "weapon": weapon, "position": origin})


## The ship's tile nearest a local point.
func _tile_near(ship: Ship, local: Vector2) -> Vector2i:
	var best := Vector2i(999, 999)
	var best_distance := INF
	for cell in ship.design.cell_room:
		var distance := ship.design.cell_centre(cell).distance_squared_to(local)
		if distance < best_distance:
			best_distance = distance
			best = cell
	return best


## Some tile of a room: its system console first, since that is what shooting a room is usually for.
func _any_cell(ship: Ship, room_index: int) -> Vector2i:
	if ship == null or room_index < 0 or room_index >= ship.rooms.size():
		return Vector2i(999, 999)
	var room := ship.rooms[room_index]
	if not room.systems.is_empty():
		return room.systems[rng.randi_range(0, room.systems.size() - 1)].cell
	return room.cells[rng.randi_range(0, room.cells.size() - 1)]


func _launch(weapon: WeaponDef, source: Ship, target: Ship, cell: Vector2i, origin: Vector2, aim: Vector2, kind: String, suit: Battlesuit = null) -> Projectile:
	var shot := Projectile.new()
	shot.weapon = weapon
	shot.source = source
	shot.target = target
	shot.target_cell = cell
	shot.target_room = target.room_at(cell) if target else -1
	shot.target_suit = suit
	shot.kind = kind
	shot.position = origin
	shot.previous_position = origin
	shot.aim_point = aim
	shot.side = source.side if source else 2
	shot.damage = weapon.damage if weapon else 1
	shot.colour = weapon.colour if weapon else Color("#c9b79c")
	var speed := weapon.projectile_speed if weapon else 500.0
	shot.velocity = (aim - origin).normalized() * speed / TICKS
	projectiles.append(shot)
	return shot


## A defensive weapon that is charged and not aimed shoots down the nearest missile, asteroid or battlesuit
## coming at its squad (Tentauri Defense Laser; Defensive special, ship-suggestions.md).
func _defend(ship: Ship, slot: WeaponSlot) -> void:
	var origin := mount_world_position(ship, slot)
	var best: Projectile = null
	var best_distance := 700.0 * 700.0
	for shot in projectiles:
		if not shot.can_be_shot_down() or shot.side == ship.side or shot.target == null or shot.target.side != ship.side or in_gap(shot.position):
			continue
		var distance := shot.position.distance_squared_to(origin)
		if distance < best_distance:
			best_distance = distance
			best = shot
	if best:
		slot.charge = 0.0
		slot.fired_flash = 6
		best.shot_down = true
		best.resolved = true
		var bolt := _launch(slot.def, ship, null, Vector2i(999, 999), origin, best.position, "defense")
		bolt.hunting = best
		note("shot_down", {"ship": ship, "position": best.position})
		return
	for suit in suits:
		if suit.gone or suit.side == ship.side or suit.target == null or suit.target.side != ship.side or in_gap(suit.position):
			continue
		if suit.position.distance_squared_to(origin) < 650.0 * 650.0:
			slot.charge = 0.0
			slot.fired_flash = 6
			_launch(slot.def, ship, null, Vector2i(999, 999), origin, suit.position, "laser", suit)
			return


# --- Shots in flight ------------------------------------------------------------------------------------------

func _tick_projectiles() -> void:
	var still_flying: Array[Projectile] = []
	for shot in projectiles:
		shot.previous_position = shot.position
		shot.life_ticks += 1
		if shot.kind == "defense":
			if shot.hunting:
				shot.velocity = (shot.hunting.position - shot.position).normalized() * shot.velocity.length()
				if shot.position.distance_to(shot.hunting.position) < shot.velocity.length() * 1.5:
					note("intercept", {"position": shot.hunting.position})
					shot.hunting.shot_down = true
					continue
			shot.position += shot.velocity
			if shot.life_ticks < 80:
				still_flying.append(shot)
			continue
		if shot.shot_down:
			continue
		shot.position += shot.velocity
		if shot.missed:
			if shot.life_ticks < 160:
				still_flying.append(shot)
			continue
		if shot.target_suit != null:
			if _resolve_suit_shot(shot):
				continue
			shot.aim_point = shot.target_suit.position
			shot.velocity = (shot.aim_point - shot.position).normalized() * shot.velocity.length()
			still_flying.append(shot)
			continue
		if shot.target == null or shot.target.destroyed:
			shot.missed = true
			still_flying.append(shot)
			continue
		if not shot.resolved and _inside_bubble(shot.target, shot.position):
			shot.resolved = true
			if not _resolve_at_bubble(shot):
				continue
		if shot.resolved and shot.position.distance_to(shot.aim_point) <= shot.velocity.length() * 1.2:
			_hit_tile(shot.target, shot.target_cell, shot.weapon, shot.position, shot.source)
			continue
		still_flying.append(shot)
	projectiles = still_flying


func _resolve_suit_shot(shot: Projectile) -> bool:
	var suit := shot.target_suit
	if suit.gone:
		shot.missed = true
		return false
	if shot.position.distance_to(suit.position) > 22.0:
		return false
	if rng.randf() < 0.6:
		_hit_suit(suit)
	else:
		note("miss", {"position": suit.position, "ship": null})
	return true


func _hit_suit(suit: Battlesuit) -> void:
	suit.hits_taken += 1
	if suit.hits_taken >= 2:
		suit.gone = true
		suit.pilot.dead = true
		suit.pilot.health = 0.0
		note("suit_destroyed", {"position": suit.position, "crew": suit.pilot})
	else:
		suit.stun_ticks = 40
		suit.state = "returning"
		note("suit_hit", {"position": suit.position})


## Decides what happens where a shot meets the target's shield bubble: a dodge, the Supershield, a shield
## layer, or nothing (it flies on into the room). Returns false when the shot ends here.
func _resolve_at_bubble(shot: Projectile) -> bool:
	var target := shot.target
	var dodge_chance := target.evasion()
	if rng.randi_range(1, 100) <= dodge_chance:
		shot.missed = true
		note("miss", {"ship": target, "position": shot.position})
		_reward_dodge(target, shot.kind)
		return true
	if target.supershield > 0:
		target.supershield = maxi(0, target.supershield - maxi(1, shot.damage))
		note("supershield_hit", {"ship": target, "position": shot.position})
		return false
	var blocked_by_shields := shot.kind in ["laser", "flak", "asteroid"]
	var pierce := shot.weapon.pierce if shot.weapon else 0
	if blocked_by_shields and target.shield_layers > pierce:
		target.shield_layers -= 1
		target.shield_progress = 0.0
		if shot.weapon and shot.weapon.ion > 0:
			target.system_by("shields").add_ion(shot.weapon.ion)
		note("shield_hit", {"ship": target, "position": shot.position})
		var shields := target.system_by("shields")
		if shields and shields.manned_by and shields.manned_by.gain_xp("shields", SHIELD_XP):
			note("skill_up", {"crew": shields.manned_by, "skill": "shields"})
		return false
	return true


func _reward_dodge(ship: Ship, kind: String) -> void:
	if kind == "asteroid" and not in_fight():
		return   # asteroid dodges count only during a fight (GDD 7H)
	if ship.is_cloaked():
		return   # a shot avoided while cloaked isn't a dodge
	for behaviour in ["piloting", "engines"]:
		var system := ship.system_by(behaviour)
		if system and system.manned_by and system.manned_by.gain_xp(behaviour, DODGE_XP):
			note("skill_up", {"crew": system.manned_by, "skill": behaviour})


func _inside_bubble(ship: Ship, world_point: Vector2) -> bool:
	var local := world_to_local(ship, world_point) - bubble_centre(ship)
	var radii := bubble_radii(ship)
	return (local.x * local.x) / (radii.x * radii.x) + (local.y * local.y) / (radii.y * radii.y) <= 1.0


func bubble_centre(ship: Ship) -> Vector2:
	return Formation.shield_shape(ship.design).centre


## The shield bubble's half-width and half-height: it wraps the whole hull.
func bubble_radii(ship: Ship) -> Vector2:
	return Formation.shield_shape(ship.design).radii


# --- Hits -----------------------------------------------------------------------------------------------------

## A shot or bomb landing on one tile (heromedel, 2026-10-31: the system and the tile are hit, not the whole room):
## the hull takes the damage; the system is damaged only when its console is on that tile; crew standing on the
## tile are hurt or stunned; fire and breaches start on that tile. `hull` is false for the later tiles of a beam's
## sweep through a room it already cut.
func _hit_tile(target: Ship, cell: Vector2i, weapon: WeaponDef, world_point: Vector2, source: Ship, hull: bool = true) -> void:
	var room_index := target.room_at(cell)
	if target.destroyed or room_index < 0:
		return
	var room := target.rooms[room_index]
	var damage := weapon.damage if weapon else 1
	var hull_damage := 0
	if hull:
		hull_damage = damage * (2 if weapon and weapon.hull_bonus and room.systems.is_empty() else 1)
		target.damage_hull(hull_damage)
	var system := _system_on(target, cell)
	if damage > 0 and system:
		target.damage_system(system, damage)
	var crew_hurt := (weapon.crew_damage if weapon else 15) * damage + (weapon.crew_flat if weapon else 0)
	var caught: Array[CrewMember] = target.crew_in_room(room_index) if weapon and weapon.whole_room else target.crew_on_tile(cell)
	for member in caught:
		member.health -= crew_hurt
		if weapon and weapon.stun_ticks > 0:
			member.stun_ticks = maxi(member.stun_ticks, weapon.stun_ticks)
	if weapon:
		if weapon.fire_chance > 0 and rng.randi_range(1, 100) <= weapon.fire_chance:
			target.start_fire(cell)
		if weapon.breach_chance > 0 and rng.randi_range(1, 100) <= weapon.breach_chance:
			target.breach(cell)
		if weapon.ion > 0 and system:
			system.add_ion(weapon.ion)
		if weapon.spores and system and system.behaviour != "power_core":
			system.spored = true
			system.spore_progress = 0.0
		if weapon.conduit_chance > 0 and rng.randi_range(1, 100) <= weapon.conduit_chance:
			target.break_conduit_at(cell, room_index, rng)
		if weapon.infection_chance > 0 and rng.randi_range(1, 100) <= weapon.infection_chance:
			room.infection = maxf(room.infection, 30.0)
			note("infected", {"ship": target, "room": room_index})
	if weapon and weapon.lockdown_ticks > 0:
		for door in target.doors:
			if target.room_at(door.cell_a) == room_index or (not door.to_space and target.room_at(door.cell_b) == room_index):
				door.locked_ticks = weapon.lockdown_ticks
	if weapon and weapon.heal > 0 and source != null:
		for member in target.crew_in_room(room_index, source.side):      # the owner's boarders in that room
			member.health = minf(member.max_health, member.health + weapon.heal)
	note("hit", {"ship": target, "room": room_index, "cell": cell, "damage": hull_damage, "position": world_point, "weapon": weapon, "source": source})


## The system whose console stands on a tile, if any.
func _system_on(ship: Ship, cell: Vector2i) -> ShipSystem:
	for system in ship.systems:
		if system.cell == cell:
			return system
	return null


## A healing or repair bomb lands where its owner's side stands: crew of that side in the room are healed, and the
## system on the tile is repaired. On an enemy ship only the healing applies (the owner's boarders there).
func _help_tile(target: Ship, cell: Vector2i, weapon: WeaponDef, world_point: Vector2, source: Ship) -> void:
	var room_index := target.room_at(cell)
	if room_index < 0 or weapon == null:
		return
	if weapon.heal > 0:
		for member in target.crew_in_room(room_index, source.side):
			member.health = minf(member.max_health, member.health + weapon.heal)
	if weapon.repair > 0 and target.side == source.side:
		for system in target.rooms[room_index].systems:
			if system.cell == cell and system.damage > 0:
				system.damage = maxi(0, system.damage - weapon.repair)
				target.settle_power()
	note("helped", {"ship": target, "room": room_index, "cell": cell, "position": world_point, "weapon": weapon, "source": source})


func _tick_bombs() -> void:
	var waiting: Array = []
	for bomb in bombs:
		bomb.ticks -= 1
		if bomb.ticks > 0:
			waiting.append(bomb)
			continue
		var target: Ship = bomb.target
		if target.is_gone():
			continue
		var point := local_to_world(target, target.design.cell_centre(bomb.cell))
		var source: Ship = bomb.source
		if source != null and source.side == target.side:
			_help_tile(target, bomb.cell, bomb.weapon, point, source)      # a healing or repair bomb on the squad's own ship
			continue
		if rng.randi_range(1, 100) <= target.evasion():
			note("miss", {"ship": target, "position": point})
			continue
		if target.supershield > 0:
			target.supershield = maxi(0, target.supershield - 1)
			note("supershield_hit", {"ship": target, "position": point})
			continue
		_hit_tile(target, bomb.cell, bomb.weapon, point, bomb.source)
	bombs = waiting


# --- Beams ----------------------------------------------------------------------------------------------------

func _start_beam(ship: Ship, slot: WeaponSlot) -> void:
	var target := slot.volley_target_ship
	if target == null or target.is_gone():
		return
	var start_local := slot.beam_start
	var end_local := slot.beam_end
	if start_local == end_local:
		var centre := target.rooms[slot.volley_target_room].centre_local(target.design)
		start_local = centre
		end_local = centre + Vector2(slot.def.beam_length, 0)
	beams.append({"weapon": slot.def, "source": ship, "slot": slot, "target": target, "start": start_local, "end": end_local,
			"ticks": 0, "total": 24, "rooms_hit": [], "tiles_hit": [], "blocked": false})


func _tick_beams() -> void:
	var still: Array = []
	for beam in beams:
		beam.ticks += 1
		var target: Ship = beam.target
		if target.destroyed:
			continue
		var weapon: WeaponDef = beam.weapon
		# Beams vs Shields (GDD 8Q). Penetrate, the genre's: each layer cuts the beam's damage by one. Hit: each
		# tile the beam crosses takes down one layer instead, and once the layers are gone the tiles after it take
		# the beam's full damage; a beam of no damage still takes a layer a tile.
		var hits_shields: bool = Settings.get_value("beams_vs_shields", "Penetrate (Classic)") != "Penetrate (Classic)"
		var shielded := weapon.damage if hits_shields else maxi(0, weapon.damage - target.shield_layers)
		var anti_crew: bool = weapon.damage == 0 and weapon.crew_flat > 0      # passes shields, as the genre's anti-crew beam does
		if target.supershield > 0:
			if beam.ticks == 1:
				target.supershield = maxi(0, target.supershield - weapon.damage)
				note("supershield_hit", {"ship": target, "position": local_to_world(target, beam.start)})
			beam.blocked = true
		elif shielded <= 0 and not hits_shields and not anti_crew:
			beam.blocked = true
		var t: float = float(beam.ticks) / beam.total
		var sweep_point: Vector2 = beam.start.lerp(beam.end, clampf(t, 0.0, 1.0))
		beam["point"] = sweep_point
		if not beam.blocked:
			var cell := Vector2i(floor((sweep_point - target.design.cell_offset) / ShipDesign.TILE))
			var room_index := target.room_at(cell)
			if room_index >= 0 and not beam.tiles_hit.has(cell):
				# A beam cuts every tile it crosses; the hull takes its damage once per room swept
				beam.tiles_hit.append(cell)
				if hits_shields and target.shield_layers > 0:
					target.shield_layers -= 1
					target.shield_progress = 0.0
					note("shield_hit", {"ship": target, "position": local_to_world(target, sweep_point)})
					if beam.ticks < beam.total + 6:
						still.append(beam)
					continue
				var first_in_room: bool = not beam.rooms_hit.has(room_index)
				if first_in_room:
					beam.rooms_hit.append(room_index)
				var applied := WeaponDef.new()
				applied.damage = shielded
				applied.hull_bonus = weapon.hull_bonus
				applied.fire_chance = weapon.fire_chance
				applied.breach_chance = weapon.breach_chance
				applied.crew_damage = weapon.crew_damage
				applied.crew_flat = weapon.crew_flat
				applied.colour = weapon.colour
				_hit_tile(target, cell, applied, local_to_world(target, sweep_point), beam.source, first_in_room)
		if beam.ticks < beam.total + 6:
			still.append(beam)
	beams = still


# --- Battlesuits ----------------------------------------------------------------------------------------------

func launch_suit(ship: Ship, target: Ship, target_room: int = -1) -> bool:
	var dock := ship.system_by("evb_dock")
	if dock == null or ship.system_power(dock) <= 0 or ship.evb_cooldown > 0 or ship.suits.is_empty() or ship.suit_out:
		return false
	if target == null or target.is_gone():
		return false
	var pilot: CrewMember = null
	for member in ship.crew_in_room(dock.room, ship.side):
		if member.home == ship and member.can_act() and not member.is_moving() and member.race.id != "azurethea":
			pilot = member
			break
	if pilot == null:
		return false
	var suit_def := Library.weapon(ship.suits[0])
	if suit_def == null:
		return false
	if ship.side == 0 and wallet != null and not wallet.spend(suit_def.cost_per_volley):
		note("no_mawjig", {"ship": ship})
		return false
	var suit := Battlesuit.new()
	suit.def = suit_def
	suit.pilot = pilot
	suit.home = ship
	suit.target = target
	suit.target_room = target_room
	suit.side = ship.side
	suit.oxygen_ticks = (suit_def.suit_oxygen_ticks + 100 * maxi(0, ship.system_power(dock) - 2)) * SUIT_AIR_SCALE
	suit.position = local_to_world(ship, ship.design.cell_centre(dock.cell))
	suit.previous_position = suit.position
	suit.orbit_angle = rng.randf() * TAU
	pilot.in_suit = true
	pilot.path.clear()
	ship.suit_out = true
	ship.suits.append(ship.suits.pop_front())      # a dock with several kinds of suit sends them out in turn
	suits.append(suit)
	note("suit_launched", {"ship": ship, "position": suit.position})
	return true


func _tick_suits() -> void:
	var kept: Array[Battlesuit] = []
	for suit in suits:
		if suit.gone:
			suit.home.suit_out = false
			continue
		suit.previous_position = suit.position
		suit.oxygen_ticks -= 1
		if suit.oxygen_ticks <= 0:
			suit.pilot.health -= Ship.SUFFOCATION_PER_TICK
			if suit.pilot.health <= 0.0:
				suit.pilot.dead = true
				suit.gone = true
				suit.home.suit_out = false
				note("crew_died", {"ship": suit.home, "crew": suit.pilot, "position": Vector2.ZERO})
				continue
		if suit.stun_ticks > 0:
			suit.stun_ticks -= 1
			kept.append(suit)
			continue
		var home_point := local_to_world(suit.home, suit.home.design.cell_centre(suit.home.system_by("evb_dock").cell)) if suit.home.system_by("evb_dock") else suit.home.world_position
		var heading_home_ticks := _suit_ticks_to(suit.position, home_point) + 40.0
		if suit.state != "returning" and (suit.target == null or suit.target.is_gone() or suit.oxygen_ticks < heading_home_ticks or suit.is_damaged()):
			suit.state = "returning"
		match suit.state:
			"outbound", "attacking":
				suit.orbit_angle += 0.012
				var radii := bubble_radii(suit.target) * 1.12
				var orbit_point := local_to_world(suit.target, bubble_centre(suit.target) + Vector2(cos(suit.orbit_angle) * radii.x, sin(suit.orbit_angle) * radii.y))
				suit.position = suit.position.move_toward(orbit_point, SUIT_SPEED)
				if suit.state == "outbound" and suit.position.distance_to(orbit_point) < 30.0:
					suit.state = "attacking"
				if suit.state == "attacking":
					suit.shot_timer -= 1
					if suit.shot_timer <= 0:
						suit.shot_timer = suit.def.suit_shot_ticks
						var cell := _any_cell(suit.target, _suit_target_room(suit))
						var aim := local_to_world(suit.target, suit.target.design.cell_centre(cell))
						var shot := _launch(suit.def, suit.home, suit.target, cell, suit.position, aim, "laser")
						shot.kind = "laser"
						note("shot", {"ship": suit.home, "weapon": suit.def, "position": suit.position})
				kept.append(suit)
			"returning":
				suit.position = suit.position.move_toward(home_point, SUIT_SPEED)
				if suit.position.distance_to(home_point) < 10.0 or suit.home.destroyed:
					_suit_docks(suit)
					continue
				kept.append(suit)
	suits = kept


## How long a battlesuit takes to fly between two points: the real distance at its speed.
func _suit_ticks_to(from: Vector2, to: Vector2) -> float:
	return from.distance_to(to) / SUIT_SPEED


func _suit_target_room(suit: Battlesuit) -> int:
	var shields := suit.target.system_by("shields")
	if suit.target_room >= 0:
		return suit.target_room
	if shields:
		return shields.room
	return rng.randi_range(0, suit.target.rooms.size() - 1)


func _suit_docks(suit: Battlesuit) -> void:
	suit.gone = true
	suit.home.suit_out = false
	suit.home.evb_cooldown = 160
	if suit.home.destroyed:
		suit.pilot.dead = true
		return
	if suit.home.side == 0 and wallet:
		wallet.earn(SUIT_RETURN_REFUND)
	var dock := suit.home.system_by("evb_dock")
	suit.pilot.in_suit = false
	suit.pilot.ship = suit.home
	var cell := suit.home.free_cell_in_room(dock.room if dock else 0, suit.pilot.side, suit.pilot)
	suit.pilot.cell = cell
	suit.pilot.destination = cell
	suit.pilot.position = suit.home.design.cell_centre(cell)
	note("suit_docked", {"ship": suit.home})


# --- Teleporter and cloaking ----------------------------------------------------------------------------------

func can_teleport(ship: Ship) -> bool:
	var teleporter := ship.system_by("teleporter")
	return teleporter != null and ship.system_power(teleporter) > 0 and ship.teleporter_cooldown <= 0


## Sends the crew standing in the teleporter room to a room on another ship. A Supershield blocks it.
func send_boarders(ship: Ship, target: Ship, room_index: int) -> bool:
	if not can_teleport(ship) or target == null or target.is_gone() or target.supershield > 0:
		return false
	var teleporter := ship.system_by("teleporter")
	var party: Array[CrewMember] = []
	for member in ship.crew_in_room(teleporter.room, ship.side):
		if member.home == ship and member.can_act() and party.size() < 4:
			party.append(member)
	if party.is_empty():
		return false
	for member in party:
		_land(member, target, room_index)
	ship.teleporter_cooldown = Ship.TELEPORTER_COOLDOWN_TICKS[mini(ship.system_power(teleporter), 3)]
	note("teleported", {"ship": ship, "target": target, "count": party.size()})
	return true


func recall_boarders(ship: Ship) -> bool:
	if not can_teleport(ship):
		return false
	var teleporter := ship.system_by("teleporter")
	var any := false
	for member in ship.crew:
		if not member.dead and not member.offline and member.ship != ship and not member.in_suit:
			_land(member, ship, teleporter.room)
			any = true
	if any:
		ship.teleporter_cooldown = Ship.TELEPORTER_COOLDOWN_TICKS[mini(ship.system_power(teleporter), 3)]
		note("teleported", {"ship": ship, "target": ship, "count": 0})
	return any


func _land(member: CrewMember, ship: Ship, room_index: int) -> void:
	if member.ship != member.home:
		member.ship.visitors.erase(member)
	member.ship = ship
	if ship != member.home and not ship.visitors.has(member):
		ship.visitors.append(member)
	member.path.clear()
	var cell := ship.landing_cell(room_index, member)
	member.cell = cell
	member.destination = cell
	member.position = ship.design.cell_centre(cell)
	member.previous_position = member.position
	member.melee_with = null
	member.teleporting_ticks = TELEPORT_TICKS


func cloak(ship: Ship) -> bool:
	var system := ship.system_by("cloaking")
	if system == null or ship.system_power(system) <= 0 or ship.cloak_ticks > 0 or ship.cloak_cooldown > 0:
		return false
	ship.cloak_ticks = [100, 100, 200, 300][mini(ship.system_power(system), 3)]
	note("cloaked", {"ship": ship})
	return true


# --- The EVA Dock (GDD 8R) ------------------------------------------------------------------------------------
# A crew member of a ship with an EVA Dock walks to an airlock, crosses to another ship in a suit and steps in at
# one of its airlocks: a squad-mate's, to help there, or an enemy's, to board it. The crossing takes the real
# distance at a suit's speed, and uses the suit's air; the dock's level only adds air. Out of air, they lose health
# until they arrive. They come home the same way. Ships don't aim at a crew member in a suit (heromedel, 2026-11-13).
# How it works in detail is an Ai-Generated-Proposal: any number may be out, suits are kept, and the air refills
# aboard their own squad's ships.

const EVA_AIR_TICKS := [500, 500, 800, 1100]     # 25, 40 or 55 s by the dock's power

var crossings: Array = []     # {member, to, cell, position, previous_position}: crew out between ships


func can_eva(member: CrewMember) -> bool:
	var dock := member.home.system_by("eva_dock") if member.home else null
	return dock != null and not member.home.is_gone() and member.home.system_power(dock) > 0 and member.is_active() and member.mind_ticks <= 0


## Sends a crew member across to another ship: they walk to an airlock of the ship they are on, then cross.
func order_eva(member: CrewMember, target: Ship) -> bool:
	if not can_eva(member) or target == null or target.is_gone() or target == member.ship or target.supershield > 0:
		return false
	var gate := _eva_gate(member)
	if gate == Ship.NO_CELL or _airlock_nearest(target, member.ship.world_position) == Ship.NO_CELL:
		return false
	if not CrewBrain.walk_to(member, gate, member.side == 0):
		return false
	member.eva_to = target
	return true


## The airlock a crew member leaves by: aboard their own ship, the dock's; aboard another, the nearest.
func _eva_gate(member: CrewMember) -> Vector2i:
	var ship := member.ship
	if ship == member.home:
		var dock := ship.system_by("eva_dock")
		for door in ship.doors:
			if door.to_space and (door.cell_a == dock.cell or ship.room_at(door.cell_a) == dock.room):
				return door.cell_a
	return _airlock_nearest(ship, local_to_world(ship, ship.design.cell_centre(member.cell)))


func _airlock_nearest(ship: Ship, world_point: Vector2) -> Vector2i:
	var best := Ship.NO_CELL
	var best_distance := INF
	for door in ship.doors:
		if not door.to_space:
			continue
		var distance := world_point.distance_to(local_to_world(ship, ship.design.cell_centre(door.cell_a)))
		if distance < best_distance:
			best_distance = distance
			best = door.cell_a
	return best


func _tick_eva() -> void:
	# Those who have reached their airlock step out
	for ship in ships:
		for member in ship.crew_present():
			if member.eva_to == null or not member.path.is_empty() or member.teleporting_ticks > 0:
				continue
			var target := member.eva_to
			member.eva_to = null
			var at_airlock := ship.doors.any(func(door: ShipDoor): return door.to_space and door.cell_a == member.cell)
			if not at_airlock or target.is_gone() or not can_eva(member):
				continue
			if ship.side == member.side:
				member.eva_air = EVA_AIR_TICKS[clampi(member.home.system_power(member.home.system_by("eva_dock")), 0, 3)]
			var from := local_to_world(ship, ship.design.cell_centre(member.cell))
			if ship != member.home:
				ship.visitors.erase(member)
			member.in_suit = true
			member.crossing = true
			member.melee_with = null
			member.aim_at = null
			crossings.append({"member": member, "to": target, "cell": _airlock_nearest(target, from), "position": from, "previous_position": from})
			note("eva_out", {"ship": ship, "crew": member, "position": from})
	# Those outside fly on
	var still: Array = []
	for crossing in crossings:
		var member: CrewMember = crossing.member
		if member.dead:
			continue
		var target: Ship = crossing.to
		if target.is_gone():
			# Nowhere to go: back to their own ship, if it is still there
			if member.home.is_gone():
				member.dead = true
				note("crew_died", {"ship": member.home, "crew": member, "position": crossing.position})
				continue
			crossing.to = member.home
			crossing.cell = _airlock_nearest(member.home, crossing.position)
			target = member.home
		member.eva_air -= 1
		if member.eva_air <= 0:
			member.health -= Ship.SUFFOCATION_PER_TICK
			if member.health <= 0.0:
				if member.home.holds_avatar(member):
					member.in_suit = false
					member.crossing = false
					member.ship = member.home
					member.home.take_back_avatar(member)
				elif member.home.regrows(member):
					member.in_suit = false
					member.crossing = false
					member.ship = member.home
					member.home.take_back_growth(member)
				else:
					member.dead = true
					note("crew_died", {"ship": member.home, "crew": member, "position": crossing.position})
				continue
		var goal := local_to_world(target, target.design.cell_centre(crossing.cell))
		crossing.previous_position = crossing.position
		crossing.position = (crossing.position as Vector2).move_toward(goal, SUIT_SPEED)
		if (crossing.position as Vector2).distance_to(goal) > 1.0:
			still.append(crossing)
			continue
		member.in_suit = false
		member.crossing = false
		member.ship = member.home      # _land moves them from where they last stood
		_land(member, target, target.room_at(crossing.cell))
		note("eva_in", {"ship": target, "crew": member, "position": goal})
	crossings = still


# --- Hacking and Mind Control ---------------------------------------------------------------------------------
# The genre's two systems. Timings are the genre's (4, 7, 10 s a pulse; 14, 20, 28 s of control; 20 s to ready
# again). The Mawjig a use costs is Infall: Eco's (2026-11-14, Ai-Generated-Proposal).

const HACK_PULSE_TICKS := [0, 80, 140, 200]
const HACK_COOLDOWN_TICKS := 400
const HACK_COST := 4
const MIND_TICKS := [0, 280, 400, 560]
const MIND_COOLDOWN_TICKS := 400
const MIND_COST := 8


func can_use_battery(ship: Ship) -> bool:
	var battery := ship.system_by("battery")
	return battery != null and not battery.is_broken() and ship.battery_ticks <= 0 and ship.battery_cooldown <= 0


func use_battery(ship: Ship) -> bool:
	if not can_use_battery(ship):
		return false
	ship.battery_ticks = Ship.BATTERY_TICKS
	note("battery_on", {"ship": ship})
	return true


func can_hack(ship: Ship) -> bool:
	var hacking := ship.hacker()
	return hacking != null and ship.system_power(hacking) > 0 and ship.hack_cooldown <= 0


## Latches the ship's probe onto one system of an enemy ship. It holds there for the rest of the fight.
func attach_hack(ship: Ship, target: Ship, system: ShipSystem) -> bool:
	var hacking := ship.hacker()
	if hacking == null or ship.system_power(hacking) <= 0 or ship.hack_system != null:
		return false
	if target == null or system == null or target.is_gone() or target.side == ship.side or target.supershield > 0 or not target.systems.has(system):
		return false
	ship.hack_target = target
	ship.hack_system = system
	note("hack_attached", {"ship": ship, "target": target, "system": system})
	return true


## One pulse: the held system is shut down for a few seconds, longer at a higher level.
func pulse_hack(ship: Ship) -> bool:
	if not can_hack(ship) or ship.hack_system == null or ship.hack_target == null or ship.hack_target.is_gone():
		return false
	if ship.side == 0 and wallet != null and not wallet.spend(HACK_COST):
		return false
	var pulse: int = HACK_PULSE_TICKS[clampi(ship.system_power(ship.hacker()), 1, 3)]
	ship.hack_system.hacked_ticks = pulse
	ship.hack_cooldown = pulse + HACK_COOLDOWN_TICKS
	note("hack_pulse", {"ship": ship, "target": ship.hack_target, "system": ship.hack_system})
	return true


## A Lymph Gland tends a room of its own ship (GDD 8S).
func can_tend(ship: Ship) -> bool:
	var gland := ship.system_by("lymph_gland")
	return gland != null and ship.system_power(gland) > 0 and ship.lymph_cooldown <= 0


func tend_room(ship: Ship, room_index: int) -> bool:
	if not can_tend(ship) or room_index < 0 or room_index >= ship.rooms.size():
		return false
	if not ship.tend_room(room_index):       # tending its own rooms is free, like a Medbay (Infall: Eco, F19)
		return false
	note("room_tended", {"ship": ship, "room": room_index})
	return true


func can_mind_control(ship: Ship) -> bool:
	var mind := ship.system_by("mind_control")
	return mind != null and ship.system_power(mind) > 0 and ship.mind_cooldown <= 0


## Takes over one crew member of the other side, aboard any ship, until it wears off.
func mind_control(ship: Ship, member: CrewMember) -> bool:
	if not can_mind_control(ship) or member == null or member.dead or member.in_suit or member.mind_ticks > 0 or member.side == ship.side:
		return false
	if member.ship == null or member.ship.is_gone() or (member.ship != ship and member.ship.supershield > 0):
		return false
	if ship.side == 0 and wallet != null and not wallet.spend(MIND_COST):
		return false
	var held: int = MIND_TICKS[clampi(ship.system_power(ship.system_by("mind_control")), 1, 3)]
	member.mind_ticks = held
	member.side = ship.side
	member.melee_with = null
	member.aim_at = null
	member.path.clear()
	ship.mind_cooldown = held + MIND_COOLDOWN_TICKS
	note("mind_controlled", {"ship": ship, "crew": member})
	return true


# --- Hazards --------------------------------------------------------------------------------------------------

func _tick_hazard() -> void:
	# Set every tick, hazard or not, so a storm's penalty ends when the squad leaves it
	for ship in ships:
		var stormed := ship.reactor_penalty > 0 or ship.core_capacity_penalty > 0
		if hazard == "ion_storm" and not stormed:
			ship.power_before_storm = ship.power_snapshot()
		ship.reactor_penalty = ship.reactor_level / 2 if hazard == "ion_storm" else 0
		ship.core_capacity_penalty = 2 if hazard == "ion_storm" else 0
		if stormed and hazard != "ion_storm":
			ship.restore_power(ship.power_before_storm)   # out of the storm: the power it took comes back
	if hazard.is_empty():
		return
	hazard_timer -= 1
	if hazard_timer > 0:
		return
	var targets: Array[Ship] = []
	for ship in ships:
		if not ship.is_gone():
			targets.append(ship)
	if targets.is_empty():
		return
	match hazard:
		"asteroids":
			hazard_timer = rng.randi_range(120, 260)
			var target := targets[rng.randi_range(0, targets.size() - 1)]
			var room := target.rooms[rng.randi_range(0, target.rooms.size() - 1)]
			var cell: Vector2i = room.cells[rng.randi_range(0, room.cells.size() - 1)]
			var aim := local_to_world(target, target.design.cell_centre(cell))
			var origin := aim + Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-0.3, 0.3)).normalized() * 1500.0
			var rock := _launch(null, null, target, cell, origin, aim, "asteroid")
			rock.velocity = (aim - origin).normalized() * 380.0 / TICKS
			rock.damage = 1
			rock.side = 2
		"sun":
			hazard_timer = 560
			note("flare")
			for ship in targets:
				for count in 2:
					var room := ship.rooms[rng.randi_range(0, ship.rooms.size() - 1)]
					ship.start_fire(room.cells[rng.randi_range(0, room.cells.size() - 1)])
		"collapse_edge":
			hazard_timer = 320
			var victim := targets[rng.randi_range(0, targets.size() - 1)]
			victim.damage_hull(1)
			note("shear", {"ship": victim})
		_:
			hazard_timer = 999999


# --- Geometry -------------------------------------------------------------------------------------------------

## The ship whose shield bubble holds a world point, if any.
func ship_under(world_point: Vector2) -> Ship:
	for ship in ships:
		if not ship.is_gone() and _inside_bubble(ship, world_point):
			return ship
	return null


## Whether a point is in the squeezed part of the gap: drawn in the bar, not full size.
func in_gap(world_point: Vector2) -> bool:
	return absf(world_point.y) < _squeezed_half()


func _squeezed_half() -> float:
	return maxf(0.0, gap * 0.5 - GAP_MARGIN)


## Half the bar's depth in the view.
func bar_half() -> float:
	return _squeezed_half() / BAR_SCALE


## Where a real point is drawn in the players' views: unchanged by each squad, squeezed 1:10 across the gap.
func to_view(world_point: Vector2) -> Vector2:
	var half := _squeezed_half()
	var y := world_point.y
	if absf(y) <= half:
		return Vector2(world_point.x, y / BAR_SCALE)
	return Vector2(world_point.x, signf(y) * (absf(y) - half + half / BAR_SCALE))


## The real point drawn at a place in the view.
func to_real(view_point: Vector2) -> Vector2:
	var half := _squeezed_half()
	var bar := half / BAR_SCALE
	var y := view_point.y
	if absf(y) <= bar:
		return Vector2(view_point.x, y * BAR_SCALE)
	return Vector2(view_point.x, signf(y) * (absf(y) - bar + half))


## Seconds a shot at a speed (pixels a second) takes to cross the gap.
func crossing_seconds(speed: float) -> float:
	return gap / maxf(1.0, speed)


func local_to_world(ship: Ship, local: Vector2) -> Vector2:
	return ship.world_position + (-local if ship.facing_down else local)


func world_to_local(ship: Ship, world: Vector2) -> Vector2:
	var offset := world - ship.world_position
	return -offset if ship.facing_down else offset


func can_squad_jump() -> bool:
	for ship in living(0):
		if not ship.jump_ready():
			return false
	return true


func squad_jump_charge() -> float:
	var lowest := 1.0
	for ship in living(0):
		lowest = minf(lowest, ship.jump_charge)
	return lowest
