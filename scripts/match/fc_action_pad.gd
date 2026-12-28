class_name FCActionPad
extends Control
## EA SPORTS FC Mobile-inspired 5-button ergonomic multi-touch action pad.
## Supports simultaneous multi-touch with VirtualJoystick, swipe-down on TIRO -> Finesse/Slide,
## swipe-up on PASE -> Cross/Lofted Pass, dedicated CENTRO button, and tap/swipe-up on SPRINT -> Skill/Switch.

signal pass_down
signal pass_up
signal through_down
signal through_up
signal shoot_down
signal shoot_up
signal finesse_down
signal finesse_up
signal cross_pressed
signal sprint_changed(held: bool)
signal skill_pressed
signal switch_pressed

var is_attacking: bool = true
var is_legend_mode: bool = false
var charge_ratio: float = 0.0
var charge_btn_id: String = ""
var ui_scale: float = 1.0
var ui_opacity: float = 0.85

# 5 ergonomic FC Mobile circular buttons (relative positions)
var _btns: Array[Dictionary] = [
	{"id": "shoot",   "rel": Vector2(0.83, 0.72), "r": 42.0, "col": Color(0.94, 0.28, 0.24), "label": "TIRO",     "sub": "↓ COLOCADO"},
	{"id": "pass",    "rel": Vector2(0.46, 0.78), "r": 36.0, "col": Color(0.16, 0.66, 0.96), "label": "PASE",     "sub": "↑ CENTRO"},
	{"id": "through", "rel": Vector2(0.50, 0.34), "r": 33.0, "col": Color(0.58, 0.36, 0.96), "label": "FILTRADO", "sub": ""},
	{"id": "sprint",  "rel": Vector2(0.83, 0.24), "r": 34.0, "col": Color(0.08, 0.84, 0.50), "label": "SPRINT",   "sub": "↑ REGATE"},
	{"id": "cross",   "rel": Vector2(0.16, 0.56), "r": 30.0, "col": Color(0.98, 0.72, 0.14), "label": "CENTRO",   "sub": "ALTO"},
]

var _touches: Dictionary = {}
var _mouse_btn_id: String = ""
var _mouse_start: Vector2 = Vector2.ZERO
var _mouse_ms: int = 0
var _mouse_swiped_down: bool = false
var _mouse_swiped_up: bool = false


func _ready() -> void:
	apply_touch_prefs()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE


func apply_touch_prefs() -> void:
	ui_scale = clampf(float(GameData.user_settings.get("touch_scale", 1.0)), 0.72, 1.35)
	ui_opacity = clampf(float(GameData.user_settings.get("touch_opacity", 0.85)), 0.35, 1.0)
	var base_sz := Vector2(316, 232) if UiTheme.is_touch else Vector2(262, 194)
	custom_minimum_size = base_sz * clampf(ui_scale, 0.80, 1.25)
	queue_redraw()


func set_context(has_poss: bool, legend_mode: bool) -> void:
	if is_attacking == has_poss and is_legend_mode == legend_mode:
		return
	is_attacking = has_poss
	is_legend_mode = legend_mode
	if has_poss:
		_btns[0]["label"] = "TIRO"
		_btns[0]["sub"] = "↓ COLOCADO"
		_btns[0]["col"] = Color(0.94, 0.28, 0.24)
		_btns[1]["label"] = "PASE"
		_btns[1]["sub"] = "↑ CENTRO"
		_btns[1]["col"] = Color(0.16, 0.66, 0.96)
		_btns[2]["label"] = "FILTRADO"
		_btns[2]["sub"] = ""
		_btns[2]["col"] = Color(0.58, 0.36, 0.96)
		_btns[3]["label"] = "SPRINT"
		_btns[3]["sub"] = "↑ REGATE"
		_btns[3]["col"] = Color(0.08, 0.84, 0.50)
		_btns[4]["label"] = "CENTRO"
		_btns[4]["sub"] = "ALTO"
		_btns[4]["col"] = Color(0.98, 0.72, 0.14)
	else:
		_btns[0]["label"] = "ENTRADA"
		_btns[0]["sub"] = "↓ BARRIDA"
		_btns[0]["col"] = Color(0.96, 0.52, 0.16)
		_btns[1]["label"] = "PEDIR" if legend_mode else "PRESIÓN"
		_btns[1]["sub"] = ""
		_btns[1]["col"] = Color(0.14, 0.72, 0.95)
		_btns[2]["label"] = "2ª MARCA"
		_btns[2]["sub"] = ""
		_btns[2]["col"] = Color(0.94, 0.64, 0.14)
		_btns[3]["label"] = "SPRINT"
		_btns[3]["sub"] = "TAP CAMBIAR" if not legend_mode else ""
		_btns[3]["col"] = Color(0.08, 0.84, 0.50)
		_btns[4]["label"] = "DESPEJE"
		_btns[4]["sub"] = "ALTO"
		_btns[4]["col"] = Color(0.64, 0.72, 0.84)
	queue_redraw()


