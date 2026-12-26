class_name BattleHud
extends Control
## The ship view's HUD, drawn every frame from the encounter: the selected ship's hull, shields and evasion,
## its crew, its power bars, its weapons and special systems, the Jigawatt Drive, Mawjig, and a card for each
## enemy ship. Every clickable part registers a region while it is drawn; clicks and tooltips go through those
## regions, and anything not on the HUD falls through to the battle world.
##
## The HUD is a set of cards the player can move by their grab bars, dock to each other and fold away; HudLayout
## keeps where they are. A folded card opens by itself when something goes wrong on it, and folds again after
## five quiet seconds (heromedel, 2026-10-31).

const PAD := 16.0
const CARD_NAMES := {"top": "MAWJIG AND DRIVE", "ship": "SHIP", "crew": "CREW", "power": "SYSTEMS", "subsystems": "SUBSYSTEMS", "weapons": "WEAPONS", "specials": "SPECIALS", "status": "SHIP STATUS"}
const FOLDED_HEIGHT := 26.0
const FOLD_BACK_SECONDS := 5.0
const OPACITY := {"85%": 0.86, "100%": 1.0, "70%": 0.7}

var screen: PlayerView
var box_rect := Rect2()
var _regions: Array = []             # {rect, left: Callable, right: Callable, tooltip: String}
var _hover_region: Dictionary = {}
var _hover_time := 0.0
var _message := ""
var _message_time := 0.0
var _time := 0.0
var layout := HudLayout.load_saved()
var _drag_grab := Vector2.ZERO        # where on the card the grab bar was taken
var _trouble: Dictionary = {}         # card -> how much is wrong on it, to notice when it gets worse
var _peeking: Dictionary = {}         # folded card -> time of its last change, while it shows itself
var _last_sizes: Dictionary = {}      # card -> its size when it last had something to show
var _placing: Dictionary = {}         # cards being placed this frame


func _ready() -> void:
	add_to_group("battle_hud")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func flash_message(text: String) -> void:
	_message = text
	_message_time = 2.5


func _process(delta: float) -> void:
	_time += delta
	if layout.dragging != "" and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		layout.drop(layout.dragging, size)   # the release was missed (the HUD was hidden mid-drag)
	if _message_time > 0.0:
		_message_time -= delta
	var mouse := get_local_mouse_position()
	var region := {} if screen and screen.hold_pause else _region_at(mouse)
	if not _same_region(region, _hover_region):
		_hover_time = 0.0
	else:
		_hover_time += delta
	_hover_region = region   # the fresh copy, so a tooltip shows the latest numbers
	queue_redraw()


func _input(event: InputEvent) -> void:
	if screen == null or screen.encounter == null or not is_visible_in_tree():
		return
	if screen.hold_pause:
		return   # a window is open over the HUD: its clicks are the window's
	if layout.dragging != "":
		# A card is being moved: it follows the mouse and lands where the button is let go
		if event is InputEventMouseMotion:
			layout.drag_to(layout.dragging, get_local_mouse_position() - _drag_grab, size)
			get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			layout.drop(layout.dragging, size)
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		for id in _peeking.keys():   # clicking a card that opened by itself keeps it open
			if layout.rects.has(id) and layout.rects[id].has_point(get_local_mouse_position()):
				_peeking.erase(id)
				layout.set_folded(id, false)
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		var region := _region_at(get_local_mouse_position())
		if region.is_empty():
			return
		var action: Callable = region.left if event.button_index == MOUSE_BUTTON_LEFT else region.right
		if action.is_valid():
			action.call()
		get_viewport().set_input_as_handled()


