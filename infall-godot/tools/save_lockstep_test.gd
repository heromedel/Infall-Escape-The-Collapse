extends Node
## A run and a copy loaded from its save, played the same way for a while, fights included: they must stay the same
## to the last number. A Continue relies on it, and so does a machine joining a LAN game, which is given the host's
## save. Run: godot --headless --path . tools/save_lockstep_test.tscn
func _ready() -> void:
	await get_tree().process_frame
	var bad := 0
	for seed_number in [4000, 4001, 4002, 4003, 4004, 4005]:
		var a := RunState.start(seed_number, "outrider")
		a.mawjig = 20000
		var ra := EventRunner.new(a)
		for step in 25 + seed_number % 20:
			_jump(a, ra)
		# The copy is made from the save's own values, not from its text: reading a decimal back from text can change
		# its sixteenth digit, which no player could see and which is not what this test is about. The text is
		# checked too, below, to the ninth digit.
		var saved: Dictionary = a.to_save()
		var b := RunState.from_data(bytes_to_var(var_to_bytes(saved)))
		var from_text := RunState.from_data(JSON.parse_string(JSON.stringify(saved, "\t", true, true)))
		var text_gap := _diff(JSON.parse_string(JSON.stringify(saved, "", true, true)), JSON.parse_string(JSON.stringify(from_text.to_save(), "", true, true)), "save")
		if text_gap != "":
			print("seed %d: the save's text does not load back the same: %s" % [seed_number, text_gap])
			bad += 1
		var rb := EventRunner.new(b)
		var diverged := -1
		for step in 40:
			var ea := _jump(a, ra)
			var eb := _jump(b, rb)
			var sa := JSON.stringify(a.to_save(), "", true, true)
			var sb := JSON.stringify(b.to_save(), "", true, true)
			var states_same := true
			for index in a.galaxy.clusters.size():
				if a.galaxy.clusters[index].states != b.galaxy.clusters[index].states or a.galaxy.clusters[index].refugees != b.galaxy.clusters[index].refugees:
					states_same = false
			if a.living_ships().is_empty() and b.living_ships().is_empty():
				break      # both squads lost the same fight
			if ea != eb or sa != sb or not states_same or a.rng.state != b.rng.state:
				diverged = step
				print("   first difference: ", _diff(JSON.parse_string(sa), JSON.parse_string(sb), "save"))
				print("seed %d diverged %d jumps after loading: %s | against | %s, saves same %s, states same %s, dice same %s" % [seed_number, step, ea, eb, sa == sb, states_same, a.rng.state == b.rng.state])
				bad += 1
				break
		if diverged < 0:
			print("ok    seed %d: a loaded copy stayed the same, fights and all, to jump %d in band %d" % [seed_number, a.jumps, a.band()])
	print("PASS" if bad == 0 else "FAIL %d" % bad)
	get_tree().quit()

## Jumps outward, plays the arrival's event with its first choice it can take, without the fights. Returns the event.
func _jump(run: RunState, runner: EventRunner) -> String:
	var best := -1
	for link in run.cluster().links:
		if run.can_jump_to(link) and (best < 0 or run.galaxy.clusters[link].radius > run.galaxy.clusters[best].radius):
			best = link
	if best < 0:
		run.wait()
		return "wait"
	run.jump_to(best)
	var event := runner.event_for_arrival()
	run.cluster().event_done = true
	if event == null:
		return ""
	run.used_events.append(event.id)
	var told := event.id
	for choice in event.choices:
		if runner.can_take(choice):
			var result := runner.resolve(choice, runner.crew_for_choice(choice))
			if result.fight_given and not run.living_ships().is_empty():
				told += " " + _fight(run, runner, runner.pick_squad(result.fight))
			break
	run.clear_lost_ships()
	return told


## The fight an event gave, each ship flown by a captain; at most two minutes of it. Returns how it went.
func _fight(run: RunState, runner: EventRunner, squad: SquadDef) -> String:
	var allies := runner.add_allies(squad)
	var encounter := Encounter.new()
	encounter.wallet = run
	encounter.squad = squad
	encounter.band = run.band()
	encounter.setup(run.living_ships(), runner.build_enemy_ships(squad), run.jumps)
	encounter.reinforcements = runner.build_reinforcements(squad)
	runner.apply_fight_terms(encounter, allies)
	var captains := {}
	for ship in encounter.living(0):
		captains[ship] = ShipAI.new(ship, encounter)
	var ticks := 0
	while encounter.outcome.is_empty() and ticks < 2400:
		if ticks % 10 == 0:
			for ship in encounter.living(0):
				captains[ship].think()
		encounter.notes.clear()
		encounter.step()
		ticks += 1
	if encounter.outcome in ["won", "surrendered"]:
		runner.fight_rewards(encounter)
	else:
		encounter.leave_behind_away_crew()
	runner.vector_after_fight(encounter)
	run.fight_terms = {}
	run.after_fight_event = ""
	var hulls := run.squad.map(func(ship): return ship.hull)
	return "%s after %d ticks, hulls %s" % [encounter.outcome if encounter.outcome != "" else "unfinished", ticks, str(hulls)]


func _diff(a: Variant, b: Variant, path: String) -> String:
	if typeof(a) != typeof(b):
		return "%s: %s against %s" % [path, str(a).left(80), str(b).left(80)]
	if a is Dictionary:
		for key in a:
			if not b.has(key):
				return "%s.%s only in the original: %s" % [path, key, str(a[key]).left(120)]
			var inner := _diff(a[key], b[key], "%s.%s" % [path, key])
			if inner != "":
				return inner
		for key in b:
			if not a.has(key):
				return "%s.%s only in the loaded copy: %s" % [path, key, str(b[key]).left(120)]
		return ""
	if a is Array:
		if a.size() != b.size():
			return "%s: %d entries against %d: %s | %s" % [path, a.size(), b.size(), str(a).left(100), str(b).left(100)]
		for index in a.size():
			var inner := _diff(a[index], b[index], "%s[%d]" % [path, index])
			if inner != "":
				return inner
		return ""
	if a is float and b is float and is_equal_approx(a, b):
		return ""
	return "" if a == b else "%s: %s against %s" % [path, str(a).left(80), str(b).left(80)]
