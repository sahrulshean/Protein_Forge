extends SceneTree
## Frame-time probe: godot --path . --resolution 1280x720 --script res://tests/perf_probe.gd
## Prints average / 95th-percentile frame time (ms) per screen. Needs a display.

var app: Control
var results: Array[Dictionary] = []

func _initialize() -> void:
	call_deferred("run")

func sample(label: String, frames: int = 240) -> void:
	for index: int in range(20): await process_frame
	var times: Array[float] = []
	var last: int = Time.get_ticks_usec()
	for index: int in range(frames):
		await process_frame
		var now: int = Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
	times.sort()
	var total: float = 0.0
	for value: float in times: total += value
	results.append({"screen": label, "avg_ms": snappedf(total / times.size(), 0.01), "p95_ms": snappedf(times[int(times.size() * 0.95)], 0.01), "draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT)})

func run() -> void:
	var store: Node = root.get_node("ProgressStore")
	store.save_path = "user://qa_perf_progress.json"
	store.reset_progress()
	for number: int in range(1, 8): store.record(number, 3, 100)
	store.settings.reduced_motion = false
	store.settings.muted = true
	app = load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await sample("menu idle")
	app.start_level(7)
	await sample("level 7 idle")
	app.start_level(5)
	app.model.placements = app.model.spec.expected.duplicate()
	app.run_simulation()
	await sample("level 5 cargo simulation", 120)
	print("PERF " + JSON.stringify({"engine": Engine.get_version_info().string, "adapter": RenderingServer.get_video_adapter_name(), "results": results}))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(store.save_path))
	quit(0)