## Regions are rebuilt every frame with fresh callables, so the same spot is recognised by its place.
func _same_region(a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() or b.is_empty():
		return a.is_empty() and b.is_empty()
	return a.rect == b.rect


func _region_at(point: Vector2) -> Dictionary:
	for index in range(_regions.size() - 1, -1, -1):
		if _regions[index].rect.has_point(point):
			return _regions[index]
	return {}


func _region(rect: Rect2, left: Callable, tooltip: String = "", right: Callable = Callable()) -> void:
	_regions.append({"rect": rect, "left": left, "right": right, "tooltip": tooltip})


# --- Drawing --------------------------------------------------------------------------------------------------

func _draw() -> void:
	_regions.clear()
	if screen == null or screen.encounter == null:
		return
	var ship := screen.selected_ship
	layout.rects.clear()
	layout.hidden.clear()
	# Corner cards first, so a card in the middle of an edge knows where they are and moves aside for them
	var ids: Array = HudLayout.DEFAULTS.keys()
	ids.sort_custom(func(a, b): return not layout.is_centred(a) and layout.is_centred(b))
	for id in ids:
		if id in ["top", "status"] or (ship and not ship.is_gone()):
			_draw_card(id, ship)
	_draw_enemies()
	_draw_overlays()
	_draw_tooltip()


# --- Cards ----------------------------------------------------------------------------------------------------

## Draws one card where the layout puts it (its host first, if it is docked), folded or open, with its grab bar.
func _draw_card(id: String, ship: Ship) -> void:
	if layout.rects.has(id) or _placing.has(id):
		return
	_placing[id] = true   # a guard: docks are checked for loops, but drawing must never recurse forever
	var host := layout.host_of(id)
	if host != "" and HudLayout.DEFAULTS.has(host) and (host in ["top", "status"] or ship):
		_draw_card(host, ship)
	_placing.erase(id)
	_watch(id, ship)
	var full := _card_size(id, ship)
	var folded := layout.is_folded(id) and not _peeking.has(id)
	var card_size := Vector2(clampf(full.x, 170.0, 260.0), FOLDED_HEIGHT) if folded and full != Vector2.ZERO else full
	if full == Vector2.ZERO:
		# Nothing to show: hold its place at its last size for cards docked to it, but don't draw it
		var held: Vector2 = _last_sizes.get(id, Vector2(170, 40))
		layout.rects[id] = Rect2(layout.place(id, held, size), held)
		layout.hidden[id] = true
		return
	_last_sizes[id] = card_size
	var at := layout.place(id, card_size, size)
	var rect := Rect2(at, card_size)
	layout.rects[id] = rect
	if folded:
		UiKit.draw_frame(self, rect, _panel(), UiColours.BORDER_DIM, 5.0)
		UiKit.draw_text(self, rect.position + Vector2(12, 18), CARD_NAMES[id], 13, UiColours.TEXT_DIM, UiKit.font_bold())
		_region(rect, func(): layout.set_folded(id, false), "%s is folded. Click to open it." % CARD_NAMES[id].capitalize())
	else:
		match id:
			"top": _draw_top_centre(at)
			"ship": _draw_ship_card(ship, at)
			"crew": _draw_crew_list(ship, at)
			"power": _draw_power(ship, at)
			"subsystems": _draw_subsystems(ship, at)
			"weapons": _draw_weapons(ship, at)
			"specials": _draw_specials(ship, at)
			"status": _draw_status_cards(at)
	if Settings.get_value("hud_layout", "Movable") == "Movable":
		_draw_grab_bar(id, rect, folded)


## How big a card is when open, worked out from what it shows; zero when it has nothing to show.
func _card_size(id: String, ship: Ship) -> Vector2:
	match id:
		"top":
			return Vector2(692, 74)
		"ship":
			var ships := screen.encounter.player_ships()
			var tabs := 44.0 if ships.size() > 1 else 0.0
			return Vector2(maxf(560.0, ships.size() * 178.0 - 8.0 if tabs > 0.0 else 0.0), 136.0 + tabs)
		"crew":
			return Vector2(290, ship.crew.filter(func(m): return not m.dead).size() * 54.0 + 36.0)
		"power":
			return Vector2(120.0 + _power_systems(ship, true).size() * SYSTEM_COLUMN + 10.0, POWER_HEIGHT)
		"subsystems":
			var count := _power_systems(ship, false).size()
			return Vector2(count * SYSTEM_COLUMN + 20.0, POWER_HEIGHT) if count > 0 else Vector2.ZERO
		"weapons":
			if ship.weapons.filter(func(s): return s.def.type != "suit").is_empty() and ship.system_by("weapons") == null:
				return Vector2.ZERO
			return _weapons_card_size(ship)
		"specials":
			var count := _special_buttons(ship).size()
			return Vector2(170, count * 38.0 + 40.0) if count > 0 else Vector2.ZERO
		"status":
			var ships := _status_ships()
			var tall := 24.0
			for each in ships:
				tall += (STATUS_CARD.y if _status_card_open(each) else STATUS_FOLDED) + 6.0
			return Vector2(STATUS_CARD.x + 16.0, tall) if not ships.is_empty() else Vector2.ZERO
	return Vector2.ZERO


## The grab bar: a small tab on the card's top edge to drag it by, with a button to fold or open it. It stays
## faint until the mouse comes near.
func _draw_grab_bar(id: String, rect: Rect2, folded: bool) -> void:
	var handle := Rect2(rect.position.x + rect.size.x * 0.5 - 34.0, rect.position.y - 7.0, 68.0, 12.0)
	var fold := Rect2(handle.end.x + 4.0, handle.position.y, 16.0, 12.0)
	var near := rect.grow(6.0).has_point(get_local_mouse_position()) or layout.dragging == id
	var alpha := 0.95 if near else 0.3
	for part in [handle, fold]:
		draw_rect(part, Color(UiColours.PANEL_LIGHT, alpha))
		draw_rect(part, Color(UiColours.BORDER, alpha * 0.8), false, 1.0)
	for dot in 4:
		draw_circle(handle.position + Vector2(22.0 + dot * 8.0, 6.0), 1.6, Color(UiColours.TEXT, alpha))
	draw_line(fold.get_center() - Vector2(4, 0), fold.get_center() + Vector2(4, 0), Color(UiColours.TEXT, alpha), 1.5)
	if folded:
		draw_line(fold.get_center() - Vector2(0, 4), fold.get_center() + Vector2(0, 4), Color(UiColours.TEXT, alpha), 1.5)
	_region(handle, func(): _start_drag(id), "Drag to move this card; drop it against another card's side to dock it there. Right click puts it back.", func(): _reset_card(id))
	_region(fold, func(): _toggle_fold(id), "Fold this card to its bar, or open it.")


func _start_drag(id: String) -> void:
	_drag_grab = get_local_mouse_position() - layout.rects[id].position
	layout.drag_to(id, layout.rects[id].position, size)


func _toggle_fold(id: String) -> void:
	_peeking.erase(id)
	layout.set_folded(id, not layout.is_folded(id))


func _reset_card(id: String) -> void:
	layout.reset_card(id)


## Notices when something gets worse on a card. A folded card then shows itself, and folds again five quiet
## seconds later unless the player clicks it (settings: Collapsed Cards Reopen on Change, Reopened Cards Fold
## Back).
func _watch(id: String, ship: Ship) -> void:
	var trouble := _card_trouble(id, ship)
	var key := "%s:%d" % [id, ship.get_instance_id() if ship else 0]   # per ship, so switching ships isn't a change
	var worse := trouble > float(_trouble.get(key, trouble)) + 0.01
	_trouble[key] = trouble
	if not layout.is_folded(id):
		_peeking.erase(id)
		return
	if worse and Settings.get_value("collapsed_cards_reopen", true):
		_peeking[id] = _time
	elif _peeking.has(id) and Settings.get_value("reopened_cards_fold_back", true) and _time - float(_peeking[id]) > FOLD_BACK_SECONDS:
		_peeking.erase(id)


## How much is wrong on a card: it rises when crew are hurt, hull or shields are lost, or systems and weapons
## are damaged or lose power, and falls as things recover.
func _card_trouble(id: String, ship: Ship) -> float:
	if ship == null or ship.is_gone():
		return 0.0
	var trouble := 0.0
	match id:
		"crew":
			for member in ship.crew:
				trouble += 100.0 if member.dead else (member.max_health - member.health)
				if not member.dead and (member.stun_ticks > 0 or member.suffocating or member.task in ["fighting", "extinguishing"]):
					trouble += 20.0
		"ship":
			trouble = (ship.max_hull - ship.hull) * 10.0 + ship.max_shield_layers() - ship.shield_layers
		"power", "subsystems":
			for system in _power_systems(ship, id == "power"):
				trouble += system.damage * 10.0 + system.ion * 5.0 + (10.0 if system.spored else 0.0) + system.level - ship.system_power(system)
		"weapons":
			for slot in ship.weapons:
				trouble += 0.0 if slot.powered else 10.0
		"status":
			trouble = 0.0
			for each in _status_ships():
				trouble += _status_trouble(each)
	return trouble


func _panel() -> Color:
	return Color(UiColours.PANEL, OPACITY.get(Settings.get_value("hud_card_opacity", "85%"), 0.86))


# --- Ship status cards (GV 14H) ----------------------------------------------------------------------------------

const STATUS_CARD := Vector2(176, 118)          # every ship's status card is this size
const STATUS_PLAN_TALL := Rect2(96, 8, 72, 102)  # where the deck plan sits: beside the bars when ships point up
const STATUS_PLAN_WIDE := Rect2(8, 46, 160, 64)  # and under them when the battlefield is turned on its side
const STATUS_FOLDED := 30.0                      # a folded status card: the ship's name and its hull bar

var _status_folded: Dictionary = {}    # ship -> true while the player has its status card folded
var _status_trouble_seen: Dictionary = {}   # ship -> how much was wrong aboard at the last look
var _status_shown_at: Dictionary = {}  # folded ship -> when its card last showed itself


## The ships this player has a status card for: every living ship they command; the Admiral commands them all.
func _status_ships() -> Array:
	var found: Array = []
	for ship in screen.encounter.player_ships():
		if not ship.is_gone() and (screen.is_admiral() or ship.commanded_by(screen.player_id)):
			found.append(ship)
	return found


## How much is wrong aboard a ship, for its status card: it reopens a folded card when this rises.
func _status_trouble(ship: Ship) -> float:
	var trouble := (ship.max_hull - ship.hull) * 10.0 + (ship.max_shield_layers() - ship.shield_layers) * 2.0
	for room in ship.rooms:
		trouble += room.fires.size() * 5.0 + room.breaches.size() * 5.0 + (10.0 if room.oxygen < 0.5 else 0.0)
		trouble += ship.crew_in_room(room.index, 1 - ship.side).size() * 20.0
	for system in ship.systems:
		trouble += system.damage * 10.0
	return trouble


## One small card for each ship the player commands: its hull, its shields and a deck plan that shows fire,
## breaches, damage, air and intruders room by room. A player can look at an enemy and still see their own ship
## hit. A click selects the ship and jumps to it.
func _draw_status_cards(at: Vector2) -> void:
	var ships := _status_ships()
	var whole := Rect2(at, _card_size("status", null))
	UiKit.draw_frame(self, whole, _panel())
	UiKit.draw_text(self, at + Vector2(10, 16), "SHIP STATUS", 12, UiColours.TEXT_DIM, UiKit.font_bold())
	var y := 22.0
	for ship: Ship in ships:
		var open := _status_card_open(ship)
		if open:
			_draw_status_card(ship, at + Vector2(8, y))
		else:
			_draw_folded_status_card(ship, at + Vector2(8, y))
		# its own fold button, at the card's top right
		var fold := Rect2(at + Vector2(8 + STATUS_CARD.x - 20, y + 4), Vector2(15, 13))
		draw_rect(fold, Color(0.04, 0.06, 0.1, 0.8))
		draw_rect(fold, UiColours.BORDER_DIM, false, 1.0)
		draw_line(fold.get_center() + Vector2(-4, 0), fold.get_center() + Vector2(4, 0), UiColours.TEXT_DIM, 1.5)
		if _status_folded.get(ship, false):
			draw_line(fold.get_center() + Vector2(0, -4), fold.get_center() + Vector2(0, 4), UiColours.TEXT_DIM, 1.5)
		_region(fold, func():
			_status_folded[ship] = not _status_folded.get(ship, false)
			_status_shown_at.erase(ship), "Fold this ship's card, or open it. A folded card opens by itself when the ship is hit, burning, breached or boarded.")
		y += (STATUS_CARD.y if open else STATUS_FOLDED) + 6.0


## Whether a ship's status card shows in full. A card the player folded opens by itself when things get worse
## aboard (a hit, a fire, a breach, damage, boarders), stays open while the ship burns, is breached or has
## intruders, and folds again five quiet seconds later (heromedel, 2026-11-13; the same settings as the HUD's
## other cards).
func _status_card_open(ship: Ship) -> bool:
	var trouble := _status_trouble(ship)
	var worse := trouble > float(_status_trouble_seen.get(ship, trouble)) + 0.01
	_status_trouble_seen[ship] = trouble
	if not _status_folded.get(ship, false):
		return true
	if not Settings.get_value("collapsed_cards_reopen", true):
		return false
	var in_danger := false
	for room in ship.rooms:
		in_danger = in_danger or not room.fires.is_empty() or not room.breaches.is_empty() or not ship.crew_in_room(room.index, 1 - ship.side).is_empty()
	if worse or in_danger:
		_status_shown_at[ship] = _time
	if not _status_shown_at.has(ship):
		return false
	if Settings.get_value("reopened_cards_fold_back", true) and _time - float(_status_shown_at[ship]) > FOLD_BACK_SECONDS:
		_status_shown_at.erase(ship)
		return false
	return true


## A folded status card: the ship's name and hull in one line. A click still selects the ship and jumps to it.
func _draw_folded_status_card(ship: Ship, at: Vector2) -> void:
	var rect := Rect2(at, Vector2(STATUS_CARD.x, STATUS_FOLDED))
	var chosen := ship == screen.selected_ship
	UiKit.draw_frame(self, rect, UiColours.PANEL_LIGHT if chosen else UiColours.PANEL_DARK, UiColours.BORDER if chosen else UiColours.BORDER_DIM, 5.0)
	UiKit.draw_text(self, at + Vector2(8, 15), ship.name.left(18), 12, UiColours.TEXT, UiKit.font_bold())
	var fraction := float(ship.hull) / maxf(1.0, ship.max_hull)
	draw_rect(Rect2(at + Vector2(8, 20), Vector2(STATUS_CARD.x - 34, 5)), UiColours.BAR_EMPTY)
	draw_rect(Rect2(at + Vector2(8, 20), Vector2((STATUS_CARD.x - 34) * fraction, 5)), UiColours.hull_colour(fraction))
	_region(rect, func():
		screen.select_ship(ship)
		screen.focus_ship(ship), "%s: hull %d of %d. Click to select the ship and look at it." % [ship.name, ship.hull, ship.max_hull])


func _draw_status_card(ship: Ship, at: Vector2) -> void:
	var rect := Rect2(at, STATUS_CARD)
	var chosen := ship == screen.selected_ship
	var sideways := not is_zero_approx(ShipView.view_turn)      # the plan lies the way the ship does on the screen
	var plan_box := STATUS_PLAN_WIDE if sideways else STATUS_PLAN_TALL
	var bar_width := 110.0 if sideways else 80.0
	UiKit.draw_frame(self, rect, UiColours.PANEL_LIGHT if chosen else UiColours.PANEL_DARK, UiColours.BORDER if chosen else UiColours.BORDER_DIM, 6.0)
	UiKit.draw_text(self, at + Vector2(8, 16), ship.name.left(20 if sideways else 13), 13, UiColours.TEXT, UiKit.font_bold())
	# Hull bar and shield pips
	var fraction := float(ship.hull) / maxf(1.0, ship.max_hull)
	draw_rect(Rect2(at + Vector2(8, 22), Vector2(bar_width, 6)), UiColours.BAR_EMPTY)
	draw_rect(Rect2(at + Vector2(8, 22), Vector2(bar_width * fraction, 6)), UiColours.hull_colour(fraction))
	var pips_at := at + (Vector2(128, 25) if sideways else Vector2(12, 40))
	for layer in ship.max_shield_layers():
		draw_circle(pips_at + Vector2(layer * 10, 0), 4, UiColours.SHIELD_BLUE if layer < ship.shield_layers else Color(0.15, 0.15, 0.25))
	UiKit.draw_text(self, at + (Vector2(8, 40) if sideways else Vector2(8, 60)), "%d/%d" % [ship.hull, ship.max_hull], 11, UiColours.TEXT_DIM, UiKit.font_bold())
	# The deck plan, turned as the view is and fitted into its box
	var floor_rect := ship.design.floor_rect()
	var turned := Rect2(floor_rect.position.rotated(ShipView.view_turn), Vector2.ZERO).expand(floor_rect.end.rotated(ShipView.view_turn)) \
			.expand(Vector2(floor_rect.end.x, floor_rect.position.y).rotated(ShipView.view_turn)).expand(Vector2(floor_rect.position.x, floor_rect.end.y).rotated(ShipView.view_turn))
	var fit := minf(plan_box.size.x / turned.size.x, plan_box.size.y / turned.size.y)
	var origin := at + plan_box.position + (plan_box.size - turned.size * fit) * 0.5 - turned.position * fit
	var said := PackedStringArray()
	var fires := 0
	var breaches := 0
	var intruders := 0
	for room in ship.rooms:
		var corner := ship.design.cell_top_left(room.rect.position)
		var far := corner + Vector2(room.rect.size) * ShipDesign.TILE
		var room_rect := Rect2(origin + corner.rotated(ShipView.view_turn) * fit, Vector2.ZERO).expand(origin + far.rotated(ShipView.view_turn) * fit)
		var fill := Color(0.2, 0.25, 0.33).lerp(UiColours.LOW_AIR, clampf(1.0 - room.oxygen, 0.0, 1.0) * 0.65)     # air as a tint
		if not room.fires.is_empty():
			fill = Color("#ff7a2a")
			fires += 1
		draw_rect(room_rect, fill)
		var damaged: bool = room.systems.any(func(system: ShipSystem): return system.damage > 0)
		draw_rect(room_rect, UiColours.DAMAGED_RED if damaged else Color(0.05, 0.07, 0.1), false, 1.5 if damaged else 1.0)
		var middle := room_rect.get_center()
		if not room.fires.is_empty():
			draw_colored_polygon(PackedVector2Array([middle + Vector2(-3, 3), middle + Vector2(0, -4), middle + Vector2(3, 3)]), Color("#fff0a0"))
		elif not room.breaches.is_empty():
			draw_circle(middle, 3.2, Color(0.02, 0.02, 0.05))
			draw_arc(middle, 3.2, 0, TAU, 10, Color("#9fd0ff"), 1.0, true)
		breaches += 1 if not room.breaches.is_empty() else 0
		var foes := ship.crew_in_room(room.index, 1 - ship.side).size()
		intruders += foes
		for foe in mini(foes, 3):
			draw_circle(Vector2(room_rect.position.x + 3.5 + foe * 6.0, room_rect.end.y - 3.5), 2.4, UiColours.ENEMY_RED)
	if fires > 0:
		said.append("fire in %d room%s" % [fires, "" if fires == 1 else "s"])
	if breaches > 0:
		said.append("%d room%s breached" % [breaches, "" if breaches == 1 else "s"])
	if intruders > 0:
		said.append("%d intruder%s aboard" % [intruders, "" if intruders == 1 else "s"])
	var state := ("\n" + ", ".join(said).capitalize() + ".") if not said.is_empty() else ""
	_region(rect, func():
		screen.select_ship(ship)
		screen.focus_ship(ship), "%s: hull %d of %d.%s\nRooms show fire, a breach, damage (a red edge), thin air (a red tint) and intruders (red dots). Click to select the ship and look at it." % [ship.name, ship.hull, ship.max_hull, state])


func _draw_squad_tabs(at: Vector2) -> float:
	var y := at.y
	var ships := screen.encounter.player_ships()
	if ships.size() <= 1:
		return y
	var x := at.x
	for ship in ships:
		var rect := Rect2(x, y, 170, 34)
		var chosen := ship == screen.selected_ship
		var gone := ship.is_gone()
		UiKit.draw_frame(self, rect, UiColours.PANEL_LIGHT if chosen else UiColours.PANEL, UiColours.BORDER if chosen else UiColours.BORDER_DIM, 7.0)
		UiKit.draw_text(self, rect.position + Vector2(10, 22), ship.name if not gone else ship.name + (" (clear)" if ship.escaped and not ship.destroyed else " (lost)"), 15, UiColours.TEXT if not gone else UiColours.TEXT_DIM, UiKit.font_bold())
		if not gone:
			var fraction := float(ship.hull) / ship.max_hull
			draw_rect(Rect2(rect.position + Vector2(10, 27), Vector2(150 * fraction, 3)), UiColours.hull_colour(fraction))
			_region(rect, func(): screen.select_ship(ship), "Select this ship. Tab cycles through the squad.")
		x += 178
	return y + 44


func _draw_ship_card(ship: Ship, card_at: Vector2) -> void:
	var at := Vector2(card_at.x, _draw_squad_tabs(card_at))
	var rect := Rect2(at, Vector2(560, 136))
	UiKit.draw_frame(self, rect, _panel())
	UiKit.draw_text(self, at + Vector2(16, 30), ship.name.to_upper(), 24, UiColours.TEXT, UiKit.font_title())
	UiKit.draw_text(self, at + Vector2(16, 52), "%s  ·  %s" % [ship.design.class_text, ship.race.name], 15, UiColours.TEXT_DIM)
	# Hull: one segment per point, as the genre shows it
	var fraction := float(ship.hull) / maxf(1.0, ship.max_hull)
	var bar_at := at + Vector2(16, 66)
	UiKit.draw_text(self, bar_at + Vector2(0, 17), "HULL", 15, UiColours.TEXT_DIM, UiKit.font_bold())
	var segments := ship.max_hull
	var bar_width := 420.0
	var segment := bar_width / segments
	for index in segments:
		var cell := Rect2(bar_at + Vector2(52 + index * segment, 2), Vector2(maxf(1.0, segment - 2.0), 18))
		draw_rect(cell, UiColours.hull_colour(fraction) if index < ship.hull else UiColours.BAR_EMPTY)
	UiKit.draw_text(self, bar_at + Vector2(480, 17), "%d/%d" % [ship.hull, ship.max_hull], 16, UiColours.TEXT, UiKit.font_bold())
	_region(Rect2(bar_at, Vector2(520, 22)), Callable(), "Hull: the ship is destroyed when it reaches zero. Repair it at a store.")
	# Shields
	var shield_at := at + Vector2(16, 100)
	UiKit.draw_text(self, shield_at + Vector2(0, 16), "SHIELDS", 15, UiColours.TEXT_DIM, UiKit.font_bold())
	var max_layers := maxi(ship.max_shield_layers(), ship.shield_layer_capacity())
	var x := 86.0
	for index in max_layers:
		var centre := shield_at + Vector2(x + 12, 10)
		var up := index < ship.shield_layers
		draw_circle(centre, 11, Color(0.1, 0.16, 0.28))
		if up:
			draw_circle(centre, 9, UiColours.SHIELD_BLUE)
			draw_circle(centre + Vector2(-3, -3), 3, Color(1, 1, 1, 0.6))
		elif index == ship.shield_layers and index < ship.max_shield_layers():
			draw_arc(centre, 8, -PI / 2, -PI / 2 + TAU * ship.shield_progress / Ship.SHIELD_LAYER_TICKS, 20, UiColours.SHIELD_BLUE, 3.0, true)
		draw_arc(centre, 11, 0, TAU, 24, UiColours.BORDER_DIM, 1.2, true)
		x += 28
	if ship.has_system("supershield"):
		for index in 5:
			var centre := shield_at + Vector2(x + 10 + index * 18, 10)
			draw_circle(centre, 7, UiColours.SUPERSHIELD if index < ship.supershield else Color(0.25, 0.12, 0.22))
		x += 100
	_region(Rect2(shield_at, Vector2(x + 10, 22)), Callable(), "Shield layers. Each stops one laser or flak shot, then recharges. Missiles and bombs pass through.")
	# Evasion and air
	var evasion := ship.evasion()
	var air := 0.0
	for room in ship.rooms:
		air += room.oxygen
	air /= maxf(1.0, ship.rooms.size())
	var stats_at := at + Vector2(300, 116)
	UiKit.draw_text(self, stats_at, "EVASION %d%%" % evasion, 16, UiColours.TEXT if evasion > 0 else UiColours.WARNING, UiKit.font_bold())
	UiKit.draw_text(self, stats_at + Vector2(140, 0), "AIR %d%%" % int(air * 100.0), 16, UiColours.TEXT if air > 0.5 else UiColours.DAMAGED_RED, UiKit.font_bold())
	_region(Rect2(stats_at + Vector2(0, -18), Vector2(130, 24)), Callable(), "Evasion: the chance an incoming shot misses. It needs Engines powered and a pilot at Piloting.")
	_region(Rect2(stats_at + Vector2(140, -18), Vector2(110, 24)), Callable(), "The ship's air. Crew who breathe suffocate in rooms without it. Life Support refills it.")


func _draw_crew_list(ship: Ship, at: Vector2) -> void:
	var members: Array[CrewMember] = []
	for member in ship.crew:
		if not member.dead:
			members.append(member)
	var y := at.y
	for member in members:
		var rect := Rect2(at.x, y, 290, 50)
		var chosen := screen.selected_crew.has(member)   # this player's selection, not another's
		UiKit.draw_frame(self, rect, UiColours.PANEL_LIGHT if chosen else _panel(), UiColours.POWER_GREEN if chosen else UiColours.BORDER_DIM, 6.0)
		CrewPortraits.draw_token(self, member.race.id, member.name, rect.position + Vector2(22, 25), 16.0, UiColours.POWER_GREEN, 2.0, member.subtype)
		UiKit.draw_text(self, rect.position + Vector2(46, 20), member.display_name(), 16, UiColours.TEXT, UiKit.font_bold())
		if member.side == 0 and member.rank_due() >= 0:
			var mark := rect.position + Vector2(rect.size.x - 12, 12)   # a gold diamond: a promotion is due
			draw_colored_polygon(PackedVector2Array([mark + Vector2(0, -6), mark + Vector2(5, 0), mark + Vector2(0, 6), mark + Vector2(-5, 0)]), Color("#ffd46b"))
		var fraction := member.health_fraction()
		draw_rect(Rect2(rect.position + Vector2(46, 29), Vector2(120, 7)), UiColours.BAR_EMPTY)
		draw_rect(Rect2(rect.position + Vector2(46, 29), Vector2(120 * fraction, 7)), UiColours.hull_colour(fraction))
		if member.healing:
			var pulse := 0.5 + 0.5 * sin(_time * 6.0)
			draw_rect(Rect2(rect.position + Vector2(46, 29), Vector2(120 * fraction, 7)), Color(1, 1, 1, 0.35 * pulse))
		# What they are doing, and where: "manning" over "Piloting"
		var status := _crew_status(member)
		var place := _crew_place(member)
		var status_colour := UiColours.POWER_GREEN if status == "healing" else (UiColours.WARNING if status in ["fire!", "fighting", "stunned", "no air!"] else UiColours.TEXT)
		UiKit.draw_text(self, rect.position + Vector2(rect.size.x - 10, 21), status, 13, status_colour, UiKit.font_bold(), HORIZONTAL_ALIGNMENT_RIGHT, 0)
		UiKit.draw_text(self, rect.position + Vector2(rect.size.x - 10, 39), place, 12, UiColours.TEXT_DIM, null, HORIZONTAL_ALIGNMENT_RIGHT, 0)
		_region(rect, func(): screen.select_crew_member(member, Input.is_key_pressed(KEY_SHIFT)), _crew_tooltip(member))
		y += 54
	var buttons_at := Vector2(at.x, y + 4)
	_button(Rect2(buttons_at, Vector2(142, 32)), "TO STATIONS", func(): screen.return_to_stations(), "Send this ship's crew back to their saved stations. Hotkey: Enter")
	_button(Rect2(buttons_at + Vector2(148, 0), Vector2(142, 32)), "SAVE STATIONS", func(): screen.save_stations(), "Save where every crew member stands now as their station.")


func _crew_status(member: CrewMember) -> String:
	if member.offline:
		return "not broadcast"
	if member.mind_ticks > 0:
		return "mind controlled!"
	if member.crossing:
		return "crossing in a suit"
	if member.in_suit:
		return "in a battlesuit"
	if member.suffocating:
		return "no air!"
	match member.task:
		"manning":
			return "manning"
		"repairing", "patching":
			return "repairing"
		"extinguishing":
			return "fire!"
		"fighting":
			return "fighting"
		"breaking":
			return "breaking a door"
		"sabotaging":
			return "sabotaging"
		"walking":
			return "moving"
		"stunned":
			return "stunned"
	if member.healing:
		return "healing"
	return "boarding" if member.ship != member.home else "standing by"


## Where they are doing it: the station they man, the system they repair, the room they stand in or are
## walking to.
func _crew_place(member: CrewMember) -> String:
	if member.offline:
		return "held in the array"
	if member.in_suit:
		return "outside"
	var ship := member.ship
	var room_index := ship.room_at(member.destination if member.task == "walking" else member.cell)
	if room_index < 0:
		room_index = ship.room_at(member.cell)
	if member.task == "manning":
		var names := PackedStringArray()
		for system in ship.systems:
			if system.manned_by == member:
				names.append(system.display_name())
		if not names.is_empty():
			return ", ".join(names)
	var place := _room_label(ship, room_index)
	if member.task == "walking":
		place = "to " + place
	if member.ship != member.home:
		place += " (%s)" % ship.name
	return place


func _room_label(ship: Ship, room_index: int) -> String:
	if room_index < 0:
		return ""
	var room := ship.rooms[room_index]
	for system in room.systems:
		if system.behaviour != "power_core":
			return system.display_name()
	if not room.name.is_empty():
		return room.name
	return "Room %d" % (room_index + 1)


func _crew_tooltip(member: CrewMember) -> String:
	var lines := PackedStringArray()
	lines.append("%s, %s" % [member.display_name(), member.race.singular])
	if member.side == 0 and member.rank_due() >= 0:
		lines.append("A promotion to %s is due: the ship screen's Promote." % CrewMember.RANK_TITLE[member.rank_due()])
	lines.append("Health %d / %d" % [int(member.health), int(member.max_health)])
	for skill in CrewMember.SKILLS:
		var level := member.skill_level(skill)
		var points := int(member.xp[skill])
		var next := " (%d / %d)" % [points, int(CrewMember.LEVEL_XP[level])] if level < 2 else ""
		lines.append("%s: %s%s" % [skill.capitalize(), ["untrained", "level 1", "level 2"][level], next])
	lines.append(member.race.traits_text)
	return "\n".join(lines)


func _button(rect: Rect2, text: String, action: Callable, tooltip: String = "", enabled: bool = true, lit: bool = false) -> void:
	var hovered := rect.has_point(get_local_mouse_position()) and enabled
	var fill := UiColours.PANEL_LIGHT.lightened(0.18) if hovered else UiColours.PANEL_LIGHT
	if lit:
		fill = Color(0.18, 0.42, 0.24, 0.95) if not hovered else Color(0.24, 0.55, 0.3, 0.95)
	if not enabled:
		fill = UiColours.PANEL_DARK
	UiKit.draw_frame(self, rect, fill, UiColours.BORDER if enabled else Color(UiColours.BORDER_DIM, 0.3), 6.0)
	UiKit.draw_text(self, rect.position + Vector2(0, rect.size.y * 0.5 + 6), text, 15, UiColours.TEXT if enabled else Color(UiColours.TEXT_DIM, 0.5), UiKit.font_bold(), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x)
	_region(rect, (func(): Sfx.play("click"); action.call()) if enabled else Callable(), tooltip)


# --- Power ----------------------------------------------------------------------------------------------------

const SYSTEM_COLUMN := 44.0
const POWER_HEIGHT := 182.0
const ICON_BASE := 42.0             # how far above the card's bottom a system's icon sits; its short name goes under it
const SHORT_NAMES := {"eva_dock": "EVA", "shields": "SHLD", "engines": "ENG", "weapons": "WPN", "oxygen": "AIR", "medbay": "MED", "teleporter": "TELE", "cloaking": "CLOAK", "evb_dock": "EVB", "hacking": "HACK", "mind_control": "MIND", "aaa": "ARRAY", "supershield": "SUPER", "piloting": "PILOT", "sensors": "SENS", "doors": "DOORS", "battery": "BATT", "growth_organ": "GROW", "servicing_core": "CORE", "clone_bay": "GROW", "lymph_gland": "LYMPH", "hull_polarizer": "HULL"}
const POWER_BAR := 9.0


## The systems that draw power (`main`) or the subsystems that don't, in their display order.
func _power_systems(ship: Ship, main: bool) -> Array:
	var systems: Array = ship.systems.filter(func(s): return s.behaviour != "power_core" and s.def.draws_power == main)
	systems.sort_custom(func(a, b): return a.def.order < b.def.order)
	return systems


func _draw_power(ship: Ship, at: Vector2) -> void:
	var main_systems := _power_systems(ship, true)
	var bottom := at.y + POWER_HEIGHT
	var x := at.x
	var bar_height := POWER_BAR
	var rect := Rect2(at, _card_size("power", ship))
	UiKit.draw_frame(self, rect, _panel())
	UiKit.draw_text(self, at + Vector2(12, 22), "SYSTEMS", 13, UiColours.TEXT_DIM, UiKit.font_bold())
	# The power source: reactor bars, the AZC, or nothing for a self-powered ship
	var source_at := Vector2(x + 14, bottom - ICON_BASE)
	match ship.reactor_type:
		"pool":
			var total := ship.reactor_total()
			var free := ship.reactor_free()
			var shown := mini(total, 10)
			for index in shown:
				var cell := Rect2(source_at + Vector2(0, -index * (bar_height + 2) - bar_height), Vector2(30, bar_height))
				draw_rect(cell, UiColours.player_power(ship.race) if index < free else UiColours.BAR_EMPTY)
			UiKit.draw_text(self, source_at + Vector2(38, -2), "%d of %d" % [free, total], 15, UiColours.TEXT, UiKit.font_bold())
			UiKit.draw_text(self, source_at + Vector2(38, 18), "POWER FREE", 11, UiColours.TEXT_DIM, UiKit.font_bold())
			_region(Rect2(source_at + Vector2(0, -150), Vector2(100, 170)), Callable(), "Reactor: free power is lit. Click a system's bars to give it power; right click takes it away.")
		"core":
			var running := ship.core_load()
			var capacity := ship.core_capacity()
			draw_circle(source_at + Vector2(30, -70), 26, Color("#20262f"))
			draw_arc(source_at + Vector2(30, -70), 22, 0, TAU, 32, Color(UiColours.player_power(ship.race), 0.6 + 0.3 * sin(_time * 2.4)), 3.0, true)
			SystemIcons.draw(self, "azc", source_at + Vector2(30, -70), 26, UiColours.player_power(ship.race))
			for index in capacity:
				var pip := source_at + Vector2(8 + (index % 4) * 16, -32 + (index / 4) * 14)
				draw_rect(Rect2(pip, Vector2(12, 8)), UiColours.player_power(ship.race) if index < running else UiColours.BAR_EMPTY)
			UiKit.draw_text(self, source_at + Vector2(0, 18), "AZC LV%d  %d/%d" % [ship.reactor_level, running, capacity], 12, UiColours.TEXT_DIM, UiKit.font_bold())
			_region(Rect2(source_at + Vector2(0, -110), Vector2(100, 130)), Callable(), "Armoured ZeroPoint Core: any system joined to it by unbroken conduits has full power. Its level sets how many power-hungry systems run at once. Click a system to switch it on or off.")
		_:
			UiKit.draw_text(self, source_at + Vector2(0, -2), "SELF-", 14, UiColours.TEXT_DIM, UiKit.font_bold())
			UiKit.draw_text(self, source_at + Vector2(0, 16), "POWERED", 14, UiColours.TEXT_DIM, UiKit.font_bold())
	x += 120.0
	for system in main_systems:
		_draw_system_column(ship, system, Vector2(x, bottom - ICON_BASE), SYSTEM_COLUMN, bar_height, true)
		x += SYSTEM_COLUMN


## The subsystems (piloting, sensors, doors and the like): their own card, docked beside the systems at first.
func _draw_subsystems(ship: Ship, at: Vector2) -> void:
	UiKit.draw_frame(self, Rect2(at, _card_size("subsystems", ship)), _panel())
	UiKit.draw_text(self, at + Vector2(12, 22), "SUBSYSTEMS", 13, UiColours.TEXT_DIM, UiKit.font_bold())
	var x := at.x + 10.0
	for system in _power_systems(ship, false):
		_draw_system_column(ship, system, Vector2(x, at.y + POWER_HEIGHT - ICON_BASE), SYSTEM_COLUMN, POWER_BAR, false)
		x += SYSTEM_COLUMN


func _draw_system_column(ship: Ship, system: ShipSystem, base: Vector2, column: float, bar_height: float, main: bool) -> void:
	var power := ship.system_power(system)
	var level := system.level
	var colour := UiColours.player_power(ship.race)      # Player Power Color (GDD 14D)
	var bar_width := column - 14.0
	for index in level:
		var cell := Rect2(base + Vector2(4, -index * (bar_height + 2) - bar_height - 22), Vector2(bar_width, bar_height))
		var fill := UiColours.BAR_EMPTY
		var from_top := level - 1 - index
		if from_top < system.damage:
			fill = UiColours.DAMAGED_RED
		elif index < power:
			fill = colour
		elif index < system.usable_bars() and index >= system.working_bars():
			fill = UiColours.ION_BLUE
		draw_rect(cell, fill)
		if fill == UiColours.BAR_EMPTY:
			draw_rect(cell, Color(UiColours.BORDER_DIM, 0.35), false, 1.0)
	var icon_centre := base + Vector2(column * 0.5 - 3, 0)
	var icon_colour := colour if power > 0 else Color("#8b93a3")
	if system.is_broken() or system.spored or system.damage > 0:
		icon_colour = UiColours.DAMAGED_RED      # damaged or broken: red, as in the genre
	draw_circle(icon_centre, 15, Color(0.04, 0.06, 0.1))
	draw_arc(icon_centre, 15, 0, TAU, 24, icon_colour, 1.5, true)
	SystemIcons.draw(self, system.def.icon, icon_centre, 18, icon_colour)
	if system.manned_by:
		draw_circle(icon_centre + Vector2(12, -12), 4, UiColours.POWER_GREEN)
	if ship.reactor_type == "core" and not ship.system_connected(system):
		var flash := 0.5 + 0.5 * sin(_time * 9.0)
		draw_circle(icon_centre + Vector2(-12, -12), 5, Color(UiColours.DAMAGED_RED, flash))
	var rect := Rect2(base + Vector2(0, -level * (bar_height + 2) - 30), Vector2(column - 4, level * (bar_height + 2) + 48))
	var short_name: String = SHORT_NAMES.get(system.behaviour, system.def.name.left(5).to_upper()) + (" " + system.label if not system.label.is_empty() else "")
	UiKit.draw_text(self, icon_centre + Vector2(-column * 0.5, 28), short_name, 9, UiColours.TEXT_DIM, UiKit.font_bold(), HORIZONTAL_ALIGNMENT_CENTER, column)
	var button_at := Vector2(base.x + 1, maxf(base.y + ICON_BASE - POWER_HEIGHT + 26.0, rect.position.y - 22.0))
	for entry in _system_buttons(ship, system):
		_icon_button(Rect2(button_at, Vector2(column - 8, 20)), entry[0], entry[1], entry[2], entry[3], entry[4])
		button_at.y -= 23.0
	var tooltip := _system_tooltip(ship, system)
	if main and ship.reactor_type != "none":
		_region(rect, func(): screen.system_power(ship, system, true), tooltip, func(): screen.system_power(ship, system, false))
	else:
		_region(rect, Callable(), tooltip)


func _system_tooltip(ship: Ship, system: ShipSystem) -> String:
	var lines := PackedStringArray()
	lines.append("%s (level %d)" % [system.display_name(), system.level])
	lines.append(system.def.description)
	var note := system.def.level_note(system.level if system.behaviour != "shields" else system.level)
	if not note.is_empty():
		lines.append("Now: " + note)
	var state := PackedStringArray()
	state.append("power %d" % ship.system_power(system))
	if system.damage > 0:
		state.append("%d bar%s damaged" % [system.damage, "" if system.damage == 1 else "s"])
	if system.ion > 0:
		state.append("ionized")
	if system.spored:
		state.append("spored: repair to clear")
	if ship.reactor_type == "core" and not ship.system_connected(system):
		state.append("cut off from the AZC: repair its conduits")
	if system.def.manned:
		state.append("manned" if system.manned_by else "unmanned")
	lines.append("Status: " + ", ".join(state))
	if system.behaviour == "medbay":
		if ship.system_power(system) > 0:
			lines.append("Hurt crew standing in this room heal.")
		elif ship.reactor_type == "core":
			lines.append("Switch it on to heal crew standing in it; another system may need to go off first.")
		else:
			lines.append("Give it power to heal crew standing in it.")
	if system.def.draws_power and not system.def.hotkey.is_empty():
		lines.append("Add power: %s  ·  Remove power: Shift + %s" % [system.def.hotkey, system.def.hotkey])
	if system.def.draws_power and ship.reactor_type == "pool":
		lines.append("Click to add power, right click to remove.")
	elif system.def.draws_power and ship.reactor_type == "core":
		lines.append("Click to switch on or off.")
	return "\n".join(lines)


# --- Weapons --------------------------------------------------------------------------------------------------

const WEAPON_SLOT := Vector2(170, 86)


func _weapon_slots(ship: Ship) -> Array:
	return ship.weapons.filter(func(s): return s.def.type != "suit")


## The weapons a row at a time: one row for each weapon system the ship carries (GDD 8L), [system, its weapons].
func _weapon_rows(ship: Ship) -> Array:
	var slots := _weapon_slots(ship)
	var systems := ship.weapon_systems()
	if systems.size() <= 1:
		return [[systems[0] if not systems.is_empty() else null, slots]]
	var rows: Array = []
	for system in systems:
		rows.append([system, slots.filter(func(slot: WeaponSlot): return ship.weapon_system_of(slot) == system)])
	return rows


func _weapons_card_size(ship: Ship) -> Vector2:
	var rows := _weapon_rows(ship)
	var widest := 1
	for row in rows:
		widest = maxi(widest, row[1].size())
	return Vector2(widest * (WEAPON_SLOT.x + 8) + 16, rows.size() * (WEAPON_SLOT.y + 30) + 44)


## Each weapon system is its own row of slots, stacked upward with the first at the bottom, so the number keys keep
## their meaning (GDD 8L).
func _draw_weapons(ship: Ship, card_at: Vector2) -> void:
	var rows := _weapon_rows(ship)
	var slot_size := WEAPON_SLOT
	var card := _weapons_card_size(ship)
	var width := card.x
	var rect := Rect2(card_at, card)
	UiKit.draw_frame(self, rect, _panel())
	var at := card_at + Vector2(8, 30 + (rows.size() - 1) * (slot_size.y + 30))
	for index in rows.size():
		var weapons_system: ShipSystem = rows[index][0]
		var row_at := card_at + Vector2(8, 30 + (rows.size() - 1 - index) * (slot_size.y + 30))
		var title := "WEAPONS" if weapons_system == null or weapons_system.label.is_empty() else "WEAPONS %s" % weapons_system.label
		UiKit.draw_text(self, row_at + Vector2(0, -10), title, 15, UiColours.TEXT_DIM, UiKit.font_bold())
		if weapons_system:
			var capacity := ship.weapon_capacity(weapons_system) if ship.reactor_type != "pool" else weapons_system.working_bars()
			UiKit.draw_text(self, row_at + Vector2(112 if not weapons_system.label.is_empty() else 90, -10), "%d / %d power  ·  %d / %d slots" % [ship.powered_weapon_load(weapons_system), maxi(0, capacity), ship.weapons_on(weapons_system).size(), ship.weapon_slots(weapons_system)], 14, UiColours.TEXT_DIM)
		var row_slots: Array = rows[index][1]
		for place in row_slots.size():
			var slot: WeaponSlot = row_slots[place]
			_draw_weapon_slot(ship, slot, ship.weapons.find(slot), Rect2(row_at + Vector2(place * (slot_size.x + 8), 0), slot_size))
	var auto_rect := Rect2(at + Vector2(width - 16 - 150, slot_size.y + 6), Vector2(150, 30))
	_button(auto_rect, "AUTOFIRE", func(): screen.toggle_autofire(), "Autofire: weapons keep firing at their targets every time they charge. Hold Ctrl while aiming to do the opposite for that shot. Hotkey: V", true, screen.autofire_default)


func _draw_weapon_slot(ship: Ship, slot: WeaponSlot, index: int, rect: Rect2) -> void:
	var armed := screen.aim_slot == slot
	var needed := slot.charge_needed(ship.tech)
	var charge := clampf(slot.charge / maxf(1.0, needed * slot.def.charges), 0.0, 1.0)
	var border := UiColours.BORDER_DIM
	if armed:
		border = UiColours.ENEMY_RED if screen._aim_is_autofire() else UiColours.TARGET_YELLOW
	elif slot.powered and charge >= 1.0:
		border = UiColours.POWER_GREEN
	UiKit.draw_frame(self, rect, UiColours.PANEL_LIGHT if slot.powered else UiColours.PANEL_DARK, border, 7.0, 2.0 if armed else 1.5)
	UiKit.draw_text(self, rect.position + Vector2(10, 22), slot.def.short_name(), 16, UiColours.TEXT if slot.powered else UiColours.TEXT_DIM, UiKit.font_bold())
	UiKit.draw_text(self, rect.position + Vector2(rect.size.x - 10, 22), str(index + 1), 15, UiColours.TEXT_DIM, UiKit.font_bold(), HORIZONTAL_ALIGNMENT_RIGHT, 0)
	for pip in slot.def.power:
		draw_rect(Rect2(rect.position + Vector2(10 + pip * 13, 30), Vector2(10, 8)), UiColours.player_power(ship.race) if slot.powered else UiColours.BAR_EMPTY)
	var bar := Rect2(rect.position + Vector2(10, rect.size.y - 22), Vector2(rect.size.x - 20, 10))
	draw_rect(bar, UiColours.BAR_EMPTY)
	if slot.powered:
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * charge, bar.size.y)), UiColours.POWER_GREEN if charge >= 1.0 else Color("#e8e8e8"))
	var state := "OFF"
	if slot.powered:
		state = "READY" if charge >= 1.0 else "%.1fs" % ((needed - slot.charge) / 20.0)
		if slot.def.charges > 1 and slot.charge >= needed:
			state = "READY x%d" % slot.stored_volleys(ship.tech)
		if slot.def.defensive and not slot.has_target() and charge >= 1.0:
			state = "DEFENDING"
	UiKit.draw_text(self, rect.position + Vector2(rect.size.x - 10, 42), state, 13, UiColours.POWER_GREEN if charge >= 1.0 and slot.powered else UiColours.TEXT_DIM, UiKit.font_bold(), HORIZONTAL_ALIGNMENT_RIGHT, 0)
	if slot.has_target():
		var mark_colour := UiColours.ENEMY_RED if slot.autofire else UiColours.TARGET_YELLOW
		draw_arc(rect.position + Vector2(rect.size.x - 22, 58), 7, 0, TAU, 16, mark_colour, 2.0, true)
	var tooltip := "%s\n%s\n%s\nCharge %.1f s · Power %d · %s Mawjig a volley\nClick to aim, then click a tile of an enemy ship. Right click to power on or off." % [slot.def.display_name(), slot.def.description, slot.def.stat_line(), needed / 20.0, slot.def.power, Mawjig.format(slot.def.cost_per_volley)]
	_region(rect, func(): screen.arm_weapon(slot), tooltip, func(): screen.weapon_power(ship, slot))


