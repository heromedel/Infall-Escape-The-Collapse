class_name Refit
extends RefCounted
## The squad's refits as orders (GV 4C): buying and selling at a store, upgrades, fitting weapons and moving crew.
## The store and the ship screen give these orders; every machine plays them here, so the run stays the same
## everywhere. Ships are named by their place in the squad, crew by their place in their ship's crew.

const INSTALLABLE := ["medbay", "doors", "sensors", "crew-teleporter", "cloaking", "supershield", "evb-dock", "shields", "life-support", "hacking", "mind-control", "backup-battery", "eva-dock", "weapons", "lymph-gland"]
const RACE_OWN := {"senti": {"hacking": "intrusion-array", "shields": "shield-projector", "medbay": "aaa"}, "azurethea": {"mind-control": "pheromone-gland"}}   # a race's own make of a system


static func apply(run: RunState, order: Dictionary) -> void:
	var ship: Ship = run.squad[int(order.sq)] if order.has("sq") and int(order.sq) >= 0 and int(order.sq) < run.squad.size() else null
	# Buying at a store the Mecha or the Senti hold is a deal with them (start unlocks, Profile.DEEDS)
	if String(order.op).begins_with("buy_"):
		var cluster := run.cluster()
		var keeper: String = cluster.race if String(cluster.get("occupier", "")) == "" else cluster.occupier
		var deed: String = {"mecha": "deal_mecha", "senti": "record_senti"}.get(keeper, "")
		if deed != "":
			Profile.unlock(deed)
	match String(order.op):
		"repair":
			var per_point := repair_price(run)
			for count in int(order.points):
				var target: Ship = null
				for each in run.living_ships():
					if each.hull < each.max_hull and (target == null or float(each.hull) / each.max_hull < float(target.hull) / target.max_hull):
						target = each
				if target == null or not run.spend(per_point):
					break
				target.repair_hull(1)
		"buy_weapon":
			var def := Library.weapon(order.id)
			if def and ship and run.spend(int(order.price)):
				ensure_stock(run)
				run.cluster().store_stock.sold.append("weapon:" + def.id)
				if not ShipOutfitter.fit_weapon(ship, def):
					run.cargo.append(def.id)
				run.log_book.write("bought", {"weapon": def.id, "price": order.price}, "Bought %s for %s." % [def.display_name(), Mawjig.format(int(order.price))])
		"buy_crew":
			var race := Library.race(order.race)
			var target: Ship = null
			for each in ([ship] if ship else []) + run.living_ships():
				if race and can_host(each, race):
					target = each
					break
			ensure_stock(run)
			var member := crew_for_sale(run, int(order.index))
			if race and member and target and run.spend(int(order.price)):
				run.cluster().store_stock.sold.append("crew:%d" % int(order.index))
				target.add_crew(member)
				target.assign_stations()
				run.log_book.write("hired", {"race": race.id, "name": member.name}, "%s joined the %s." % [member.name, target.name])
		"buy_system":
			var def := Library.system(order.id)
			if def and ship and ShipOutfitter.install_refusal(ship, def, int(order.room)).is_empty() and run.spend(int(order.price)):
				ensure_stock(run)
				var installed := ShipOutfitter.install_system(ship, def, int(order.room))
				installed.make = run.cluster().race if run.cluster().race != "" else "terran"     # the store's own make
				if def.behaviour == "weapons":
					label_weapon_systems(ship)
				run.cluster().store_stock.sold.append("system:" + def.id)
				run.log_book.write("installed", {"system": def.id, "room": order.room}, "Installed %s on the %s." % [def.name, ship.name])
		"buy_ship":
			var design := Library.ship(order.id)
			if design and run.living_ships().size() < EventRunner.MAX_SQUAD and run.spend(int(order.price)):
				ensure_stock(run)
				var bought := Ship.from_design(design, 0, run.rng, Settings.get_value("terran_conduits", false))
				run.squad.append(bought)
				run.cluster().store_stock.sold.append("ship")
				run.log_book.write("bought_ship", {"design": design.id, "price": order.price}, "The %s joined the squad." % bought.name)
		"buy_tech":
			var race := RimTech.sold_at(run.cluster())
			if run.tech_goal and race != "" and race == String(order.race) and not run.has_tech(race) and run.spend(RimTech.price(race, run.band())):
				run.give_tech(race, "bought")
		"move_system":
			var to: Ship = run.squad[int(order.to)] if int(order.to) >= 0 and int(order.to) < run.squad.size() else null
			var index := int(order.sys)
			var system: ShipSystem = ship.systems[index] if ship and index >= 0 and index < ship.systems.size() else null
			if system and to and has_yard(run.cluster()) and move_refusal(run, ship, system, to, int(order.room)).is_empty() and run.spend(move_price(ship, system)):
				move_system(ship, system, to, int(order.room))
				run.log_book.write("refit", {"system": system.def.id, "from": ship.design.id, "to": to.design.id}, "The %s was moved from the %s to the %s." % [system.def.name, ship.name, to.name])
		"fit_tech":
			var race := String(order.race)
			if ship and has_yard(run.cluster()) and fit_refusal(run, race, ship, int(order.room)).is_empty() and run.spend(fit_price(race)):
				fit_tech(run, race, ship, int(order.room))
				run.log_book.write("fitted", {"race": race, "ship": ship.design.id}, "The %s was fitted to the %s." % [RimTech.name_of(race), ship.name])
		"fit_vector":      # the Mawjig Vector Drive: to one of the squad's ships, or (no ship) to The Colony Ship at a yard
			var fitted_to := ship if int(order.get("sq", -1)) >= 0 else null
			if (fitted_to != null or int(order.get("sq", -1)) < 0) and VectorHunt.fit(run, fitted_to):
				run.log_book.write("vector_fitted", {"to": run.vector_ship}, "The Mawjig Vector Drive was fitted to %s." % run.vector_ship)
		"sell_ship":
			if ship and has_yard(run.cluster()) and sell_ship_refusal(run, ship).is_empty():
				var price := sell_ship_price(run, ship)
				run.squad.erase(ship)
				run.earn(price)
				run.log_book.write("sold_ship", {"design": ship.design.id, "price": price}, "The %s was sold for %s." % [ship.name, Mawjig.format(price)])
		"sell":
			var index := int(order.index)
			if index >= 0 and index < run.cargo.size() and run.cargo[index] == order.id:
				run.cargo.remove_at(index)
				run.earn(int(order.price))
		"upgrade_system":
			var index := int(order.sys)
			if ship and index >= 0 and index < ship.systems.size():
				ShipOutfitter.upgrade_system(run, ship, ship.systems[index])
		"upgrade_reactor":
			if ship:
				ShipOutfitter.upgrade_reactor(run, ship)
		"unfit":
			var index := int(order.w)
			if ship and index >= 0 and index < ship.weapons.size():
				var slot := ship.weapons[index]
				ShipOutfitter.unfit_weapon(ship, slot)
				run.cargo.append(slot.def.id)
		"fit":
			var index := int(order.index)
			if ship and index >= 0 and index < run.cargo.size():
				var def := Library.weapon(run.cargo[index])
				if def and ShipOutfitter.fit_weapon(ship, def):
					run.cargo.remove_at(index)
		"crew_to":
			var to: Ship = run.squad[int(order.to)] if int(order.to) >= 0 and int(order.to) < run.squad.size() else null
			var member := _member(ship, order)
			if member and to and to != ship and to.living_crew_count() < EventRunner.MAX_CREW_PER_SHIP and ship.living_crew_count() > 1:
				ship.crew.erase(member)
				to.add_crew(member)
				member.station_room = -1
				to.assign_stations()
				ship.assign_stations()
		"promote":
			var member := _member(ship, order)
			if member and member.rank_due() >= 0:
				member.rank = member.rank_due()
				run.log_book.write("promoted", {"name": member.name, "rank": member.rank}, "%s was promoted to %s." % [member.name, CrewMember.RANK_TITLE[member.rank]])
		"dismiss":
			var member := _member(ship, order)
			if member and ship.living_crew_count() > 1:
				ship.crew.erase(member)


