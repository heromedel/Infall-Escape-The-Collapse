extends Node
## Library (autoload): every piece of content, loaded once from content/. Ships, weapons, systems, races,
## squads and events are folders and XML files a modder can open and change (coding rule 4); nothing about a
## particular ship or weapon lives in code.

const CONTENT := "res://content"

var systems: Dictionary = {}     # id -> SystemDef
var weapons: Dictionary = {}     # id -> WeaponDef (suits included)
var races: Dictionary = {}       # id -> RaceDef
var ships: Dictionary = {}       # id -> ShipDesign (base ships and loadouts)
var squads: Dictionary = {}      # id -> SquadDef
var vector_replacements: Dictionary = {}   # "Standard 2" -> [{design, weight}]: who replaces a lost escort of the Vector Frame
var mercenaries: Dictionary = {}   # race -> {states: [...], tiers: [{low, high, design, pay, contract}]} (GDD 7G)
var conduct_by_state: Dictionary = {}   # race -> cluster state -> {surrender_chance, surrender_hull, escape_chance, escape_hull, to_the_death, mood}
var events: Dictionary = {}      # id -> EventDef
var problems: PackedStringArray = []
var mods: PackedStringArray = []           # the mod folders loaded, in order (GDD 11A, 11B)
var _roots: PackedStringArray = [CONTENT]  # the game's own content, then each mod's folder, laid out the same way
var _textures: Dictionary = {}


func _ready() -> void:
	load_all()


func load_all() -> void:
	_find_mods()
	_load_systems()
	_load_weapons()
	_load_races()
	_load_ships()
	_load_squads()
	_load_events()
	var tech := XmlTree.load_file(CONTENT + "/tech/tech.xml")
	if tech:
		RimTech.load_from(tech)
	var alliance := XmlTree.load_file(CONTENT + "/alliance/alliance.xml")
	if alliance:
		Alliance.load_from(alliance)
	var situations := XmlTree.load_file(CONTENT + "/situations/situations.xml")
	if situations:
		Situations.load_from(situations)
	for problem in problems:
		push_warning(problem)


## Mods are folders dropped into "mods" beside the game, or into the user folder's "mods" (GDD 11A: adding a ship
## means dropping in its folder). Each is laid out like content/: ships/<ship>/ship.xml, weapons/<weapon>/weapon.xml,
## systems/, races/, squads/*.xml, events/*.xml. A mod's ship, weapon or event with an id the game already has
## replaces it. A folder whose name starts with "_" is not loaded. INFALL_MOD names one more folder to load.
func _find_mods() -> void:
	_roots = [CONTENT]
	mods = []
	for base in [OS.get_executable_path().get_base_dir().path_join("mods"), "user://mods"]:
		for folder in _folders(base):
			if not folder.begins_with("_") and not folder.begins_with("."):
				_roots.append(base.path_join(folder))
				mods.append(folder)
	if OS.has_environment("INFALL_MOD") and DirAccess.dir_exists_absolute(OS.get_environment("INFALL_MOD")):
		_roots.append(OS.get_environment("INFALL_MOD"))
		mods.append(OS.get_environment("INFALL_MOD").get_file())


func _folders(path: String) -> PackedStringArray:
	var dir := DirAccess.open(path)
	if dir == null:
		return PackedStringArray()
	var names := dir.get_directories()
	names.sort()
	return names


func _files(path: String, extension: String) -> PackedStringArray:
	var found: PackedStringArray = []
	var dir := DirAccess.open(path)
	if dir == null:
		return found
	for file_name in dir.get_files():
		# Exported builds list imported files with a .remap or .import suffix; content XML is copied as is.
		if file_name.ends_with("." + extension):
			found.append(file_name)
	found.sort()
	return found


func _load_systems() -> void:
	for root in _roots:
		for folder in _folders(root + "/systems"):
			var node := XmlTree.load_file(root + "/systems/" + folder + "/system.xml")
			if node:
				var def := SystemDef.from_xml(node)
				systems[def.id] = def


func _load_weapons() -> void:
	for root in _roots:
		for folder in _folders(root + "/weapons"):
			var path := root + "/weapons/" + folder
			var node := XmlTree.load_file(path + "/weapon.xml")
			if node:
				var def := WeaponDef.from_xml(node, path)
				weapons[def.id] = def


func _load_races() -> void:
	for root in _roots:
		for folder in _folders(root + "/races"):
			var path := root + "/races/" + folder
			var node := XmlTree.load_file(path + "/race.xml")
			if node:
				var def := RaceDef.from_xml(node, path)
				races[def.id] = def


func _load_ships() -> void:
	for root in _roots:
		for folder in _folders(root + "/ships"):
			var path := root + "/ships/" + folder
			var ship_path := path + "/ship.xml"
			# A mod may hold only loadouts for one of the game's own ships: the ship's file is then the game's
			if not FileAccess.file_exists(ship_path):
				ship_path = CONTENT + "/ships/" + folder + "/ship.xml"
			var design := ShipDesign.from_file(ship_path)
			if design == null:
				continue
			if ship_path.begins_with(path):
				ships[design.id] = design
				_note_problems(design)
			for file_name in _files(path, "xml"):
				if file_name.begins_with("loadout."):
					var loadout := ShipDesign.from_loadout(path + "/" + file_name, ship_path)
					if loadout:
						ships[loadout.id] = loadout
						_note_problems(loadout)
	# Values come from the ships' parts (system-prices.md), once every system and weapon is loaded
	for design in ships.values():
		design.value = ShipValue.of(design)