# --- Specials, the drive and the squad's resources -------------------------------------------------------------

## The special system buttons: boarding, suits, cloaking and the doors.
## The buttons a system has, drawn above its bars as the genre does: [glyph, action, tooltip, enabled, cooldown].
## Doors: open and close. Teleporter: send and recall. Cloaking, hacking, mind control, the battery and the EVB
## Dock: one to use it.
func _system_buttons(ship: Ship, system: ShipSystem) -> Array:
	var encounter := screen.encounter
	var fighting := encounter.in_fight()
	match system.behaviour:
		"doors":
			# Two buttons (heromedel, 2026-11-14): the inner doors and the airlocks. Each opens them all, and
			# turns into its close button as soon as one of its kind is open.
			var inner_open := ship.doors.any(func(door: ShipDoor): return not door.to_space and door.held_open)
			var lock_open := ship.doors.any(func(door: ShipDoor): return door.to_space and door.held_open)
			return [
				["close" if inner_open else "open", func(): screen.set_doors(ship, not inner_open, false), "Close every inner door." if inner_open else "Open every inner door. Hotkeys: Z opens the doors (again: the airlocks too), X closes everything.", ship.doors_controllable(), -1],
				["close_air" if lock_open else "open_air", func(): screen.set_doors(ship, not lock_open, true), "Close every airlock." if lock_open else "Open every airlock: the air and any fire in the rooms beside them go out into space.", ship.doors_controllable(), -1]]
		"teleporter":
			var ready := encounter.can_teleport(ship)
			return [
				["send", func(): screen.start_teleport(), "Send the crew standing in the teleporter room to an enemy room. Hotkey: T", ready and fighting, ship.teleporter_cooldown],
				["recall", func(): screen.recall_boarders(), "Bring every boarder home. Hotkey: R", ready, -1]]
		"evb_dock":
			return [["go", func(): screen.start_suit_launch(), "A crew member in the EVB Dock room suits up and flies out to fight an enemy ship. Each launch uses a new suit (%s Mawjig). Hotkey: B" % Mawjig.format(Library.weapon(ship.suits[0]).cost_per_volley) if not ship.suits.is_empty() else "No suits left.", fighting and ship.evb_cooldown <= 0 and not ship.suits.is_empty() and not ship.suit_out and ship.system_power(system) > 0, ship.evb_cooldown]]
		"eva_dock":
			return [
				["send", func(): screen.start_eva(), "Send crew across to another ship in EVA suits: the crew you have selected, or whoever stands in the dock's room. Then click the ship, a squad-mate's or an enemy's.", ship.system_power(system) > 0, -1],
				["recall", func(): screen.recall_eva(), "Call home every crew member of this ship who is aboard another.", ship.system_power(system) > 0, -1],
				["stay", func(): screen.stay_aboard(), "Crew of this ship who crossed to a squad-mate stay there and join its crew.", ship.crew.any(func(member: CrewMember): return member.ship != ship and member.ship.side == ship.side and member.is_active() and not member.crossing), -1]]
		"cloaking":
			return [["cloak", func(): screen.cloak(ship), "Hide the ship: most shots miss and its weapons hold their charge. Hotkey: C", ship.cloak_ticks <= 0 and ship.cloak_cooldown <= 0 and ship.system_power(system) > 0, ship.cloak_cooldown]]
		"battery":
			return [["bolt", func(): screen.use_battery(), "Switch on the Backup Battery: %d extra power for 30 s, then 20 s to recharge." % (2 * system.level), encounter.can_use_battery(ship), ship.battery_cooldown]]
		"lymph_gland":
			var tend := ["mend", func(): screen.start_tend(), "Tend one of this ship's rooms: click it. Repairs there go twice as fast and your crew in it are healed, to three quarters of their health.", encounter.can_tend(ship), ship.lymph_cooldown]
			if ship.system_by("hacking") != null:
				return [tend]
			if ship.hack_system == null:
				return [["probe", func(): screen.start_hack(), "Swell one enemy system shut: click its room. The gland holds it for the fight. Hotkey: N", fighting and ship.system_power(system) > 0, -1], tend]
			return [["pulse", func(): screen.start_hack(), "Shut down the %s of the %s for a few seconds (%s Mawjig). Hotkey: N" % [ship.hack_system.def.name, ship.hack_target.name, Mawjig.format(Encounter.HACK_COST)], encounter.can_hack(ship) and fighting, ship.hack_cooldown], tend]
		"hacking":
			if ship.hack_system == null:
				return [["probe", func(): screen.start_hack(), "Latch %s onto one enemy system: click its room. It holds there for the fight. Hotkey: N" % system.def.name, fighting and ship.system_power(system) > 0, -1]]
			return [["pulse", func(): screen.start_hack(), "Shut down the %s of the %s for a few seconds (%s Mawjig). Hotkey: N" % [ship.hack_system.def.name, ship.hack_target.name, Mawjig.format(Encounter.HACK_COST)], encounter.can_hack(ship) and fighting, ship.hack_cooldown]]
		"mind_control":
			return [["mind", func(): screen.start_mind_control(), "Take over one enemy crew member you can see, aboard their ship or yours: click them (%s Mawjig). Hotkey: M" % Mawjig.format(Encounter.MIND_COST), encounter.can_mind_control(ship) and fighting, ship.mind_cooldown]]
	return []


