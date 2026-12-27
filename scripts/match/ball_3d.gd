class_name SoccerBall3D
extends Node3D
## 3D Football with rolling physics, Magnus curve spin (finesse/free kicks), gravity,
## bounce, grounded contact shadow, snow high-vis ball variant, and set-piece boundary detection.

const RADIUS := 0.21
const GRAVITY := 25.0

var velocity: Vector3 = Vector3.ZERO
var curve_spin: float = 0.0 # Lateral Magnus acceleration (rad/s feel)
var owner_player: Footballer3D = null
var last_touch_team: int = 0
var last_touch_name: String = ""
var last_kick_was_finesse: bool = false
var last_kick_was_lofted: bool = false
var last_kicker: Footballer3D = null
var pickup_lock_timer: float = 0.0
var is_wet_pitch: bool = false
var is_snow_pitch: bool = false
var set_pieces_enabled: bool = true

var _mesh_node: MeshInstance3D
var _shadow_disc: MeshInstance3D
var _shadow_mat: StandardMaterial3D
var _trail_particles: CPUParticles3D
var _trail_mat: StandardMaterial3D
var _dribble_phase: float = 0.0


func _ready() -> void:
	_build_ball_mesh()
	_build_contact_shadow()
	_build_shot_trail()


func _build_ball_mesh() -> void:
	_mesh_node = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = RADIUS
	sm.height = RADIUS * 2.0
	sm.radial_segments = 28
	sm.rings = 16
	_mesh_node.mesh = sm

	# Modern FIFA / EA FC style curved-panel tournament ball (supports Exhibition ball_style + snow high-vis)
	var b_style := str(GameData.match_config.get("ball_style", "clasico"))
	var base_col := Color(0.97, 0.98, 0.99)
	var panel_dark := Color(0.11, 0.14, 0.22)
	var accent_a := Color(0.08, 0.72, 0.95)
	var accent_b := Color(0.95, 0.76, 0.18)
	if is_snow_pitch or b_style == "naranja":
		base_col = Color(0.99, 0.44, 0.06)
		accent_a = Color(0.98, 0.88, 0.14)
		accent_b = Color(0.98, 0.96, 0.92)
	elif b_style == "dorado":
		base_col = Color(0.98, 0.96, 0.90)
		panel_dark = Color(0.16, 0.14, 0.10)
		accent_a = Color(0.96, 0.76, 0.18)
		accent_b = Color(0.84, 0.62, 0.10)
	elif b_style == "neon":
		base_col = Color(0.12, 0.94, 0.56)
		panel_dark = Color(0.06, 0.10, 0.18)
		accent_a = Color(0.18, 0.88, 0.98)
		accent_b = Color(0.98, 0.98, 1.0)
	var seam_col := base_col.darkened(0.24)

	var w := 256
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(base_col)

	for py in range(h):
		var v := float(py) / float(h)
		var theta := v * PI
		var sin_t := sin(theta)
		var cos_t := cos(theta)
		for px in range(w):
			var u := float(px) / float(w)
			var phi := u * TAU
			# Unit sphere direction for seamless 3D panel geometry (no UV pole pinching!)
			var nx := sin_t * cos(phi)
			var ny := cos_t
			var nz := sin_t * sin(phi)

			# Modern thermal-bonded curved wave panels (octahedral + swirled ribbons)
			var wave_a := sin(nx * 4.2 + ny * 3.1) * cos(nz * 4.2 - ny * 2.4)
			var wave_b := sin(nz * 5.0 - nx * 3.6) * cos(ny * 4.8 + nx * 2.0)
			var seam_v := absf(wave_a)
			var col := base_col

			# Subtle micro-dimple leather grain
			var grain := 0.018 if ((px + py) % 2 == 0) else -0.012
			col = Color(clampf(col.r + grain, 0.0, 1.0), clampf(col.g + grain, 0.0, 1.0), clampf(col.b + grain, 0.0, 1.0))

			# Primary dark curved tournament chevrons
			if wave_a > 0.56:
				col = panel_dark
				if wave_b > 0.18:
					col = accent_a
			elif wave_a < -0.58:
				col = panel_dark.lightened(0.08)
				if wave_b < -0.15:
					col = accent_b
			elif absf(wave_a - 0.56) < 0.045 or absf(wave_a + 0.58) < 0.045:
				col = accent_b if wave_a > 0.0 else accent_a
			elif seam_v < 0.032:
				col = seam_col

			img.set_pixel(px, py, col)

	var tex := ImageTexture.create_from_image(img)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.roughness = 0.22
	mat.metallic = 0.12
	mat.metallic_specular = 0.65
	mat.rim_enabled = true
	mat.rim = 0.32
	mat.rim_tint = 0.35
	_mesh_node.material_override = mat
	add_child(_mesh_node)