func set_charge_visual(btn_id: String, ratio: float) -> void:
	if charge_btn_id != btn_id or absf(charge_ratio - ratio) > 0.015:
		charge_btn_id = btn_id
		charge_ratio = clampf(ratio, 0.0, 1.0)
		queue_redraw()


func reset_all() -> void:
	if not _touches.is_empty() or not _mouse_btn_id.is_empty():
		_touches.clear()
		_mouse_btn_id = ""
		sprint_changed.emit(false)
		queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not visible:
		reset_all()


func _btn_center(b: Dictionary) -> Vector2:
	var rel: Vector2 = b["rel"]
	var y_off := clampf(float(GameData.user_settings.get("touch_offset_y", 0.0)), 0.0, 60.0)
	var x_off := clampf(float(GameData.user_settings.get("touch_margin_x", 0.0)), 0.0, 70.0)
	var px := clampf(float(GameData.user_settings.get("pad_off_x", 0.0)), -180.0, 90.0)
	var py := clampf(float(GameData.user_settings.get("pad_off_y", 0.0)), -140.0, 70.0)
	return Vector2(size.x * rel.x - x_off * 0.55 + px * 0.5, size.y * rel.y - y_off * 0.4 + py * 0.5)


func _btn_radius(b: Dictionary) -> float:
	var scale_f := minf(size.x / 316.0, size.y / 232.0) * ui_scale
	return float(b["r"]) * clampf(scale_f, 0.68, 1.28)


func _hit_test(local_pos: Vector2) -> String:
	var best_id := ""
	var best_d := 99999.0
	for b in _btns:
		var c := _btn_center(b)
		var r := _btn_radius(b) + 12.0
		var d := local_pos.distance_to(c)
		if d <= r and d < best_d:
			best_d = d
			best_id = str(b["id"])
	return best_id


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if get_tree().paused:
		reset_all()
		return

	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			var local_p := st.position - global_position
			var bid := _hit_test(local_p)
			if not bid.is_empty():
				_touches[st.index] = {
					"btn_id": bid,
					"start_pos": local_p,
					"start_ms": Time.get_ticks_msec(),
					"swiped_down": false,
					"swiped_up": false,
				}
				_on_btn_press(bid)
				queue_redraw()
				get_viewport().set_input_as_handled()
		elif _touches.has(st.index):
			var info: Dictionary = _touches[st.index]
			_touches.erase(st.index)
			_on_btn_release(
				str(info["btn_id"]),
				Time.get_ticks_msec() - int(info["start_ms"]),
				bool(info["swiped_down"]),
				bool(info["swiped_up"])
			)
			queue_redraw()
			get_viewport().set_input_as_handled()

	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if _touches.has(sd.index):
			var info: Dictionary = _touches[sd.index]
			var bid := str(info["btn_id"])
			var dy := (sd.position.y - global_position.y) - (info["start_pos"] as Vector2).y
			if bid == "shoot" and dy > 28.0 and not bool(info["swiped_down"]):
				info["swiped_down"] = true
				finesse_down.emit()
				queue_redraw()
			elif bid == "pass" and dy < -26.0 and not bool(info["swiped_up"]):
				info["swiped_up"] = true
				cross_pressed.emit()
				queue_redraw()
			elif bid == "sprint" and dy < -26.0 and not bool(info["swiped_up"]):
				info["swiped_up"] = true
				if is_attacking:
					skill_pressed.emit()
				elif not is_legend_mode:
					switch_pressed.emit()
				queue_redraw()
			get_viewport().set_input_as_handled()

	elif not UiTheme.is_touch:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					var local_p := mb.position - global_position
					var bid := _hit_test(local_p)
					if not bid.is_empty():
						_mouse_btn_id = bid
						_mouse_start = local_p
						_mouse_ms = Time.get_ticks_msec()
						_mouse_swiped_down = false
						_mouse_swiped_up = false
						_on_btn_press(bid)
						queue_redraw()
				elif not _mouse_btn_id.is_empty():
					var bid := _mouse_btn_id
					_mouse_btn_id = ""
					_on_btn_release(bid, Time.get_ticks_msec() - _mouse_ms, _mouse_swiped_down, _mouse_swiped_up)
					queue_redraw()