## A small button with a drawn sign on it, for a system's own controls.
func _icon_button(rect: Rect2, glyph: String, action: Callable, tooltip: String, enabled: bool, cooldown: int) -> void:
	_button(rect, "", action, tooltip, enabled)
	var colour := UiColours.TEXT if enabled else Color(UiColours.TEXT_DIM, 0.5)
	var c := rect.get_center()
	match glyph:
		"open", "open_air":       # two door leaves apart, arrows pointing out
			draw_line(c + Vector2(-7, -6), c + Vector2(-7, 6), colour, 2.2)
			draw_line(c + Vector2(7, -6), c + Vector2(7, 6), colour, 2.2)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-15, 0), c + Vector2(-10, -4), c + Vector2(-10, 4)]), colour)
			draw_colored_polygon(PackedVector2Array([c + Vector2(15, 0), c + Vector2(10, -4), c + Vector2(10, 4)]), colour)
		"close":                  # two door leaves together, arrows pointing in
			draw_line(c + Vector2(-2, -6), c + Vector2(-2, 6), colour, 2.2)
			draw_line(c + Vector2(2, -6), c + Vector2(2, 6), colour, 2.2)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-7, 0), c + Vector2(-12, -4), c + Vector2(-12, 4)]), colour)
			draw_colored_polygon(PackedVector2Array([c + Vector2(7, 0), c + Vector2(12, -4), c + Vector2(12, 4)]), colour)
		"close_air":              # the airlock's leaves, arrows pointing in
			draw_line(c + Vector2(-7, -6), c + Vector2(-7, 6), colour, 2.2)
			draw_line(c + Vector2(7, -6), c + Vector2(7, 6), colour, 2.2)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-10, 0), c + Vector2(-15, -4), c + Vector2(-15, 4)]), colour)
			draw_colored_polygon(PackedVector2Array([c + Vector2(10, 0), c + Vector2(15, -4), c + Vector2(15, 4)]), colour)
		"send":      # an arrow out
			draw_line(c + Vector2(0, 6), c + Vector2(0, -2), colour, 2.5)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -7), c + Vector2(-6, -1), c + Vector2(6, -1)]), colour)
		"mend":      # a cross: tend this room
			draw_line(c + Vector2(-6, 0), c + Vector2(6, 0), colour, 2.6)
			draw_line(c + Vector2(0, -6), c + Vector2(0, 6), colour, 2.6)
		"stay":      # a house: this is home now
			draw_polyline(PackedVector2Array([c + Vector2(-7, 0), c + Vector2(0, -7), c + Vector2(7, 0)]), colour, 2.0, true)
			draw_rect(Rect2(c + Vector2(-5, 0), Vector2(10, 7)), colour, false, 2.0)
		"recall":    # an arrow home
			draw_line(c + Vector2(0, -6), c + Vector2(0, 2), colour, 2.5)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, 7), c + Vector2(-6, 1), c + Vector2(6, 1)]), colour)
		"cloak":     # an eye, struck through
			draw_arc(c + Vector2(0, 5), 10, PI * 1.2, PI * 1.8, 8, colour, 1.6, true)
			draw_arc(c + Vector2(0, -5), 10, PI * 0.2, PI * 0.8, 8, colour, 1.6, true)
			draw_circle(c, 2.2, colour)
			draw_line(c + Vector2(-8, 6), c + Vector2(8, -6), colour, 1.6, true)
		"bolt":      # a lightning bolt
			draw_polyline(PackedVector2Array([c + Vector2(3, -7), c + Vector2(-4, 1), c + Vector2(2, 1), c + Vector2(-3, 7)]), colour, 2.0, true)
		"probe":     # a probe on its way: a dot and an arrow to a box
			draw_circle(c + Vector2(-10, 0), 2.2, colour)
			draw_line(c + Vector2(-7, 0), c + Vector2(1, 0), colour, 1.8)
			draw_colored_polygon(PackedVector2Array([c + Vector2(5, 0), c + Vector2(0, -4), c + Vector2(0, 4)]), colour)
			draw_rect(Rect2(c + Vector2(7, -5), Vector2(7, 10)), colour, false, 1.6)
		"pulse":     # a pulse: a flat line with a spike
			draw_polyline(PackedVector2Array([c + Vector2(-12, 2), c + Vector2(-5, 2), c + Vector2(-2, -6), c + Vector2(2, 6), c + Vector2(5, 2), c + Vector2(12, 2)]), colour, 1.8, true)
		"mind":      # a spiral
			draw_arc(c, 6.5, 0, PI * 1.5, 12, colour, 1.6, true)
			draw_arc(c + Vector2(0, 1.5), 3.2, PI * 0.5, PI * 2.0, 10, colour, 1.6, true)
		_:           # launch: an arrow away
			draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -6), c + Vector2(7, 0), c + Vector2(-5, 6)]), colour)
	if glyph.ends_with("_air"):
		# Air between the leaves: two wavy lines
		for row in [-2.5, 2.5]:
			var wave := PackedVector2Array()
			for step in 9:
				wave.append(c + Vector2(-4.0 + step, row + sin(step * 0.8) * 1.2))
			draw_polyline(wave, colour, 1.1, true)
	if cooldown > 0:
		draw_rect(Rect2(rect.position + Vector2(3, rect.size.y - 4), Vector2((rect.size.x - 6) * clampf(1.0 - cooldown / 600.0, 0.0, 1.0), 2.5)), UiColours.ACCENT)


