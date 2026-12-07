class_name ForgeCard
extends Panel
## One native drag/drop surface. Click → click and keyboard remain available.

signal chosen(token_id: String)
signal slot_clicked(index: int)
signal clear_requested(index: int)
signal dropped(index: int, token_id: String, from_index: int)

var token_id: String = ""
var slot_index: int = -1
var editable: bool = true
var slot_title: String = ""
var selected: bool = false
var highlighted: bool = false
var bad: bool = false
var blocked: bool = false
var icon: Control
var caption: Label
var badge: Label
var hovered: bool = false
var drag_ready: bool = false
var drop_hover: bool = false
var last_token: String = ""
const LIFT: float = -5.0

func setup(id: String, index: int, can_edit: bool, title: String = "") -> void:
	token_id = id
	slot_index = index
	editable = can_edit
	slot_title = title
	focus_mode = Control.FOCUS_ALL if editable else Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if editable else Control.CURSOR_ARROW
	tooltip_text = ""
	if slot_index < 0:
		tooltip_text = ForgeData.token(id).name + " — seret atau klik untuk memilih"
	elif editable:
		tooltip_text = "Klik untuk memasang kartu terpilih. Seret untuk menukar. Klik kanan untuk mengosongkan."
	else:
		tooltip_text = "Komponen tetap"
	refresh()

func _ready() -> void:
	resized.connect(refresh)
	refresh()

