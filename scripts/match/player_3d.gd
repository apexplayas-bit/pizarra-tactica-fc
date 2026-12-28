class_name Footballer3D
extends Node3D
## Realistic athletic-proportioned 3D footballer with woven-fabric textured kits,
## real club crest on chest, front & back jersey numbers, back surname, captain armband,
## modern cleats/gloves/hairstyles, articulated knees/elbows, live stamina, cards,
## skill-move spins, sliding tackles, GK lateral dives, and 5 goal celebrations.

@export var move_speed: float = 10.6
@export var sprint_speed: float = 14.4

var team_id: int = 0 # 0 = home (attacks +X), 1 = away (attacks -X)
var club_id: String = ""
var is_goalkeeper: bool = false
var tactical_role: String = "CM"
var formation_uv: Vector2 = Vector2(0.5, 0.5)
var player_id: String = ""
var player_name: String = "Jugador"
var jersey_number: int = 10
var ovr: int = 75
var home_pos: Vector3 = Vector3.ZERO
var velocity: Vector3 = Vector3.ZERO
var facing_dir: Vector3 = Vector3(1, 0, 0)
var is_sprinting: bool = false
var has_ball: bool = false
var stamina: float = 1.0 # 0.0 .. 1.0
var yellow_cards: int = 0
var is_sent_off: bool = false
var tackle_cooldown: float = 0.0
var stun_timer: float = 0.0
var skill_cooldown: float = 0.0

# Live match performance stats (for 1.0..10.0 ratings & MVP)
var match_goals: int = 0
var match_assists: int = 0
var match_shots: int = 0
var match_tackles: int = 0
var match_saves: int = 0
var match_passes: int = 0

# Animation state timers
var _kick_timer: float = 0.0
var _kick_duration: float = 0.32
var _kick_is_shot: bool = false
var _tackle_timer: float = 0.0
var _tackle_duration: float = 1.14
var _tackle_is_slide: bool = true
var _header_timer: float = 0.0
var _skill_timer: float = 0.0
var _dive_timer: float = 0.0
var _dive_dir: float = 1.0
var _dive_height_mode: int = 1 # 0 = low collapse, 1 = mid stretch, 2 = high top-corner parry
var _catch_timer: float = 0.0
var _throw_timer: float = 0.0
var _corner_timer: float = 0.0
var _complain_timer: float = 0.0
var _is_running_anim: bool = false
var _run_phase: float = 0.0
var _idle_phase: float = 0.0
var _celeb_style: int = 0
var _lean_angle: float = 0.0
var _stumble_timer: float = 0.0
var _feint_timer: float = 0.0
var feint_cooldown: float = 0.0
var _prev_facing_dir: Vector3 = Vector3(1, 0, 0)
var _shoulder_vel: Vector3 = Vector3.ZERO
var look_target_world: Vector3 = Vector3.ZERO
var has_look_target: bool = false
var is_jockeying: bool = false
var is_calling_pass: bool = false
var _prev_speed: float = 0.0
var _pitch_lean: float = 0.0
var _head_yaw: float = 0.0

# Rig hierarchy
var _visual_root: Node3D
var _body_pivot: Node3D
var _torso_pivot: Node3D
var _head_pivot: Node3D
var _left_hip: Node3D
var _right_hip: Node3D
var _left_knee: Node3D
var _right_knee: Node3D
var _left_shoulder: Node3D
var _right_shoulder: Node3D
var _left_elbow: Node3D
var _right_elbow: Node3D
var _shadow_disc: MeshInstance3D
var _select_ring: MeshInstance3D
var _select_arrow: MeshInstance3D
var _target_ring: MeshInstance3D
var _press_ring: MeshInstance3D
var _front_num_lbl: Label3D
var _back_num_lbl: Label3D
var _back_name_lbl: Label3D
var is_captain := false
var _wetness := 0.0
var _jersey_shader_mat: ShaderMaterial = null
var _skin_mat_ref: StandardMaterial3D = null
var _main_mesh_inst: MeshInstance3D = null

const SKIN_TONES := [
	Color(0.98, 0.84, 0.73),
	Color(0.94, 0.77, 0.63),
	Color(0.88, 0.68, 0.52),
	Color(0.80, 0.59, 0.43),
	Color(0.70, 0.49, 0.34),
	Color(0.56, 0.37, 0.25),
	Color(0.43, 0.27, 0.18),
	Color(0.32, 0.19, 0.12),
]

const HAIR_COLORS := [
	Color(0.08, 0.08, 0.10),
	Color(0.18, 0.12, 0.09),
	Color(0.32, 0.20, 0.12),
	Color(0.56, 0.39, 0.19),
	Color(0.86, 0.73, 0.32),
	Color(0.90, 0.86, 0.74),
	Color(0.58, 0.20, 0.12),
	Color(0.42, 0.44, 0.48),
]

const BOOT_COLORS := [
	Color(0.10, 0.11, 0.15),
	Color(0.94, 0.18, 0.22),
	Color(0.08, 0.88, 0.52),
	Color(0.98, 0.76, 0.14),
	Color(0.14, 0.64, 0.98),
	Color(0.95, 0.97, 0.99),
	Color(0.98, 0.42, 0.10),
	Color(0.76, 0.20, 0.94),
	Color(0.96, 0.24, 0.64),
	Color(0.16, 0.88, 0.86),
]

const GLOVE_COLORS := [
	Color(0.96, 0.98, 1.0),
	Color(0.14, 0.92, 0.54),
	Color(0.98, 0.58, 0.12),
	Color(0.22, 0.72, 0.98),
]

static var _kit_tex_cache: Dictionary = {}
static var _glb_scene: PackedScene = null
static var _gk_glb_scene: PackedScene = null
static var _pro_glb_scene: PackedScene = null
static var _glb_checked: bool = false
static var _tripo_outfield_lib: AnimationLibrary = null
static var _tripo_gk_lib: AnimationLibrary = null

const GLB_MODEL_PATH := "res://assets/models/footballer_rigged.glb"
const GK_GLB_MODEL_PATH := "res://assets/models/goalkeeper_rigged.glb"
const PRO_GLB_MODEL_PATH := "res://assets/models/footballer_pro_rigged.glb"
const SKIN_MOD_TINTS := [
	Color(1.02, 0.99, 0.96),
	Color(0.96, 0.88, 0.80),
	Color(0.84, 0.72, 0.62),
	Color(0.66, 0.52, 0.42),
	Color(0.48, 0.36, 0.28),
]

static var _tripo_jersey_shader: Shader = null

var _use_glb_rig: bool = false
var _is_tripo_rig: bool = false
var _skel: Skeleton3D = null
var _anim_player: AnimationPlayer = null
var _dorsal_root: Node3D = null
var _current_anim: String = ""
var _b_boneroot: int = -1
var _b_hips: int = -1
var _b_spine: int = -1
var _b_spine01: int = -1
var _b_head: int = -1
var _b_neck: int = -1
var _b_l_arm: int = -1
var _b_l_fore: int = -1
var _b_r_arm: int = -1
var _b_r_fore: int = -1
var _b_l_upleg: int = -1
var _b_l_leg: int = -1
var _b_r_upleg: int = -1
var _b_r_leg: int = -1
var _b_l_hand: int = -1
var _b_r_hand: int = -1
var _tripo_scale: float = 1.22
var _tripo_rest_hip_xz: Vector2 = Vector2.ZERO
var _tripo_rest_hip_y: float = 0.537


func get_match_rating(won_match := false, clean_sheet := false) -> float:
	var r := 6.2
	r += float(match_goals) * 1.15
	r += float(match_assists) * 0.72
	r += minf(0.85, float(match_shots) * 0.14)
	r += minf(0.90, float(match_tackles) * 0.24)
	r += minf(1.80, float(match_saves) * 0.45)
	r += minf(0.65, float(match_passes) * 0.04)
	if won_match:
		r += 0.35
	if clean_sheet and (is_goalkeeper or tactical_role in ["CB", "LB", "RB", "CDM"]):
		r += 0.55
	r -= float(yellow_cards) * 0.35
	if is_sent_off:
		r -= 1.45
	return clampf(snappedf(r, 0.1), 4.0, 10.0)


func setup_character(
	p_team: int,
	p_gk: bool,
	p_info: Dictionary,
	primary_col: Color,
	secondary_col: Color,
	pattern: int,
	p_role := "CM",
	p_club_id := ""
) -> void:
	team_id = p_team
	club_id = p_club_id
	is_goalkeeper = p_gk
	tactical_role = p_role
	player_id = str(p_info.get("id", ""))
	player_name = str(p_info.get("name", "Jugador"))
	jersey_number = int(p_info.get("number", 9))
	ovr = int(p_info.get("ovr", 75))
	stamina = 1.0
	yellow_cards = 0
	is_sent_off = false
	move_speed = 9.5 + float(ovr - 65) * 0.085
	sprint_speed = move_speed * 1.34
	_idle_phase = randf() * TAU
	_celeb_style = jersey_number % 5

	var kit_primary := primary_col
	var kit_secondary := secondary_col
	if is_goalkeeper:
		kit_primary = Color(0.96, 0.78, 0.10) if team_id == 0 else Color(0.10, 0.82, 0.68)
		kit_secondary = Color(0.10, 0.13, 0.18)

	var skin_idx: int = int(p_info.get("skin", 1))
	var skin: Color = SKIN_TONES[skin_idx % SKIN_TONES.size()]
	var hair_col: Color = HAIR_COLORS[int(p_info.get("hair_color", 0)) % HAIR_COLORS.size()]
	var hair_style: int = int(p_info.get("hair_style", 0)) % 7
	var boot_col: Color = BOOT_COLORS[(jersey_number + skin_idx) % BOOT_COLORS.size()]
	var glove_col: Color = GLOVE_COLORS[(team_id + jersey_number) % GLOVE_COLORS.size()]

	facing_dir = Vector3(1.0 if team_id == 0 else -1.0, 0.0, 0.0)
	if not _glb_checked:
		_glb_checked = true
		if ResourceLoader.exists(GK_GLB_MODEL_PATH):
			_gk_glb_scene = load(GK_GLB_MODEL_PATH) as PackedScene
		if ResourceLoader.exists(PRO_GLB_MODEL_PATH):
			_pro_glb_scene = load(PRO_GLB_MODEL_PATH) as PackedScene
		if ResourceLoader.exists(GLB_MODEL_PATH):
			_glb_scene = load(GLB_MODEL_PATH) as PackedScene

	if (is_goalkeeper and _gk_glb_scene != null) or (not is_goalkeeper and _pro_glb_scene != null) or _glb_scene != null:
		_build_glb_character(kit_primary, kit_secondary, pattern, skin_idx, boot_col)
	else:
		_build_athletic_mesh(kit_primary, kit_secondary, pattern, skin, hair_col, hair_style, boot_col, glove_col)
	if _visual_root != null:
		_visual_root.rotation.y = atan2(facing_dir.x, facing_dir.z)


func apply_substitution(new_info: Dictionary) -> void:
	player_id = str(new_info.get("id", ""))
	player_name = str(new_info.get("name", "Suplente"))
	jersey_number = int(new_info.get("number", 16))
	ovr = int(new_info.get("ovr", 74))
	stamina = 1.0
	yellow_cards = 0
	move_speed = 9.5 + float(ovr - 65) * 0.085
	sprint_speed = move_speed * 1.34
	_refresh_back_labels()


func _refresh_back_labels() -> void:
	if _front_num_lbl != null:
		_front_num_lbl.text = str(jersey_number)
	if _back_num_lbl != null:
		_back_num_lbl.text = str(jersey_number)
	if _back_name_lbl != null:
		var parts := player_name.split(" ")
		var surname := parts[parts.size() - 1] if parts.size() > 1 else player_name
		_back_name_lbl.text = surname.to_upper().left(11)


func get_effective_move_speed() -> float:
	var fatigue_mult := lerpf(0.76, 1.0, clampf(stamina, 0.0, 1.0))
	return move_speed * fatigue_mult


func get_effective_sprint_speed() -> float:
	var fatigue_mult := lerpf(0.72, 1.0, clampf(stamina, 0.0, 1.0))
	return sprint_speed * fatigue_mult


func _make_stylized_mat(col: Color, rough := 0.56, unshaded := false, rim := 0.16) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	else:
		m.diffuse_mode = BaseMaterial3D.DIFFUSE_BURLEY
		m.rim_enabled = rim > 0.0
		m.rim = rim
		m.rim_tint = 0.25
	return m


static func _get_jersey_texture(primary: Color, secondary: Color, pattern: int, is_gk: bool) -> ImageTexture:
	var key := "ath_%s_%s_%d_%d" % [primary.to_html(false), secondary.to_html(false), pattern % 5, 1 if is_gk else 0]
	if _kit_tex_cache.has(key):
		return _kit_tex_cache[key]

	var w := 128
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(primary)

	var p_type := 4 if is_gk else (pattern % 5)
	for y in range(h):
		for x in range(w):
			var c := primary
			if p_type == 0: # Crisp vertical stripes
				if (int(x / 16) % 2) == 1:
					c = secondary
			elif p_type == 1: # Diagonal sash
				var diag := (x + y) % 128
				if diag >= 50 and diag <= 74:
					c = secondary
			elif p_type == 2: # Chest horizontal band
				if y >= 42 and y <= 76:
					c = secondary
			elif p_type == 3: # Half split
				if x >= 64:
					c = secondary
			else: # Modern shoulder yoke + side mesh panels
				if y < 22 or (x < 10 or x > 117):
					c = secondary

			# Subtle athletic fabric micro-weave + side seam shading
			var weave := 0.03 if ((x + y) % 4 == 0) else (-0.02 if ((x - y) % 4 == 0) else 0.0)
			if weave > 0.0:
				c = c.lightened(weave)
			elif weave < 0.0:
				c = c.darkened(-weave)

			# Collar trim & bottom hem
			if y <= 9:
				c = secondary.lightened(0.10)
			elif y >= 119:
				c = secondary.darkened(0.08)
			img.set_pixel(x, y, c)

	var tex := ImageTexture.create_from_image(img)
	_kit_tex_cache[key] = tex
	return tex