func _special_buttons(_ship: Ship) -> Array:
	return []       # every special is a button on its own system now (heromedel, 2026-11-14: as the genre has them)


func _draw_specials(ship: Ship, at: Vector2) -> void:
	var buttons := _special_buttons(ship)
	var width := 150.0
	var x := at.x + 10.0
	var y := at.y + 34.0
	var frame := Rect2(at, Vector2(width + 20, buttons.size() * 38.0 + 40))
	UiKit.draw_frame(self, frame, _panel())
	UiKit.draw_text(self, Vector2(x, y - 12), "SPECIALS", 15, UiColours.TEXT_DIM, UiKit.font_bold())
	for entry in buttons:
		var rect := Rect2(x, y, width, 32)
		_button(rect, entry[0], entry[1], entry[2], entry[3])
		if entry[4] > 0:
			draw_rect(Rect2(rect.position + Vector2(4, 28), Vector2((width - 8) * clampf(1.0 - entry[4] / 600.0, 0.0, 1.0), 3)), UiColours.ACCENT)
		y += 38


func _draw_top_centre(at: Vector2) -> void:
	var encounter := screen.encounter
	var rect := Rect2(at, Vector2(640, 74))
	var centre := rect.get_center().x
	UiKit.draw_frame(self, rect, _panel())
	# Mawjig
	var mawjig := screen.run.mawjig if screen.run else 0
	UiKit.draw_text(self, rect.position + Vector2(16, 26), "MAWJIG", 13, UiColours.TEXT_DIM, UiKit.font_bold())
	var mawjig_colour := LowMawjigWarning.counter_colour(mawjig, _time)
	UiKit.draw_text(self, rect.position + Vector2(16, 58), Mawjig.format(mawjig), 30, mawjig_colour, UiKit.font_title())
	if mawjig < LowMawjigWarning.DANGER:
		_draw_notice("LOW ON MAWJIG: every shot and every jump spends it", rect.end.y + 44, UiColours.DAMAGED_RED)
	_region(Rect2(rect.position, Vector2(140, 74)), Callable(), "Mawjig: the squad's fuel, ammunition and money in one. A jump costs 1.21; every shot costs a little.")
	# Jigawatt Drive
	var charge := encounter.squad_jump_charge()
	var fighting := encounter.in_fight()
	var drive_at := rect.position + Vector2(170, 12)
	UiKit.draw_text(self, drive_at + Vector2(0, 14), "JIGAWATT DRIVE", 13, UiColours.TEXT_DIM, UiKit.font_bold())
	var bar := Rect2(drive_at + Vector2(0, 24), Vector2(170, 14))
	draw_rect(bar, UiColours.BAR_EMPTY)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * charge, bar.size.y)), UiColours.ACCENT if charge < 1.0 else UiColours.POWER_GREEN)
	var drive_text := "READY" if charge >= 1.0 else ("CHARGING" if _any_charging() else "NEEDS PILOT + ENGINES")
	UiKit.draw_text(self, drive_at + Vector2(0, 56), drive_text, 12, UiColours.TEXT_DIM, UiKit.font_bold())
	# In a fight with more than one ship, the selected ship's own drive shows under the squad's, and it can jump
	# out on its own once it is charged (GV 3N)
	var own: Ship = screen.selected_ship
	if fighting and own and own.side == 0 and not own.is_gone() and encounter.living(0).size() > 1:
		draw_rect(Rect2(bar.position + Vector2(0, bar.size.y + 2), Vector2(bar.size.x * 0.5 * own.jump_charge, 3)), UiColours.ACCENT if own.jump_charge < 1.0 else UiColours.POWER_GREEN)
		var out_ready := encounter.can_jump_out(own) and screen.hold_pause == false
		_button(Rect2(drive_at + Vector2(184, 44), Vector2(96, 22)), "SHIP OUT", func(): screen.jump_out(), "SHIP OUT: jump only the %s clear of the fight, once its own drive is charged (the thin bar). It costs nothing and it comes back if the fight is won. JUMP is the whole squad leaving for another cluster." % own.name, out_ready, out_ready and _time - floor(_time) < 0.5)
	var can_jump := screen.hold_pause == false and (fighting or encounter.can_squad_jump())
	_button(Rect2(drive_at + Vector2(184, 6), Vector2(96, 36 if fighting else 44)), "JUMP", func(): screen.jump_pressed.emit(screen), "Open the map and jump the squad to another cluster (1.21 Mawjig). In a fight each ship first jumps clear on its own charged drive, which needs a pilot; the squad then leaves with the ships that are clear. Hotkey: J", can_jump, encounter.can_squad_jump() and screen.hold_pause == false and _time - floor(_time) < 0.5)
	_button(Rect2(drive_at + Vector2(288, 6), Vector2(66, 21)), "SHIP", func(): screen.ship_screen_pressed.emit(screen), "Upgrade systems, manage weapons and crew. Hotkey: U", not fighting)
	if fighting:
		_button(Rect2(drive_at + Vector2(288, 29), Vector2(66, 21)), "HAIL", func(): screen.hail_pressed.emit(screen), "Hail the enemy squad: ask for surrender, or offer terms.", true)
	elif screen.store_here:
		_button(Rect2(drive_at + Vector2(288, 29), Vector2(66, 21)), "STORE", func(): screen.store_pressed.emit(screen), "Trade at this cluster's store.", true)
	var pause_rect := Rect2(rect.end.x + 8, rect.position.y, 44, 32)
	_button(pause_rect, "", func(): screen.toggle_pause(), "Pause or unpause. Hotkey: Space", true, screen.paused)
	var middle := pause_rect.get_center()
	if screen.paused:
		draw_colored_polygon(PackedVector2Array([middle + Vector2(-6, -8), middle + Vector2(8, 0), middle + Vector2(-6, 8)]), UiColours.TEXT)
	else:
		draw_rect(Rect2(middle + Vector2(-7, -8), Vector2(5, 16)), UiColours.TEXT)
		draw_rect(Rect2(middle + Vector2(2, -8), Vector2(5, 16)), UiColours.TEXT)
	var menu_rect := Rect2(rect.end.x + 8, rect.position.y + 38, 44, 32)
	_button(menu_rect, "", func(): screen.menu_pressed.emit(screen), "Menu. Hotkey: Esc", true)
	for line in 3:
		draw_rect(Rect2(menu_rect.get_center() + Vector2(-9, -7 + line * 6), Vector2(18, 2.5)), UiColours.TEXT)
	# Players: a swatch for each player in the game, the Admiral's ringed (GV 4C). Hotkey P, or a controller's View
	var players_rect := Rect2(rect.end.x + 60, rect.position.y, 44, 70)
	_button(players_rect, "", func(): screen.players_pressed.emit(screen), "Players: who is in the game, the Admiral, LAN and controllers. Hotkey: P", true)
	var others := screen.session.players.filter(func(p): return p.here) if screen.session else []
	for index in mini(others.size(), 6):
		var swatch := players_rect.position + Vector2(12 + (index % 2) * 18, 14 + (index / 2) * 18)
		draw_circle(swatch, 6.5, Color(others[index].colour))
		if screen.session.is_admiral(others[index].id):
			draw_arc(swatch, 8.5, 0, TAU, 16, Color("#ffd46b"), 1.6, true)
	UiKit.draw_text(self, players_rect.position + Vector2(22, 64), "PLAYERS", 9, UiColours.TEXT_DIM, UiKit.font_bold(), HORIZONTAL_ALIGNMENT_CENTER, 0)
	if encounter.hazard != "":
		var hazard_text: String = {"asteroids": "ASTEROID FIELD", "sun": "CLOSE TO A STAR: FLARES", "nebula": "NEBULA: SENSORS BLIND", "ion_storm": "ION STORM: HALF POWER", "collapse_edge": "COLLAPSE EDGE: HULL SHEAR"}.get(encounter.hazard, "")
		UiKit.draw_text(self, Vector2(centre, rect.end.y + 22), hazard_text, 15, UiColours.WARNING, UiKit.font_bold(), HORIZONTAL_ALIGNMENT_CENTER, 0)


