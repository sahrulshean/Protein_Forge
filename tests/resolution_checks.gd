extends "res://tests/blueprint_ui_checks.gd"
## Window-size checks. Run once per size, e.g.:
## godot --path . --resolution 1366x768 --script res://tests/resolution_checks.gd
## Screenshots: evidence/polish_revision/resolutions/<W>x<H>_<screen>.png

var tag_size: String = ""

func run() -> void:
	await frame()
	var window: Vector2i = root.size
	tag_size = "%dx%d" % [window.x, window.y]
	shot_dir = "res://evidence/polish_revision/resolutions/"
	store = root.get_node("ProgressStore")
	store.save_path = "user://qa_resolution_progress.json"
	store.reset_progress()
	# Unlock every level so each one can be opened for the layout check.
	for number: int in range(1, 8): store.record(number, 3, 100)
	store.settings.reduced_motion = true
	store.settings.muted = true
	app = load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await frame()
	check(app.get_viewport_rect().size == Vector2(1280, 720), tag_size + ": design canvas stays 1280×720 (canvas_items + keep aspect)")
	var screens: Array[String] = ["menu", "map", "level_1", "level_5", "level_7", "archive", "report", "settings"]
	for name: String in screens:
		match name:
			"menu": app.show_menu()
			"map": app.show_map()
			"archive": app.show_archive()
			"report": app.show_report()
			"settings": app.show_settings()
			_: app.start_level(int(name.right(1)))
		await layout(tag_size + " " + name)
		await shot("%s_%s" % [tag_size, name])
	# Hit-test: clicking a scaled button still lands on that button.
	app.show_menu()
	await frame()
	await click(node("LevelSelect"))
	check(app.screen == "map", tag_size + ": scaled click reaches the intended button")
	var image: Image = root.get_texture().get_image()
	# Non-16:9 windows are letterboxed: the 16:9 frame fills one window axis and fits the other.
	var frame_size: Vector2i = image.get_size()
	var fits: bool = frame_size.x <= window.x and frame_size.y <= window.y and (absi(frame_size.x - window.x) <= 1 or absi(frame_size.y - window.y) <= 1)
	check(fits and absf(float(frame_size.x) / frame_size.y - 16.0 / 9.0) < 0.01, tag_size + ": 16:9 frame %s fills the window without distortion" % str(frame_size))
	for problem: String in layout_problems: print("LAYOUT: " + problem)
	var file: FileAccess = FileAccess.open("res://evidence/polish_revision/resolutions/%s_results.json" % tag_size, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"window": tag_size, "engine": Engine.get_version_info().string, "passed": passed, "failed": failed, "checks": checks, "layout_problems": layout_problems}, "\t"))
		file.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(store.save_path))
	print("RESOLUTION %s: %d passed, %d failed" % [tag_size, passed, failed])
	root.remove_child(app)
	app.free()
	app = null
	await frame()
	await create_timer(0.15).timeout
	quit(0 if failed == 0 else 1)