func _build_ground_indicators() -> void:
	_shadow_disc = MeshInstance3D.new()
	var shad_mesh := CylinderMesh.new()
	shad_mesh.top_radius = 0.56
	shad_mesh.bottom_radius = 0.56
	shad_mesh.height = 0.016
	shad_mesh.radial_segments = 16
	_shadow_disc.mesh = shad_mesh
	var shad_mat := StandardMaterial3D.new()
	shad_mat.albedo_color = Color(0.01, 0.04, 0.02, 0.26)
	shad_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shad_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_shadow_disc.material_override = shad_mat
	_shadow_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shadow_disc.position = Vector3(0, 0.020, 0)
	add_child(_shadow_disc)

	_select_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.62
	torus.outer_radius = 0.78
	torus.rings = 18
	torus.ring_segments = 8
	_select_ring.mesh = torus
	_select_ring.material_override = _make_stylized_mat(Color(0.08, 0.96, 0.54), 0.2, true, 0.0)
	_select_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_select_ring.position = Vector3(0, 0.045, 0)
	_select_ring.visible = false
	add_child(_select_ring)

	_select_arrow = MeshInstance3D.new()
	var arrow_m := PrismMesh.new()
	arrow_m.size = Vector3(0.38, 0.42, 0.14)
	_select_arrow.mesh = arrow_m
	_select_arrow.material_override = _make_stylized_mat(Color(0.10, 0.98, 0.56), 0.2, true, 0.0)
	_select_arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_select_arrow.rotation_degrees = Vector3(0, 0, 180)
	_select_arrow.position = Vector3(0, 2.52, 0)
	_select_arrow.visible = false
	add_child(_select_arrow)

	_target_ring = MeshInstance3D.new()
	var t2 := TorusMesh.new()
	t2.inner_radius = 0.58
	t2.outer_radius = 0.72
	t2.rings = 16
	t2.ring_segments = 8
	_target_ring.mesh = t2
	_target_ring.material_override = _make_stylized_mat(Color(0.22, 0.82, 1.0), 0.2, true, 0.0)
	_target_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_target_ring.position = Vector3(0, 0.045, 0)
	_target_ring.visible = false
	add_child(_target_ring)

	_press_ring = MeshInstance3D.new()
	var t3 := TorusMesh.new()
	t3.inner_radius = 0.60
	t3.outer_radius = 0.76
	t3.rings = 16
	t3.ring_segments = 8
	_press_ring.mesh = t3
	_press_ring.material_override = _make_stylized_mat(Color(0.98, 0.56, 0.14), 0.2, true, 0.0)
	_press_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_press_ring.position = Vector3(0, 0.045, 0)
	_press_ring.visible = false
	add_child(_press_ring)


func _build_glb_character(
	primary: Color,
	secondary: Color,
	pattern: int,
	skin_idx: int,
	boot_col: Color
) -> void:
	_use_glb_rig = true
	_visual_root = Node3D.new()
	add_child(_visual_root)
	_build_ground_indicators()

	_body_pivot = Node3D.new()
	_visual_root.add_child(_body_pivot)

	var chosen_sc: PackedScene = _glb_scene
	_is_tripo_rig = false
	if is_goalkeeper and _gk_glb_scene != null:
		chosen_sc = _gk_glb_scene
		_is_tripo_rig = true
	elif not is_goalkeeper and _pro_glb_scene != null:
		chosen_sc = _pro_glb_scene
		_is_tripo_rig = true

	var rig_inst := chosen_sc.instantiate() as Node3D
	rig_inst.scale = Vector3(1.22, 1.18, 1.24) if _is_tripo_rig else Vector3(1.16, 1.16, 1.16)
	_body_pivot.add_child(rig_inst)

	_skel = rig_inst.find_child("Skeleton3D", true, false) as Skeleton3D
	_anim_player = rig_inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var mesh_inst: MeshInstance3D = rig_inst.find_child("char1", true, false) as MeshInstance3D
	if mesh_inst == null:
		var all_m := rig_inst.find_children("*", "MeshInstance3D", true, false)
		if not all_m.is_empty():
			mesh_inst = all_m[0] as MeshInstance3D

	# Apply club-accurate kit materials (1-surface Tripo baked mesh OR 5-surface legacy mesh)
	_main_mesh_inst = mesh_inst
	if mesh_inst != null and mesh_inst.mesh != null:
		var gfx_q := str(GameData.user_settings.get("gfx_quality", "medio"))
		mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if gfx_q == "bajo" else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var surf_cnt := mesh_inst.get_surface_override_material_count()
		if _is_tripo_rig and surf_cnt == 1:
			var orig_tripo := mesh_inst.mesh.surface_get_material(0)
			if orig_tripo is StandardMaterial3D:
				var tm := (orig_tripo as StandardMaterial3D).duplicate() as StandardMaterial3D
				var tint_base := primary.lerp(Color.WHITE, 0.34)
				if is_goalkeeper:
					tint_base = Color(0.18, 0.88, 0.56).lerp(Color.WHITE, 0.25) if team_id == 0 else Color(0.96, 0.78, 0.16).lerp(Color.WHITE, 0.25)
				tm.albedo_color = tint_base
				tm.roughness = 0.72
				tm.metallic = 0.0
				tm.rim_enabled = true
				tm.rim = 0.20
				tm.rim_tint = 0.30
				tm.cull_mode = BaseMaterial3D.CULL_DISABLED
				tm.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
				mesh_inst.set_surface_override_material(0, tm)
		elif surf_cnt > 0:
			if _is_tripo_rig:
				# Clean matte skin tone with subtle Fresnel rim & sweat-ready roughness
				var clean_skin := StandardMaterial3D.new()
				var name_hash: int = absi(player_name.hash())
				clean_skin.albedo_color = SKIN_TONES[(skin_idx + name_hash) % SKIN_TONES.size()]
				clean_skin.roughness = 0.62
				clean_skin.metallic = 0.0
				clean_skin.diffuse_mode = BaseMaterial3D.DIFFUSE_BURLEY
				clean_skin.rim_enabled = true
				clean_skin.rim = 0.22
				clean_skin.rim_tint = 0.28
				clean_skin.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
				clean_skin.cull_mode = BaseMaterial3D.CULL_BACK
				_skin_mat_ref = clean_skin
				mesh_inst.set_surface_override_material(0, clean_skin)
			else:
				var orig_m := mesh_inst.mesh.surface_get_material(0)
				if orig_m is StandardMaterial3D:
					var skin_m := (orig_m as StandardMaterial3D).duplicate() as StandardMaterial3D
					skin_m.albedo_color = SKIN_MOD_TINTS[skin_idx % SKIN_MOD_TINTS.size()]
					skin_m.roughness = 0.62
					_skin_mat_ref = skin_m
					mesh_inst.set_surface_override_material(0, skin_m)
		# Apply Shop equipped kit override for user's home outfield team if equipped
		var eff_primary := primary
		var eff_secondary := secondary
		var eff_pattern := pattern
		var shop_shorts_override: Color = Color(0, 0, 0, 0)
		if team_id == 0 and not is_goalkeeper and ResourceLoader.exists("res://scripts/data/shop_data.gd"):
			var sd_k := load("res://scripts/data/shop_data.gd")
			if sd_k != null and sd_k.has_method("get_equipped_kit_override"):
				var ov: Dictionary = sd_k.get_equipped_kit_override()
				if not ov.is_empty():
					eff_primary = ov["primary"]
					eff_secondary = ov["secondary"]
					eff_pattern = int(ov["pattern"])
					shop_shorts_override = ov["shorts"]

		# Distinct Home vs Away goalkeeper palette so keepers never wear the same color
		var gk_primary := Color(0.12, 0.80, 0.44) if team_id == 0 else Color(0.95, 0.56, 0.08)
		var gk_secondary := Color(0.06, 0.24, 0.16) if team_id == 0 else Color(0.18, 0.12, 0.06)

		# Surface 1: Patterned club jersey (fabric weave, crest, sponsor, captain armband, sweat/rain, rim)
		if surf_cnt > 1:
			var j_prim := gk_primary if is_goalkeeper else eff_primary
			var j_sec := gk_secondary if is_goalkeeper else eff_secondary
			var j_pat := 4 if is_goalkeeper else (eff_pattern % 5)
			if _is_tripo_rig:
				_jersey_shader_mat = _make_tripo_jersey_shader_mat(j_prim, j_sec, j_pat, _wetness, is_captain)
				mesh_inst.set_surface_override_material(1, _jersey_shader_mat)
			else:
				var mat_jersey := StandardMaterial3D.new()
				mat_jersey.albedo_color = j_prim
				mat_jersey.roughness = 0.80
				mat_jersey.metallic = 0.0
				mat_jersey.rim_enabled = true
				mat_jersey.rim = 0.20
				mat_jersey.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
				mat_jersey.vertex_color_use_as_albedo = false
				mat_jersey.cull_mode = BaseMaterial3D.CULL_BACK
				mat_jersey.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
				mesh_inst.set_surface_override_material(1, mat_jersey)
		# Surface 2: Shorts (authentic club shorts color or Shop kit override, subtle rim)
		if surf_cnt > 2:
			var shorts_col := eff_secondary.darkened(0.06) if eff_secondary.get_luminance() > 0.25 else eff_primary.darkened(0.18)
			if is_goalkeeper:
				shorts_col = Color(0.08, 0.10, 0.14) if team_id == 0 else Color(0.12, 0.10, 0.09)
			elif shop_shorts_override.a > 0.5:
				shorts_col = shop_shorts_override
			elif not club_id.is_empty():
				var _sh_hex := str(GameData.get_club(club_id).get("shorts", ""))
				if not _sh_hex.is_empty():
					shorts_col = Color(_sh_hex)
			var mat_shorts := StandardMaterial3D.new()
			mat_shorts.albedo_color = shorts_col
			mat_shorts.roughness = 0.82
			mat_shorts.metallic = 0.0
			mat_shorts.rim_enabled = true
			mat_shorts.rim = 0.16
			mat_shorts.rim_tint = 0.25
			mat_shorts.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			mat_shorts.vertex_color_use_as_albedo = false
			mat_shorts.cull_mode = BaseMaterial3D.CULL_BACK
			mat_shorts.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
			mesh_inst.set_surface_override_material(2, mat_shorts)
		# Surface 3: High socks (smooth matte, matching team or distinct GK color)
		if surf_cnt > 3:
			var sock_col := (gk_primary.darkened(0.10) if is_goalkeeper else eff_primary)
			var mat_socks := StandardMaterial3D.new()
			mat_socks.albedo_color = sock_col
			mat_socks.roughness = 0.84
			mat_socks.metallic = 0.0
			mat_socks.rim_enabled = true
			mat_socks.rim = 0.14
			mat_socks.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			mat_socks.vertex_color_use_as_albedo = false
			mat_socks.cull_mode = BaseMaterial3D.CULL_BACK
			mat_socks.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
			mesh_inst.set_surface_override_material(3, mat_socks)
		# Surface 4: Modern cleats (equipped Shop boots on user's home team!)
		if surf_cnt > 4:
			var final_boot_col := boot_col
			if team_id == 0 and ResourceLoader.exists("res://scripts/data/shop_data.gd"):
				var sd_b := load("res://scripts/data/shop_data.gd")
				if sd_b != null:
					var eq_b: Color = sd_b.get_equipped_boot_color()
					if eq_b.a > 0.5:
						final_boot_col = eq_b
			var mat_boots := _make_stylized_mat(final_boot_col, 0.26, false, 0.18)
			mat_boots.metallic = 0.16
			mesh_inst.set_surface_override_material(4, mat_boots)
		# Surface 5: Real mesh hair with richer natural variety
		if surf_cnt > 5:
			var mat_hair := StandardMaterial3D.new()
			var h_hash: int = absi(player_name.hash() + jersey_number * 7)
			mat_hair.albedo_color = HAIR_COLORS[(h_hash + skin_idx) % HAIR_COLORS.size()]
			mat_hair.roughness = 0.78
			mat_hair.metallic = 0.04
			mat_hair.rim_enabled = true
			mat_hair.rim = 0.18
			mat_hair.rim_tint = 0.35
			mat_hair.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			mat_hair.cull_mode = BaseMaterial3D.CULL_BACK
			mesh_inst.set_surface_override_material(5, mat_hair)

	# Cache bone indices (supports both Tripo 78-bone & Mixamo 24-bone rigs)
	if _skel != null:
		if _is_tripo_rig:
			_b_boneroot = _skel.find_bone("BoneRoot")
			_b_hips = _skel.find_bone("Hip")
			_b_spine = _skel.find_bone("Spine02")
			_b_spine01 = _skel.find_bone("Spine01")
			_b_head = _skel.find_bone("Head")
			_b_neck = _skel.find_bone("NeckTwist01")
			_b_l_arm = _skel.find_bone("L_Upperarm")
			_b_l_fore = _skel.find_bone("L_Forearm")
			_b_r_arm = _skel.find_bone("R_Upperarm")
			_b_r_fore = _skel.find_bone("R_Forearm")
			_b_l_upleg = _skel.find_bone("L_Thigh")
			_b_l_leg = _skel.find_bone("L_Calf")
			_b_r_upleg = _skel.find_bone("R_Thigh")
			_b_r_leg = _skel.find_bone("R_Calf")
			if _b_hips >= 0:
				var hip_gr := _skel.get_bone_global_rest(_b_hips).origin
				_tripo_rest_hip_xz = Vector2(hip_gr.x, hip_gr.z)
				_tripo_rest_hip_y = hip_gr.y
		else:
			_b_hips = _skel.find_bone("Hips")
			_b_spine = _skel.find_bone("Spine")
			_b_spine01 = _skel.find_bone("Spine01")
			_b_head = _skel.find_bone("Head")
			_b_l_arm = _skel.find_bone("LeftArm")
			_b_l_fore = _skel.find_bone("LeftForeArm")
			_b_r_arm = _skel.find_bone("RightArm")
			_b_r_fore = _skel.find_bone("RightForeArm")
			_b_l_upleg = _skel.find_bone("LeftUpLeg")
			_b_l_leg = _skel.find_bone("LeftLeg")
			_b_r_upleg = _skel.find_bone("RightUpLeg")
			_b_r_leg = _skel.find_bone("RightLeg")

		var num_col := Color(0.98, 0.99, 1.0) if primary.get_luminance() < 0.56 else Color(0.08, 0.11, 0.17)
		if _is_tripo_rig:
			# Mount on _dorsal_root so we track vertical jump delta & hide cleanly during Barrida slides!
			_dorsal_root = Node3D.new()
			_body_pivot.add_child(_dorsal_root)
			_back_num_lbl = Label3D.new()
			_back_num_lbl.font_size = 46
			_back_num_lbl.outline_size = 4
			_back_num_lbl.modulate = num_col
			_back_num_lbl.pixel_size = 0.0020
			_back_num_lbl.position = Vector3(0.0, 1.44, -0.22)
			_back_num_lbl.rotation_degrees = Vector3(0, 180, 0)
			_dorsal_root.add_child(_back_num_lbl)

			_back_name_lbl = Label3D.new()
			_back_name_lbl.font_size = 22
			_back_name_lbl.outline_size = 3
			_back_name_lbl.modulate = num_col
			_back_name_lbl.pixel_size = 0.0014
			_back_name_lbl.position = Vector3(0.0, 1.56, -0.22)
			_back_name_lbl.rotation_degrees = Vector3(0, 180, 0)
			_dorsal_root.add_child(_back_name_lbl)
		else:
			var spine_att := BoneAttachment3D.new()
			spine_att.bone_name = "Spine"
			_skel.add_child(spine_att)
			var decal_root := Node3D.new()
			decal_root.scale = Vector3(100.0, 100.0, 100.0)
			spine_att.add_child(decal_root)

			_back_num_lbl = Label3D.new()
			_back_num_lbl.font_size = 64
			_back_num_lbl.outline_size = 6
			_back_num_lbl.modulate = num_col
			_back_num_lbl.pixel_size = 0.0032
			_back_num_lbl.position = Vector3(0.0, -0.09, -0.158)
			_back_num_lbl.rotation_degrees = Vector3(0, 180, 0)
			decal_root.add_child(_back_num_lbl)

			_back_name_lbl = Label3D.new()
			_back_name_lbl.font_size = 26
			_back_name_lbl.outline_size = 4
			_back_name_lbl.modulate = num_col
			_back_name_lbl.pixel_size = 0.0021
			_back_name_lbl.position = Vector3(0.0, 0.04, -0.158)
			_back_name_lbl.rotation_degrees = Vector3(0, 180, 0)
			decal_root.add_child(_back_name_lbl)
		_refresh_back_labels()

	# Configure native run/walk/idle loops & cleanly sliced action clips
	if _is_tripo_rig and _skel != null:
		_b_l_hand = _skel.find_bone("L_Hand")
		_b_r_hand = _skel.find_bone("R_Hand")
	if _anim_player != null:
		_anim_player.callback_mode_process = AnimationPlayer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		if _is_tripo_rig:
			_install_tripo_clean_library(_anim_player, is_goalkeeper)
			var start_clip := "idle" if _anim_player.has_animation("idle") else "walk"
			_anim_player.play(start_clip)
			_anim_player.seek(fmod(float(jersey_number) * 0.37, 2.5), true)
			_current_anim = start_clip
		else:
			for aname in ["run", "walk", "idle"]:
				if _anim_player.has_animation(aname):
					var anim := _anim_player.get_animation(aname)
					if anim != null:
						anim.loop_mode = Animation.LOOP_LINEAR
			if _anim_player.has_animation("walk"):
				_anim_player.play("walk")
				_anim_player.seek(0.0, true)
				_current_anim = "walk"


