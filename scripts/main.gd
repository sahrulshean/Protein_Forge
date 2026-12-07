extends Control
## Functional seven-level Godot game, restyled to the supplied visual blueprint.

var content: Control
var background: TextureRect
var backdrop_shade: ColorRect
var modal: Control
var screen: String = ""
var model: ForgePuzzle
var selected_token: String = ""
var cards: Array[ForgeCard] = []
var bank_cards: Array[ForgeCard] = []
var diagnosis_buttons: Dictionary = {}
var metrics: Label
var status_label: Label
var run_button: Button
var route: ForgeRoute
## Dynamic layer above the cards: only the moving cargo redraws during a simulation.
var cargo: ForgeRoute
var belt_y: float = 0.0
var guide_text: Label
var busy: bool = false
var effect_player: AudioStreamPlayer
var archive_index: int = 0
var slot_rects: Array[Rect2] = []
var saved_focus: Control
var locked_focus: Dictionary = {}
var selected_slot: int = -1
var tutorial_choice: String = ""
var assessment_kind: String = "pre"
var assessment_answers: Array[int] = []


func _ready() -> void:
	ForgeUI.initialize_assets()
	var app_theme: Theme = Theme.new()
	app_theme.default_font = ForgeUI.FONT
	app_theme.default_font_size = 22
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		app_theme.set_color(color_name, "CheckButton", ForgeUI.INK)
	app_theme.set_stylebox("focus", "CheckButton", ForgeUI.box(Color(0, 0, 0, 0), ForgeUI.BLUE, 10, 2))
	# The default editor-style switch and slider are near-white and vanish on cream panels.
	for state: String in ["checked", "checked_mirrored", "checked_disabled", "checked_disabled_mirrored"]:
		app_theme.set_icon(state, "CheckButton", load("res://assets/ui/toggle_on.svg"))
	for state: String in ["unchecked", "unchecked_mirrored", "unchecked_disabled", "unchecked_disabled_mirrored"]:
		app_theme.set_icon(state, "CheckButton", load("res://assets/ui/toggle_off.svg"))
	var track: StyleBoxFlat = ForgeUI.box(Color("d9cdb8"), Color("8a7a63"), 6, 1)
	track.content_margin_top = 5
	track.content_margin_bottom = 5
	var filled: StyleBoxFlat = ForgeUI.box(ForgeUI.BLUE, Color("0b2f61"), 6, 1)
	filled.content_margin_top = 5
	filled.content_margin_bottom = 5
	app_theme.set_stylebox("slider", "HSlider", track)
	app_theme.set_stylebox("grabber_area", "HSlider", filled)
	app_theme.set_stylebox("grabber_area_highlight", "HSlider", filled)
	app_theme.set_stylebox("focus", "HSlider", ForgeUI.box(Color(0, 0, 0, 0), ForgeUI.BLUE, 10, 2))
	for state: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		app_theme.set_icon(state, "HSlider", load("res://assets/ui/slider_grabber.svg"))
	theme = app_theme
	# Official title; config/name stays unchanged so existing user:// saves keep loading.
	if DisplayServer.get_name() != "headless": get_window().title = "ProteinFrorge"
	background = TextureRect.new()
	ForgeUI.place(background, self, Rect2(0, 0, 1280, 720))
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop_shade = ColorRect.new()
	ForgeUI.place(backdrop_shade, self, Rect2(0, 0, 1280, 720))
	backdrop_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effect_player = AudioStreamPlayer.new()
	add_child(effect_player)
	show_menu()

func switch_screen(next: String) -> void:
	close_modal()
	if is_instance_valid(content):
		remove_child(content)
		content.queue_free()
	screen = next
	busy = false
	cards.clear()
	bank_cards.clear()
	diagnosis_buttons.clear()
	selected_token = ""
	selected_slot = -1
	content = Control.new()
	ForgeUI.place(content, self, Rect2(0, 0, 1280, 720))
	content.name = "Screen_" + next
	background.texture = load("res://assets/art/cell_factory.png" if next == "menu" else "res://assets/art/factory_stage.png")
	backdrop_shade.color = Color(0.07, 0.12, 0.23, 0.22 if next == "game" else (0.10 if next == "menu" else 0.30))
	ForgeUI.reveal(content, 0.0, 0.0, ForgeUI.T_SCREEN)

func sound(kind: String) -> void:
	if ProgressStore.settings.muted or float(ProgressStore.settings.volume) <= 0.0:
		return
	effect_player.volume_db = linear_to_db(float(ProgressStore.settings.volume)) - 6.0
	effect_player.stream = load("res://assets/audio/" + kind + ".wav")
	effect_player.play()

func make_button(parent: Node, text: String, rect: Rect2, action: Callable, color: Color = ForgeUI.BLUE, key: String = "") -> Button:
	var button: Button = ForgeUI.button(parent, text, rect, color)
	if key != "": button.name = key
	button.pressed.connect(func() -> void:
		sound("click")
		action.call()
	)
	return button

func header(title: String, subtitle: String, back_action: Callable = show_menu) -> void:
	var bar: Panel = ForgeUI.panel(content, Rect2(18, 14, 1244, 61), Color("293d53"), 12)
	make_button(bar, "←", Rect2(10, 8, 48, 45), back_action, ForgeUI.CREAM, "Back")
	ForgeUI.label(bar, title, Rect2(75, 2, 935, 35), 28, Color.WHITE, true)
	ForgeUI.label(bar, subtitle, Rect2(76, 36, 937, 19), 15, Color("d7e1eb"))
	if screen == "game" and model != null:
		ForgeUI.stars(bar, ProgressStore.stars[int(model.spec.id) - 1], Rect2(1070, 7, 154, 44))
	else:
		ForgeUI.label(bar, "PROTEINFRORGE", Rect2(1005, 10, 220, 36), 23, ForgeUI.GOLD, true, HORIZONTAL_ALIGNMENT_RIGHT)