func _any_charging() -> bool:
	for ship in screen.encounter.living(0):
		if ship.can_charge_jump():
			return true
	return false


## Each enemy's hull, shields and state float beside it in the world (GDD 3B: a ship's information near the
## ship), so a squad of several reads at a glance. Squad-mates of the selected ship get the same.
func _draw_enemies() -> void:
	var encounter := screen.encounter
	for ship in encounter.ships:
		if ship.escaped:
			continue
		if ship.side == 1 and not encounter.fight_started:
			continue
		if ship.destroyed and ship.explosion_ticks > 60:
			continue
		if _draw_offscreen_marker(ship):
			continue
		if ship != screen.selected_ship:
			_draw_floating_status(ship)


## A ship out of view gets an arrow at the screen's edge pointing to it, with its name and hull; clicking the
## arrow flies the camera there. Returns false when the ship is on screen.
func _draw_offscreen_marker(ship: Ship) -> bool:
	var centre_world := screen.encounter.local_to_world(ship, Formation.hull_bounds(ship.design).get_center())
	var at: Vector2 = screen.world_to_screen(centre_world)
	if Rect2(Vector2.ZERO, size).grow(60.0).has_point(at):
		return false
	var inner := Rect2(Vector2(70, 110), size - Vector2(140, 280))
	var middle := inner.get_center()
	var direction := (at - middle).normalized()
	var reach_x := inner.size.x * 0.5 / maxf(absf(direction.x), 0.001)
	var reach_y := inner.size.y * 0.5 / maxf(absf(direction.y), 0.001)
	var point := middle + direction * minf(reach_x, reach_y)
	var colour := UiColours.POWER_GREEN if ship.side == 0 else UiColours.ENEMY_RED
	var side := direction.orthogonal()
	draw_colored_polygon(PackedVector2Array([point + direction * 18.0, point + side * 11.0, point - side * 11.0]), Color(colour, 0.9))
	var label_at := point - direction * 34.0
	var box := Rect2(label_at - Vector2(64, 18), Vector2(128, 36))
	for id in layout.rects:
		if not layout.hidden.has(id) and layout.rects[id].grow(4.0).intersects(box.merge(Rect2(point - Vector2(18, 18), Vector2(36, 36)))):
			return true   # a card is in the way: the card matters more than the arrow
	draw_rect(box, Color(0.02, 0.035, 0.07, 0.85))
	draw_rect(box, Color(colour, 0.6), false, 1.0)
	UiKit.draw_text(self, box.position + Vector2(64, 15), ship.name, 12, UiColours.TEXT, UiKit.font_bold(), HORIZONTAL_ALIGNMENT_CENTER, 0)
	var fraction := float(ship.hull) / float(maxi(1, ship.max_hull))
	draw_rect(Rect2(box.position + Vector2(10, 23), Vector2(108, 5)), UiColours.BAR_EMPTY)
	draw_rect(Rect2(box.position + Vector2(10, 23), Vector2(108 * fraction, 5)), UiColours.hull_colour(fraction))
	_region(box.merge(Rect2(point - Vector2(18, 18), Vector2(36, 36))), func(): screen.focus_ship(ship), "%s is out of view. Click to fly there." % ship.name)
	return true


