extends Node
## Loads all content and prints what was found and any problems. Run: godot --headless --path . tools/check_content.tscn

func _ready() -> void:
	print("systems: ", Library.systems.size(), "  weapons: ", Library.weapons.size(), "  races: ", Library.races.size())
	print("ships: ", Library.ships.keys())
	for id in Library.ships:
		var d: ShipDesign = Library.ships[id]
		print("  %s rooms=%d doors=%d systems=%d conduits=%d mounts=%d weapons=%s crew=%d grid=%s" % [id, d.rooms.size(), d.doors.size(), d.systems.size(), d.conduits.size(), d.mounts.size(), str(d.weapons.map(func(w): return w.id)), d.crew.size(), str(d.grid_rect())])
	print("squads: ", Library.squads.size(), " events: ", Library.events.size())
	for p in Library.problems:
		print("PROBLEM: ", p)
	_check_docks()
	_check_species_words()
	_check_events()
	_check_xml_form()
	get_tree().quit()


## Every event's requirements, effects and references must be ones the game knows: a misspelt requirement is always
## met, and a fight with a squad that isn't there picks a random one.
const REQUIREMENTS := ["crew", "system", "mawjig", "hire", "weapon", "squad", "collapse", "renewal", "tech", "no_tech", "pledged", "not_pledged",
		"pledges", "state", "not_state", "crew_with", "afford_tech"]
const EFFECTS := ["mawjig", "hull", "repair", "crew", "crew_hurt", "crew_lose", "weapon", "system_damage", "upgrade", "ship", "unlock", "renew_contract",
		"end_contract", "tech", "alliance_goal", "pledge", "tech_goal", "fight", "store", "event", "reveal", "xp", "vector_goal", "vector_trail", "vector_part", "vector_drive"]
const KINDS := ["store", "store_guard", "hostile", "distress", "neutral", "nothing", "hazard", "items", "opening", "final", "message", "revisit", "wait", "contract", "surrender", "rival", "alliance"]
const STATES := ["Doing Fine", "Struggling", "Doomed", "Refugee", "Core", "Border", "Occupied", "At War", "Abandoned", "Unclaimed"]

func _check_events() -> void:
	var choices := 0
	for id in Library.events:
		var def: EventDef = Library.events[id]
		if not KINDS.has(def.kind):
			print("PROBLEM: event %s: unknown kind %s" % [id, def.kind])
		if def.hazard != "" and def.hazard not in ["asteroids", "sun", "nebula", "ion_storm", "collapse_edge"]:
			print("PROBLEM: event %s: unknown hazard %s" % [id, def.hazard])
		for state in def.states:
			if not STATES.has(state):
				print("PROBLEM: event %s: unknown state %s" % [id, state])
		for choice in def.choices:
			choices += 1
			for requirement in [String(choice.requires), String(choice.get("also", ""))]:
				if String(requirement).is_empty():
					continue
				var parts: PackedStringArray = String(requirement).split(":")
				if not REQUIREMENTS.has(parts[0]):
					print("PROBLEM: event %s: unknown requirement %s" % [id, requirement])
				elif parts[0] in ["crew", "crew_with", "pledged", "not_pledged", "tech", "no_tech", "afford_tech"] and Library.race(parts[1]) == null:
					print("PROBLEM: event %s: unknown race in %s" % [id, requirement])
				elif parts[0] in ["state", "not_state"]:
					for state in parts[1].split(","):
						if not STATES.has(state):
							print("PROBLEM: event %s: unknown state in %s" % [id, requirement])
				elif parts[0] == "system" and parts[1].contains(","):
					for system_id in parts[1].split(","):
						if Library.system(system_id) == null:
							print("PROBLEM: event %s: unknown system in %s" % [id, requirement])
				elif parts[0] == "crew_with" and parts.size() > 2:
					for system_id in parts[2].split(","):
						if Library.system(system_id) == null:
							print("PROBLEM: event %s: unknown system in %s" % [id, requirement])
			for outcome in choice.outcomes:
				for effect in outcome.effects:
					var attrs: Dictionary = effect.attrs
					if not EFFECTS.has(effect.tag):
						print("PROBLEM: event %s: unknown effect <%s>" % [id, effect.tag])
					if effect.tag == "fight":
						if attrs.has("squad") and attrs.squad != "convoy" and not Library.squads.has(attrs.squad):
							print("PROBLEM: event %s: fight with unknown squad %s" % [id, attrs.squad])
						if attrs.has("then") and not Library.events.has(attrs.then):
							print("PROBLEM: event %s: fight then unknown event %s" % [id, attrs.then])
						if attrs.has("pledge") and Library.race(attrs.pledge) == null:
							print("PROBLEM: event %s: fight pledges unknown race %s" % [id, attrs.pledge])
					if effect.tag == "event" and not Library.events.has(attrs.get("id", "")):
						print("PROBLEM: event %s: leads to unknown event %s" % [id, attrs.get("id", "")])
					if effect.tag == "unlock" and not Profile.DEEDS.has(attrs.get("id", "")):
						print("PROBLEM: event %s: unlocks unknown deed %s" % [id, attrs.get("id", "")])
					if effect.tag == "ship" and attrs.has("hire"):
						if attrs.hire != "region" and not Library.mercenaries.has(attrs.hire):
							print("PROBLEM: event %s: hires from %s, who don't hire out" % [id, attrs.hire])
					elif effect.tag == "ship" and Library.ship(attrs.get("design", "outrider")) == null:
						print("PROBLEM: event %s: unknown ship %s" % [id, attrs.get("design", "")])
					if effect.tag in ["pledge", "tech", "crew"] and attrs.get("race", "") not in ["", "region", "refugees"] and Library.race(attrs.race) == null:
						print("PROBLEM: event %s: <%s> with unknown race %s" % [id, effect.tag, attrs.race])
	var left_out_on_easy := 0
	for squad in Library.squads.values():
		for state in squad.where_states:
			if state not in STATES:
				print("PROBLEM: squad %s: unknown state %s" % [squad.id, state])
		for tier in squad.tiers:
			var least_on_easy := 0
			for ship in tier.ships:
				if Library.ship(ship.design) == null:
					print("PROBLEM: squad %s: unknown ship %s" % [squad.id, ship.design])
				if ship.easy > ship.max:
					print("PROBLEM: squad %s: %s fields more on Easy (%d) than its count (%d)" % [squad.id, ship.design, ship.easy, ship.max])
				left_out_on_easy += 1 if ship.easy >= 0 else 0
				least_on_easy += mini(ship.min, ship.easy) if ship.easy >= 0 else ship.min
			if least_on_easy == 0 and not tier.ships.is_empty() and tier.ships.any(func(ship): return ship.easy >= 0):
				print("PROBLEM: squad %s, bands %d-%d: nothing is certain to be fielded on Easy" % [squad.id, tier.low_band, tier.high_band])
		for design in squad.reinforcements:
			if Library.ship(design) == null:
				print("PROBLEM: squad %s: unknown reinforcement %s" % [squad.id, design])
	print("ships with a smaller count on Easy: ", left_out_on_easy)
	print("event choices checked: ", choices)