static func _make_tripo_jersey_shader_mat(primary: Color, secondary: Color, pattern: int, wetness := 0.0, captain := false) -> ShaderMaterial:
	if _tripo_jersey_shader == null:
		_tripo_jersey_shader = Shader.new()
		_tripo_jersey_shader.code = """
shader_type spatial;
render_mode cull_back, depth_draw_opaque;
uniform vec4 col_primary : source_color = vec4(0.8, 0.1, 0.1, 1.0);
uniform vec4 col_secondary : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform int pattern_id = 0;
uniform float wetness = 0.0;
uniform float is_captain = 0.0;
varying vec3 v_pos;
void vertex() {
	v_pos = VERTEX;
}
void fragment() {
	float x = v_pos.x;
	float y = v_pos.y;
	float z = v_pos.z;
	float m = 0.0;
	if (pattern_id == 0) {
		// Crisp vertical stripes
		m = step(0.0, sin(x * 34.0));
	} else if (pattern_id == 1) {
		// Classic diagonal sash
		float d = abs(x + (y - 1.32) * 0.72);
		m = 1.0 - smoothstep(0.055, 0.072, d);
	} else if (pattern_id == 2) {
		// Horizontal chest band
		float band = abs(y - 1.31);
		m = 1.0 - smoothstep(0.075, 0.090, band);
	} else if (pattern_id == 3) {
		// Half-and-half vertical split
		m = smoothstep(-0.008, 0.008, x);
	} else {
		// Modern shoulder yoke & sleeve contrast
		float yoke = smoothstep(1.44, 1.47, y);
		float sides = smoothstep(0.18, 0.21, abs(x));
		m = max(yoke, sides * 0.85);
	}
	// Contrasting collar, bottom hem & sleeve cuffs
	float collar = smoothstep(1.515, 1.542, y);
	float cuff = step(0.28, abs(x)) * smoothstep(1.27, 1.245, y);
	m = max(m, max(collar, cuff * 0.92));

	vec3 col = mix(col_primary.rgb, col_secondary.rgb, clamp(m, 0.0, 1.0));

	// Micro athletic fabric weave & subtle mesh panel relief
	float weave = sin((x + y) * 260.0) * sin((x - y) * 260.0);
	col *= (1.0 + weave * 0.028);

	// Front club crest on left chest (z > 0.06, x around +0.078, y around 1.385)
	if (z > 0.05) {
		vec2 crest_uv = vec2((x - 0.078) / 0.024, (y - 1.385) / 0.028);
		float crest_d = length(crest_uv);
		if (crest_d < 1.0) {
			vec3 crest_border = vec3(0.96, 0.82, 0.28);
			vec3 crest_core = mix(col_secondary.rgb, col_primary.rgb, 0.45);
			col = mix(crest_core, crest_border, smoothstep(0.68, 0.92, crest_d));
		}
		// Clean sponsor emblem bar on front chest
		float sp_x = abs(x);
		float sp_y = abs(y - 1.265);
		if (sp_x < 0.095 && sp_y < 0.022) {
			float sp_bar = smoothstep(0.022, 0.015, sp_y) * smoothstep(0.095, 0.085, sp_x);
			float lum = dot(col, vec3(0.299, 0.587, 0.114));
			vec3 sp_col = lum > 0.55 ? vec3(0.08, 0.10, 0.16) : vec3(0.96, 0.98, 1.0);
			float stripe_cut = step(0.005, abs(y - 1.265));
			col = mix(col, sp_col, sp_bar * (0.45 + 0.45 * stripe_cut));
		}
	}

	// Captain armband on left sleeve
	if (is_captain > 0.5 && x > 0.21 && x < 0.36 && y > 1.30 && y < 1.375) {
		vec3 cap_col = vec3(0.98, 0.82, 0.12);
		float cap_stripe = 1.0 - smoothstep(0.006, 0.012, abs(y - 1.337));
		col = mix(cap_col, vec3(0.10, 0.12, 0.16), cap_stripe * 0.85);
	}

	// Rain / sweat darkening & specular sheen
	float wet = clamp(wetness, 0.0, 1.0);
	col *= mix(1.0, 0.82, wet);

	// Soft Fresnel rim to pop players cleanly against turf
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float rim = pow(1.0 - ndv, 3.0) * 0.22;
	EMISSION = mix(col, vec3(0.85, 0.94, 1.0), 0.35) * rim;

	ALBEDO = col;
	ROUGHNESS = clamp(mix(0.82, 0.32, wet) - weave * 0.03, 0.22, 0.94);
	SPECULAR = mix(0.32, 0.72, wet);
	METALLIC = 0.0;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = _tripo_jersey_shader
	mat.set_shader_parameter("col_primary", primary)
	mat.set_shader_parameter("col_secondary", secondary)
	mat.set_shader_parameter("pattern_id", pattern % 5)
	mat.set_shader_parameter("wetness", clampf(wetness, 0.0, 1.0))
	mat.set_shader_parameter("is_captain", 1.0 if captain else 0.0)
	return mat


func set_captain(cap: bool) -> void:
	is_captain = cap
	if _jersey_shader_mat != null:
		_jersey_shader_mat.set_shader_parameter("is_captain", 1.0 if cap else 0.0)


func set_wetness(w: float) -> void:
	_wetness = clampf(w, 0.0, 1.0)
	if _jersey_shader_mat != null:
		_jersey_shader_mat.set_shader_parameter("wetness", _wetness)
	if _skin_mat_ref != null:
		_skin_mat_ref.roughness = lerpf(0.62, 0.28, _wetness)
		_skin_mat_ref.metallic_specular = lerpf(0.35, 0.72, _wetness)


func apply_distance_lod(cam_dist: float, gfx_q: String) -> void:
	if _dorsal_root != null:
		_dorsal_root.visible = (cam_dist < (42.0 if gfx_q == "bajo" else 68.0)) and not is_sliding()
	if _main_mesh_inst != null:
		if gfx_q == "bajo":
			_main_mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			var max_sh := 48.0 if gfx_q == "medio" else 92.0
			_main_mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cam_dist <= max_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _slice_tripo_anim(src: Animation, t_start: float, t_end: float, loop_m: Animation.LoopMode) -> Animation:
	var dst := Animation.new()
	var dur := maxf(0.05, t_end - t_start)
	dst.length = dur
	dst.loop_mode = loop_m
	dst.step = src.step
	var tc := src.get_track_count()
	for ti in range(tc):
		var ttype := src.track_get_type(ti)
		if ttype != Animation.TYPE_POSITION_3D and ttype != Animation.TYPE_ROTATION_3D and ttype != Animation.TYPE_SCALE_3D:
			continue
		var nt := dst.add_track(ttype)
		dst.track_set_path(nt, src.track_get_path(ti))
		dst.track_set_interpolation_type(nt, src.track_get_interpolation_type(ti))
		dst.track_set_interpolation_loop_wrap(nt, loop_m != Animation.LOOP_NONE)
		var kc := src.track_get_key_count(ti)
		if ttype == Animation.TYPE_POSITION_3D:
			dst.position_track_insert_key(nt, 0.0, src.position_track_interpolate(ti, t_start))
			for ki in range(kc):
				var kt := src.track_get_key_time(ti, ki)
				if kt > t_start + 0.002 and kt < t_end - 0.002:
					dst.position_track_insert_key(nt, kt - t_start, src.track_get_key_value(ti, ki))
			dst.position_track_insert_key(nt, dur, src.position_track_interpolate(ti, t_end))
		elif ttype == Animation.TYPE_ROTATION_3D:
			dst.rotation_track_insert_key(nt, 0.0, src.rotation_track_interpolate(ti, t_start))
			for ki in range(kc):
				var kt := src.track_get_key_time(ti, ki)
				if kt > t_start + 0.002 and kt < t_end - 0.002:
					dst.rotation_track_insert_key(nt, kt - t_start, src.track_get_key_value(ti, ki))
			dst.rotation_track_insert_key(nt, dur, src.rotation_track_interpolate(ti, t_end))
		elif ttype == Animation.TYPE_SCALE_3D:
			dst.scale_track_insert_key(nt, 0.0, src.scale_track_interpolate(ti, t_start))
			for ki in range(kc):
				var kt := src.track_get_key_time(ti, ki)
				if kt > t_start + 0.002 and kt < t_end - 0.002:
					dst.scale_track_insert_key(nt, kt - t_start, src.track_get_key_value(ti, ki))
			dst.scale_track_insert_key(nt, dur, src.scale_track_interpolate(ti, t_end))
	return dst


static func _install_tripo_clean_library(ap: AnimationPlayer, for_gk: bool) -> void:
	var cached: AnimationLibrary = _tripo_gk_lib if for_gk else _tripo_outfield_lib
	if cached == null:
		var lib := AnimationLibrary.new()
		# 1. Calm centered idle (0.00..3.40s ping-pong, eliminates 15.33s sideways drift)
		if ap.has_animation("idle"):
			lib.add_animation("idle", _slice_tripo_anim(ap.get_animation("idle"), 0.0, 3.40, Animation.LOOP_PINGPONG))
		# 2. Seamless full walk cycle (0.00..2.333s)
		if ap.has_animation("walk"):
			var w_src := ap.get_animation("walk")
			lib.add_animation("walk", _slice_tripo_anim(w_src, 0.0, w_src.length, Animation.LOOP_LINEAR))
		# 3. Seamless 1-stride run cycle (0.625..1.250s where start/end poses match < 0.02!)
		if ap.has_animation("run"):
			var r_src := ap.get_animation("run")
			lib.add_animation("run", _slice_tripo_anim(r_src, 0.625, r_src.length, Animation.LOOP_LINEAR))
		elif lib.has_animation("walk"):
			lib.add_animation("run", lib.get_animation("walk"))
		# 4. Crisp trimmed kick clips from the 11.0s football_pass timeline
		if ap.has_animation("football_pass"):
			var fp := ap.get_animation("football_pass")
			lib.add_animation("kick_pass", _slice_tripo_anim(fp, 0.42, 1.12, Animation.LOOP_NONE))
			lib.add_animation("kick_shot", _slice_tripo_anim(fp, 6.80, 7.62, Animation.LOOP_NONE))
			lib.add_animation("standing_tackle", _slice_tripo_anim(fp, 0.45, 1.05, Animation.LOOP_NONE))
			lib.add_animation("football_pass", lib.get_animation("kick_pass"))
		# 5. Forward-facing protest gesture (0.40..1.85s, skips 90-degree torso twist)
		if ap.has_animation("complain_02"):
			lib.add_animation("complain_02", _slice_tripo_anim(ap.get_animation("complain_02"), 0.40, 1.85, Animation.LOOP_PINGPONG))
		# 6. Custom action clips (RemateCabeza trimmed for immediate takeoff, Barrida & SaqueBanda intact)
		if ap.has_animation("RemateCabeza"):
			lib.add_animation("RemateCabeza", _slice_tripo_anim(ap.get_animation("RemateCabeza"), 0.22, 1.18, Animation.LOOP_NONE))
		if ap.has_animation("Barrida"):
			var b_anim := ap.get_animation("Barrida").duplicate() as Animation
			b_anim.loop_mode = Animation.LOOP_NONE
			lib.add_animation("Barrida", b_anim)
		if ap.has_animation("SaqueBanda"):
			var s_anim := ap.get_animation("SaqueBanda").duplicate() as Animation
			s_anim.loop_mode = Animation.LOOP_NONE
			lib.add_animation("SaqueBanda", s_anim)
		# 7. Goalkeeper save (0.62..1.48s, skips 0.62s jog lead-in) & jump catch (0.42..1.72s)
		if ap.has_animation("football_save"):
			lib.add_animation("gk_save", _slice_tripo_anim(ap.get_animation("football_save"), 0.62, 1.48, Animation.LOOP_NONE))
			lib.add_animation("football_save", lib.get_animation("gk_save"))
		if ap.has_animation("football_catch"):
			lib.add_animation("gk_catch", _slice_tripo_anim(ap.get_animation("football_catch"), 0.42, 1.72, Animation.LOOP_NONE))
			lib.add_animation("football_catch", lib.get_animation("gk_catch"))
		if for_gk:
			_tripo_gk_lib = lib
		else:
			_tripo_outfield_lib = lib
		cached = lib
	if ap.has_animation_library(""):
		ap.remove_animation_library("")
	ap.add_animation_library("", cached)


func _build_athletic_mesh(
	primary: Color,
	secondary: Color,
	pattern: int,
	skin: Color,
	hair_col: Color,
	hair_style: int,
	boot_col: Color,
	glove_col: Color
) -> void:
	_visual_root = Node3D.new()
	add_child(_visual_root)

	# Grounded contact shadow disc
	_shadow_disc = MeshInstance3D.new()
	var shad_mesh := CylinderMesh.new()
	shad_mesh.top_radius = 0.56
	shad_mesh.bottom_radius = 0.56
	shad_mesh.height = 0.016
	shad_mesh.radial_segments = 16
	_shadow_disc.mesh = shad_mesh
	var shad_mat := StandardMaterial3D.new()
	shad_mat.albedo_color = Color(0.01, 0.04, 0.02, 0.48)
	shad_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shad_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_shadow_disc.material_override = shad_mat
	_shadow_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shadow_disc.position = Vector3(0, 0.020, 0)
	add_child(_shadow_disc)

	# Active player selection ring + overhead floating arrow
	_select_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.62
	torus.outer_radius = 0.78
	torus.rings = 18
	torus.ring_segments = 8
	_select_ring.mesh = torus
	_select_ring.material_override = _make_stylized_mat(Color(0.08, 0.96, 0.54), 0.2, true, 0.0)
	_select_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_select_ring.position = Vector3(0, 0.045, 0)
	_select_ring.visible = false
	add_child(_select_ring)

	_select_arrow = MeshInstance3D.new()
	var arrow_m := PrismMesh.new()
	arrow_m.size = Vector3(0.38, 0.42, 0.14)
	_select_arrow.mesh = arrow_m
	_select_arrow.material_override = _make_stylized_mat(Color(0.10, 0.98, 0.56), 0.2, true, 0.0)
	_select_arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_select_arrow.rotation_degrees = Vector3(0, 0, 180)
	_select_arrow.position = Vector3(0, 2.48, 0)
	_select_arrow.visible = false
	add_child(_select_arrow)

	# Pass target indicator ring
	_target_ring = MeshInstance3D.new()
	var t2 := TorusMesh.new()
	t2.inner_radius = 0.58
	t2.outer_radius = 0.72
	t2.rings = 16
	t2.ring_segments = 8
	_target_ring.mesh = t2
	_target_ring.material_override = _make_stylized_mat(Color(0.22, 0.82, 1.0), 0.2, true, 0.0)
	_target_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_target_ring.position = Vector3(0, 0.045, 0)
	_target_ring.visible = false
	add_child(_target_ring)

	# Secondary-press (2nd defender) indicator ring
	_press_ring = MeshInstance3D.new()
	var t3 := TorusMesh.new()
	t3.inner_radius = 0.60
	t3.outer_radius = 0.76
	t3.rings = 16
	t3.ring_segments = 8
	_press_ring.mesh = t3
	_press_ring.material_override = _make_stylized_mat(Color(0.98, 0.56, 0.14), 0.2, true, 0.0)
	_press_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_press_ring.position = Vector3(0, 0.045, 0)
	_press_ring.visible = false
	add_child(_press_ring)

	# Realistic athletic materials
	var mat_jersey := _make_stylized_mat(Color.WHITE, 0.68, false, 0.14)
	mat_jersey.albedo_texture = _get_jersey_texture(primary, secondary, pattern, is_goalkeeper)
	var mat_sleeve := _make_stylized_mat(primary, 0.68, false, 0.14)
	var mat_accent := _make_stylized_mat(secondary, 0.62, false, 0.12)
	var shorts_col := secondary.darkened(0.08) if secondary.get_luminance() > 0.25 else primary.darkened(0.20)
	var mat_shorts := _make_stylized_mat(shorts_col, 0.70, false, 0.12)
	var mat_sock := _make_stylized_mat(primary, 0.72, false, 0.10)
	var mat_sock_trim := _make_stylized_mat(secondary, 0.60, false, 0.10)
	var mat_skin := _make_stylized_mat(skin, 0.54, false, 0.18)
	var mat_hair := _make_stylized_mat(hair_col, 0.62, false, 0.14)
	var mat_white := _make_stylized_mat(Color(0.96, 0.97, 0.99), 0.25, false, 0.08)
	var mat_dark := _make_stylized_mat(Color(0.06, 0.07, 0.10), 0.35, false, 0.10)
	var mat_cleat := _make_stylized_mat(boot_col, 0.26, false, 0.22)
	var mat_cleat_trim := _make_stylized_mat(Color.WHITE if boot_col.get_luminance() < 0.5 else Color(0.1, 0.12, 0.18), 0.24, false, 0.20)
	var mat_glove := _make_stylized_mat(glove_col, 0.38, false, 0.20)

	# Body pivot (root of realistic 2.08m athletic rig)
	_body_pivot = Node3D.new()
	_visual_root.add_child(_body_pivot)

	# Athletic Pelvis / Shorts waist
	var pelvis := MeshInstance3D.new()
	var sh_mesh := CylinderMesh.new()
	sh_mesh.top_radius = 0.205
	sh_mesh.bottom_radius = 0.225
	sh_mesh.height = 0.24
	sh_mesh.radial_segments = 16
	pelvis.mesh = sh_mesh
	pelvis.material_override = mat_shorts
	pelvis.position = Vector3(0, 1.03, 0)
	pelvis.scale = Vector3(1.12, 1.0, 0.78)
	_body_pivot.add_child(pelvis)

	# Sculpted V-Taper Athletic Torso
	_torso_pivot = Node3D.new()
	_torso_pivot.position = Vector3(0, 1.13, 0)
	_body_pivot.add_child(_torso_pivot)

	var torso := MeshInstance3D.new()
	var torso_mesh := CylinderMesh.new()
	torso_mesh.top_radius = 0.255
	torso_mesh.bottom_radius = 0.195
	torso_mesh.height = 0.58
	torso_mesh.radial_segments = 18
	torso.mesh = torso_mesh
	torso.material_override = mat_jersey
	torso.position = Vector3(0, 0.29, 0)
	torso.scale = Vector3(1.16, 1.0, 0.72)
	_torso_pivot.add_child(torso)

	# Rounded upper chest / shoulders yoke
	var chest_cap := MeshInstance3D.new()
	var cc_m := SphereMesh.new()
	cc_m.radius = 0.245
	cc_m.height = 0.24
	cc_m.radial_segments = 16
	cc_m.rings = 8
	chest_cap.mesh = cc_m
	chest_cap.material_override = mat_sleeve
	chest_cap.position = Vector3(0, 0.54, 0)
	chest_cap.scale = Vector3(1.22, 0.72, 0.76)
	_torso_pivot.add_child(chest_cap)

	# V-Neck / Crew Collar
	var collar := MeshInstance3D.new()
	var col_m := TorusMesh.new()
	col_m.inner_radius = 0.095
	col_m.outer_radius = 0.135
	col_m.rings = 14
	col_m.ring_segments = 6
	collar.mesh = col_m
	collar.material_override = mat_accent
	collar.position = Vector3(0, 0.58, 0.01)
	collar.scale = Vector3(1.05, 1.0, 0.95)
	_torso_pivot.add_child(collar)

	# Real Club Crest Badge on Left Chest (+Z front)
	if not club_id.is_empty() and club_id != "CUSTOM_00":
		var crest_path := "res://assets/club_crests/%s.png" % club_id
		if ResourceLoader.exists(crest_path):
			var crest_q := MeshInstance3D.new()
			var qm := QuadMesh.new()
			qm.size = Vector2(0.115, 0.115)
			crest_q.mesh = qm
			var cmat := StandardMaterial3D.new()
			cmat.albedo_texture = load(crest_path)
			cmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			cmat.roughness = 0.4
			crest_q.material_override = cmat
			crest_q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			crest_q.position = Vector3(0.125, 0.43, 0.192)
			_torso_pivot.add_child(crest_q)

	# Front Chest Number & Back Jersey Number + Surname
	var num_col := Color(0.07, 0.09, 0.14) if primary.get_luminance() > 0.62 else Color(0.98, 0.99, 1.0)
	var num_out := Color.WHITE if primary.get_luminance() > 0.62 else Color(0.04, 0.06, 0.10)

	_front_num_lbl = Label3D.new()
	_front_num_lbl.pixel_size = 0.0046
	_front_num_lbl.font_size = 32
	_front_num_lbl.modulate = num_col
	_front_num_lbl.outline_modulate = num_out
	_front_num_lbl.outline_size = 6
	_front_num_lbl.position = Vector3(0.0, 0.30, 0.188)
	_torso_pivot.add_child(_front_num_lbl)

	_back_num_lbl = Label3D.new()
	_back_num_lbl.pixel_size = 0.0076
	_back_num_lbl.font_size = 38
	_back_num_lbl.modulate = num_col
	_back_num_lbl.outline_modulate = num_out
	_back_num_lbl.outline_size = 8
	_back_num_lbl.position = Vector3(0.0, 0.28, -0.192)
	_back_num_lbl.rotation_degrees = Vector3(0, 180, 0)
	_torso_pivot.add_child(_back_num_lbl)

	_back_name_lbl = Label3D.new()
	_back_name_lbl.pixel_size = 0.0036
	_back_name_lbl.font_size = 24
	_back_name_lbl.modulate = num_col
	_back_name_lbl.outline_modulate = num_out
	_back_name_lbl.outline_size = 5
	_back_name_lbl.position = Vector3(0.0, 0.48, -0.192)
	_back_name_lbl.rotation_degrees = Vector3(0, 180, 0)
	_torso_pivot.add_child(_back_name_lbl)
	_refresh_back_labels()

	# Articulated Athletic Legs (hip at y=0.98, total leg length = 0.98m down to cleats!)
	var l_leg := _build_articulated_leg(Vector3(-0.135, 0.98, 0), mat_shorts, mat_skin, mat_sock, mat_sock_trim, mat_cleat, mat_cleat_trim)
	_left_hip = l_leg[0]
	_left_knee = l_leg[1]
	_body_pivot.add_child(_left_hip)

	var r_leg := _build_articulated_leg(Vector3(0.135, 0.98, 0), mat_shorts, mat_skin, mat_sock, mat_sock_trim, mat_cleat, mat_cleat_trim)
	_right_hip = r_leg[0]
	_right_knee = r_leg[1]
	_body_pivot.add_child(_right_hip)

	# Articulated Athletic Arms (with captain armband on #10 or #4)
	var hand_mat: Material = mat_glove if is_goalkeeper else mat_skin
	var is_captain := (jersey_number == 10 or jersey_number == 4) and not is_goalkeeper
	var l_arm := _build_articulated_arm(Vector3(-0.315, 0.50, 0), mat_sleeve, mat_accent, mat_skin, hand_mat, is_goalkeeper, is_captain)
	_left_shoulder = l_arm[0]
	_left_elbow = l_arm[1]
	_torso_pivot.add_child(_left_shoulder)

	var r_arm := _build_articulated_arm(Vector3(0.315, 0.50, 0), mat_sleeve, mat_accent, mat_skin, hand_mat, is_goalkeeper, false)
	_right_shoulder = r_arm[0]
	_right_elbow = r_arm[1]
	_torso_pivot.add_child(_right_shoulder)

	# Athletic Neck
	var neck := MeshInstance3D.new()
	var nm := CylinderMesh.new()
	nm.top_radius = 0.068
	nm.bottom_radius = 0.078
	nm.height = 0.15
	nm.radial_segments = 12
	neck.mesh = nm
	neck.material_override = mat_skin
	neck.position = Vector3(0, 0.62, 0.0)
	_torso_pivot.add_child(neck)

	# Realistic Proportioned Athletic Head
	_head_pivot = Node3D.new()
	_head_pivot.position = Vector3(0, 0.77, 0.01)
	_torso_pivot.add_child(_head_pivot)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.148
	head_mesh.height = 0.34
	head_mesh.radial_segments = 18
	head_mesh.rings = 10
	head.mesh = head_mesh
	head.material_override = mat_skin
	head.scale = Vector3(0.92, 1.04, 1.02)
	_head_pivot.add_child(head)

	# Subtle sculpted nose & chin/jawline
	var nose := MeshInstance3D.new()
	var nsm := BoxMesh.new()
	nsm.size = Vector3(0.032, 0.056, 0.044)
	nose.mesh = nsm
	nose.material_override = mat_skin
	nose.position = Vector3(0.0, -0.008, 0.145)
	nose.rotation_degrees = Vector3(-12, 0, 0)
	_head_pivot.add_child(nose)

	for side in [-1.0, 1.0]:
		var ear := MeshInstance3D.new()
		var em := SphereMesh.new()
		em.radius = 0.032
		em.height = 0.072
		ear.mesh = em
		ear.material_override = mat_skin
		ear.position = Vector3(side * 0.135, -0.005, -0.01)
		_head_pivot.add_child(ear)

		var eye_w := MeshInstance3D.new()
		var ew_m := SphereMesh.new()
		ew_m.radius = 0.022
		ew_m.height = 0.036
		eye_w.mesh = ew_m
		eye_w.material_override = mat_white
		eye_w.position = Vector3(side * 0.052, 0.022, 0.128)
		_head_pivot.add_child(eye_w)

		var pupil := MeshInstance3D.new()
		var p_m := SphereMesh.new()
		p_m.radius = 0.013
		p_m.height = 0.024
		pupil.mesh = p_m
		pupil.material_override = mat_dark
		pupil.position = Vector3(side * 0.052, 0.022, 0.144)
		_head_pivot.add_child(pupil)

		var brow := MeshInstance3D.new()
		var b_m := BoxMesh.new()
		b_m.size = Vector3(0.052, 0.013, 0.018)
		brow.mesh = b_m
		brow.material_override = mat_hair
		brow.position = Vector3(side * 0.052, 0.052, 0.136)
		brow.rotation_degrees = Vector3(0, 0, -side * 7.0)
		_head_pivot.add_child(brow)

	_build_hair(hair_style, mat_hair, mat_accent)


func _build_articulated_leg(
	hip_pos: Vector3,
	mat_shorts: Material,
	mat_skin: Material,
	mat_sock: Material,
	mat_sock_trim: Material,
	mat_cleat: Material,
	mat_cleat_trim: Material
) -> Array:
	var hip := Node3D.new()
	hip.position = hip_pos

	# Fitted athletic shorts leg
	var cuff := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.118
	cm.bottom_radius = 0.106
	cm.height = 0.25
	cm.radial_segments = 12
	cuff.mesh = cm
	cuff.material_override = mat_shorts
	cuff.position = Vector3(0, -0.10, 0)
	hip.add_child(cuff)

	# Muscular athletic thigh
	var thigh := MeshInstance3D.new()
	var tm := CapsuleMesh.new()
	tm.radius = 0.088
	tm.height = 0.44
	tm.radial_segments = 12
	thigh.mesh = tm
	thigh.material_override = mat_skin
	thigh.position = Vector3(0, -0.26, 0)
	hip.add_child(thigh)

	var knee := Node3D.new()
	knee.position = Vector3(0, -0.47, 0)
	hip.add_child(knee)

	# Knee-high football sock top trim band
	var sock_trim := MeshInstance3D.new()
	var stm := CylinderMesh.new()
	stm.top_radius = 0.076
	stm.bottom_radius = 0.074
	stm.height = 0.055
	stm.radial_segments = 12
	sock_trim.mesh = stm
	sock_trim.material_override = mat_sock_trim
	sock_trim.position = Vector3(0, -0.06, 0)
	knee.add_child(sock_trim)

	# Sculpted calf & high sock
	var sock := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.074
	sm.bottom_radius = 0.056
	sm.height = 0.36
	sm.radial_segments = 12
	sock.mesh = sm
	sock.material_override = mat_sock
	sock.position = Vector3(0, -0.26, 0)
	knee.add_child(sock)

	# Sleek aerodynamic modern football boot
	var cleat := MeshInstance3D.new()
	var clm := CapsuleMesh.new()
	clm.radius = 0.062
	clm.height = 0.31
	clm.radial_segments = 10
	cleat.mesh = clm
	cleat.material_override = mat_cleat
	cleat.rotation_degrees = Vector3(90, 0, 0)
	cleat.position = Vector3(0, -0.46, 0.07)
	cleat.scale = Vector3(1.12, 1.0, 0.78)
	knee.add_child(cleat)

	var stripe := MeshInstance3D.new()
	var csm := BoxMesh.new()
	csm.size = Vector3(0.135, 0.032, 0.14)
	stripe.mesh = csm
	stripe.material_override = mat_cleat_trim
	stripe.position = Vector3(0, -0.455, 0.09)
	knee.add_child(stripe)

	return [hip, knee]


func _build_articulated_arm(
	shoulder_pos: Vector3,
	mat_sleeve: Material,
	mat_accent: Material,
	mat_skin: Material,
	mat_hand: Material,
	gk_gloves: bool,
	is_captain: bool
) -> Array:
	var shoulder := Node3D.new()
	shoulder.position = shoulder_pos

	# Short athletic sleeve + cuff trim
	var sleeve := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.076
	sm.bottom_radius = 0.066
	sm.height = 0.22
	sm.radial_segments = 10
	sleeve.mesh = sm
	sleeve.material_override = mat_sleeve
	sleeve.position = Vector3(0, -0.09, 0)
	shoulder.add_child(sleeve)

	var sc := MeshInstance3D.new()
	var scm := CylinderMesh.new()
	scm.top_radius = 0.068
	scm.bottom_radius = 0.068
	scm.height = 0.032
	scm.radial_segments = 10
	sc.mesh = scm
	sc.material_override = mat_accent
	sc.position = Vector3(0, -0.19, 0)
	shoulder.add_child(sc)

	if is_captain:
		var band := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 0.070
		bm.bottom_radius = 0.070
		bm.height = 0.048
		bm.radial_segments = 10
		band.mesh = bm
		band.material_override = _make_stylized_mat(Color(0.96, 0.78, 0.14), 0.35, false, 0.2)
		band.position = Vector3(0, -0.23, 0)
		shoulder.add_child(band)

	var bicep := MeshInstance3D.new()
	var bpm := CapsuleMesh.new()
	bpm.radius = 0.056
	bpm.height = 0.20
	bpm.radial_segments = 10
	bicep.mesh = bpm
	bicep.material_override = mat_sleeve if gk_gloves else mat_skin
	bicep.position = Vector3(0, -0.21, 0)
	shoulder.add_child(bicep)

	var elbow := Node3D.new()
	elbow.position = Vector3(0, -0.30, 0)
	shoulder.add_child(elbow)

	var forearm := MeshInstance3D.new()
	var fm := CapsuleMesh.new()
	fm.radius = 0.048
	fm.height = 0.26
	fm.radial_segments = 10
	forearm.mesh = fm
	forearm.material_override = mat_sleeve if gk_gloves else mat_skin
	forearm.position = Vector3(0, -0.13, 0)
	elbow.add_child(forearm)

	var hand := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.072 if gk_gloves else 0.052
	hm.height = 0.15 if gk_gloves else 0.11
	hand.mesh = hm
	hand.material_override = mat_hand
	hand.position = Vector3(0, -0.28, 0.015)
	elbow.add_child(hand)

	return [shoulder, elbow]


func _build_hair(style: int, mat_hair: Material, mat_band: Material) -> void:
	if style == 6:
		# Clean athletic buzz cut
		var buzz := MeshInstance3D.new()
		var bm0 := SphereMesh.new()
		bm0.radius = 0.146
		bm0.height = 0.19
		buzz.mesh = bm0
		buzz.material_override = mat_hair
		buzz.position = Vector3(0, 0.07, -0.015)
		buzz.scale = Vector3(0.93, 1.0, 1.01)
		_head_pivot.add_child(buzz)
		return

	var cap := MeshInstance3D.new()
	var cm := SphereMesh.new()
	cm.radius = 0.150
	cm.height = 0.22
	cm.radial_segments = 14
	cm.rings = 8
	cap.mesh = cm
	cap.material_override = mat_hair
	cap.position = Vector3(0, 0.068, -0.015)
	cap.scale = Vector3(0.94, 1.02, 1.02)
	_head_pivot.add_child(cap)

	match style:
		0: # Modern textured fade / quiff
			var quiff := MeshInstance3D.new()
			var qm := BoxMesh.new()
			qm.size = Vector3(0.16, 0.075, 0.18)
			quiff.mesh = qm
			quiff.material_override = mat_hair
			quiff.position = Vector3(0.0, 0.155, 0.025)
			quiff.rotation_degrees = Vector3(-10, 0, 0)
			_head_pivot.add_child(quiff)
		1: # Athletic curly / afro top
			for off in [Vector3(-0.075, 0.15, 0.02), Vector3(0.0, 0.175, 0.03), Vector3(0.075, 0.15, 0.02), Vector3(0, 0.15, -0.05)]:
				var puff := MeshInstance3D.new()
				var pm := SphereMesh.new()
				pm.radius = 0.068
				pm.height = 0.12
				puff.mesh = pm
				puff.material_override = mat_hair
				puff.position = off
				_head_pivot.add_child(puff)
		2: # Sports headband
			var band := MeshInstance3D.new()
			var bm := TorusMesh.new()
			bm.inner_radius = 0.132
			bm.outer_radius = 0.156
			band.mesh = bm
			band.material_override = mat_band
			band.position = Vector3(0, 0.075, 0.0)
			band.rotation_degrees = Vector3(8, 0, 0)
			_head_pivot.add_child(band)
		3: # Athletic tapered mohawk
			var crest := MeshInstance3D.new()
			var crm := BoxMesh.new()
			crm.size = Vector3(0.055, 0.09, 0.22)
			crest.mesh = crm
			crest.material_override = mat_hair
			crest.position = Vector3(0, 0.165, 0.0)
			_head_pivot.add_child(crest)
		4: # Classic side-part slick back
			var fringe := MeshInstance3D.new()
			var fm := BoxMesh.new()
			fm.size = Vector3(0.18, 0.06, 0.14)
			fringe.mesh = fm
			fringe.material_override = mat_hair
			fringe.position = Vector3(0.02, 0.125, 0.05)
			fringe.rotation_degrees = Vector3(8, 0, -8)
			_head_pivot.add_child(fringe)
		5: # Athletic top bun / ponytail
			var bun := MeshInstance3D.new()
			var bnm := SphereMesh.new()
			bnm.radius = 0.058
			bnm.height = 0.10
			bun.mesh = bnm
			bun.material_override = mat_hair
			bun.position = Vector3(0, 0.11, -0.145)
			_head_pivot.add_child(bun)


func set_selected(active: bool) -> void:
	if _select_ring != null:
		_select_ring.visible = active and not is_sent_off
	if _select_arrow != null:
		_select_arrow.visible = active and not is_sent_off


func set_pass_target(active: bool) -> void:
	if _target_ring != null:
		_target_ring.visible = active and not is_sent_off


func set_second_presser(active: bool) -> void:
	if _press_ring != null:
		_press_ring.visible = active and not is_sent_off


func trigger_kick(is_shot := false) -> void:
	_kick_is_shot = is_shot
	if _is_tripo_rig:
		_kick_duration = 0.52 if is_shot else 0.42
		_kick_timer = _kick_duration
		var clip := "kick_shot" if (is_shot and _anim_player != null and _anim_player.has_animation("kick_shot")) else "kick_pass"
		_play_glb_anim(clip, 0.06, true)
	else:
		_kick_duration = 0.38 if is_shot else 0.28
		_kick_timer = _kick_duration


func trigger_tackle(is_slide := true) -> void:
	_tackle_is_slide = is_slide
	if _is_tripo_rig and _anim_player != null:
		if is_slide and _anim_player.has_animation("Barrida"):
			_tackle_duration = 1.14
			_tackle_timer = _tackle_duration
			_play_glb_anim("Barrida", 0.07, true)
		elif _anim_player.has_animation("standing_tackle"):
			_tackle_duration = 0.34
			_tackle_timer = _tackle_duration
			_play_glb_anim("standing_tackle", 0.05, true)
		else:
			_tackle_duration = 0.44
			_tackle_timer = _tackle_duration
	else:
		_tackle_duration = 0.44
		_tackle_timer = _tackle_duration


func is_sliding() -> bool:
	return _tackle_timer > 0.0 and _tackle_is_slide


func trigger_header() -> void:
	if _is_tripo_rig and _anim_player != null and _anim_player.has_animation("RemateCabeza"):
		_header_timer = 0.68
		_play_glb_anim("RemateCabeza", 0.08, true)
	else:
		_header_timer = 0.48


func trigger_skill_move() -> void:
	_skill_timer = 0.42
	skill_cooldown = 1.1


func is_doing_skill() -> bool:
	return _skill_timer > 0.0


func trigger_dive(lateral_dir: float, height_mode: int = 1) -> void:
	_dive_dir = 1.0 if lateral_dir >= 0.0 else -1.0
	_dive_height_mode = clampi(height_mode, 0, 2)
	_dive_timer = 0.78
	if _is_tripo_rig and _anim_player != null:
		var clip := "gk_catch" if (_dive_height_mode == 2 and _anim_player.has_animation("gk_catch")) else "gk_save"
		if _anim_player.has_animation(clip):
			_play_glb_anim(clip, 0.06, true)


func trigger_gk_catch() -> void:
	if not is_goalkeeper:
		return
	if _is_tripo_rig and _anim_player != null and _anim_player.has_animation("gk_catch"):
		_catch_timer = 0.88
		_play_glb_anim("gk_catch", 0.08, true)


func trigger_throw_in() -> void:
	if _is_tripo_rig and _anim_player != null and _anim_player.has_animation("SaqueBanda"):
		_throw_timer = 1.58
		_play_glb_anim("SaqueBanda", 0.08, true)
	else:
		_throw_timer = 0.56


func snap_facing(dir: Vector3) -> void:
	var d := Vector3(dir.x, 0.0, dir.z)
	if d.length_squared() < 0.0001:
		return
	facing_dir = d.normalized()
	_prev_facing_dir = facing_dir
	if _visual_root != null:
		_visual_root.rotation.y = atan2(facing_dir.x, facing_dir.z)


func get_throw_hands_world_pos() -> Vector3:
	if _skel != null and _b_l_hand >= 0 and _b_r_hand >= 0:
		var l_pos := _skel.global_transform * _skel.get_bone_global_pose(_b_l_hand).origin
		var r_pos := _skel.global_transform * _skel.get_bone_global_pose(_b_r_hand).origin
		return (l_pos + r_pos) * 0.5
	return global_position + Vector3(0.0, 1.95, 0.0) + facing_dir.normalized() * 0.25


func trigger_corner_kick() -> void:
	_corner_timer = 0.52
	trigger_kick(true)


func trigger_complain(duration := 1.4) -> void:
	_complain_timer = maxf(_complain_timer, duration)
	if _is_tripo_rig and _anim_player != null and _anim_player.has_animation("complain_02"):
		_play_glb_anim("complain_02", 0.12, true)


func is_diving() -> bool:
	return _dive_timer > 0.0


func trigger_stumble(duration := 0.36) -> void:
	if _stumble_timer < duration:
		_stumble_timer = duration


func is_stumbling() -> bool:
	return _stumble_timer > 0.0


func trigger_feint() -> void:
	if feint_cooldown > 0.0:
		return
	_feint_timer = 0.24
	feint_cooldown = 0.72


func apply_shoulder_nudge(dir: Vector3, strength: float) -> void:
	var d := Vector3(dir.x, 0.0, dir.z)
	if d.length_squared() < 0.001:
		return
	_shoulder_vel += d.normalized() * clampf(strength, 0.4, 5.2)


func reset_pose() -> void:
	_kick_timer = 0.0
	_tackle_timer = 0.0
	_tackle_is_slide = false
	_header_timer = 0.0
	_throw_timer = 0.0
	_corner_timer = 0.0
	_complain_timer = 0.0
	_skill_timer = 0.0
	_dive_timer = 0.0
	_catch_timer = 0.0
	_is_running_anim = false
	_stumble_timer = 0.0
	_feint_timer = 0.0
	feint_cooldown = 0.0
	_lean_angle = 0.0
	_shoulder_vel = Vector3.ZERO
	stun_timer = 0.0
	is_sprinting = false
	has_ball = false
	velocity = Vector3.ZERO
	facing_dir = Vector3(1.0 if team_id == 0 else -1.0, 0.0, 0.0)
	_prev_facing_dir = facing_dir
	if _visual_root != null:
		_visual_root.rotation.y = atan2(facing_dir.x, facing_dir.z)
		_visual_root.rotation.z = 0.0
	if _body_pivot != null:
		_body_pivot.position = Vector3.ZERO
		_body_pivot.rotation = Vector3.ZERO
	if _torso_pivot != null:
		_torso_pivot.rotation = Vector3.ZERO
	if _shadow_disc != null:
		_shadow_disc.position = Vector3(0.0, 0.020, 0.0)
	if _use_glb_rig:
		if _skel != null:
			_skel.reset_bone_poses()
		if _anim_player != null:
			var idle_a := "idle" if (_is_tripo_rig and _anim_player.has_animation("idle")) else "walk"
			if _anim_player.has_animation(idle_a):
				_anim_player.play(idle_a)
				_anim_player.seek(0.0, true)
				_current_anim = idle_a


func _play_glb_anim(anim_name: String, blend := 0.14, force_restart := false) -> void:
	if _anim_player == null:
		return
	var target := anim_name
	if not _anim_player.has_animation(target):
		if target == "run" and _anim_player.has_animation("walk"):
			target = "walk"
		elif target == "idle" and _anim_player.has_animation("walk"):
			target = "walk"
		elif (target == "kick_pass" or target == "kick_shot" or target == "standing_tackle") and _anim_player.has_animation("football_pass"):
			target = "football_pass"
		else:
			return
	if force_restart or _current_anim != target:
		_anim_player.play(target, blend)
		if force_restart:
			_anim_player.seek(0.0, true)
		_current_anim = target


func _add_bone_rot(bone_idx: int, euler: Vector3) -> void:
	if _skel == null or bone_idx < 0:
		return
	var cur := _skel.get_bone_pose_rotation(bone_idx)
	_skel.set_bone_pose_rotation(bone_idx, cur * Quaternion.from_euler(euler))


func _set_clean_glb_pose(anim_name: String, t_pos := 0.0) -> void:
	if _skel != null:
		_skel.reset_bone_poses()
	_play_glb_anim(anim_name, 0.0, true)
	if _anim_player != null:
		_anim_player.seek(t_pos, true)


func _lock_tripo_root_xz() -> void:
	if _skel == null or _b_hips < 0:
		return
	var hip_y := _tripo_rest_hip_y
	# Cancel horizontal XZ root drift in skeleton space while preserving 100% of vertical Y bounce/crouch/jump!
	if _b_boneroot >= 0:
		var br_t := _skel.get_bone_pose(_b_boneroot)
		var hip_global := br_t * _skel.get_bone_pose_position(_b_hips)
		hip_y = hip_global.y
		var locked_global := Vector3(_tripo_rest_hip_xz.x, hip_global.y, _tripo_rest_hip_xz.y)
		_skel.set_bone_pose_position(_b_hips, br_t.affine_inverse() * locked_global)
	else:
		var rest_p := _skel.get_bone_rest(_b_hips).origin
		var cur_p := _skel.get_bone_pose_position(_b_hips)
		hip_y = cur_p.y
		_skel.set_bone_pose_position(_b_hips, Vector3(rest_p.x, cur_p.y, rest_p.z))
	if _dorsal_root != null:
		_dorsal_root.visible = not is_sliding() and _dive_timer <= 0.0
		_dorsal_root.position.y = (hip_y - _tripo_rest_hip_y) * 2.15


func _update_glb_animation(delta: float, horiz_speed: float, celebrating: bool, conceded: bool) -> void:
	if _is_tripo_rig:
		_body_pivot.position.x = lerpf(_body_pivot.position.x, 0.0, minf(1.0, delta * 14.0))
		_body_pivot.position.z = lerpf(_body_pivot.position.z, 0.0, minf(1.0, delta * 14.0))
		if _dorsal_root != null and is_sliding():
			_dorsal_root.visible = false
		if _shadow_disc != null and not is_sliding():
			_shadow_disc.position = _shadow_disc.position.lerp(Vector3(0.0, 0.020, 0.0), minf(1.0, delta * 14.0))

		# 1. Varied Goal Celebrations (4 distinct styles on Tripo rigs!)
		if celebrating:
			_run_phase += delta * 8.8
			var hop := absf(sin(_run_phase))
			match _celeb_style % 4:
				0: # Energetic victory leaps & arms up
					_play_glb_anim("RemateCabeza" if _anim_player != null and _anim_player.has_animation("RemateCabeza") else "run", 0.14)
					if _anim_player != null:
						if _anim_player.current_animation_position >= _anim_player.current_animation_length - 0.05:
							_anim_player.seek(0.0, true)
						_anim_player.advance(delta * 1.15)
					_body_pivot.position.y = hop * 0.22
					_body_pivot.rotation = Vector3.ZERO
				1: # Joyful spinning corner sprint
					_play_glb_anim("run", 0.12)
					if _anim_player != null:
						_anim_player.advance(delta * 1.70)
					_visual_root.rotation.y += delta * 3.4
					_body_pivot.position.y = hop * 0.26
					_body_pivot.rotation = Vector3(0.05, 0.0, 0.0)
				2: # Triumphant knee-slide lean
					_play_glb_anim("Barrida" if _anim_player != null and _anim_player.has_animation("Barrida") else "run", 0.12)
					if _anim_player != null:
						_anim_player.seek(0.65, true)
						_anim_player.advance(0.0)
					_body_pivot.position.y = 0.0
					_body_pivot.rotation = Vector3.ZERO
				_: # Running punch-the-air sprint
					_play_glb_anim("run", 0.12)
					if _anim_player != null:
						_anim_player.advance(delta * 1.65)
					_body_pivot.position.y = hop * 0.34
					_body_pivot.rotation = Vector3(-0.06, 0.0, 0.0)
			_lock_tripo_root_xz()
			return

		# 2. Conceded / Referee Protest
		if conceded or _complain_timer > 0.0:
			if _complain_timer > 0.0:
				_complain_timer = maxf(0.0, _complain_timer - delta)
			_play_glb_anim("complain_02", 0.14)
			if _anim_player != null:
				_anim_player.advance(delta * 1.05)
			_body_pivot.position.y = lerpf(_body_pivot.position.y, 0.0, minf(1.0, delta * 10.0))
			_body_pivot.rotation = Vector3.ZERO
			_lock_tripo_root_xz()
			return

		# 3. 360 Ruleta / Skill Move Spin
		if _skill_timer > 0.0:
			_skill_timer = maxf(0.0, _skill_timer - delta)
			_play_glb_anim("run", 0.08)
			if _anim_player != null:
				_anim_player.advance(delta * 1.75)
			_visual_root.rotation.y += delta * (TAU / 0.42)
			_body_pivot.position.y = 0.08 * sin((_skill_timer / 0.42) * PI)
			_body_pivot.rotation = Vector3.ZERO
			_lock_tripo_root_xz()
			return

		# 4. Goalkeeper Dive (high top-corner uses soaring gk_catch; low/mid uses gk_save!)
		if _dive_timer > 0.0:
			_dive_timer = maxf(0.0, _dive_timer - delta)
			var norm_t := 1.0 - (_dive_timer / 0.78)
			var arc := sin(minf(1.0, norm_t * 1.18) * PI)
			var dive_clip := "gk_catch" if (_dive_height_mode == 2 and _anim_player != null and _anim_player.has_animation("gk_catch")) else "gk_save"
			_play_glb_anim(dive_clip, 0.06)
			if _anim_player != null:
				_anim_player.advance(delta * (1.50 if dive_clip == "gk_catch" else 1.15))
			var lift := 0.14 if _dive_height_mode == 0 else (0.34 if _dive_height_mode == 1 else 0.42)
			var max_roll := 0.92 if _dive_height_mode == 0 else (0.86 if _dive_height_mode == 1 else 0.72)
			_body_pivot.position.y = arc * lift
			_body_pivot.rotation.z = _dive_dir * arc * max_roll
			_body_pivot.rotation.x = 0.0
			_lock_tripo_root_xz()
			if _dive_timer <= 0.0:
				_play_glb_anim("idle", 0.15)
			return

		# 5. Goalkeeper One-Shot Jump Catch (returns cleanly to idle, never loops forever!)
		if _catch_timer > 0.0:
			_catch_timer = maxf(0.0, _catch_timer - delta)
			_play_glb_anim("gk_catch", 0.08)
			if _anim_player != null:
				_anim_player.advance(delta * 1.48)
			_body_pivot.position.y = lerpf(_body_pivot.position.y, 0.0, minf(1.0, delta * 12.0))
			_body_pivot.rotation = Vector3.ZERO
			_lock_tripo_root_xz()
			if _catch_timer <= 0.0:
				_play_glb_anim("idle", 0.15)
			return

		# 6. Throw-In (SaqueBanda — one-shot, synced with 0.90s ball release in match_3d.gd)
		if _throw_timer > 0.0 and _anim_player != null and _anim_player.has_animation("SaqueBanda"):
			_throw_timer = maxf(0.0, _throw_timer - delta)
			_play_glb_anim("SaqueBanda", 0.08)
			_anim_player.advance(delta)
			_body_pivot.position.y = lerpf(_body_pivot.position.y, 0.0, minf(1.0, delta * 12.0))
			_body_pivot.rotation = Vector3.ZERO
			_lock_tripo_root_xz()
			if _throw_timer <= 0.0:
				_play_glb_anim("idle", 0.15)
			return

		# 7. Aerial Header (RemateCabeza — immediate takeoff, preserves vertical Hip.y leap!)
		if _header_timer > 0.0 and _anim_player != null and _anim_player.has_animation("RemateCabeza"):
			_header_timer = maxf(0.0, _header_timer - delta)
			_play_glb_anim("RemateCabeza", 0.08)
			_anim_player.advance(delta * 1.41)
			_body_pivot.position.y = lerpf(_body_pivot.position.y, 0.0, minf(1.0, delta * 12.0))
			_body_pivot.rotation = Vector3.ZERO
			_lock_tripo_root_xz()
			if _header_timer <= 0.0:
				_play_glb_anim("run" if horiz_speed > 3.8 else "idle", 0.15)
			return

		# 8. Slide Tackle (Barrida) vs Standing Poke Tackle (standing_tackle)
		if _tackle_timer > 0.0:
			var prev_tk := _tackle_timer
			_tackle_timer = maxf(0.0, _tackle_timer - delta)
			if _tackle_is_slide and _anim_player != null and _anim_player.has_animation("Barrida"):
				_play_glb_anim("Barrida", 0.07)
				_anim_player.advance(delta * 1.64) # Snappy 1.14s playback of 1.875s Barrida
				_body_pivot.position.y = 0.0
				_body_pivot.rotation = Vector3.ZERO
				# Track contact shadow smoothly under sliding hip
				if _shadow_disc != null:
					var prog_b := clampf(1.0 - (_tackle_timer / maxf(0.01, _tackle_duration)), 0.0, 1.0)
					var slide_d := sin(minf(1.0, prog_b * 1.4) * PI * 0.5) * (0.57 * _tripo_scale)
					_shadow_disc.position = Vector3(facing_dir.x * slide_d, 0.020, facing_dir.z * slide_d)
				# On finish transfer 0.57 * scale forward so player never snaps back!
				if prev_tk > 0.0 and _tackle_timer <= 0.0:
					position += facing_dir.normalized() * (0.57 * _tripo_scale)
					position.x = clampf(position.x, -46.0, 46.0)
					position.z = clampf(position.z, -30.0, 30.0)
					if _shadow_disc != null:
						_shadow_disc.position = Vector3(0.0, 0.020, 0.0)
					_lock_tripo_root_xz()
					_play_glb_anim("run" if horiz_speed > 3.8 else "idle", 0.15)
			else:
				_play_glb_anim("standing_tackle", 0.05)
				if _anim_player != null:
					_anim_player.advance(delta * 1.76)
				_body_pivot.position.y = lerpf(_body_pivot.position.y, 0.0, minf(1.0, delta * 14.0))
				_body_pivot.rotation = Vector3(0.04, 0.0, 0.0)
				_lock_tripo_root_xz()
				if prev_tk > 0.0 and _tackle_timer <= 0.0:
					_play_glb_anim("run" if horiz_speed > 3.8 else "idle", 0.14)
			return

		# 9. Pass & Power Shot (crisp sliced kick_pass / kick_shot clips!)
		if _kick_timer > 0.0:
			var prev_k := _kick_timer
			_kick_timer = maxf(0.0, _kick_timer - delta)
			var k_clip := "kick_shot" if _kick_is_shot else "kick_pass"
			_play_glb_anim(k_clip, 0.06)
			if _anim_player != null:
				_anim_player.advance(delta * (1.58 if _kick_is_shot else 1.66))
			_body_pivot.position.y = lerpf(_body_pivot.position.y, 0.0, minf(1.0, delta * 14.0))
			_body_pivot.rotation = Vector3(0.04 if _kick_is_shot else 0.02, 0.0, 0.0)
			_lock_tripo_root_xz()
			if prev_k > 0.0 and _kick_timer <= 0.0:
				_play_glb_anim("run" if horiz_speed > 3.8 else ("walk" if horiz_speed > 0.55 else "idle"), 0.14)
			return

		# 10. Ground-Speed-Matched Locomotion (seamless run/walk cycles + hysteresis, ZERO moonwalk!)
		_body_pivot.rotation.z = lerpf(_body_pivot.rotation.z, 0.0, minf(1.0, delta * 14.0))
		_body_pivot.position.y = lerpf(_body_pivot.position.y, 0.0, minf(1.0, delta * 14.0))
		var stam_cad := lerpf(0.84, 1.0, clampf(stamina / 0.35, 0.0, 1.0))

		if is_goalkeeper:
			if horiz_speed > 0.50:
				_play_glb_anim("walk", 0.16)
				if _anim_player != null:
					_anim_player.advance(delta * clampf(horiz_speed / 1.75, 0.85, 2.35))
				_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.02, minf(1.0, delta * 10.0))
			else:
				_play_glb_anim("idle", 0.18)
				if _anim_player != null:
					_anim_player.advance(delta * 0.95)
				_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.0, minf(1.0, delta * 10.0))
			_lock_tripo_root_xz()
			return

		if not _is_running_anim and (horiz_speed > 3.8 or (is_sprinting and horiz_speed > 2.4)):
			_is_running_anim = true
		elif _is_running_anim and horiz_speed < 3.1:
			_is_running_anim = false

		if _is_running_anim:
			_play_glb_anim("run", 0.15)
			if _anim_player != null:
				# Native run_clean covers ~5.6 m/s at 1.0x -> exact 1:1 stride match up to 14 m/s!
				_anim_player.advance(delta * clampf(horiz_speed / 5.4, 0.95, 2.55) * stam_cad)
			var sprint_lean := 0.035 if is_sprinting else 0.0
			_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, sprint_lean, minf(1.0, delta * 10.0))
		elif horiz_speed > 0.55:
			_play_glb_anim("walk", 0.16)
			if _anim_player != null:
				# Native walk covers ~1.51 m/s at 1.0x -> synced to actual jog/walk ground speed!
				_anim_player.advance(delta * clampf(horiz_speed / 1.65, 0.85, 2.35) * stam_cad)
			_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.0, minf(1.0, delta * 10.0))
		else:
			_play_glb_anim("idle", 0.18)
			if _anim_player != null:
				_anim_player.advance(delta * 0.90)
			_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.0, minf(1.0, delta * 10.0))
		_lock_tripo_root_xz()
		return

	# 1. Clean Athletic Goal Celebrations (zero bone distortion)
	if celebrating:
		_run_phase += delta * 9.5
		var jump := absf(sin(_run_phase))
		_play_glb_anim("run", 0.12)
		if _anim_player != null:
			_anim_player.advance(delta * 1.15)
		_body_pivot.rotation.z = lerpf(_body_pivot.rotation.z, 0.0, minf(1.0, delta * 10.0))
		match _celeb_style % 5:
			0, 3: # Energetic victory hops
				_body_pivot.position.y = jump * 0.42
				_body_pivot.rotation.x = -0.06
			1: # Spinning celebratory run
				_body_pivot.position.y = jump * 0.24
				_body_pivot.rotation.x = 0.04
				_visual_root.rotation.y += delta * 3.6
			2: # Low triumphant slide lean
				_body_pivot.position.y = -0.22
				_body_pivot.rotation.x = -0.24
			_: # Acrobatic cheer jump
				_body_pivot.position.y = jump * 0.54
				_body_pivot.rotation.x = -0.08
		return

	# 2. Conceded Goal Reaction (clean slight head/torso drop)
	if conceded:
		_set_clean_glb_pose("walk", 0.0)
		_body_pivot.position.y = lerpf(_body_pivot.position.y, -0.03, minf(1.0, delta * 8.0))
		_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.10, minf(1.0, delta * 6.0))
		_add_bone_rot(_b_spine, Vector3(0.14, 0.0, 0.0))
		_add_bone_rot(_b_head, Vector3(0.18, 0.0, 0.0))
		return

	# 3. 360 Ruleta / Skill Move Spin
	if _skill_timer > 0.0:
		_skill_timer = maxf(0.0, _skill_timer - delta)
		_play_glb_anim("run", 0.08)
		if _anim_player != null:
			_anim_player.advance(delta * 1.35)
		_visual_root.rotation.y += delta * (TAU / 0.42)
		_body_pivot.position.y = 0.10 * sin((_skill_timer / 0.42) * PI)
		return

	# 4. Goalkeeper Lateral Dive Animation (low collapse / mid stretch / high top-corner parry)
	if _dive_timer > 0.0:
		_dive_timer = maxf(0.0, _dive_timer - delta)
		var norm_t := 1.0 - (_dive_timer / 0.80)
		var arc := sin(minf(1.0, norm_t * 1.22) * PI)
		var target_roll := _dive_dir * (1.42 if _dive_height_mode == 0 else (1.36 if _dive_height_mode == 1 else 1.18))
		var roll := target_roll * sin(minf(1.0, norm_t * 1.45) * PI * 0.5)
		if norm_t > 0.72:
			roll = lerpf(target_roll, 0.0, (norm_t - 0.72) / 0.28)
		var peak_y := 0.20 if _dive_height_mode == 0 else (0.62 if _dive_height_mode == 1 else 1.08)
		var lateral_reach := _dive_dir * arc * (0.48 if _dive_height_mode == 0 else 0.78)
		_set_clean_glb_pose("run", 0.16)
		_body_pivot.rotation.z = roll
		_body_pivot.rotation.x = 0.10 if _dive_height_mode == 2 else 0.18
		_body_pivot.position.y = (0.05 if _dive_height_mode == 0 else 0.18) + arc * peak_y
		_body_pivot.position.x = lateral_reach
		# Full-stretch goalkeeper arms (asymmetric top-corner hand-over reach) + tucked trail knee
		var top_ext := 1.52 if _dive_height_mode == 2 else 1.35
		var l_reach := top_ext if _dive_dir > 0.0 else 1.18
		var r_reach := top_ext if _dive_dir < 0.0 else 1.18
		if _dive_height_mode == 2:
			_add_bone_rot(_b_spine, Vector3(-0.14 * arc, 0.0, -_dive_dir * 0.14 * arc))
		_add_bone_rot(_b_l_arm, Vector3(-l_reach * arc, 0.0, -0.48 * arc))
		_add_bone_rot(_b_r_arm, Vector3(-r_reach * arc, 0.0, 0.48 * arc))
		_add_bone_rot(_b_l_leg, Vector3(-0.38 * arc, 0.0, 0.0))
		_add_bone_rot(_b_r_leg, Vector3(-0.22 * arc, 0.0, 0.0))
		return

	_body_pivot.position.x = lerpf(_body_pivot.position.x, 0.0, minf(1.0, delta * 14.0))
	_body_pivot.rotation.z = lerpf(_body_pivot.rotation.z, 0.0, minf(1.0, delta * 14.0))

	# 5a. Two-handed Overhead Throw-in Animation
	if _throw_timer > 0.0:
		_throw_timer = maxf(0.0, _throw_timer - delta)
		var th_p := 1.0 - (_throw_timer / 0.56)
		var arch := -0.35 * sin((1.0 - th_p) * PI) if th_p < 0.45 else lerpf(-0.35, 0.34, (th_p - 0.45) / 0.55)
		var arm_x := lerpf(-2.4, -0.5, th_p)
		_set_clean_glb_pose("walk", 0.0)
		_body_pivot.rotation.x = arch
		_add_bone_rot(_b_spine, Vector3(arch * 0.7, 0.0, 0.0))
		_add_bone_rot(_b_l_arm, Vector3(arm_x, 0.0, -0.18))
		_add_bone_rot(_b_r_arm, Vector3(arm_x, 0.0, 0.18))
		return

	# 5b. Corner Kick Lean & Whip Animation
	if _corner_timer > 0.0:
		_corner_timer = maxf(0.0, _corner_timer - delta)
		var cp := sin((_corner_timer / 0.52) * PI)
		_play_glb_anim("run", 0.08)
		_body_pivot.rotation.z = -0.22 * cp
		_body_pivot.rotation.x = 0.16 * cp
		_add_bone_rot(_b_r_upleg, Vector3(0.55 * cp, 0.0, 0.0))
		_add_bone_rot(_b_l_arm, Vector3(-0.42 * cp, 0.0, -0.55 * cp))
		_add_bone_rot(_b_spine, Vector3(0.12 * cp, 0.25 * cp, 0.0))
		return

	# 5c. Slide / Lunge Tackle Animation (deep horizontal barrida with bracing arms)
	if _tackle_timer > 0.0:
		_tackle_timer = maxf(0.0, _tackle_timer - delta)
		var t_arc := sin((_tackle_timer / 0.44) * PI)
		_set_clean_glb_pose("walk", 0.0)
		_body_pivot.position.y = -0.56 * t_arc
		_body_pivot.rotation.x = -0.88 * t_arc
		_add_bone_rot(_b_r_upleg, Vector3(0.95 * t_arc, 0.0, 0.0))
		_add_bone_rot(_b_l_upleg, Vector3(-0.34 * t_arc, 0.0, 0.0))
		_add_bone_rot(_b_l_leg, Vector3(-0.78 * t_arc, 0.0, 0.0))
		_add_bone_rot(_b_l_arm, Vector3(0.25 * t_arc, 0.0, -0.68 * t_arc))
		_add_bone_rot(_b_r_arm, Vector3(-0.22 * t_arc, 0.0, 0.62 * t_arc))
		return

	_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.0, minf(1.0, delta * 12.0))

	# 5. Aerial Header Jump Animation
	if _header_timer > 0.0:
		_header_timer = maxf(0.0, _header_timer - delta)
		var h_arc := sin((_header_timer / 0.48) * PI)
		_set_clean_glb_pose("run", 0.20)
		_body_pivot.position.y = 0.72 * h_arc
		_body_pivot.rotation.x = 0.22 * cos((_header_timer / 0.48) * PI)
		_add_bone_rot(_b_spine, Vector3(0.24 * h_arc, 0.0, 0.0))
		_add_bone_rot(_b_head, Vector3(0.28 * h_arc, 0.0, 0.0))
		_add_bone_rot(_b_l_arm, Vector3(-0.35 * h_arc, 0.0, -0.45 * h_arc))
		_add_bone_rot(_b_r_arm, Vector3(-0.35 * h_arc, 0.0, 0.45 * h_arc))
		return

	# 6. Running / Sprinting / Walking native GLB playback (strictly synced to ground speed -> zero floating!)
	if horiz_speed > 0.30:
		var sprint_factor := clampf((horiz_speed - move_speed * 0.78) / maxf(1.0, sprint_speed - move_speed * 0.78), 0.0, 1.0)
		if is_sprinting:
			sprint_factor = maxf(sprint_factor, 0.78)
		if horiz_speed > 4.6 or is_sprinting:
			_play_glb_anim("run", 0.12)
			var spd := clampf(horiz_speed / 6.0, 0.85, 2.05)
			if _anim_player != null:
				_anim_player.advance(delta * spd)
		else:
			_play_glb_anim("walk", 0.12)
			var spd := clampf(horiz_speed / 2.8, 0.75, 1.75)
			if _anim_player != null:
				_anim_player.advance(delta * spd)
		# Crisp athletic lean forward + subtle turning bank + arm pump & shoulder roll
		_body_pivot.position.y = lerpf(_body_pivot.position.y, 0.0, minf(1.0, delta * 14.0))
		var target_lean := lerpf(0.05, 0.16, sprint_factor)
		_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, target_lean, minf(1.0, delta * 10.0))
		var yaw_err := angle_difference(_visual_root.rotation.y, atan2(facing_dir.x, facing_dir.z))
		_body_pivot.rotation.z = lerpf(_body_pivot.rotation.z, clampf(yaw_err * 0.35, -0.18, 0.18), minf(1.0, delta * 10.0))
		var run_phase := _idle_phase * lerpf(3.8, 5.6, sprint_factor)
		var arm_pump := sin(run_phase) * lerpf(0.20, 0.38, sprint_factor)
		_add_bone_rot(_b_spine, Vector3(lerpf(0.04, 0.12, sprint_factor), 0.0, sin(run_phase) * 0.05))
		_add_bone_rot(_b_spine01, Vector3(0.0, -sin(run_phase) * 0.08 * (0.5 + sprint_factor * 0.5), 0.0))
		_add_bone_rot(_b_l_arm, Vector3(arm_pump, 0.0, -0.08))
		_add_bone_rot(_b_r_arm, Vector3(-arm_pump, 0.0, 0.08))
	else:
		# 7. Clean Upright Athletic Idle / Goalkeeper Ready Stance (zero twisted Mixamo bone axes!)
		_set_clean_glb_pose("walk", 0.0)
		var bounce := absf(sin(_idle_phase * (1.7 if is_goalkeeper else 1.05))) * (0.028 if is_goalkeeper else 0.015)
		var gk_crouch := -0.05 if is_goalkeeper else 0.0
		_body_pivot.position.y = lerpf(_body_pivot.position.y, gk_crouch + bounce, minf(1.0, delta * 10.0))
		_body_pivot.rotation.z = lerpf(_body_pivot.rotation.z, 0.0, minf(1.0, delta * 12.0))
		if is_goalkeeper:
			_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.06, minf(1.0, delta * 10.0))
			_add_bone_rot(_b_spine, Vector3(0.06, 0.0, 0.0))
		else:
			_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.02, minf(1.0, delta * 10.0))
			_add_bone_rot(_b_spine, Vector3(0.02 + bounce * 0.5, 0.0, 0.0))

	# 8. Kick / Pass / Power Shot bounded anatomical overlay with opposite-arm counterbalance
	if _kick_timer > 0.0:
		_kick_timer = maxf(0.0, _kick_timer - delta)
		var prog := 1.0 - (_kick_timer / maxf(0.01, _kick_duration))
		var amp := 1.12 if _kick_is_shot else 0.78
		var leg_swing: float
		var knee_bend: float
		var torso_twist: float
		if prog < 0.34:
			var w := prog / 0.34
			leg_swing = lerpf(0.0, -0.52 * amp, w)
			knee_bend = lerpf(0.0, -0.62 * amp, w)
			torso_twist = -0.22 * w
		else:
			var f := (prog - 0.34) / 0.66
			var snap := sin(f * PI)
			leg_swing = lerpf(-0.52 * amp, 0.80 * amp, minf(1.0, f * 1.45)) * (1.0 - f * 0.30)
			knee_bend = lerpf(-0.54 * amp, -0.04, minf(1.0, f * 1.6))
			torso_twist = 0.28 * snap
		_add_bone_rot(_b_r_upleg, Vector3(leg_swing, 0.0, 0.0))
		_add_bone_rot(_b_r_leg, Vector3(knee_bend, 0.0, 0.0))
		_add_bone_rot(_b_l_arm, Vector3(-0.35 * sin(prog * PI) * amp, 0.0, -0.42 * sin(prog * PI)))
		_add_bone_rot(_b_r_arm, Vector3(0.24 * sin(prog * PI) * amp, 0.0, 0.18 * sin(prog * PI)))
		_add_bone_rot(_b_spine, Vector3(0.11 * sin(prog * PI), torso_twist, 0.0))
		_body_pivot.position.y = maxf(_body_pivot.position.y, 0.06 * sin(prog * PI))

	# 9. Acceleration / Braking pitch lean on spine (subtle, anatomical)
	var accel := (horiz_speed - _prev_speed) / maxf(delta, 0.001)
	_prev_speed = horiz_speed
	var target_pitch := clampf(accel * 0.011, -0.10, 0.12)
	_pitch_lean = lerpf(_pitch_lean, target_pitch, minf(1.0, delta * 9.0))
	if absf(_pitch_lean) > 0.005:
		_add_bone_rot(_b_spine, Vector3(_pitch_lean, 0.0, 0.0))

	# 10. Dynamic Head look-at-ball tracking (yaw clamped ±0.44 rad)
	var target_hy := 0.0
	if has_look_target and _dive_timer <= 0.0 and not conceded:
		var to_b := Vector3(look_target_world.x - position.x, 0.0, look_target_world.z - position.z)
		if to_b.length_squared() > 1.2:
			var ang_b := atan2(to_b.x, to_b.z)
			var ang_f := atan2(facing_dir.x, facing_dir.z)
			target_hy = clampf(angle_difference(ang_f, ang_b), -0.44, 0.44)
	_head_yaw = lerpf(_head_yaw, target_hy, minf(1.0, delta * 7.5))
	if absf(_head_yaw) > 0.01:
		_add_bone_rot(_b_head, Vector3(0.0, _head_yaw, 0.0))

	# 11. Defensive athletic jockey crouch & off-ball runner calling-for-pass gesture
	if is_jockeying and not has_ball and _dive_timer <= 0.0 and _tackle_timer <= 0.0:
		_body_pivot.position.y = lerpf(_body_pivot.position.y, -0.048, minf(1.0, delta * 10.0))
	if is_calling_pass and not has_ball and _kick_timer <= 0.0 and _tackle_timer <= 0.0:
		_add_bone_rot(_b_l_arm, Vector3(-0.85, 0.0, -0.18))


func update_animation(delta: float, celebrating := false, conceded := false) -> void:
	if is_sent_off:
		visible = false
		return
	visible = true

	if tackle_cooldown > 0.0:
		tackle_cooldown = maxf(0.0, tackle_cooldown - delta)
	if stun_timer > 0.0:
		stun_timer = maxf(0.0, stun_timer - delta)
	if skill_cooldown > 0.0:
		skill_cooldown = maxf(0.0, skill_cooldown - delta)
	if _stumble_timer > 0.0:
		_stumble_timer = maxf(0.0, _stumble_timer - delta)
	if _feint_timer > 0.0:
		_feint_timer = maxf(0.0, _feint_timer - delta)
	if feint_cooldown > 0.0:
		feint_cooldown = maxf(0.0, feint_cooldown - delta)
	if _shoulder_vel.length_squared() > 0.01:
		position += _shoulder_vel * delta
		_shoulder_vel *= pow(0.84, delta * 60.0)
	else:
		_shoulder_vel = Vector3.ZERO

	# Live stamina drain & recovery
	if is_sprinting and not is_goalkeeper:
		stamina = maxf(0.08, stamina - delta * 0.042)
	elif velocity.length() < 1.2:
		stamina = minf(1.0, stamina + delta * 0.025)
	else:
		stamina = minf(1.0, stamina + delta * 0.008)

	_idle_phase += delta * 2.8

	if _select_arrow != null and _select_arrow.visible:
		_select_arrow.position.y = 2.55 + sin(_idle_phase * 2.2) * 0.14
		_select_arrow.rotation.y += delta * 2.4

	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	var turn_delta := 0.0
	var action_locks_facing := (_dive_timer > 0.0 or _skill_timer > 0.0 or _throw_timer > 0.0 or is_sliding())
	if not action_locks_facing:
		if is_goalkeeper and has_look_target and horiz_speed < 6.0:
			# Keep goalkeepers facing the ball/play while shuffling laterally on the goal line!
			var to_ball_gk := Vector3(look_target_world.x - position.x, 0.0, look_target_world.z - position.z)
			if to_ball_gk.length_squared() > 0.25:
				facing_dir = to_ball_gk.normalized()
				_prev_facing_dir = facing_dir
		elif horiz_speed > 0.75:
			var new_dir := Vector3(velocity.x, 0.0, velocity.z).normalized()
			turn_delta = angle_difference(atan2(_prev_facing_dir.x, _prev_facing_dir.z), atan2(new_dir.x, new_dir.z))
			_prev_facing_dir = new_dir
			facing_dir = new_dir
		elif has_look_target and _kick_timer <= 0.0 and not celebrating:
			# Stationary outfield players gently face the ball instead of staring at the touchline
			var to_ball_idle := Vector3(look_target_world.x - position.x, 0.0, look_target_world.z - position.z)
			if to_ball_idle.length_squared() > 0.5:
				facing_dir = to_ball_idle.normalized()
				_prev_facing_dir = facing_dir
	if _visual_root != null and _skill_timer <= 0.0 and _dive_timer <= 0.0:
		var target_yaw := atan2(facing_dir.x, facing_dir.z)
		var turn_rate := 16.0 if horiz_speed > 0.75 else 10.0
		_visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_yaw, minf(1.0, delta * turn_rate))
	# Banking lean into sharp turns + stumble imbalance wobble (subtle on Tripo rigs!)
	var max_bank := 0.13 if _is_tripo_rig else 0.22
	var target_lean := clampf(-turn_delta * horiz_speed * 0.065, -max_bank, max_bank) if horiz_speed > 1.5 else 0.0
	if _stumble_timer > 0.0:
		target_lean += sin(_idle_phase * 9.0) * (0.12 if _is_tripo_rig else 0.18)
	elif _feint_timer > 0.0:
		target_lean += (0.14 if sin(_idle_phase * 12.0) >= 0.0 else -0.14)
	_lean_angle = lerpf(_lean_angle, target_lean, minf(1.0, delta * 12.0))
	if _visual_root != null and _dive_timer <= 0.0:
		_visual_root.rotation.z = _lean_angle
	if _shadow_disc != null:
		var air_s := 0.76 if (_header_timer > 0.10 or _catch_timer > 0.15 or celebrating) else 1.0
		_shadow_disc.scale = _shadow_disc.scale.lerp(Vector3(air_s, 1.0, air_s), minf(1.0, delta * 10.0))

	if _use_glb_rig:
		_update_glb_animation(delta, horiz_speed, celebrating, conceded)
		return

	# 1. Varied Goal Celebrations (5 styles) & Conceded Reaction
	if celebrating:
		_run_phase += delta * 11.5
		var jump := absf(sin(_run_phase))
		_body_pivot.rotation.z = lerpf(_body_pivot.rotation.z, 0.0, delta * 10.0)
		match _celeb_style % 5:
			0: # Fist-pump jumps
				_body_pivot.position.y = jump * 0.58
				_body_pivot.rotation.x = -0.10
				_left_shoulder.rotation = Vector3(-2.5 + sin(_run_phase) * 0.25, 0.0, 0.35)
				_right_shoulder.rotation = Vector3(-2.5 - sin(_run_phase) * 0.25, 0.0, -0.35)
				_left_elbow.rotation.x = -0.55
				_right_elbow.rotation.x = -0.55
			1: # Airplane arms spin
				_body_pivot.position.y = jump * 0.32
				_visual_root.rotation.y += delta * 4.2
				_left_shoulder.rotation = Vector3(-0.15, 0.0, 1.38)
				_right_shoulder.rotation = Vector3(-0.15, 0.0, -1.38)
				_left_elbow.rotation.x = -0.1
				_right_elbow.rotation.x = -0.1
			2: # Knee slide pose!
				_body_pivot.position.y = -0.26
				_body_pivot.rotation.x = -0.22
				_left_hip.rotation.x = -0.95
				_right_hip.rotation.x = -0.95
				_left_knee.rotation.x = 1.65
				_right_knee.rotation.x = 1.65
				_left_shoulder.rotation = Vector3(-1.4, 0.0, 1.05)
				_right_shoulder.rotation = Vector3(-1.4, 0.0, -1.05)
				return
			3: # Confident arms-crossed hero jump
				_body_pivot.position.y = jump * 0.45
				_left_shoulder.rotation = Vector3(-0.85, 0.45, -0.45)
				_right_shoulder.rotation = Vector3(-0.85, -0.45, 0.45)
				_left_elbow.rotation.x = -1.25
				_right_elbow.rotation.x = -1.25
			_: # Acrobatic cheer hop
				_body_pivot.position.y = jump * 0.72
				_left_shoulder.rotation = Vector3(-2.7, 0.0, 0.50)
				_right_shoulder.rotation = Vector3(-2.0, 0.0, -0.55)
				_left_elbow.rotation.x = -0.35
				_right_elbow.rotation.x = -0.75
		_left_hip.rotation.x = -jump * 0.45
		_right_hip.rotation.x = jump * 0.35
		_left_knee.rotation.x = jump * 0.75
		_right_knee.rotation.x = jump * 0.65
		return

	if conceded:
		_body_pivot.position.y = lerpf(_body_pivot.position.y, -0.06, delta * 8.0)
		_torso_pivot.rotation.x = lerpf(_torso_pivot.rotation.x, 0.28, delta * 6.0)
		_head_pivot.rotation.x = lerpf(_head_pivot.rotation.x, 0.32, delta * 6.0)
		_left_shoulder.rotation = _left_shoulder.rotation.lerp(Vector3(0.12, 0.0, 0.18), delta * 8.0)
		_right_shoulder.rotation = _right_shoulder.rotation.lerp(Vector3(0.12, 0.0, -0.18), delta * 8.0)
		_left_hip.rotation.x = lerpf(_left_hip.rotation.x, 0.0, delta * 8.0)
		_right_hip.rotation.x = lerpf(_right_hip.rotation.x, 0.0, delta * 8.0)
		return

	# 2. Skill Move 360 Ruleta / Dribble Burst
	if _skill_timer > 0.0:
		_skill_timer = maxf(0.0, _skill_timer - delta)
		_visual_root.rotation.y += delta * (TAU / 0.42)
		_body_pivot.position.y = 0.14 * sin((_skill_timer / 0.42) * PI)
		_left_shoulder.rotation = Vector3(-0.3, 0.0, 0.9)
		_right_shoulder.rotation = Vector3(-0.3, 0.0, -0.9)
		return

	# 3. Goalkeeper Lateral Dive Animation
	if _dive_timer > 0.0:
		_dive_timer = maxf(0.0, _dive_timer - delta)
		var norm_t := 1.0 - (_dive_timer / 0.72)
		var arc := sin(minf(1.0, norm_t * 1.25) * PI)
		var roll := _dive_dir * 1.32 * sin(minf(1.0, norm_t * 1.35) * PI * 0.5)
		if norm_t > 0.72:
			roll = lerpf(_dive_dir * 1.32, 0.0, (norm_t - 0.72) / 0.28)
		_body_pivot.rotation.z = roll
		_body_pivot.position.y = 0.25 + arc * 0.52
		_torso_pivot.rotation.x = 0.12
		_left_shoulder.rotation = Vector3(-2.75, 0.0, 0.22)
		_right_shoulder.rotation = Vector3(-2.75, 0.0, -0.22)
		_left_elbow.rotation.x = -0.15
		_right_elbow.rotation.x = -0.15
		_left_hip.rotation.x = 0.22
		_right_hip.rotation.x = -0.18
		_left_knee.rotation.x = 0.28
		_right_knee.rotation.x = 0.20
		return

	_body_pivot.rotation.z = lerpf(_body_pivot.rotation.z, 0.0, minf(1.0, delta * 14.0))

	# 4. Slide / Lunge Tackle Animation
	if _tackle_timer > 0.0:
		_tackle_timer = maxf(0.0, _tackle_timer - delta)
		var t_arc := sin((_tackle_timer / 0.44) * PI)
		_body_pivot.position.y = -0.34 * t_arc
		_body_pivot.rotation.x = -0.64 * t_arc
		_torso_pivot.rotation.x = 0.25 * t_arc
		_right_hip.rotation.x = -1.30 * t_arc
		_right_knee.rotation.x = 0.10 * t_arc
		_left_hip.rotation.x = 0.45 * t_arc
		_left_knee.rotation.x = 1.18 * t_arc
		_left_shoulder.rotation = Vector3(0.4 * t_arc, 0.0, 0.78 * t_arc)
		_right_shoulder.rotation = Vector3(-0.6 * t_arc, 0.0, -0.58 * t_arc)
		return

	_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.0, minf(1.0, delta * 12.0))

	# 5. Kick / Pass / Power Shot Wind-up & Follow-through
	if _kick_timer > 0.0:
		_kick_timer = maxf(0.0, _kick_timer - delta)
		var prog := 1.0 - (_kick_timer / maxf(0.01, _kick_duration))
		var amp := 1.48 if _kick_is_shot else 1.05
		var leg_swing: float
		var knee_bend: float
		var torso_twist: float
		if prog < 0.34:
			var w := prog / 0.34
			leg_swing = lerpf(0.0, 0.85 * amp, w)
			knee_bend = lerpf(0.15, 1.10, w)
			torso_twist = -0.35 * w
		else:
			var f := (prog - 0.34) / 0.66
			var snap := sin(f * PI)
			leg_swing = lerpf(0.85 * amp, -1.28 * amp, minf(1.0, f * 1.45)) * (1.0 - f * 0.35)
			knee_bend = lerpf(0.95, 0.10, minf(1.0, f * 1.6))
			torso_twist = 0.42 * snap

		_right_hip.rotation.x = leg_swing
		_right_knee.rotation.x = knee_bend
		_left_hip.rotation.x = -0.25 * sin(prog * PI)
		_left_knee.rotation.x = 0.25 * sin(prog * PI)
		_torso_pivot.rotation.y = torso_twist
		_torso_pivot.rotation.x = 0.18 * sin(prog * PI) if _kick_is_shot else 0.08 * sin(prog * PI)
		_left_shoulder.rotation = Vector3(-0.85 * sin(prog * PI), 0.0, 0.55 * sin(prog * PI))
		_right_shoulder.rotation = Vector3(0.65 * sin(prog * PI), 0.0, -0.35 * sin(prog * PI))
		_body_pivot.position.y = 0.10 * sin(prog * PI)
		return

	# 6. Running / Sprinting / Dribbling Cycle
	if horiz_speed > 0.35:
		var sprint_factor := clampf((horiz_speed - move_speed * 0.85) / maxf(1.0, sprint_speed - move_speed * 0.85), 0.0, 1.0)
		if is_sprinting:
			sprint_factor = maxf(sprint_factor, 0.78)
		var freq := lerpf(8.5, 15.2, sprint_factor) + horiz_speed * 0.42
		if has_ball:
			freq *= 1.08
		_run_phase += delta * freq

		var s := sin(_run_phase)
		var c := cos(_run_phase)
		var stride_amp := lerpf(0.68, 1.12, sprint_factor)
		if has_ball:
			stride_amp *= 0.86

		_left_hip.rotation.x = s * stride_amp
		_right_hip.rotation.x = -s * stride_amp

		var knee_amp := lerpf(0.75, 1.25, sprint_factor)
		_left_knee.rotation.x = maxf(0.08, -c * knee_amp + 0.22)
		_right_knee.rotation.x = maxf(0.08, c * knee_amp + 0.22)

		var arm_amp := lerpf(0.62, 1.05, sprint_factor)
		_left_shoulder.rotation = Vector3(-s * arm_amp, 0.0, lerpf(0.14, 0.26, sprint_factor))
		_right_shoulder.rotation = Vector3(s * arm_amp, 0.0, -lerpf(0.14, 0.26, sprint_factor))
		var elbow_bend := lerpf(-0.55, -1.05, sprint_factor)
		_left_elbow.rotation.x = elbow_bend
		_right_elbow.rotation.x = elbow_bend

		_torso_pivot.rotation.x = lerpf(0.10, 0.26, sprint_factor)
		_torso_pivot.rotation.y = s * lerpf(0.08, 0.16, sprint_factor)
		_head_pivot.rotation.x = -_torso_pivot.rotation.x * 0.55
		_body_pivot.position.y = absf(c) * lerpf(0.09, 0.16, sprint_factor)
		return

	# 7. Idle / Goalkeeper Ready Stance
	var breath := sin(_idle_phase) * 0.025
	var gk_crouch := -0.09 if is_goalkeeper else 0.0
	_body_pivot.position.y = lerpf(_body_pivot.position.y, gk_crouch + breath, minf(1.0, delta * 8.0))
	_torso_pivot.rotation.x = lerpf(_torso_pivot.rotation.x, 0.16 if is_goalkeeper else 0.02, minf(1.0, delta * 8.0))
	_torso_pivot.rotation.y = lerpf(_torso_pivot.rotation.y, 0.0, minf(1.0, delta * 8.0))
	_head_pivot.rotation.x = lerpf(_head_pivot.rotation.x, 0.0, minf(1.0, delta * 8.0))
	_left_hip.rotation.x = lerpf(_left_hip.rotation.x, -0.18 if is_goalkeeper else 0.0, minf(1.0, delta * 10.0))
	_right_hip.rotation.x = lerpf(_right_hip.rotation.x, -0.18 if is_goalkeeper else 0.0, minf(1.0, delta * 10.0))
	_left_knee.rotation.x = lerpf(_left_knee.rotation.x, 0.34 if is_goalkeeper else 0.04, minf(1.0, delta * 10.0))
	_right_knee.rotation.x = lerpf(_right_knee.rotation.x, 0.34 if is_goalkeeper else 0.04, minf(1.0, delta * 10.0))
	var idle_arm := Vector3(-0.45, 0.0, 0.38) if is_goalkeeper else Vector3(0.0, 0.0, 0.14 + breath)
	var idle_arm_r := Vector3(-0.45, 0.0, -0.38) if is_goalkeeper else Vector3(0.0, 0.0, -0.14 - breath)
	_left_shoulder.rotation = _left_shoulder.rotation.lerp(idle_arm, minf(1.0, delta * 8.0))
	_right_shoulder.rotation = _right_shoulder.rotation.lerp(idle_arm_r, minf(1.0, delta * 8.0))
	_left_elbow.rotation.x = lerpf(_left_elbow.rotation.x, -0.75 if is_goalkeeper else -0.15, minf(1.0, delta * 8.0))
	_right_elbow.rotation.x = lerpf(_right_elbow.rotation.x, -0.75 if is_goalkeeper else -0.15, minf(1.0, delta * 8.0))