static func _member(ship: Ship, order: Dictionary) -> CrewMember:
	var index := int(order.get("crew", -1))
	return ship.crew[index] if ship and index >= 0 and index < ship.crew.size() else null


# --- A further weapon system (GDD 8M; Infall: Eco, finding F10) -------------------------------------------------

const WEAPON_SYSTEM_STEP := 121      # each further weapon system costs a jump's Mawjig more to install than the one before

## What a store asks to install one more weapon system on a ship: 4.84 for a first, 1.21 more for each it has.
static func weapon_system_price(ship: Ship, scale: float) -> int:
	var def := Library.system("weapons")
	return Mawjig.amount((def.buy_price + WEAPON_SYSTEM_STEP * ship.weapon_systems().size()) * scale / 100.0)


## Weapon systems on one ship are told apart by a letter (GDD 8L): A, B, C, in the order they were fitted.
static func label_weapon_systems(ship: Ship) -> void:
	var taken := {}
	for system in ship.weapon_systems():
		if system.label != "":
			taken[system.label] = true
	if ship.weapon_systems().size() < 2:
		return
	for system in ship.weapon_systems():
		if system.label == "":
			for letter in ["A", "B", "C", "D", "E", "F"]:
				if not taken.has(letter):
					system.label = letter
					taken[letter] = true
					break
	ship.group_weapons()