func _on_btn_press(bid: String) -> void:
	match bid:
		"pass":
			pass_down.emit()
		"through":
			through_down.emit()
		"shoot":
			shoot_down.emit()
		"cross":
			cross_pressed.emit()
		"sprint":
			sprint_changed.emit(true)


func _on_btn_release(bid: String, held_ms: int, swiped_down: bool, swiped_up: bool) -> void:
	match bid:
		"pass":
			if not swiped_up:
				pass_up.emit()
		"through":
			through_up.emit()
		"shoot":
			if swiped_down:
				finesse_up.emit()
			else:
				shoot_up.emit()
		"sprint":
			sprint_changed.emit(false)
			if not swiped_up and held_ms < 210:
				if is_attacking:
					skill_pressed.emit()
				elif not is_legend_mode:
					switch_pressed.emit()


func _is_pressed(bid: String) -> bool:
	if _mouse_btn_id == bid:
		return true
	for k in _touches.keys():
		if str((_touches[k] as Dictionary)["btn_id"]) == bid:
			return true
	return false


func _draw() -> void:
	var font := UiTheme.font_bold if UiTheme.font_bold != null else ThemeDB.fallback_font
	for b in _btns:
		var bid := str(b["id"])
		var c := _btn_center(b)
		var r := _btn_radius(b)
		var col: Color = b["col"]
		var pressed := _is_pressed(bid)
		var draw_r := r * (0.93 if pressed else 1.0)

		draw_circle(c + Vector2(0, 3), draw_r + 2.0, Color(0.0, 0.0, 0.0, 0.28 * ui_opacity))
		var fill_a := (0.90 if pressed else 0.60) * ui_opacity
		draw_circle(c, draw_r, Color(col.r, col.g, col.b, fill_a))
		draw_arc(c, draw_r, 0.0, TAU, 36, Color(1.0, 1.0, 1.0, (0.92 if pressed else 0.62) * ui_opacity), 2.8 if pressed else 2.0, true)

		if charge_btn_id == bid and charge_ratio > 0.02:
			draw_arc(c, draw_r + 5.0, -PI * 0.5, -PI * 0.5 + TAU * charge_ratio, 32, Color(0.98, 0.86, 0.18, 0.96), 4.2, true)

		var lbl := str(b["label"])
		var fsz := int(round((14 if bid == "shoot" else 11) * clampf(ui_scale, 0.82, 1.22)))
		var tsize := font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz)
		var sub := str(b["sub"])
		var y_off := -3.0 if not sub.is_empty() else 4.0
		draw_string(font, c + Vector2(-tsize.x * 0.5, y_off), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(1.0, 1.0, 1.0, clampf(ui_opacity + 0.14, 0.5, 1.0)))

		if not sub.is_empty():
			var sfsz := 9
			var ssize := font.get_string_size(sub, HORIZONTAL_ALIGNMENT_CENTER, -1, sfsz)
			draw_string(font, c + Vector2(-ssize.x * 0.5, 12.0), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sfsz, Color(0.95, 0.98, 1.0, 0.78 * ui_opacity))
