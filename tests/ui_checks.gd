extends SceneTree
## Native click, keyboard, drag/drop, navigation, and screenshot integration.
## Run without --headless to capture actual viewport PNGs in evidence/.

var app: Control
var store: Node
var passed: int = 0
var failed: int = 0
var checks: Array[Dictionary] = []
var shot_dir: String = "res://evidence/polish_revision/ui_suite/"

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, description: String) -> void:
	checks.append({"passed": value, "check": description})
	if value:
		passed += 1
	else:
		failed += 1
		push_error(description)

func frame() -> void:
	await process_frame
	await process_frame

func node(key: String) -> Control:
	return app.find_child(key, true, false) as Control

func point(control: Control) -> Vector2:
	return control.get_global_rect().get_center()

func motion(where: Vector2, pressed: bool = false, relative: Vector2 = Vector2.ZERO) -> void:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.position = where
	event.global_position = where
	event.relative = relative
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	root.push_input(event, true)
	await frame()

func mouse(where: Vector2, pressed: bool) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.position = where
	event.global_position = where
	event.button_index = MOUSE_BUTTON_LEFT
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	event.pressed = pressed
	root.push_input(event, true)
	await frame()

func click(control: Control) -> void:
	var where: Vector2 = point(control)
	await motion(where)
	await mouse(where, true)
	await mouse(where, false)

func drag(source: Control, target: Control) -> void:
	var start: Vector2 = point(source)
	var end: Vector2 = point(target)
	await motion(start)
	await mouse(start, true)
	await motion(start + Vector2(24, 0), true, Vector2(24, 0))
	await motion(end, true, end - start - Vector2(24, 0))
	await mouse(end, false)
	await frame()

func key(code: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	await frame()
	event = InputEventKey.new()
	event.keycode = code
	event.pressed = false
	root.push_input(event, true)
	await frame()

func shot(filename: String) -> void:
	await frame()
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(shot_dir))
		root.get_texture().get_image().save_png(shot_dir + filename + ".png")

func solve_with_clicks() -> void:
	for index: int in app.model.spec.editable:
		if app.model.placements[index] == app.model.spec.expected[index]:
			continue
		await click(node("Bank_" + str(app.model.spec.expected[index])))
		await click(node("Slot_%d" % index))
	for id: String in app.model.spec.correct_diagnoses:
		if not app.model.diagnoses.has(id):
			await click(node("Diagnosis_" + id))

func wait_for_simulation() -> void:
	for index: int in range(1000):
		if not app.busy:
			return
		await create_timer(0.01).timeout