# --- The refit yard (GV 5E; heromedel, 2026-11-14) --------------------------------------------------------------
# Some stores can move a system from one of the squad's ships to another, for a quarter of its value, and buy a ship.

const MOVE_SHARE := 0.25
const SHIP_SALE_SHARE := 0.5      # of what a store asks for the design (Infall: Eco)

## Whether this cluster's store has a refit yard: wherever a shipyard has a ship for sale, and half the other stores.
static func has_yard(cluster: Dictionary) -> bool:
	if not cluster.get("store", false) and cluster.kind != "store":
		return false
	if cluster.get("guarded", false) and not cluster.get("store_open", false):
		return false      # a store still held against the squad
	var stock: Dictionary = cluster.get("store_stock", {})
	return String(stock.get("ship", "")) != "" or int(cluster.seed) % 2 == 0


## What a system is worth at its level, in cents: its price and the upgrades paid for; a core by its level's steps.
static func system_value(ship: Ship, system: ShipSystem) -> int:
	var total := 0
	if system.behaviour == "power_core":
		for step in mini(ship.reactor_level, ShipOutfitter.AZC_STEP_PRICES.size()):
			total += ShipOutfitter.AZC_STEP_PRICES[step]
		return total
	total = system.def.buy_price
	for level in range(1, system.level):
		total += maxi(0, system.def.upgrade_price(level))
	return total


static func move_price(ship: Ship, system: ShipSystem) -> int:
	return Mawjig.no_trailing_zero(int(round(system_value(ship, system) * MOVE_SHARE)))


## Why a system can't go from one ship to another at all, or "" when some room of the other ship may take it.
static func move_refusal_between(run: RunState, from: Ship, system: ShipSystem, to: Ship) -> String:
	if from.is_mercenary() or to.is_mercenary():
		return "A mercenary's ship isn't yours to refit."
	if system.behaviour in ["weapons", "weapon_pod"] and not from.weapons_on(system).is_empty():
		return "Move its weapons to the hold first."
	if from == to:      # to another tile or room of the same ship (GDD 5N)
		if ShipOutfitter.room_for_new_system(to, system.def) < 0:
			return "The %s has no other tile that can take it." % to.name
		return "" if run.mawjig >= move_price(from, system) else "Not enough Mawjig."
	var theirs := traded_for(system, to)
	if theirs != null:
		return ""       # a ship that has that kind of system trades its own for this one
	if system.behaviour == "power_core":
		return "The %s has a reactor of its own, with no core to trade." % to.name
	if ShipOutfitter.room_for_new_system(to, system.def) < 0:
		return "The %s has no room that can take it." % to.name
	if run.mawjig < move_price(from, system):
		return "Not enough Mawjig."
	return ""


static func move_refusal(run: RunState, from: Ship, system: ShipSystem, to: Ship, room: int) -> String:
	var why := move_refusal_between(run, from, system, to)
	if not why.is_empty() or traded_for(system, to) != null:
		return why
	return ShipOutfitter.install_refusal(to, system.def, room)