func _note_problems(design: ShipDesign) -> void:
	for problem in design.problems:
		problems.append("%s: %s" % [design.id, problem])
	for system in design.systems:
		if not systems.has(system.id):
			problems.append("%s: unknown system %s" % [design.id, system.id])
	for weapon in design.weapons:
		if not weapons.has(weapon.id):
			problems.append("%s: unknown weapon %s" % [design.id, weapon.id])


## How a race's squads behave by the state of the cluster they are met in (GDD 2R; Infall: Ship Designs, S1).
func _load_conduct() -> void:
	var root := XmlTree.load_file(CONTENT + "/conduct/conduct-by-state.xml")
	if root == null:
		return
	for race_node in root.all("race"):
		var rows := {}
		for state in race_node.all("state"):
			rows[state.get_attr("name")] = {
				"surrender_chance": state.get_int("surrender_chance", 0), "surrender_hull": state.get_float("surrender_hull", 0.3),
				"escape_chance": state.get_int("escape_chance", 0), "escape_hull": state.get_float("escape_hull", 0.25),
				"to_the_death": state.get_attr("to_the_death", "no") == "yes", "mood": state.get_attr("mood", ""),
			}
		conduct_by_state[race_node.get_attr("id")] = rows


## Who hires out, where, and the ship they offer in each band (Infall: Ship Designs' mercenaries.xml).
func _load_mercenaries() -> void:
	for folder in _roots:
		var root := XmlTree.load_file(folder + "/mercenaries/mercenaries.xml")
		if root == null:
			continue
		for race_node in root.all("race"):
			var tiers: Array = []
			for hire in race_node.all("hire"):
				var bands := hire.get_attr("bands", "1-8").split("-")
				tiers.append({"low": int(bands[0]), "high": int(bands[bands.size() - 1]), "design": hire.get_attr("design"),
						"pay": hire.get_float("pay", 1.0), "contract": hire.get_int("contract", 3)})
			mercenaries[race_node.get_attr("id")] = {"states": race_node.get_attr("states", "").split(",", false), "tiers": tiers}


## The ship a race offers for hire in a band: {race, design, pay (a multiplier on the event's price), contract (jumps)}.
## Empty when the race doesn't hire out, or not in these cluster states. `anywhere` skips the states and takes the
## nearest band's ship, for an event opened where it would not have come up.
func hire_offer(race: String, band: int, cluster_states: Array, anywhere: bool = false) -> Dictionary:
	var entry: Dictionary = mercenaries.get(race, {})
	if entry.is_empty():
		return {}
	if not anywhere and not entry.states.is_empty():
		var found := false
		for state in cluster_states:
			found = found or entry.states.has(state)
		if not found:
			return {}
	var best := {}
	for tier in entry.tiers:
		if ship(tier.design) == null:
			continue
		if band >= tier.low and band <= tier.high:
			best = tier
			break
		if anywhere and (best.is_empty() or absi(band - tier.low) < absi(band - int(best.low))):
			best = tier
	if best.is_empty():
		return {}
	return {"race": race, "design": best.design, "pay": best.pay, "contract": best.contract}


func _load_squads() -> void:
	_load_conduct()
	_load_mercenaries()
	for folder in _roots:
		for file_name in _files(folder + "/squads", "xml"):
			var root := XmlTree.load_file(folder + "/squads/" + file_name)
			if root == null:
				continue
			# The Vector Frame's replacement escorts, by run length and meeting (Infall: Ship Designs)
			for node in root.all("replacements"):
				var pool: Array = []
				for ship in node.all("ship"):
					if ship.get_float("weight", 1.0) > 0.0 and (ship.get_attr("design") == "none" or ships.has(ship.get_attr("design"))):
						pool.append({"design": ship.get_attr("design"), "weight": ship.get_float("weight", 1.0)})
				vector_replacements["%s %s" % [node.get_attr("run", "Standard"), node.get_attr("meeting", "2")]] = pool
			for node in root.all("squad"):
				var def := SquadDef.from_xml(node)
				squads[def.id] = def
				for tier in def.tiers:
					for ship in tier.ships:
						if not ships.has(ship.design):
							problems.append("squad %s: unknown ship %s" % [def.id, ship.design])


func _load_events() -> void:
	for folder in _roots:
		for file_name in _files(folder + "/events", "xml"):
			var root := XmlTree.load_file(folder + "/events/" + file_name)
			if root == null:
				continue
			for node in root.all("event"):
				var def := EventDef.from_xml(node)
				if events.has(def.id) and folder == CONTENT:
					problems.append("event %s is defined twice" % def.id)      # a mod may replace one of the game's
				events[def.id] = def


func system(id: String) -> SystemDef:
	return systems.get(id)


func weapon(id: String) -> WeaponDef:
	return weapons.get(id)


func race(id: String) -> RaceDef:
	return races.get(id, races.get("terran"))


func ship(id: String) -> ShipDesign:
	return ships.get(id)


## Loads a picture from content: imported textures in the game's own files, plain image files for mods.
func texture(path: String, nearest: bool = false) -> Texture2D:
	if path.is_empty():
		return null
	if _textures.has(path):
		return _textures[path]
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path)
	else:
		var image := Image.load_from_file(path)
		if image:
			tex = ImageTexture.create_from_image(image)
	_textures[path] = tex
	return tex


func weapons_for_store(max_price: int = 99999) -> Array[WeaponDef]:
	var list: Array[WeaponDef] = []
	for def in weapons.values():
		if def.price <= max_price and def.type != "suit":
			list.append(def)
	return list