func _build_contact_shadow() -> void:
	_shadow_disc = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = RADIUS * 1.18
	cm.bottom_radius = RADIUS * 1.18
	cm.height = 0.015
	cm.radial_segments = 16
	_shadow_disc.mesh = cm
	_shadow_mat = StandardMaterial3D.new()
	_shadow_mat.albedo_color = Color(0.01, 0.05, 0.02, 0.52)
	_shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_shadow_disc.material_override = _shadow_mat
	_shadow_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_shadow_disc)


func _build_shot_trail() -> void:
	_trail_particles = CPUParticles3D.new()
	_trail_particles.amount = 22
	_trail_particles.lifetime = 0.28
	_trail_particles.emitting = false
	_trail_particles.local_coords = false
	_trail_particles.gravity = Vector3.ZERO
	_trail_particles.initial_velocity_min = 0.0
	_trail_particles.initial_velocity_max = 0.4
	var sph := SphereMesh.new()
	sph.radius = RADIUS * 0.62
	sph.height = RADIUS * 1.24
	sph.radial_segments = 8
	sph.rings = 4
	_trail_mat = StandardMaterial3D.new()
	_trail_mat.albedo_color = Color(0.98, 0.78, 0.18, 0.55)
	_trail_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_trail_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sph.material = _trail_mat
	_trail_particles.mesh = sph
	_trail_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_trail_particles)


func _update_shadow() -> void:
	if _shadow_disc == null:
		return
	var h := maxf(0.0, position.y - RADIUS)
	_shadow_disc.position = Vector3(0.0, -(position.y - 0.028), 0.0)
	var s := clampf(1.0 - h * 0.09, 0.45, 1.05)
	_shadow_disc.scale = Vector3(s, 1.0, s)
	_shadow_mat.albedo_color.a = clampf(0.52 - h * 0.06, 0.14, 0.52)


func kick(impulse: Vector3, kicker: Footballer3D, lock_time := 0.22, is_shot := false, spin := 0.0, is_finesse := false) -> void:
	owner_player = null
	velocity = impulse
	curve_spin = spin
	last_kick_was_finesse = is_finesse
	last_kick_was_lofted = (impulse.y >= 5.0)
	last_kicker = kicker
	pickup_lock_timer = lock_time
	if _trail_mat != null:
		_trail_mat.albedo_color = Color(0.18, 0.88, 1.0, 0.60) if is_finesse else Color(0.98, 0.78, 0.18, 0.58)
	if kicker != null:
		last_touch_team = kicker.team_id
		last_touch_name = kicker.player_name
		kicker.trigger_kick(is_shot)


func reset_to(pos: Vector3) -> void:
	owner_player = null
	velocity = Vector3.ZERO
	curve_spin = 0.0
	last_kick_was_finesse = false
	last_kick_was_lofted = false
	last_kicker = null
	pickup_lock_timer = 0.0
	if _trail_particles != null:
		_trail_particles.emitting = false
	position = Vector3(pos.x, RADIUS, pos.z)
	_update_shadow()


