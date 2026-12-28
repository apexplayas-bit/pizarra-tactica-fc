extends Node
## Reusable mobile touch/mouse drag-to-scroll helper with native-feeling momentum inertia.
## Attach to any screen root Control: finds the visible ScrollContainer under the finger
## and scrolls smoothly when dragging anywhere inside it (no thin scrollbar required).

var _target: ScrollContainer = null
var _dragging := false
var _last_y := 0.0
var _last_x := 0.0
var _vel_y := 0.0
var _vel_x := 0.0
var _last_scroll_sc: ScrollContainer = null


func _process(delta: float) -> void:
	if _dragging or _last_scroll_sc == null or not is_instance_valid(_last_scroll_sc):
		return
	if absf(_vel_y) > 4.0:
		if _last_scroll_sc.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
			_last_scroll_sc.scroll_vertical = maxi(0, _last_scroll_sc.scroll_vertical - int(_vel_y * delta))
		_vel_y *= pow(0.88, delta * 60.0)
	else:
		_vel_y = 0.0
	if absf(_vel_x) > 4.0:
		if _last_scroll_sc.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
			_last_scroll_sc.scroll_horizontal = maxi(0, _last_scroll_sc.scroll_horizontal - int(_vel_x * delta))
		_vel_x *= pow(0.88, delta * 60.0)
	else:
		_vel_x = 0.0


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_target = _find_scroll_at(get_parent(), st.position)
			_dragging = (_target != null)
			if _target != null:
				_last_scroll_sc = _target
				_vel_y = 0.0
				_vel_x = 0.0
			_last_y = st.position.y
			_last_x = st.position.x
		else:
			_dragging = false
			_target = null
	elif event is InputEventScreenDrag and _dragging and _target != null and is_instance_valid(_target):
		var sd := event as InputEventScreenDrag
		var dy: float = sd.position.y - _last_y
		var dx: float = sd.position.x - _last_x
		_last_y = sd.position.y
		_last_x = sd.position.x
		_vel_y = dy * 42.0
		_vel_x = dx * 42.0
		if _target.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
			_target.scroll_vertical = maxi(0, _target.scroll_vertical - int(dy * 1.15))
		if _target.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
			_target.scroll_horizontal = maxi(0, _target.scroll_horizontal - int(dx * 1.15))
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_target = _find_scroll_at(get_parent(), mb.position)
				_dragging = (_target != null)
				if _target != null:
					_last_scroll_sc = _target
					_vel_y = 0.0
					_vel_x = 0.0
				_last_y = mb.position.y
				_last_x = mb.position.x
			else:
				_dragging = false
				_target = null
	elif event is InputEventMouseMotion and _dragging and _target != null and is_instance_valid(_target):
		var mm := event as InputEventMouseMotion
		var dy_m: float = mm.position.y - _last_y
		var dx_m: float = mm.position.x - _last_x
		_last_y = mm.position.y
		_last_x = mm.position.x
		if absf(dy_m) > 0.5:
			_vel_y = dy_m * 36.0
			if _target.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
				_target.scroll_vertical = maxi(0, _target.scroll_vertical - int(dy_m * 1.15))
		if absf(dx_m) > 0.5:
			_vel_x = dx_m * 36.0
			if _target.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
				_target.scroll_horizontal = maxi(0, _target.scroll_horizontal - int(dx_m * 1.15))


static func _find_scroll_at(root: Node, pos: Vector2) -> ScrollContainer:
	if root == null:
		return null
	var found: ScrollContainer = null
	var ch_cnt := root.get_child_count()
	for i in range(ch_cnt - 1, -1, -1):
		var c := root.get_child(i)
		if c is Control and not (c as Control).is_visible_in_tree():
			continue
		var sub := _find_scroll_at(c, pos)
		if sub != null:
			return sub
		if c is ScrollContainer:
			var sc := c as ScrollContainer
			if sc.is_visible_in_tree() and sc.get_global_rect().has_point(pos):
				# Hide thin desktop edge scrollbars when touch drag handles scrolling
				if sc.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO:
					sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
				found = sc
				break
	return found
