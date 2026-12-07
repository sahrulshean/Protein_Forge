class_name ForgeProtein
extends Control
## A schematic protein chain, clearly distinct from organelle sprites.

var token_id: String = "cargo_secreted"
const INK: Color = Color("322449")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	var color: Color = Color(ForgeData.token(token_id).color)
	var points: PackedVector2Array = PackedVector2Array()
	var scale_factor: float = minf(size.x / 120.0, size.y / 80.0)
	var center: Vector2 = size / 2.0
	for index: int in range(10):
		var p: Vector2
		if token_id == "cargo_membrane":
			p = Vector2(sin(index * 1.0) * 20.0, -28.0 + index * 6.0)
		elif token_id == "cargo_lysosomal":
			p = Vector2(cos(index * 1.4) * (14 + index * 1.6), sin(index * 1.4) * 22.0)
		else:
			p = Vector2(-45.0 + index * 10.0, sin(index * 0.9) * 17.0)
		points.append(center + p * scale_factor)
	if token_id == "cargo_membrane":
		draw_line(center + Vector2(-38, 8) * scale_factor, center + Vector2(38, 8) * scale_factor, Color("b9d2e9"), 9 * scale_factor, true)
	for index: int in range(points.size() - 1):
		draw_line(points[index], points[index + 1], INK, 5.0 * scale_factor, true)
	for p: Vector2 in points:
		draw_circle(p, 7.7 * scale_factor, INK)
		draw_circle(p, 5.5 * scale_factor, color)
		draw_circle(p + Vector2(-1.6, -1.8) * scale_factor, 1.8 * scale_factor, color.lightened(0.55))