func step_physics(delta: float, pitch_half_x: float, pitch_half_z: float, goal_half_z: float, goal_height: float) -> String:
	if pickup_lock_timer > 0.0:
		pickup_lock_timer = maxf(0.0, pickup_lock_timer - delta)

	if owner_player != null and is_instance_valid(owner_player):
		curve_spin = 0.0
		if _trail_particles != null:
			_trail_particles.emitting = false
		var spd := Vector2(owner_player.velocity.x, owner_player.velocity.z).length()
		_dribble_phase += delta * (6.0 + spd * 0.85)
		var tap_offset := 0.78 + absf(sin(_dribble_phase)) * (0.28 if spd > 2.0 else 0.04)
		var side_offset := sin(_dribble_phase * 0.5) * (0.14 if spd > 2.0 else 0.02)
		var right_dir := Vector3(-owner_player.facing_dir.z, 0.0, owner_player.facing_dir.x)
		var dribble_pos := owner_player.position + owner_player.facing_dir * tap_offset + right_dir * side_offset
		dribble_pos.y = RADIUS
		position = position.lerp(dribble_pos, minf(1.0, delta * 24.0))
		velocity = owner_player.velocity
		if spd > 0.2:
			var axis := Vector3(velocity.z, 0.0, -velocity.x).normalized()
			if axis.length_squared() > 0.01:
				_mesh_node.rotate(axis, spd * delta / RADIUS)
		_update_shadow()
		return ""

	# Apply Magnus lateral curve force + subtle topspin dip for finesse shots & curved free kicks
	if absf(curve_spin) > 0.05:
		var horiz := Vector3(velocity.x, 0.0, velocity.z)
		var hlen := horiz.length()
		if hlen > 2.0:
			var perp := Vector3(-horiz.z / hlen, 0.0, horiz.x / hlen)
			velocity += perp * curve_spin * delta
			if last_kick_was_finesse and position.y > RADIUS + 0.6:
				velocity.y -= 3.4 * delta
		curve_spin *= pow(0.978, delta * 60.0)

	# Free flight / rolling
	velocity.y -= GRAVITY * delta
	position += velocity * delta

	# Ground bounce & rolling friction
	if position.y < RADIUS:
		position.y = RADIUS
		if absf(velocity.y) > 1.8:
			velocity.y = -velocity.y * 0.54
		else:
			velocity.y = 0.0
		var drag := 0.978 if is_wet_pitch else (0.954 if is_snow_pitch else 0.964)
		velocity.x *= pow(drag, delta * 60.0)
		velocity.z *= pow(drag, delta * 60.0)
		curve_spin *= pow(0.92, delta * 60.0)
	else:
		# Air drag
		velocity.x *= pow(0.994, delta * 60.0)
		velocity.z *= pow(0.994, delta * 60.0)

	# Spin visual + shot trail visibility
	var hspd := Vector2(velocity.x, velocity.z).length()
	if _trail_particles != null:
		_trail_particles.emitting = (hspd > 21.0 or (last_kick_was_finesse and hspd > 15.0))
	if hspd > 0.15:
		var rot_axis := Vector3(velocity.z, 0.0, -velocity.x).normalized()
		if rot_axis.length_squared() > 0.01:
			_mesh_node.rotate(rot_axis, hspd * delta / RADIUS)

	_update_shadow()

	# Sideline check (Throw-in if set pieces enabled, else bounce)
	if absf(position.z) > pitch_half_z + 0.15:
		if set_pieces_enabled:
			return "throw_in"
		position.z = signf(position.z) * (pitch_half_z - RADIUS)
		velocity.z = -velocity.z * 0.65

	# Goal line check
	if absf(position.x) > pitch_half_x:
		var in_mouth := absf(position.z) < (goal_half_z - RADIUS * 0.45) and position.y < (goal_height - RADIUS * 0.35)
		if in_mouth:
			if position.x > pitch_half_x + 0.35:
				return "goal_home" # Home scored into +X goal
			elif position.x < -(pitch_half_x + 0.35):
				return "goal_away" # Away scored into -X goal
		else:
			# Check side post or crossbar clang
			var hit_post := absf(absf(position.z) - goal_half_z) < 0.72 and position.y < goal_height + 0.42
			var hit_bar := absf(position.z) <= goal_half_z + 0.35 and absf(position.y - goal_height) < 0.48
			if hit_post or hit_bar:
				AudioManager.play_sfx("post", 1.0, -2.5)
				AudioManager.play_sfx("crowd_gasp", 1.0, -5.0)
				position.x = signf(position.x) * (pitch_half_x - RADIUS)
				velocity.x = -velocity.x * 0.60
				if hit_bar:
					velocity.y = absf(velocity.y) * 0.42 + 2.4
				else:
					velocity.z += signf(position.z) * 3.5
				return "post_hit"
			if set_pieces_enabled and absf(position.x) > pitch_half_x + 0.35:
				# Corner vs Goal Kick
				if position.x > 0.0:
					return "corner_home" if last_touch_team == 1 else "goal_kick_away"
				else:
					return "corner_away" if last_touch_team == 0 else "goal_kick_home"
			position.x = signf(position.x) * (pitch_half_x - RADIUS)
			velocity.x = -velocity.x * 0.58

	return ""
