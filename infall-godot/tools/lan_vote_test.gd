extends Node
## Votes over LAN (GDD 4H, 4L, 4M): a Commodore's vote on an event's choice reaches the Admiral's machine; under
## Vote Determines Choice the vote picks the choice, an even split going the Admiral's way; the Admiral pressing
## again ends a stalled vote; and pausing by Any, by All and by the Admiral alone. Run with tools/lan_vote_test.sh.

const EVENT := "NEUTRAL_VOTE_TEST"

var main: Node
var role := ""
var failures := 0
var start_at := 0.0
var results: Array = []


func _ready() -> void:
	role = OS.get_environment("ROLE")
	start_at = float(OS.get_environment("START_AT"))
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _until(0.0)
	if role == "host":
		await _host()
	else:
		await _client()
	print("[%s] %s" % [role, "PASS" if failures == 0 else "FAIL: %d" % failures])
	await _wait(0.5)
	get_tree().quit()


## An event with three plain choices, each of which says which it was.
func _test_event() -> EventDef:
	var def := EventDef.new()
	def.id = EVENT
	def.title = "A Vote"
	def.kind = "message"
	def.text = "Three ways to go."
	for index in 3:
		def.choices.append({"text": "Way %d." % (index + 1), "requires": "", "also": "", "hidden": false, "outcomes": [{"weight": 1.0, "text": "Took way %d." % (index + 1), "effects": []}]})
	return def


func _window() -> Overlay:
	var open: Array = main.overlays.get_children().filter(func(w): return w is EventWindow and not w.is_queued_for_deletion())
	return open.back() if not open.is_empty() else null


## The choices' page of the test event, or null once it has been answered.
func _choices() -> Overlay:
	var window := _window()
	return window if window and window.voting else null


func _took() -> String:
	var window := _window()
	if window == null:
		return ""
	for node in window.body.find_children("*", "", true, false):
		if (node is Label or node is RichTextLabel) and String(node.text).contains("Took way"):
			return String(node.text)
	return ""


func _close_events() -> void:
	for attempt in 8:
		var window := _window()
		if window == null:
			return
		main.session.submit(main.session.admiral, {"k": "shared", "w": window.serial, "pg": window.page, "i": 0})
		await _wait(0.25)


func _vote(index: int) -> void:
	var window := _choices()
	if window:
		main.session.submit(main.session.first_local_id(), {"k": "vote", "w": window.serial, "pg": window.page, "i": index})