func _draw_floating_status(ship: Ship) -> void:
	var bounds := Formation.hull_bounds(ship.design)
	var floor_rect := ship.design.floor_rect()
	# Just past the ship's nose, in the open space toward the divider, where it hides nothing of the ship
	var local_anchor := Vector2(floor_rect.get_center().x, bounds.position.y - 18.0)
	var world_point := screen.encounter.local_to_world(ship, local_anchor)
	var at: Vector2 = screen.world_to_screen(world_point)
	var width := 230.0
	var rect := Rect2(at - Vector2(width * 0.5, 62 if ship.side == 0 else 0), Vector2(width, 62))
	rect.position.x = clampf(rect.position.x, PAD, size.x - width - PAD)
	rect.position.y = clampf(rect.position.y, 104.0, size.y - 240.0)
	var enemy := ship.side == 1
	var border := UiColours.ENEMY_RED if enemy and not ship.is_gone() else (UiColours.POWER_GREEN if not enemy else UiColours.BORDER_DIM)
	UiKit.draw_frame(self, rect, Color(0.04, 0.05, 0.09, 0.82) if not enemy else Color(0.14, 0.05, 0.07, 0.84), Color(border, 0.8), 6.0)
	var title := ship.name.to_upper()
	while UiKit.font_bold().get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > width - 100.0 and title.length() > 4:
		title = title.substr(0, title.length() - 4) + "..."
	UiKit.draw_text(self, rect.position + Vector2(10, 19), title, 14, UiColours.TEXT, UiKit.font_bold())
	var state := ""
	if ship.destroyed:
		state = "DESTROYED"
	elif ship.crew_dead:
		state = "CREW LOST"
	elif ship.surrendered:
		state = "SURRENDERED"
	elif ship.charging_escape:
		state = ("FOLDING %d%%" if ship.fold_ticks > 0 else "JUMPING %d%%") % int(ship.jump_charge * 100.0)
	elif ship.is_cloaked():
		state = "CLOAKED"
	elif ship.side == 1 and screen.encounter.squad and screen.encounter.squad.breaks_off_at > 0.0 and screen.encounter.squad.break_off_design in ["", ship.design.base_id]:
		state = screen.encounter.squad.augment.to_upper()       # it will jump away when its hull falls far enough
		if screen.encounter.squad.break_off_design != "":
			# The Vector Frame's drive, kept short so it fits beside the ship's name: jammed or spent it can't fold
			# away; damaged, it can't either, and is lost with the ship
			var drive := ship.system_by_id(screen.encounter.squad.break_off_needs)
			state = "DRIVE READY"
			if drive and drive.is_damaged():
				state = "DRIVE DAMAGED"
			elif screen.encounter.no_escape:
				state = "DRIVE JAMMED"
	else:
		state = "EVADE %d%%" % ship.evasion()
	UiKit.draw_text(self, rect.position + Vector2(width - 10, 19), state, 12, UiColours.WARNING if state != "EVADE %d%%" % ship.evasion() else UiColours.TEXT_DIM, UiKit.font_bold(), HORIZONTAL_ALIGNMENT_RIGHT, 0)
	var fraction := float(ship.hull) / maxf(1.0, ship.max_hull)
	var segment := (width - 20.0) / ship.max_hull
	for index in ship.max_hull:
		draw_rect(Rect2(rect.position + Vector2(10 + index * segment, 26), Vector2(maxf(1.0, segment - 1.5), 10)), UiColours.hull_colour(fraction) if index < ship.hull else UiColours.BAR_EMPTY)
	var pip_x := 10.0
	var layers := ship.shield_layer_capacity()
	for index in layers:
		draw_circle(rect.position + Vector2(pip_x + 6, 49), 6, UiColours.SHIELD_BLUE if index < ship.shield_layers else Color(0.15, 0.15, 0.25))
		# the layer coming back shows how far along it is, as a bar under its empty pip (reference frame 17)
		if index == ship.shield_layers and index < ship.max_shield_layers():
			var bar := Rect2(rect.position + Vector2(pip_x, 57), Vector2(12, 3))
			draw_rect(bar, Color(0.15, 0.15, 0.25))
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(ship.shield_progress / Ship.SHIELD_LAYER_TICKS, 0.0, 1.0), bar.size.y)), UiColours.SHIELD_BLUE)
		pip_x += 16
	for index in (5 if ship.has_system("supershield") else 0):
		draw_circle(rect.position + Vector2(pip_x + 5, 49), 5, UiColours.SUPERSHIELD if index < ship.supershield else Color(0.25, 0.12, 0.22))
		pip_x += 13
	UiKit.draw_text(self, rect.position + Vector2(width - 10, 54), "%d/%d" % [ship.hull, ship.max_hull], 12, UiColours.TEXT_DIM, UiKit.font_bold(), HORIZONTAL_ALIGNMENT_RIGHT, 0)
	if enemy:
		var contract := ("\n" + ship.contract_summary()) if ship.is_mercenary() else ""
		_region(rect, func(): _look_at(ship), "%s (%s)\n%s\nHull %d / %d.%s Click to look at it." % [ship.name, ship.design.class_text, ship.design.description, ship.hull, ship.max_hull, contract])
	else:
		_region(rect, func(): screen.select_ship(ship), "%s: click to select this ship." % ship.name)


