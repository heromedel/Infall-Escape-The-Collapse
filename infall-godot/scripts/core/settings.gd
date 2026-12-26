extends Node
## Settings (autoload): every option, with its default first as the GDD writes them (GDD 1K), saved to
## user://settings.cfg. Screens read options with get_value and change them with set_value.

const PATH := "user://settings.cfg"

## id -> [default, the choices in order (default first), what the settings screen calls it]
const OPTIONS := {
	"auto_pause": [false, [false, true], "Auto Pause"],
	"auto_pause_seconds": [5.0, [5.0, 3.0, 8.0, 12.0], "Auto Pause Interval (seconds)"],
	"send_commands": [false, [false, true], "Require \"Send Commands\""],              # Turn Mode (GDD 4I)
	"pause_between": [true, [true, false], "Allow Pausing Between Auto Pauses"],
	"event_auto_pause": [true, [true, false], "Events Pause the Game"],
	"terran_conduits": [false, [false, true], "Terran Ship Conduits"],     # off: a classic reactor (heromedel, 2026-11-14)
	"player_power_colour": ["Default (Green)", ["Default (Green)", "Racial", "Specific Color"], "Player Power Color"],
	"player_power_specific": ["GATOS Green", ["GATOS Green", "Pirate Orange", "Mecha Purple", "Tentauri Pink", "Azurethea Blue",
			"Senti Yellow-Green", "Lykario Silver", "Malphen Pink-Orange", "Custom"], "Specific Power Color"],
	"player_power_custom": ["#4FA8FF", ["#4FA8FF"], "Custom Power Color"],     # picked with a colour picker, not from a list
	"enemy_terran_colour": ["Pirate Power Orange", ["Pirate Power Orange", "Power Green"], "Enemy Terran Color"],
	"run_length": ["Standard", ["Standard", "Short"], "Run Length"],
	"difficulty": ["Normal", ["Normal", "Easy", "Hard"], "Difficulty"],
	"map_zoom": ["Clamped", ["Clamped", "Free"], "Map Zoom"],
	"formation": ["Curve", ["Curve", "Inverted Curve", "Flat Row"], "Squad Formation"],
	"screen_shake": [true, [true, false], "Screen Shake"],
	"hud_layout": ["Movable", ["Movable", "Locked"], "HUD Layout"],
	"hud_card_opacity": ["85%", ["85%", "100%", "70%"], "HUD Card Opacity"],
	"collapsed_cards_reopen": [true, [true, false], "Collapsed Cards Reopen on Change"],
	"reopened_cards_fold_back": [true, [true, false], "Reopened Cards Fold Back"],
	"low_mawjig_warning": [true, [true, false], "Low Mawjig Warning"],
	"hints": [true, [true, false], "Hints in Early Fights"],
	"beams_vs_shields": ["Penetrate (Classic)", ["Penetrate (Classic)", "Hit (Damages Shields First)"], "Beams vs Shields"],     # GDD 8Q
	"rim_victory": ["Vector Drive", ["Vector Drive", "Last Fleet"], "Rim Victory"],     # GV 2H: a setting for every victory
	"tech_victory": [true, [true, false], "Tech Victory"],     # GV 2F
	"alliance_victory": [true, [true, false], "Alliance Victory"],     # GV 2G
	"tech_pieces": ["One of Each Pair", ["One of Each Pair", "All Seven"], "Tech Victory Pieces"],     # GV 2F
	"gatos_species": ["Terrans", ["Terrans", "Tabbys"], "GATOS Species"],
	"mouse_control": ["Left Selects, Right Orders", ["Left Selects, Right Orders", "Left Selects and Orders, Right Deselects"], "Mouse Control"],
	"local_coop_view": ["Split", ["Split", "Shared"], "Local Co-op View"],
	"pause_control": ["Admiral", ["Admiral", "All", "Majority", "Any"], "Pause Control"],     # GDD 4H
	"event_choices": ["Admiral Makes Final Decision", ["Admiral Makes Final Decision", "Vote Determines Choice", "Admiral Has Larger Vote"], "Event Choices"],     # GDD 4M
	"admiral_transfer": [false, [false, true], "Allow Admiral Transfer on Disconnect"],     # GDD 4N
	"battlefield": ["Vertical", ["Vertical", "Horizontal"], "Battlefield"],
	"art_style": ["Top Down", ["Top Down", "Facing", "Tokens"], "Art Style"],
	"fullscreen": [false, [false, true], "Fullscreen"],
	"master_volume": [0.8, [], "Master Volume"],
	"music_volume": [0.6, [], "Music Volume"],
	"effects_volume": [0.8, [], "Effects Volume"],
}

