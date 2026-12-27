class_name MatchRadarControl
extends Control
## TV-Broadcast Tactical Minimap / Radar showing all 22 players, controlled player ring,
## offside line indicator, and live ball position.

var pitch_half_x: float = 44.0
var pitch_half_z: float = 28.0
var home_color: Color = Color(0.15, 0.55, 1.0)
var away_color: Color = Color(0.95, 0.22, 0.28)

var home_positions: Array[Vector2] = []
var away_positions: Array[Vector2] = []
var controlled_pos: Vector2 = Vector2.ZERO
var has_controlled: bool = false
var ball_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	custom_minimum_size = Vector2(214, 132)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func update_radar(
	h_players: Array[Footballer3D],
	a_players: Array[Footballer3D],
	ctrl: Footballer3D,
	ball_node: Node3D
) -> void:
	home_positions.clear()
	for p in h_players:
		if is_instance_valid(p) and not p.is_sent_off:
			home_positions.append(Vector2(p.position.x, p.position.z))
	away_positions.clear()
	for p in a_players:
		if is_instance_valid(p) and not p.is_sent_off:
			away_positions.append(Vector2(p.position.x, p.position.z))
	has_controlled = (ctrl != null and is_instance_valid(ctrl) and not ctrl.is_sent_off)
	if has_controlled:
		controlled_pos = Vector2(ctrl.position.x, ctrl.position.z)
	if ball_node != null and is_instance_valid(ball_node):
		ball_pos = Vector2(ball_node.position.x, ball_node.position.z)
	queue_redraw()


func _world_to_radar(w: Vector2, rect: Rect2) -> Vector2:
	var nx := clampf((w.x + pitch_half_x) / (pitch_half_x * 2.0), 0.0, 1.0)
	var nz := clampf((w.y + pitch_half_z) / (pitch_half_z * 2.0), 0.0, 1.0)
	return Vector2(rect.position.x + nx * rect.size.x, rect.position.y + nz * rect.size.y)


func _draw() -> void:
	var pad := 6.0
	var outer := Rect2(Vector2.ZERO, size)
	draw_rect(outer, Color(0.03, 0.06, 0.11, 0.84))
	draw_rect(outer, Color(0.24, 0.38, 0.56, 0.85), false, 1.5)

	var r := outer.grow(-pad)
	# Pitch surface with subtle stripes
	draw_rect(r, Color(0.08, 0.28, 0.15, 0.90))
	var stripe_w := r.size.x / 8.0
	for i in range(0, 8, 2):
		draw_rect(Rect2(r.position.x + float(i) * stripe_w, r.position.y, stripe_w, r.size.y), Color(0.11, 0.34, 0.18, 0.72))

	# Pitch markings
	var line_col := Color(0.90, 0.96, 0.92, 0.55)
	draw_rect(r, line_col, false, 1.2)
	var mid_x := r.position.x + r.size.x * 0.5
	var mid_y := r.position.y + r.size.y * 0.5
	draw_line(Vector2(mid_x, r.position.y), Vector2(mid_x, r.end.y), line_col, 1.2)
	draw_arc(Vector2(mid_x, mid_y), r.size.y * 0.16, 0.0, TAU, 24, line_col, 1.2)

	# Penalty boxes
	var box_w := r.size.x * 0.14
	var box_h := r.size.y * 0.52
	draw_rect(Rect2(r.position.x, mid_y - box_h * 0.5, box_w, box_h), line_col, false, 1.1)
	draw_rect(Rect2(r.end.x - box_w, mid_y - box_h * 0.5, box_w, box_h), line_col, false, 1.1)

	# Away players
	for pos in away_positions:
		var pt := _world_to_radar(pos, r)
		draw_circle(pt, 3.6, away_color)
		draw_arc(pt, 3.6, 0.0, TAU, 12, Color(0.05, 0.07, 0.10, 0.85), 1.0)

	# Home players
	for pos in home_positions:
		var pt := _world_to_radar(pos, r)
		draw_circle(pt, 3.6, home_color)
		draw_arc(pt, 3.6, 0.0, TAU, 12, Color.WHITE, 1.0)

	# Controlled player highlight ring
	if has_controlled:
		var cp := _world_to_radar(controlled_pos, r)
		draw_arc(cp, 6.2, 0.0, TAU, 16, UiTheme.COL_ACCENT, 1.8)

	# Ball dot
	var bp := _world_to_radar(ball_pos, r)
	draw_circle(bp, 3.2, Color(1.0, 0.96, 0.32))
	draw_arc(bp, 3.2, 0.0, TAU, 12, Color(0.05, 0.05, 0.05), 1.0)
