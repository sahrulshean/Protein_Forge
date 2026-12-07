class_name ForgeRoute
extends Control
## Native conveyor geometry and schematic molecules; no flattened gameplay image.

var connections: Array = []
var belts: Array = []
var map_path: bool = false
var cargo_position: Vector2 = Vector2(-100, -100):
	set(value):
		if show_cargo:
			trail.push_front(cargo_position)
			if trail.size() > 4: trail.pop_back()
		cargo_position = value
		queue_redraw()
var show_cargo: bool = false
var translation: bool = false
## Cargo layer only: colour, vesicle membrane, and entry scale of the moving protein.
var cargo_color: Color = Color("ffd571")
var cargo_wrapped: bool = false
var cargo_scale: float = 1.0:
	set(value):
		cargo_scale = value
		queue_redraw()
## Level 1: fraction of the polypeptide chain already assembled.
var chain_reveal: float = 1.0:
	set(value):
		chain_reveal = value
		queue_redraw()
var trail: Array[Vector2] = []
var foot_style: StyleBoxFlat = ForgeUI.box(Color("7c7d92"), Color("38455d"), 4, 3)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func draw_belt(a: Vector2, b: Vector2) -> void:
	var length: float = (b - a).length()
	var direction: Vector2 = (b - a).normalized()
	var normal: Vector2 = direction.orthogonal()
	# Two floor supports and a riveted steel conveyor, as in the blueprint.
	if absf(direction.y) < 0.1:
		for ratio: float in [0.12, 0.87]:
			var foot: Vector2 = a.lerp(b, ratio) + Vector2(0, 18)
			draw_style_box(foot_style, Rect2(foot - Vector2(8, 0), Vector2(16, 35)))
	draw_line(a + Vector2(0, 5), b + Vector2(0, 5), Color("5f4a54"), 42, true)
	draw_line(a, b, Color("33435d"), 39, true)
	draw_line(a, b, Color("8191a6"), 31, true)
	draw_line(a, b, Color("4d5872"), 19, true)
	for index: int in range(int(length / 24) + 1):
		var point: Vector2 = a + direction * index * 24
		draw_line(point - normal * 9, point + normal * 9, Color("687c92"), 9, true)
		draw_circle(point, 3, Color("f4cc72"))
	draw_line(a - normal * 15, b - normal * 15, Color("c0c8c5"), 2, true)

func _draw() -> void:
	for belt: Array in belts:
		draw_belt(belt[0], belt[1])
	for pair: Array in connections:
		var a: Vector2 = pair[0]
		var b: Vector2 = pair[1]
		if map_path:
			draw_line(a + Vector2(0, 3), b + Vector2(0, 3), Color("344858"), 13, true)
			draw_line(a, b, Color("e4f0e9"), 7, true)
		elif belts.is_empty() and not translation:
			draw_line(a, b, Color("455769"), 14, true)
			draw_line(a, b, Color("d8ba7d"), 8, true)
		if pair.size() < 3 or bool(pair[2]):
			var direction: Vector2 = (b - a).normalized()
			var tip: Vector2 = b - direction * (4 if map_path else 3)
			var wing: Vector2 = direction.orthogonal() * (11 if map_path else 7)
			var points: PackedVector2Array = PackedVector2Array([tip, tip - direction * 17 + wing, tip - direction * 17 - wing])
			draw_colored_polygon(points, Color("e9f1e7") if map_path else Color("ffe7a7"))
	if translation:
		for index: int in range(14):
			var x: float = 50 + index * 15
			var y: float = 220 + sin(index * 0.8) * 9
			draw_line(Vector2(x, y), Vector2(x + 14, 220 + sin((index + 1) * 0.8) * 9), Color("c4425d"), 6, true)
			if index % 2 == 0: draw_line(Vector2(x, y), Vector2(x, y - 13), Color("9e4256"), 3, true)
		for index: int in range(roundi(8 * chain_reveal)):
			var point: Vector2 = Vector2(714 + index * 17, 213 + sin(index * 0.9) * 12)
			draw_circle(point, 11, Color("493e73"))
			draw_circle(point, 8, Color("a68beb"))
			draw_circle(point + Vector2(-2, -3), 2.5, Color("e5ceff"))
	if show_cargo:
		for index: int in range(trail.size()):
			draw_circle(trail[index], (9.0 - index * 1.6) * cargo_scale, Color(cargo_color, 0.32 - index * 0.07))
		var r: float = cargo_scale
		if cargo_wrapped:
			# Vesicle membrane around the cargo: a schematic, not to scale.
			draw_circle(cargo_position, 25 * r, Color(0.78, 0.69, 1.0, 0.45))
			draw_arc(cargo_position, 25 * r, 0, TAU, 40, Color("6a4fa8"), 3.0, true)
		draw_circle(cargo_position, 16 * r, Color("3b2a52"))
		draw_circle(cargo_position, 12 * r, cargo_color)
		draw_circle(cargo_position + Vector2(-4, -4) * r, 4 * r, cargo_color.lightened(0.6))

## Moves the cargo along a curve at a speed proportional to its length (ease in/out once).
func travel(curve: Curve2D, speed: float = ForgeUI.CARGO_SPEED) -> void:
	var length: float = curve.get_baked_length()
	if length < 1.0:
		return
	var tween: Tween = create_tween()
	tween.tween_method(func(distance: float) -> void: cargo_position = curve.sample_baked(distance), 0.0, length, maxf(0.3, length / speed)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
