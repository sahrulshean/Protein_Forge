extends SceneTree
## Run: godot --headless --path . --script res://tests/run_tests.gd

var passed: int = 0
var failed: int = 0
var checks: Array[Dictionary] = []

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, description: String) -> void:
	checks.append({"passed": value, "check": description})
	if value:
		passed += 1
	else:
		failed += 1
		push_error(description)

func solve(puzzle: ForgePuzzle) -> void:
	for index: int in puzzle.spec.editable:
		puzzle.place(index, puzzle.spec.expected[index])
	for id: String in puzzle.spec.correct_diagnoses:
		puzzle.choose_diagnosis(id)

func run() -> void:
	for number: int in range(1, 8):
		var puzzle: ForgePuzzle = ForgePuzzle.new(number)
		check(not puzzle.inspect_answer().ok, "L%d initial state is not a completed answer" % number)
		check(not puzzle.place(-1, "ribosome"), "L%d rejects invalid slot index" % number)
		check(not puzzle.place(int(puzzle.spec.editable[0]), "unknown_asset"), "L%d rejects unknown bank token" % number)
		solve(puzzle)
		check(puzzle.inspect_answer().ok, "L%d intended solution and diagnosis accepted" % number)
		var answer: Dictionary = puzzle.submit()
		check(answer.ok and answer.score == 100 and answer.stars == 3 and puzzle.attempts == 1, "L%d first correct run earns 100 and three stars" % number)
		puzzle.submit()
		check(puzzle.attempts == 1, "L%d duplicate submit is idempotent" % number)
		check(not puzzle.place(int(puzzle.spec.editable[0]), ""), "L%d completed board cannot mutate" % number)
		var replay: ForgePuzzle = ForgePuzzle.new(number)
		if replay.inspect_answer().kind == "incomplete":
			check(not replay.submit().ok and replay.mistakes == 0 and replay.attempts == 0, "L%d incomplete input is not penalized" % number)
		solve(replay)
		var first: int = int(replay.spec.editable[0])
		for token: String in replay.spec.bank:
			if token != replay.spec.expected[first]:
				replay.place(first, token)
				break
		check(not replay.submit().ok and replay.mistakes == 1 and replay.attempts == 1, "L%d complete wrong run counts one attempt and one mistake" % number)
		for index: int in range(5):
			replay.hint()
		check(replay.hints_used == 3, "L%d progressive hints capped at three" % number)
		replay.reset_board()
		check(replay.mistakes == 1 and replay.attempts == 1 and replay.hints_used == 3 and replay.placements == replay.spec.initial, "L%d reset preserves scoring history" % number)
		solve(replay)
		var retry: Dictionary = replay.submit()
		check(retry.ok and retry.score == 75 and retry.stars == 2, "L%d successful retry applies mistake and hint penalties" % number)
		var wrong: ForgePuzzle = ForgePuzzle.new(number)
		solve(wrong)
		var editable_index: int = int(wrong.spec.editable[0])
		for token: String in wrong.spec.bank:
			if token != wrong.spec.expected[editable_index]:
				wrong.place(editable_index, token)
				break
		check(not wrong.inspect_answer().ok and wrong.inspect_answer().slot == editable_index, "L%d detects a misplaced component at the correct slot" % number)
	var swap: ForgePuzzle = ForgePuzzle.new(3)
	check(not swap.move(0, 1), "Fixed route nodes cannot be moved")
	check(swap.move(1, 3) and swap.inspect_answer().ok, "Swapping ER and Golgi repairs Level 3")
	var missing_diagnosis: ForgePuzzle = ForgePuzzle.new(6)
	for idx: int in missing_diagnosis.spec.editable:
		missing_diagnosis.place(idx, missing_diagnosis.spec.expected[idx])
	check(missing_diagnosis.submit().kind == "incomplete" and missing_diagnosis.attempts == 0, "Missing diagnosis does not consume attempts")
	var diagnosis: ForgePuzzle = ForgePuzzle.new(6)
	solve(diagnosis)
	diagnosis.choose_diagnosis("energy")
	check(not diagnosis.inspect_answer().ok and diagnosis.diagnoses == ["energy"], "L6 uses one diagnosis and rejects an incorrect explanation")
	diagnosis.choose_diagnosis("sorting")
	check(diagnosis.inspect_answer().ok, "L6 accepts corrected diagnosis plus destination")
	var crisis: ForgePuzzle = ForgePuzzle.new(7)
	solve(crisis)
	crisis.choose_diagnosis("energy")
	check(not crisis.inspect_answer().ok, "L7 rejects extra diagnosis even with a repaired route")
	crisis.choose_diagnosis("energy")
	check(crisis.inspect_answer().ok, "L7 requires the exact three fault categories")
	var floor_score: ForgePuzzle = ForgePuzzle.new(1)
	floor_score.place(0, "golgi")
	for index: int in range(20):
		floor_score.submit()
	solve(floor_score)
	check(floor_score.submit().score == 40 and floor_score.result.stars == 1, "Score has a 40 point floor and one-star fallback")
	var hinted: ForgePuzzle = ForgePuzzle.new(1)
	hinted.hint()
	solve(hinted)
	check(hinted.submit().stars == 2 and hinted.result.score == 95, "A hint prevents three stars even without a mistake")
	var store: Node = root.get_node("ProgressStore")
	store.save_path = "user://qa_model_progress.json"
	store.reset_progress()
	check(store.unlocked(1) and not store.unlocked(2) and not store.unlocked(0) and not store.unlocked(8), "New progress unlocks only Level 1 and bounds are checked")
	check(not store.record(4, 3, 100), "Locked levels cannot be recorded out of order")
	for number: int in range(1, 8):
		check(store.record(number, 3, 100), "L%d progress can be saved sequentially" % number)
	check(store.total_stars() == 21 and store.next_level() == 0, "All seven levels completed; no next level remains")
	store.record(2, 1, 40)
	check(store.stars[1] == 3 and store.scores[1] == 100, "Replay cannot lower the best record")
	store.settings.volume = 0.27
	store.settings.muted = true
	store.settings.reduced_motion = true
	check(store.save_progress(), "Settings and progress save succeeds")
	store.stars[6] = 0
	store.settings.muted = false
	store.load_progress()
	check(store.total_stars() == 21 and store.settings.muted and is_equal_approx(float(store.settings.volume), 0.27) and store.settings.reduced_motion, "Progress and settings round-trip through JSON")
	var quiz = preload("res://scripts/assessment_data.gd")
	check(quiz.score("pre", [0, 1, 2, 1, 0, 2, 1]) == 7, "All pre-assessment answer keys are counted")
	check(quiz.score("post", [1, 0, 2, 0, 1, 2, 2]) == 7, "All post-assessment answer keys are counted")
	store.reset_assessments()
	check(store.record_assessment("pre", [0, 1, 2, 1, 0, 2, 1]), "Assessment can be saved independently")
	check(not store.record_assessment("pre", [2, 2, 2, 2, 2, 2, 2]), "First completed assessment is retained")
	store.load_progress()
	check(store.assessments.has("pre") and quiz.score("pre", store.assessments.pre) == 7, "Assessment survives save/load")
	store.reset_progress()
	check(store.assessments.has("pre"), "Reset game progress preserves assessment")
	store.reset_assessments()
	check(store.assessments.is_empty(), "Separate assessment reset works")
	check(store.total_stars() == 0 and store.settings.muted, "Reset clears progress and preserves settings")
	var corrupt: FileAccess = FileAccess.open(store.save_path, FileAccess.WRITE)
	corrupt.store_string("{not valid json")
	corrupt.close()
	store.load_progress()
	check(store.total_stars() == 0 and store.settings == store.DEFAULT_SETTINGS, "Corrupt save falls back safely to a fresh game")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(store.save_path))
	var report: Dictionary = {"suite": "puzzle_and_persistence", "engine": Engine.get_version_info().string, "passed": passed, "failed": failed, "checks": checks}
	var file: FileAccess = FileAccess.open("res://evidence/polish_revision/model_test_results.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report, "\t"))
	print("MODEL & SAVE: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