## What the squad is warned of before a system that a ship can't do without is moved off it, or "".
static func move_warning(from: Ship, system: ShipSystem) -> String:
	match system.behaviour:      # Infall: Lori's wording
		"power_core":
			return "The %s will be left without a power core. None of its systems will have power." % from.name
		"oxygen":
			return "The %s will have no Life Support. Its air will run out, and its crew may suffocate." % from.name
		"piloting":
			return "The %s will have no Piloting, so it won't be able to jump." % from.name
		"engines":
			return "The %s will have no Engines. It can't charge its Jigawatt Drive, so it won't be able to jump." % from.name
	return ""


## Moves a system to another ship: into a room, or, when that ship has a system of the same kind, in trade for it.
static func move_system(from: Ship, system: ShipSystem, to: Ship, room: int) -> void:
	var theirs := traded_for(system, to)
	if theirs != null:
		ShipOutfitter.swap_systems(from, system, to, theirs)
		if system.behaviour == "power_core":
			var level := to.reactor_level
			to.reactor_level = from.reactor_level
			from.reactor_level = level
	else:
		ShipOutfitter.remove_system(from, system)
		ShipOutfitter.place_system(to, system, room)
	for each in [from, to]:
		each.settle_power()
		each.assign_stations()


## Whether the move is a trade, and for what: the other ship's system of the same kind, or null.
static func traded_for(system: ShipSystem, to: Ship) -> ShipSystem:
	if to.systems.has(system) or system.behaviour == "weapons":
		return null     # a move within one ship is no trade; and a ship may carry several weapon systems (GDD 8L)
	return to.system_by(system.behaviour)


# --- Fitting a piece of the Tech victory from the hold (GV 2F) ---------------------------------------------------

static func fit_price(race: String) -> int:
	var def := Library.system(RimTech.pieces[race].system) if RimTech.pieces.has(race) else null
	return Mawjig.no_trailing_zero(int(round(def.buy_price * MOVE_SHARE))) if def else 0


## Why a piece in the hold can't be fitted to a ship, or "". A ship that has that kind of system has it rebuilt as
## the piece, where it stands; otherwise the piece needs a room.
static func fit_refusal(run: RunState, race: String, ship: Ship, room: int = -1) -> String:
	if not run.tech.has(race) or not RimTech.pieces.has(race):
		return "That piece isn't in the hold."
	var def := Library.system(RimTech.pieces[race].system)
	if def == null or ship.is_mercenary():
		return "It can't be fitted to that ship."
	if def.behaviour == "power_core" and ship.system_by("power_core") == null:
		return "The %s has a reactor of its own, with no core to replace." % ship.name
	if run.mawjig < fit_price(race):
		return "Not enough Mawjig."
	if ship.system_by(def.behaviour) != null:
		return ""
	if ShipOutfitter.room_for_new_system(ship, def) < 0:
		return "The %s has no room that can take it." % ship.name
	return "" if room < 0 else ShipOutfitter.install_refusal(ship, def, room)


static func fit_tech(run: RunState, race: String, ship: Ship, room: int) -> void:
	var def := Library.system(RimTech.pieces[race].system)
	var own := ship.system_by(def.behaviour)
	if own != null:
		own.def = def          # the ship's own system is rebuilt as the piece, keeping its tile and its level
		own.level = mini(own.level, def.max_level)
		own.make = race
	else:
		var system := ShipOutfitter.install_system(ship, def, room)
		system.make = race
	run.tech.erase(race)
	ship.settle_power()
	ship.assign_stations()


## What a yard pays for a ship (Infall: Eco, finding F17): half of what a store asks for its design, less 1.21 for
## each missing hull point, each broken system bar (2.42 for Piloting, Engines and Life Support) and each breach;
## 15 points come off the half for each core system it lacks, never below 5%. Never below nothing.
const CORE_SYSTEMS := ["piloting", "engines", "oxygen"]