func refresh() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	var compact: bool = slot_index < 0
	var edge: Color = Color("c2b19c")
	var fill: Color = Color("fffdfa") if compact else Color(0, 0, 0, 0)
	if selected or highlighted:
		edge = Color("2c8fc9")
		fill = Color("e2f7ff") if compact else Color(0.86, 0.96, 1, 0.24)
	if bad:
		edge = Color("dc4b5b")
		fill = Color("fff0ed") if compact else Color(1, 0.2, 0.24, 0.14)
	add_theme_stylebox_override("panel", ForgeUI.box(fill, edge, 10, 3 if selected or highlighted or bad else (1 if compact else 0), 1 if compact else 0))
	var top: float = 5.0 if compact else 29.0
	if not compact:
		var tag: Panel = Panel.new()
		ForgeUI.place(tag, self, Rect2(3, 0, size.x - 6, 26))
		tag.add_theme_stylebox_override("panel", ForgeUI.box(Color("fff2d7"), Color("a18562"), 7, 1))
		badge = ForgeUI.label(tag, slot_title, Rect2(2, 0, size.x - 10, 24), 15 if size.x < 150 else 18, ForgeUI.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	if token_id == "":
		ForgeUI.label(self, "?", Rect2(14, top + 2, size.x - 28, size.y - top - 45), 59, Color("5b433b"), true, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		icon = ForgeUI.token_picture(self, token_id, Rect2(5, top, size.x - 10, size.y - top - (31 if compact else 43)))
	var caption_panel: Panel = Panel.new()
	ForgeUI.place(caption_panel, self, Rect2(3, size.y - 34, size.x - 6, 31))
	caption_panel.add_theme_stylebox_override("panel", ForgeUI.box(Color("fffaf0") if not bad else Color("ffe1df"), ForgeUI.INK, 9, 1 if not compact else 0))
	var text: String = ForgeData.token(token_id).short if token_id != "" else "Letakkan di sini"
	if token_id == "golgi": text = "Badan Golgi"
	if token_id == "vesicle": text = "Vesikel Transpor" if size.x > 135 else "Vesikel"
	if selected and compact: text = "✓ " + text
	caption = ForgeUI.label(caption_panel, text, Rect2(3, 0, size.x - 12, 29), 15 if token_id == "" else (18 if compact or size.x < 150 else 21), ForgeUI.INK, false, HORIZONTAL_ALIGNMENT_CENTER)
	if not editable and not compact:
		ForgeUI.label(self, "TETAP", Rect2(5, size.y - 54, size.x - 10, 18), 13, ForgeUI.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
		tooltip_text = "Komponen tetap: " + ForgeData.token(token_id).name
	if bad:
		var mark: Panel = ForgeUI.panel(self, Rect2(size.x / 2 - 20, size.y / 2 - 26, 40, 40), Color("eb364c"), 20)
		ForgeUI.label(mark, "×", Rect2(0, -3, 40, 43), 35, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
	for child: Node in get_children():
		if child is Control: child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if is_instance_valid(icon) and token_id != "":
		if hovered and not blocked and editable: icon.position.y += LIFT
		# Placement confirmation: only the visual icon moves, the hitbox stays fixed.
		if slot_index >= 0 and token_id != last_token and is_inside_tree(): ForgeUI.pop(icon)
	last_token = token_id
	queue_redraw()

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_MOUSE_ENTER, NOTIFICATION_MOUSE_EXIT:
			hovered = what == NOTIFICATION_MOUSE_ENTER
			if drop_hover and not hovered: drop_hover = false
			if is_instance_valid(icon) and token_id != "" and editable and not blocked and ForgeUI.motion_enabled():
				var top: float = 5.0 if slot_index < 0 else 29.0
				icon.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).tween_property(icon, "position:y", top + (LIFT if hovered else 0.0), ForgeUI.T_HOVER)
			queue_redraw()
		NOTIFICATION_DRAG_BEGIN:
			var data: Variant = get_viewport().gui_get_drag_data()
			drag_ready = slot_index >= 0 and data is Dictionary and data.get("forge_card", false)
			queue_redraw()
		NOTIFICATION_DRAG_END:
			drag_ready = false
			drop_hover = false
			queue_redraw()

func _draw() -> void:
	if drag_ready:
		# Valid targets glow cyan while dragging; fixed slots are visibly unavailable.
		if editable and not blocked:
			draw_style_box(ForgeUI.box(Color(0.47, 0.86, 1.0, 0.22 if drop_hover else 0.08), ForgeUI.CYAN, 11, 4 if drop_hover else 2), Rect2(Vector2.ZERO, size))
		else:
			draw_style_box(ForgeUI.box(Color(0.16, 0.22, 0.3, 0.28), Color(0, 0, 0, 0), 11, 0), Rect2(Vector2.ZERO, size))
	elif hovered and editable and not blocked and not selected and not highlighted and not bad:
		draw_style_box(ForgeUI.box(Color(1, 1, 1, 0.10), Color("5aa6d6"), 11, 2), Rect2(Vector2.ZERO, size))
	if slot_index >= 0 and editable and (token_id == "" or has_focus()):
		var area: Rect2 = Rect2(17, 31, size.x - 34, size.y - 77)
		var color: Color = Color("fff9e7") if token_id == "" else ForgeUI.CYAN
		draw_dashed_line(area.position, Vector2(area.end.x, area.position.y), color, 3, 7)
		draw_dashed_line(Vector2(area.end.x, area.position.y), area.end, color, 3, 7)
		draw_dashed_line(area.end, Vector2(area.position.x, area.end.y), color, 3, 7)
		draw_dashed_line(Vector2(area.position.x, area.end.y), area.position, color, 3, 7)
	if has_focus():
		draw_style_box(ForgeUI.box(Color(0, 0, 0, 0), ForgeUI.GOLD, 11, 2), Rect2(Vector2(-2, -2), size + Vector2(4, 4)))

func _gui_input(event: InputEvent) -> void:
	if blocked or not editable:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			activate()
			accept_event()
		elif event.button_index == MOUSE_BUTTON_RIGHT and slot_index >= 0:
			clear_requested.emit(slot_index)
			accept_event()
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE):
		activate()
		accept_event()

func activate() -> void:
	if slot_index < 0:
		chosen.emit(token_id)
	else:
		slot_clicked.emit(slot_index)

func _get_drag_data(_at_position: Vector2) -> Variant:
	if blocked or not editable or token_id == "":
		return null
	# Preview is centred on the pointer, slightly tilted, so the target stays visible.
	var holder: Control = Control.new()
	var preview: Panel = Panel.new()
	ForgeUI.place(preview, holder, Rect2(-55, -55, 110, 110))
	preview.add_theme_stylebox_override("panel", ForgeUI.box(Color("fff4da"), ForgeUI.CYAN, 15, 3, 6))
	preview.pivot_offset = Vector2(55, 55)
	preview.rotation = -0.05
	preview.modulate.a = 0.94
	ForgeUI.token_picture(preview, token_id, Rect2(7, 3, 96, 76))
	ForgeUI.label(preview, ForgeData.token(token_id).short, Rect2(5, 78, 100, 28), 13, ForgeUI.INK, true, HORIZONTAL_ALIGNMENT_CENTER)
	set_drag_preview(holder)
	return {"forge_card": true, "token": token_id, "from": slot_index}

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	var accepted: bool = not blocked and editable and slot_index >= 0 and data is Dictionary and data.get("forge_card", false) and data.get("from", -2) != slot_index
	if accepted != drop_hover:
		drop_hover = accepted
		queue_redraw()
	return accepted

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if _can_drop_data(_at_position, data):
		dropped.emit(slot_index, str(data.token), int(data.from))
