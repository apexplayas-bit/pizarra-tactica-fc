class_name VirtualJoystick
extends Control
## FC Mobile-style floating translucent virtual joystick with true Android multi-touch.
## Uses _input() tracking by event.index so the left thumb never conflicts with right-hand
## action buttons (Pass, Shoot, Through, Sprint) pressed simultaneously.

var output_vector: Vector2 = Vector2.ZERO
var is_active: bool = false
var is_sprint_zone: bool = false

var _touch_index: int = -1
var _mouse_dragging: bool = false
var _base_radius: float = 64.0
var _knob_radius: float = 25.0
var _base_center: Vector2 = Vector2.ZERO
var _rest_center: Vector2 = Vector2.ZERO
var _knob_offset: Vector2 = Vector2.ZERO
var _center_initialized: bool = false


func _ready() -> void:
	apply_touch_prefs()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	resized.connect(_on_resized)
	_on_resized()


func apply_touch_prefs() -> void:
	var sc := clampf(float(GameData.user_settings.get("touch_scale", 1.0)), 0.72, 1.35)
	_base_radius = 64.0 * sc
	_knob_radius = 25.0 * sc
	custom_minimum_size = (Vector2(250, 220) if UiTheme.is_touch else Vector2(196, 186)) * clampf(sc, 0.80, 1.25)
	modulate.a = clampf(float(GameData.user_settings.get("touch_opacity", 0.85)), 0.35, 1.0)
	_on_resized()


func _on_resized() -> void:
	var y_off := clampf(float(GameData.user_settings.get("touch_offset_y", 0.0)), 0.0, 60.0)
	var x_off := clampf(float(GameData.user_settings.get("touch_margin_x", 0.0)), 0.0, 70.0)
	var jx := clampf(float(GameData.user_settings.get("joy_off_x", 0.0)), -80.0, 160.0)
	var jy := clampf(float(GameData.user_settings.get("joy_off_y", 0.0)), -140.0, 70.0)
	_rest_center = Vector2(size.x * 0.44 + x_off * 0.55 + jx * 0.5, size.y * 0.56 - y_off * 0.4 + jy * 0.5)
	if not _center_initialized or not is_active:
		_base_center = _rest_center
		_center_initialized = true
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not visible:
		reset_stick()


func _process(delta: float) -> void:
	if not is_active and _base_center.distance_to(_rest_center) > 0.5:
		_base_center = _base_center.lerp(_rest_center, minf(1.0, delta * 15.0))
		queue_redraw()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if get_tree().paused:
		if is_active:
			reset_stick()
		return

	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			if _touch_index == -1:
				var rect := get_global_rect().grow_individual(24.0, 40.0, 56.0, 24.0)
				if rect.has_point(st.position):
					_touch_index = st.index
					_begin_drag(st.position - global_position)
					get_viewport().set_input_as_handled()
		elif st.index == _touch_index:
			reset_stick()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _touch_index:
			_update_knob(sd.position - global_position)
			get_viewport().set_input_as_handled()
	elif not UiTheme.is_touch:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed and get_global_rect().has_point(mb.position):
					_mouse_dragging = true
					_begin_drag(mb.position - global_position)
				elif not mb.pressed and _mouse_dragging:
					reset_stick()
		elif event is InputEventMouseMotion and _mouse_dragging:
			_update_knob((event as InputEventMouseMotion).position - global_position)


func _get_effective_radius() -> float:
	return minf(_base_radius, minf(size.x, size.y) * 0.34)


func _begin_drag(local_pos: Vector2) -> void:
	is_active = true
	var r := _get_effective_radius()
	var pad := r + 8.0
	_base_center = Vector2(
		clampf(local_pos.x, pad, maxf(pad, size.x - pad)),
		clampf(local_pos.y, pad, maxf(pad, size.y - pad))
	)
	_update_knob(local_pos)


func _update_knob(local_pos: Vector2) -> void:
	var max_r := _get_effective_radius()
	var delta_v := local_pos - _base_center
	var dist := delta_v.length()
	if dist > max_r:
		var excess := dist - max_r
		if excess > 16.0:
			var pad := max_r + 6.0
			var shift := delta_v.normalized() * (excess - 16.0) * 0.32
			_base_center = Vector2(
				clampf(_base_center.x + shift.x, pad, maxf(pad, size.x - pad)),
				clampf(_base_center.y + shift.y, pad, maxf(pad, size.y - pad))
			)
		delta_v = delta_v.normalized() * max_r
		dist = max_r

	_knob_offset = delta_v
	var raw_norm := dist / maxf(1.0, max_r)
	if raw_norm < 0.09:
		output_vector = Vector2.ZERO
		is_sprint_zone = false
	else:
		var scaled := clampf((raw_norm - 0.09) / 0.91, 0.0, 1.0)
		output_vector = delta_v.normalized() * pow(scaled, 1.08)
		is_sprint_zone = (raw_norm >= 0.94)
	queue_redraw()


func reset_stick() -> void:
	_touch_index = -1
	_mouse_dragging = false
	is_active = false
	is_sprint_zone = false
	_knob_offset = Vector2.ZERO
	output_vector = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	if not _center_initialized:
		_rest_center = Vector2(size.x * 0.44, size.y * 0.56)
		_base_center = _rest_center
		_center_initialized = true

	var center := _base_center
	var r := _get_effective_radius()
	var mag := output_vector.length()
	var active := mag > 0.05

	# Clean FC Mobile translucent base ring
	draw_circle(center, r, Color(0.05, 0.08, 0.14, 0.36 if active else 0.22))
	draw_arc(center, r, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.52 if active else 0.28), 2.4, true)
	draw_arc(center, r * 0.56, 0.0, TAU, 36, Color(1.0, 1.0, 1.0, 0.12), 1.2, true)

	# Directional arrow triangle on rim when steering
	if active:
		var ang := output_vector.angle()
		var tip := center + Vector2(cos(ang), sin(ang)) * (r + 9.0)
		var left := center + Vector2(cos(ang - 0.16), sin(ang - 0.16)) * (r + 1.0)
		var right := center + Vector2(cos(ang + 0.16), sin(ang + 0.16)) * (r + 1.0)
		var col_dir := Color(0.16, 0.94, 0.62, 0.92) if not is_sprint_zone else Color(0.22, 0.88, 1.0, 0.95)
		draw_colored_polygon(PackedVector2Array([tip, left, right]), col_dir)
		draw_arc(center, r, ang - 0.52, ang + 0.52, 16, col_dir, 3.6, true)

	# Sleek floating thumb knob
	var knob_pos := center + _knob_offset
	var kr := minf(_knob_radius, r * 0.40)
	draw_circle(knob_pos, kr + 3.0, Color(0.0, 0.0, 0.0, 0.28))
	draw_circle(knob_pos, kr, Color(0.95, 0.98, 1.0, 0.88 if active else 0.62))
	draw_arc(knob_pos, kr, 0.0, TAU, 32, Color(0.08, 0.92, 0.56, 0.85 if active else 0.35), 2.5, true)