func run() -> void:
	root.size = Vector2i(1280, 720)
	store = root.get_node("ProgressStore")
	store.save_path = "user://qa_ui_progress.json"
	store.reset_progress()
	store.reset_assessments()
	store.tutorial_done = false
	store.settings.reduced_motion = true
	store.settings.muted = true
	app = load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await frame()
	check(app.screen == "menu" and node("Play") != null, "Main scene opens the playable main menu")
	check(app.get_node_or_null("EditorPreview") == null, "Editor-only preview is gone at runtime")
	await shot("01_menu")
	await click(node("Help"))
	check(app.screen == "help" and node("Tutorial") != null, "Help opens interactive tutorial")
	await click(node("Tutorial"))
	await click(node("TutorialCard_0"))
	await click(node("TutorialSlot"))
	await click(node("TutorialRun"))
	check(store.tutorial_done and is_instance_valid(app.modal), "Tutorial can be completed without changing game stars")
	await click(node("ModalAction_1"))
	await key(KEY_ESCAPE)
	await click(node("LearningReport"))
	await click(node("ReportPre"))
	for answer: int in [0, 1, 2, 1, 0, 2, 1]:
		await click(node("AssessmentOption_%d" % answer))
	check(app.screen == "report" and store.assessments.has("pre"), "Pre-assessment stores the first completed answers")
	await click(node("ReportMenu"))
	await click(node("LevelSelect"))
	check(app.screen == "map" and node("Level_2").disabled, "Level select shows progression locks")
	await shot("02_map_locked")
	await click(node("Level_1"))
	check(app.screen == "game" and app.model.spec.id == 1, "Map enters Level 1")
	# Native keyboard card selection followed by native slot click.
	node("Bank_golgi").grab_focus()
	await key(KEY_ENTER)
	await click(node("Slot_0"))
	check(app.model.placements[0] == "golgi", "Keyboard selects a card and click places it")
	await click(node("Run"))
	check(app.model.mistakes == 1 and is_instance_valid(app.modal), "Incorrect answer opens explanatory feedback and counts a mistake")
	await shot("03_wrong_feedback")
	check(app.model.hints_used == 0 and node("Run").focus_mode == Control.FOCUS_NONE, "Error feedback does not consume hints and locks underlying keyboard focus")
	await click(node("ModalAction_0"))
	check(app.model.placements[0] == "golgi" and not is_instance_valid(app.modal), "Retry keeps the board for repair")
	await click(node("Hint"))
	check(app.model.hints_used == 1 and is_instance_valid(app.modal), "Hint opens progressive guidance")
	await key(KEY_ESCAPE)
	await click(node("ResetBoard"))
	check(app.model.placements[0] == "" and app.model.attempts == 1 and app.model.hints_used == 1, "Reset button restores board without clearing history")
	await drag(node("Bank_ribosome"), node("Slot_0"))
	check(app.model.placements[0] == "ribosome", "Native drag and drop inserts a bank card")
	await click(node("Run"))
	check(app.model.completed and store.stars[0] == 2 and store.unlocked(2), "Completed Level 1 saves stars and unlocks Level 2")
	await shot("04_level_complete")
	await click(node("ModalAction_1"))
	check(app.model.spec.id == 2, "Next Level button enters newly unlocked level")
	await solve_with_clicks()
	await shot("05_level_2")
	await click(node("Run"))
	check(app.model.completed and store.stars[1] == 3, "Level 2 sequence can be solved through the interface")
	await click(node("ModalAction_1"))
	await drag(node("Slot_1"), node("Slot_3"))
	check(app.model.placements == app.model.spec.expected, "Native slot-to-slot drag swaps the misplaced ER and Golgi")
	await shot("06_level_3")
	await click(node("Run"))
	check(app.model.completed and store.stars[2] == 3, "Repaired Level 3 completes")
	await click(node("ModalAction_1"))
	await shot("07_level_4")
	await solve_with_clicks()
	# Exercise the animated path once as well as reduced-motion mode.
	store.settings.reduced_motion = false
	await click(node("Run"))
	await click(node("Back"))
	check(app.screen == "game" and app.model.spec.id == 4, "Navigation cannot interrupt an active cargo simulation")
	await wait_for_simulation()
	check(app.model.completed and not app.busy and store.stars[3] == 3, "Level 4 animated cargo simulation finishes and saves progress")
	store.settings.reduced_motion = true
	await click(node("ModalAction_1"))
	await shot("08_level_5")
	await solve_with_clicks()
	store.settings.reduced_motion = false
	await click(node("Run"))
	await wait_for_simulation()
	check(app.model.completed and not app.busy and store.stars[4] == 3, "Level 5 animates separate Golgi cargo branches and completes all three destinations")
	store.settings.reduced_motion = true
	await click(node("ModalAction_1"))
	await solve_with_clicks()
	await shot("09_level_6")
	await click(node("Run"))
	check(app.model.completed and store.stars[5] == 3, "Level 6 accepts diagnosis plus repaired destination")
	await click(node("ModalAction_1"))
	await shot("10_level_7_crisis")
	await solve_with_clicks()
	await click(node("Run"))
	check(app.model.completed and store.stars[6] == 3, "Integrated Level 7 can be diagnosed and repaired through the interface")
	await shot("11_final_complete")
	await click(node("ModalAction_1"))
	check(app.screen == "report", "Last level opens learning report")
	await click(node("ReportPost"))
	for answer: int in [1, 0, 2, 0, 1, 2, 2]:
		await click(node("AssessmentOption_%d" % answer))
	check(store.assessments.has("post") and app.screen == "report", "Post-assessment is independent of game stars")
	await click(node("ReportMap"))
	check(app.screen == "map" and not node("Level_7").disabled, "Completion returns to the fully unlocked level map")
	await shot("12_map_complete")
	await click(node("MapArchive"))
	check(app.screen == "archive", "Map opens Protein Archive")
	for index: int in range(9):
		await click(node("Archive_%d" % index))
		check(app.archive_index == index, "Archive entry %d is browsable" % (index + 1))
	await shot("13_archive")
	await key(KEY_ESCAPE)
	await click(node("Settings"))
	check(app.screen == "settings", "Menu opens settings")
	await click(node("Mute"))
	check(not store.settings.muted, "Sound setting toggles and persists")
	await click(node("ReducedMotion"))
	check(not store.settings.reduced_motion, "Reduced-motion setting toggles and persists")
	await shot("14_settings")
	var star_total: int = store.total_stars()
	await click(node("ResetProgress"))
	await click(node("ModalAction_0"))
	check(store.total_stars() == star_total, "Cancelling reset keeps all progress")
	store.load_progress()
	check(store.total_stars() == star_total and not store.settings.muted, "UI progress and settings survive reload")
	# Reopen the completed game in a second scene instance from its saved data.
	root.remove_child(app)
	app.queue_free()
	app = load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await frame()
	await click(node("LevelSelect"))
	check(not node("Level_7").disabled, "Fresh scene restores all previously unlocked levels")
	await key(KEY_ESCAPE)
	await click(node("Settings"))
	await click(node("ResetProgress"))
	await click(node("ModalAction_1"))
	check(store.total_stars() == 0 and store.unlocked(1) and not store.unlocked(2), "Confirmed reset clears only the isolated QA progress")
	var file: FileAccess = FileAccess.open("res://evidence/polish_revision/ui_test_results.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"suite": "native_ui", "engine": Engine.get_version_info().string, "renderer": DisplayServer.get_name(), "passed": passed, "failed": failed, "checks": checks}, "\t"))
		file.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(store.save_path))
	print("NATIVE UI: %d passed, %d failed" % [passed, failed])
	root.remove_child(app)
	app.free()
	app = null
	await frame()
	# The audio mixer releases its last click playback on its next mix cycle.
	await create_timer(0.15).timeout
	quit(0 if failed == 0 else 1)
