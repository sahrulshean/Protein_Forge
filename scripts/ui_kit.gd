class_name ForgeUI
extends RefCounted

const INK: Color = Color("28374d")
const CREAM: Color = Color("fff9eb")
const GOLD: Color = Color("ffd06a")
const CYAN: Color = Color("78dcff")
const BLUE: Color = Color("2469b6")
const GREEN: Color = Color("5faf58")
const RED: Color = Color("ce465c")
# Design tokens shared by every screen (palette taken from the original illustrations).
const NAVY: Color = Color("293d53")
const MUTED: Color = Color("4f5e78")
const SUCCESS_TEXT: Color = Color("2f6b3a")
const ERROR_TEXT: Color = Color("a02e3c")
const PAPER: Color = Color("fff7e5")
# Motion tokens in seconds; cargo speed in design pixels per second.
const T_HOVER: float = 0.12
const T_SELECT: float = 0.15
const T_PLACE: float = 0.22
const T_MODAL: float = 0.22
const T_SCREEN: float = 0.24
const T_SUCCESS: float = 0.5
const CARGO_SPEED: float = 430.0
static var FONT: Font
static var BOLD: Font
static var DISPLAY: Font
static var ATLAS: Texture2D
const SPRITE_REGIONS: Array[Rect2] = [
	Rect2(22, 70, 383, 358), Rect2(433, 30, 411, 412), Rect2(857, 73, 379, 356),
	Rect2(38, 458, 366, 355), Rect2(439, 459, 399, 354), Rect2(881, 470, 333, 337),
	Rect2(22, 841, 424, 353), Rect2(465, 840, 357, 365), Rect2(858, 812, 375, 430)
]

static func initialize_assets() -> void:
	# Load only when the game starts, after the editor's first asset import.
	# Global class scanning must not hold live fonts while the importer replaces them.
	if FONT == null:
		FONT = load("res://assets/fonts/RobotoCondensed-Regular.ttf")
		BOLD = load("res://assets/fonts/RobotoCondensed-SemiBold.ttf")
		DISPLAY = load("res://assets/fonts/RobotoCondensed-ExtraBold.ttf")
		var fallback: Font = load("res://assets/fonts/DejaVuSans.ttf")
		FONT.fallbacks = [fallback]
		BOLD.fallbacks = [fallback]
		DISPLAY.fallbacks = [fallback]
		ATLAS = load("res://assets/art/organelle_atlas.png")

static func box(fill: Color, border: Color = INK, radius: int = 18, width: int = 3, shadow: int = 0) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	if shadow > 0:
		style.shadow_color = Color(0.07, 0.1, 0.18, 0.3)
		style.shadow_size = shadow
		style.shadow_offset = Vector2(0, 4)
	return style

static func atlas(index: int) -> AtlasTexture:
	var texture: AtlasTexture = AtlasTexture.new()
	texture.atlas = ATLAS
	# Individual regions keep neighbouring sprites out and preserve the guide's hair.
	texture.region = SPRITE_REGIONS[clampi(index, 0, 8)]
	texture.filter_clip = true
	return texture

static func place(node: Control, parent: Node, rect: Rect2) -> void:
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	node.set_meta("design_rect", rect)

static func panel(parent: Node, rect: Rect2, fill: Color = CREAM, radius: int = 18) -> Panel:
	var node: Panel = Panel.new()
	place(node, parent, rect)
	node.add_theme_stylebox_override("panel", box(fill, INK, radius, 2, 3))
	return node

