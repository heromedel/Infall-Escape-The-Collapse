extends Node
## Admiral transfer over LAN (GDD 4N, 4O), on three machines: a host and two that join.
## 1. A Commodore is made Admiral and drops out: the role passes to the longest-connected player, and is theirs
##    again when they come back.
## 2. The host's machine goes: the first to have joined hosts the game from where it stood and is the Admiral; the
##    other joins it by itself; both end in the same state.
## Run with tools/lan_transfer_test.sh.

var main: Node
var role := ""
var failures := 0
var start_at := 0.0


func _ready() -> void:
	role = OS.get_environment("ROLE")
	start_at = float(OS.get_environment("START_AT"))
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.session.note.connect(func(text: String): print("[%s] note: %s" % [role, text]))
	await _until(0.0)
	match role:
		"host":
			await _host()
		"heir":
			await _heir()
		_:
			await _follower()
	print("[%s] %s" % [role, "PASS" if failures == 0 else "FAIL: %d" % failures])
	await _wait(0.5)
	get_tree().quit()


func _host() -> void:
	var session = main.session
	_check("the host opens to LAN", session.host_lan() == "")
	main.start_new_run("outrider")
	await _wait(0.5)
	await _close_events()
	await _until(4.5)
	_check("two LAN players joined", session.players.size() == 3)
	session.submit(session.admiral, {"k": "rule", "id": "admiral_transfer", "value": true})
	var heir: int = session.players[1].id
	await _until(5.5)
	session.make_admiral(heir)
	await _until(6.8)      # the heir left at 6.0
	_check("the Admiral dropped out and the role passed to the longest-connected player", session.admiral == session.players[0].id and session.returning_admiral == heir)
	_check("the game was not paused for it", main.run != null)
	await _until(8.7)      # the heir came back at 7.2
	_check("the Admiral who came back has the role again", session.admiral == heir and session.returning_admiral == 0)
	session.make_admiral(session.players[0].id)
	await _wait(0.3)
	session.submit(session.admiral, {"k": "console", "text": "mawjig 60"})
	await _until(9.5)
	print("STATE mawjig=%d jumps=%d" % [main.run.mawjig, main.run.jumps])
	# and now the host's machine goes


func _heir() -> void:
	var session = main.session
	await _until(2.0)
	_check("joining starts", session.join_lan("127.0.0.1", "First In") == "")
	await _until(6.0)
	_check("this Commodore was made the Admiral", session.admiral == session.first_local_id())
	session.leave_lan()
	await _until(7.2)
	_check("rejoining starts", session.join_lan("127.0.0.1", "First In") == "")
	# The role is this machine's again once the rejoin lands, however long that takes; the host takes it back at 8.7
	var back := false
	while Time.get_unix_time_from_system() < start_at + 8.6:
		back = back or (session.first_local_id() != 1 and session.admiral == session.first_local_id() and main.run != null)
		await _wait(0.1)
	_check("and is the Admiral again on coming back (admiral %d, me %d, run %s)" % [session.admiral, session.first_local_id(), main.run != null], back)
	await _until(13.0)     # the host went at 9.5
	_check("with the host gone, this machine hosts the game", session.is_host and session.is_open_to_lan())
	_check("and its player is the Admiral", session.admiral == session.first_local_id() and session.admiral_is_local())
	_check("the run goes on from where it stood (the console's 60 Mawjig is there)", main.run != null and main.run.mawjig >= Mawjig.amount(60.0) and main.run.mawjig < Mawjig.amount(77.0))
	await _close_events()
	await _until(16.0)
	_check("the other player joined this machine", session.here_count() == 2)
	session.submit(session.admiral, {"k": "console", "text": "mawjig 77"})
	await _until(18.0)
	print("STATE mawjig=%d jumps=%d checksum=%d" % [main.run.mawjig, main.run.jumps, main.checksum()])
	await _until(19.5)


func _follower() -> void:
	var session = main.session
	await _until(3.0)
	_check("joining starts", session.join_lan("127.0.0.1", "Second In") == "")
	await _until(8.5)
	_check("the follower is in the run", main.run != null)
	await _until(16.0)     # the host went at 9.5; this machine joins the heir's by itself
	_check("with the host gone, this machine joined the new host", not session.is_host and main.run != null and session.players.size() == 3)
	_check("and knows who the Admiral is now", session.name_of(session.admiral) == "First In")
	await _until(18.0)
	print("STATE mawjig=%d jumps=%d checksum=%d" % [main.run.mawjig, main.run.jumps, main.checksum()])
	_check("the new Admiral's order reached this machine", main.run.mawjig >= Mawjig.amount(137.0))
	await _until(19.0)


func _close_events() -> void:
	for attempt in 8:
		var open: Array = main.overlays.get_children().filter(func(w): return w is Overlay and w.shared and not w.is_queued_for_deletion())
		if open.is_empty():
			return
		var window: Overlay = open.back()
		main.session.submit(main.session.admiral, {"k": "shared", "w": window.serial, "pg": window.page, "i": 0})
		await _wait(0.25)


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