func show_menu() -> void:
	if busy: return
	switch_screen("menu")
	# The reference puts the illustrated wordmark above a centered blue menu.
	ForgeUI.reveal(ForgeUI.image(content, "res://assets/art/protein_forge_logo.png", Rect2(382, 4, 516, 288)), 0.0, -12.0, 0.35)
	var intro: Panel = ForgeUI.panel(content, Rect2(371, 284, 538, 60), Color("e2dcff"), 24)
	ForgeUI.label(intro, "ProteinFrorge · Game Edukasi Puzzle 2D\nSintesis dan Transport Protein pada Sel", Rect2(10, 2, 518, 56), 20, Color("232b54"), true, HORIZONTAL_ALIGNMENT_CENTER)
	var primary_text: String = "Pabrik Pulih — Rangkuman" if ProgressStore.next_level() == 0 else ("Mulai" if ProgressStore.total_stars() == 0 else "Lanjutkan Level %d" % ProgressStore.next_level())
	# One clear primary action, then a 2×3 grid of supporting actions.
	var play: Button = make_button(content, primary_text, Rect2(430, 356, 420, 62), continue_game, ForgeUI.GREEN, "Play")
	play.add_theme_font_size_override("font_size", 27)
	play.grab_focus()
	ForgeUI.reveal(play, 0.06, 10.0)
	var texts: Array[String] = ["Pilih Level", "Petunjuk Bermain", "Protein Archive", "Rangkuman Belajar", "Pengaturan", "Keluar"]
	var actions: Array[Callable] = [show_map, show_help, show_archive, show_report, show_settings, request_quit]
	var keys: Array[String] = ["LevelSelect", "Help", "Archive", "LearningReport", "Settings", "Quit"]
	for index: int in range(texts.size()):
		var button: Button = make_button(content, texts[index], Rect2(412 + (index % 2) * 236, 432 + (index / 2) * 54, 220, 46), actions[index], ForgeUI.CREAM if index == 5 else ForgeUI.BLUE, keys[index])
		button.add_theme_font_size_override("font_size", 21)
		ForgeUI.reveal(button, 0.10 + index * 0.03, 10.0)
	var completed: int = 0
	for value: int in ProgressStore.stars:
		if value > 0: completed += 1
	var badge: Panel = ForgeUI.panel(content, Rect2(1010, 18, 248, 62), ForgeUI.NAVY, 14)
	badge.name = "ProgressBadge"
	ForgeUI.stars(badge, mini(3, ProgressStore.total_stars() / 7), Rect2(10, 10, 78, 26))
	ForgeUI.label(badge, "%d / 21 bintang" % ProgressStore.total_stars(), Rect2(94, 4, 146, 32), 21, ForgeUI.GOLD, true)
	ForgeUI.label(badge, "%d dari 7 level selesai" % completed, Rect2(12, 36, 228, 22), 15, Color("d7e1eb"))
	ForgeUI.label(content, "7 LEVEL  ·  PUZZLE BIOLOGI  ·  OFFLINE", Rect2(370, 661, 540, 28), 17, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
	ForgeUI.label(content, "Sahrul Amin · 24076067", Rect2(930, 685, 321, 24), 15, Color.WHITE, false, HORIZONTAL_ALIGNMENT_RIGHT)

func show_map() -> void:
	if busy: return
	switch_screen("map")
	header("Pilih Level", "Ikuti perjalanan protein. Selesaikan satu area untuk membuka tantangan berikutnya.")
	var path: ForgeRoute = ForgeRoute.new()
	path.map_path = true
	ForgeUI.place(path, content, Rect2(0, 0, 1280, 720))
	var centers: Array[Vector2] = [Vector2(208, 225), Vector2(490, 225), Vector2(772, 225), Vector2(1054, 225), Vector2(306, 481), Vector2(640, 481), Vector2(974, 481)]
	for index: int in range(3):
		path.connections.append([centers[index] + Vector2(64, 0), centers[index + 1] - Vector2(64, 0)])
	# Continuous bend connects the top row to Level 5 without crossing any node.
	path.connections.append([Vector2(1114, 238), Vector2(1170, 349), false])
	path.connections.append([Vector2(1170, 349), Vector2(230, 349), false])
	path.connections.append([Vector2(230, 349), Vector2(280, 419)])
	for index: int in range(4, 6):
		path.connections.append([centers[index] + Vector2(64, 0), centers[index + 1] - Vector2(64, 0)])
	for index: int in range(7):
		var level_number: int = index + 1
		var spec: Dictionary = ForgeData.level(level_number)
		var point: Vector2 = centers[index]
		var open: bool = ProgressStore.unlocked(level_number)
		var done: bool = ProgressStore.stars[index] > 0
		var kind: String = "green" if done else "blue"
		var choose: Button = make_button(content, str(level_number), Rect2(point - Vector2(62, 62), Vector2(124, 132)), func() -> void: start_level(level_number), ForgeUI.BLUE, "Level_%d" % level_number)
		for state: String in ["normal", "hover", "pressed", "disabled"]:
			var style: StyleBoxTexture = ForgeUI.texture_style("res://assets/ui/node_" + ("disabled" if state == "disabled" else kind) + ".svg", 0)
			style.content_margin_bottom = 12
			choose.add_theme_stylebox_override(state, style)
		choose.add_theme_font_size_override("font_size", 46)
		choose.disabled = not open
		choose.tooltip_text = spec.title if open else "Selesaikan Level %d dahulu" % index
		ForgeUI.stars(content, ProgressStore.stars[index], Rect2(point.x - 75, point.y + 43, 150, 45))
		# State is told by text as well as colour: done, next, or locked.
		var state: String = "✓ SELESAI" if done else ("▶ MAIN BERIKUTNYA" if open else "TERKUNCI")
		var pill: Panel = ForgeUI.panel(content, Rect2(point.x - 78, point.y - 94, 156, 26), ForgeUI.SUCCESS_TEXT if done else (ForgeUI.GOLD if open else Color("4a5870")), 13)
		pill.name = "LevelState_%d" % level_number
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ForgeUI.label(pill, state, Rect2(0, 0, 156, 25), 15, ForgeUI.INK if open and not done else Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
		if open and not done and ForgeUI.motion_enabled():
			pill.pivot_offset = pill.size / 2.0
			var pulse: Tween = pill.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			pulse.tween_property(pill, "scale", Vector2(1.06, 1.06), 0.7)
			pulse.tween_property(pill, "scale", Vector2.ONE, 0.7)
		ForgeUI.reveal(choose, 0.03 * index, 8.0)
		var tag: Panel = ForgeUI.panel(content, Rect2(point.x - 118, point.y + 94, 236, 32), Color("fff7e5") if open else Color("657589"), 10)
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ForgeUI.label(tag, spec.title, Rect2(4, 1, 228, 29), 19, ForgeUI.INK if open else Color("ecf0f3"), true, HORIZONTAL_ALIGNMENT_CENTER)
	var guide: Panel = ForgeUI.panel(content, Rect2(132, 638, 930, 56), Color("fff7e5"), 13)
	var line: String = "Tiga bintang: tanpa kesalahan dan petunjuk. Level yang terbuka bisa diulang."
	if ProgressStore.stars[6] > 0: line = "Pabrik berhasil dipulihkan! Lengkapi koleksimu hingga 21 bintang."
	ForgeUI.label(guide, line, Rect2(17, 8, 896, 39), 21)
	make_button(content, "‹", Rect2(26, 638, 65, 56), show_menu, ForgeUI.BLUE, "MapBack")
	make_button(content, "Protein Archive", Rect2(1081, 640, 173, 52), show_archive, ForgeUI.BLUE, "MapArchive").add_theme_font_size_override("font_size", 20)

func start_level(number: int) -> void:
	if busy or not ProgressStore.unlocked(number): return
	model = ForgePuzzle.new(number)
	switch_screen("game")
	var phase: Array[String] = ["Aktivasi produksi", "Pemulihan produksi", "Pemulihan produksi", "Pemulihan transport", "Pemulihan distribusi", "Audit distribusi", "Pemulihan sistem"]
	header("Level %d : %s" % [number, model.spec.title], model.spec.tag + " · " + phase[number - 1], show_map)
	var case_panel: Panel = ForgeUI.panel(content, Rect2(18, 88, 270, 496), ForgeUI.CREAM, 12)
	var case_bar: Panel = ForgeUI.panel(case_panel, Rect2(12, 12, 246, 31), Color("ffe3b3"), 8)
	ForgeUI.label(case_bar, "Kasus", Rect2(9, 0, 226, 28), 24, ForgeUI.INK, true)
	var case_text: String = model.spec.case
	ForgeUI.label(case_panel, case_text, Rect2(18, 50, 234, 153), 20)
	var clue_bar: Panel = ForgeUI.panel(case_panel, Rect2(12, 214, 246, 30), Color("ffe3b3"), 8)
	ForgeUI.label(clue_bar, "Bukti Kasus", Rect2(9, 0, 226, 28), 23, ForgeUI.INK, true)
	var clues: Array[String] = [
		"• mRNA sudah berada di sitosol.\n• Protein belum dirangkai.\n• Tentukan tempat translasi.",
		"• Rantai masih tumbuh.\n• Sinyal RE terdeteksi.\n• SRP: partikel pengenal sinyal.",
		"• Translasi aktif.\n• Pelipatan awal tertunda.\n• Modifikasi lanjut lebih dulu.",
		"• RE kasar: proses normal.\n• Golgi: menunggu muatan.\n• Aktivitas transit terhenti.",
		"A: protein larut untuk luar sel.\nB: protein tertanam di membran.\nC: enzim pengurai bahan sel.",
		"• Translasi dan ATP normal.\n• Kargo mencapai Golgi.\n• Kargo terdeteksi di lisosom.",
		"• Pelipatan awal tertunda.\n• Transit terhenti.\n• Kargo menuju jalur internal.\n• ATP tersedia."
	]
	ForgeUI.label(case_panel, clues[number - 1], Rect2(18, 249, 234, 119), 19)
	ForgeUI.label(case_panel, "Misi", Rect2(18, 368, 234, 27), 23, ForgeUI.INK, true)
	ForgeUI.label(case_panel, model.spec.goal, Rect2(18, 397, 234, 84), 21, Color("3c4963"), true)
	var guide: TextureRect = ForgeUI.picture(content, 8, Rect2(16, 585, 133, 132))
	guide.name = "FloorGuide"
	if ForgeUI.motion_enabled():
		# Gentle breathing: a 1.5% vertical scale from the feet keeps face and hair undistorted.
		guide.pivot_offset = Vector2(66, 132)
		var breathe: Tween = guide.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		breathe.tween_property(guide, "scale", Vector2(1.0, 1.015), 1.6)
		breathe.tween_property(guide, "scale", Vector2.ONE, 1.6)
	var talk: Panel = ForgeUI.panel(content, Rect2(151, 601, 137, 89), ForgeUI.CREAM, 12)
	talk.name = "FloorGuideSpeech"
	guide_text = ForgeUI.label(talk, "Baca kasus,\nsusun jalur,\nlalu uji!", Rect2(10, 5, 117, 76), 20, ForgeUI.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	# The puzzle is placed on the factory floor, with real native drop targets.
	var board: Control = Control.new()
	ForgeUI.place(board, content, Rect2(304, 88, 958, 412))
	board.name = "FactoryFloor"
	var title_panel: Panel = ForgeUI.panel(board, Rect2(9, 0, 940, 43), Color("fff1d7"), 12)
	ForgeUI.label(title_panel, model.spec.board_title, Rect2(14, 2, 912, 36), 25, ForgeUI.INK, true)
	var metrics_pill: Panel = ForgeUI.panel(board, Rect2(14, 48, 520, 28), Color(0.12, 0.17, 0.27, 0.72), 14)
	metrics_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	metrics = ForgeUI.label(board, "", Rect2(26, 49, 500, 26), 18, Color("fff9eb"), true)
	metrics.add_theme_color_override("font_outline_color", Color("37405c"))
	metrics.add_theme_constant_override("outline_size", 4)
	var note: Panel = ForgeUI.panel(board, Rect2(10, 357, 939, 46), Color("fff5e2"), 10)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ForgeUI.label(note, model.spec.instruction + "\n" + model.spec.board_note, Rect2(13, 1, 913, 44), 16, Color("475370"))
	create_diagnoses(board)
	create_route(board)
	var tray: Control = Control.new()
	ForgeUI.place(tray, content, Rect2(304, 512, 958, 190))
	var bank_panel: Panel = ForgeUI.panel(tray, Rect2(0, 0, 758, 190), ForgeUI.CREAM, 12)
	ForgeUI.label(bank_panel, "Kargo Protein Tersedia" if model.spec.mode == "sorting" else "Komponen Tersedia", Rect2(17, 6, 725, 29), 23, ForgeUI.INK, true)
	status_label = ForgeUI.label(bank_panel, "Seret kartu atau klik kartu lalu slot.", Rect2(17, 157, 724, 24), 16, Color("4f5e78"))
	var displayed_bank: Array = model.spec.bank.duplicate()
	if number == 4: displayed_bank = ["vesicle", "lysosome", "mitochondria", "ribosome"]
	var bank_size: int = displayed_bank.size()
	var card_width: float = minf(168.0, (724.0 - (bank_size - 1) * 10.0) / bank_size)
	for index: int in range(bank_size):
		var card: ForgeCard = ForgeCard.new()
		ForgeUI.place(card, bank_panel, Rect2(17 + index * (card_width + 10), 40, card_width, 110))
		card.name = "Bank_" + str(displayed_bank[index])
		card.setup(displayed_bank[index], -1, true)
		card.chosen.connect(select_token)
		bank_cards.append(card)
	var hint_button: Button = make_button(tray, "Petunjuk", Rect2(776, 1, 180, 48), request_hint, ForgeUI.CREAM, "Hint")
	hint_button.icon = load("res://assets/ui/icon_hint.svg")
	var reset_button: Button = make_button(tray, "Atur Ulang", Rect2(776, 61, 180, 48), reset_board, ForgeUI.CREAM, "ResetBoard")
	reset_button.icon = load("res://assets/ui/icon_reset.svg")
	run_button = make_button(tray, "Jalankan\nSimulasi", Rect2(776, 121, 180, 68), run_simulation, ForgeUI.BLUE, "Run")
	run_button.add_theme_font_size_override("font_size", 22)
	run_button.icon = load("res://assets/ui/icon_play.svg")
	refresh_board()

func create_diagnoses(board: Control) -> void:
	if model.spec.diagnoses.is_empty(): return
	ForgeUI.tag(board, "Diagnosis:", Rect2(12, 84, 106, 36), 19)
	var x: float = 125.0
	for item: Array in model.spec.diagnoses:
		var id: String = item[0]
		var width: float = 221.0 if model.spec.mode != "crisis" else 191.0
		var button: Button = make_button(board, item[1], Rect2(x, 82, width, 40), func() -> void:
			if busy or model.completed: return
			model.choose_diagnosis(id)
			board_changed(), ForgeUI.CREAM, "Diagnosis_" + id)
		button.add_theme_font_size_override("font_size", 19)
		diagnosis_buttons[id] = button
		x += width + 10

func create_route(board: Control) -> void:
	route = ForgeRoute.new()
	ForgeUI.place(route, board, Rect2(0, 0, 958, 412))
	slot_rects.clear()
	var count: int = model.placements.size()
	var y: float = 140.0 if not model.spec.diagnoses.is_empty() else 114.0
	var card_height: float = 203.0
	if count == 1:
		slot_rects.append(Rect2(374, 115, 190, 215))
		route.translation = true
		ForgeUI.tag(board, "mRNA", Rect2(107, 140, 100, 36), 24, Color("7d2948"))
		ForgeUI.tag(board, "Cetakan informasi", Rect2(72, 250, 176, 32), 18)
		ForgeUI.tag(board, "Protein", Rect2(744, 140, 110, 36), 24, Color("61377d"))
		route.connections = [[Vector2(278, 222), Vector2(358, 222)], [Vector2(580, 222), Vector2(686, 222)]]
	elif model.spec.mode == "sorting":
		ForgeUI.picture(board, 2, Rect2(28, 157, 155, 151))
		ForgeUI.tag(board, "Badan Golgi", Rect2(34, 120, 138, 32), 20)
		route.connections = [[Vector2(181, 211), Vector2(208, 211), false], [Vector2(208, 211), Vector2(208, 120), false], [Vector2(208, 120), Vector2(788, 120), false]]
		for index: int in range(3):
			slot_rects.append(Rect2(249 + index * 226, 146, 174, 153))
			route.connections.append([Vector2(336 + index * 226, 120), Vector2(336 + index * 226, 143)])
		var notes: Array[String] = ["Vesikel → membran\n→ eksositosis", "Vesikel → membran\n→ integrasi protein", "Vesikel → endosom\n→ lisosom"]
		for index: int in range(3):
			ForgeUI.tag(board, notes[index], Rect2(241 + index * 226, 302, 190, 50), 16)
	else:
		var width: float = 220.0 if count == 3 else (145.0 if count == 5 else 122.0)
		var gap: float = 74.0 if count == 3 else 29.0
		var total: float = count * width + (count - 1) * gap
		var first_x: float = (958.0 - total) / 2.0
		for index: int in range(count):
			slot_rects.append(Rect2(first_x + index * (width + gap), y, width, card_height))
			if index > 0:
				var previous: Rect2 = slot_rects[index - 1]
				route.connections.append([Vector2(previous.end.x + 4, y + 150), Vector2(slot_rects[index].position.x - 4, y + 150)])
		route.belts.append([Vector2(slot_rects[0].get_center().x - 36, y + 150), Vector2(slot_rects[-1].get_center().x + 36, y + 150)])
		belt_y = y + 150
	for index: int in range(count):
		var card: ForgeCard = ForgeCard.new()
		ForgeUI.place(card, board, slot_rects[index])
		card.name = "Slot_%d" % index
		card.setup(model.placements[index], index, model.spec.editable.has(index), model.spec.slot_names[index])
		card.slot_clicked.connect(click_slot)
		card.clear_requested.connect(clear_slot)
		card.dropped.connect(drop_card)
		cards.append(card)
	cargo = ForgeRoute.new()
	ForgeUI.place(cargo, board, Rect2(0, 0, 958, 412))
	cargo.name = "CargoLayer"

func select_token(id: String) -> void:
	if busy or model.completed or is_instance_valid(modal):
		return
	selected_slot = -1
	selected_token = "" if selected_token == id else id
	sound("click")
	refresh_board()

func click_slot(index: int) -> void:
	if busy or model.completed:
		return
	if selected_slot >= 0:
		if selected_slot != index:
			model.move(selected_slot, index)
		selected_slot = -1
		board_changed()
		return
	if selected_token == "":
		if model.spec.editable.has(index) and model.placements[index] != "":
			selected_slot = index
			refresh_board()
		else:
			status_label.text = "Pilih kartu komponen dahulu, atau seret kartu ke slot ini."
		cards[index].grab_focus()
		return
	if model.place(index, selected_token):
		sound("click")
		selected_token = ""
		board_changed()

func clear_slot(index: int) -> void:
	if not busy and model.place(index, ""):
		selected_slot = -1
		board_changed()

func drop_card(index: int, id: String, from_index: int) -> void:
	if busy or model.completed:
		return
	var changed: bool = model.move(from_index, index) if from_index >= 0 else model.place(index, id)
	if changed:
		selected_slot = -1
		selected_token = ""
		sound("click")
		board_changed()

## The last run's stop marker no longer describes an edited board.
func board_changed() -> void:
	cargo.show_cargo = false
	refresh_board()

func refresh_board() -> void:
	for index: int in range(cards.size()):
		cards[index].token_id = model.placements[index]
		cards[index].blocked = busy or model.completed
		cards[index].highlighted = selected_slot == index
		cards[index].bad = false
		cards[index].refresh()
	for card: ForgeCard in bank_cards:
		card.selected = card.token_id == selected_token
		card.blocked = busy or model.completed
		card.refresh()
	for id: String in diagnosis_buttons:
		var button: Button = diagnosis_buttons[id]
		ForgeUI.skin_button(button, "green" if model.diagnoses.has(id) else "cream")
		button.disabled = busy or model.completed
		for item: Array in model.spec.diagnoses:
			if item[0] == id:
				button.text = ("✓ " if model.diagnoses.has(id) else "") + str(item[1])
	metrics.text = "Percobaan: %d   •   Petunjuk: %d/3   •   Terbaik: %s" % [model.attempts, model.hints_used, ForgeUI.stars_text(ProgressStore.stars[int(model.spec.id) - 1])]
	status_label.text = "Terpilih: %s. Klik slot tujuan." % ForgeData.token(selected_token).name if selected_token != "" else "Seret kartu atau klik kartu lalu slot. Klik kanan slot untuk mengosongkan."
	if selected_slot >= 0: status_label.text = "Slot terpilih: klik slot lain untuk menukar, atau klik lagi untuk batal."
	run_button.disabled = busy or model.completed

func request_hint() -> void:
	if busy or model.completed:
		return
	var message: String = model.hint()
	refresh_board()
	show_modal("Petunjuk %d / 3" % model.hints_used, message, "Petunjuk mengurangi skor sebanyak 5 poin per tahap baru.", [{"text": "Kembali ke jalur", "action": close_modal}])

func reset_board() -> void:
	if busy or model.completed:
		return
	model.reset_board()
	route.chain_reveal = 1.0
	cargo.show_cargo = false
	selected_slot = -1
	selected_token = ""
	refresh_board()
	status_label.text = "Jalur dikembalikan. Percobaan dan petunjuk tetap tercatat."

func run_simulation() -> void:
	if busy or model.completed or is_instance_valid(modal):
		return
	var answer: Dictionary = model.submit()
	if answer.kind == "incomplete":
		refresh_board()
		if int(answer.slot) >= 0:
			cards[int(answer.slot)].highlighted = true
			cards[int(answer.slot)].refresh()
		show_modal(answer.title, answer.message, "Belum dihitung sebagai percobaan atau kesalahan.", [{"text": "Lengkapi", "action": close_modal}])
		return
	busy = true
	refresh_board()
	status_label.text = "Simulasi berjalan… memeriksa tahap dan pengiriman kargo."
	var stop_index: int = cards.size() - 1 if answer.ok or int(answer.slot) < 0 else int(answer.slot)
	# A wrong diagnosis never plays the cargo run; the board is not the problem yet.
	if answer.kind != "diagnosis":
		if ForgeUI.motion_enabled():
			await play_cargo(stop_index, answer.ok)
			if screen != "game" or not is_instance_valid(cargo):
				busy = false
				return
		elif not answer.ok:
			# Reduced motion: a static marker shows where the flow stopped.
			cargo.trail.clear()
			cargo.cargo_position = stage_point(stop_index)
			cargo.show_cargo = true
	busy = false
	if answer.ok:
		ProgressStore.session_records[str(model.spec.id)] = {"attempts": model.attempts, "hints": model.hints_used}
		var saved: bool = ProgressStore.record(int(model.spec.id), int(answer.stars), int(answer.score))
		sound("success")
		refresh_board()
		show_completion(answer, saved)
	else:
		sound("error")
		refresh_board()
		if int(answer.slot) >= 0:
			cards[int(answer.slot)].bad = true
			cards[int(answer.slot)].refresh()
		show_error_feedback(answer)

## Centre of a stage on the conveyor (or the slot itself on Level 1 and sorting).
func stage_point(index: int) -> Vector2:
	if route.translation or model.spec.mode == "sorting":
		return slot_rects[index].get_center()
	return Vector2(slot_rects[index].get_center().x, belt_y)

## Path for one sorting cargo, built from the same branch geometry that is drawn.
func branch_points(index: int) -> PackedVector2Array:
	var trunk: Array = route.connections
	var drop: Array = trunk[3 + index]
	return PackedVector2Array([trunk[0][0] - Vector2(40, 0), trunk[0][1], trunk[1][1], Vector2(drop[0].x, trunk[1][1].y), drop[1], slot_rects[index].get_center()])

func play_cargo(stop_index: int, ok: bool) -> void:
	var sorting: bool = model.spec.mode == "sorting"
	cargo.trail.clear()
	cargo.cargo_color = Color("ffd571")
	cargo.cargo_wrapped = false
	cargo.show_cargo = true
	if route.translation:
		# Level 1: the ribosome reads along the mRNA before any chain exists.
		route.chain_reveal = 0.0
		cargo.cargo_position = route.connections[0][0] - Vector2(210, 0)
	for index: int in range(stop_index + 1):
		var token: String = model.placements[index]
		if sorting:
			# Each cargo leaves Golgi on its own branch; none hops between destinations.
			cargo.trail.clear()
			cargo.cargo_color = Color(ForgeData.token(token).color)
			cargo.cargo_wrapped = true
			var path: PackedVector2Array = branch_points(index)
			cargo.cargo_position = path[0]
			cargo.show_cargo = true
			await grow_cargo()
			await cargo.travel(ForgeUI.rounded_path(path), ForgeUI.CARGO_SPEED * 1.6)
		elif route.translation:
			await cargo.travel(ForgeUI.rounded_path(PackedVector2Array([cargo.cargo_position, stage_point(0)])), ForgeUI.CARGO_SPEED * 0.8)
		elif index == 0:
			cargo.cargo_position = stage_point(0)
			await grow_cargo()
		else:
			await cargo.travel(ForgeUI.rounded_path(PackedVector2Array([stage_point(index - 1), stage_point(index)])))
		if not is_instance_valid(cargo): return
		# Vesicle stage wraps the cargo; the next compartment fuses with it (schematic docking).
		if not sorting: cargo.cargo_wrapped = token == "vesicle"
		cards[index].highlighted = true
		cards[index].refresh()
		await get_tree().create_timer(0.18).timeout
		if not is_instance_valid(cargo): return
		cards[index].highlighted = false
		cards[index].refresh()
		if sorting and (ok or index < stop_index): cargo.show_cargo = false
	if ok and route.translation:
		await cargo.travel(ForgeUI.rounded_path(PackedVector2Array([stage_point(0), route.connections[1][1] + Vector2(20, 0)])), ForgeUI.CARGO_SPEED * 0.8)
		if not is_instance_valid(cargo): return
		cargo.show_cargo = false
		var chain: Tween = route.create_tween()
		chain.tween_property(route, "chain_reveal", 1.0, ForgeUI.T_SUCCESS)
		await chain.finished
	# Success: cargo is delivered; error: it stays where the flow stopped.
	if is_instance_valid(cargo): cargo.show_cargo = not ok

func grow_cargo() -> void:
	cargo.cargo_scale = 0.2
	var tween: Tween = cargo.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(cargo, "cargo_scale", 1.0, 0.18)
	await tween.finished

func guide_say(text: String) -> void:
	if is_instance_valid(guide_text):
		guide_text.text = text
		ForgeUI.pop(guide_text.get_parent(), 0.9, ForgeUI.T_SELECT)

func animate_modal(panel: Control) -> void:
	ForgeUI.reveal(modal, 0.0, 0.0, ForgeUI.T_MODAL * 0.8)
	ForgeUI.pop(panel, 0.94, ForgeUI.T_MODAL)

func show_completion(answer: Dictionary, saved: bool) -> void:
	guide_say("Jalur pulih!\nKerja\nbagus!")
	begin_modal(0.58)
	var panel: Panel = ForgeUI.panel(modal, Rect2(374, 55, 532, 614), Color("fff7e2"), 23)
	panel.add_theme_stylebox_override("panel", ForgeUI.box(Color("fff7e2"), Color("9b6b3e"), 23, 5, 12))
	var inner: Panel = ForgeUI.panel(panel, Rect2(10, 10, 512, 594), Color(0, 0, 0, 0), 17)
	inner.add_theme_stylebox_override("panel", ForgeUI.box(Color(0, 0, 0, 0), Color("e5ba6d"), 17, 2))
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var star_row: ForgeStars = ForgeUI.stars(panel, int(answer.stars), Rect2(112, 22, 308, 91))
	var title: Label = ForgeUI.label(panel, "Level Selesai!" if int(model.spec.id) < 7 else "Pabrik Pulih!", Rect2(17, 114, 498, 63), 49, Color("ffbd45"), true, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_font_override("font", ForgeUI.DISPLAY)
	title.add_theme_color_override("font_outline_color", Color("764322"))
	title.add_theme_constant_override("outline_size", 5)
	var notes: Panel = ForgeUI.panel(panel, Rect2(30, 185, 472, 244), Color("fffffb"), 10)
	ForgeUI.label(notes, "✓  Jalur protein berhasil dipulihkan.\n✓  Percobaan: %d kali\n✓  Petunjuk digunakan: %d" % [model.attempts, model.hints_used], Rect2(16, 10, 440, 90), 22, Color("365f44"))
	ForgeUI.label(notes, "Konsep yang dipraktikkan:", Rect2(16, 105, 440, 27), 22, ForgeUI.INK, true)
	ForgeUI.label(notes, answer.message, Rect2(16, 136, 440, 103), 20)
	ForgeUI.label(panel, "SKOR PERFORMA %d / 100" % answer.score, Rect2(32, 432, 468, 26), 22, Color("865728"), true, HORIZONTAL_ALIGNMENT_CENTER)
	ForgeUI.label(panel, "Bintang bukan ukuran tunggal penguasaan materi.", Rect2(22, 458, 488, 21), 15, ForgeUI.INK, false, HORIZONTAL_ALIGNMENT_CENTER)
	var next: int = int(model.spec.id) + 1
	var go_next: Callable = (func() -> void: start_level(next)) if next <= 7 else show_report
	var text: String = "Lanjut ke Level Berikutnya" if next <= 7 else "Rangkuman Belajar"
	make_button(panel, text, Rect2(43, 480, 446, 49), go_next, ForgeUI.GREEN, "ModalAction_1").grab_focus()
	make_button(panel, "Kembali ke Peta", Rect2(43, 540, 446, 49), show_map, ForgeUI.BLUE, "ModalAction_0")
	animate_modal(panel)
	ForgeUI.pop(star_row, 0.6, ForgeUI.T_SUCCESS)
	if not saved:
		ForgeUI.label(modal, "Progres sesi aktif; file simpan belum berhasil ditulis.", Rect2(300, 679, 680, 26), 18, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)

func begin_modal(opacity: float = 0.46) -> void:
	close_modal()
	saved_focus = get_viewport().gui_get_focus_owner()
	if is_instance_valid(content):
		for node: Node in content.find_children("*", "Control", true, false):
			var item: Control = node as Control
			if item.focus_mode != Control.FOCUS_NONE:
				locked_focus[item] = item.focus_mode
				item.focus_mode = Control.FOCUS_NONE
	set_floor_guide_visible(false)
	modal = Control.new()
	ForgeUI.place(modal, self, Rect2(0, 0, 1280, 720))
	modal.name = "FeedbackModal"
	var shade: ColorRect = ColorRect.new()
	ForgeUI.place(shade, modal, Rect2(0, 0, 1280, 720))
	shade.color = Color(0.07, 0.13, 0.21, opacity)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP

func show_error_feedback(answer: Dictionary) -> void:
	var guidance: String = "Periksa slot bertanda salah dan fungsi komponen." if answer.kind == "slot" else "Tinjau pilihan diagnosis berdasarkan bukti kasus."
	if model.mistakes == 2:
		guidance += " Baca kembali panel Bukti Kasus."
	elif model.mistakes == 3:
		guidance += " Petunjuk bertahap tersedia bila diperlukan."
	elif model.mistakes >= 4:
		guidance += " Gunakan petunjuk atau pelajari kembali fungsi organel di Archive dari menu."
	guide_say("Cek bukti\nkasus, lalu\ncoba lagi!")
	show_modal(answer.title, answer.message, guidance + " Susunan tetap tersimpan.", [{"text": "Coba Lagi", "action": close_modal}, {"text": "Buka Petunjuk", "action": request_hint}], true)

func show_modal(title: String, body: String, foot: String, actions: Array[Dictionary], error_style: bool = false) -> void:
	begin_modal()
	var panel: Panel = ForgeUI.panel(modal, Rect2(322, 140, 742, 436), ForgeUI.CREAM, 20)
	var ribbon: Panel = ForgeUI.panel(panel, Rect2(12, 12, 718, 59), Color("ffe7e4") if error_style else Color("dceaff"), 12)
	# Errors are marked by a symbol as well as colour.
	ForgeUI.label(ribbon, ("✕  " if error_style else "") + title, Rect2(16, 4, 686, 47), 31, ForgeUI.ERROR_TEXT if error_style else ForgeUI.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	ForgeUI.picture(modal, 8, Rect2(133, 332, 215, 279))
	ForgeUI.label(panel, body, Rect2(34, 96, 674, 170), 25)
	ForgeUI.label(panel, foot, Rect2(34, 269, 674, 78), 18, Color("67738b"))
	var width: float = 330.0 if actions.size() > 1 else 674.0
	for index: int in range(actions.size()):
		var action: Dictionary = actions[index]
		var button: Button = make_button(panel, action.text, Rect2(34 + index * (width + 14), 361, width, 49), action.action, ForgeUI.BLUE if index == actions.size() - 1 else ForgeUI.CREAM, "ModalAction_%d" % index)
		if index == 0: button.grab_focus()
	animate_modal(panel)

func close_modal() -> void:
	if is_instance_valid(modal):
		remove_child(modal)
		modal.queue_free()
	modal = null
	for item: Variant in locked_focus:
		if is_instance_valid(item): item.focus_mode = locked_focus[item]
	locked_focus.clear()
	if is_instance_valid(saved_focus) and saved_focus.is_inside_tree():
		saved_focus.grab_focus()
	saved_focus = null
	set_floor_guide_visible(true)

func set_floor_guide_visible(value: bool) -> void:
	if not is_instance_valid(content): return
	for key: String in ["FloorGuide", "FloorGuideSpeech"]:
		var item: Node = content.find_child(key, true, false)
		if item is CanvasItem: item.visible = value

func show_archive() -> void:
	if busy: return
	switch_screen("archive")
	header("Protein Archive", "Kenali komponen, fungsi, dan tujuan perjalanan protein.")
	var frame: Panel = ForgeUI.panel(content, Rect2(24, 91, 1232, 609), Color("b77a43"), 16)
	frame.add_theme_stylebox_override("panel", ForgeUI.box(Color("c3894d"), Color("62412d"), 16, 5, 8))
	var paper: Panel = ForgeUI.panel(frame, Rect2(13, 13, 1206, 581), Color("fff9eb"), 10)
	paper.add_theme_stylebox_override("panel", ForgeUI.box(Color("fff9eb"), Color("e3b779"), 10, 3))
	# Brass corners on the warm archive frame, inspired by the open-book panel.
	for point: Vector2 in [Vector2(5, 5), Vector2(1195, 5), Vector2(5, 572), Vector2(1195, 572)]:
		var bolt: Panel = ForgeUI.panel(frame, Rect2(point, Vector2(31, 31)), Color("dc9d52"), 8)
		ForgeUI.label(bolt, "•", Rect2(0, -2, 31, 31), 25, Color("65432a"), true, HORIZONTAL_ALIGNMENT_CENTER)
	var ribbon: Panel = ForgeUI.panel(frame, Rect2(447, -5, 339, 58), Color("d99548"), 9)
	ribbon.add_theme_stylebox_override("panel", ForgeUI.box(Color("d99548"), Color("6b4329"), 9, 3, 3))
	var title: Label = ForgeUI.label(ribbon, "Protein Archive", Rect2(8, 6, 323, 43), 33, Color("ffe8a4"), true, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_outline_color", Color("5b3525"))
	title.add_theme_constant_override("outline_size", 3)
	for index: int in range(ForgeData.ARCHIVE.size()):
		var entry: Dictionary = ForgeData.ARCHIVE[index]
		var name: String = entry.title
		if index == 1: name = "RE Kasar"
		if index == 8: name = "mRNA & Protein"
		var button: Button = make_button(frame, name, Rect2(32, 67 + index * 51, 269, 45), func() -> void:
			archive_index = index
			show_archive(), ForgeUI.CREAM, "Archive_%d" % index)
		button.add_theme_stylebox_override("normal", ForgeUI.box(Color("f9d293") if archive_index == index else Color("fff4de"), Color("b98a58"), 7, 2))
		button.add_theme_font_size_override("font_size", 21)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_constant_override("h_separation", 12)
		button.icon = ForgeUI.atlas(int(ForgeData.token(entry.token).sprite))
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 36)
	var divider: ColorRect = ColorRect.new()
	ForgeUI.place(divider, frame, Rect2(321, 64, 2, 472))
	divider.color = Color("d9bb8b")
	var entry: Dictionary = ForgeData.ARCHIVE[archive_index]
	ForgeUI.picture(frame, int(ForgeData.token(entry.token).sprite), Rect2(650, 71, 232, 211))
	ForgeUI.label(frame, entry.title, Rect2(348, 286, 837, 39), 29, ForgeUI.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	ForgeUI.label(frame, entry.role, Rect2(348, 326, 837, 28), 21, Color("8f623c"), true, HORIZONTAL_ALIGNMENT_CENTER)
	var rule: ColorRect = ColorRect.new()
	ForgeUI.place(rule, frame, Rect2(352, 367, 833, 2))
	rule.color = Color("d9bb8b")
	ForgeUI.label(frame, "Fungsi:", Rect2(352, 379, 831, 29), 23, ForgeUI.INK, true)
	ForgeUI.label(frame, entry.body, Rect2(352, 413, 831, 122), 22).vertical_alignment = VERTICAL_ALIGNMENT_TOP
	ForgeUI.label(frame, "Ilustrasi dan jalur merupakan penyederhanaan untuk pembelajaran.", Rect2(352, 538, 760, 22), 16, Color("806950"))
	make_button(frame, "‹", Rect2(34, 547, 51, 42), func() -> void:
		archive_index = posmod(archive_index - 1, ForgeData.ARCHIVE.size())
		show_archive(), ForgeUI.BLUE, "ArchivePrev")
	make_button(frame, "›", Rect2(1145, 547, 51, 42), func() -> void:
		archive_index = (archive_index + 1) % ForgeData.ARCHIVE.size()
		show_archive(), ForgeUI.BLUE, "ArchiveNext")
	ForgeUI.label(frame, "%d / %d" % [archive_index + 1, ForgeData.ARCHIVE.size()], Rect2(535, 565, 162, 26), 20, ForgeUI.INK, true, HORIZONTAL_ALIGNMENT_CENTER)

func show_settings() -> void:
	if busy: return
	switch_screen("settings")
	header("Pengaturan", "Atur kenyamanan bermain. Pengaturan disimpan otomatis di perangkat ini.")
	var panel: Panel = ForgeUI.panel(content, Rect2(224, 112, 832, 555), ForgeUI.CREAM, 16)
	ForgeUI.label(panel, "Ruang Kontrol", Rect2(28, 18, 600, 48), 32, ForgeUI.INK, true)
	ForgeUI.picture(panel, 8, Rect2(579, 89, 226, 253))
	ForgeUI.label(panel, "Volume efek suara", Rect2(32, 87, 470, 34), 21, ForgeUI.INK, true)
	var slider: HSlider = HSlider.new()
	ForgeUI.place(slider, panel, Rect2(34, 136, 455, 35))
	slider.name = "Volume"
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.value = float(ProgressStore.settings.volume) * 100
	var volume_text: Label = ForgeUI.label(panel, "%d%%" % roundi(slider.value), Rect2(500, 136, 70, 35), 21, ForgeUI.INK, true)
	volume_text.name = "VolumeValue"
	slider.value_changed.connect(func(value: float) -> void:
		volume_text.text = "%d%%" % roundi(value)
		ProgressStore.settings.volume = value / 100.0
		ProgressStore.save_progress()
	)
	var mute: CheckButton = CheckButton.new()
	ForgeUI.place(mute, panel, Rect2(29, 197, 483, 43))
	mute.text = "Bisukan efek suara"
	mute.name = "Mute"
	mute.add_theme_color_override("font_color", ForgeUI.INK)
	mute.button_pressed = bool(ProgressStore.settings.muted)
	mute.toggled.connect(func(value: bool) -> void:
		ProgressStore.settings.muted = value
		ProgressStore.save_progress()
	)
	var motion: CheckButton = CheckButton.new()
	ForgeUI.place(motion, panel, Rect2(29, 256, 510, 43))
	motion.text = "Kurangi gerakan simulasi"
	motion.name = "ReducedMotion"
	motion.add_theme_color_override("font_color", ForgeUI.INK)
	motion.button_pressed = bool(ProgressStore.settings.reduced_motion)
	motion.toggled.connect(func(value: bool) -> void:
		ProgressStore.settings.reduced_motion = value
		ProgressStore.save_progress()
	)
	make_button(panel, "Tes suara", Rect2(34, 332, 211, 46), func() -> void: sound("success"), ForgeUI.BLUE, "TestAudio")
	ForgeUI.label(panel, "Kontrol: mouse untuk klik/seret; Tab untuk fokus, Enter/Spasi untuk memilih. Esc kembali atau menutup dialog.", Rect2(34, 403, 757, 53), 20, Color("65718a"))
	make_button(panel, "Hapus progres", Rect2(34, 480, 230, 46), confirm_reset, ForgeUI.RED, "ResetProgress")
	ForgeUI.label(panel, "Menghapus bintang dan skor. Pengaturan dan asesmen tetap disimpan.", Rect2(286, 477, 502, 50), 18, Color("65718a"))

func confirm_reset() -> void:
	show_modal("Hapus semua progres?", "Seluruh bintang, skor terbaik, dan level yang terbuka akan kembali ke awal. Tindakan ini tidak bisa dibatalkan.", "Pengaturan dan hasil asesmen tetap dipertahankan.", [{"text": "Batal", "action": close_modal}, {"text": "Hapus progres", "action": func() -> void:
		var saved: bool = ProgressStore.reset_progress()
		show_settings()
		if not saved:
			show_modal("Simpan belum berhasil", "Progres sesi sudah direset, tetapi perangkat belum dapat menulis file simpan.", "Coba jalankan dari folder dengan izin tulis.", [{"text": "Kembali", "action": close_modal}])
	}])

func request_quit() -> void:
	show_modal("Sampai jumpa, teknisi!", "Kemajuan level yang selesai tersimpan secara otomatis. Kamu bisa melanjutkan perjalanan protein lain kali.", "Keluar dari ProteinFrorge?", [{"text": "Kembali", "action": close_modal}, {"text": "Keluar", "action": func() -> void: get_tree().quit()}])

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if busy:
			return
		if is_instance_valid(modal):
			if screen == "game" and model != null and model.completed:
				show_map()
			else:
				close_modal()
		elif screen == "game":
			show_map()
		elif screen != "menu":
			show_menu()
		else:
			request_quit()
		get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	if is_instance_valid(effect_player):
		effect_player.stop()
		effect_player.stream = null

# Learning and orientation screens use the same theme and existing local assets.
const ASSESSMENT = preload("res://scripts/assessment_data.gd")
var tutorial_slot: ForgeCard
var tutorial_cards: Array[ForgeCard] = []
var tutorial_status: Label
var tutorial_selected: String = ""

func continue_game() -> void:
	if ProgressStore.next_level() == 0:
		show_report()
	elif ProgressStore.total_stars() == 0 and not ProgressStore.tutorial_done:
		show_onboarding()
	else:
		start_level(ProgressStore.next_level())

func learning_panel(title: String, subtitle: String, name_screen: String, back_action: Callable = show_menu) -> Panel:
	switch_screen(name_screen)
	header(title, subtitle, back_action)
	return ForgeUI.panel(content, Rect2(72, 90, 1136, 610), ForgeUI.CREAM, 16)

func show_onboarding() -> void:
	var panel: Panel = learning_panel("Orientasi", "Selamat datang, Protein Flow Engineer!", "orientation")
	ForgeUI.picture(panel, 8, Rect2(30, 145, 250, 330))
	ForgeUI.label(panel, "Pulihkan sistem produksi dan distribusi protein", Rect2(310, 30, 790, 64), 34, ForgeUI.INK, true)
	ForgeUI.label(panel, "Mulai dengan asesmen awal singkat untuk melihat pengetahuan awalmu. Tutorial mengajarkan cara menggunakan kartu tanpa mengurangi skor permainan. Keduanya dapat dilewati.", Rect2(310, 114, 770, 140), 25)
	if not ProgressStore.assessments.has("pre"):
		make_button(panel, "Asesmen Awal (7 butir)", Rect2(310, 280, 500, 58), func() -> void: start_assessment("pre"), ForgeUI.BLUE, "PreAssessment")
	make_button(panel, "Tutorial Interaktif", Rect2(310, 353, 500, 58), start_tutorial, ForgeUI.GREEN, "Tutorial")
	make_button(panel, "Langsung Bermain", Rect2(310, 426, 500, 58), show_map, ForgeUI.CREAM, "SkipOrientation")
	ForgeUI.label(panel, "Asesmen tidak memengaruhi skor atau bintang. Data tersimpan lokal.", Rect2(310, 513, 780, 55), 19)

func show_help() -> void:
	var panel: Panel = learning_panel("Petunjuk Bermain", "Baca bukti, susun jalur, dan pelajari respons sistem.", "help")
	ForgeUI.label(panel, "1. Baca kasus, bukti, dan misi.\n2. Pilih kartu lalu klik slot atau seret kartu.\n3. Klik dua slot terisi atau seret untuk menukar.\n4. Klik kanan slot untuk mengosongkan.\n5. Pilih diagnosis bila diminta, lalu uji simulasi.", Rect2(35, 25, 520, 302), 24)
	ForgeUI.label(panel, "6. Jika salah, baca penjelasan lalu coba lagi.\n7. Buka Petunjuk untuk bantuan bertahap.\n8. Atur Ulang mengembalikan posisi kartu.\n9. Level selesai membuka level berikutnya.\n10. Skor dan bintang adalah performa bermain.", Rect2(580, 25, 520, 302), 24)
	ForgeUI.label(panel, "Keyboard: Tab/Shift+Tab untuk fokus; Enter/Spasi untuk memilih kartu, slot, dan tombol; Esc untuk kembali. Gunakan klik atau keyboard untuk menukar slot.", Rect2(35, 342, 1050, 95), 23, ForgeUI.INK, true)
	make_button(panel, "Coba Tutorial", Rect2(35, 482, 510, 68), start_tutorial, ForgeUI.GREEN, "Tutorial")
	make_button(panel, "Pilih Level", Rect2(580, 482, 510, 68), show_map, ForgeUI.BLUE, "HelpMap")

func start_tutorial() -> void:
	tutorial_selected = ""
	tutorial_choice = ""
	tutorial_cards.clear()
	var panel: Panel = learning_panel("Tutorial Interaktif", "Latihan kontrol — bukan level dan tidak memengaruhi skor.", "tutorial", show_help)
	ForgeUI.label(panel, "Kasus latihan: pabrik meminta kartu berbentuk Golgi. Pilih kartu, letakkan pada slot, lalu uji. Kamu juga dapat mencoba kartu lain dan memperbaikinya.", Rect2(35, 15, 1060, 85), 24)
	for index: int in range(2):
		var card: ForgeCard = ForgeCard.new()
		ForgeUI.place(card, panel, Rect2(65 + index * 205, 140, 182, 150))
		card.setup(["golgi", "vesicle"][index], -1, true)
		card.name = "TutorialCard_%d" % index
		card.chosen.connect(func(id: String) -> void:
			tutorial_selected = id
			for item: ForgeCard in tutorial_cards:
				item.selected = item.token_id == id
				item.refresh()
			tutorial_status.text = "Kartu dipilih. Klik slot untuk memasang."
		)
		tutorial_cards.append(card)
	tutorial_slot = ForgeCard.new()
	ForgeUI.place(tutorial_slot, panel, Rect2(720, 120, 230, 215))
	tutorial_slot.name = "TutorialSlot"
	tutorial_slot.setup("", 0, true, "Slot latihan")
	tutorial_cards[0].grab_focus()
	tutorial_slot.slot_clicked.connect(func(_index: int) -> void:
		if tutorial_selected != "": tutorial_place(tutorial_selected)
	)
	tutorial_slot.dropped.connect(func(_index: int, id: String, _source: int) -> void: tutorial_place(id))
	tutorial_slot.clear_requested.connect(func(_index: int) -> void: tutorial_place(""))
	tutorial_status = ForgeUI.label(panel, "Klik/seret kartu ke slot latihan. Coba juga menggunakan Tab dan Enter.", Rect2(35, 350, 1050, 80), 24, ForgeUI.INK, true)
	make_button(panel, "Petunjuk", Rect2(35, 470, 240, 58), tutorial_hint, ForgeUI.CREAM, "TutorialHint")
	make_button(panel, "Uji Latihan", Rect2(300, 470, 310, 58), check_tutorial, ForgeUI.BLUE, "TutorialRun")
	make_button(panel, "Lewati", Rect2(635, 470, 240, 58), show_map, ForgeUI.CREAM, "TutorialSkip")

func tutorial_hint() -> void:
	tutorial_status.text = "Pilih kartu Golgi. Klik kanan slot untuk mengosongkan, atau pasang kartu lain."

func tutorial_place(id: String) -> void:
	tutorial_choice = id
	tutorial_selected = ""
	for item: ForgeCard in tutorial_cards:
		item.selected = false
		item.refresh()
	tutorial_slot.token_id = id
	tutorial_slot.refresh()
	tutorial_status.text = "Slot terisi. Uji latihan atau ganti kartu." if id != "" else "Slot dikosongkan. Pilih kartu lagi."

func check_tutorial() -> void:
	if tutorial_choice == "golgi":
		ProgressStore.tutorial_done = true
		var saved: bool = ProgressStore.save_progress()
		show_modal("Latihan selesai", "Kamu berhasil menggunakan kartu dan slot. Pada level utama, baca gejala dan bukti untuk menentukan jawaban, bukan hanya nama kartu.", "Tutorial tidak mengurangi skor." if saved else "Status tutorial belum tersimpan ke perangkat.", [{"text": "Ulangi latihan", "action": start_tutorial}, {"text": "Pilih Level", "action": show_map}])
	else:
		show_modal("Coba kembali", "Slot masih kosong." if tutorial_choice == "" else "Kartu yang dipasang bukan Golgi. Pilih kartu lain untuk mengganti.", "Tidak ada pengurangan skor pada tutorial.", [{"text": "Perbaiki", "action": close_modal}])

func start_assessment(kind: String) -> void:
	if ProgressStore.assessments.has(kind):
		show_report()
		return
	if kind == "post" and ProgressStore.next_level() != 0: return
	if kind == "pre" and ProgressStore.total_stars() > 0: return
	assessment_kind = kind
	assessment_answers.clear()
	show_assessment_question()

func show_assessment_question() -> void:
	var index: int = assessment_answers.size()
	var question: Array = ASSESSMENT.items(assessment_kind)[index]
	var panel: Panel = learning_panel("Asesmen Awal" if assessment_kind == "pre" else "Asesmen Akhir", "Jawaban pertama dicatat setelah seluruh butir selesai. Tidak memengaruhi bintang.", "assessment", show_report)
	ForgeUI.label(panel, "Butir %d dari 7 · %s" % [index + 1, ASSESSMENT.COMPETENCIES[index]], Rect2(35, 18, 1060, 42), 25, ForgeUI.INK, true)
	ForgeUI.label(panel, question[0], Rect2(35, 76, 1060, 120), 28)
	for option: int in range(3):
		var choice: Button = make_button(panel, question[1][option], Rect2(35, 214 + option * 91, 1060, 75), answer_assessment.bind(option), ForgeUI.BLUE, "AssessmentOption_%d" % option)
		choice.add_theme_font_size_override("font_size", 22)
	make_button(panel, "Keluar tanpa menyimpan", Rect2(35, 512, 390, 54), show_report, ForgeUI.CREAM, "AssessmentSkip")
	ForgeUI.label(panel, "Pembahasan muncul setelah seluruh butir dikerjakan.", Rect2(455, 510, 630, 55), 20)

func answer_assessment(option: int) -> void:
	if screen != "assessment" or assessment_answers.size() >= 7 or option < 0 or option > 2: return
	assessment_answers.append(option)
	if assessment_answers.size() < 7:
		show_assessment_question()
		return
	var saved: bool = ProgressStore.record_assessment(assessment_kind, assessment_answers)
	show_report()
	if not saved:
		show_modal("Penyimpanan belum berhasil", "Jawaban tersedia pada sesi ini, tetapi file simpan belum dapat ditulis.", "Periksa izin penyimpanan.", [{"text": "Kembali", "action": close_modal}])

func show_report() -> void:
	var panel: Panel = learning_panel("Rangkuman Belajar", "Skor permainan dan hasil asesmen dilaporkan terpisah.", "report")
	var completed: int = 0
	for value: int in ProgressStore.stars:
		if value > 0: completed += 1
	ForgeUI.label(panel, "Performa permainan · %d/7 level · %d/21 bintang" % [completed, ProgressStore.total_stars()], Rect2(25, 10, 1070, 35), 26, ForgeUI.INK, true)
	for index: int in range(7):
		var value: Variant = ProgressStore.session_records.get(str(index + 1), {})
		var stats: String = "—" if not value is Dictionary or value.is_empty() else "%d uji / %d petunjuk" % [int(value.get("attempts", 0)), int(value.get("hints", 0))]
		ForgeUI.label(panel, "L%d · %s · %d ★ · terbaik %d · %s" % [index + 1, ASSESSMENT.COMPETENCIES[index], ProgressStore.stars[index], ProgressStore.scores[index], stats], Rect2(25, 52 + index * 31, 570, 29), 18)
	ForgeUI.label(panel, "Asesmen pembelajaran", Rect2(610, 55, 490, 40), 26, ForgeUI.INK, true)
	var pre: int = -1
	var post: int = -1
	if ProgressStore.assessments.has("pre"): pre = ASSESSMENT.score("pre", ProgressStore.assessments.pre)
	if ProgressStore.assessments.has("post"): post = ASSESSMENT.score("post", ProgressStore.assessments.post)
	var delta: String = "Belum dapat dibandingkan."
	if pre >= 0 and post >= 0: delta = "Selisih: %+.1f poin persentase" % ((post - pre) * 100.0 / 7.0)
	ForgeUI.label(panel, "Awal: %s\nAkhir: %s\n%s" % ["Belum dikerjakan" if pre < 0 else "%d/7" % pre, "Belum dikerjakan" if post < 0 else "%d/7" % post, delta], Rect2(610, 100, 490, 120), 23)
	var needs: Array[String] = []
	if post >= 0:
		for index: int in range(7):
			if int(ProgressStore.assessments.post[index]) != int(ASSESSMENT.POST[index][2]): needs.append("L%d" % (index + 1))
	var guidance: String = "Buka pembahasan untuk melihat konsep yang perlu dilatih."
	if post >= 0: guidance = "Tinjau kompetensi: " + ", ".join(needs) if not needs.is_empty() else "Semua butir akhir dijawab benar."
	ForgeUI.label(panel, guidance + "\nHasil bukan bukti penguasaan yang tervalidasi.", Rect2(610, 230, 490, 95), 20)
	make_button(panel, "Asesmen Awal" if pre < 0 else "Pembahasan Awal", Rect2(25, 330, 330, 55), report_assessment.bind("pre"), ForgeUI.BLUE, "ReportPre").disabled = pre < 0 and completed > 0
	make_button(panel, "Asesmen Akhir" if post < 0 else "Pembahasan Akhir", Rect2(380, 330, 330, 55), report_assessment.bind("post"), ForgeUI.BLUE, "ReportPost").disabled = completed < 7 and post < 0
	make_button(panel, "Protein Archive", Rect2(735, 330, 365, 55), show_archive, ForgeUI.CREAM, "ReportArchive")
	make_button(panel, "Pilih / Ulangi Level", Rect2(25, 410, 330, 55), show_map, ForgeUI.GREEN, "ReportMap")
	make_button(panel, "Menu Utama", Rect2(380, 410, 330, 55), show_menu, ForgeUI.BLUE, "ReportMenu")
	make_button(panel, "Reset Asesmen", Rect2(735, 410, 365, 55), confirm_reset_assessment, ForgeUI.RED, "ResetAssessments")
	ForgeUI.label(panel, "Catatan: statistik uji/petunjuk adalah sesi selesai terakhir, bukan best record. Asesmen awal hanya sebelum menyelesaikan level pertama; asesmen akhir setelah tujuh level.", Rect2(25, 488, 1075, 77), 18)

func report_assessment(kind: String) -> void:
	if ProgressStore.assessments.has(kind): show_assessment_review(kind)
	else: start_assessment(kind)

func confirm_reset_assessment() -> void:
	show_modal("Hapus hasil asesmen?", "Jawaban awal dan akhir akan dihapus. Bintang serta skor permainan tidak berubah.", "Tindakan ini tidak dapat dibatalkan.", [{"text": "Batal", "action": close_modal}, {"text": "Hapus", "action": reset_assessment_confirmed}])

func reset_assessment_confirmed() -> void:
	var saved: bool = ProgressStore.reset_assessments()
	show_report()
	if not saved:
		show_modal("Simpan gagal", "Hasil dihapus pada sesi ini, tetapi belum tersimpan.", "Periksa izin perangkat.", [{"text": "Kembali", "action": close_modal}])

func show_assessment_review(kind: String, index: int = 0) -> void:
	if not ProgressStore.assessments.has(kind): return
	var question: Array = ASSESSMENT.items(kind)[index]
	var selected: int = int(ProgressStore.assessments[kind][index])
	var correct: int = int(question[2])
	var panel: Panel = learning_panel("Pembahasan Asesmen", "Jawaban awal tidak diubah oleh pembahasan.", "review", show_report)
	ForgeUI.label(panel, "Butir %d/7 · %s" % [index + 1, ASSESSMENT.COMPETENCIES[index]], Rect2(35, 20, 1060, 40), 28, ForgeUI.INK, true)
	ForgeUI.label(panel, question[0], Rect2(35, 80, 1060, 100), 25)
	ForgeUI.label(panel, ("Benar" if selected == correct else "Perlu dipelajari lagi") + "\nJawabanmu: " + str(question[1][selected]) + "\nJawaban tepat: " + str(question[1][correct]), Rect2(35, 195, 1060, 150), 25, Color("365f44") if selected == correct else Color("a02e3c"), true)
	ForgeUI.label(panel, question[3], Rect2(35, 360, 1060, 90), 24)
	make_button(panel, "Sebelumnya", Rect2(35, 510, 320, 58), func() -> void: show_assessment_review(kind, index - 1), ForgeUI.CREAM, "ReviewPrev").disabled = index == 0
	make_button(panel, "Berikutnya", Rect2(390, 510, 320, 58), func() -> void: show_assessment_review(kind, index + 1), ForgeUI.BLUE, "ReviewNext").disabled = index == 6
	make_button(panel, "Rangkuman", Rect2(745, 510, 320, 58), show_report, ForgeUI.GREEN, "ReviewReport")