static func sell_ship_price(run: RunState, ship: Ship) -> int:
	var share := SHIP_SALE_SHARE
	for behaviour in CORE_SYSTEMS:
		if ship.system_by(behaviour) == null:
			share -= 0.15
	var price := ship_price(run, ship.design, 1.0) * maxf(0.05, share)
	price -= 121.0 * (ship.max_hull - ship.hull)
	for system in ship.systems:
		price -= (242.0 if system.behaviour in CORE_SYSTEMS else 121.0) * system.damage
	for room in ship.rooms:
		price -= 121.0 * room.breaches.size()
	return Mawjig.no_trailing_zero(maxi(0, int(round(price))))


static func sell_ship_refusal(run: RunState, ship: Ship) -> String:
	if ship.is_mercenary():
		return "A mercenary's ship isn't yours to sell."
	if run.own_ships().size() <= 1:
		return "The squad can't sell its last ship."
	return ""


## Per hull point by band: 0.48 in bands 1-3, 0.73 in 4-6, 0.97 in 7-8 (mawjig-cost-table.md).
## Whether a ship can take on a crew member of a race: a bunk free, and for a Senti, room in its Armoured Avatar
## Array (race profiles, Senti 9: a ship needs an array to host even one).
static func can_host(ship: Ship, race: RaceDef) -> bool:
	return ship.living_crew_count() < EventRunner.MAX_CREW_PER_SHIP and (not race.broadcast or ship.avatar_room() > 0)


## What a store asks for a ship: a share of its value by difficulty (Infall: Eco, 2026-11-14: Easy 50%, Normal 75%,
## Hard 100%), times the cluster's price scale.
const SHIP_PRICE_SHARE := {"Easy": 0.5, "Normal": 0.75, "Hard": 1.0}

static func ship_price(run: RunState, design: ShipDesign, scale: float) -> int:
	return Mawjig.amount(design.value * SHIP_PRICE_SHARE.get(run.difficulty, 0.75) * scale / 100.0)


static func repair_price(run: RunState) -> int:
	var band := run.band()
	return 48 if band <= 3 else (73 if band <= 6 else 97)


## The crew member in one of the store's slots, as they will be when bought: their name and their subtype (GV 7F),
## neither already in the squad nor given to anyone for sale in a slot before theirs. Worked out with the cluster's
## own numbers, so the store's picture, the crew member bought and every machine agree. Null for a slot that isn't
## there.
static func crew_for_sale(run: RunState, slot: int) -> CrewMember:
	var stock: Dictionary = run.cluster().store_stock
	var names: Array = []
	for ship in run.squad:
		names.append_array(ship.crew.map(func(aboard): return aboard.name))
	var worn := {}              # race id -> subtypes
	var member: CrewMember = null
	for index in mini(slot + 1, stock.crew.size()):
		if index < slot and stock.sold.has("crew:%d" % index):
			continue
		var race := Library.race(stock.crew[index])
		if not worn.has(race.id):
			worn[race.id] = CrewSkins.worn(run.squad, race)
		var rng := RandomNumberGenerator.new()
		rng.seed = int(run.cluster().seed) + 78 + index
		member = CrewMember.create(race, race.random_name(rng, names))
		member.subtype = CrewSkins.pick(race, worn[race.id], rng)
		names.append(member.name)
		worn[race.id].append(member.subtype)
	return member if slot < stock.crew.size() else null


## What the cluster's store sells, worked out once from the cluster's seed. Stock depends on the cluster's race and
## state (GDD 2R: doomed and refugee stores run short).
## What a store carries by its cluster's states (Infall: Eco, finding F21, Ai-Generated-Proposal; GDD 2R): how many
## weapons, systems and crew. Prices never change by state. With several states at once the smallest of each counts.
const STOCK_BY_STATE := {
	"Doing Fine": [3, 3, 2], "Core": [4, 3, 2], "Struggling": [2, 2, 1], "Doomed": [1, 1, 2], "Border": [3, 2, 1],
	"At War": [3, 1, 1], "Refugee": [2, 1, 3], "Occupied": [2, 2, 1],
}
const NO_SHIP_STATES := ["Doomed", "At War", "Occupied"]


