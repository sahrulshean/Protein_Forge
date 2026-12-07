extends "res://tests/ui_checks.gd"
## Runtime screenshots for evidence/polish_revision/ with motion ON (needs a display, not --headless).
## Uses an isolated save file and deletes it afterwards.

var perf: Array[Dictionary] = []

## Averages engine monitors over ~1 s on the current screen.
func measure(label: String) -> void:
	var fps: float = 0.0
	var process_ms: float = 0.0
	var draws: float = 0.0
	for index: int in range(30):
		await process_frame
		fps += Performance.get_monitor(Performance.TIME_FPS)
		process_ms += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	perf.append({"screen": label, "fps_avg": snappedf(fps / 30.0, 0.1), "process_ms_avg": snappedf(process_ms / 30.0, 0.01), "draw_calls_avg": snappedf(draws / 30.0, 0.1), "nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT), "texture_mem_mb": snappedf(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, 0.1)})

func settle(seconds: float = 0.5) -> void:
	await create_timer(seconds).timeout
	await frame()

func snap(filename: String, seconds: float = 0.5) -> void:
	await settle(seconds)
	await shot(filename)

## Captures a few frames while the cargo simulation runs, to show continuous motion.
func capture_run(prefix: String) -> void:
	await click(node("Run"))
	for index: int in range(4):
		await create_timer(0.32).timeout
		await shot("%s_anim_%d" % [prefix, index])
	await wait_for_simulation()

func run() -> void:
	shot_dir = "res://evidence/polish_revision/"
	root.size = Vector2i(1280, 720)
	store = root.get_node("ProgressStore")
	store.save_path = "user://qa_evidence_progress.json"
	store.reset_progress()
	store.reset_assessments()
	store.tutorial_done = false
	store.settings.reduced_motion = false
	store.settings.muted = true
	app = load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await snap("01_menu", 0.8)
	await measure("menu idle")
	await click(node("Play"))
	await snap("02_onboarding")
	await click(node("Tutorial"))
	await click(node("TutorialCard_0"))
	await snap("03_tutorial")
	await click(node("TutorialSlot"))
	await click(node("TutorialRun"))
	await snap("03b_tutorial_done")
	await click(node("ModalAction_1"))
	await snap("04_map_start", 0.8)
	await click(node("Level_1"))
	await snap("05_level_1")
	await measure("level 1 idle")
	# Drag in progress: preview follows the pointer and valid slots glow.
	var start: Vector2 = point(node("Bank_golgi"))
	var target: Vector2 = point(node("Slot_0"))
	await motion(start)
	await mouse(start, true)
	await motion(start + Vector2(24, 0), true, Vector2(24, 0))
	await motion(target + Vector2(-10, 10), true, target - start)
	await shot("06_drag_and_drop")
	await mouse(target + Vector2(-10, 10), false)
	await capture_run("07_level_1_wrong")
	await snap("08_error_feedback", 0.4)
	await click(node("ModalAction_0"))
	await drag(node("Bank_ribosome"), node("Slot_0"))
	await capture_run("09_level_1_success")
	await snap("10_completion", 0.6)
	for number: int in range(2, 8):
		app.start_level(number)
		await snap("11_level_%d" % number, 0.5)
		await solve_with_clicks()
		if number == 7:
			await click(node("Run"))
			await measure("level 7 cargo simulation")
			await wait_for_simulation()
		else:
			await capture_run("12_level_%d" % number)
		await snap("13_level_%d_complete" % number, 0.6)
	await click(node("ModalAction_1"))
	await snap("14_learning_report")
	await click(node("ReportPost"))
	await snap("15_assessment")
	for answer: int in [1, 0, 2, 0, 1, 2, 2]:
		await click(node("AssessmentOption_%d" % answer))
	await click(node("ReportPost"))
	await snap("16_assessment_review")
	app.show_map()
	await snap("17_map_complete", 0.8)
	app.archive_index = 3
	app.show_archive()
	await snap("18_archive")
	app.show_settings()
	await snap("19_settings")
	app.show_menu()
	await snap("20_menu_progress", 0.8)
	# Same canvas rendered at 1920×1080 (canvas_items stretch).
	root.size = Vector2i(1920, 1080)
	await snap("21_menu_1080p", 0.8)
	app.start_level(5)
	await snap("22_level_5_1080p", 0.6)
	app.show_archive()
	await snap("23_archive_1080p", 0.6)
	root.size = Vector2i(1280, 720)
	var file: FileAccess = FileAccess.open("res://evidence/polish_revision/performance.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"engine": Engine.get_version_info().string, "video_adapter": RenderingServer.get_video_adapter_name(), "note": "Diukur di container (Xvfb + rasterizer perangkat lunak). Bukan angka FPS perangkat siswa.", "samples": perf}, "\t"))
		file.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(store.save_path))
	print("EVIDENCE: captured")
	root.remove_child(app)
	app.free()
	app = null
	await frame()
	await create_timer(0.15).timeout
	quit(0)
