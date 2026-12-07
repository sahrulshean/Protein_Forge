extends Node
## Local, versioned persistence. Best records never decrease during replay.

const DEFAULT_SETTINGS: Dictionary = {"volume": 0.55, "muted": false, "reduced_motion": false}
var save_path: String = "user://protein_forge_progress_v1.json"
var stars: Array[int] = [0, 0, 0, 0, 0, 0, 0]
var scores: Array[int] = [0, 0, 0, 0, 0, 0, 0]
var settings: Dictionary = DEFAULT_SETTINGS.duplicate()
var last_save_ok: bool = true
var tutorial_done: bool = false
var assessments: Dictionary = {}
var session_records: Dictionary = {}

func record_assessment(kind: String, answers: Array) -> bool:
	if kind not in ["pre", "post"] or assessments.has(kind) or answers.size() != 7:
		return false
	for answer: Variant in answers:
		if not answer is int or int(answer) < 0 or int(answer) > 2: return false
	assessments[kind] = answers.duplicate()
	return save_progress()

func reset_assessments() -> bool:
	assessments.clear()
	return save_progress()


func _ready() -> void:
	load_progress()

func unlocked(number: int) -> bool:
	return number >= 1 and number <= 7 and (number == 1 or stars[number - 2] > 0)

func next_level() -> int:
	for index: int in range(7):
		if stars[index] == 0:
			return index + 1
	return 0

func total_stars() -> int:
	var total: int = 0
	for value: int in stars:
		total += value
	return total

func record(number: int, earned_stars: int, score: int) -> bool:
	if number < 1 or number > 7 or not unlocked(number):
		return false
	stars[number - 1] = maxi(stars[number - 1], clampi(earned_stars, 1, 3))
	scores[number - 1] = maxi(scores[number - 1], clampi(score, 0, 100))
	return save_progress()

func save_progress() -> bool:
	var temp_path: String = save_path + ".tmp"
	var file: FileAccess = FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		last_save_ok = false
		return false
	file.store_string(JSON.stringify({"version": 2, "stars": stars, "scores": scores, "settings": settings, "tutorial_done": tutorial_done, "assessments": assessments, "session_records": session_records}, "\t"))
	file.close()
	var error: Error = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp_path), ProjectSettings.globalize_path(save_path))
	last_save_ok = error == OK
	return last_save_ok

func load_progress() -> void:
	stars.assign([0, 0, 0, 0, 0, 0, 0])
	scores.assign([0, 0, 0, 0, 0, 0, 0])
	settings = DEFAULT_SETTINGS.duplicate()
	tutorial_done = false
	assessments = {}
	session_records = {}
	if not FileAccess.file_exists(save_path):
		return
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(save_path)) != OK:
		return
	var parsed: Variant = parser.data
	if not parsed is Dictionary:
		return
	# JSON numbers load as float; Array membership is type-strict, so compare as int.
	var version: Variant = parsed.get("version", 0)
	if not (version is int or version is float) or int(version) not in [1, 2]:
		return
	if parsed.get("tutorial_done") is bool:
		tutorial_done = parsed.tutorial_done
	var stored_assessments: Variant = parsed.get("assessments", {})
	if stored_assessments is Dictionary:
		for kind: String in ["pre", "post"]:
			var saved_answers: Variant = stored_assessments.get(kind, [])
			if saved_answers is Array and saved_answers.size() == 7:
				var valid: bool = true
				for answer: Variant in saved_answers:
					if not (answer is int or answer is float) or float(answer) != int(answer) or int(answer) < 0 or int(answer) > 2:
						valid = false
				if valid: assessments[kind] = saved_answers
	var records: Variant = parsed.get("session_records", {})
	if records is Dictionary: session_records = records
	var saved_stars: Variant = parsed.get("stars", [])
	var saved_scores: Variant = parsed.get("scores", [])
	if saved_stars is Array and saved_stars.size() == 7:
		for index: int in range(7):
			if saved_stars[index] is float or saved_stars[index] is int:
				stars[index] = clampi(int(saved_stars[index]), 0, 3)
			if index > 0 and stars[index - 1] == 0:
				stars[index] = 0
	if saved_scores is Array and saved_scores.size() == 7:
		for index: int in range(7):
			if saved_scores[index] is float or saved_scores[index] is int:
				scores[index] = clampi(int(saved_scores[index]), 0, 100) if stars[index] > 0 else 0
	var saved_settings: Variant = parsed.get("settings", {})
	if saved_settings is Dictionary:
		if saved_settings.get("volume") is float or saved_settings.get("volume") is int:
			settings.volume = clampf(float(saved_settings.volume), 0.0, 1.0)
		if saved_settings.get("muted") is bool:
			settings.muted = saved_settings.muted
		if saved_settings.get("reduced_motion") is bool:
			settings.reduced_motion = saved_settings.reduced_motion

func reset_progress() -> bool:
	stars.assign([0, 0, 0, 0, 0, 0, 0])
	scores.assign([0, 0, 0, 0, 0, 0, 0])
	session_records.clear()
	return save_progress()