func _look_at(ship: Ship) -> void:
	screen.focus_ship(ship)


func _draw_overlays() -> void:
	var centre := size * 0.5
	if screen.paused:
		var text := "PAUSED"
		UiKit.draw_text(self, Vector2(centre.x, 150), text, 44, Color(0.9, 0.95, 1.0, 0.9), UiKit.font_title(), HORIZONTAL_ALIGNMENT_CENTER, 0)
		# Who paused, when more than one plays (GDD 4L); only the Admiral unpauses (GDD 4H at its default)
		var session := screen.session
		var line := "press Space to resume"
		if session and session.here_count() > 1:
			var by := screen.battle.paused_by
			var control := String(Settings.get_value("pause_control", "Admiral"))
			var resumes := "press Space to resume" if screen.is_admiral() or control == "Any" else "%s resumes" % session.titled_name(session.admiral)
			if control in ["All", "Majority"]:
				resumes = "press Space to vote to resume"
			line = ("paused by %s · " % session.titled_name(by) if by > 0 else "") + resumes
		if screen.battle.turn_pause:
			line = "give your orders, then press Space to send them"
		UiKit.draw_text(self, Vector2(centre.x, 178), line, 17, UiColours.TEXT_DIM, null, HORIZONTAL_ALIGNMENT_CENTER, 0)
	# A vote to pause or resume that is still open: who has voted, and how many it takes (GDD 4L)
	if screen.session and not screen.battle.pause_votes.is_empty():
		var names := PackedStringArray()
		for id in screen.battle.pause_votes:
			names.append(screen.session.titled_name(int(id)))
		var what := "Commands sent" if screen.battle.turn_pause else "Vote to %s" % ("resume" if screen.paused else "pause")
		_draw_notice("%s: %s  ·  %d of %d" % [what, ", ".join(names), screen.battle.pause_votes.size(), screen.battle.pause_votes_needed], 204, UiColours.TARGET_YELLOW)
	if screen.aim_mode == "" and _wants_a_hint():
		_draw_notice("To attack: click a weapon at the bottom, then a room of the enemy ship. Space pauses.", 226, UiColours.TARGET_YELLOW)
	if screen.aim_mode != "":
		var hint: String = {"weapon": "Click a tile of an enemy ship to aim. Right click cancels.", "beam": "Press on an enemy tile and drag to aim the beam's sweep.", "teleport": "Click an enemy room to send boarders.", "suit": "Click an enemy ship to send the battlesuit.", "eva": "Click a ship to send the crew across to it. Right click cancels.", "hack": "Click an enemy system to latch the probe onto it. Right click cancels.", "tend": "Click a room of this ship for the Lymph Gland to tend. Right click cancels.", "mind": "Click an enemy crew member you can see to take them over. Right click cancels."}.get(screen.aim_mode, "")
		_draw_notice(hint, size.y - 300, UiColours.TARGET_YELLOW)
		var mouse := get_local_mouse_position()
		var colour := UiColours.ENEMY_RED if screen._aim_is_autofire() else UiColours.TARGET_YELLOW
		draw_arc(mouse, 14, 0, TAU, 24, colour, 2.0, true)
		for step in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			draw_line(mouse + step * 8, mouse + step * 20, colour, 2.0)
	if _message_time > 0.0:
		var alpha := clampf(_message_time, 0.0, 1.0)
		_draw_notice(_message, size.y - 250, UiColours.WARNING, alpha)
	if box_rect.size.length() > 4.0:
		draw_rect(box_rect, Color(UiColours.POWER_GREEN, 0.12))
		draw_rect(box_rect, Color(UiColours.POWER_GREEN, 0.8), false, 1.5)
	if screen.hover_ship and screen.hover_room >= 0 and _hover_region.is_empty():   # aiming too: it names the target
		_draw_room_info(screen.hover_ship, screen.hover_room)


## A line of text on a dark plate, centred on the screen, so it reads over any ship or star.
## A new player's first fights: nothing is aimed yet and the squad has never beaten a ship (GDD 2G, stage 1).
func _wants_a_hint() -> bool:
	if not Settings.get_value("hints", true) or screen.run == null or not screen.encounter.in_fight() or screen.run.stats.ships_destroyed > 0:
		return false
	for ship in screen.encounter.living(0):
		for slot in ship.weapons:
			if slot.has_target():
				return false
	return true


func _draw_notice(text: String, baseline: float, colour: Color, alpha: float = 1.0) -> void:
	var font := UiKit.font_bold()
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
	var plate := Rect2(size.x * 0.5 - width * 0.5 - 18, baseline - 24, width + 36, 34)
	draw_rect(plate, Color(0.02, 0.035, 0.07, 0.88 * alpha))
	draw_rect(plate, Color(colour, 0.55 * alpha), false, 1.5)
	UiKit.draw_text(self, Vector2(size.x * 0.5, baseline), text, 19, Color(colour, alpha), font, HORIZONTAL_ALIGNMENT_CENTER, 0)


## What the mouse is over inside a ship: on a console tile just that system, elsewhere the room and what is in it.
func _draw_room_info(ship: Ship, room_index: int) -> void:
	var room := ship.rooms[room_index]
	var view: ShipView = screen.views.get(ship)
	if view == null or (ship.side == 1 and not view.interior_visible):
		return
	var lines := PackedStringArray()
	var console: ShipSystem = null
	for system in room.systems:
		if system.cell == screen.hover_cell:
			console = system
	if console:
		lines.append(console.display_name())
		lines.append("Level %d · power %d" % [console.level, ship.system_power(console)])
		if console.damage > 0:
			lines.append("%d bar%s damaged" % [console.damage, "" if console.damage == 1 else "s"])
		if console.ion > 0:
			lines.append("Ionized")
		if console.spored:
			lines.append("Spored")
		if console.def.manned:
			lines.append("Manned by %s" % console.manned_by.name if console.manned_by else "Unmanned")
	else:
		lines.append(room.name if not room.name.is_empty() else "Room")
		if not room.systems.is_empty():
			var names := PackedStringArray()
			for system in room.systems:
				names.append(system.display_name() + (" (damaged)" if system.damage > 0 else ""))
			lines.append("Systems here: " + ", ".join(names))
	lines.append("Air %d%%" % int(room.oxygen * 100.0))
	if room.is_burning():
		lines.append("On fire")
	if room.is_breached():
		lines.append("Hull breach")
	if room.infection > 0.0:
		lines.append("Infected")
	var font := UiKit.font_regular()
	var width := 0.0
	for line in lines:
		width = maxf(width, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x)
	var at := get_local_mouse_position() + Vector2(22, 18)
	var box := Rect2(at, Vector2(width + 18, lines.size() * 20 + 10))
	box.position.x = minf(box.position.x, size.x - box.size.x - 8)
	box.position.y = minf(box.position.y, size.y - box.size.y - 8)
	draw_rect(box, Color(0.02, 0.04, 0.08, 0.88))
	draw_rect(box, UiColours.BORDER_DIM, false, 1.0)
	for index in lines.size():
		UiKit.draw_text(self, box.position + Vector2(9, 20 + index * 20), lines[index], 15, UiColours.TEXT if index == 0 else UiColours.TEXT_DIM)


func _draw_tooltip() -> void:
	if _hover_region.is_empty() or _hover_time < 0.35 or String(_hover_region.tooltip).is_empty():
		return
	var text: String = _hover_region.tooltip
	var font := UiKit.font_regular()
	var width := 420.0
	var lines := PackedStringArray()
	for paragraph in text.split("\n"):
		var line := ""
		for word in paragraph.split(" "):
			var candidate := word if line.is_empty() else line + " " + word
			if font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > width - 20:
				lines.append(line)
				line = word
			else:
				line = candidate
		lines.append(line)
	var height := lines.size() * 21 + 14
	var at := get_local_mouse_position() + Vector2(18, -height - 10)
	at.x = clampf(at.x, 8, size.x - width - 8)
	at.y = clampf(at.y, 8, size.y - height - 8)
	UiKit.draw_frame(self, Rect2(at, Vector2(width, height)), Color(0.02, 0.035, 0.07, 0.96), UiColours.BORDER, 8.0)
	for index in lines.size():
		UiKit.draw_text(self, at + Vector2(10, 22 + index * 21), lines[index], 16, UiColours.TEXT if index == 0 else UiColours.TEXT_DIM, UiKit.font_bold() if index == 0 else null)
