class_name VirtualJoystick
extends Control
## Floating/dynamic translucent virtual joystick styled for Pizarra Táctica FC.
## Anchors smoothly to where the left thumb touches inside the touch zone,
## supports multi-touch + mouse dragging, directional glow, and outer sprint-zone cue.

var output_vector: Vector2 = Vector2.ZERO
var is_active: bool = false
var is_sprint_zone: bool = false

var _touch_index: int = -1
var _mouse_dragging: bool = false
var _base_radius: float = 66.0
var _knob_radius: float = 27.0
var _base_center: Vector2 = Vector2.ZERO
var _rest_center: Vector2 = Vector2.ZERO
var _knob_offset: Vector2 = Vector2.ZERO
var _center_initialized: bool = false


func _ready() -> void:
	custom_minimum_size = Vector2(236, 212) if UiTheme.is_touch else Vector2(196, 186)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	resized.connect(_on_resized)
	_on_resized()


func _on_resized() -> void:
	_rest_center = Vector2(size.x * 0.44, size.y * 0.56)
	if not _center_initialized or not is_active:
		_base_center = _rest_center
		_center_initialized = true
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not visible:
		reset_stick()


func _process(delta: float) -> void:
	if not is_active and _base_center.distance_to(_rest_center) > 0.5:
		_base_center = _base_center.lerp(_rest_center, minf(1.0, delta * 14.0))
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed and _touch_index == -1:
			_touch_index = st.index
			_begin_drag(st.position)
			accept_event()
		elif not st.pressed and st.index == _touch_index:
			reset_stick()
			accept_event()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _touch_index:
			_update_knob(sd.position)
			accept_event()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_mouse_dragging = true
				_begin_drag(mb.position)
				accept_event()
			else:
				reset_stick()
				accept_event()
	elif event is InputEventMouseMotion and _mouse_dragging:
		_update_knob((event as InputEventMouseMotion).position)
		accept_event()


func _get_effective_radius() -> float:
	return minf(_base_radius, minf(size.x, size.y) * 0.34)


func _begin_drag(local_pos: Vector2) -> void:
	is_active = true
	var r := _get_effective_radius()
	var pad := r + 10.0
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
		# Subtle floating follow when thumb slides well past the ring
		var excess := dist - max_r
		if excess > 14.0:
			var pad := max_r + 8.0
			var shift := delta_v.normalized() * (excess - 14.0) * 0.35
			_base_center = Vector2(
				clampf(_base_center.x + shift.x, pad, maxf(pad, size.x - pad)),
				clampf(_base_center.y + shift.y, pad, maxf(pad, size.y - pad))
			)
		delta_v = delta_v.normalized() * max_r
		dist = max_r

	_knob_offset = delta_v
	var raw_norm := dist / maxf(1.0, max_r)
	if raw_norm < 0.11:
		output_vector = Vector2.ZERO
		is_sprint_zone = false
	else:
		# Smooth analog remapping from deadzone [0.11 .. 1.0] -> [0.0 .. 1.0]
		var scaled := clampf((raw_norm - 0.11) / 0.89, 0.0, 1.0)
		output_vector = delta_v.normalized() * pow(scaled, 1.12)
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

	# Outer translucent pad
	var bg_alpha := 0.54 if active else 0.34
	draw_circle(center, r, Color(0.04, 0.09, 0.17, bg_alpha))

	# Outer rim (glows cyan/gold when at full push)
	var rim_col := Color(0.16, 0.86, 1.0, 0.92) if is_sprint_zone else (
		Color(0.08, 0.94, 0.54, 0.88) if active else Color(0.08, 0.91, 0.51, 0.55)
	)
	draw_arc(center, r, 0.0, TAU, 48, rim_col, 3.2 if active else 2.4, true)

	# Directional aim arc highlight when active
	if active:
		var ang := output_vector.angle()
		draw_arc(center, r - 3.5, ang - 0.55, ang + 0.55, 16, Color(1.0, 1.0, 1.0, 0.85), 4.0, true)

	# Crosshair ticks
	for tick_ang in [0.0, PI * 0.5, PI, PI * 1.5]:
		var p1 := center + Vector2(cos(tick_ang), sin(tick_ang)) * (r * 0.64)
		var p2 := center + Vector2(cos(tick_ang), sin(tick_ang)) * (r * 0.86)
		draw_line(p1, p2, Color(1.0, 1.0, 1.0, 0.22), 2.0)

	# Inner thumbstick knob
	var knob_pos := center + _knob_offset
	var knob_col := Color(0.16, 0.86, 1.0, 0.92) if is_sprint_zone else (
		Color(0.08, 0.94, 0.54, 0.90) if active else Color(0.90, 0.95, 1.0, 0.58)
	)
	draw_circle(knob_pos, _knob_radius, knob_col)
	draw_arc(knob_pos, _knob_radius, 0.0, TAU, 32, Color.WHITE, 2.5, true)
