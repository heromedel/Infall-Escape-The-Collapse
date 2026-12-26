extends Node
## Quit to the title while a jump's flash is playing, then Continue: the event that comes up must still be
## answerable. (Ending a run while an order waited used to leave the session's queue busy for good: no window could
## be answered again until the game was restarted.)
## Run: xvfb-run -a godot --path . --rendering-driver opengl3 tools/quit_mid_jump_test.tscn
var main: Node
var failed := 0

func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RunState.SAVE_PATH))
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _frames(30)
	for gap in [2, 6, 12]:
		main.start_new_run("outrider")
		await _frames(40)
		for round in 6:
			if _events().is_empty():
				break
			Overlay.press_shared.call(_events()[0], _events()[0].page, 0)
			await _frames(20)
		main.run.save_to_disk()
		main.session.submit(main._answering_player(), {"k": "jump", "to": main.run.cluster().links[0]})
		await _frames(gap)       # the flash is playing
		var was_busy: bool = main.session.busy
		main.show_title()
		await _frames(3)
		main.continue_run()
		await _frames(60)
		var answered := "no event came up"
		if not _events().is_empty():
			var window: Overlay = _events()[0]
			var id := window.get_instance_id()
			var page := window.page
			Overlay.press_shared.call(window, page, 0)
			await _frames(40)
			var still := is_instance_id_valid(id) and not (instance_from_id(id) as Node).is_queued_for_deletion() and (instance_from_id(id) as Overlay).page == page
			answered = "STUCK: the press did nothing" if still else "answered"
		var ok: bool = answered == "answered" and not main.session.busy
		failed += 0 if ok else 1
		print("%s quit %d frames into a jump (the queue was %s): after Continue the event is %s" % ["PASS" if ok else "FAIL", gap, "busy" if was_busy else "idle", answered])
		main.show_title()
		await _frames(20)
	print("quit mid jump: %s" % ("all hold" if failed == 0 else "%d FAILED" % failed))
	get_tree().quit(failed)

func _events() -> Array:
	return main.overlays.get_children().filter(func(w): return w is EventWindow and not w.is_queued_for_deletion())

func _frames(count: int) -> void:
	for index in count:
		await get_tree().process_frame
