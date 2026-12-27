extends Node
## Fights one enemy line-up against one player line-up many times, every ship flown by a captain, and says how it
## went: who won, hull and crew lost, and how often each enemy weapon fired. For measuring one design.
## ENEMY=quiet-ledger PLAYER=mercenary-gunship,patrol-cutter FIGHTS=20 godot --headless --path . tools/squad_duel.tscn

func _ready() -> void:
	await get_tree().process_frame
	var enemy_ids := _list("ENEMY", "quiet-ledger")
	var player_ids := _list("PLAYER", "mercenary-gunship,patrol-cutter")
	var fights := int(OS.get_environment("FIGHTS")) if OS.has_environment("FIGHTS") else 20
	var won := 0
	var lost := 0
	var crew_dead := 0
	var crew_hurt := 0.0
	var hull_lost := 0.0
	var seconds := 0.0
	var volleys := {}
	var crossed := {}          # the enemy's crew who were ever aboard one of the squad's ships
	var went := {}             # the squad's crew who were ever aboard one of the enemy's
	for index in fights:
		var rng := RandomNumberGenerator.new()
		rng.seed = 100 + index
		var ours: Array = []
		for id in player_ids:
			ours.append(Ship.from_design(Library.ship(id), 0, rng))
		var theirs: Array = []
		for id in enemy_ids:
			var ship := Ship.from_design(Library.ship(id), 1, rng)
			ship.facing_down = true
			theirs.append(ship)
		var crew_before := 0
		var health_before := 0.0
		var hull_before := 0
		for ship in ours:
			crew_before += ship.living_crew_count()
			hull_before += ship.hull
			for member in ship.crew:
				health_before += member.health
		var encounter := Encounter.new()
		encounter.wallet = RunState.new()
		encounter.wallet.mawjig = 100000
		encounter.setup(ours, theirs, 100 + index)
		Formation.lay_out(encounter, "Curve")
		var captains := {}
		for ship in ours:
			captains[ship] = ShipAI.new(ship, encounter)
		var ticks := 0
		while encounter.outcome.is_empty() and ticks < 20 * 240:
			if ticks % 10 == 0:
				for ship in encounter.living(0):
					captains[ship].think()
			encounter.notes.clear()
			encounter.step()
			for note in encounter.notes:
				if note.get("kind", "") == "volley" and note.get("ship") in theirs:
					var weapon: WeaponDef = note.get("weapon")
					volleys[weapon.id] = int(volleys.get(weapon.id, 0)) + 1
			if ticks % 20 == 0:
				for ship in theirs:
					for member in ship.crew:
						if member.ship in ours:
							crossed["%d %s" % [index, member.name]] = true
				for ship in ours:
					for member in ship.crew:
						if member.ship in theirs:
							went["%d %s" % [index, member.name]] = true
			ticks += 1
		seconds += ticks / 20.0
		won += 1 if encounter.outcome in ["won", "surrendered", "enemy_fled"] else 0
		lost += 1 if encounter.outcome == "lost" else 0
		var crew_after := 0
		var health_after := 0.0
		var hull_after := 0
		for ship in ours:
			hull_after += maxi(0, ship.hull) if not ship.destroyed else 0
			for member in ship.crew:
				if not member.dead and not ship.destroyed:
					crew_after += 1
					health_after += member.health
		crew_dead += crew_before - crew_after
		crew_hurt += (health_before - health_after) / maxf(1.0, health_before)
		hull_lost += float(hull_before - hull_after) / maxf(1.0, hull_before)
	print("%s against %s, %d fights: the other side won %d, lost %d, unfinished %d; %.0f s a fight" % [",".join(enemy_ids), ",".join(player_ids), fights, won, lost, fights - won - lost, seconds / fights])
	print("  squad crew killed a fight %.2f; crew health lost %.0f%%; hull lost %.0f%%" % [float(crew_dead) / fights, 100.0 * crew_hurt / fights, 100.0 * hull_lost / fights])
	print("  enemy crew who came aboard, a fight %.2f; squad crew who boarded them %.2f" % [float(crossed.size()) / fights, float(went.size()) / fights])
	var names := volleys.keys()
	names.sort()
	for name in names:
		print("  %s fired %.1f times a fight" % [name, float(volleys[name]) / fights])
	get_tree().quit()


func _list(key: String, fallback: String) -> PackedStringArray:
	return (OS.get_environment(key) if OS.has_environment(key) else fallback).split(",", false)
