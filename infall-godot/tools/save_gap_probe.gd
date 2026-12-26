extends "res://tools/save_lockstep_test.gd"
## Finds what a save does not keep: plays a run, loads its save, and compares every script variable of every ship,
## system, weapon and crew member with the original's. SEED=<n> godot --headless --path . tools/save_gap_probe.tscn

func _ready() -> void:
	await get_tree().process_frame
	var seed_number := int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 4001
	var a := RunState.start(seed_number, "outrider")
	a.mawjig = 20000
	var ra := EventRunner.new(a)
	for step in 25 + seed_number % 20:
		_jump(a, ra)
	var b := RunState.from_data(bytes_to_var(var_to_bytes(a.to_save())))
	var found := 0
	# What a new fight resets is no gap: both copies are readied as a fight readies them
	for run in [a, b]:
		for ship in run.squad:
			ship.visitors.clear()
			ship.begin_encounter()
			ship.place_crew_at_stations()
		for ship in run.squad:
			ship.power_everything()
			ship.begin_encounter()
	for index in a.squad.size():
		found += _compare(a.squad[index], b.squad[index], "ship %d (%s)" % [index, a.squad[index].name], 0)
	print("differences: %d" % found)
	get_tree().quit()


func _compare(x: Object, y: Object, path: String, depth: int) -> int:
	var found := 0
	for property in x.get_property_list():
		if not (property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var name: String = property.name
		found += _compare_values(x.get(name), y.get(name), path + "." + name, depth)
	return found


func _compare_values(p: Variant, q: Variant, path: String, depth: int) -> int:
	if p is Object and q is Object:
		if depth >= 2 or p is Resource or p is Ship or p is RunState:
			return 0
		return _compare(p, q, path, depth + 1)
	if p is Array and q is Array:
		if p.size() != q.size():
			print("%s: %d entries against %d" % [path, p.size(), q.size()])
			return 1
		var found := 0
		for index in p.size():
			found += _compare_values(p[index], q[index], "%s[%d]" % [path, index], depth)
		return found
	if p is Dictionary and q is Dictionary:
		if str(p) != str(q) and not str(p).contains("Object#") and not str(p).contains("RefCounted#"):
			print("%s: %s against %s" % [path, str(p).left(90), str(q).left(90)])
			return 1
		return 0
	if p is Object or q is Object:
		if (p == null) != (q == null):
			print("%s: %s against %s" % [path, str(p).left(60), str(q).left(60)])
			return 1
		return 0
	if p is float and q is float and is_equal_approx(p, q):
		return 0
	if p != q:
		print("%s: %s against %s" % [path, str(p).left(80), str(q).left(80)])
		return 1
	return 0