static func label(parent: Node, value: String, rect: Rect2, font_size: int = 18, color: Color = INK, bold: bool = false, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var node: Label = Label.new()
	place(node, parent, rect)
	node.text = value
	node.add_theme_font_override("font", BOLD if bold else FONT)
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", color)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.horizontal_alignment = align
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

## Label on a small paper plate, for text that sits directly on the illustrated floor.
static func tag(parent: Node, value: String, rect: Rect2, font_size: int = 19, color: Color = INK) -> Label:
	var plate: Panel = panel(parent, rect, PAPER, 10)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label(plate, value, Rect2(Vector2.ZERO, rect.size), font_size, color, true, HORIZONTAL_ALIGNMENT_CENTER)

static func texture_style(path: String, margin: int = 17) -> StyleBoxTexture:
	var style: StyleBoxTexture = StyleBoxTexture.new()
	style.texture = load(path)
	style.texture_margin_left = margin
	style.texture_margin_right = margin
	style.texture_margin_top = margin
	style.texture_margin_bottom = margin
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 5
	style.content_margin_bottom = 7
	return style

static func skin_button(node: Button, kind: String = "blue") -> void:
	var white: bool = kind in ["blue", "green", "red"]
	var color: Color = Color("ffffff") if white else INK
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		node.add_theme_color_override(state, color)
	node.add_theme_color_override("font_disabled_color", Color("e0e6e9"))
	node.add_theme_color_override("font_outline_color", Color("183e6b") if white else Color(0, 0, 0, 0))
	node.add_theme_constant_override("outline_size", 3 if white else 0)
	for state: String in ["normal", "hover", "pressed"]:
		var style: StyleBoxTexture = texture_style("res://assets/ui/button_" + kind + ".svg")
		if state == "hover": style.modulate_color = Color(1.16, 1.12, 1.06)
		if state == "pressed": style.modulate_color = Color(0.83, 0.87, 0.94)
		node.add_theme_stylebox_override(state, style)
	node.add_theme_stylebox_override("disabled", texture_style("res://assets/ui/button_disabled.svg"))
	node.add_theme_stylebox_override("focus", box(Color(0, 0, 0, 0), GOLD, 16, 2))

static func button(parent: Node, value: String, rect: Rect2, fill: Color = BLUE, font_size: int = 23) -> Button:
	var node: Button = Button.new()
	place(node, parent, rect)
	node.text = value
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.add_theme_font_override("font", BOLD)
	node.add_theme_font_size_override("font_size", font_size)
	var kind: String = "blue" if fill == BLUE else ("green" if fill == GREEN else ("red" if fill == RED else "cream"))
	skin_button(node, kind)
	return node

static func image(parent: Node, path: String, rect: Rect2) -> TextureRect:
	var node: TextureRect = TextureRect.new()
	place(node, parent, rect)
	node.texture = load(path)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

static func stars(parent: Node, count: int, rect: Rect2) -> ForgeStars:
	var node: ForgeStars = ForgeStars.new()
	node.count = count
	place(node, parent, rect)
	return node

static func picture(parent: Node, index: int, rect: Rect2) -> TextureRect:
	var node: TextureRect = TextureRect.new()
	place(node, parent, rect)
	node.texture = atlas(index)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

static func token_picture(parent: Node, id: String, rect: Rect2) -> Control:
	if id.begins_with("cargo_"):
		var node: ForgeProtein = ForgeProtein.new()
		node.token_id = id
		place(node, parent, rect)
		return node
	return picture(parent, int(ForgeData.token(id).sprite), rect)

static func stars_text(count: int) -> String:
	return "★".repeat(clampi(count, 0, 3)) + "☆".repeat(3 - clampi(count, 0, 3))

static func motion_enabled() -> bool:
	# Looked up at runtime: test runners may compile this class before autoloads exist.
	var store: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("ProgressStore")
	return store == null or not bool(store.settings.reduced_motion)

## Fades (and optionally lifts) a freshly built node in. Tween dies with the node.
static func reveal(node: CanvasItem, delay: float = 0.0, lift: float = 0.0, duration: float = T_SCREEN) -> void:
	if not motion_enabled() or not node.is_inside_tree():
		return
	node.modulate.a = 0.0
	var tween: Tween = node.create_tween().set_parallel(true).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(node, "modulate:a", 1.0, duration).set_delay(delay)
	if lift != 0.0 and node is Control:
		var control: Control = node as Control
		var target: Vector2 = control.position
		control.position = target + Vector2(0, lift)
		tween.tween_property(control, "position", target, duration).set_delay(delay)

## Short scale pop around the centre, used for placement and success feedback.
static func pop(node: Control, from: float = 0.88, duration: float = T_PLACE) -> void:
	if not motion_enabled() or not node.is_inside_tree():
		return
	node.pivot_offset = node.size / 2.0
	node.scale = Vector2.ONE * from
	node.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).tween_property(node, "scale", Vector2.ONE, duration)

## Polyline with rounded corners, sampled so cargo keeps a continuous velocity through bends.
static func rounded_path(points: PackedVector2Array, radius: float = 16.0) -> Curve2D:
	var curve: Curve2D = Curve2D.new()
	curve.bake_interval = 4.0
	if points.size() < 3:
		for point: Vector2 in points: curve.add_point(point)
		return curve
	curve.add_point(points[0])
	for index: int in range(1, points.size() - 1):
		var corner: Vector2 = points[index]
		var before: Vector2 = corner.move_toward(points[index - 1], minf(radius, corner.distance_to(points[index - 1]) / 2.0))
		var after: Vector2 = corner.move_toward(points[index + 1], minf(radius, corner.distance_to(points[index + 1]) / 2.0))
		curve.add_point(before, Vector2.ZERO, (corner - before) * 0.55)
		curve.add_point(after, (corner - after) * 0.55, Vector2.ZERO)
	curve.add_point(points[-1])
	return curve

