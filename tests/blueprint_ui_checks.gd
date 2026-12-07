extends "res://tests/ui_checks.gd"
## Fit/overflow and interaction checks for the blueprint redesign.

var layout_problems: Array[String] = []

func inspect_labels(parent: Node, context: String) -> void:
	for child: Node in parent.get_children():
		if child is Label and child.is_visible_in_tree() and child.has_meta("design_rect"):
			var intended: Rect2 = child.get_meta("design_rect")
			var needed: Vector2 = child.get_combined_minimum_size()
			if needed.y > intended.size.y + 2:
				layout_problems.append("%s: '%s' needs %.1f px, available %.1f" % [context, child.text.left(55).replace("\n", " / "), needed.y, intended.size.y])
			var bounds: Rect2 = child.get_global_rect()
			if bounds.position.x < -1 or bounds.position.y < -5 or bounds.end.x > 1281 or bounds.end.y > 721:
				layout_problems.append("%s: label outside viewport: %s" % [context, child.text.left(35)])
		inspect_labels(child, context)

func layout(context: String) -> void:
	await frame()
	var count_before: int = layout_problems.size()
	inspect_labels(app, context)
	check(layout_problems.size() == count_before, context + ": all visible labels fit their allocated space and the viewport")

func run() -> void:
	root.size = Vector2i(1280, 720)
	store = root.get_node("ProgressStore")
	store.save_path = "user://qa_blueprint_progress.json"
	store.reset_progress()
	store.settings.reduced_motion = true
	store.settings.muted = true
	app = load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await frame()
	check(ForgeUI.FONT.get_font_name().contains("Roboto Condensed"), "Bundled Roboto Condensed loads offline")
	await layout("Main menu")
	await click(node("Help"))
	await layout("Help")
	await click(node("Back"))
	await click(node("LevelSelect"))
	await layout("Level map")
	for number: int in range(1, 8):
		app.start_level(number)
		await frame()
		await layout("Level %d initial" % number)
		await shot("blueprint_level_%d" % number)
		if number == 4:
			await click(node("Run"))
			check(app.model.attempts == 0 and app.model.mistakes == 0, "Incomplete board does not consume score")
			await layout("Level 4 incomplete feedback")
			await shot("blueprint_level_4_feedback")
			var attempts_before: int = app.model.attempts
			# Probe Run outside the modal panel.
			var run_bounds: Rect2 = node("Run").get_global_rect()
			var blocked_point: Vector2 = run_bounds.position + Vector2(run_bounds.size.x / 2, 8)
			await motion(blocked_point)
			await mouse(blocked_point, true)
			await mouse(blocked_point, false)
			check(app.model.attempts == attempts_before and is_instance_valid(app.modal), "Feedback modal blocks the underlying simulation button")
			await click(node("ModalAction_0"))
		if number == 6:
			# Wrong diagnosis with motion ON: feedback only, no cargo run, no hint used.
			store.settings.reduced_motion = false
			await click(node("Bank_membrane"))
			await click(node("Slot_4"))
			await click(node("Diagnosis_translation"))
			await click(node("Run"))
			check(app.model.mistakes == 1 and not app.busy and not app.cargo.show_cargo and app.model.hints_used == 0 and is_instance_valid(app.modal), "Wrong diagnosis shows feedback without a cargo simulation or hint cost")
			await click(node("ModalAction_0"))
			store.settings.reduced_motion = true
		await click(node("Hint"))
		await layout("Level %d hint" % number)
		await key(KEY_ESCAPE)
		await solve_with_clicks()
		await click(node("Run"))
		await layout("Level %d completion" % number)
		check(app.model.completed, "Level %d remains completable after redesign" % number)
		await click(node("ModalAction_0"))
	app.show_archive()
	await frame()
	for index: int in range(9):
		await click(node("Archive_%d" % index))
		await layout("Archive %d" % (index + 1))
	app.archive_index = 3
	app.show_archive()
	await shot("blueprint_archive_golgi")
	await click(node("ArchiveNext"))
	check(app.archive_index == 4, "Archive next arrow changes the page")
	await click(node("ArchivePrev"))
	check(app.archive_index == 3, "Archive previous arrow changes the page")
	await key(KEY_ESCAPE)
	await click(node("Settings"))
	await layout("Settings")
	await click(node("ResetProgress"))
	await layout("Reset confirmation")
	await click(node("ModalAction_0"))
	# A different aspect ratio must retain the 1280x720 canvas with letterboxing.
	root.size = Vector2i(1024, 768)
	await frame()
	check(app.get_viewport_rect().size == Vector2(1280, 720), "4:3 window preserves the complete 16:9 design canvas")
	root.size = Vector2i(1280, 720)
	await frame()
	for problem: String in layout_problems: print("LAYOUT: " + problem)
	var file: FileAccess = FileAccess.open("res://evidence/polish_revision/blueprint_ui_results.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"suite": "blueprint_ui", "engine": Engine.get_version_info().string, "passed": passed, "failed": failed, "checks": checks, "layout_problems": layout_problems}, "\t"))
		file.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(store.save_path))
	print("BLUEPRINT UI: %d passed, %d failed" % [passed, failed])
	root.remove_child(app)
	app.free()
	app = null
	await frame()
	quit(0 if failed == 0 else 1)
