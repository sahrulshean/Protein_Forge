@tool
extends Control
## Editor-only picture of the main menu, so scenes/main.tscn is not empty in the 2D view.
## The real, interactive UI is built by main.gd at runtime; this node deletes itself there.
## shortcut: coordinates mirror main.gd show_menu(); update both if the menu layout changes.

func _ready() -> void:
	if not Engine.is_editor_hint():
		queue_free()
		return
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Fonts stay on this node (not ForgeUI's static vars) so the editor never holds them globally.
	var font: Font = load("res://assets/fonts/RobotoCondensed-SemiBold.ttf")
	var preview_theme: Theme = Theme.new()
	preview_theme.default_font = font
	preview_theme.default_font_size = 20
	theme = preview_theme
	image("res://assets/art/cell_factory.png", Rect2(0, 0, 1280, 720), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	var shade: ColorRect = ColorRect.new()
	add(shade, Rect2(0, 0, 1280, 720))
	shade.color = Color(0.07, 0.12, 0.23, 0.10)
	image("res://assets/art/protein_forge_logo.png", Rect2(382, 4, 516, 288), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	var intro: Panel = Panel.new()
	add(intro, Rect2(371, 284, 538, 60))
	intro.add_theme_stylebox_override("panel", ForgeUI.box(Color("e2dcff"), ForgeUI.INK, 24, 2, 3))
	text(intro, "ProteinFrorge · Game Edukasi Puzzle 2D\nSintesis dan Transport Protein pada Sel", Rect2(10, 2, 518, 56), 20, Color("232b54"))
	button("Mulai", Rect2(430, 356, 420, 62), "green", 27)
	var labels: Array[String] = ["Pilih Level", "Petunjuk Bermain", "Protein Archive", "Rangkuman Belajar", "Pengaturan", "Keluar"]
	for index: int in range(labels.size()):
		button(labels[index], Rect2(412 + (index % 2) * 236, 432 + (index / 2) * 54, 220, 46), "cream" if index == 5 else "blue", 21)
	var note: Panel = Panel.new()
	add(note, Rect2(20, 18, 300, 40))
	note.add_theme_stylebox_override("panel", ForgeUI.box(Color(0.12, 0.17, 0.27, 0.85), ForgeUI.GOLD, 10, 2))
	text(note, "Pratinjau editor · tekan F5 untuk bermain", Rect2(0, 0, 300, 40), 16, ForgeUI.GOLD)
	text(self, "7 LEVEL  ·  PUZZLE BIOLOGI  ·  OFFLINE", Rect2(370, 661, 540, 28), 17, Color.WHITE)

func add(node: Control, rect: Rect2, parent: Node = self) -> void:
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE

func image(path: String, rect: Rect2, stretch: TextureRect.StretchMode) -> void:
	var node: TextureRect = TextureRect.new()
	add(node, rect)
	node.texture = load(path)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = stretch

func text(parent: Node, value: String, rect: Rect2, font_size: int, color: Color) -> void:
	var node: Label = Label.new()
	add(node, rect, parent)
	node.text = value
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", color)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func button(value: String, rect: Rect2, kind: String, font_size: int) -> void:
	var node: Button = Button.new()
	add(node, rect)
	node.text = value
	node.focus_mode = Control.FOCUS_NONE
	node.add_theme_font_size_override("font_size", font_size)
	ForgeUI.skin_button(node, kind)