static func ensure_stock(run: RunState) -> void:
	var cluster := run.cluster()
	if not cluster.store_stock.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = int(cluster.seed) + 77
	var states: Array = cluster.states
	# Whose goods: the occupier's in an occupied cluster, the fleeing race's where refugees are, else the cluster's own
	var race: String = cluster.race if cluster.race != "" else "terran"
	if states.has("Occupied") and String(cluster.get("occupier", "")) != "":
		race = cluster.occupier
	elif states.has("Refugee") and String(cluster.get("refugees", "")) != "":
		race = cluster.refugees
	var counts := [99, 99, 99]
	for state in states:
		if STOCK_BY_STATE.has(state):
			for column in 3:
				counts[column] = mini(counts[column], STOCK_BY_STATE[state][column])
	if counts[0] == 99:
		counts = [3, 3, 2]
	# From band 4 a store that is doing well carries one more weapon or system (Eco's late sinks, F15)
	var doing_well: bool = states.has("Doing Fine") and not states.any(func(state): return state in ["Struggling", "Doomed", "At War", "Refugee", "Occupied"])
	if int(cluster.band) >= 4 and doing_well:
		counts[rng.randi_range(0, 1)] += 1
	var stock := {"weapons": [], "systems": [], "crew": [], "ship": "", "sold": []}
	var weapon_pool: Array = []
	for def in Library.weapons.values():
		if def.type == "suit" or def.id.ends_with("-stolen"):
			continue
		var weight := (4 if states.has("Core") else 3) if def.race == race else 1
		if states.has("At War") and def.race != race and def.race != String(cluster.get("enemy", "")):
			weight = 0      # at war a store sells its own side's arms, and now and then the enemy's
		if def.price > 1200 + run.band() * 280:
			continue
		for copy in weight:
			weapon_pool.append(def.id)
	for count in counts[0]:
		if weapon_pool.is_empty():
			break
		var pick: String = weapon_pool[rng.randi_range(0, weapon_pool.size() - 1)]
		weapon_pool = weapon_pool.filter(func(id): return id != pick)
		stock.weapons.append(pick)
	var systems := INSTALLABLE.duplicate()
	if race != "tentauri":
		systems.erase("supershield")
	if race != "mecha":
		systems.erase("evb-dock")
	if race != "lykario":
		systems.erase("cloaking")
	if race != "malphen":
		systems.erase("lymph-gland")
	for index in range(systems.size() - 1, 0, -1):   # shuffled with the cluster's own numbers, the same on every machine
		var other := rng.randi_range(0, index)
		var swap = systems[index]
		systems[index] = systems[other]
		systems[other] = swap
	for index in mini(counts[1], systems.size()):
		stock.systems.append(RACE_OWN.get(race, {}).get(systems[index], systems[index]))
	var crew_races := [race, "terran"] if race != "malphen" else ["terran"]
	if states.has("Refugee") and race != "malphen":
		crew_races = [race]      # the people on the road are who is looking for a berth
	for count in counts[2]:
		stock.crew.append(crew_races[rng.randi_range(0, crew_races.size() - 1)])
	# A ship for sale: GATOS yards away from their borders, refugees selling theirs, and more stores from band 4
	# (Eco, 2026-11-14); half as often where things are hard, half again as often in a core, never where a state says no
	var ship_scale := 1.0
	if states.has("Core"):
		ship_scale *= 1.5
	if states.has("Struggling") or states.has("Border"):
		ship_scale *= 0.5
	var late: bool = int(cluster.band) >= 4 and rng.randf() < 0.35 * ship_scale
	var offered: bool = (cluster.race == "terran" and cluster.rank != "border" and rng.randf() < 0.45 * ship_scale) or (states.has("Refugee") and rng.randf() < 0.5) or late
	if offered and not states.any(func(state): return state in NO_SHIP_STATES):
		var ships := {"terran": ["patrol-cutter", "outrider"], "tentauri": ["tentauri-scout"], "azurethea": ["moth-skiff"], "lykario": ["packrunner"], "senti": ["relay-picket"], "mecha": ["light-attack-frame"]}.get(race, ["patrol-cutter"]) as Array
		stock.ship = ships[rng.randi_range(0, ships.size() - 1)]
	cluster.store_stock = stock