func _host() -> void:
	Library.events[EVENT] = _test_event()
	_check("the host opens to LAN", main.session.host_lan() == "")
	main.start_new_run("outrider")
	await _wait(0.5)
	await _close_events()
	await _until(5.0)
	_check("a LAN player joined", main.session.voters().size() == 2)
	# 1. The Admiral decides; the Commodore's vote is seen
	main.session.submit(main.session.admiral, {"k": "console", "text": "event " + EVENT})
	await _until(8.0)      # the client votes for way 3 at 7.0
	var window := _choices()
	_check("the Commodore's vote is seen on the Admiral's machine", window != null and window.votes.values() == [2])
	_check("the line under the choices names it: %s" % (main._vote_words(window) if window else ""), window != null and main._vote_words(window).contains("Lan Tester: 3"))
	_check("the vote alone decides nothing", _took() == "")
	main.session.submit(main.session.admiral, {"k": "shared", "w": window.serial, "pg": window.page, "i": 0})
	await _wait(0.4)
	_check("the Admiral's press decides: %s" % _took(), _took() == "Took way 1.")
	await _close_events()
	# 2. The vote decides: an even split goes the Admiral's way
	main.session.submit(main.session.admiral, {"k": "rule", "id": "event_choices", "value": "Vote Determines Choice"})
	main.session.submit(main.session.admiral, {"k": "console", "text": "event " + EVENT})
	await _until(10.5)
	_vote(1)
	await _wait(0.4)
	_check("the Admiral's vote alone doesn't decide", _took() == "" and _choices() != null)
	await _until(13.0)     # the client votes for way 3 at 12.0
	_check("an even split goes the Admiral's way: %s" % _took(), _took() == "Took way 2.")
	await _close_events()
	# 3. The Admiral ends a stalled vote by pressing again
	main.session.submit(main.session.admiral, {"k": "console", "text": "event " + EVENT})
	await _until(14.5)
	_vote(2)
	await _wait(0.4)
	_check("the vote waits for the Commodore", _took() == "")
	_vote(2)
	await _wait(0.5)
	_check("the Admiral's second press ends the vote: %s" % _took(), _took() == "Took way 3.")
	await _close_events()
	# 4. Pausing: by anyone, then by all
	main.session.submit(main.session.admiral, {"k": "console", "text": "fight terran-pirates"})
	await _wait(0.5)
	await _close_events()
	if main.battle.paused:
		main.session.submit(main.session.admiral, {"k": "pause", "on": false})
	await _until(18.0)
	_check("the fight runs", not main.battle.paused and main.encounter.in_fight())
	await _until(20.0)     # the client presses pause at 19.0, and it is refused: only the Admiral pauses
	_check("a Commodore can't pause while only the Admiral may", not main.battle.paused)
	main.session.submit(main.session.admiral, {"k": "rule", "id": "pause_control", "value": "Any"})
	await _until(23.0)     # the client presses pause at 22.0
	_check("with Any, a Commodore pauses for everyone", main.battle.paused and main.battle.paused_by != main.session.admiral)
	main.session.submit(main.session.admiral, {"k": "rule", "id": "pause_control", "value": "All"})
	await _wait(0.3)
	main.session.submit(main.session.admiral, {"k": "pause", "on": false})
	await _wait(0.5)
	_check("with All, the Admiral's press is one vote of two: %s" % str(main.battle.pause_votes), main.battle.paused and main.battle.pause_votes.size() == 1 and main.battle.pause_votes_needed == 2)
	await _until(27.0)     # the client votes at 26.0
	_check("when all have voted the game resumes", not main.battle.paused and main.battle.pause_votes.is_empty())
	# Turn Mode (GDD 4I): an auto pause every 3 s, everyone sends their commands, no pausing in between
	await _until(28.0)
	for rule in [["pause_control", "Admiral"], ["auto_pause_seconds", 3.0], ["send_commands", true], ["pause_between", false], ["auto_pause", true]]:
		main.session.submit(main.session.admiral, {"k": "rule", "id": rule[0], "value": rule[1]})
	await _until(29.0)
	main.session.submit(main.session.admiral, {"k": "pause", "on": true})
	await _until(29.4)
	_check("between the auto pauses nobody pauses, the Admiral included", not main.battle.paused and main.encounter.in_fight())
	await _until(32.2)
	_check("the turn's pause came", main.battle.paused and main.battle.turn_pause)
	main.session.submit(main.session.admiral, {"k": "pause", "on": false})
	await _until(32.8)
	_check("the Admiral's commands are sent and the game waits for the Commodore: %s" % str(main.battle.pause_votes), main.battle.paused and main.battle.pause_votes.size() == 1 and main.battle.pause_votes_needed == 2)
	await _until(34.3)     # the client sends at 33.5
	_check("when everyone has sent, play goes on", not main.battle.paused and not main.battle.turn_pause)
	await _until(38.0)
	_check("and stops again at the next auto pause", main.battle.paused and main.battle.turn_pause)
	await _until(39.0)


func _client() -> void:
	Library.events[EVENT] = _test_event()
	await _until(2.0)
	_check("joining starts", main.session.join_lan("127.0.0.1", "Lan Tester") == "")
	await _until(7.0)
	_check("the Commodore sees the event", _choices() != null)
	_check("and may press its choices", _choices() != null and _choices().body.get_children().filter(func(n): return n is Button and not n.disabled).size() == 3)
	_vote(2)
	await _until(12.0)
	_check("the second event is open here too", _choices() != null and main._vote_decides())
	_vote(2)
	await _until(12.6)
	_check("the Commodore's machine took the same way: %s" % _took(), _took() == "Took way 2.")
	await _until(19.0)
	var me: int = main.session.first_local_id()
	main.session.submit(me, {"k": "pause", "on": true})
	await _until(22.0)
	main.session.submit(me, {"k": "pause", "on": true})
	await _until(23.2)
	_check("the Commodore's pause holds here", main.battle.paused)
	await _until(26.0)
	_check("the Admiral's vote to resume shows here: %s" % str(main.battle.pause_votes), main.battle.pause_votes.size() == 1)
	main.session.submit(me, {"k": "pause", "on": false})
	await _until(27.2)
	_check("the game resumed here", not main.battle.paused)
	await _until(33.0)
	_check("the turn's pause came here too", main.battle.paused and main.battle.turn_pause)
	await _until(33.5)
	main.session.submit(me, {"k": "pause", "on": false})
	await _until(34.4)
	_check("play goes on here when everyone has sent", not main.battle.paused)
	await _until(39.5)


func _until(mark: float) -> void:
	var left := start_at + mark - Time.get_unix_time_from_system()
	if left > 0.0:
		await _wait(left)


func _check(what: String, ok: bool) -> void:
	print("[%s] %s  %s" % [role, "PASS" if ok else "FAIL", what])
	if not ok:
		failures += 1


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
