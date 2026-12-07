class_name ForgeStars
extends Control
## Crisp, scalable, ink-outlined reward stars instead of font-dependent glyphs.

var count: int = 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var radius: float = minf(size.x / 6.5, size.y / 2.15)
	for index: int in range(3):
		var center: Vector2 = Vector2(size.x * (index + 0.5) / 3.0, size.y * 0.52)
		var points: PackedVector2Array = PackedVector2Array()
		for step: int in range(10):
			var angle: float = -PI / 2 + step * PI / 5
			points.append(center + Vector2(cos(angle), sin(angle)) * radius * (1.0 if step % 2 == 0 else 0.48))
		var shadow: PackedVector2Array = PackedVector2Array()
		for point: Vector2 in points: shadow.append(point + Vector2(0, 3))
		draw_colored_polygon(shadow, Color("253a50"))
		draw_colored_polygon(points, Color("ffd465") if index < count else Color("9babb6"))
		points.append(points[0])
		draw_polyline(points, Color("704a26") if index < count else Color("3f5367"), 2.6, true)
		if index < count:
			draw_line(center + Vector2(-radius * 0.27, -radius * 0.14), center + Vector2(0, -radius * 0.65), Color("fff5c4"), 3, true)