## A ship's EVA or EVB Dock sits at an airlock (GDD 5D).
func _check_docks() -> void:
	for id in Library.ships:
		var ship := Ship.from_design(Library.ships[id], 0, RandomNumberGenerator.new())
		for system in ship.systems:
			if system.behaviour in ShipOutfitter.DOCKS and not ShipOutfitter.dock_has_its_airlock(ship, system):
				print("PROBLEM: %s: %s is not at an airlock" % [id, system.def.name])


## Every {gatos:...} in the content must read as {gatos:Terran words|Tabby words}, and fill in both ways.
func _check_species_words() -> void:
	var dir := "res://content"
	var count := 0
	for path in _xml_files(dir):
		var text := FileAccess.get_file_as_string(path)
		var at := text.find("{gatos:")
		while at >= 0:
			var close := text.find("}", at)
			var part := text.substr(at, close - at + 1)
			if close < 0 or part.count("|") != 1:
				print("PROBLEM: %s: malformed %s" % [path, part])
			count += 1
			at = text.find("{gatos:", at + 1)
	var was: Variant = Settings.get_value("gatos_species")
	for species in ["Terrans", "Tabbys"]:
		Settings._values["gatos_species"] = species
		print("  %s: %s" % [species, Species.words("crammed in, {gatos:children|kittens} and all; {gatos:childishly|kittenishly}")])
	Settings._values["gatos_species"] = was
	print("species words: ", count)


func _xml_files(dir: String) -> Array[String]:
	var found: Array[String] = []
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".xml"):
			found.append(dir + "/" + file)
	for sub in DirAccess.get_directories_at(dir):
		found.append_array(_xml_files(dir + "/" + sub))
	return found


## The game's XML reader forgives what a strict one would not. An attribute written after a tag's closing slash is
## read as nothing at all, so a requirement put there is silently lost (found by Infall: Lori, 2026-12-26).
func _check_xml_form() -> void:
	var stray := RegEx.new()
	stray.compile("\"/\\s+[A-Za-z_]+=")
	for path in _xml_files("res://content"):
		var text := FileAccess.get_file_as_string(path)
		for found in stray.search_all(text):
			var line := text.left(found.get_start()).count("\n") + 1
			print("PROBLEM: %s line %d: an attribute after a tag's closing slash" % [path, line])