## The settings window's tabs (GV 14G), in order, and the settings on each.
const TABS := {
	"Game": ["run_length", "difficulty", "rim_victory", "tech_victory", "tech_pieces", "alliance_victory", "terran_conduits", "gatos_species", "low_mawjig_warning", "hints"],
	"Battle": ["battlefield", "formation", "auto_pause", "auto_pause_seconds", "send_commands", "pause_between", "event_auto_pause", "screen_shake", "beams_vs_shields", "player_power_colour", "player_power_specific", "enemy_terran_colour"],
	"Controls": ["mouse_control", "map_zoom"],
	"HUD": ["hud_layout", "hud_card_opacity", "collapsed_cards_reopen", "reopened_cards_fold_back"],
	"Players": ["local_coop_view", "pause_control", "event_choices", "admiral_transfer"],
	"Display and Sound": ["art_style", "fullscreen", "master_volume", "music_volume", "effects_volume"],
}

## The Classic group (GDD 1K): every rule that has a choice closer to the genre's own, and that choice. One button
## sets them all; another sets them back to this game's defaults.
const CLASSIC := {
	"rim_victory": "Last Fleet",                 # one way to win: beat the last fleet at the rim
	"tech_victory": false,
	"alliance_victory": false,
	"terran_conduits": false,                    # a reactor and power bars, no conduits
	"beams_vs_shields": "Penetrate (Classic)",
	"auto_pause": false,
	"send_commands": false,
	"pause_between": true,
	"gatos_species": "Terrans",
}

## Settings that change what happens in a run, not just how it looks: in a session every machine uses the host's
## (GV 4C), so the simulation runs the same everywhere.
const RULES := ["terran_conduits", "rim_victory", "tech_victory", "tech_pieces", "alliance_victory", "beams_vs_shields", "run_length", "difficulty", "formation", "gatos_species", "auto_pause",
		"auto_pause_seconds", "send_commands", "pause_between", "event_auto_pause", "pause_control", "event_choices", "admiral_transfer"]

var _values: Dictionary = {}
var session_rules: Dictionary = {}   # the host's values of RULES while a run is shared
var rule_changed: Callable           # set by the session: sends a rule change to every machine


func _ready() -> void:
	for id in OPTIONS:
		_values[id] = OPTIONS[id][0]
	var file := ConfigFile.new()
	if file.load(PATH) == OK:
		for id in OPTIONS:
			var saved: Variant = file.get_value("settings", id, _values[id])
			# A value an older build saved that is no longer one of the choices falls back to the default
			if OPTIONS[id][1].is_empty() or OPTIONS[id][1].has(saved):
				_values[id] = saved
	apply_display()


func get_value(id: String, fallback: Variant = null) -> Variant:
	if session_rules.has(id):
		return session_rules[id]
	return _values.get(id, fallback)


## This machine's values of the rules, for a session's start.
func rules_snapshot() -> Dictionary:
	var rules := {}
	for id in RULES:
		rules[id] = _values.get(id, OPTIONS[id][0])
	return rules


func set_value(id: String, value: Variant) -> void:
	_values[id] = value
	if session_rules.has(id) and rule_changed.is_valid():
		rule_changed.call(id, value)   # the host's change reaches every machine as an order
	var file := ConfigFile.new()
	for key in _values:
		file.set_value("settings", key, _values[key])
	file.save(PATH)
	if id == "fullscreen":
		apply_display()


## Whether every setting of the Classic group is at its classic choice.
func is_classic() -> bool:
	for id in CLASSIC:
		if get_value(id, OPTIONS[id][0]) != CLASSIC[id]:
			return false
	return true


## Sets the Classic group to its classic choices, or back to this game's defaults.
func set_classic(on: bool) -> void:
	for id in CLASSIC:
		set_value(id, CLASSIC[id] if on else OPTIONS[id][0])


func apply_display() -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if _values.get("fullscreen", false) else DisplayServer.WINDOW_MODE_WINDOWED)
