extends Node3D
## Comprehensive 3D Football Match, Set-Pieces, Penalty Shootout & Skill Drills Engine
## for Pizarra Táctica FC.

const PITCH_HALF_X := 44.0
const PITCH_HALF_Z := 28.0
const GOAL_HALF_Z := 4.8
const GOAL_HEIGHT := 3.3
const PENALTY_BOX_X := 31.0
const PENALTY_BOX_Z := 13.5

var mode := "exhibition" # "exhibition", "career", "skill_drill", "penalties", "comeback", "tournament"
var drill_type := "target_shot"
var weather := "soleado"
var difficulty_key := "aficionado"
var diff_params: Dictionary = {}
var control_mode := "jugador" # "jugador", "leyenda", "espectador"
var live_tactic := "equilibrada" # "ultra_defensiva", "equilibrada", "ataque_total"

var home_club: Dictionary
var away_club: Dictionary
var match_duration := 120.0
var elapsed_time := 0.0
var halftime_shown := false

# Match score & broadcast stats
var home_score := 0
var away_score := 0
var home_shots := 0
var away_shots := 0
var home_shots_on := 0
var away_shots_on := 0
var home_passes := 0
var away_passes := 0
var home_fouls := 0
var away_fouls := 0
var home_corners := 0
var away_corners := 0
var home_offsides := 0
var away_offsides := 0
var home_poss_time := 0.0
var away_poss_time := 0.0
var goal_scorers: Array[Dictionary] = []

# State machine
var state := "pre_match" # "pre_match", "playing", "set_piece", "goal_celebration", "goal_replay", "halftime", "full_time", "penalty_shootout"
var state_timer := 0.0
var celebration_team := 0

# Set-piece state
var sp_type := "" # "free_kick", "penalty", "corner", "throw_in", "goal_kick"
var sp_team := 0
var sp_spot := Vector3.ZERO
var sp_aim := 0.0 # -1.0 .. 1.0
var sp_power := 0.55 # oscillating 0.25 .. 1.0
var sp_power_dir := 1.0
var sp_taker: Footballer3D = null
var _throw_release_taker: Footballer3D = null
var _throw_release_timer: float = 0.0
var _throw_release_vel: Vector3 = Vector3.ZERO

# Penalty Shootout mode state
var pen_round := 1
var pen_turn := 0 # 0 = home kicks, 1 = away kicks
var pen_home_goals := 0
var pen_away_goals := 0
var pen_home_kicks := 0
var pen_away_kicks := 0
var pen_phase := "aim" # "aim", "flight", "result"
var pen_gk_choice := 0 # -1 left, 0 center, +1 right
var pen_flight_timer := 0.0
var pen_scored_this_kick := false

# Substitutions
var home_bench: Array[Dictionary] = []
var away_bench: Array[Dictionary] = []
var subs_made := 0
var away_subs_made := 0
const MAX_SUBS := 5
var _ai_sub_timer := 0.0

# Cinematic Goal Replay ring buffer (last 85 frames) + Pause Instant Replay
var _replay_buf: Array[Dictionary] = []
var _replay_idx := 0
var _replay_cam_pos := Vector3.ZERO
var _replay_goal_side := 1.0
var _replay_return_state := ""
var _replay_saved_positions: Array[Vector3] = []
var _replay_saved_ball_pos := Vector3.ZERO
var _replay_saved_ball_vel := Vector3.ZERO
var _replay_saved_owner: Footballer3D = null

# Live Jumbotron, Free-Kick Wall, Ground Aim Arrow, Quick Sub & Assist Tracking
var _jumbo_score_labels: Array[Label3D] = []
var _fk_wall_players: Array[Footballer3D] = []
var _live_aim_arrow: Node3D = null
var _live_aim_mat: StandardMaterial3D = null
var _quick_sub_btn: Button = null
var _quick_sub_out_idx := -1
var _quick_sub_accum := 0.0
var _last_passer_home: Footballer3D = null
var _last_passer_away: Footballer3D = null
var _last_scorer_player: Footballer3D = null

# Entities
var ball: SoccerBall3D
var camera: Camera3D
var players: Array[Footballer3D] = []
var home_players: Array[Footballer3D] = []
var away_players: Array[Footballer3D] = []
var controlled_player: Footballer3D = null
var legend_player: Footballer3D = null

# Animated stadium props & deformable goal nets
var _corner_flags: Array[MeshInstance3D] = []
var _crowd_mm: MultiMeshInstance3D = null
var _crowd_base_transforms: Array[Transform3D] = []
var _crowd_phases: PackedFloat32Array = PackedFloat32Array()
var _net_nodes_home: Array[MeshInstance3D] = [] # -X goal
var _net_nodes_away: Array[MeshInstance3D] = [] # +X goal
var _net_ripple_home := 0.0
var _net_ripple_away := 0.0
var _anim_clock := 0.0
var _chant_timer := 8.0

# Skill drill runtime
var drill_score := 0
var drill_combo := 0
var drill_time_left := 45.0
var drill_targets: Array[Node3D] = []
var drill_gate_idx := 0
var drill_target_teammate: Footballer3D = null
var drill_wall_nodes: Array[Node3D] = []

# HUD & Modal nodes
var hud_layer: CanvasLayer
var modal_layer: CanvasLayer
var joystick: VirtualJoystick
var radar: MatchRadarControl
var action_pad: FCActionPad
var btn_pass: Button
var btn_through: Button
var btn_shoot: Button
var btn_finesse: Button
var btn_skill: Button
var btn_sprint: Button
var btn_switch: Button
var lbl_home_score: Label
var lbl_away_score: Label
var lbl_clock: Label
var lbl_commentary: Label
var lbl_active_player: Label
var pb_stamina: ProgressBar
var btn_tactic_pill: Button
var goal_banner: PanelContainer
var lbl_goal_title: Label
var lbl_goal_sub: Label
var set_piece_bar: PanelContainer
var lbl_sp_title: Label
var pb_sp_power: ProgressBar
var lbl_sp_aim: Label
var btn_sp_exec: Button
var pre_match_modal: Control
var halftime_modal: Control
var pause_modal: Control
var fulltime_modal: Control
var replay_badge: PanelContainer

var power_bar_panel: PanelContainer
var pb_charge: ProgressBar
var lbl_charge_type: Label
var _sp_aim_arrow: Node3D = null

var _sprint_held := false
var _press_held := false
var _second_press_held := false
var _second_presser: Footballer3D = null
var _charge_action := "" # "", "shoot", "finesse", "pass", "through"
var _charge_time := 0.0
const MAX_CHARGE_TIME := 0.58
var _commentary_timer := 0.0
var _cam_shake := 0.0
var _camera_mode := "tv_clasica" # "tv_clasica", "dinamica", "tactica"
var _crowd_accum := 0.0
var _danger_sfx_cd := 0.0
var _ht_added_sec := 0.0
var _ft_added_sec := 0.0
var _last_active_hud_txt := ""
var _last_ctx_key := ""
var _selected_sub_out_idx := -1
var _last_pass_was_offside_check := false
var _offside_receiver: Footballer3D = null
var _crowd_excitement := 0.0
var _one_two_runner: Footballer3D = null
var _one_two_timer := 0.0
var _fatigue_hint_shown := false


const SettingsOverlayScript := preload("res://scripts/ui/settings_overlay.gd")
const NTDataScript := preload("res://scripts/data/national_teams_data.gd")
const ExtraLeaguesScript := preload("res://scripts/data/extra_leagues_data.gd")
const ShopDataScript := preload("res://scripts/data/shop_data.gd")
const CareerExtrasScript := preload("res://scripts/data/career_extras.gd")

var home_tactics: Dictionary = {}
var away_tactics: Dictionary = {}
var _coins_awarded := false
var _is_derby_match := false
var _bonus_coins := 0
var _bonus_reasons: Array[String] = []
var _was_trailing := false
var _goal_slowmo_timer := 0.0
var _last_sprint_tap_ms := 0
var _pass_line_mesh: MeshInstance3D
var _pass_target_ring: MeshInstance3D
var _power_bar_bg: ColorRect
var _power_bar_fill: ColorRect
var _tactic_popup: PanelContainer
var _stamina_sb_fill: StyleBoxFlat
var _hud_layer_ref: CanvasLayer
var _ref_node: Node3D
var _ref_ap: AnimationPlayer = null
var _ref_skel: Skeleton3D = null
var _ref_b_br: int = -1
var _ref_b_hip: int = -1
var _ref_hip_xz := Vector2.ZERO
var _ref_cur_anim := ""
var _ref_card_mesh: MeshInstance3D
var _ref_card_mat: StandardMaterial3D
var _ref_card_timer := 0.0
var _card_banner: PanelContainer
var _card_banner_lbl: Label
var _card_banner_timer := 0.0
var _hitstop_timer := 0.0
var _world_env: Environment = null
var _cam_attrs: CameraAttributesPractical = null
var _crowd_flags: Array[MeshInstance3D] = []
var _ball_boys: Array[Node3D] = []
var _lod_accum := 0.0
var _tv_lower_third: PanelContainer = null
var _tv_lt_title: Label = null
var _tv_lt_sub: Label = null
var _tv_lt_accent: ColorRect = null
var _tv_lt_timer := 0.0
var _match_highlights: Array[Dictionary] = []
var _trophy_stage: Node3D = null
var _walkout_timer := 0.0


func _make_match_crest(club: Dictionary, px_size: int) -> Control:
	if str(club.get("id", "")).begins_with("NT_"):
		return NTDataScript.get_flag_badge(club, px_size)
	return UiTheme.create_club_badge(club, px_size)


func _get_squad_safe(cid: String) -> Array[Dictionary]:
	if cid.begins_with("NT_"):
		var nt_sq := NTDataScript.get_squad(cid)
		if not nt_sq.is_empty():
			return nt_sq
	if ExtraLeaguesScript.is_extra_club(cid):
		return ExtraLeaguesScript.build_squad(GameData.get_club(cid))
	return GameData.generate_squad_for_club(cid)


func _sync_touch_visibility_for_gamepad(_dev := -1, _connected := false) -> void:
	if control_mode == "espectador":
		return
	var auto_hide := bool(GameData.user_settings.get("auto_hide_touch_gamepad", true))
	var has_pad := not Input.get_connected_joypads().is_empty()
	var show_touch := not (auto_hide and has_pad)
	if joystick != null:
		joystick.visible = show_touch
	if action_pad != null:
		action_pad.visible = show_touch


func _ready() -> void:
	ShopDataScript.load_user_settings_into_game()
	NTDataScript.ensure_registered(GameData)
	ExtraLeaguesScript.ensure_registered(GameData)
	if not GameData.match_config.has("ball_style") or str(GameData.match_config.get("ball_style", "clasico")) == "clasico":
		GameData.match_config["ball_style"] = ShopDataScript.get_equipped_ball_style()
	var _h_id := str(GameData.match_config.get("home_id", "IT_00"))
	var _a_id := str(GameData.match_config.get("away_id", "ES_00"))
	var _hc := GameData.get_club(_h_id)
	var _ac := GameData.get_club(_a_id)
	_is_derby_match = CareerExtrasScript.is_derby(str(_hc.get("name", "")), str(_ac.get("name", "")))
	home_tactics = ExtraLeaguesScript.get_club_tactics(_h_id, int(_hc.get("ovr", 76)))
	if mode == "career" and GameData.user_settings.has("career_tactic_style"):
		home_tactics["style"] = str(GameData.user_settings.get("career_tactic_style", "balanced"))
	away_tactics = ExtraLeaguesScript.get_club_tactics(_a_id, int(_ac.get("ovr", 76)))
	if not Input.joy_connection_changed.is_connected(_sync_touch_visibility_for_gamepad):
		Input.joy_connection_changed.connect(_sync_touch_visibility_for_gamepad)
	mode = str(GameData.match_config.get("mode", "exhibition"))
	drill_type = str(GameData.match_config.get("drill_type", "target_shot"))
	weather = str(GameData.match_config.get("weather", "soleado"))
	difficulty_key = str(GameData.match_config.get("difficulty", GameData.user_settings.get("difficulty", "aficionado")))
	diff_params = GameData.get_difficulty_params(difficulty_key)
	control_mode = str(GameData.match_config.get("control_mode", "jugador"))
	match_duration = float(GameData.match_config.get("duration_sec", GameData.user_settings.get("duration_sec", 120.0)))
	_camera_mode = str(GameData.user_settings.get("camera_mode", "tv_clasica"))
	_ht_added_sec = (float(randi_range(1, 2)) / 90.0) * match_duration
	_ft_added_sec = (float(randi_range(2, 4)) / 90.0) * match_duration
	home_club = GameData.get_club(str(GameData.match_config.get("home_id", "IT_00")))
	away_club = GameData.get_club(str(GameData.match_config.get("away_id", "ES_00")))

	# Support Historical Comeback starting score & minute
	home_score = int(GameData.match_config.get("start_home_score", 0))
	away_score = int(GameData.match_config.get("start_away_score", 0))
	var start_min := int(GameData.match_config.get("start_minute", 0))
	if start_min > 0:
		elapsed_time = (float(start_min) / 90.0) * match_duration
		if start_min >= 45:
			halftime_shown = true

	if mode == "career":
		live_tactic = CareerManager.tactic if CareerManager.tactic in ["ultra_defensiva", "equilibrada", "ataque_total"] else "equilibrada"

	_build_environment_and_lights()
	_build_stadium()
	_build_camera()
	_spawn_ball()
	_build_set_piece_aim_arrow()

	if mode == "skill_drill":
		_setup_skill_drill()
	elif mode == "penalties":
		_setup_penalty_shootout()
	else:
		_spawn_teams()

	_build_hud()
	_build_modals()
	_refresh_active_player_hud()
	_update_score_labels()

	AudioManager.set_match_ambience()
	if mode == "skill_drill":
		state = "playing"
		AudioManager.play_sfx("whistle_start", 1.0, -3.0)
		_show_commentary("¡Comienza la Prueba de Habilidad!")
	elif mode == "penalties":
		state = "penalty_shootout"
		_start_penalty_turn()
		AudioManager.play_sfx("whistle_start", 1.0, -3.0)
	else:
		state = "pre_match"
		state_timer = 3.2
		_populate_pre_match_modal()
		pre_match_modal.visible = true


func _build_environment_and_lights() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	_world_env = env
	var gfx_q := str(GameData.user_settings.get("gfx_quality", "medio"))
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.06
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 1.14
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()

	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = (gfx_q != "bajo")
	sun.shadow_bias = 0.045
	sun.shadow_normal_bias = 1.1
	if gfx_q == "alto" and not UiTheme.is_touch:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sun.directional_shadow_max_distance = 120.0
	elif gfx_q == "alto":
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.directional_shadow_max_distance = 86.0
	else:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.directional_shadow_max_distance = 58.0

	match weather:
		"noche":
			sky_mat.sky_top_color = Color(0.02, 0.04, 0.11)
			sky_mat.sky_horizon_color = Color(0.08, 0.15, 0.30)
			sky_mat.ground_bottom_color = Color(0.02, 0.03, 0.07)
			sky_mat.ground_horizon_color = Color(0.05, 0.09, 0.18)
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
			env.ambient_light_color = Color(0.40, 0.50, 0.74)
			env.ambient_light_energy = 0.48
			env.fog_enabled = (gfx_q != "bajo")
			env.fog_light_color = Color(0.08, 0.14, 0.28)
			env.fog_density = 0.0038
			env.adjustment_contrast = 1.13
			env.adjustment_saturation = 1.12
			env.tonemap_exposure = 1.08
			sun.light_color = Color(0.92, 0.96, 1.0)
			sun.light_energy = 1.04
			sun.rotation_degrees = Vector3(-56, 32, 0)
		"atardecer":
			sky_mat.sky_top_color = Color(0.20, 0.26, 0.52)
			sky_mat.sky_horizon_color = Color(0.96, 0.54, 0.26)
			sky_mat.ground_bottom_color = Color(0.18, 0.14, 0.12)
			sky_mat.ground_horizon_color = Color(0.75, 0.44, 0.28)
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
			env.ambient_light_color = Color(0.96, 0.72, 0.54)
			env.ambient_light_energy = 0.45
			env.adjustment_contrast = 1.11
			env.adjustment_saturation = 1.18
			env.tonemap_exposure = 1.07
			sun.light_color = Color(1.0, 0.74, 0.46)
			sun.light_energy = 1.14
			sun.rotation_degrees = Vector3(-24, 52, 0)
		"lluvia":
			sky_mat.sky_top_color = Color(0.18, 0.24, 0.33)
			sky_mat.sky_horizon_color = Color(0.38, 0.47, 0.56)
			sky_mat.ground_bottom_color = Color(0.10, 0.14, 0.18)
			sky_mat.ground_horizon_color = Color(0.26, 0.33, 0.42)
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
			env.ambient_light_color = Color(0.54, 0.64, 0.76)
			env.ambient_light_energy = 0.48
			env.fog_enabled = (gfx_q != "bajo")
			env.fog_light_color = Color(0.34, 0.42, 0.50)
			env.fog_density = 0.0046
			env.adjustment_contrast = 1.09
			env.adjustment_saturation = 0.96
			env.tonemap_exposure = 1.02
			sun.light_color = Color(0.84, 0.91, 1.0)
			sun.light_energy = 0.80
			sun.rotation_degrees = Vector3(-52, 28, 0)
			_spawn_rain_particles()
		"niebla":
			sky_mat.sky_top_color = Color(0.55, 0.62, 0.68)
			sky_mat.sky_horizon_color = Color(0.76, 0.81, 0.85)
			sky_mat.ground_bottom_color = Color(0.42, 0.48, 0.50)
			sky_mat.ground_horizon_color = Color(0.70, 0.76, 0.80)
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
			env.ambient_light_color = Color(0.76, 0.82, 0.86)
			env.ambient_light_energy = 0.55
			env.fog_enabled = true
			env.fog_light_color = Color(0.76, 0.82, 0.86)
			env.fog_density = 0.011
			env.adjustment_contrast = 1.03
			env.adjustment_saturation = 0.94
			sun.light_color = Color(0.92, 0.95, 0.98)
			sun.light_energy = 0.76
			sun.rotation_degrees = Vector3(-44, 30, 0)
		"nieve":
			sky_mat.sky_top_color = Color(0.46, 0.56, 0.68)
			sky_mat.sky_horizon_color = Color(0.80, 0.86, 0.92)
			sky_mat.ground_bottom_color = Color(0.72, 0.78, 0.84)
			sky_mat.ground_horizon_color = Color(0.82, 0.86, 0.90)
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
			env.ambient_light_color = Color(0.82, 0.88, 0.96)
			env.ambient_light_energy = 0.54
			env.adjustment_contrast = 1.05
			env.adjustment_saturation = 1.02
			sun.light_color = Color(0.94, 0.97, 1.0)
			sun.light_energy = 0.92
			sun.rotation_degrees = Vector3(-46, 34, 0)
			_spawn_snow_particles()
		_: # soleado
			sky_mat.sky_top_color = Color(0.13, 0.44, 0.88)
			sky_mat.sky_horizon_color = Color(0.62, 0.83, 0.98)
			sky_mat.ground_bottom_color = Color(0.12, 0.25, 0.15)
			sky_mat.ground_horizon_color = Color(0.42, 0.62, 0.72)
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
			env.ambient_light_color = Color(0.74, 0.84, 0.96)
			env.ambient_light_energy = 0.36
			env.adjustment_contrast = 1.08
			env.adjustment_saturation = 1.15
			sun.light_color = Color(1.0, 0.97, 0.90)
			sun.light_energy = 0.90
			sun.rotation_degrees = Vector3(-48, 36, 0)

	# Stadium floodlight bloom/glow on Medium & High quality
	env.glow_enabled = (gfx_q != "bajo")
	if env.glow_enabled:
		env.glow_intensity = 0.58 if weather == "noche" else (0.44 if weather == "atardecer" else 0.26)
		env.glow_bloom = 0.24 if weather == "noche" else 0.10
		env.glow_hdr_threshold = 1.05

	# Opposite-angle shadowless fill light so players' shaded sides keep 3D muscle & kit contour
	var fill_light := DirectionalLight3D.new()
	fill_light.shadow_enabled = false
	fill_light.light_color = Color(0.76, 0.86, 1.0) if weather != "atardecer" else Color(0.95, 0.78, 0.68)
	fill_light.light_energy = 0.22 if weather == "soleado" else (0.26 if weather != "noche" else 0.36)
	fill_light.rotation_degrees = Vector3(-34, -142, 0)

	sky.sky_material = sky_mat
	env.sky = sky
	we.environment = env
	add_child(we)
	add_child(sun)
	add_child(fill_light)


func _spawn_rain_particles() -> void:
	var gfx_q := str(GameData.user_settings.get("gfx_quality", "medio"))
	var rain := CPUParticles3D.new()
	rain.amount = 80 if gfx_q == "bajo" else (180 if gfx_q == "medio" else 280)
	rain.lifetime = 0.85
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(48.0, 1.0, 30.0)
	rain.position = Vector3(0, 19, 0)
	rain.direction = Vector3(-0.12, -1.0, 0.05)
	rain.spread = 3.0
	rain.initial_velocity_min = 25.0
	rain.initial_velocity_max = 31.0
	rain.gravity = Vector3(0, -10, 0)
	var drop := BoxMesh.new()
	drop.size = Vector3(0.045, 1.25, 0.045)
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color(0.78, 0.88, 1.0, 0.52)
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop.material = dmat
	rain.mesh = drop
	add_child(rain)


func _spawn_snow_particles() -> void:
	var gfx_q := str(GameData.user_settings.get("gfx_quality", "medio"))
	var snow := CPUParticles3D.new()
	snow.amount = 75 if gfx_q == "bajo" else (160 if gfx_q == "medio" else 240)
	snow.lifetime = 3.2
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = Vector3(48.0, 1.0, 30.0)
	snow.position = Vector3(0, 18, 0)
	snow.direction = Vector3(-0.18, -1.0, 0.08)
	snow.spread = 14.0
	snow.initial_velocity_min = 4.0
	snow.initial_velocity_max = 7.0
	snow.gravity = Vector3(0, -1.2, 0)
	var flake := SphereMesh.new()
	flake.radius = 0.11
	flake.height = 0.22
	flake.radial_segments = 6
	flake.rings = 4
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.95, 0.97, 1.0, 0.85)
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flake.material = smat
	snow.mesh = flake
	add_child(snow)


func _build_stadium() -> void:
	var stadium := Node3D.new()
	stadium.name = "Stadium"
	add_child(stadium)
	var gfx_q := str(GameData.user_settings.get("gfx_quality", "medio"))

	# Outer stadium track / synthetic technical apron (modern European / South American bowl look)
	var surround := MeshInstance3D.new()
	var sm_plane := PlaneMesh.new()
	sm_plane.size = Vector2(165.0, 122.0)
	surround.mesh = sm_plane
	var sur_mat := StandardMaterial3D.new()
	var home_apron := Color(home_club.get("primary", "#1f6feb")).darkened(0.68)
	sur_mat.albedo_color = Color(0.76, 0.82, 0.88) if weather == "nieve" else Color(home_apron.r * 0.55 + 0.04, home_apron.g * 0.55 + 0.08, home_apron.b * 0.55 + 0.12)
	sur_mat.roughness = 0.90
	surround.material_override = sur_mat
	surround.position = Vector3(0, -0.05, 0)
	stadium.add_child(surround)

	# Dark grass verge immediately surrounding the playing field
	var verge := MeshInstance3D.new()
	var vm_plane := PlaneMesh.new()
	vm_plane.size = Vector2(PITCH_HALF_X * 2.0 + 11.2, PITCH_HALF_Z * 2.0 + 9.2)
	verge.mesh = vm_plane
	var verge_mat := StandardMaterial3D.new()
	verge_mat.albedo_color = Color(0.78, 0.84, 0.90) if weather == "nieve" else Color(0.10, 0.28, 0.14)
	verge_mat.roughness = 0.92
	verge.material_override = verge_mat
	verge.position = Vector3(0, -0.02, 0)
	stadium.add_child(verge)

	# Main Pitch Plane with mowed grass stripes & realistic grass normal relief
	var pitch := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(PITCH_HALF_X * 2.0 + 6.0, PITCH_HALF_Z * 2.0 + 4.0)
	pitch.mesh = pm
	var pmat := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/pitch_turf.png"):
		pmat.albedo_texture = load("res://assets/textures/pitch_turf.png")
	else:
		pmat.albedo_color = Color(0.16, 0.50, 0.22)
	if gfx_q != "bajo" and ResourceLoader.exists("res://assets/textures/pitch_normal.png"):
		pmat.normal_enabled = true
		pmat.normal_texture = load("res://assets/textures/pitch_normal.png")
		pmat.normal_scale = 0.62 if gfx_q == "alto" else 0.48
	if weather == "nieve":
		pmat.albedo_color = Color(0.84, 0.90, 0.96)
	elif weather == "lluvia":
		pmat.albedo_color = Color(0.76, 0.85, 0.92)
	pmat.roughness = 0.20 if weather == "lluvia" else (0.76 if weather == "nieve" else 0.78)
	pmat.metallic_specular = 0.72 if weather == "lluvia" else 0.30
	pitch.material_override = pmat
	pitch.position = Vector3(0, 0.0, 0)
	stadium.add_child(pitch)

	# Subtle turf wear patches (goalmouths, center circle, penalty spots) & wet mud in rain
	if weather != "nieve":
		var wear_mat := StandardMaterial3D.new()
		wear_mat.albedo_color = Color(0.24, 0.18, 0.10, 0.36) if weather == "lluvia" else Color(0.32, 0.28, 0.16, 0.18)
		wear_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wear_mat.roughness = 0.38 if weather == "lluvia" else 0.92
		var wear_spots := [
			[Vector3(-PITCH_HALF_X + 2.4, 0.011, 0.0), Vector3(1.6, 1.0, 2.8)],
			[Vector3(PITCH_HALF_X - 2.4, 0.011, 0.0), Vector3(1.6, 1.0, 2.8)],
			[Vector3(0.0, 0.011, 0.0), Vector3(1.8, 1.0, 1.8)],
			[Vector3(-PITCH_HALF_X + 10.5, 0.011, 0.0), Vector3(1.1, 1.0, 1.1)],
			[Vector3(PITCH_HALF_X - 10.5, 0.011, 0.0), Vector3(1.1, 1.0, 1.1)],
		]
		for ws in wear_spots:
			var wm := MeshInstance3D.new()
			var wcm := CylinderMesh.new()
			wcm.top_radius = 1.6
			wcm.bottom_radius = 1.6
			wcm.height = 0.008
			wcm.radial_segments = 14
			wm.mesh = wcm
			wm.material_override = wear_mat
			wm.position = ws[0]
			wm.scale = ws[1]
			wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			stadium.add_child(wm)

	# Reflective Rain Puddles on pitch when raining
	if weather == "lluvia" and gfx_q != "bajo":
		var puddle_mat := StandardMaterial3D.new()
		puddle_mat.albedo_color = Color(0.34, 0.52, 0.68, 0.38)
		puddle_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		puddle_mat.roughness = 0.04
		puddle_mat.metallic = 0.42
		puddle_mat.metallic_specular = 0.95
		var puddle_list := [
			Vector3(-18, 0.015, -10), Vector3(14, 0.015, 9), Vector3(-6, 0.015, 14),
			Vector3(24, 0.015, -12), Vector3(-28, 0.015, 6), Vector3(6, 0.015, -15),
			Vector3(-34, 0.015, -4), Vector3(33, 0.015, 5),
		]
		for i_p in range(puddle_list.size()):
			var pud := MeshInstance3D.new()
			var pcm := CylinderMesh.new()
			pcm.top_radius = 2.2 + fmod(float(i_p) * 0.45, 1.1)
			pcm.bottom_radius = pcm.top_radius
			pcm.height = 0.01
			pcm.radial_segments = 16
			pud.mesh = pcm
			pud.material_override = puddle_mat
			pud.position = puddle_list[i_p]
			pud.scale = Vector3(1.35, 1.0, 0.78 + fmod(float(i_p) * 0.13, 0.35))
			pud.rotation_degrees.y = float(i_p) * 31.0
			pud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			stadium.add_child(pud)

	# 3D Goals with deformable hexagonal nets & pro rear stanchions
	_net_nodes_home.clear()
	_net_nodes_away.clear()
	_build_goal(stadium, -PITCH_HALF_X, -1.0, _net_nodes_home)
	_build_goal(stadium, PITCH_HALF_X, 1.0, _net_nodes_away)

	_build_corner_flags(stadium)
	_build_dugouts_with_staff(stadium)
	_build_perimeter_boards(stadium)
	_build_stands_and_crowd(stadium)
	_build_floodlights(stadium)


func _build_goal(parent: Node3D, x_pos: float, dir_out: float, net_store: Array[MeshInstance3D]) -> void:
	var post_mat := StandardMaterial3D.new()
	post_mat.albedo_color = Color(0.97, 0.98, 1.0)
	post_mat.roughness = 0.20
	post_mat.metallic = 0.18

	var stanchion_mat := StandardMaterial3D.new()
	stanchion_mat.albedo_color = Color(0.32, 0.36, 0.42)
	stanchion_mat.metallic = 0.45
	stanchion_mat.roughness = 0.38

	var net_mat := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/goal_net.png"):
		net_mat.albedo_texture = load("res://assets/textures/goal_net.png")
		net_mat.uv1_scale = Vector3(4.5, 2.4, 1.0)
	else:
		net_mat.albedo_color = Color(0.94, 0.96, 1.0, 0.38)
	net_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	net_mat.roughness = 0.78

	var goal_depth := 2.75
	for sz in [-1.0, 1.0]:
		var post := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.13
		cyl.bottom_radius = 0.13
		cyl.height = GOAL_HEIGHT
		cyl.radial_segments = 14
		post.mesh = cyl
		post.material_override = post_mat
		post.position = Vector3(x_pos, GOAL_HEIGHT * 0.5, sz * GOAL_HALF_Z)
		parent.add_child(post)

		# Rear tension support pole (modern stadium free-hanging net stanchion)
		var back_p := MeshInstance3D.new()
		var bc := CylinderMesh.new()
		bc.top_radius = 0.065
		bc.bottom_radius = 0.075
		bc.height = GOAL_HEIGHT + 0.45
		bc.radial_segments = 10
		back_p.mesh = bc
		back_p.material_override = stanchion_mat
		back_p.position = Vector3(x_pos + dir_out * (goal_depth + 0.32), (GOAL_HEIGHT + 0.45) * 0.5, sz * (GOAL_HALF_Z + 0.18))
		parent.add_child(back_p)

		var top_s := MeshInstance3D.new()
		var tsc := CylinderMesh.new()
		tsc.top_radius = 0.06
		tsc.bottom_radius = 0.06
		tsc.height = goal_depth
		tsc.radial_segments = 8
		top_s.mesh = tsc
		top_s.material_override = stanchion_mat
		top_s.rotation_degrees = Vector3(0, 0, 90)
		top_s.position = Vector3(x_pos + dir_out * goal_depth * 0.5, GOAL_HEIGHT, sz * GOAL_HALF_Z)
		parent.add_child(top_s)

		var bot_s := MeshInstance3D.new()
		bot_s.mesh = tsc
		bot_s.material_override = stanchion_mat
		bot_s.rotation_degrees = Vector3(0, 0, 90)
		bot_s.position = Vector3(x_pos + dir_out * goal_depth * 0.5, 0.07, sz * GOAL_HALF_Z)
		parent.add_child(bot_s)

		var snet := MeshInstance3D.new()
		var snq := QuadMesh.new()
		snq.size = Vector2(goal_depth, GOAL_HEIGHT)
		snet.mesh = snq
		snet.material_override = net_mat
		snet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		snet.position = Vector3(x_pos + dir_out * goal_depth * 0.5, GOAL_HEIGHT * 0.5, sz * GOAL_HALF_Z)
		parent.add_child(snet)
		net_store.append(snet)

	# Rear ground bar connecting bottom stanchions
	var rear_bot := MeshInstance3D.new()
	var rbc := CylinderMesh.new()
	rbc.top_radius = 0.06
	rbc.bottom_radius = 0.06
	rbc.height = GOAL_HALF_Z * 2.0 + 0.12
	rbc.radial_segments = 8
	rear_bot.mesh = rbc
	rear_bot.material_override = stanchion_mat
	rear_bot.rotation_degrees = Vector3(90, 0, 0)
	rear_bot.position = Vector3(x_pos + dir_out * goal_depth, 0.07, 0)
	parent.add_child(rear_bot)

	var bar := MeshInstance3D.new()
	var bcyl := CylinderMesh.new()
	bcyl.top_radius = 0.13
	bcyl.bottom_radius = 0.13
	bcyl.height = GOAL_HALF_Z * 2.0 + 0.26
	bcyl.radial_segments = 14
	bar.mesh = bcyl
	bar.material_override = post_mat
	bar.rotation_degrees = Vector3(90, 0, 0)
	bar.position = Vector3(x_pos, GOAL_HEIGHT, 0)
	parent.add_child(bar)

	var back_net := MeshInstance3D.new()
	var bnq := QuadMesh.new()
	bnq.size = Vector2(GOAL_HALF_Z * 2.0, GOAL_HEIGHT)
	back_net.mesh = bnq
	back_net.material_override = net_mat
	back_net.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	back_net.rotation_degrees = Vector3(0, 90, 0)
	back_net.position = Vector3(x_pos + dir_out * goal_depth, GOAL_HEIGHT * 0.5, 0)
	parent.add_child(back_net)
	net_store.append(back_net)

	var top_net := MeshInstance3D.new()
	var tnq := QuadMesh.new()
	tnq.size = Vector2(goal_depth, GOAL_HALF_Z * 2.0)
	top_net.mesh = tnq
	top_net.material_override = net_mat
	top_net.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_net.rotation_degrees = Vector3(90, 0, 0)
	top_net.position = Vector3(x_pos + dir_out * goal_depth * 0.5, GOAL_HEIGHT, 0)
	parent.add_child(top_net)
	net_store.append(top_net)


func _build_corner_flags(parent: Node3D) -> void:
	_corner_flags.clear()
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.96, 0.96, 0.98)
	pole_mat.roughness = 0.30
	var flag_mat := StandardMaterial3D.new()
	flag_mat.albedo_color = Color(home_club.get("primary", "#facc15")).lightened(0.15)
	flag_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	flag_mat.roughness = 0.55

	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var pole := MeshInstance3D.new()
			var pc := CylinderMesh.new()
			pc.top_radius = 0.036
			pc.bottom_radius = 0.042
			pc.height = 1.65
			pole.mesh = pc
			pole.material_override = pole_mat
			pole.position = Vector3(sx * PITCH_HALF_X, 0.825, sz * PITCH_HALF_Z)
			parent.add_child(pole)

			var flag := MeshInstance3D.new()
			var fm := BoxMesh.new()
			fm.size = Vector3(0.56, 0.34, 0.025)
			flag.mesh = fm
			flag.material_override = flag_mat
			flag.position = Vector3(sx * PITCH_HALF_X + 0.28, 1.46, sz * PITCH_HALF_Z)
			parent.add_child(flag)
			_corner_flags.append(flag)


func _build_dugouts_with_staff(parent: Node3D) -> void:
	var frame_mat := StandardMaterial3D.new()
	frame_mat.albedo_color = Color(0.12, 0.16, 0.22)
	frame_mat.metallic = 0.35
	frame_mat.roughness = 0.42
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.58, 0.78, 0.94, 0.30)
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.roughness = 0.12
	var seat_cols := [Color(home_club.get("primary", "#1f6feb")), Color(away_club.get("primary", "#d41a28"))]
	var suit_mat := StandardMaterial3D.new()
	suit_mat.albedo_color = Color(0.08, 0.10, 0.15)
	suit_mat.roughness = 0.65
	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.84, 0.64, 0.50)
	skin_mat.roughness = 0.60
	var hair_mat := StandardMaterial3D.new()
	hair_mat.albedo_color = Color(0.12, 0.10, 0.09)
	hair_mat.roughness = 0.75
	var tech_line_mat := StandardMaterial3D.new()
	tech_line_mat.albedo_color = Color(0.95, 0.97, 0.95, 0.85)
	tech_line_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	# Central Player Tunnel between dugouts with real home club crest
	var tunnel_z := -(PITCH_HALF_Z + 3.85)
	var t_arch := MeshInstance3D.new()
	var tam := BoxMesh.new()
	tam.size = Vector3(5.6, 2.75, 2.4)
	t_arch.mesh = tam
	t_arch.material_override = frame_mat
	t_arch.position = Vector3(0.0, 1.375, tunnel_z)
	parent.add_child(t_arch)

	var t_interior := MeshInstance3D.new()
	var tim := BoxMesh.new()
	tim.size = Vector3(4.2, 2.25, 0.18)
	t_interior.mesh = tim
	var dark_mat := StandardMaterial3D.new()
	dark_mat.albedo_color = Color(0.02, 0.03, 0.06)
	t_interior.material_override = dark_mat
	t_interior.position = Vector3(0.0, 1.12, tunnel_z + 1.16)
	parent.add_child(t_interior)

	var t_banner := MeshInstance3D.new()
	var tbm := BoxMesh.new()
	tbm.size = Vector3(5.64, 0.44, 0.12)
	t_banner.mesh = tbm
	var banner_mat := StandardMaterial3D.new()
	banner_mat.albedo_color = seat_cols[0]
	banner_mat.roughness = 0.35
	t_banner.material_override = banner_mat
	t_banner.position = Vector3(0.0, 2.52, tunnel_z + 1.22)
	parent.add_child(t_banner)

	var h_cid := str(home_club.get("id", ""))
	var crest_path := "res://assets/club_crests/%s.png" % h_cid
	if ResourceLoader.exists(crest_path):
		var c_tex := load(crest_path) as Texture2D
		if c_tex != null:
			var t_crest := MeshInstance3D.new()
			var tcq := QuadMesh.new()
			tcq.size = Vector2(0.85, 0.85)
			t_crest.mesh = tcq
			var tc_mat := StandardMaterial3D.new()
			tc_mat.albedo_texture = c_tex
			tc_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			tc_mat.roughness = 0.35
			t_crest.material_override = tc_mat
			t_crest.position = Vector3(0.0, 2.52, tunnel_z + 1.30)
			parent.add_child(t_crest)

	for idx in range(2):
		var dx := -12.0 if idx == 0 else 12.0
		var dz := -(PITCH_HALF_Z + 2.8)
		var roof := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(8.4, 0.14, 2.15)
		roof.mesh = rm
		roof.material_override = glass_mat
		roof.position = Vector3(dx, 2.28, dz)
		parent.add_child(roof)

		var back := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(8.4, 2.24, 0.14)
		back.mesh = bm
		back.material_override = frame_mat
		back.position = Vector3(dx, 1.12, dz - 0.96)
		parent.add_child(back)

		# Painted white technical area rectangle in front of each dugout
		var ta_front := MeshInstance3D.new()
		var tafm := BoxMesh.new()
		tafm.size = Vector3(9.2, 0.015, 0.10)
		ta_front.mesh = tafm
		ta_front.material_override = tech_line_mat
		ta_front.position = Vector3(dx, 0.008, -(PITCH_HALF_Z + 1.25))
		ta_front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(ta_front)

		var bench := MeshInstance3D.new()
		var bnm := BoxMesh.new()
		bnm.size = Vector3(7.5, 0.58, 0.72)
		bench.mesh = bnm
		var smat := StandardMaterial3D.new()
		smat.albedo_color = seat_cols[idx]
		smat.roughness = 0.45
		bench.material_override = smat
		bench.position = Vector3(dx, 0.36, dz - 0.36)
		parent.add_child(bench)

		# Seated substitutes wearing team training bibs (realistic human proportions)
		var bib_mat := StandardMaterial3D.new()
		bib_mat.albedo_color = Color(0.96, 0.76, 0.14) if idx == 0 else Color(0.22, 0.78, 0.98)
		bib_mat.roughness = 0.70
		for s_i in range(5):
			var sx := dx - 2.6 + float(s_i) * 1.25
			var body := MeshInstance3D.new()
			var cap := CapsuleMesh.new()
			cap.radius = 0.18
			cap.height = 0.64
			body.mesh = cap
			body.material_override = bib_mat
			body.position = Vector3(sx, 0.92, dz - 0.35)
			parent.add_child(body)

			var hd := MeshInstance3D.new()
			var sph := SphereMesh.new()
			sph.radius = 0.14
			sph.height = 0.30
			hd.mesh = sph
			hd.material_override = skin_mat
			hd.position = Vector3(sx, 1.38, dz - 0.35)
			parent.add_child(hd)

			var hr := MeshInstance3D.new()
			var hs := SphereMesh.new()
			hs.radius = 0.146
			hs.height = 0.18
			hr.mesh = hs
			hr.material_override = hair_mat
			hr.position = Vector3(sx, 1.45, dz - 0.37)
			parent.add_child(hr)

		# Standing Head Coach in technical area (realistic athletic human scale ~1.88m)
		var coach_x := dx + (3.6 if idx == 0 else -3.6)
		var clegs := MeshInstance3D.new()
		var clm := CylinderMesh.new()
		clm.top_radius = 0.15
		clm.bottom_radius = 0.12
		clm.height = 0.92
		clegs.mesh = clm
		clegs.material_override = suit_mat
		clegs.position = Vector3(coach_x, 0.46, dz + 0.85)
		parent.add_child(clegs)

		var cbody := MeshInstance3D.new()
		var ccap := CapsuleMesh.new()
		ccap.radius = 0.20
		ccap.height = 0.76
		cbody.mesh = ccap
		cbody.material_override = suit_mat
		cbody.position = Vector3(coach_x, 1.22, dz + 0.85)
		parent.add_child(cbody)

		var chd := MeshInstance3D.new()
		var csph := SphereMesh.new()
		csph.radius = 0.145
		csph.height = 0.31
		chd.mesh = csph
		chd.material_override = skin_mat
		chd.position = Vector3(coach_x, 1.74, dz + 0.85)
		parent.add_child(chd)

		var chr := MeshInstance3D.new()
		var chs := SphereMesh.new()
		chs.radius = 0.152
		chs.height = 0.18
		chr.mesh = chs
		chr.material_override = hair_mat
		chr.position = Vector3(coach_x, 1.81, dz + 0.83)
		parent.add_child(chr)

	# Animated Ball Boys around perimeter with neon bibs & spare footballs
	_ball_boys.clear()
	var bib_mat := StandardMaterial3D.new()
	bib_mat.albedo_color = Color(0.84, 0.98, 0.14)
	bib_mat.roughness = 0.65
	var spare_ball_mat := StandardMaterial3D.new()
	spare_ball_mat.albedo_color = Color(0.96, 0.97, 0.99)
	spare_ball_mat.roughness = 0.35
	var bb_spots := [
		Vector3(-PITCH_HALF_X - 3.4, 0.0, -11.0),
		Vector3(PITCH_HALF_X + 3.4, 0.0, 11.0),
		Vector3(-22.0, 0.0, PITCH_HALF_Z + 2.8),
		Vector3(22.0, 0.0, -(PITCH_HALF_Z + 2.6)),
	]
	for bpos in bb_spots:
		var bb := Node3D.new()
		bb.position = bpos
		var b_body := MeshInstance3D.new()
		var b_cap := CapsuleMesh.new()
		b_cap.radius = 0.17
		b_cap.height = 0.68
		b_body.mesh = b_cap
		b_body.material_override = bib_mat
		b_body.position = Vector3(0.0, 0.68, 0.0)
		bb.add_child(b_body)
		var b_hd := MeshInstance3D.new()
		var b_sph := SphereMesh.new()
		b_sph.radius = 0.13
		b_sph.height = 0.26
		b_hd.mesh = b_sph
		b_hd.material_override = skin_mat
		b_hd.position = Vector3(0.0, 1.16, 0.0)
		bb.add_child(b_hd)
		var spare := MeshInstance3D.new()
		var sb_m := SphereMesh.new()
		sb_m.radius = 0.22
		sb_m.height = 0.44
		spare.mesh = sb_m
		spare.material_override = spare_ball_mat
		spare.position = Vector3(0.36, 0.22, 0.12)
		bb.add_child(spare)
		parent.add_child(bb)
		_ball_boys.append(bb)


func _build_perimeter_boards(parent: Node3D) -> void:
	var bezel_mat := StandardMaterial3D.new()
	bezel_mat.albedo_color = Color(0.06, 0.09, 0.15)
	bezel_mat.roughness = 0.6

	var screen_mat := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/ad_board.png"):
		screen_mat.albedo_texture = load("res://assets/textures/ad_board.png")
		screen_mat.uv1_scale = Vector3(6.0, 1.0, 1.0)
		if weather == "noche" or weather == "atardecer":
			screen_mat.emission_enabled = true
			screen_mat.emission_texture = screen_mat.albedo_texture
			screen_mat.emission_energy_multiplier = 0.72 if weather == "noche" else 0.38
	else:
		screen_mat.albedo_color = Color(0.08, 0.16, 0.30)
	screen_mat.roughness = 0.35

	var long_w := PITCH_HALF_X * 2.0 + 7.5
	for side_z in [-1.0, 1.0]:
		var sz_f: float = float(side_z)
		var board := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(long_w, 1.35, 0.42)
		board.mesh = bm
		board.material_override = bezel_mat
		board.position = Vector3(0, 0.67, sz_f * (PITCH_HALF_Z + 4.4))
		parent.add_child(board)

		var screen := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(long_w - 0.2, 1.20)
		screen.mesh = qm
		screen.material_override = screen_mat
		screen.position = Vector3(0, 0.67, sz_f * (PITCH_HALF_Z + 4.17))
		if sz_f > 0.0:
			screen.rotation_degrees = Vector3(0, 180, 0)
		parent.add_child(screen)

	var end_w := PITCH_HALF_Z * 2.0 + 6.5
	var end_mat := screen_mat.duplicate() as StandardMaterial3D
	end_mat.uv1_scale = Vector3(4.0, 1.0, 1.0)
	for side_x in [-1.0, 1.0]:
		var sx_f: float = float(side_x)
		var eboard := MeshInstance3D.new()
		var ebm := BoxMesh.new()
		ebm.size = Vector3(0.42, 1.35, end_w)
		eboard.mesh = ebm
		eboard.material_override = bezel_mat
		eboard.position = Vector3(sx_f * (PITCH_HALF_X + 5.2), 0.67, 0)
		parent.add_child(eboard)

		var escreen := MeshInstance3D.new()
		var eqm := QuadMesh.new()
		eqm.size = Vector2(end_w - 0.2, 1.20)
		escreen.mesh = eqm
		escreen.material_override = end_mat
		escreen.position = Vector3(sx_f * (PITCH_HALF_X + 4.97), 0.67, 0)
		escreen.rotation_degrees = Vector3(0, 90 if sx_f < 0.0 else -90, 0)
		parent.add_child(escreen)


func _build_stands_and_crowd(parent: Node3D) -> void:
	var concrete_mat := StandardMaterial3D.new()
	concrete_mat.albedo_color = Color(0.16, 0.20, 0.28)
	concrete_mat.roughness = 0.88

	var fascia_mat := StandardMaterial3D.new()
	fascia_mat.albedo_color = Color(0.07, 0.11, 0.19)
	fascia_mat.roughness = 0.65

	var h_col := Color(home_club.get("primary", "#1f6feb"))
	var h_sec := Color(home_club.get("secondary", "#ffffff"))
	var a_col := Color(away_club.get("primary", "#d41a28"))

	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.84, 0.88, 0.94).lerp(h_col, 0.14)
	roof_mat.roughness = 0.42
	roof_mat.metallic = 0.14

	# Glowing club-color LED ribbon fascia (modern UEFA/EA FC stadium tier divider)
	var led_mat := StandardMaterial3D.new()
	led_mat.albedo_color = h_col.lightened(0.22)
	led_mat.emission_enabled = true
	led_mat.emission = h_col.lightened(0.18)
	led_mat.emission_energy_multiplier = 1.65 if weather == "noche" else 1.05
	led_mat.roughness = 0.25

	var roof_led_mat := StandardMaterial3D.new()
	roof_led_mat.albedo_color = Color(0.96, 0.98, 1.0)
	roof_led_mat.emission_enabled = true
	roof_led_mat.emission = Color(0.94, 0.97, 1.0)
	roof_led_mat.emission_energy_multiplier = 2.2 if weather == "noche" else 0.75

	var crowd_palette := [
		h_col, h_col.lightened(0.18), h_sec,
		a_col, Color(0.95, 0.82, 0.22), Color(0.90, 0.94, 0.98), Color(0.24, 0.72, 0.96),
	]

	var crowd_positions: Array[Vector3] = []
	var crowd_colors: Array[Color] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026

	var north_w := 102.0
	for tier in range(5):
		var y_tier := 1.1 + tier * 1.85
		var z_tier := -(PITCH_HALF_Z + 7.2 + tier * 3.1)
		var step := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(north_w, 1.85, 3.2)
		step.mesh = sm
		step.material_override = concrete_mat if tier % 2 == 0 else fascia_mat
		step.position = Vector3(0, y_tier, z_tier)
		parent.add_child(step)

		var x_cursor := -north_w * 0.48
		while x_cursor < north_w * 0.48:
			if absf(fmod(absf(x_cursor), 18.0) - 9.0) > 1.0:
				crowd_positions.append(Vector3(x_cursor + rng.randf_range(-0.28, 0.28), y_tier + 1.38, z_tier + rng.randf_range(-0.55, 0.55)))
				crowd_colors.append(crowd_palette[rng.randi_range(0, crowd_palette.size() - 1)])
			x_cursor += 1.42

	# North stand LED ribbon fascia between lower and upper tiers
	var north_led := MeshInstance3D.new()
	var nlm := BoxMesh.new()
	nlm.size = Vector3(north_w + 0.6, 0.52, 0.35)
	north_led.mesh = nlm
	north_led.material_override = led_mat
	north_led.position = Vector3(0, 6.4, -(PITCH_HALF_Z + 12.1))
	north_led.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(north_led)

	var canopy := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(north_w + 4.0, 0.55, 16.5)
	canopy.mesh = cm
	canopy.material_override = roof_mat
	canopy.position = Vector3(0, 14.5, -(PITCH_HALF_Z + 14.8))
	canopy.rotation_degrees = Vector3(-6.0, 0, 0)
	parent.add_child(canopy)

	# Sleek continuous stadium roof floodlight LED bar under front lip of canopy
	var roof_bar := MeshInstance3D.new()
	var rbm := BoxMesh.new()
	rbm.size = Vector3(north_w - 2.0, 0.28, 0.45)
	roof_bar.mesh = rbm
	roof_bar.material_override = roof_led_mat
	roof_bar.position = Vector3(0, 13.45, -(PITCH_HALF_Z + 7.1))
	roof_bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(roof_bar)

	for px in [-46.0, -23.0, 0.0, 23.0, 46.0]:
		var pil := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.36
		pm.bottom_radius = 0.44
		pm.height = 14.5
		pil.mesh = pm
		pil.material_override = fascia_mat
		pil.position = Vector3(px, 7.2, -(PITCH_HALF_Z + 22.0))
		parent.add_child(pil)

	var side_len := 64.0
	for side_x in [-1.0, 1.0]:
		var sx_f: float = float(side_x)
		for tier in range(4):
			var y_tier := 1.1 + tier * 1.85
			var x_tier: float = sx_f * (PITCH_HALF_X + 8.0 + tier * 3.1)
			var step := MeshInstance3D.new()
			var sm := BoxMesh.new()
			sm.size = Vector3(3.2, 1.85, side_len)
			step.mesh = sm
			step.material_override = concrete_mat if tier % 2 == 0 else fascia_mat
			step.position = Vector3(x_tier, y_tier, 0)
			parent.add_child(step)

			var z_cursor := -side_len * 0.47
			while z_cursor < side_len * 0.47:
				if absf(fmod(absf(z_cursor), 16.0) - 8.0) > 0.9:
					crowd_positions.append(Vector3(x_tier + rng.randf_range(-0.5, 0.5), y_tier + 1.38, z_cursor + rng.randf_range(-0.28, 0.28)))
					var c_pick: Color = h_col if (sx_f < 0 and rng.randf() < 0.65) else (a_col if (sx_f > 0 and rng.randf() < 0.65) else crowd_palette[rng.randi_range(0, crowd_palette.size() - 1)])
					crowd_colors.append(c_pick)
				z_cursor += 1.65

		# Side stand LED ribbon fascia
		var side_led := MeshInstance3D.new()
		var slm := BoxMesh.new()
		slm.size = Vector3(0.35, 0.50, side_len + 0.4)
		side_led.mesh = slm
		side_led.material_override = led_mat
		side_led.position = Vector3(sx_f * (PITCH_HALF_X + 12.8), 4.95, 0.0)
		side_led.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(side_led)

		# Side stand modern cantilevered canopy roof
		var s_canopy := MeshInstance3D.new()
		var scm := BoxMesh.new()
		scm.size = Vector3(13.5, 0.48, side_len + 4.0)
		s_canopy.mesh = scm
		s_canopy.material_override = roof_mat
		s_canopy.position = Vector3(sx_f * (PITCH_HALF_X + 14.0), 12.8, 0.0)
		s_canopy.rotation_degrees = Vector3(0.0, 0.0, sx_f * 5.5)
		parent.add_child(s_canopy)

		var s_rbar := MeshInstance3D.new()
		var srbm := BoxMesh.new()
		srbm.size = Vector3(0.38, 0.24, side_len - 2.0)
		s_rbar.mesh = srbm
		s_rbar.material_override = roof_led_mat
		s_rbar.position = Vector3(sx_f * (PITCH_HALF_X + 7.8), 11.95, 0.0)
		s_rbar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(s_rbar)

		# Closed angled NE / NW stadium bowl corner decks
		var corner_pivot := Node3D.new()
		corner_pivot.position = Vector3(sx_f * (PITCH_HALF_X + 11.8), 0.0, -(PITCH_HALF_Z + 11.2))
		corner_pivot.rotation_degrees = Vector3(0.0, -sx_f * 45.0, 0.0)
		parent.add_child(corner_pivot)

		for c_tier in range(4):
			var c_step := MeshInstance3D.new()
			var csm := BoxMesh.new()
			csm.size = Vector3(18.5, 1.85, 3.2)
			c_step.mesh = csm
			c_step.material_override = concrete_mat if c_tier % 2 == 0 else fascia_mat
			c_step.position = Vector3(0.0, 1.1 + c_tier * 1.85, -c_tier * 2.8)
			corner_pivot.add_child(c_step)

		# Giant Broadcast Stadium Jumbotron in each upper corner
		var jumbo_frame := MeshInstance3D.new()
		var jfm := BoxMesh.new()
		jfm.size = Vector3(14.2, 5.4, 0.65)
		jumbo_frame.mesh = jfm
		jumbo_frame.material_override = fascia_mat
		jumbo_frame.position = Vector3(0.0, 11.4, -7.8)
		corner_pivot.add_child(jumbo_frame)

		var jumbo_trim := MeshInstance3D.new()
		var jtm := BoxMesh.new()
		jtm.size = Vector3(14.5, 0.30, 0.72)
		jumbo_trim.mesh = jtm
		jumbo_trim.material_override = led_mat
		jumbo_trim.position = Vector3(0.0, 14.15, -7.8)
		jumbo_trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		corner_pivot.add_child(jumbo_trim)

		var jumbo_screen := MeshInstance3D.new()
		var jsm := QuadMesh.new()
		jsm.size = Vector2(13.4, 4.6)
		jumbo_screen.mesh = jsm
		var jscr_mat := StandardMaterial3D.new()
		jscr_mat.albedo_color = Color(0.04, 0.08, 0.16)
		jscr_mat.emission_enabled = true
		jscr_mat.emission = Color(0.06, 0.12, 0.24)
		jscr_mat.emission_energy_multiplier = 1.15
		jumbo_screen.material_override = jscr_mat
		jumbo_screen.position = Vector3(0.0, 11.4, -7.44)
		jumbo_screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		corner_pivot.add_child(jumbo_screen)

		var stadium_lbl := Label3D.new()
		stadium_lbl.text = str(home_club.get("stadium", "ESTADIO NACIONAL")).to_upper()
		stadium_lbl.font_size = 56
		stadium_lbl.outline_size = 6
		stadium_lbl.modulate = Color(0.98, 0.86, 0.28)
		stadium_lbl.pixel_size = 0.013
		stadium_lbl.position = Vector3(0.0, 12.45, -7.38)
		corner_pivot.add_child(stadium_lbl)

		var match_lbl := Label3D.new()
		match_lbl.text = "%s  0 - 0  %s\n1T 00'" % [str(home_club.get("short", "LOC")), str(away_club.get("short", "VIS"))]
		match_lbl.font_size = 64
		match_lbl.outline_size = 8
		match_lbl.modulate = Color(0.97, 0.99, 1.0)
		match_lbl.pixel_size = 0.014
		match_lbl.position = Vector3(0.0, 10.65, -7.38)
		corner_pivot.add_child(match_lbl)
		_jumbo_score_labels.append(match_lbl)

	var gfx_q := str(GameData.user_settings.get("gfx_quality", "medio"))
	var step_stride := 2 if gfx_q == "bajo" else 1
	var kept_pos: Array[Vector3] = []
	var kept_col: Array[Color] = []
	for i in range(0, crowd_positions.size(), step_stride):
		kept_pos.append(crowd_positions[i])
		kept_col.append(crowd_colors[i])

	_crowd_mm = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var spec_mesh := CapsuleMesh.new()
	spec_mesh.radius = 0.36
	spec_mesh.height = 1.15
	spec_mesh.radial_segments = 6
	spec_mesh.rings = 3
	mm.mesh = spec_mesh
	mm.instance_count = kept_pos.size()

	_crowd_base_transforms.clear()
	_crowd_phases.resize(kept_pos.size())
	for i in range(kept_pos.size()):
		var t := Transform3D(Basis.IDENTITY, kept_pos[i])
		_crowd_base_transforms.append(t)
		_crowd_phases[i] = rng.randf() * TAU
		mm.set_instance_transform(i, t)
		mm.set_instance_color(i, kept_col[i])

	var crowd_mat := StandardMaterial3D.new()
	crowd_mat.vertex_color_use_as_albedo = true
	crowd_mat.roughness = 0.65
	_crowd_mm.multimesh = mm
	_crowd_mm.material_override = crowd_mat
	_crowd_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(_crowd_mm)

	# Club Tifos & Banner Drapes on North & Side Stands
	var tifo_h_mat := StandardMaterial3D.new()
	tifo_h_mat.albedo_color = h_col.lerp(h_sec, 0.16)
	tifo_h_mat.roughness = 0.72
	var tifo_a_mat := StandardMaterial3D.new()
	tifo_a_mat.albedo_color = a_col.lerp(Color.WHITE, 0.12)
	tifo_a_mat.roughness = 0.72
	for t_x in [-28.0, 0.0, 28.0]:
		var tifo := MeshInstance3D.new()
		var tbm := BoxMesh.new()
		tbm.size = Vector3(13.5, 1.55, 0.18)
		tifo.mesh = tbm
		tifo.material_override = tifo_h_mat if t_x <= 0.0 else tifo_a_mat
		tifo.position = Vector3(t_x, 2.05, -(PITCH_HALF_Z + 5.65))
		tifo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(tifo)
		var t_lbl := Label3D.new()
		t_lbl.text = str(home_club.get("name", "LOCAL")).to_upper() if t_x <= 0.0 else str(away_club.get("name", "VISITANTE")).to_upper()
		t_lbl.font_size = 44
		t_lbl.outline_size = 6
		t_lbl.modulate = Color(0.98, 0.99, 1.0)
		t_lbl.pixel_size = 0.014
		t_lbl.position = Vector3(t_x, 2.08, -(PITCH_HALF_Z + 5.52))
		parent.add_child(t_lbl)

	# Waving supporter flags in the stands (animated in _animate_stadium_props)
	_crowd_flags.clear()
	if gfx_q != "bajo":
		var flag_count := 10 if gfx_q == "medio" else 18
		for fi in range(flag_count):
			var fx := lerpf(-44.0, 44.0, float(fi) / float(maxi(1, flag_count - 1)))
			var f_home := (fi % 3 != 2)
			var f_pole := MeshInstance3D.new()
			var fpm := CylinderMesh.new()
			fpm.top_radius = 0.03
			fpm.bottom_radius = 0.04
			fpm.height = 3.2
			fpm.radial_segments = 6
			f_pole.mesh = fpm
			f_pole.material_override = fascia_mat
			f_pole.position = Vector3(fx, 4.4 + float(fi % 3) * 1.8, -(PITCH_HALF_Z + 9.0 + float(fi % 3) * 3.1))
			f_pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			parent.add_child(f_pole)

			var flag_cloth := MeshInstance3D.new()
			var fcm := BoxMesh.new()
			fcm.size = Vector3(1.55, 0.95, 0.04)
			flag_cloth.mesh = fcm
			var fc_mat := StandardMaterial3D.new()
			fc_mat.albedo_color = h_col.lightened(0.12) if f_home else a_col.lightened(0.12)
			fc_mat.roughness = 0.55
			flag_cloth.material_override = fc_mat
			flag_cloth.position = Vector3(0.78, 1.05, 0.0)
			flag_cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			f_pole.add_child(flag_cloth)
			_crowd_flags.append(f_pole)


func _build_floodlights(parent: Node3D) -> void:
	var gfx_q := str(GameData.user_settings.get("gfx_quality", "medio"))
	var tower_mat := StandardMaterial3D.new()
	tower_mat.albedo_color = Color(0.66, 0.72, 0.80)
	tower_mat.metallic = 0.35
	tower_mat.roughness = 0.45

	var bulb_mat := StandardMaterial3D.new()
	bulb_mat.albedo_color = Color(1.0, 0.98, 0.92)
	bulb_mat.emission_enabled = true
	bulb_mat.emission = Color(1.0, 0.96, 0.86)
	bulb_mat.emission_energy_multiplier = 3.8 if weather == "noche" else (2.1 if weather == "atardecer" else 0.75)

	var beam_mat: StandardMaterial3D = null
	var flare_mat: StandardMaterial3D = null
	if (weather == "noche" or weather == "atardecer") and gfx_q != "bajo":
		beam_mat = StandardMaterial3D.new()
		beam_mat.albedo_color = Color(0.86, 0.93, 1.0, 0.065) if weather == "noche" else Color(1.0, 0.86, 0.64, 0.05)
		beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		beam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		beam_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED

		flare_mat = StandardMaterial3D.new()
		flare_mat.albedo_color = Color(1.0, 0.96, 0.86, 0.36 if weather == "noche" else 0.24)
		flare_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		flare_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		flare_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		flare_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		flare_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED

	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var base_pos := Vector3(sx * (PITCH_HALF_X + 12.5), 0.0, sz * (PITCH_HALF_Z + 11.5))
			var pole := MeshInstance3D.new()
			var pm_cyl := CylinderMesh.new()
			pm_cyl.top_radius = 0.38
			pm_cyl.bottom_radius = 0.75
			pm_cyl.height = 26.0
			pm_cyl.radial_segments = 10
			pole.mesh = pm_cyl
			pole.material_override = tower_mat
			pole.position = base_pos + Vector3(0, 13.0, 0)
			parent.add_child(pole)

			var frame := MeshInstance3D.new()
			var fm := BoxMesh.new()
			fm.size = Vector3(6.2, 3.0, 0.85)
			frame.mesh = fm
			frame.material_override = tower_mat
			var head_pos := base_pos + Vector3(-sx * 1.2, 25.5, -sz * 1.0)
			frame.position = head_pos
			frame.look_at_from_position(head_pos, Vector3(0, 0, 0), Vector3.UP)
			parent.add_child(frame)

			var head := MeshInstance3D.new()
			var hm := BoxMesh.new()
			hm.size = Vector3(5.6, 2.4, 0.4)
			head.mesh = hm
			head.material_override = bulb_mat
			var lamp_pos := head_pos + (Vector3(0, 0, 0) - head_pos).normalized() * 0.48
			head.position = lamp_pos
			head.look_at_from_position(lamp_pos, Vector3(0, 0, 0), Vector3.UP)
			parent.add_child(head)

			if beam_mat != null:
				var beam_pivot := Node3D.new()
				beam_pivot.position = lamp_pos
				beam_pivot.look_at_from_position(lamp_pos, Vector3(0, 0, 0), Vector3.UP)
				var beam := MeshInstance3D.new()
				var b_cone := CylinderMesh.new()
				b_cone.top_radius = 1.6
				b_cone.bottom_radius = 12.5
				b_cone.height = 34.0
				b_cone.radial_segments = 14
				b_cone.cap_top = false
				b_cone.cap_bottom = false
				beam.mesh = b_cone
				beam.material_override = beam_mat
				beam.rotation_degrees = Vector3(90.0, 0.0, 0.0)
				beam.position = Vector3(0.0, 0.0, -17.0)
				beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				beam_pivot.add_child(beam)
				parent.add_child(beam_pivot)

				var flare := MeshInstance3D.new()
				var fq := QuadMesh.new()
				fq.size = Vector2(11.5, 11.5)
				flare.mesh = fq
				flare.material_override = flare_mat
				flare.position = lamp_pos
				flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				parent.add_child(flare)

	if weather == "noche":
		for lx in [-22.0, 22.0]:
			var omni := OmniLight3D.new()
			omni.position = Vector3(lx, 20.0, 0.0)
			omni.light_color = Color(0.95, 0.98, 1.0)
			omni.light_energy = 1.08
			omni.omni_range = 54.0
			parent.add_child(omni)


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.fov = 44.0
	camera.position = Vector3(0, 24.5, 33.5)
	_cam_attrs = CameraAttributesPractical.new()
	_cam_attrs.dof_blur_far_enabled = false
	_cam_attrs.dof_blur_far_distance = 22.0
	_cam_attrs.dof_blur_far_transition = 14.0
	_cam_attrs.dof_blur_amount = 0.14
	camera.attributes = _cam_attrs
	add_child(camera)
	camera.look_at(Vector3(0, 0.5, 0), Vector3.UP)


func _spawn_ball() -> void:
	ball = SoccerBall3D.new()
	ball.name = "SoccerBall"
	ball.add_to_group("pf_entity")
	ball.is_wet_pitch = (weather == "lluvia")
	ball.is_snow_pitch = (weather == "nieve")
	ball.set_pieces_enabled = (mode not in ["skill_drill", "penalties"])
	add_child(ball)
	ball.reset_to(Vector3.ZERO)


func _build_set_piece_aim_arrow() -> void:
	_sp_aim_arrow = Node3D.new()
	_sp_aim_arrow.visible = false
	var arrow_mat := StandardMaterial3D.new()
	arrow_mat.albedo_color = Color(0.98, 0.82, 0.16, 0.88)
	arrow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	arrow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var shaft := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(0.32, 0.05, 4.6)
	shaft.mesh = sm
	shaft.material_override = arrow_mat
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shaft.position = Vector3(0.0, 0.08, 2.8)
	_sp_aim_arrow.add_child(shaft)

	var tip := MeshInstance3D.new()
	var tm := PrismMesh.new()
	tm.size = Vector3(1.05, 1.35, 0.08)
	tip.mesh = tm
	tip.material_override = arrow_mat
	tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tip.rotation_degrees = Vector3(90, 0, 0)
	tip.position = Vector3(0.0, 0.08, 5.6)
	_sp_aim_arrow.add_child(tip)
	add_child(_sp_aim_arrow)


func _update_set_piece_aim_arrow(origin: Vector3, dir: Vector3, power_norm: float) -> void:
	if _sp_aim_arrow == null:
		return
	var flat := Vector3(dir.x, 0.0, dir.z)
	if flat.length_squared() < 0.001:
		flat = Vector3(1.0, 0.0, 0.0)
	flat = flat.normalized()
	_sp_aim_arrow.visible = true
	_sp_aim_arrow.position = Vector3(origin.x, 0.02, origin.z)
	_sp_aim_arrow.rotation = Vector3(0.0, atan2(flat.x, flat.z), 0.0)
	var len_scale := lerpf(0.75, 1.45, clampf(power_norm, 0.0, 1.0))
	_sp_aim_arrow.scale = Vector3(1.0, 1.0, len_scale)


func _haptic(duration_ms: int) -> void:
	if UiTheme.is_touch and duration_ms > 0:
		Input.vibrate_handheld(duration_ms)


func _spawn_teams() -> void:
	var h_squad := CareerManager.squad if (mode == "career" and not CareerManager.squad.is_empty()) else _get_squad_safe(str(home_club["id"]))
	var a_squad := _get_squad_safe(str(away_club["id"]))

	# Filter available players (non-injured, non-suspended from CareerManager OR OTA suspensions store)
	var avail_home: Array[Dictionary] = []
	var suspended_names: Array[String] = []
	for p in h_squad:
		var pname := str(p.get("name", ""))
		var ban_ota := ShopDataScript.get_suspension_games(CareerManager.active_slot, pname) if mode == "career" else 0
		if int(p.get("injured_weeks", 0)) <= 0 and int(p.get("suspended_matches", 0)) <= 0 and ban_ota <= 0:
			avail_home.append(p)
		elif ban_ota > 0:
			suspended_names.append(pname)
	if avail_home.size() < 11:
		avail_home = h_squad.duplicate()

	home_bench.clear()
	for bi in range(11, avail_home.size()):
		home_bench.append(avail_home[bi])

	away_bench.clear()
	for abi in range(11, a_squad.size()):
		away_bench.append(a_squad[abi])
	away_subs_made = 0
	_ai_sub_timer = 0.0

	var h_form_key := CareerManager.formation if mode == "career" else "4-3-3"
	var form_keys := GameData.FORMATIONS.keys()
	var a_form_key := str(form_keys[abs(hash(str(away_club["id"]))) % form_keys.size()])

	var h_form: Dictionary = GameData.FORMATIONS.get(h_form_key, GameData.FORMATIONS["4-3-3"])
	var a_form: Dictionary = GameData.FORMATIONS.get(a_form_key, GameData.FORMATIONS["4-4-2"])
	var h_pts: Array = h_form["positions"]
	var h_roles: Array = h_form.get("roles", [])
	var a_pts: Array = a_form["positions"]
	var a_roles: Array = a_form.get("roles", [])

	var h_pri := Color(home_club.get("primary", "#1f6feb"))
	var h_sec := Color(home_club.get("secondary", "#ffffff"))
	var h_check_pri := h_pri
	var shop_kit_ov: Dictionary = ShopDataScript.get_equipped_kit_override()
	if not shop_kit_ov.is_empty():
		h_check_pri = shop_kit_ov["primary"]
	var a_pri := Color(away_club.get("primary", "#d41a28"))
	var a_sec := Color(away_club.get("secondary", "#ffffff"))
	if Vector3(h_check_pri.r, h_check_pri.g, h_check_pri.b).distance_to(Vector3(a_pri.r, a_pri.g, a_pri.b)) < 0.44:
		a_pri = a_sec
		a_sec = Color(0.12, 0.15, 0.22)
		if Vector3(h_check_pri.r, h_check_pri.g, h_check_pri.b).distance_to(Vector3(a_pri.r, a_pri.g, a_pri.b)) < 0.40:
			a_pri = Color(0.95, 0.84, 0.14) if h_check_pri.get_luminance() < 0.55 else Color(0.10, 0.16, 0.34)
			a_sec = Color(0.10, 0.12, 0.18) if a_pri.get_luminance() > 0.50 else Color(0.96, 0.97, 0.99)

	var h_cid := str(home_club.get("id", ""))
	var a_cid := str(away_club.get("id", ""))
	for i in range(11):
		var h_fp: Vector2 = h_pts[i % h_pts.size()]
		var h_role := str(h_roles[i]) if i < h_roles.size() else ("GK" if i == 0 else "CM")
		var hp := Footballer3D.new()
		hp.setup_character(0, i == 0, avail_home[i % avail_home.size()], h_pri, h_sec, int(home_club.get("pattern", 0)), h_role, h_cid)
		hp.formation_uv = h_fp
		var hx := lerpf(-PITCH_HALF_X + 2.2, -1.8, h_fp.x)
		var hz := lerpf(-PITCH_HALF_Z + 3.2, PITCH_HALF_Z - 3.2, h_fp.y)
		hp.home_pos = Vector3(hx, 0.0, hz)
		hp.position = hp.home_pos
		add_child(hp)
		players.append(hp)
		home_players.append(hp)

		var a_fp: Vector2 = a_pts[i % a_pts.size()]
		var a_role := str(a_roles[i]) if i < a_roles.size() else ("GK" if i == 0 else "CM")
		var ap := Footballer3D.new()
		ap.setup_character(1, i == 0, a_squad[i % a_squad.size()], a_pri, a_sec, int(away_club.get("pattern", 1)), a_role, a_cid)
		ap.formation_uv = a_fp
		var ax := lerpf(PITCH_HALF_X - 2.2, 1.8, a_fp.x)
		var az := lerpf(PITCH_HALF_Z - 3.2, -PITCH_HALF_Z + 3.2, a_fp.y)
		ap.home_pos = Vector3(ax, 0.0, az)
		ap.position = ap.home_pos
		add_child(ap)
		players.append(ap)
		away_players.append(ap)

	# Assign captains (highest OVR outfield player per side) & initial rain wetness
	for team_arr in [home_players, away_players]:
		var best_cap: Footballer3D = null
		for p_c in team_arr:
			if weather == "lluvia":
				p_c.set_wetness(0.85)
			if not p_c.is_goalkeeper and (best_cap == null or p_c.ovr > best_cap.ovr):
				best_cap = p_c
		if best_cap != null:
			best_cap.set_captain(true)

	if control_mode == "leyenda":
		legend_player = home_players[9] # Star striker
		_select_controlled_player(legend_player)
	elif control_mode == "espectador":
		_select_controlled_player(null)
	else:
		var kickoff_p := _find_nearest_player(home_players, Vector3.ZERO, true)
		_select_controlled_player(kickoff_p if kickoff_p != null else home_players[9])


func _setup_penalty_shootout() -> void:
	var h_cid := str(home_club.get("id", ""))
	var a_cid := str(away_club.get("id", ""))
	var h_squad := GameData.generate_squad_for_club(h_cid)
	var a_squad := GameData.generate_squad_for_club(a_cid)
	var h_pri := Color(home_club.get("primary", "#1f6feb"))
	var h_sec := Color(home_club.get("secondary", "#ffffff"))
	var a_pri := Color(away_club.get("primary", "#d41a28"))
	var a_sec := Color(away_club.get("secondary", "#ffffff"))

	var h_gk := Footballer3D.new()
	h_gk.setup_character(0, true, h_squad[0], h_pri, h_sec, 0, "GK", h_cid)
	add_child(h_gk)
	players.append(h_gk)
	home_players.append(h_gk)

	var h_st := Footballer3D.new()
	h_st.setup_character(0, false, h_squad[9], h_pri, h_sec, int(home_club.get("pattern", 0)), "ST", h_cid)
	add_child(h_st)
	players.append(h_st)
	home_players.append(h_st)

	var a_gk := Footballer3D.new()
	a_gk.setup_character(1, true, a_squad[0], a_pri, a_sec, 0, "GK", a_cid)
	add_child(a_gk)
	players.append(a_gk)
	away_players.append(a_gk)

	var a_st := Footballer3D.new()
	a_st.setup_character(1, false, a_squad[9], a_pri, a_sec, int(away_club.get("pattern", 1)), "ST", a_cid)
	add_child(a_st)
	players.append(a_st)
	away_players.append(a_st)

	pen_round = 1
	pen_turn = 0
	pen_home_goals = 0
	pen_away_goals = 0
	pen_home_kicks = 0
	pen_away_kicks = 0


func _start_penalty_turn() -> void:
	pen_phase = "aim"
	sp_aim = 0.0
	sp_power = 0.55
	sp_power_dir = 1.0
	pen_gk_choice = 0
	pen_scored_this_kick = false
	var spot := Vector3(PITCH_HALF_X - 11.0, 0.0, 0.0)
	ball.reset_to(spot)

	var h_gk := home_players[0]
	var h_st := home_players[1]
	var a_gk := away_players[0]
	var a_st := away_players[1]
	for p in players:
		p.reset_pose()

	if pen_turn == 0:
		# Player kicks into +X goal
		h_st.position = spot + Vector3(-2.6, 0.0, 0.0)
		h_st.facing_dir = Vector3(1, 0, 0)
		a_gk.position = Vector3(PITCH_HALF_X - 1.2, 0.0, 0.0)
		a_gk.facing_dir = Vector3(-1, 0, 0)
		h_gk.position = Vector3(0, 0, -24)
		a_st.position = Vector3(0, 0, 24)
		_select_controlled_player(h_st)
		_show_set_piece_ui("PENAL (RONDA %d) — TU TURNO DE PATEAR" % pen_round, "PATEAR")
	else:
		# AI kicks into +X goal, Player dives as GK!
		a_st.position = spot + Vector3(-2.6, 0.0, 0.0)
		a_st.facing_dir = Vector3(1, 0, 0)
		h_gk.position = Vector3(PITCH_HALF_X - 1.2, 0.0, 0.0)
		h_gk.facing_dir = Vector3(-1, 0, 0)
		a_gk.position = Vector3(0, 0, -24)
		h_st.position = Vector3(0, 0, 24)
		_select_controlled_player(h_gk)
		var gk_hint := "PENAL (RONDA %d) — APUNTA CON EL JOYSTICK PARA LANZARTE" if UiTheme.is_touch else "PENAL (RONDA %d) — ELIGE A QUÉ LADO LANZARTE (A/D)"
		_show_set_piece_ui(gk_hint % pen_round, "LANZARSE")


func _setup_skill_drill() -> void:
	drill_score = 0
	drill_combo = 0
	drill_time_left = 45.0
	var h_cid := str(home_club.get("id", ""))
	var h_squad := GameData.generate_squad_for_club(h_cid)
	var h_pri := Color(home_club.get("primary", "#1f6feb"))
	var h_sec := Color(home_club.get("secondary", "#ffffff"))

	var striker := Footballer3D.new()
	striker.setup_character(0, false, h_squad[9], h_pri, h_sec, int(home_club.get("pattern", 0)), "ST", h_cid)
	striker.position = Vector3(-6.0, 0, 0)
	add_child(striker)
	players.append(striker)
	home_players.append(striker)
	_select_controlled_player(striker)

	if drill_type == "target_shot":
		ball.reset_to(Vector3(18.0, 0, 0))
		striker.position = Vector3(16.0, 0, 0)
		_spawn_goal_target()
	elif drill_type == "slalom":
		ball.reset_to(Vector3(-24.0, 0, 0))
		striker.position = Vector3(-25.8, 0, 0)
		_spawn_slalom_gates()
	elif drill_type == "free_kick_drill":
		ball.reset_to(Vector3(21.0, 0, 0))
		striker.position = Vector3(19.0, 0, 0)
		_spawn_goal_target()
		_spawn_free_kick_wall(Vector3(30.0, 0.0, 0.0))
	elif drill_type == "crossing_drill":
		ball.reset_to(Vector3(28.0, 0, -18.0))
		striker.position = Vector3(26.5, 0, -18.0)
		var finisher := Footballer3D.new()
		finisher.setup_character(0, false, h_squad[10], h_pri, h_sec, int(home_club.get("pattern", 0)), "ST", h_cid)
		finisher.position = Vector3(34.0, 0, 0.0)
		finisher.home_pos = finisher.position
		add_child(finisher)
		players.append(finisher)
		home_players.append(finisher)
		drill_target_teammate = finisher
		finisher.set_pass_target(true)
	else: # precision_pass
		ball.reset_to(Vector3(0, 0, 0))
		striker.position = Vector3(-1.5, 0, 0)
		for idx in range(3):
			var mate := Footballer3D.new()
			mate.setup_character(0, false, h_squad[5 + idx], h_pri, h_sec, int(home_club.get("pattern", 0)), "CM", h_cid)
			mate.position = Vector3(12.0 + idx * 6.0, 0, -11.0 + idx * 11.0)
			mate.home_pos = mate.position
			add_child(mate)
			players.append(mate)
			home_players.append(mate)
		_pick_next_pass_target()


func _spawn_free_kick_wall(center: Vector3) -> void:
	for w in drill_wall_nodes:
		if is_instance_valid(w):
			w.queue_free()
	drill_wall_nodes.clear()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.88, 0.22, 0.26)
	for i in range(-1, 2):
		var dummy := MeshInstance3D.new()
		var cm := CapsuleMesh.new()
		cm.radius = 0.36
		cm.height = 1.75
		dummy.mesh = cm
		dummy.material_override = mat
		dummy.position = center + Vector3(0.0, 0.95, float(i) * 1.15)
		add_child(dummy)
		drill_wall_nodes.append(dummy)


func _spawn_goal_target() -> void:
	for n in drill_targets:
		if is_instance_valid(n):
			n.queue_free()
	drill_targets.clear()
	var tgt := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.72
	tm.outer_radius = 1.05
	tgt.mesh = tm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.98, 0.76, 0.14)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.72, 0.10)
	mat.emission_energy_multiplier = 2.0
	tgt.material_override = mat
	tgt.rotation_degrees = Vector3(0, 0, 90)
	tgt.position = Vector3(PITCH_HALF_X - 0.3, randf_range(1.1, 2.5), randf_range(-GOAL_HALF_Z + 1.2, GOAL_HALF_Z - 1.2))
	add_child(tgt)
	drill_targets.append(tgt)


func _spawn_slalom_gates() -> void:
	for n in drill_targets:
		if is_instance_valid(n):
			n.queue_free()
	drill_targets.clear()
	drill_gate_idx = 0
	var xs := [-14.0, -2.0, 10.0, 22.0]
	var zs := [-7.0, 7.0, -6.0, 5.5]
	for i in range(xs.size()):
		var gate := MeshInstance3D.new()
		var gm := CylinderMesh.new()
		gm.top_radius = 2.0
		gm.bottom_radius = 2.0
		gm.height = 0.18
		gate.mesh = gm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.08, 0.92, 0.52, 0.65)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.emission_enabled = true
		mat.emission = Color(0.08, 0.92, 0.52)
		gate.material_override = mat
		gate.position = Vector3(xs[i], 0.1, zs[i])
		add_child(gate)
		drill_targets.append(gate)


func _pick_next_pass_target() -> void:
	for p in home_players:
		p.set_pass_target(false)
	var mates: Array[Footballer3D] = []
	for p in home_players:
		if p != controlled_player:
			mates.append(p)
	if not mates.is_empty():
		drill_target_teammate = mates[randi_range(0, mates.size() - 1)]
		drill_target_teammate.set_pass_target(true)


func _select_controlled_player(p: Footballer3D) -> void:
	if controlled_player != null and is_instance_valid(controlled_player):
		controlled_player.set_selected(false)
	controlled_player = p
	if controlled_player != null:
		controlled_player.set_selected(true)
	_refresh_active_player_hud()


func _refresh_active_player_hud() -> void:
	if lbl_active_player == null:
		return
	var next_txt := ""
	if control_mode == "espectador":
		next_txt = "MODO ESPECTADOR (DT EN VIVO)"
		if pb_stamina != null and pb_stamina.visible:
			pb_stamina.visible = false
	elif controlled_player != null:
		var card_tag := " 🟨" if controlled_player.yellow_cards == 1 else ""
		var tired_tag := " • CANSADO" if controlled_player.stamina < 0.30 else ""
		next_txt = "#%d %s (%s)%s%s" % [
			controlled_player.jersey_number,
			controlled_player.player_name,
			controlled_player.tactical_role,
			card_tag,
			tired_tag
		]
		if pb_stamina != null:
			if not pb_stamina.visible:
				pb_stamina.visible = true
			var st_v := controlled_player.stamina
			pb_stamina.value = st_v * 100.0
			if _stamina_sb_fill == null:
				_stamina_sb_fill = StyleBoxFlat.new()
				_stamina_sb_fill.corner_radius_top_left = 4
				_stamina_sb_fill.corner_radius_top_right = 4
				_stamina_sb_fill.corner_radius_bottom_left = 4
				_stamina_sb_fill.corner_radius_bottom_right = 4
				pb_stamina.add_theme_stylebox_override("fill", _stamina_sb_fill)
			_stamina_sb_fill.bg_color = Color(0.10, 0.88, 0.50) if st_v > 0.55 else (Color(0.96, 0.78, 0.16) if st_v > 0.30 else Color(0.95, 0.25, 0.25))
	if next_txt != _last_active_hud_txt:
		_last_active_hud_txt = next_txt
		lbl_active_player.text = next_txt


func _update_score_labels() -> void:
	if mode == "penalties":
		if lbl_home_score != null:
			lbl_home_score.text = str(pen_home_goals)
		if lbl_away_score != null:
			lbl_away_score.text = str(pen_away_goals)
		if lbl_clock != null:
			lbl_clock.text = "PEN R%d" % pen_round
	else:
		if lbl_home_score != null:
			lbl_home_score.text = str(home_score)
		if lbl_away_score != null:
			lbl_away_score.text = str(away_score)


func _physics_process(delta: float) -> void:
	if _hitstop_timer > 0.0:
		_hitstop_timer = maxf(0.0, _hitstop_timer - delta)
		return
	if _goal_slowmo_timer > 0.0:
		_goal_slowmo_timer = maxf(0.0, _goal_slowmo_timer - delta / maxf(0.1, Engine.time_scale))
		if _goal_slowmo_timer <= 0.0:
			Engine.time_scale = 1.0
	if _card_banner_timer > 0.0:
		_card_banner_timer = maxf(0.0, _card_banner_timer - delta)
		if _card_banner_timer <= 0.0 and _card_banner != null:
			_card_banner.visible = false
	_anim_clock += delta
	_animate_stadium_props(state == "goal_celebration" or state == "goal_replay", delta)
	_update_gameplay_polish(delta)
	_update_referee(delta)

	if _commentary_timer > 0.0:
		_commentary_timer -= delta
		if _commentary_timer <= 0.0 and lbl_commentary != null:
			lbl_commentary.text = ""

	if state == "full_time" or state == "halftime":
		return

	if state == "pre_match":
		state_timer -= delta
		_update_camera(delta, false)
		if state_timer <= 0.0:
			_dismiss_pre_match()
		return

	if state == "penalty_shootout":
		_step_penalty_shootout(delta)
		return

	if state == "set_piece":
		_step_set_piece(delta)
		return

	if state == "goal_celebration":
		state_timer -= delta
		# Scorer sprints toward nearest corner flag while celebrating teammates converge!
		var corner_x := (PITCH_HALF_X - 4.0) if celebration_team == 0 else (-PITCH_HALF_X + 4.0)
		var corner_z := (PITCH_HALF_Z - 4.0) if (ball.position.z >= 0.0) else (-PITCH_HALF_Z + 4.0)
		var celeb_hub := Vector3(corner_x, 0.0, corner_z)
		if _last_scorer_player != null and is_instance_valid(_last_scorer_player):
			var sc_diff := celeb_hub - _last_scorer_player.position
			sc_diff.y = 0.0
			if sc_diff.length() > 1.8:
				_last_scorer_player.velocity = sc_diff.normalized() * 6.5
				_last_scorer_player.position += _last_scorer_player.velocity * delta
			else:
				_last_scorer_player.velocity = Vector3.ZERO
			celeb_hub = _last_scorer_player.position
		for p in players:
			if p.team_id == celebration_team and p != _last_scorer_player and not p.is_goalkeeper and not p.is_sent_off:
				var to_sc := celeb_hub - p.position
				to_sc.y = 0.0
				if to_sc.length() > 3.2 and to_sc.length() < 26.0:
					p.velocity = to_sc.normalized() * 5.8
					p.position += p.velocity * delta
				else:
					p.velocity = Vector3.ZERO
			elif p.team_id != celebration_team:
				p.velocity = Vector3.ZERO
			p.update_animation(delta, p.team_id == celebration_team, p.team_id != celebration_team)
		_update_camera(delta, true)
		if state_timer <= 0.0:
			goal_banner.visible = false
			if not _replay_buf.is_empty():
				_start_goal_replay()
			else:
				_reset_kickoff()
				state = "playing"
		return

	if state == "goal_replay":
		_step_goal_replay(delta)
		return

	# Playing state
	if mode == "skill_drill":
		_step_skill_drill(delta)
	else:
		_step_full_match(delta)


func _animate_stadium_props(cheering: bool, delta: float) -> void:
	for i in range(_corner_flags.size()):
		var fl := _corner_flags[i]
		if is_instance_valid(fl):
			fl.rotation.y = sin(_anim_clock * 4.2 + float(i) * 1.5) * 0.24

	# Waving supporter flags in the stands
	var flag_speed := 9.2 if cheering else (5.4 if _crowd_excitement > 0.2 else 3.1)
	var flag_amp := 0.34 if cheering else 0.16
	for fi in range(_crowd_flags.size()):
		var fp := _crowd_flags[fi]
		if is_instance_valid(fp):
			fp.rotation.z = sin(_anim_clock * flag_speed + float(fi) * 0.9) * flag_amp
			fp.rotation.y = cos(_anim_clock * (flag_speed * 0.65) + float(fi) * 1.3) * 0.28

	# Ball boys track the ball smoothly
	if ball != null:
		for bb in _ball_boys:
			if is_instance_valid(bb):
				var to_b := ball.position - bb.position
				to_b.y = 0.0
				if to_b.length_squared() > 0.5:
					bb.rotation.y = lerp_angle(bb.rotation.y, atan2(to_b.x, to_b.z), minf(1.0, delta * 3.5))

	# Throttled player distance LOD & progressive match sweat (~3 Hz)
	_lod_accum += delta
	if _lod_accum >= 0.32 and camera != null:
		_lod_accum = 0.0
		var gfx_q := str(GameData.user_settings.get("gfx_quality", "medio"))
		var cam_p := camera.global_position
		var sweat := 0.85 if weather == "lluvia" else clampf((elapsed_time / maxf(1.0, match_duration)) * 0.38, 0.0, 0.38)
		for pl in players:
			if is_instance_valid(pl):
				pl.apply_distance_lod(cam_p.distance_to(pl.global_position), gfx_q)
				if weather != "lluvia":
					pl.set_wetness(sweat)

	# Deformable goal nets multi-axis spring bulge
	if _net_ripple_home > 0.0:
		_net_ripple_home = maxf(0.0, _net_ripple_home - delta * 1.25)
		var env_w := _net_ripple_home * _net_ripple_home
		var wx := 1.0 + sin(_anim_clock * 26.0) * 0.18 * env_w + 0.10 * env_w
		var wy := 1.0 + cos(_anim_clock * 22.0) * 0.07 * env_w
		var wz := 1.0 + sin(_anim_clock * 31.0 + 0.8) * 0.11 * env_w
		for n in _net_nodes_home:
			if is_instance_valid(n):
				n.scale = Vector3(wx, wy, wz)
	if _net_ripple_away > 0.0:
		_net_ripple_away = maxf(0.0, _net_ripple_away - delta * 1.25)
		var env_w2 := _net_ripple_away * _net_ripple_away
		var wx2 := 1.0 + sin(_anim_clock * 26.0) * 0.18 * env_w2 + 0.10 * env_w2
		var wy2 := 1.0 + cos(_anim_clock * 22.0) * 0.07 * env_w2
		var wz2 := 1.0 + sin(_anim_clock * 31.0 + 0.8) * 0.11 * env_w2
		for n in _net_nodes_away:
			if is_instance_valid(n):
				n.scale = Vector3(wx2, wy2, wz2)

	# Reactive periodic crowd chants + danger-zone tension during play
	if state == "playing" and mode != "skill_drill":
		_chant_timer -= delta
		if _chant_timer <= 0.0:
			_chant_timer = randf_range(12.0, 20.0)
			AudioManager.play_sfx("crowd_chant", randf_range(0.95, 1.05), -9.0)
		if _danger_sfx_cd > 0.0:
			_danger_sfx_cd = maxf(0.0, _danger_sfx_cd - delta)
		elif ball != null and absf(ball.position.x) > PENALTY_BOX_X + 2.0 and absf(ball.position.z) < PENALTY_BOX_Z:
			_danger_sfx_cd = 9.0
			AudioManager.play_sfx("crowd_gasp", randf_range(0.96, 1.04), -11.0)

	# Decay crowd excitement
	if _crowd_excitement > 0.0:
		_crowd_excitement = maxf(0.0, _crowd_excitement - delta * 0.45)

	# Quick 1-2 wall-pass runner bursts forward into open space
	if _one_two_timer > 0.0 and _one_two_runner != null and is_instance_valid(_one_two_runner) and not _one_two_runner.is_sent_off:
		_one_two_timer = maxf(0.0, _one_two_timer - delta)
		if _one_two_runner != controlled_player and state == "playing":
			var atk_x := 1.0 if _one_two_runner.team_id == 0 else -1.0
			var run_dir := Vector3(atk_x, 0.0, 0.0)
			_one_two_runner.velocity = _one_two_runner.velocity.lerp(run_dir * _one_two_runner.sprint_speed * 0.94, minf(1.0, delta * 9.0))
			_one_two_runner.is_sprinting = true
	else:
		_one_two_runner = null

	# Late-game fatigue substitution hint
	if not _fatigue_hint_shown and state == "playing" and elapsed_time > match_duration * 0.66:
		for hp in home_players:
			if not hp.is_goalkeeper and not hp.is_sent_off and hp.stamina < 0.28:
				_fatigue_hint_shown = true
				_show_commentary("Cambio recomendado: %s está fatigado." % hp.player_name)
				break

	# Throttled MultiMesh crowd wave (~15 Hz normal, ~30 Hz celebrating/intense moments) for smooth Android FPS
	if _crowd_mm != null and _crowd_mm.multimesh != null:
		_crowd_accum += delta
		var late_hype := elapsed_time > match_duration * 0.88
		var excited := cheering or _crowd_excitement > 0.25 or late_hype
		var interval := 0.033 if excited else 0.066
		if _crowd_accum >= interval:
			_crowd_accum = 0.0
			var mm := _crowd_mm.multimesh
			var amp := 0.48 if cheering else (lerpf(0.08, 0.34, _crowd_excitement) if _crowd_excitement > 0.05 else (0.18 if late_hype else 0.06))
			var freq := 10.8 if cheering else (lerpf(2.8, 7.6, _crowd_excitement) if _crowd_excitement > 0.05 else (5.2 if late_hype else 2.2))
			for i in range(_crowd_base_transforms.size()):
				var base_t := _crowd_base_transforms[i]
				var bob := absf(sin(_anim_clock * freq + _crowd_phases[i])) * amp
				base_t.origin.y += bob
				mm.set_instance_transform(i, base_t)


func _record_replay_frame() -> void:
	var frame := {
		"ball": ball.position,
		"p_pos": [],
		"p_vel": [],
	}
	var p_arr: Array = frame["p_pos"]
	var v_arr: Array = frame["p_vel"]
	for p in players:
		p_arr.append(p.position)
		v_arr.append(p.velocity)
	_replay_buf.append(frame)
	if _replay_buf.size() > 80:
		_replay_buf.pop_front()


func _start_goal_replay() -> void:
	_replay_return_state = ""
	state = "goal_replay"
	_replay_idx = 0
	state_timer = 2.6
	_replay_goal_side = 1.0 if celebration_team == 0 else -1.0
	_replay_cam_pos = Vector3(_replay_goal_side * (PITCH_HALF_X - 10.0), 4.8, 13.5)
	for p in players:
		p.reset_pose()
	if replay_badge != null:
		replay_badge.visible = true


func _start_instant_replay_from_pause() -> void:
	if _replay_buf.is_empty():
		return
	get_tree().paused = false
	pause_modal.visible = false
	_replay_return_state = state
	_replay_saved_positions.clear()
	for p in players:
		_replay_saved_positions.append(p.position)
	_replay_saved_ball_pos = ball.position
	_replay_saved_ball_vel = ball.velocity
	_replay_saved_owner = ball.owner_player
	state = "goal_replay"
	_replay_idx = 0
	state_timer = 2.8
	var bp := ball.position
	_replay_cam_pos = Vector3(clampf(bp.x, -32.0, 32.0), 6.2, clampf(bp.z + 15.0, 10.0, 26.0))
	for p in players:
		p.reset_pose()
	if replay_badge != null:
		replay_badge.visible = true


func _finish_goal_replay() -> void:
	if state != "goal_replay":
		return
	if replay_badge != null:
		replay_badge.visible = false
	if not _replay_return_state.is_empty():
		var ret := _replay_return_state
		_replay_return_state = ""
		for i in range(mini(players.size(), _replay_saved_positions.size())):
			players[i].position = _replay_saved_positions[i]
		ball.position = _replay_saved_ball_pos
		ball.velocity = _replay_saved_ball_vel
		ball.owner_player = _replay_saved_owner
		state = ret
		return
	_replay_buf.clear()
	_reset_kickoff()
	state = "playing"


func _step_goal_replay(delta: float) -> void:
	state_timer -= delta
	if _replay_idx < _replay_buf.size():
		var f: Dictionary = _replay_buf[_replay_idx]
		ball.position = f["ball"]
		var p_arr: Array = f["p_pos"]
		var v_arr: Array = f.get("p_vel", [])
		for i in range(mini(players.size(), p_arr.size())):
			players[i].position = p_arr[i]
			if i < v_arr.size():
				players[i].velocity = v_arr[i]
				if _replay_idx == 0 and (v_arr[i] as Vector3).length_squared() > 0.25:
					players[i].snap_facing(v_arr[i])
			players[i].update_animation(delta * 0.48, false, false)
		# Slow-mo playback (~32 fps)
		if int(_anim_clock * 60.0) % 2 == 0:
			_replay_idx += 1
	# Cinematic sweeping behind-goal angle
	_replay_cam_pos.z = lerpf(_replay_cam_pos.z, -9.0, delta * 0.55)
	camera.position = camera.position.lerp(_replay_cam_pos, minf(1.0, delta * 6.0))
	camera.look_at(ball.position + Vector3(0, 0.6, 0), Vector3.UP)

	if state_timer <= 0.0 or _replay_idx >= _replay_buf.size():
		_finish_goal_replay()


func _step_full_match(delta: float) -> void:
	elapsed_time += delta
	_update_clock_ui()
	_record_replay_frame()

	# Halftime check at 45' + added stoppage time
	if not halftime_shown and elapsed_time >= match_duration * 0.5 + _ht_added_sec:
		halftime_shown = true
		elapsed_time = match_duration * 0.5
		_trigger_halftime()
		return

	if elapsed_time >= match_duration + _ft_added_sec:
		_end_match()
		return

	# Possession tracking & smart switching (respects control_mode!)
	if ball.owner_player != null and ball.owner_player.team_id == 1:
		away_poss_time += delta
		if control_mode == "jugador":
			var nearest := _find_nearest_player(home_players, ball.position, true)
			if nearest != null and nearest != controlled_player:
				if controlled_player == null or nearest.position.distance_to(ball.position) + 3.8 < controlled_player.position.distance_to(ball.position):
					_select_controlled_player(nearest)
	elif ball.owner_player != null and ball.owner_player.team_id == 0:
		home_poss_time += delta
		if control_mode == "jugador" and ball.owner_player != controlled_player and not ball.owner_player.is_goalkeeper:
			_select_controlled_player(ball.owner_player)
	else:
		if control_mode == "jugador":
			var nearest_loose := _find_nearest_player(home_players, ball.position, true)
			if nearest_loose != null and nearest_loose != controlled_player:
				if controlled_player == null or nearest_loose.position.distance_to(ball.position) + 4.5 < controlled_player.position.distance_to(ball.position):
					_select_controlled_player(nearest_loose)

	var home_press := _get_top_two_nearest(home_players, ball.position)
	var away_press := _get_top_two_nearest(away_players, ball.position)

	var spd_scale := clampf(float(GameData.user_settings.get("match_speed", 0.82)), 0.65, 1.15)
	var play_dt := delta * spd_scale

	if control_mode != "espectador":
		_step_charge_bar(delta)
		_update_second_presser()
		_handle_player_movement(play_dt)

	for p in players:
		if p.is_sent_off:
			continue
		p.has_ball = (ball.owner_player == p)
		if p == controlled_player and control_mode != "espectador":
			continue
		var press_pair := home_press if p.team_id == 0 else away_press
		_step_ai_player(p, play_dt, press_pair)

	# Sync SaqueBanda throw-in: hold ball between L_Hand and R_Hand until t ≈ 0.90s release!
	if _throw_release_taker != null:
		if not is_instance_valid(_throw_release_taker):
			_throw_release_taker = null
		else:
			_throw_release_timer -= play_dt
			_throw_release_taker.velocity = Vector3.ZERO
			ball.owner_player = null
			ball.velocity = Vector3.ZERO
			ball.pickup_lock_timer = 0.28
			ball.global_position = _throw_release_taker.get_throw_hands_world_pos()
			if _throw_release_timer <= 0.0:
				var tk := _throw_release_taker
				_throw_release_taker = null
				ball.kick(_throw_release_vel, null, 0.22, false)
				ball.last_touch_team = tk.team_id
				ball.last_touch_name = tk.player_name
				ball.last_kicker = tk
				AudioManager.play_sfx("kick_pass", 1.15, -5.0)
	else:
		_check_ball_pickup()

	var evt := ""
	if _throw_release_taker == null:
		evt = ball.step_physics(play_dt, PITCH_HALF_X, PITCH_HALF_Z, GOAL_HALF_Z, GOAL_HEIGHT)
	match evt:
		"goal_home":
			home_score += 1
			home_shots_on += 1
			_net_ripple_away = 1.0
			AudioManager.play_sfx("net_swish", 1.0, -2.0)
			_trigger_goal(0)
		"goal_away":
			away_score += 1
			away_shots_on += 1
			_net_ripple_home = 1.0
			AudioManager.play_sfx("net_swish", 1.0, -2.0)
			_trigger_goal(1)
		"throw_in":
			var taker_team := 1 - ball.last_touch_team
			var spot := Vector3(clampf(ball.position.x, -PITCH_HALF_X + 2.0, PITCH_HALF_X - 2.0), 0.0, signf(ball.position.z) * (PITCH_HALF_Z - 0.5))
			_start_set_piece("throw_in", taker_team, spot)
		"corner_home":
			home_corners += 1
			_start_set_piece("corner", 0, Vector3(PITCH_HALF_X - 0.8, 0.0, signf(ball.position.z) * (PITCH_HALF_Z - 0.8)))
		"corner_away":
			away_corners += 1
			_start_set_piece("corner", 1, Vector3(-PITCH_HALF_X + 0.8, 0.0, signf(ball.position.z) * (PITCH_HALF_Z - 0.8)))
		"goal_kick_home":
			_start_set_piece("goal_kick", 0, Vector3(-PITCH_HALF_X + 5.5, 0.0, 0.0))
		"goal_kick_away":
			_start_set_piece("goal_kick", 1, Vector3(PITCH_HALF_X - 5.5, 0.0, 0.0))
		"post_hit":
			_haptic(55)
			_cam_shake = 0.36
			_show_commentary("¡AL PALO! ¡Se salvó la portería por milímetros!")

	# Highlight best pass teammate using live stick/keyboard aim
	for p in home_players:
		p.set_pass_target(false)
	if controlled_player != null and ball.owner_player == controlled_player:
		var aim := _get_input_aim_dir(controlled_player.facing_dir)
		var best := _find_best_pass_target(controlled_player, aim)
		if best != null:
			best.set_pass_target(true)

	# Contextual HUD button labels + Live Aim Arrow + Quick Sub + AI Substitutions
	_update_contextual_buttons()
	_refresh_active_player_hud()
	_update_live_aim_arrow()
	_update_quick_sub_ui(delta)
	_step_ai_substitutions(delta)

	var ball_owner := ball.owner_player
	for p in players:
		p.look_target_world = ball.position
		p.has_look_target = true
		p.is_calling_pass = (p == _one_two_runner and _one_two_timer > 0.0 and p != ball_owner)
		p.is_jockeying = (ball_owner != null and ball_owner.team_id != p.team_id and not p.is_goalkeeper and p.position.distance_squared_to(ball_owner.position) < 42.25)
		p.update_animation(play_dt, false, false)

	if radar != null and radar.visible:
		radar.update_radar(home_players, away_players, controlled_player, ball)

	_update_camera(delta, false)


func _update_contextual_buttons() -> void:
	var has_poss := (controlled_player != null and ball.owner_player == controlled_player)
	var key := "%s_%d" % [control_mode, 1 if has_poss else 0]
	if key == _last_ctx_key:
		return
	_last_ctx_key = key
	if action_pad != null:
		action_pad.set_context(has_poss, control_mode == "leyenda")


func _start_set_piece(s_type: String, s_team: int, spot: Vector3) -> void:
	_reset_live_inputs()
	_throw_release_taker = null
	_throw_release_timer = 0.0
	state = "set_piece"
	sp_type = s_type
	sp_team = s_team
	sp_spot = spot
	sp_aim = 0.0
	sp_power = 0.55
	sp_power_dir = 1.0
	state_timer = 1.15 # AI delay

	ball.reset_to(spot)
	var list := home_players if s_team == 0 else away_players
	if s_type == "goal_kick":
		sp_taker = list[0]
	else:
		sp_taker = _find_nearest_player(list, spot, true)
	if sp_taker == null:
		sp_taker = list[1]

	var attack_dir := 1.0 if s_team == 0 else -1.0
	for p in players:
		if p.is_sent_off:
			continue
		p.reset_pose()
		if p == sp_taker:
			if s_type == "throw_in":
				var in_z := -signf(spot.z)
				if absf(in_z) < 0.5:
					in_z = 1.0
				p.position = Vector3(spot.x, 0.0, spot.z - in_z * 0.55)
				p.snap_facing(Vector3(attack_dir * 0.35, 0.0, in_z))
			else:
				p.position = spot + Vector3(-attack_dir * 1.6, 0.0, 0.0)
				p.snap_facing(Vector3(attack_dir, 0.0, 0.0))
		elif not p.is_goalkeeper:
			# Pull players into realistic set-piece positions
			if s_type == "penalty":
				p.position.x = clampf(p.home_pos.x, -PENALTY_BOX_X + 2.0, PENALTY_BOX_X - 2.0)
			elif s_type == "corner":
				var box_x := (PITCH_HALF_X - 8.5) if s_team == 0 else (-PITCH_HALF_X + 8.5)
				if p.tactical_role in ["ST", "LW", "RW", "CB", "CAM"]:
					p.position = Vector3(box_x + randf_range(-4.5, 3.0), 0.0, randf_range(-7.5, 7.5))
			elif p.position.distance_to(spot) < 6.0:
				p.position += (p.position - spot).normalized() * 6.5

	# Build a 3-4 player defensive wall on direct free kicks within 28m of goal!
	_fk_wall_players.clear()
	if s_type == "free_kick":
		var goal_pos := Vector3(attack_dir * PITCH_HALF_X, 0.0, 0.0)
		var fk_dist := spot.distance_to(goal_pos)
		if fk_dist < 28.0:
			var to_g := (goal_pos - spot).normalized()
			var perp := Vector3(-to_g.z, 0.0, to_g.x).normalized()
			var wall_center := spot + to_g * minf(9.15, fk_dist * 0.58)
			var def_list := away_players if s_team == 0 else home_players
			var cands: Array[Footballer3D] = []
			for dp in def_list:
				if not dp.is_goalkeeper and not dp.is_sent_off:
					cands.append(dp)
			cands.sort_custom(func(a: Footballer3D, b: Footballer3D) -> bool: return a.position.distance_squared_to(wall_center) < b.position.distance_squared_to(wall_center))
			var wall_n := mini(4 if fk_dist < 22.0 else 3, cands.size())
			for wi in range(wall_n):
				var wp := cands[wi]
				var lat := (float(wi) - float(wall_n - 1) * 0.5) * 0.88
				wp.position = wall_center + perp * lat
				wp.position.x = clampf(wp.position.x, -PITCH_HALF_X + 2.0, PITCH_HALF_X - 2.0)
				wp.position.z = clampf(wp.position.z, -PITCH_HALF_Z + 2.0, PITCH_HALF_Z - 2.0)
				wp.snap_facing(-to_g)
				_fk_wall_players.append(wp)

	var labels := {
		"free_kick": "TIRO LIBRE",
		"penalty": "¡PENAL!",
		"corner": "TIRO DE ESQUINA",
		"throw_in": "SAQUE LATERAL",
		"goal_kick": "SAQUE DE META",
	}
	var team_n := str(home_club["short"]) if s_team == 0 else str(away_club["short"])
	_show_commentary("%s para %s" % [str(labels.get(s_type, "BALÓN PARADO")), team_n])

	if s_team == 0 and control_mode != "espectador":
		_select_controlled_player(sp_taker)
		var sp_hint := "%s — APUNTA CON EL JOYSTICK Y PULSA EJECUTAR" if UiTheme.is_touch else "%s — APUNTA (A/D) Y PULSA EJECUTAR (ESPACIO/K)"
		_show_set_piece_ui(sp_hint % str(labels.get(s_type, "BALÓN PARADO")), "EJECUTAR")
	else:
		_hide_set_piece_ui()


func _step_set_piece(delta: float) -> void:
	for p in players:
		p.update_animation(delta, false, false)
	_update_camera(delta, false)

	if sp_team == 0 and control_mode != "espectador":
		var kb := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		var joy := joystick.output_vector if joystick != null else Vector2.ZERO
		var pad := Vector2.ZERO
		if not Input.get_connected_joypads().is_empty():
			pad = Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
			if pad.length() < 0.18:
				pad = Vector2.ZERO
		var mv := joy if joy.length() > 0.1 else (pad if pad.length() > 0.1 else kb)
		sp_aim = clampf(sp_aim + mv.x * delta * 1.4, -1.0, 1.0)
		sp_power += sp_power_dir * delta * 0.95
		if sp_power >= 1.0:
			sp_power = 1.0
			sp_power_dir = -1.0
		elif sp_power <= 0.25:
			sp_power = 0.25
			sp_power_dir = 1.0
		if pb_sp_power != null:
			pb_sp_power.value = sp_power * 100.0
		if lbl_sp_aim != null:
			var aim_txt := "IZQUIERDA" if sp_aim < -0.25 else ("DERECHA" if sp_aim > 0.25 else "CENTRO")
			lbl_sp_aim.text = "Dirección: %s  |  Potencia: %d%%" % [aim_txt, int(sp_power * 100.0)]
		# Drive 3D pitch aim arrow
		var arrow_dir := Vector3(1.0, 0.0, sp_aim * 0.65)
		if sp_type == "penalty":
			arrow_dir = Vector3(PITCH_HALF_X, 0.0, sp_aim * (GOAL_HALF_Z - 0.65)) - ball.position
		elif sp_type == "free_kick" and absf(PITCH_HALF_X - sp_spot.x) < 26.0:
			arrow_dir = Vector3(PITCH_HALF_X, 0.0, sp_aim * (GOAL_HALF_Z - 0.5)) - ball.position
		elif sp_type == "corner":
			arrow_dir = Vector3(PITCH_HALF_X - 8.5, 0.0, sp_aim * 6.5) - ball.position
		elif sp_type == "throw_in":
			arrow_dir = Vector3(sp_aim * 0.85 + 0.35, 0.0, -signf(sp_spot.z))
		_update_set_piece_aim_arrow(ball.position, arrow_dir, (sp_power - 0.25) / 0.75)
	else:
		if _sp_aim_arrow != null:
			_sp_aim_arrow.visible = false
		state_timer -= delta
		if state_timer <= 0.0:
			sp_aim = randf_range(-0.75, 0.75)
			sp_power = randf_range(0.62, 0.88)
			_execute_set_piece()


func _execute_set_piece() -> void:
	_hide_set_piece_ui()
	var attack_dir := 1.0 if sp_team == 0 else -1.0
	var pwr_mult := lerpf(0.75, 1.22, sp_power)

	if sp_type == "penalty":
		var tgt := Vector3(attack_dir * PITCH_HALF_X, 1.2 + sp_power * 1.1, sp_aim * (GOAL_HALF_Z - 0.65))
		var d := (tgt - ball.position)
		d.y = 0
		ball.kick(Vector3(d.normalized().x * 34.0 * pwr_mult, 4.2 + sp_power * 3.5, d.normalized().z * 34.0 * pwr_mult), sp_taker, 0.22, true, -sp_aim * 5.0, true)
		if sp_team == 0:
			home_shots += 1
		else:
			away_shots += 1
		AudioManager.play_sfx("kick_shot", 1.0, -2.0)
	elif sp_type == "free_kick":
		var dist_to_goal := absf(attack_dir * PITCH_HALF_X - sp_spot.x)
		for wp in _fk_wall_players:
			if is_instance_valid(wp) and not wp.is_sent_off:
				wp.trigger_header()
		_fk_wall_players.clear()
		if dist_to_goal < 28.0:
			var tgt := Vector3(attack_dir * PITCH_HALF_X, 1.8, sp_aim * (GOAL_HALF_Z - 0.5))
			var d := (tgt - ball.position)
			d.y = 0
			ball.kick(Vector3(d.normalized().x * 30.0 * pwr_mult, 7.2 + sp_power * 3.0, d.normalized().z * 30.0 * pwr_mult), sp_taker, 0.25, true, -sp_aim * 9.5, true)
			if sp_team == 0:
				home_shots += 1
			else:
				away_shots += 1
			AudioManager.play_sfx("kick_shot", 0.96, -2.0)
		else:
			var dir := Vector3(attack_dir, 0.0, sp_aim * 0.65).normalized()
			ball.kick(Vector3(dir.x * 26.0 * pwr_mult, 5.5, dir.z * 26.0 * pwr_mult), sp_taker, 0.24, false)
			AudioManager.play_sfx("kick_pass", 1.0, -3.0)
	elif sp_type == "corner":
		if sp_taker != null:
			sp_taker.trigger_corner_kick()
		var box_target := Vector3(attack_dir * (PITCH_HALF_X - 8.5), 0.0, sp_aim * 6.5)
		var d := (box_target - ball.position)
		d.y = 0
		ball.kick(Vector3(d.normalized().x * 22.0 * pwr_mult, 8.8, d.normalized().z * 22.0 * pwr_mult), sp_taker, 0.25, false, -signf(sp_spot.z) * 6.0)
		AudioManager.play_sfx("kick_pass", 0.95, -3.0)
	elif sp_type == "throw_in":
		var in_z := -signf(sp_spot.z)
		if absf(in_z) < 0.5:
			in_z = 1.0
		var dir := Vector3(sp_aim * 0.85 + attack_dir * 0.35, 0.0, in_z).normalized()
		var throw_vel := Vector3(dir.x * 16.0 * pwr_mult, 4.2, dir.z * 16.0 * pwr_mult)
		if sp_taker != null:
			sp_taker.snap_facing(dir)
			sp_taker.trigger_throw_in()
			_throw_release_taker = sp_taker
			_throw_release_timer = 0.90
			_throw_release_vel = throw_vel
			ball.owner_player = null
			ball.velocity = Vector3.ZERO
			ball.pickup_lock_timer = 1.0
			ball.global_position = sp_taker.get_throw_hands_world_pos()
		else:
			ball.kick(throw_vel, null, 0.20, false)
			AudioManager.play_sfx("kick_pass", 1.15, -5.0)
	else: # goal_kick
		var dir := Vector3(attack_dir, 0.0, sp_aim * 0.55).normalized()
		ball.kick(Vector3(dir.x * 31.0 * pwr_mult, 9.0, dir.z * 31.0 * pwr_mult), sp_taker, 0.28, true)
		AudioManager.play_sfx("kick_shot", 0.92, -3.0)

	state = "playing"


func _step_penalty_shootout(delta: float) -> void:
	for p in players:
		p.update_animation(delta, false, false)

	var cam_target := Vector3(PITCH_HALF_X - 18.0, 5.2, 0.0)
	if pen_turn == 1:
		cam_target = Vector3(PITCH_HALF_X - 19.5, 4.6, 0.0)
	camera.position = camera.position.lerp(cam_target, minf(1.0, delta * 5.0))
	camera.look_at(Vector3(PITCH_HALF_X, 1.5, 0.0), Vector3.UP)

	if pen_phase == "aim":
		var kb := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		var joy := joystick.output_vector if joystick != null else Vector2.ZERO
		var mv := joy if joy.length() > 0.1 else kb
		sp_aim = clampf(sp_aim + mv.x * delta * 1.6, -1.0, 1.0)
		sp_power += sp_power_dir * delta * 1.15
		if sp_power >= 1.0:
			sp_power = 1.0
			sp_power_dir = -1.0
		elif sp_power <= 0.25:
			sp_power = 0.25
			sp_power_dir = 1.0
		if pb_sp_power != null:
			pb_sp_power.value = sp_power * 100.0
		if lbl_sp_aim != null:
			var aim_txt := "IZQUIERDA" if sp_aim < -0.25 else ("DERECHA" if sp_aim > 0.25 else "CENTRO")
			if pen_turn == 0:
				lbl_sp_aim.text = "Apunta: %s  |  Potencia: %d%%" % [aim_txt, int(sp_power * 100.0)]
				var pen_dir := Vector3(PITCH_HALF_X, 0.0, sp_aim * (GOAL_HALF_Z - 0.55)) - ball.position
				_update_set_piece_aim_arrow(ball.position, pen_dir, (sp_power - 0.25) / 0.75)
			else:
				lbl_sp_aim.text = "Lanzarte hacia: %s" % aim_txt
				if _sp_aim_arrow != null:
					_sp_aim_arrow.visible = false
	elif pen_phase == "flight":
		pen_flight_timer -= delta
		var gk := away_players[0] if pen_turn == 0 else home_players[0]
		if gk.is_diving():
			gk.position += gk.velocity * delta
			gk.position.z = clampf(gk.position.z, -GOAL_HALF_Z, GOAL_HALF_Z)
		var evt := ball.step_physics(delta, PITCH_HALF_X, PITCH_HALF_Z, GOAL_HALF_Z, GOAL_HEIGHT)
		# Check GK save
		if ball.position.distance_to(gk.position + Vector3(0, 1.0, 0)) < 1.95 and ball.velocity.x > 0.0:
			ball.velocity.x = -ball.velocity.x * 0.45
			ball.velocity.y = 4.0
			AudioManager.play_sfx("kick_pass", 0.85, -3.0)
			AudioManager.play_sfx("crowd_gasp", 1.0, -4.0)
			_show_commentary("¡ATAJADÓN DEL ARQUERO!")
			pen_phase = "result"
			state_timer = 1.4
			pen_scored_this_kick = false
		elif evt == "goal_home":
			pen_scored_this_kick = true
			_net_ripple_away = 1.0
			AudioManager.play_sfx("net_swish", 1.0, -2.0)
			AudioManager.play_sfx("goal", 1.0, -3.0)
			_show_commentary("¡GOL DE PENAL!")
			pen_phase = "result"
			state_timer = 1.4
		elif pen_flight_timer <= 0.0:
			_show_commentary("¡FUERA! ¡Erró el penal!")
			AudioManager.play_sfx("crowd_gasp", 1.0, -4.0)
			pen_phase = "result"
			state_timer = 1.4
	elif pen_phase == "result":
		state_timer -= delta
		if state_timer <= 0.0:
			if pen_turn == 0:
				pen_home_kicks += 1
				if pen_scored_this_kick:
					pen_home_goals += 1
				pen_turn = 1
			else:
				pen_away_kicks += 1
				if pen_scored_this_kick:
					pen_away_goals += 1
				pen_turn = 0
				pen_round += 1
			_update_score_labels()
			# Check shootout winner (5 rounds + sudden death)
			var h_rem := maxi(0, 5 - pen_home_kicks)
			var a_rem := maxi(0, 5 - pen_away_kicks)
			var decided := false
			if pen_home_kicks <= 5 and pen_away_kicks <= 5:
				if pen_home_goals > pen_away_goals + a_rem or pen_away_goals > pen_home_goals + h_rem:
					decided = true
			if pen_home_kicks >= 5 and pen_away_kicks >= 5 and pen_home_kicks == pen_away_kicks and pen_home_goals != pen_away_goals:
				decided = true
			if decided:
				home_score = pen_home_goals
				away_score = pen_away_goals
				_hide_set_piece_ui()
				if home_score > away_score:
					GameData.unlock_achievement("penalty_king")
				_end_match()
			else:
				_start_penalty_turn()


func _execute_penalty_kick() -> void:
	if pen_phase != "aim":
		return
	_hide_set_piece_ui()
	pen_phase = "flight"
	pen_flight_timer = 1.5

	if pen_turn == 0:
		# Player shoots, AI GK dives
		var kicker := home_players[1]
		var gk := away_players[0]
		var tgt_z := sp_aim * (GOAL_HALF_Z - 0.55)
		var tgt_y := 0.8 + sp_power * 1.9
		var d := (Vector3(PITCH_HALF_X, tgt_y, tgt_z) - ball.position)
		d.y = 0
		ball.kick(Vector3(d.normalized().x * (29.0 + sp_power * 9.0), 3.2 + sp_power * 3.8, d.normalized().z * (29.0 + sp_power * 9.0)), kicker, 0.25, true, -sp_aim * 4.5, true)
		AudioManager.play_sfx("kick_shot", 1.0, -2.0)

		var ai_guess := randf_range(-1.0, 1.0)
		if randf() < 0.34 * float(diff_params.get("gk_reflex", 0.9)):
			ai_guess = signf(sp_aim)
		gk.trigger_dive(-signf(ai_guess))
		gk.velocity = Vector3(0.0, 0.0, signf(ai_guess) * 8.5)
	else:
		# AI shoots, Player GK dives toward sp_aim!
		var kicker := away_players[1]
		var gk := home_players[0]
		var ai_aim: float = float([-0.82, 0.0, 0.82][randi_range(0, 2)])
		var tgt_z: float = ai_aim * (GOAL_HALF_Z - 0.65)
		var d := (Vector3(PITCH_HALF_X, 1.4, tgt_z) - ball.position)
		d.y = 0
		ball.kick(Vector3(d.normalized().x * 32.0, 4.4, d.normalized().z * 32.0), kicker, 0.25, true)
		AudioManager.play_sfx("kick_shot", 1.0, -2.0)

		if absf(sp_aim) > 0.22:
			gk.trigger_dive(-signf(sp_aim))
			gk.velocity = Vector3(0.0, 0.0, signf(sp_aim) * 9.2)


func _step_skill_drill(delta: float) -> void:
	drill_time_left = maxf(0.0, drill_time_left - delta)
	lbl_clock.text = "%02d s  |  PTS: %d" % [int(ceilf(drill_time_left)), drill_score]
	if drill_time_left <= 0.0:
		CareerManager.record_drill_score(drill_type, drill_score)
		if drill_score >= 500:
			GameData.unlock_achievement("drill_pro")
		_end_match()
		return

	_step_charge_bar(delta)
	_handle_player_movement(delta)
	_check_ball_pickup()
	var evt := ball.step_physics(delta, PITCH_HALF_X, PITCH_HALF_Z, GOAL_HALF_Z, GOAL_HEIGHT)

	if drill_type == "target_shot" or drill_type == "free_kick_drill":
		if not drill_targets.is_empty():
			var tgt := drill_targets[0]
			tgt.position.z = sin(Time.get_ticks_msec() * 0.0022) * (GOAL_HALF_Z - 1.2)
			# Wall block check for free kick drill
			if drill_type == "free_kick_drill":
				for w in drill_wall_nodes:
					if is_instance_valid(w) and ball.position.distance_to(w.position) < 1.1:
						ball.velocity.x = -absf(ball.velocity.x) * 0.45
						AudioManager.play_sfx("tackle", 1.0, -4.0)
						_show_commentary("¡Impactó en la barrera! Usa Tiro Colocado (O/F).")
			if ball.position.distance_to(tgt.position) < 1.95:
				drill_combo += 1
				var pts := (125 if drill_type == "free_kick_drill" else 100) * drill_combo
				drill_score += pts
				AudioManager.play_sfx("goal", 1.15, -5.0)
				_show_commentary("¡DIANA! +%d pts (Combo x%d)" % [pts, drill_combo])
				_spawn_goal_target()
				var reset_x := 21.0 if drill_type == "free_kick_drill" else 18.0
				ball.reset_to(Vector3(reset_x, 0, randf_range(-5.5, 5.5)))
				controlled_player.position = ball.position + Vector3(-2.2, 0, 0)
			elif evt == "goal_home":
				drill_score += 40
				drill_combo = 0
				_show_commentary("¡Gol! +40 pts. ¡Apunta al aro dorado!")
				var reset_x := 21.0 if drill_type == "free_kick_drill" else 18.0
				ball.reset_to(Vector3(reset_x, 0, randf_range(-5.5, 5.5)))
				controlled_player.position = ball.position + Vector3(-2.2, 0, 0)
			elif ball.position.x > PITCH_HALF_X - 0.5 or (ball.velocity.length() < 0.2 and ball.owner_player == null and ball.position.x > 26.0):
				var reset_x := 21.0 if drill_type == "free_kick_drill" else 18.0
				ball.reset_to(Vector3(reset_x, 0, randf_range(-5.5, 5.5)))
	elif drill_type == "slalom":
		if drill_gate_idx < drill_targets.size():
			var gate := drill_targets[drill_gate_idx]
			if ball.position.distance_to(gate.position) < 2.3:
				drill_score += 75
				drill_gate_idx += 1
				AudioManager.play_sfx("confirm", 1.0 + drill_gate_idx * 0.1, -4.0)
				gate.visible = false
				_show_commentary("¡Puerta %d superada! +75 pts" % drill_gate_idx)
		elif evt == "goal_home":
			drill_score += 200
			AudioManager.play_sfx("goal", 1.1, -5.0)
			_show_commentary("¡CIRCUITO COMPLETADO + GOL! +200 pts")
			_spawn_slalom_gates()
			ball.reset_to(Vector3(-24.0, 0, 0))
			controlled_player.position = Vector3(-25.8, 0, 0)
	elif drill_type == "crossing_drill":
		if drill_target_teammate != null:
			drill_target_teammate.position.z = sin(Time.get_ticks_msec() * 0.0020) * 6.5
			if ball.owner_player == drill_target_teammate:
				# Teammate hits an automatic volley toward goal!
				var tgt := Vector3(PITCH_HALF_X, 1.4, randf_range(-GOAL_HALF_Z + 1.0, GOAL_HALF_Z - 1.0))
				var d := (tgt - ball.position)
				d.y = 0
				ball.kick(Vector3(d.normalized().x * 34.0, 4.5, d.normalized().z * 34.0), drill_target_teammate, 0.25, true)
				AudioManager.play_sfx("kick_shot", 1.08, -3.0)
				drill_combo += 1
				drill_score += 120 * drill_combo
				_show_commentary("¡CENTRO Y VOLEA! +%d pts" % (120 * drill_combo))
			elif evt == "goal_home" or ball.position.x > PITCH_HALF_X - 0.5:
				ball.reset_to(Vector3(28.0, 0, -18.0 if randf() < 0.5 else 18.0))
				controlled_player.position = ball.position + Vector3(-1.5, 0, 0)
	elif drill_type == "precision_pass":
		for p in home_players:
			if p != controlled_player:
				p.position.z = p.home_pos.z + sin(Time.get_ticks_msec() * 0.0018 + p.home_pos.x) * 5.0
		if drill_target_teammate != null and ball.owner_player == drill_target_teammate:
			drill_combo += 1
			drill_score += 80 * drill_combo
			AudioManager.play_sfx("confirm", 1.15, -4.0)
			_show_commentary("¡Pase perfecto! +%d pts" % (80 * drill_combo))
			_select_controlled_player(drill_target_teammate)
			_pick_next_pass_target()

	for p in players:
		p.has_ball = (ball.owner_player == p)
		p.update_animation(delta, false, false)
	_update_camera(delta, false)


func _get_input_aim_dir(fallback: Vector3) -> Vector3:
	var kb := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var joy := joystick.output_vector if joystick != null else Vector2.ZERO
	var mv := joy if joy.length() > 0.14 else kb
	if mv.length() > 0.16:
		return Vector3(mv.x, 0.0, mv.y).normalized()
	return fallback if fallback.length_squared() > 0.01 else Vector3(1.0, 0.0, 0.0)


func _reset_live_inputs() -> void:
	_sprint_held = false
	_press_held = false
	_second_press_held = false
	_cancel_charge()
	if _second_presser != null and is_instance_valid(_second_presser):
		_second_presser.set_second_presser(false)
	_second_presser = null
	if joystick != null:
		joystick.reset_stick()
	if action_pad != null:
		action_pad.reset_all()


func _start_charge(action_name: String) -> void:
	_charge_action = action_name
	_charge_time = 0.0
	if power_bar_panel != null:
		power_bar_panel.visible = true
	if lbl_charge_type != null:
		var names := {"shoot": "TIRO", "finesse": "COLOCADO", "pass": "PASE", "through": "FILTRADO"}
		lbl_charge_type.text = str(names.get(action_name, "POTENCIA"))
	if pb_charge != null:
		pb_charge.value = 12.0


func _cancel_charge() -> void:
	_charge_action = ""
	_charge_time = 0.0
	if power_bar_panel != null:
		power_bar_panel.visible = false
	if action_pad != null:
		action_pad.set_charge_visual("", 0.0)


func _step_charge_bar(delta: float) -> void:
	if _charge_action.is_empty():
		return
	var waiting_volley := (
		_charge_action == "shoot"
		and ball.owner_player == null
		and ball.last_kick_was_lofted
		and ball.last_touch_team == 0
		and ball.last_kicker != controlled_player
	)
	if controlled_player == null or (ball.owner_player != controlled_player and not waiting_volley):
		_cancel_charge()
		return
	_charge_time = minf(MAX_CHARGE_TIME, _charge_time + delta)
	var ratio := clampf(_charge_time / MAX_CHARGE_TIME, 0.0, 1.0)
	if action_pad != null:
		var pad_btn := "shoot" if (_charge_action == "shoot" or _charge_action == "finesse") else _charge_action
		action_pad.set_charge_visual(pad_btn, ratio)
	if pb_charge != null:
		pb_charge.value = lerpf(15.0, 100.0, ratio)
		# Color shift: emerald -> bright gold Timed Finishing sweet-spot -> red overcharge
		var in_sweet := (ratio >= 0.60 and ratio <= 0.82)
		var fill_col := Color(0.18, 0.96, 0.56) if ratio < 0.60 else (Color(1.0, 0.88, 0.22) if in_sweet else UiTheme.COL_DANGER)
		pb_charge.modulate = fill_col
	if lbl_charge_type != null:
		if _charge_action == "pass" and ratio >= 0.45:
			lbl_charge_type.text = "PASE LARGO"
		elif _charge_action == "through" and ratio >= 0.48:
			lbl_charge_type.text = "GLOBO FILTRADO"
		elif (_charge_action == "shoot" or _charge_action == "finesse") and ratio >= 0.60 and ratio <= 0.82:
			lbl_charge_type.text = "⚡ TIRO PRECISO ¡SUELTA!"
		elif _charge_action == "shoot" and ratio >= 0.88:
			lbl_charge_type.text = "CAÑONAZO"


func _release_charge(expected_action := "") -> void:
	if _charge_action.is_empty():
		return
	if not expected_action.is_empty() and _charge_action != expected_action:
		return
	var act := _charge_action
	var ratio := clampf(_charge_time / MAX_CHARGE_TIME, 0.0, 1.0)
	_cancel_charge()
	if state != "playing" or controlled_player == null or ball.owner_player != controlled_player:
		return
	match act:
		"pass":
			_execute_pass(ratio)
		"through":
			_execute_through_pass(ratio)
		"shoot":
			_execute_shoot(ratio)
		"finesse":
			_execute_finesse(ratio)


func _update_second_presser() -> void:
	if _second_presser != null and is_instance_valid(_second_presser):
		_second_presser.set_second_presser(false)
	_second_presser = null
	if not _second_press_held or mode == "skill_drill" or control_mode != "jugador":
		return
	if ball.owner_player != null and ball.owner_player.team_id == 0:
		return
	var best: Footballer3D = null
	var best_d := 99999.0
	for p in home_players:
		if p == controlled_player or p.is_goalkeeper or p.is_sent_off:
			continue
		var d := p.position.distance_squared_to(ball.position)
		if d < best_d:
			best_d = d
			best = p
	if best != null:
		_second_presser = best
		_second_presser.set_second_presser(true)


func _handle_player_movement(delta: float) -> void:
	if controlled_player == null or controlled_player.is_sent_off:
		return
	if controlled_player == _throw_release_taker:
		controlled_player.velocity = Vector3.ZERO
		controlled_player.is_sprinting = false
		return
	if controlled_player.is_sliding():
		controlled_player.position += controlled_player.velocity * delta
		controlled_player.position.x = clampf(controlled_player.position.x, -PITCH_HALF_X + 0.8, PITCH_HALF_X - 0.8)
		controlled_player.position.z = clampf(controlled_player.position.z, -PITCH_HALF_Z + 0.8, PITCH_HALF_Z - 0.8)
		controlled_player.velocity *= pow(0.86, delta * 60.0)
		controlled_player.is_sprinting = false
		return
	var kb := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var joy := joystick.output_vector if joystick != null else Vector2.ZERO
	var pad := Vector2.ZERO
	var pad_sprint := false
	if not Input.get_connected_joypads().is_empty():
		var raw_pad := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
		if raw_pad.length() >= 0.18:
			pad = raw_pad.normalized() * clampf((raw_pad.length() - 0.18) / 0.82, 0.0, 1.0)
		pad_sprint = Input.is_joy_button_pressed(0, JOY_BUTTON_RIGHT_SHOULDER) or Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > 0.35
	var move_2d := joy if joy.length() > 0.08 else (pad if pad.length() > 0.08 else kb)

	# Active defensive contain/press when holding PRESIÓN without possession
	var active_press := _press_held and ball.owner_player != controlled_player and (ball.owner_player == null or ball.owner_player.team_id != 0)
	if active_press and mode != "skill_drill":
		var own_goal := Vector3(-PITCH_HALF_X, 0.0, 0.0)
		var goal_side := ball.position.lerp(own_goal, 0.09)
		var to_b := Vector3(goal_side.x - controlled_player.position.x, 0.0, goal_side.z - controlled_player.position.z)
		var dist_b := to_b.length()
		if dist_b > 0.35:
			var auto_dir := to_b.normalized()
			# Blend slightly with manual stick so player can still shade left/right
			if move_2d.length() > 0.15:
				auto_dir = (auto_dir * 0.72 + Vector3(move_2d.x, 0.0, move_2d.y).normalized() * 0.28).normalized()
			var can_sprint := controlled_player.stamina > 0.14 and (dist_b > 3.2 or _sprint_held or pad_sprint)
			controlled_player.is_sprinting = can_sprint
			var p_spd := controlled_player.get_effective_sprint_speed() if can_sprint else controlled_player.get_effective_move_speed()
			controlled_player.velocity = auto_dir * p_spd
			controlled_player.position += controlled_player.velocity * delta
			controlled_player.position.x = clampf(controlled_player.position.x, -PITCH_HALF_X + 0.8, PITCH_HALF_X - 0.8)
			controlled_player.position.z = clampf(controlled_player.position.z, -PITCH_HALF_Z + 0.8, PITCH_HALF_Z - 0.8)
		if ball.owner_player != null and ball.owner_player.team_id == 1 and controlled_player.position.distance_to(ball.position) < 2.15:
			_attempt_tackle(controlled_player, false)
		return

	var sprinting := (_sprint_held or pad_sprint or Input.is_action_pressed("action_sprint")) and controlled_player.stamina > 0.12
	controlled_player.is_sprinting = sprinting and move_2d.length() > 0.25
	var spd := controlled_player.get_effective_sprint_speed() if sprinting else controlled_player.get_effective_move_speed()
	if controlled_player.is_doing_skill():
		spd *= 1.18
	if ball.owner_player == controlled_player:
		spd *= 0.93

	controlled_player.velocity = Vector3(move_2d.x * spd, 0.0, move_2d.y * spd)
	controlled_player.position += controlled_player.velocity * delta
	controlled_player.position.x = clampf(controlled_player.position.x, -PITCH_HALF_X + 0.8, PITCH_HALF_X - 0.8)
	controlled_player.position.z = clampf(controlled_player.position.z, -PITCH_HALF_Z + 0.8, PITCH_HALF_Z - 0.8)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		var jb := event as InputEventJoypadButton
		if jb.pressed and jb.button_index == JOY_BUTTON_START:
			_toggle_pause()
			return
		if state == "pre_match" and jb.pressed and (jb.button_index == JOY_BUTTON_A or jb.button_index == JOY_BUTTON_START):
			_dismiss_pre_match()
			return
		if state == "goal_replay" and jb.pressed and (jb.button_index == JOY_BUTTON_A or jb.button_index == JOY_BUTTON_B):
			_finish_goal_replay()
			return
		if state == "set_piece" and sp_team == 0 and control_mode != "espectador" and jb.pressed:
			if jb.button_index == JOY_BUTTON_A or jb.button_index == JOY_BUTTON_B or jb.button_index == JOY_BUTTON_X:
				_execute_set_piece()
				return
		if state == "penalty_shootout" and pen_phase == "aim" and jb.pressed:
			if jb.button_index == JOY_BUTTON_A or jb.button_index == JOY_BUTTON_B:
				_execute_penalty_kick()
				return
		if state == "playing":
			match jb.button_index:
				JOY_BUTTON_A:
					if jb.pressed: _on_pass_down()
					else: _on_pass_up()
				JOY_BUTTON_B:
					if jb.pressed: _on_shoot_down()
					else: _on_shoot_up()
				JOY_BUTTON_X:
					if jb.pressed: _execute_cross()
				JOY_BUTTON_Y:
					if jb.pressed: _on_through_down()
					else: _on_through_up()
				JOY_BUTTON_LEFT_SHOULDER:
					if jb.pressed:
						if ball.owner_player != null and ball.owner_player.team_id == 0:
							_on_skill_move_pressed()
						else:
							_on_switch_pressed()
			return

	if event.is_action_pressed("action_pause"):
		_toggle_pause()
		return
	if state == "pre_match":
		if event is InputEventKey and event.pressed and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER):
			_dismiss_pre_match()
		return
	if state == "goal_replay":
		var skip_key: bool = (event is InputEventKey and (event as InputEventKey).pressed and ((event as InputEventKey).keycode == KEY_SPACE or (event as InputEventKey).keycode == KEY_ENTER))
		var skip_touch: bool = (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed)
		if skip_key or skip_touch or event.is_action_pressed("action_pass") or event.is_action_pressed("action_shoot"):
			_finish_goal_replay()
		return
	if state == "set_piece" and sp_team == 0 and control_mode != "espectador":
		if event.is_action_pressed("action_pass") or event.is_action_pressed("action_shoot"):
			_execute_set_piece()
		return
	if state == "penalty_shootout" and pen_phase == "aim":
		if event.is_action_pressed("action_pass") or event.is_action_pressed("action_shoot"):
			_execute_penalty_kick()
		return
	if state != "playing":
		return

	if event.is_action_pressed("action_pass"):
		_on_pass_down()
	elif event.is_action_released("action_pass"):
		_on_pass_up()
	elif event.is_action_pressed("action_shoot"):
		_on_shoot_down()
	elif event.is_action_released("action_shoot"):
		_on_shoot_up()
	elif event.is_action_pressed("action_switch"):
		_on_switch_pressed()
	elif event is InputEventKey and not event.echo:
		if event.pressed:
			match event.keycode:
				KEY_I, KEY_U:
					_on_through_down()
				KEY_O, KEY_F:
					_on_finesse_down()
				KEY_E, KEY_C:
					_on_skill_move_pressed()
				KEY_1:
					_set_live_tactic("ultra_defensiva")
				KEY_2:
					_set_live_tactic("equilibrada")
				KEY_3:
					_set_live_tactic("ataque_total")
		else:
			match event.keycode:
				KEY_I, KEY_U:
					_on_through_up()
				KEY_O, KEY_F:
					_on_finesse_up()


func _set_live_tactic(t_key: String) -> void:
	live_tactic = t_key
	var lbl_map := {"ultra_defensiva": "Ultra Defensiva", "equilibrada": "Equilibrada", "ataque_total": "Ataque Total"}
	if btn_tactic_pill != null:
		btn_tactic_pill.text = "Táctica: %s" % str(lbl_map.get(t_key, "Equilibrada"))
	_show_commentary("Ajuste táctico en vivo: %s" % str(lbl_map.get(t_key, "Equilibrada")))
	AudioManager.play_sfx("click", 1.05, -6.0)


func _cycle_live_tactic() -> void:
	var order := ["ultra_defensiva", "equilibrada", "ataque_total"]
	var idx := order.find(live_tactic)
	_set_live_tactic(order[(idx + 1) % order.size()])


func _on_switch_pressed() -> void:
	if state != "playing" or mode == "skill_drill" or control_mode != "jugador" or home_players.is_empty():
		return
	if ball.owner_player != null and ball.owner_player.team_id == 0:
		return
	var candidates := _get_best_defensive_switches(home_players, ball.position)
	if candidates.is_empty():
		return
	var first: Footballer3D = candidates[0]
	if first != controlled_player:
		_select_controlled_player(first)
	elif candidates.size() > 1:
		_select_controlled_player(candidates[1])
	AudioManager.play_sfx("click", 1.1, -8.0)


func _get_best_defensive_switches(list: Array[Footballer3D], ball_pos: Vector3) -> Array[Footballer3D]:
	# Score defenders favoring players close to the ball AND goal-side (between ball and own goal)
	var scored: Array[Dictionary] = []
	for p in list:
		if p.is_goalkeeper or p.is_sent_off:
			continue
		var d := p.position.distance_to(ball_pos)
		var goal_side_bonus := -3.2 if p.position.x < ball_pos.x + 1.5 else 2.2
		scored.append({"p": p, "score": d + goal_side_bonus})
	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) < float(b["score"]))
	var out: Array[Footballer3D] = []
	for i in range(mini(2, scored.size())):
		out.append(scored[i]["p"])
	return out


func _is_player_offside(receiver: Footballer3D, passer: Footballer3D) -> bool:
	if mode == "skill_drill" or receiver == null or passer == null:
		return false
	var attack_dir := 1.0 if passer.team_id == 0 else -1.0
	# Must be in opponent's half and ahead of the ball
	if receiver.position.x * attack_dir <= 0.5:
		return false
	if (receiver.position.x - passer.position.x) * attack_dir <= 1.2:
		return false
	# Find 2nd-to-last opponent defender X coordinate
	var opp_list := away_players if passer.team_id == 0 else home_players
	var xs: Array[float] = []
	for op in opp_list:
		if not op.is_sent_off:
			xs.append(op.position.x * attack_dir)
	xs.sort()
	if xs.size() < 2:
		return false
	var second_last_def := xs[xs.size() - 2]
	return (receiver.position.x * attack_dir) > second_last_def + 0.9


func _on_pass_down() -> void:
	if state != "playing" or controlled_player == null or control_mode == "espectador":
		return
	if ball.owner_player == controlled_player:
		_start_charge("pass")
	elif control_mode == "leyenda" and ball.owner_player != null and ball.owner_player.team_id == 0:
		# Call for pass from AI teammate!
		var holder := ball.owner_player
		var to_me := controlled_player.position - ball.position
		to_me.y = 0
		var pwr := clampf(16.0 + to_me.length() * 0.72, 18.0, 32.0)
		ball.kick(Vector3(to_me.normalized().x * pwr, 2.2, to_me.normalized().z * pwr), holder, 0.22, false)
		_haptic(18)
		AudioManager.play_sfx("kick_pass", 1.04, -3.0)
		_show_commentary("¡%s pide el balón y se la filtran!" % controlled_player.player_name)
	elif mode != "skill_drill":
		_press_held = true


func _on_pass_up() -> void:
	_press_held = false
	_release_charge("pass")


func _on_through_down() -> void:
	if state != "playing" or controlled_player == null or control_mode == "espectador":
		return
	if ball.owner_player == controlled_player:
		_start_charge("through")
	elif mode != "skill_drill":
		_second_press_held = true


func _on_through_up() -> void:
	_second_press_held = false
	_release_charge("through")


func _on_shoot_down() -> void:
	if state != "playing" or controlled_player == null or control_mode == "espectador":
		return
	var incoming_cross := (
		ball.owner_player == null
		and ball.last_kick_was_lofted
		and ball.last_touch_team == 0
		and ball.last_kicker != controlled_player
		and ball.position.y > 0.65
		and controlled_player.position.distance_to(ball.position) < 10.0
	)
	if ball.owner_player == controlled_player or incoming_cross:
		_start_charge("shoot")
	else:
		_attempt_tackle(controlled_player, false)


func _on_shoot_up() -> void:
	_release_charge("shoot")


func _on_finesse_down() -> void:
	if state != "playing" or controlled_player == null or control_mode == "espectador":
		return
	if ball.owner_player == controlled_player:
		_start_charge("finesse")
	else:
		_attempt_tackle(controlled_player, true)


func _on_finesse_up() -> void:
	_release_charge("finesse")


func _execute_pass(charge_ratio: float) -> void:
	var aim_dir := _get_input_aim_dir(controlled_player.facing_dir)
	var lofted := charge_ratio >= 0.45
	var target := _find_best_pass_target(controlled_player, aim_dir, lofted)
	var dir := aim_dir
	var power := lerpf(21.0, 32.0, charge_ratio)
	var loft_y := lerpf(1.8, 7.6, charge_ratio) if lofted else 2.0
	var offside := false
	if target != null:
		offside = _is_player_offside(target, controlled_player)
		var lead_time := 0.34 if lofted else 0.20
		var lead_pos := target.position + target.velocity * lead_time
		var to_t := lead_pos - ball.position
		to_t.y = 0
		var dist := to_t.length()
		dir = to_t.normalized()
		power = clampf(15.5 + dist * (0.76 if lofted else 0.68) + charge_ratio * 4.0, 17.0, 34.5)
		if mode != "skill_drill" and control_mode == "jugador":
			if controlled_player.is_sprinting:
				_one_two_runner = controlled_player
				_one_two_timer = 2.2
			_select_controlled_player(target)
	ball.kick(Vector3(dir.x * power, loft_y, dir.z * power), controlled_player, 0.20, false)
	controlled_player.match_passes += 1
	_last_passer_home = controlled_player
	home_passes += 1
	_haptic(18)
	AudioManager.play_sfx("kick_pass", randf_range(0.95, 1.08), -3.0)
	if offside:
		_last_pass_was_offside_check = true
		_offside_receiver = target
	elif mode != "skill_drill":
		var msg := "¡Cambio de frente de %s!" if lofted else "¡Buen toque de %s!"
		_show_commentary(msg % controlled_player.player_name)


func _execute_through_pass(charge_ratio: float) -> void:
	var aim_dir := _get_input_aim_dir(controlled_player.facing_dir)
	var lobbed := charge_ratio >= 0.48
	var target := _find_best_pass_target(controlled_player, aim_dir, true)
	var dir := aim_dir
	var power := lerpf(26.0, 35.0, charge_ratio)
	var loft_y := lerpf(6.4, 9.2, (charge_ratio - 0.48) / 0.52) if lobbed else 1.4
	var offside := false
	if target != null:
		offside = _is_player_offside(target, controlled_player)
		var lead_dist := lerpf(5.8, 10.5, charge_ratio)
		var lead_pos := target.position + Vector3(lead_dist, 0.0, 0.0) + target.velocity * 0.48
		lead_pos.x = clampf(lead_pos.x, -PITCH_HALF_X + 2.0, PITCH_HALF_X - 2.0)
		lead_pos.z = clampf(lead_pos.z, -PITCH_HALF_Z + 2.0, PITCH_HALF_Z - 2.0)
		var to_t := lead_pos - ball.position
		to_t.y = 0
		dir = to_t.normalized()
		power = clampf(19.5 + to_t.length() * 0.78, 22.0, 36.5)
		if mode != "skill_drill" and control_mode == "jugador":
			_select_controlled_player(target)
	ball.kick(Vector3(dir.x * power, loft_y, dir.z * power), controlled_player, 0.22, false)
	controlled_player.match_passes += 1
	_last_passer_home = controlled_player
	home_passes += 1
	_haptic(22)
	AudioManager.play_sfx("kick_pass", 1.12 if not lobbed else 0.94, -2.5)
	if offside:
		_last_pass_was_offside_check = true
		_offside_receiver = target
	else:
		var msg := "¡PASE GLOBO FILTRADO de %s!" if lobbed else "¡PASE FILTRADO AL ESPACIO de %s!"
		_show_commentary(msg % controlled_player.player_name)


func _execute_cross() -> void:
	if state != "playing" or controlled_player == null:
		return
	if ball.owner_player != controlled_player:
		# Defense: high clearance away from goal!
		if ball.position.distance_to(controlled_player.position) < 2.8:
			var clear_dir := Vector3(1.0, 0.0, signf(ball.position.z) * 0.32).normalized()
			ball.kick(Vector3(clear_dir.x * 26.0, 9.2, clear_dir.z * 26.0), controlled_player, 0.25, true, 0.0, false)
			AudioManager.play_sfx("kick_shot", 1.0, -3.0)
			_show_commentary("¡Despeje alto de %s!" % controlled_player.player_name)
		return
	var p := controlled_player
	var attack_dir := 1.0
	var target_pos := Vector3(PITCH_HALF_X - 9.5, 0.0, 0.0)
	var best_mate: Footballer3D = null
	var best_score := -999.0
	for m in home_players:
		if m == p or m.is_goalkeeper or m.is_sent_off:
			continue
		var d := p.position.distance_to(m.position)
		if d < 5.0 or d > 42.0:
			continue
		var sc := (m.position.x - p.position.x) * 1.1
		if m.tactical_role in ["ST", "CAM", "RW", "LW"] and m.position.x > 16.0:
			sc += 18.0
		if sc > best_score:
			best_score = sc
			best_mate = m
	if best_mate != null:
		target_pos = best_mate.position + best_mate.velocity * 0.45
	elif p.position.x < 10.0:
		var aim := _get_input_aim_dir(Vector3(attack_dir, 0, 0))
		target_pos = p.position + aim * 24.0
	var to_t := target_pos - ball.position
	to_t.y = 0.0
	var dist := clampf(to_t.length(), 8.0, 40.0)
	var dir := to_t.normalized() if to_t.length() > 0.2 else Vector3(attack_dir, 0.0, 0.0)
	var speed := clampf(13.5 + dist * 0.44, 15.0, 29.0)
	var loft_y := clampf(6.8 + dist * 0.14, 7.2, 12.2)
	var spin := -signf(p.position.z) * 2.8 if absf(p.position.z) > 6.0 else 0.0
	ball.kick(Vector3(dir.x * speed, loft_y, dir.z * speed), p, 0.28, false, spin, true)
	p.match_passes += 1
	_last_passer_home = p
	home_passes += 1
	AudioManager.play_sfx("kick_shot", 1.16, -4.0)
	_haptic(28)
	_show_commentary("¡Centro al área de %s!" % p.player_name)


func _execute_shoot(charge_ratio: float) -> void:
	var timed_perfect := (charge_ratio >= 0.60 and charge_ratio <= 0.82)
	var aim_dir := _get_input_aim_dir(controlled_player.facing_dir)
	var aim_z := clampf(aim_dir.z * (GOAL_HALF_Z - (0.32 if timed_perfect else 0.45)), -GOAL_HALF_Z + 0.48, GOAL_HALF_Z - 0.48)
	var goal_target := Vector3(PITCH_HALF_X, 1.55 if timed_perfect else 1.5, aim_z)
	var to_goal := (goal_target - ball.position)
	to_goal.y = 0
	var dir := to_goal.normalized()
	# Quick tap = driven low shot; Timed Finishing sweet spot (0.60-0.82) = top-corner rocket!
	var power := lerpf(28.5, 42.0, charge_ratio) * (1.10 if timed_perfect else 1.0)
	var lift := lerpf(2.8, 7.8, charge_ratio) if timed_perfect else lerpf(2.8, 8.6, charge_ratio)
	if charge_ratio > 0.92:
		lift += (charge_ratio - 0.92) * 32.0
	ball.kick(Vector3(dir.x * power, lift, dir.z * power), controlled_player, 0.24, true, 0.0, timed_perfect)
	controlled_player.match_shots += 1
	home_shots += 1
	_haptic(44 if timed_perfect else 34)
	AudioManager.play_sfx("kick_shot", 1.14 if timed_perfect else lerpf(1.06, 0.90, charge_ratio), -1.5 if timed_perfect else -2.0)
	var msg := "⚡ ¡TIRO PRECISO PERFECTO de %s!" if timed_perfect else ("¡CAÑONAZO de %s!" if charge_ratio >= 0.82 else ("¡Disparo raso de %s!" if charge_ratio < 0.28 else "¡Remate potente de %s!"))
	_show_commentary(msg % controlled_player.player_name)


func _execute_finesse(charge_ratio: float) -> void:
	var timed_perfect := (charge_ratio >= 0.60 and charge_ratio <= 0.82)
	var aim_dir := _get_input_aim_dir(controlled_player.facing_dir)
	# Aim toward stick Z if held, otherwise classic far-post curl
	var corner_z := clampf(aim_dir.z * (GOAL_HALF_Z - 0.35), -GOAL_HALF_Z + 0.48, GOAL_HALF_Z - 0.48)
	if absf(aim_dir.z) < 0.2:
		corner_z = (GOAL_HALF_Z - 0.52) * (-1.0 if controlled_player.position.z >= 0.0 else 1.0)
	var goal_target := Vector3(PITCH_HALF_X, 1.9, corner_z)
	var to_goal := (goal_target - ball.position)
	to_goal.y = 0
	var dir := to_goal.normalized()
	var power := lerpf(26.5, 36.0, charge_ratio) * (1.08 if timed_perfect else 1.0)
	var lift := lerpf(4.4, 8.0, charge_ratio)
	var spin := lerpf(9.0, 14.2, charge_ratio) * (-1.0 if corner_z > 0.0 else 1.0)
	ball.kick(Vector3(dir.x * power, lift, dir.z * power), controlled_player, 0.25, true, spin, true)
	controlled_player.match_shots += 1
	home_shots += 1
	_haptic(38 if timed_perfect else 30)
	AudioManager.play_sfx("kick_shot", 1.16 if timed_perfect else 1.12, -2.0)
	_show_commentary(("⚡ ¡COLOCADO PERFECTO AL ÁNGULO de %s!" if timed_perfect else "¡TIRO COLOCADO CON EFECTO de %s!") % controlled_player.player_name)


func _on_skill_move_pressed() -> void:
	if state != "playing" or controlled_player == null or control_mode == "espectador":
		return
	if ball.owner_player == controlled_player and controlled_player.skill_cooldown <= 0.0:
		controlled_player.trigger_skill_move()
		_haptic(20)
		AudioManager.play_sfx("click", 1.35, -5.0)
		_show_commentary("¡LUJO! ¡Ruleta magistral de %s!" % controlled_player.player_name)


func _spawn_slide_dust(pos: Vector3) -> void:
	var dust := CPUParticles3D.new()
	dust.one_shot = true
	dust.explosiveness = 0.9
	dust.amount = 14
	dust.lifetime = 0.55
	dust.position = Vector3(pos.x, 0.15, pos.z)
	dust.direction = Vector3(0.0, 1.0, 0.0)
	dust.spread = 55.0
	dust.initial_velocity_min = 2.5
	dust.initial_velocity_max = 5.2
	dust.gravity = Vector3(0.0, -9.8, 0.0)
	var bm := BoxMesh.new()
	bm.size = Vector3(0.16, 0.16, 0.16)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.86, 0.92, 0.96, 0.72) if weather == "nieve" else (Color(0.32, 0.56, 0.28, 0.72) if weather != "lluvia" else Color(0.45, 0.62, 0.74, 0.72))
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.material = mat
	dust.mesh = bm
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dust)
	dust.emitting = true
	get_tree().create_timer(0.8).timeout.connect(func() -> void:
		if is_instance_valid(dust):
			dust.queue_free()
	)


func _attempt_tackle(p: Footballer3D, is_slide: bool) -> void:
	if p.tackle_cooldown > 0.0 or p.is_sent_off:
		return
	p.tackle_cooldown = 1.25 if is_slide else 0.72
	p.trigger_tackle(is_slide)
	if is_slide:
		p.velocity = p.facing_dir.normalized() * 5.2
		p.stamina = maxf(0.08, p.stamina - 0.06)
		_spawn_slide_dust(p.position)
	if p == controlled_player:
		_haptic(38 if is_slide else 24)
	AudioManager.play_sfx("tackle", 0.92 if is_slide else 1.05, -4.5)

	var reach := 3.4 if is_slide else 2.65
	if ball.position.distance_to(p.position) < reach:
		if ball.owner_player != null and ball.owner_player.team_id != p.team_id:
			var victim := ball.owner_player
			# Skill-move immunity!
			if victim.is_doing_skill():
				_show_commentary("¡%s esquivó la barrida con un regate!" % victim.player_name)
				return
			# Foul check on aggressive slide tackles (higher chance from behind)
			var from_behind := p.facing_dir.dot(victim.facing_dir) > 0.45
			var foul_chance := (0.42 if from_behind else 0.18) if is_slide else 0.04
			if mode != "skill_drill" and randf() < foul_chance:
				_commit_foul(p, victim, from_behind and is_slide)
				return

			victim.stun_timer = 0.65
			ball.owner_player = p
			ball.last_touch_team = p.team_id
			ball.last_touch_name = p.player_name
			p.match_tackles += 1
			if p.team_id == 0:
				_haptic(35)
			_show_commentary("¡Gran barrida y recuperación de %s!" % p.player_name)


func _commit_foul(offender: Footballer3D, victim: Footballer3D, severe: bool) -> void:
	AudioManager.play_sfx("foul_whistle", 1.0, -2.0)
	AudioManager.play_sfx("crowd_gasp", 1.0, -4.5)
	if offender.team_id == 0:
		home_fouls += 1
	else:
		away_fouls += 1

	var card_msg := ""
	var issued_red := false
	var issued_card := false
	if severe or randf() < 0.55:
		AudioManager.play_sfx("card", 1.0, -3.0)
		offender.yellow_cards += 1
		issued_card = true
		if offender.yellow_cards >= 2 or (severe and randf() < 0.30):
			offender.is_sent_off = true
			offender.set_selected(false)
			issued_red = true
			card_msg = " — ¡TARJETA ROJA! %s expulsado." % offender.player_name
		else:
			card_msg = " — ¡Tarjeta Amarilla para %s!" % offender.player_name
		offender.trigger_complain(1.5)
		_show_referee_card(offender, issued_red)

	_show_commentary("¡FALTA de %s!%s" % [offender.player_name, card_msg])

	# Check if inside offender's own penalty box -> PENALTY!
	var in_home_box := offender.team_id == 0 and victim.position.x < -PENALTY_BOX_X and absf(victim.position.z) < PENALTY_BOX_Z
	var in_away_box := offender.team_id == 1 and victim.position.x > PENALTY_BOX_X and absf(victim.position.z) < PENALTY_BOX_Z
	if in_home_box:
		_start_set_piece("penalty", 1, Vector3(-PITCH_HALF_X + 11.0, 0.0, 0.0))
	elif in_away_box:
		_start_set_piece("penalty", 0, Vector3(PITCH_HALF_X - 11.0, 0.0, 0.0))
	elif not issued_card and not severe and randf() < 0.25:
		# Advantage rule: let play continue when foul is minor in midfield
		_show_commentary("✓ LEY DE LA VENTAJA — El árbitro deja seguir")
	else:
		_start_set_piece("free_kick", victim.team_id, Vector3(victim.position.x, 0.0, victim.position.z))


func _get_top_two_nearest(list: Array[Footballer3D], pos: Vector3) -> Array[Footballer3D]:
	var first: Footballer3D = null
	var second: Footballer3D = null
	var d1 := 99999.0
	var d2 := 99999.0
	for p in list:
		if p.is_goalkeeper or p.is_sent_off:
			continue
		var d := p.position.distance_squared_to(pos)
		if d < d1:
			d2 = d1
			second = first
			d1 = d
			first = p
		elif d < d2:
			d2 = d
			second = p
	var out: Array[Footballer3D] = []
	if first != null:
		out.append(first)
	if second != null:
		out.append(second)
	return out


func _get_nearest_opponent_dist(pos: Vector3, my_team: int) -> float:
	var opp_list := away_players if my_team == 0 else home_players
	var best_d := 99999.0
	for op in opp_list:
		if op.is_sent_off:
			continue
		var d := pos.distance_to(op.position)
		if d < best_d:
			best_d = d
	return best_d


func _is_lane_blocked(from_pos: Vector3, to_pos: Vector3, my_team: int, block_radius := 1.65) -> bool:
	var seg := Vector2(to_pos.x - from_pos.x, to_pos.z - from_pos.z)
	var seg_len := seg.length()
	if seg_len < 1.0:
		return false
	var seg_dir := seg / seg_len
	var opp_list := away_players if my_team == 0 else home_players
	for op in opp_list:
		if op.is_sent_off or op.is_goalkeeper:
			continue
		var rel := Vector2(op.position.x - from_pos.x, op.position.z - from_pos.z)
		var proj := rel.dot(seg_dir)
		if proj > 1.2 and proj < seg_len - 1.2:
			var perp := (rel - seg_dir * proj).length()
			if perp < block_radius:
				return true
	return false


func _get_opponent_backline_x(my_team: int) -> float:
	var attack_dir := 1.0 if my_team == 0 else -1.0
	var opp_list := away_players if my_team == 0 else home_players
	var xs: Array[float] = []
	for op in opp_list:
		if not op.is_sent_off:
			xs.append(op.position.x * attack_dir)
	xs.sort()
	if xs.size() < 2:
		return 20.0
	return xs[xs.size() - 2]


func _step_ai_player(p: Footballer3D, delta: float, press_pair: Array[Footballer3D]) -> void:
	if p.stun_timer > 0.0 or p.is_sent_off or p == _throw_release_taker:
		p.velocity = Vector3.ZERO
		p.is_sprinting = false
		return
	if p.is_sliding():
		p.position += p.velocity * delta
		p.position.x = clampf(p.position.x, -PITCH_HALF_X + 0.9, PITCH_HALF_X - 0.9)
		p.position.z = clampf(p.position.z, -PITCH_HALF_Z + 0.9, PITCH_HALF_Z - 0.9)
		p.velocity *= pow(0.86, delta * 60.0)
		p.is_sprinting = false
		return

	var attack_dir := 1.0 if p.team_id == 0 else -1.0
	var ai_spd_mult := float(diff_params.get("ai_speed", 0.95)) if p.team_id == 1 else 0.98
	var ai_react := float(diff_params.get("ai_reaction", 0.9)) if p.team_id == 1 else 1.0
	var gk_ref := float(diff_params.get("gk_reflex", 0.9)) if p.team_id == 1 else 1.0

	# 1. Goalkeeper AI (curve-aware dives, 1v1 rush-out, safe distribution)
	if p.is_goalkeeper:
		var goal_x := -PITCH_HALF_X + 2.0 if p.team_id == 0 else PITCH_HALF_X - 2.0
		if p.is_diving():
			p.position += p.velocity * delta
			p.position.z = clampf(p.position.z, -GOAL_HALF_Z - 0.5, GOAL_HALF_Z + 0.5)
			p.velocity *= pow(0.92, delta * 60.0)
			return

		if ball.owner_player == p:
			var mate := _find_best_pass_target(p, Vector3(attack_dir, 0, 0), true, true)
			var clear_dir := Vector3(attack_dir, 0.0, 0.35 if p.position.z >= 0.0 else -0.35).normalized()
			var clear_pwr := 29.0
			var clear_y := 6.8
			if mate != null and p.position.distance_to(mate.position) < 32.0 and _get_nearest_opponent_dist(mate.position, p.team_id) > 4.2:
				var to_m := mate.position - ball.position
				to_m.y = 0
				clear_dir = to_m.normalized()
				clear_pwr = clampf(16.0 + to_m.length() * 0.68, 18.0, 30.0)
				clear_y = 4.6
			ball.kick(Vector3(clear_dir.x * clear_pwr, clear_y, clear_dir.z * clear_pwr), p, 0.35, true)
			AudioManager.play_sfx("kick_shot", 1.05, -4.0)
			return

		var approaching := (ball.owner_player == null) and ((p.team_id == 0 and ball.velocity.x < -7.2) or (p.team_id == 1 and ball.velocity.x > 7.2))
		if approaching:
			var dist_x := absf(goal_x - ball.position.x)
			if dist_x < 28.0 and absf(ball.velocity.x) > 1.0:
				var t_hit := dist_x / absf(ball.velocity.x)
				if t_hit > 0.03 and t_hit < 1.15:
					# Account partially for Magnus lateral curve (scaled by gk_reflex)
					var horiz := Vector2(ball.velocity.x, ball.velocity.z)
					var curve_z := 0.0
					if absf(ball.curve_spin) > 0.1 and horiz.length() > 2.0:
						var perp_z := horiz.x / horiz.length()
						curve_z = 0.5 * (perp_z * ball.curve_spin) * t_hit * t_hit * clampf(gk_ref * 0.58, 0.25, 0.82)
					var pred_z := ball.position.z + ball.velocity.z * t_hit + curve_z
					var pred_y := maxf(0.2, ball.position.y + ball.velocity.y * t_hit - 0.5 * 19.6 * t_hit * t_hit)
					if absf(pred_z) < GOAL_HALF_Z + 1.5 and absf(pred_z - p.position.z) > 0.55:
						var dz := pred_z - p.position.z
						var local_dive := signf(dz) * (1.0 if p.team_id == 0 else -1.0)
						var h_mode := 0 if pred_y < 0.85 else (1 if pred_y < 1.85 else 2)
						p.trigger_dive(local_dive, h_mode)
						p.velocity = Vector3(0.0, 0.0, signf(dz) * clampf(absf(dz) * 2.85 * gk_ref, 6.2, 13.8))
						return

		# 1v1 rush-out when an opponent breaks alone into the box
		var opp_has_ball_in_box := (
			ball.owner_player != null
			and ball.owner_player.team_id != p.team_id
			and absf(ball.position.x - goal_x) < 12.0
			and absf(ball.position.z) < 9.5
		)
		var dist_to_goal := absf(ball.position.x - goal_x)
		var desired_x := goal_x + attack_dir * clampf((22.0 - dist_to_goal) * 0.14, 0.0, 2.5)
		var desired_z := clampf(ball.position.z * 0.62, -GOAL_HALF_Z + 0.55, GOAL_HALF_Z - 0.55)
		var gk_spd_mult := 0.96
		if opp_has_ball_in_box and (press_pair.is_empty() or press_pair[0].position.distance_to(ball.position) > 4.2):
			var rush_pt := Vector3(goal_x, 0.0, 0.0).lerp(ball.position, 0.48)
			desired_x = rush_pt.x
			desired_z = clampf(rush_pt.z, -GOAL_HALF_Z - 1.2, GOAL_HALF_Z + 1.2)
			gk_spd_mult = 1.12

		var gk_target := Vector3(desired_x, 0.0, desired_z)
		var gk_diff := gk_target - p.position
		gk_diff.y = 0
		if gk_diff.length() > 0.28:
			p.velocity = gk_diff.normalized() * (p.get_effective_move_speed() * gk_spd_mult * gk_ref)
			p.position += p.velocity * delta
		else:
			p.velocity = Vector3.ZERO
			var to_b := (ball.position - p.position)
			to_b.y = 0
			if to_b.length_squared() > 0.05:
				p.facing_dir = to_b.normalized()
		return

	# 2. Outfield 11v11 AI
	var my_team_has_ball := (ball.owner_player != null and ball.owner_player.team_id == p.team_id)
	var team_list := home_players if p.team_id == 0 else away_players
	var opp_list := away_players if p.team_id == 0 else home_players
	var target_pos := _compute_tactical_anchor(p, my_team_has_ball, attack_dir)
	var speed := p.get_effective_move_speed() * 0.87 * ai_spd_mult
	p.is_sprinting = false

	# Player-commanded 2nd-man press override
	if p == _second_presser and not my_team_has_ball:
		var own_goal := Vector3(-attack_dir * PITCH_HALF_X, 0.0, 0.0)
		target_pos = ball.position.lerp(own_goal, 0.08)
		target_pos.y = 0.0
		speed = p.get_effective_sprint_speed() * 0.96
		p.is_sprinting = p.position.distance_to(target_pos) > 3.0
		if ball.owner_player != null and ball.owner_player.team_id != p.team_id and p.tackle_cooldown <= 0.0 and p.position.distance_to(ball.position) < 1.95:
			var front_ok_2 := (ball.owner_player.position.x - p.position.x) * attack_dir > -0.25
			if front_ok_2 and randf() < delta * 0.95:
				_attempt_tackle(p, false)
	elif ball.owner_player == p:
		var opp_goal := Vector3(attack_dir * PITCH_HALF_X, 0.0, 0.0)
		var dist_goal := p.position.distance_to(opp_goal)
		var nearest_opp_d := 9999.0
		var evade_vec := Vector3.ZERO
		for op in opp_list:
			if op.is_sent_off:
				continue
			var rel := op.position - p.position
			rel.y = 0
			var od := rel.length()
			if od < nearest_opp_d:
				nearest_opp_d = od
			if od < 5.8 and rel.x * attack_dir > -1.0:
				# Steer laterally away from approaching defender
				var side_sign := -1.0 if rel.z >= 0.0 else 1.0
				evade_vec += Vector3(0.0, 0.0, side_sign * (5.8 - od) * 1.3)

		target_pos = Vector3(opp_goal.x, 0.0, clampf(p.position.z * 0.72 + evade_vec.z, -PITCH_HALF_Z + 3.0, PITCH_HALF_Z - 3.0))
		speed = p.get_effective_move_speed() * 0.90 * ai_spd_mult
		p.is_sprinting = (nearest_opp_d > 5.0 and dist_goal > 14.0 and p.stamina > 0.35)
		if p.is_sprinting:
			speed = p.get_effective_sprint_speed() * 0.88 * ai_spd_mult

		# High-OVR AI can evade a close challenge with a skill move
		if nearest_opp_d < 3.1 and p.ovr >= 78 and p.skill_cooldown <= 0.0 and randf() < delta * 1.4 * ai_react:
			p.trigger_skill_move()

		# Smart AI Shooting (clear lane, finesse from wide angles, driven centrally)
		var shot_blocked := _is_lane_blocked(ball.position, opp_goal, p.team_id, 1.35)
		var shoot_chance := (2.4 if dist_goal < 17.5 else 1.35) * ai_react
		if dist_goal < 24.5 and not shot_blocked and randf() < delta * shoot_chance:
			var acc := float(diff_params.get("ai_shot_acc", 0.85))
			var spread := lerpf(1.5, 0.42, clampf(acc, 0.5, 1.2))
			var use_finesse := absf(p.position.z) > 6.5 and dist_goal > 13.0
			var corner_z := (GOAL_HALF_Z - spread) * (-1.0 if p.position.z >= 0.0 else 1.0)
			var aim_z := corner_z if use_finesse else randf_range(-GOAL_HALF_Z + spread, GOAL_HALF_Z - spread)
			var aim := Vector3(opp_goal.x, 1.5, aim_z)
			var sdir := (aim - ball.position)
			sdir.y = 0
			sdir = sdir.normalized()
			var spin := (9.5 * (-1.0 if corner_z > 0.0 else 1.0) * attack_dir) if use_finesse else 0.0
			var shot_pwr := 31.0 if use_finesse else 34.5
			ball.kick(Vector3(sdir.x * shot_pwr, randf_range(4.8, 7.2), sdir.z * shot_pwr), p, 0.26, true, spin, use_finesse)
			if p.team_id == 1:
				away_shots += 1
			else:
				home_shots += 1
			AudioManager.play_sfx("kick_shot", 1.06 if use_finesse else 0.98, -3.0)
			_show_commentary("¡Tiro colocado de %s!" % p.player_name if use_finesse else "¡Disparo peligroso de %s!" % p.player_name)
			return

		# Smart AI Passing (pass immediately under pressure or feed open forward runner)
		var pass_rate := (3.2 if nearest_opp_d < 3.6 else 1.05) * ai_react
		if randf() < delta * pass_rate:
			var mate := _find_best_pass_target(p, Vector3(attack_dir, 0.0, 0.0), false, true)
			if mate != null:
				var forward_run := (mate.position.x - p.position.x) * attack_dir > 5.0 and _get_nearest_opponent_dist(mate.position, p.team_id) > 3.8
				var lead := mate.position + mate.velocity * (0.36 if forward_run else 0.22) + (Vector3(attack_dir * 3.2, 0.0, 0.0) if forward_run else Vector3.ZERO)
				var pd := lead - ball.position
				pd.y = 0
				var pwr := clampf(16.5 + pd.length() * 0.70, 18.0, 32.0)
				ball.kick(Vector3(pd.normalized().x * pwr, 1.8, pd.normalized().z * pwr), p, 0.24, false)
				if p.team_id == 1:
					away_passes += 1
				else:
					home_passes += 1
				AudioManager.play_sfx("kick_pass", 1.0, -5.0)
				return
	elif not my_team_has_ball:
		if not press_pair.is_empty() and press_pair[0] == p:
			var own_goal_1 := Vector3(-attack_dir * PITCH_HALF_X, 0.0, 0.0)
			if ball.owner_player == null:
				target_pos = ball.position + Vector3(ball.velocity.x, 0.0, ball.velocity.z) * 0.25
			else:
				# Position goal-side between ball carrier and own goal (contain/jockey before lunging!)
				var d_carrier := p.position.distance_to(ball.position)
				target_pos = ball.position.lerp(own_goal_1, 0.14 if d_carrier > 3.2 else 0.04)
			target_pos.y = 0.0
			speed = p.get_effective_sprint_speed() * (0.94 if p.position.distance_to(target_pos) > 4.0 else 0.84) * ai_spd_mult
			p.is_sprinting = p.position.distance_to(target_pos) > 4.2
			if ball.owner_player != null and ball.owner_player.team_id != p.team_id and p.tackle_cooldown <= 0.0 and p.position.distance_to(ball.position) < 2.05:
				var tackle_rate := float(diff_params.get("ai_tackle", 0.90)) if p.team_id == 1 else 0.90
				var in_front := (ball.owner_player.position.x - p.position.x) * attack_dir > -0.30
				var outside_own_box := absf(p.position.x - own_goal_1.x) > 19.0
				if in_front and randf() < delta * 1.35 * tackle_rate:
					var allow_slide := outside_own_box and p.position.distance_to(ball.position) > 1.35 and randf() < 0.025
					_attempt_tackle(p, allow_slide)
		elif press_pair.size() > 1 and press_pair[1] == p:
			var own_goal := Vector3(-attack_dir * PITCH_HALF_X, 0.0, 0.0)
			target_pos = ball.position.lerp(own_goal, 0.14)
			target_pos.y = 0.0
			speed = p.get_effective_move_speed() * 0.95 * ai_spd_mult
			p.is_sprinting = p.position.distance_to(target_pos) > 5.5
		else:
			# Dynamic covering drift so defenders always track lanes
			var phase_d: float = float(Time.get_ticks_msec()) * 0.0011 + float(p.jersey_number) * 1.7
			target_pos += Vector3(sin(phase_d) * 1.8, 0.0, cos(phase_d * 0.8) * 2.2)
	else:
		# Teammates constantly open space & make diagonal attacking runs even when user stands still
		var phase_a: float = float(Time.get_ticks_msec()) * 0.00125 + float(p.jersey_number) * 1.9
		if p.tactical_role in ["ST", "LW", "RW", "CAM"]:
			target_pos += Vector3(attack_dir * (1.8 + sin(phase_a) * 3.0), 0.0, cos(phase_a * 0.9) * 3.2)
			speed = p.get_effective_sprint_speed() * 0.90 * ai_spd_mult
			p.is_sprinting = p.position.distance_to(target_pos) > 4.5 and p.stamina > 0.25
		elif p.tactical_role in ["CM", "CDM", "LM", "RM"]:
			target_pos += Vector3(sin(phase_a * 0.9) * 2.4, 0.0, cos(phase_a) * 2.8)
			speed = p.get_effective_move_speed() * 0.92 * ai_spd_mult

	var sep := Vector3.ZERO
	for other in players:
		if other == p or other.is_goalkeeper or other.is_sent_off:
			continue
		var away_v := p.position - other.position
		away_v.y = 0
		var d := away_v.length()
		if other.team_id == p.team_id:
			if d > 0.01 and d < 4.5:
				sep += away_v.normalized() * ((4.5 - d) * 1.45)
		else:
			if d > 0.01 and d < 1.35:
				sep += away_v.normalized() * ((1.35 - d) * 3.8)

	var desired_dir := (target_pos - p.position)
	desired_dir.y = 0
	var dist_to_target := desired_dir.length()
	var move_vec := Vector3.ZERO
	if dist_to_target > 0.65:
		move_vec = desired_dir.normalized() * speed
	if ball.owner_player == p:
		# Never let separation push an attacking ball carrier backwards away from the opponent goal!
		if sep.x * attack_dir < 0.0:
			sep.x *= 0.12
		move_vec += sep * 0.45
		if move_vec.x * attack_dir < speed * 0.28 and absf(p.position.x - attack_dir * PITCH_HALF_X) > 7.5:
			move_vec.x = attack_dir * speed * 0.45
	else:
		if dist_to_target > 0.65 or sep.length() > 1.35:
			move_vec += sep

	if move_vec.length() > 0.45:
		var max_s := p.get_effective_sprint_speed() * ai_spd_mult
		if move_vec.length() > max_s:
			move_vec = move_vec.normalized() * max_s
		p.velocity = p.velocity.lerp(move_vec, minf(1.0, delta * 9.5))
		p.position += p.velocity * delta
		p.position.x = clampf(p.position.x, -PITCH_HALF_X + 0.9, PITCH_HALF_X - 0.9)
		p.position.z = clampf(p.position.z, -PITCH_HALF_Z + 0.9, PITCH_HALF_Z - 0.9)
	else:
		p.velocity = p.velocity.lerp(Vector3.ZERO, minf(1.0, delta * 10.0))
		p.is_sprinting = false


func _compute_tactical_anchor(p: Footballer3D, team_has_ball: bool, attack_dir: float) -> Vector3:
	var ball_x_norm := clampf(ball.position.x / PITCH_HALF_X, -1.0, 1.0)
	var ball_z_norm := clampf(ball.position.z / PITCH_HALF_Z, -1.0, 1.0)
	var ball_own_half := (ball.position.x * attack_dir < 0.0)

	var mentality_shift := 0.0
	if p.team_id == 0:
		match live_tactic:
			"ataque_total": mentality_shift = 9.0
			"ofensiva": mentality_shift = 5.5
			"ultra_defensiva": mentality_shift = -7.0
			"defensiva": mentality_shift = -4.0

	# Cohesive 3-line Tactical Block with per-team tactical AI identity (pressing / possession / counter / wing_play)
	var team_tac: Dictionary = home_tactics if p.team_id == 0 else away_tactics
	var tac_line := float(team_tac.get("line_height", 0.0))
	var tac_width := float(team_tac.get("width_mult", 1.0))
	var own_goal_x := -attack_dir * PITCH_HALF_X
	var def_line_dist := (24.0 if team_has_ball else 16.5) + tac_line * 0.65
	if ball_own_half and not team_has_ball:
		def_line_dist = clampf(12.5 + tac_line * 0.45 + absf(ball.position.x - own_goal_x) * 0.25, 10.5, 25.0)
	var def_line_x := clampf(own_goal_x + attack_dir * (def_line_dist + mentality_shift * 0.65), -PITCH_HALF_X + 11.5, PITCH_HALF_X - 11.5)

	var tx := p.home_pos.x
	var width_factor := 0.38 if (p.tactical_role in ["LW", "RW", "LM", "RM", "LB", "RB"]) else 0.56
	var tz := clampf(p.home_pos.z * tac_width + ball_z_norm * 9.5 * width_factor, -PITCH_HALF_Z + 2.4, PITCH_HALF_Z - 2.4)

	if p.tactical_role in ["CB", "LB", "RB"]:
		# Compact backline! Never clump inside the goal area.
		var offset_x := 0.0 if p.tactical_role == "CB" else attack_dir * (3.8 if team_has_ball else 1.2)
		tx = clampf(def_line_x + offset_x, -PITCH_HALF_X + 11.0, PITCH_HALF_X - 11.0)
		# Tuck opposite fullback inside for realistic defensive compactness when ball is wide
		if not team_has_ball and p.tactical_role in ["LB", "RB"]:
			if signf(p.home_pos.z) != signf(ball.position.z) and absf(ball.position.z) > 8.0:
				tz = lerpf(tz, signf(p.home_pos.z) * 5.2, 0.45)
			else:
				tz = clampf(p.home_pos.z * 0.85 + ball_z_norm * 3.5, -PITCH_HALF_Z + 3.0, PITCH_HALF_Z - 3.0)
		elif team_has_ball and p.tactical_role in ["LB", "RB"]:
			# Modern overlapping fullbacks pushing into wide midfield
			tx = clampf(tx + attack_dir * 8.0, -PITCH_HALF_X + 12.0, PITCH_HALF_X - 12.0)
	elif p.tactical_role in ["CDM", "CM", "LM", "RM"]:
		var mid_dist := 12.0 if p.tactical_role == "CDM" else 16.5
		if team_has_ball:
			mid_dist += 6.5
		tx = clampf(def_line_x + attack_dir * (mid_dist + mentality_shift * 0.35), -PITCH_HALF_X + 13.0, PITCH_HALF_X - 9.0)
		# Screen central lane in defense
		if not team_has_ball and p.tactical_role == "CDM":
			tz = lerpf(tz, ball.position.z * 0.52, 0.55)
	else: # CAM, LW, RW, ST
		var att_x := ball.position.x + attack_dir * (11.0 if team_has_ball else 14.5)
		var base_att := clampf(def_line_x + attack_dir * (27.5 if team_has_ball else 24.5), -PITCH_HALF_X + 16.0, PITCH_HALF_X - 5.5)
		tx = lerpf(base_att, att_x, 0.45)
		tx = clampf(tx, -PITCH_HALF_X + 16.0, PITCH_HALF_X - 5.0)

	# Smart off-the-ball diagonal runs & box-crashing when a teammate is out wide ready to cross!
	if team_has_ball and ball.owner_player != p and p.tactical_role in ["ST", "LW", "RW", "CAM"]:
		var opp_line := _get_opponent_backline_x(p.team_id)
		var onside_x := (opp_line - 1.2) * attack_dir
		if ball.position.x * attack_dir > -4.0:
			if (onside_x - tx) * attack_dir > 0.0:
				tx = lerpf(tx, clampf(onside_x, -PITCH_HALF_X + 10.0, PITCH_HALF_X - 5.0), 0.72)
		# When ball carrier is on the wing in the final third, crash the penalty spot!
		if ball.position.x * attack_dir > 16.0 and absf(ball.position.z) > 10.0:
			if p.tactical_role == "ST":
				tx = attack_dir * (PITCH_HALF_X - 9.5)
				tz = lerpf(tz, 0.0, 0.75)
			elif p.tactical_role == "CAM":
				tx = attack_dir * (PITCH_HALF_X - 13.5)
				tz = lerpf(tz, -signf(ball.position.z) * 4.5, 0.65)
			elif p.tactical_role in ["LW", "RW"] and signf(p.home_pos.z) != signf(ball.position.z):
				tx = attack_dir * (PITCH_HALF_X - 8.0)
				tz = lerpf(tz, -signf(ball.position.z) * 5.8, 0.70)
		elif p.tactical_role in ["LW", "RW"] and ball.position.x * attack_dir > 14.0:
			tz = lerpf(tz, signf(p.home_pos.z) * 7.8, 0.40)

	return Vector3(tx, 0.0, tz)


func _check_ball_pickup() -> void:
	if ball.owner_player != null or ball.pickup_lock_timer > 0.0:
		return
	if ball.position.y > 2.35:
		return
	for p in players:
		if p.stun_timer > 0.0 or p.is_sent_off:
			continue
		var reach := 1.45
		if p.is_goalkeeper:
			reach = 2.50 if p.is_diving() else 1.78
		elif ball.position.y > 1.90:
			continue
		var horiz_d := Vector2(p.position.x - ball.position.x, p.position.z - ball.position.z).length()
		if horiz_d < reach:
			# Offside trigger when flagged receiver touches the ball!
			if _last_pass_was_offside_check and p == _offside_receiver:
				_last_pass_was_offside_check = false
				_offside_receiver = null
				AudioManager.play_sfx("foul_whistle", 1.15, -2.5)
				if p.team_id == 0:
					home_offsides += 1
				else:
					away_offsides += 1
				_show_commentary("¡FUERA DE JUEGO! Posición adelantada de %s." % p.player_name)
				_start_set_piece("free_kick", 1 - p.team_id, Vector3(p.position.x, 0.0, p.position.z))
				return

			_last_pass_was_offside_check = false
			_offside_receiver = null
			if p.is_goalkeeper and ball.velocity.length() > 15.5:
				if p.team_id == 1:
					home_shots_on += 1
				else:
					away_shots_on += 1
				if p.is_diving() and randf() < 0.56:
					# Directional GK parry wide toward sideline/corner instead of dying in front of goal
					var side_z := signf(ball.position.z) if absf(ball.position.z) > 0.25 else (1.0 if randf() < 0.5 else -1.0)
					var parry_dir := Vector3(0.45 if p.team_id == 0 else -0.45, 0.0, side_z * 1.35)
					ball.parry_toward(parry_dir, 17.8, p)
					p.match_saves += 1
					_hitstop_timer = 0.028
					_crowd_excitement = maxf(_crowd_excitement, 0.72)
					AudioManager.play_sfx("kick_pass", 0.85, -3.0)
					AudioManager.play_sfx("crowd_gasp", 1.0, -5.0)
					_show_commentary("¡Espectacular estirada de %s!" % p.player_name)
				else:
					ball.owner_player = p
					ball.last_touch_team = p.team_id
					ball.last_touch_name = p.player_name
					p.match_saves += 1
					p.trigger_gk_catch()
					_hitstop_timer = 0.022
					_show_commentary("¡Atajadón de %s!" % p.player_name)
			elif not p.is_goalkeeper and ball.velocity.length() > 21.5 and ball.last_touch_team != p.team_id and ball.position.y < 1.85:
				# Physical defender shot block deflection (sparks rebounds & corner kicks!)
				var block_dir := Vector3(1.0 if p.team_id == 0 else -1.0, 0.26, signf(p.position.z - ball.position.z) * 0.95).normalized()
				ball.kick(block_dir * randf_range(9.5, 14.5), p, 0.20, false)
				p.trigger_stumble(0.28)
				_hitstop_timer = 0.022
				AudioManager.play_sfx("tackle", 1.15, -3.5)
				_show_commentary("¡Bloqueo clave de %s!" % p.player_name)
				return
			elif not p.is_goalkeeper and ball.last_kick_was_lofted and ball.position.y > 0.92 and ball.last_kicker != p and ball.last_touch_team == p.team_id:
				# First-time header / volley finish when a lofted cross reaches an attacker in the box!
				var attack_dir := 1.0 if p.team_id == 0 else -1.0
				var in_opp_box := (p.position.x * attack_dir > PENALTY_BOX_X - 2.0) and absf(p.position.z) < PENALTY_BOX_Z
				var player_wants_volley := (p == controlled_player and (_charge_action == "shoot" or _charge_action == "finesse"))
				if ball.position.y > 1.15 and ball.last_kick_was_lofted:
					p.trigger_header()
				if in_opp_box and (player_wants_volley or p != controlled_player):
					if p == controlled_player:
						_cancel_charge()
					var aim_z := clampf(p.facing_dir.z * 3.6, -GOAL_HALF_Z + 0.6, GOAL_HALF_Z - 0.6)
					var tgt := Vector3(attack_dir * PITCH_HALF_X, 1.35, aim_z)
					var vdir := (tgt - ball.position)
					vdir.y = 0
					vdir = vdir.normalized()
					ball.kick(Vector3(vdir.x * 34.5, 3.6, vdir.z * 34.5), p, 0.25, true)
					if p.team_id == 0:
						home_shots += 1
						_haptic(36)
					else:
						away_shots += 1
					AudioManager.play_sfx("kick_shot", 1.08, -2.0)
					var v_msg := "¡CABEZAZO LETAL de %s!" if ball.position.y > 1.38 else "¡VOLEA DE PRIMERA de %s!"
					_show_commentary(v_msg % p.player_name)
				else:
					# Cushioned chest/thigh first touch into oriented run direction
					ball.absorb_touch(p.facing_dir * 3.2, 0.52)
					ball.owner_player = p
					ball.last_touch_team = p.team_id
					ball.last_touch_name = p.player_name
			else:
				ball.owner_player = p
				ball.last_touch_team = p.team_id
				ball.last_touch_name = p.player_name
			break


func _find_nearest_player(list: Array[Footballer3D], pos: Vector3, exclude_gk := false) -> Footballer3D:
	var best: Footballer3D = null
	var best_d := 99999.0
	for p in list:
		if p.is_sent_off or (exclude_gk and p.is_goalkeeper):
			continue
		var d := p.position.distance_to(pos)
		if d < best_d:
			best_d = d
			best = p
	return best


func _find_best_pass_target(passer: Footballer3D, aim_dir: Vector3, allow_long := false, check_lane := false) -> Footballer3D:
	var list := home_players if passer.team_id == 0 else away_players
	var attack_dir := 1.0 if passer.team_id == 0 else -1.0
	var max_dist := 48.0 if allow_long else 40.0
	var best: Footballer3D = null
	var best_score := -999.0
	var fallback_best: Footballer3D = null
	var fallback_d := 9999.0
	for p in list:
		if p == passer or p.is_goalkeeper or p.is_sent_off:
			continue
		var to_p := p.position - passer.position
		to_p.y = 0
		var dist := to_p.length()
		if dist < 2.2 or dist > max_dist:
			continue
		# Track closest safe 360° fallback teammate for assisted passing
		var opp_d_fb := _get_nearest_opponent_dist(p.position, passer.team_id)
		var eff_d := dist - clampf(opp_d_fb * 0.65, 0.0, 4.0)
		if eff_d < fallback_d:
			fallback_d = eff_d
			fallback_best = p
		var dot := to_p.normalized().dot(aim_dir.normalized())
		if dot < -0.25:
			continue
		var sc := dot * 2.6 - dist * (0.015 if allow_long else 0.022)
		if (p.position.x - passer.position.x) * attack_dir > 2.0:
			sc += 0.35
		if check_lane:
			var opp_d := _get_nearest_opponent_dist(p.position, passer.team_id)
			sc += clampf(opp_d * 0.16, 0.0, 1.1)
			if _is_lane_blocked(passer.position, p.position, passer.team_id, 1.45):
				sc -= 1.45
		if sc > best_score:
			best_score = sc
			best = p
	return best if best != null else fallback_best


func _spawn_goal_confetti(goal_x: float, primary_col: Color, accent_col: Color) -> void:
	for col in [primary_col, accent_col]:
		var burst := CPUParticles3D.new()
		burst.one_shot = true
		burst.explosiveness = 0.88
		burst.amount = 65
		burst.lifetime = 2.4
		burst.position = Vector3(goal_x, 2.2, 0.0)
		burst.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		burst.emission_box_extents = Vector3(1.2, 0.8, GOAL_HALF_Z)
		burst.direction = Vector3(-signf(goal_x) * 0.45, 1.0, 0.0)
		burst.spread = 48.0
		burst.initial_velocity_min = 9.0
		burst.initial_velocity_max = 17.5
		burst.gravity = Vector3(0.0, -7.5, 0.0)
		var quad := BoxMesh.new()
		quad.size = Vector3(0.24, 0.14, 0.04)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = col
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		quad.material = mat
		burst.mesh = quad
		add_child(burst)
		burst.emitting = true
		get_tree().create_timer(3.0).timeout.connect(func() -> void:
			if is_instance_valid(burst):
				burst.queue_free()
		)


func _trigger_goal(scoring_team: int) -> void:
	_reset_live_inputs()
	_haptic(95)
	_cam_shake = 0.55
	state = "goal_celebration"
	state_timer = 2.4
	celebration_team = scoring_team
	_update_score_labels()
	AudioManager.play_sfx("goal", 1.0, -2.0)

	var sc_club := home_club if scoring_team == 0 else away_club
	var goal_x := PITCH_HALF_X if scoring_team == 0 else -PITCH_HALF_X
	if scoring_team == 0:
		_net_ripple_away = 1.0
	else:
		_net_ripple_home = 1.0
	_crowd_excitement = 1.0
	_ft_added_sec = minf(_ft_added_sec + (0.65 / 90.0) * match_duration, (5.0 / 90.0) * match_duration)
	_spawn_goal_confetti(goal_x, Color(sc_club.get("primary", "#0ea5e9")), Color(sc_club.get("accent", "#f5c542")))

	var scorer_name := ball.last_touch_name if not ball.last_touch_name.is_empty() else "Delantero"
	var sim_min := int(clampf((elapsed_time / maxf(1.0, match_duration)) * 90.0, 1.0, 90.0))
	goal_scorers.append({"team": scoring_team, "name": scorer_name, "min": sim_min})
	_last_scorer_player = null
	var sc_list := home_players if scoring_team == 0 else away_players
	for sp_c in sc_list:
		if sp_c.player_name == scorer_name:
			_last_scorer_player = sp_c
			sp_c.match_goals += 1
			break
	if _last_scorer_player == null and sc_list.size() > 9:
		_last_scorer_player = sc_list[9]
		_last_scorer_player.match_goals += 1
	var passer_cand := _last_passer_home if scoring_team == 0 else _last_passer_away
	if passer_cand != null and is_instance_valid(passer_cand) and passer_cand != _last_scorer_player and passer_cand.team_id == scoring_team:
		passer_cand.match_assists += 1
	_sync_jumbotron_screens()

	if home_score < away_score:
		_was_trailing = true
	if scoring_team == 0:
		GameData.unlock_achievement("first_goal")
		if home_score >= 3:
			GameData.unlock_achievement("hat_trick")
		if ball.last_kick_was_finesse:
			GameData.unlock_achievement("finesse_master")
			_bonus_coins += 1
			_bonus_reasons.append("+1 Golazo colocado")
	_goal_slowmo_timer = 0.55
	Engine.time_scale = 0.42

	var team_name := str(home_club["name"]) if scoring_team == 0 else str(away_club["name"])
	var team_short := str(home_club.get("short", "LOC")) if scoring_team == 0 else str(away_club.get("short", "VIS"))
	var assist_txt := ""
	if passer_cand != null and is_instance_valid(passer_cand) and passer_cand != _last_scorer_player and passer_cand.team_id == scoring_team:
		assist_txt = " (Asist: %s)" % passer_cand.player_name
	_match_highlights.append({"min": sim_min, "icon": "⚽", "text": "%s [%s]%s" % [scorer_name, team_short, assist_txt]})
	lbl_goal_title.text = "¡GOOOOL DE %s!" % team_name.to_upper()
	lbl_goal_sub.text = "%s  (%d')" % [scorer_name, sim_min]
	goal_banner.visible = true
	_show_tv_lower_third(
		"⚽ GOL • %d'" % sim_min,
		scorer_name.to_upper(),
		"%s  %d - %d  %s%s" % [str(home_club.get("short", "LOC")), home_score, away_score, str(away_club.get("short", "VIS")), assist_txt],
		Color(sc_club.get("primary", "#0ea5e9"))
	)
	_show_commentary("¡GOLAZO de %s para %s al minuto %d!" % [scorer_name, team_name, sim_min])


func _ensure_polish_nodes() -> void:
	if _pass_target_ring == null:
		_pass_target_ring = MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.85
		tm.outer_radius = 1.05
		_pass_target_ring.mesh = tm
		var tmat := StandardMaterial3D.new()
		tmat.albedo_color = Color(0.16, 0.92, 0.98, 0.85)
		tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_pass_target_ring.material_override = tmat
		_pass_target_ring.visible = false
		add_child(_pass_target_ring)
	if _pass_line_mesh == null:
		_pass_line_mesh = MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.14, 0.02, 1.0)
		_pass_line_mesh.mesh = bm
		var lmat := StandardMaterial3D.new()
		lmat.albedo_color = Color(0.16, 0.92, 0.98, 0.45)
		lmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_pass_line_mesh.material_override = lmat
		_pass_line_mesh.visible = false
		add_child(_pass_line_mesh)
	if _power_bar_bg == null and hud_layer != null:
		_power_bar_bg = ColorRect.new()
		_power_bar_bg.color = Color(0.05, 0.08, 0.14, 0.88)
		_power_bar_bg.size = Vector2(72, 9)
		_power_bar_bg.visible = false
		_power_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud_layer.add_child(_power_bar_bg)
		_power_bar_fill = ColorRect.new()
		_power_bar_fill.color = Color(0.12, 0.92, 0.50)
		_power_bar_fill.position = Vector2(1, 1)
		_power_bar_fill.size = Vector2(0, 7)
		_power_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_power_bar_bg.add_child(_power_bar_fill)


func _update_gameplay_polish(_delta: float) -> void:
	_ensure_polish_nodes()
	# 1. Turf Pass Target Indicator (ring + subtle arrow line)
	var show_pass := (
		state == "playing"
		and control_mode == "jugador"
		and controlled_player != null
		and ball.owner_player == controlled_player
	)
	if show_pass:
		var aim_d := _get_input_aim_dir(controlled_player.facing_dir)
		var tgt := _find_best_pass_target(controlled_player, aim_d, false)
		if tgt != null:
			_pass_target_ring.visible = true
			_pass_target_ring.global_position = Vector3(tgt.global_position.x, 0.06, tgt.global_position.z)
			var p0 := controlled_player.global_position
			var p1 := tgt.global_position
			var mid := (p0 + p1) * 0.5
			var seg := p1 - p0
			seg.y = 0.0
			var dist := maxf(0.1, seg.length())
			_pass_line_mesh.visible = true
			_pass_line_mesh.global_position = Vector3(mid.x, 0.05, mid.z)
			_pass_line_mesh.scale = Vector3(1.0, 1.0, dist)
			_pass_line_mesh.rotation = Vector3(0.0, atan2(seg.x, seg.z), 0.0)
		else:
			_pass_target_ring.visible = false
			_pass_line_mesh.visible = false
	else:
		if _pass_target_ring != null:
			_pass_target_ring.visible = false
		if _pass_line_mesh != null:
			_pass_line_mesh.visible = false

	# 2. Floating Power Charge Bar above controlled player
	if _power_bar_bg != null:
		if not _charge_action.is_empty() and controlled_player != null and camera != null:
			var pct := clampf(_charge_time / 0.85, 0.0, 1.0)
			var head_pos := controlled_player.global_position + Vector3(0.0, 2.55, 0.0)
			if not camera.is_position_behind(head_pos):
				var sp := camera.unproject_position(head_pos)
				_power_bar_bg.visible = true
				_power_bar_bg.position = sp - Vector2(36, 12)
				_power_bar_fill.size.x = 70.0 * pct
				_power_bar_fill.color = Color(0.12, 0.92, 0.50) if pct < 0.48 else (Color(0.98, 0.82, 0.18) if pct < 0.78 else Color(0.96, 0.24, 0.24))
			else:
				_power_bar_bg.visible = false
		else:
			_power_bar_bg.visible = false


func _toggle_tactic_popup() -> void:
	if hud_layer == null:
		_cycle_live_tactic()
		return
	if _tactic_popup != null and is_instance_valid(_tactic_popup):
		_tactic_popup.visible = not _tactic_popup.visible
		return
	_tactic_popup = PanelContainer.new()
	_tactic_popup.position = Vector2(18, 62)
	_tactic_popup.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.09, 0.17, 0.95), UiTheme.COL_GOLD, 10, 8, 8, 2))
	hud_layer.add_child(_tactic_popup)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_tactic_popup.add_child(vb)
	var opts := [
		["Presión Alta", "ataque_total", "pressing", 5.5, 1.08],
		["Contraataque", "ultra_defensiva", "counter", -4.5, 0.94],
		["Posesión", "equilibrada", "possession", 3.5, 1.14],
	]
	for opt in opts:
		var b := Button.new()
		b.text = str(opt[0])
		b.custom_minimum_size = Vector2(156, 36)
		b.focus_mode = Control.FOCUS_NONE
		var t_key := str(opt[1])
		var st_key := str(opt[2])
		var lh := float(opt[3])
		var wm := float(opt[4])
		var lbl_t := str(opt[0])
		b.pressed.connect(func() -> void:
			home_tactics["style"] = st_key
			home_tactics["line_height"] = lh
			home_tactics["width_mult"] = wm
			_set_live_tactic(t_key)
			if btn_tactic_pill != null:
				btn_tactic_pill.text = "Táctica: %s" % lbl_t
			_tactic_popup.visible = false
		)
		vb.add_child(b)


func _ensure_referee_node() -> void:
	if _ref_node != null:
		return
	_ref_node = Node3D.new()
	_ref_node.position = Vector3(0.0, 0.0, -11.0)
	add_child(_ref_node)
	var black_m := StandardMaterial3D.new()
	black_m.albedo_color = Color(0.08, 0.09, 0.12)
	black_m.roughness = 0.84
	var skin_m := StandardMaterial3D.new()
	skin_m.albedo_color = Color(0.84, 0.65, 0.48)
	skin_m.roughness = 0.68
	var hair_m := StandardMaterial3D.new()
	hair_m.albedo_color = Color(0.10, 0.09, 0.08)
	hair_m.roughness = 0.88

	var ref_glb_ok := false
	if ResourceLoader.exists("res://assets/models/footballer_pro_rigged.glb"):
		var sc: PackedScene = load("res://assets/models/footballer_pro_rigged.glb")
		if sc != null:
			var rig := sc.instantiate() as Node3D
			rig.scale = Vector3(1.18, 1.15, 1.18)
			_ref_node.add_child(rig)
			var m_list := rig.find_children("*", "MeshInstance3D", true, false)
			if not m_list.is_empty():
				var mi := m_list[0] as MeshInstance3D
				var scnt := mi.get_surface_override_material_count()
				if scnt > 0:
					mi.set_surface_override_material(0, skin_m)
				if scnt > 1:
					# Official neon-yellow / black collar referee jersey
					mi.set_surface_override_material(1, Footballer3D._make_tripo_jersey_shader_mat(Color(0.95, 0.86, 0.14), Color(0.08, 0.09, 0.12), 4))
				if scnt > 2:
					mi.set_surface_override_material(2, black_m)
				if scnt > 3:
					mi.set_surface_override_material(3, black_m)
				if scnt > 4:
					mi.set_surface_override_material(4, black_m)
				if scnt > 5:
					mi.set_surface_override_material(5, hair_m)
			_ref_skel = rig.find_child("Skeleton3D", true, false) as Skeleton3D
			_ref_ap = rig.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if _ref_skel != null:
				_ref_b_br = _ref_skel.find_bone("BoneRoot")
				_ref_b_hip = _ref_skel.find_bone("Hip")
				if _ref_b_hip >= 0:
					var hr := _ref_skel.get_bone_global_rest(_ref_b_hip).origin
					_ref_hip_xz = Vector2(hr.x, hr.z)
			if _ref_ap != null:
				_ref_ap.callback_mode_process = AnimationPlayer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
				Footballer3D._install_tripo_clean_library(_ref_ap, false)
				if _ref_ap.has_animation("idle"):
					_ref_ap.play("idle")
					_ref_ap.seek(0.0, true)
					_ref_cur_anim = "idle"
			ref_glb_ok = true

	if not ref_glb_ok:
		var shirt_m := StandardMaterial3D.new()
		shirt_m.albedo_color = Color(0.95, 0.86, 0.12)
		shirt_m.roughness = 0.78
		var torso := MeshInstance3D.new()
		var t_cap := CapsuleMesh.new()
		t_cap.radius = 0.20; t_cap.height = 0.78
		torso.mesh = t_cap; torso.material_override = shirt_m; torso.position = Vector3(0.0, 1.14, 0.0)
		_ref_node.add_child(torso)
		var head := MeshInstance3D.new()
		var h_sph := SphereMesh.new()
		h_sph.radius = 0.14; h_sph.height = 0.28
		head.mesh = h_sph; head.material_override = skin_m; head.position = Vector3(0.0, 1.66, 0.0)
		_ref_node.add_child(head)

	# Ground shadow disc under referee
	var rshad := MeshInstance3D.new()
	var rsm := CylinderMesh.new()
	rsm.top_radius = 0.50; rsm.bottom_radius = 0.50; rsm.height = 0.015; rsm.radial_segments = 14
	rshad.mesh = rsm
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.01, 0.04, 0.02, 0.25)
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rshad.material_override = rmat
	rshad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rshad.position = Vector3(0.0, 0.020, 0.0)
	_ref_node.add_child(rshad)

	# Animated 3D yellow/red card held above referee's right hand
	_ref_card_mesh = MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(0.22, 0.30, 0.028)
	_ref_card_mesh.mesh = cm
	_ref_card_mat = StandardMaterial3D.new()
	_ref_card_mat.albedo_color = Color(0.98, 0.86, 0.10)
	_ref_card_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ref_card_mesh.material_override = _ref_card_mat
	_ref_card_mesh.position = Vector3(-0.32, 2.18, 0.18)
	_ref_card_mesh.visible = false
	_ref_node.add_child(_ref_card_mesh)


func _update_referee(delta: float) -> void:
	_ensure_referee_node()
	if _ref_card_timer > 0.0:
		_ref_card_timer = maxf(0.0, _ref_card_timer - delta)
		if _ref_card_mesh != null:
			_ref_card_mesh.visible = (_ref_card_timer > 0.0)
			_ref_card_mesh.position.y = 2.20 + sin(_anim_clock * 10.0) * 0.06
	# Keep referee jogging diagonally ~10-12m behind play without blocking passing lanes
	var target := Vector3(clampf(ball.position.x * 0.78, -PITCH_HALF_X + 7.0, PITCH_HALF_X - 7.0), 0.0, clampf(ball.position.z - 9.5, -PITCH_HALF_Z + 3.0, PITCH_HALF_Z - 3.0))
	var diff := target - _ref_node.position
	diff.y = 0.0
	var ref_spd := 0.0
	if diff.length() > 1.2:
		var step := minf(diff.length(), 7.4 * delta)
		_ref_node.position += diff.normalized() * step
		ref_spd = step / maxf(delta, 0.001)
		_ref_node.rotation.y = lerp_angle(_ref_node.rotation.y, atan2(diff.x, diff.z), minf(1.0, delta * 10.0))
	else:
		var look_b := ball.position - _ref_node.position
		look_b.y = 0.0
		if look_b.length_squared() > 0.2:
			_ref_node.rotation.y = lerp_angle(_ref_node.rotation.y, atan2(look_b.x, look_b.z), minf(1.0, delta * 8.0))

	if _ref_ap != null:
		var desired_a := "complain_02" if _ref_card_timer > 0.0 else ("run" if ref_spd > 3.8 else ("walk" if ref_spd > 0.5 else "idle"))
		if _ref_ap.has_animation(desired_a):
			if _ref_cur_anim != desired_a:
				_ref_ap.play(desired_a, 0.16)
				_ref_cur_anim = desired_a
			var rate := 1.0 if desired_a in ["idle", "complain_02"] else (clampf(ref_spd / 5.4, 0.9, 2.0) if desired_a == "run" else clampf(ref_spd / 1.65, 0.85, 2.0))
			_ref_ap.advance(delta * rate)
			if _ref_skel != null and _ref_b_br >= 0 and _ref_b_hip >= 0:
				var br_t := _ref_skel.get_bone_pose(_ref_b_br)
				var hg := br_t * _ref_skel.get_bone_pose_position(_ref_b_hip)
				_ref_skel.set_bone_pose_position(_ref_b_hip, br_t.affine_inverse() * Vector3(_ref_hip_xz.x, hg.y, _ref_hip_xz.y))


func _show_referee_card(offender: Footballer3D, is_red: bool) -> void:
	_ensure_referee_node()
	_ref_card_timer = 2.8
	if _ref_card_mat != null:
		_ref_card_mat.albedo_color = Color(0.95, 0.16, 0.18) if is_red else Color(0.98, 0.86, 0.10)
	if _ref_card_mesh != null:
		_ref_card_mesh.visible = true
	if hud_layer != null:
		if _card_banner == null:
			_card_banner = PanelContainer.new()
			_card_banner.anchor_left = 0.5
			_card_banner.anchor_right = 0.5
			_card_banner.anchor_top = 0.34
			_card_banner.anchor_bottom = 0.34
			_card_banner.offset_left = -205
			_card_banner.offset_right = 205
			_card_banner.offset_top = 0
			_card_banner.offset_bottom = 40
			_card_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hud_layer.add_child(_card_banner)
			_card_banner_lbl = Label.new()
			_card_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_card_banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_card_banner.add_child(_card_banner_lbl)
		var col := Color(0.95, 0.18, 0.20) if is_red else Color(0.98, 0.82, 0.12)
		_card_banner.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.08, 0.14, 0.94), col, 10, 14, 6, 2))
		_card_banner_lbl.text = "%s  #%d %s" % ["🟥 EXPULSIÓN — ROJA" if is_red else "🟨 TARJETA AMARILLA", offender.jersey_number, offender.player_name]
		UiTheme.style_heading(_card_banner_lbl, 14, col)
		_card_banner.visible = true
		_card_banner_timer = 2.8
	var sim_min := int(clampf((elapsed_time / maxf(1.0, match_duration)) * 90.0, 1.0, 90.0))
	var c_short := str(home_club.get("short", "LOC")) if offender.team_id == 0 else str(away_club.get("short", "VIS"))
	_match_highlights.append({"min": sim_min, "icon": "🟥" if is_red else "🟨", "text": "%s [%s]" % [offender.player_name, c_short]})
	_show_tv_lower_third(
		("🟥 EXPULSIÓN • %d'" if is_red else "🟨 AMONESTACIÓN • %d'") % sim_min,
		"#%d %s" % [offender.jersey_number, offender.player_name.to_upper()],
		"Tarjeta %s • %s" % ["Roja directa" if is_red else "Amarilla", c_short],
		Color(0.95, 0.18, 0.20) if is_red else Color(0.98, 0.82, 0.12)
	)


func _show_tv_lower_third(badge_txt: String, title_txt: String, sub_txt: String, accent_col: Color) -> void:
	if hud_layer == null:
		return
	if _tv_lower_third == null:
		_tv_lower_third = PanelContainer.new()
		_tv_lower_third.anchor_left = 0.0
		_tv_lower_third.anchor_right = 0.0
		_tv_lower_third.anchor_top = 1.0
		_tv_lower_third.anchor_bottom = 1.0
		_tv_lower_third.offset_left = 20
		_tv_lower_third.offset_right = 385
		_tv_lower_third.offset_top = -126
		_tv_lower_third.offset_bottom = -58
		_tv_lower_third.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud_layer.add_child(_tv_lower_third)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		_tv_lower_third.add_child(hb)
		_tv_lt_accent = ColorRect.new()
		_tv_lt_accent.custom_minimum_size = Vector2(6, 52)
		hb.add_child(_tv_lt_accent)
		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 2)
		hb.add_child(vb)
		_tv_lt_title = Label.new()
		vb.add_child(_tv_lt_title)
		_tv_lt_sub = Label.new()
		vb.add_child(_tv_lt_sub)
	_tv_lower_third.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.08, 0.14, 0.94), accent_col, 10, 12, 8, 2))
	_tv_lt_accent.color = accent_col
	_tv_lt_title.text = "%s   |   %s" % [badge_txt, title_txt]
	UiTheme.style_heading(_tv_lt_title, 13, Color(0.98, 0.99, 1.0))
	_tv_lt_sub.text = sub_txt
	_tv_lt_sub.add_theme_font_size_override("font_size", 12)
	_tv_lt_sub.add_theme_color_override("font_color", accent_col.lightened(0.32))
	_tv_lower_third.visible = true
	_tv_lt_timer = 3.8


func _spawn_trophy_ceremony() -> void:
	if _trophy_stage != null and is_instance_valid(_trophy_stage):
		return
	_trophy_stage = Node3D.new()
	_trophy_stage.position = Vector3(0.0, 0.0, 0.0)
	add_child(_trophy_stage)
	var podium_mat := StandardMaterial3D.new()
	podium_mat.albedo_color = Color(0.08, 0.12, 0.22)
	podium_mat.roughness = 0.35
	podium_mat.metallic = 0.25
	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.98, 0.80, 0.20)
	gold_mat.metallic = 0.85
	gold_mat.roughness = 0.18
	gold_mat.emission_enabled = true
	gold_mat.emission = Color(0.96, 0.76, 0.18)
	gold_mat.emission_energy_multiplier = 0.65
	var base := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 2.6
	bm.bottom_radius = 3.0
	bm.height = 0.45
	bm.radial_segments = 24
	base.mesh = bm
	base.material_override = podium_mat
	base.position = Vector3(0.0, 0.225, 0.0)
	_trophy_stage.add_child(base)
	var rim := MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 2.45
	rm.outer_radius = 2.68
	rim.mesh = rm
	rim.material_override = gold_mat
	rim.position = Vector3(0.0, 0.46, 0.0)
	_trophy_stage.add_child(rim)
	var cup_stem := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.18
	sm.bottom_radius = 0.36
	sm.height = 0.72
	cup_stem.mesh = sm
	cup_stem.material_override = gold_mat
	cup_stem.position = Vector3(0.0, 0.82, 0.0)
	_trophy_stage.add_child(cup_stem)
	var cup_bowl := MeshInstance3D.new()
	var cbm := CylinderMesh.new()
	cbm.top_radius = 0.62
	cbm.bottom_radius = 0.24
	cbm.height = 0.88
	cup_bowl.mesh = cbm
	cup_bowl.material_override = gold_mat
	cup_bowl.position = Vector3(0.0, 1.56, 0.0)
	_trophy_stage.add_child(cup_bowl)
	_spawn_goal_confetti(0.0, Color(0.98, 0.82, 0.22), Color(home_club.get("primary", "#0ea5e9")))


func _add_highlights_block(vb: VBoxContainer) -> void:
	var hl_box := PanelContainer.new()
	hl_box.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.10, 0.16, 0.92), UiTheme.COL_BORDER, 10, 12, 8, 1))
	vb.add_child(hl_box)
	var hvb := VBoxContainer.new()
	hvb.add_theme_constant_override("separation", 4)
	hl_box.add_child(hvb)
	var ht := Label.new()
	ht.text = "📺 RESUMEN DE JUGADAS CLAVE"
	UiTheme.style_heading(ht, 12, UiTheme.COL_GOLD)
	hvb.add_child(ht)
	if _match_highlights.is_empty():
		var none_l := Label.new()
		none_l.text = "Sin goles ni incidencias registradas hasta el momento."
		none_l.add_theme_font_size_override("font_size", 11)
		none_l.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
		hvb.add_child(none_l)
		return
	var start_idx := maxi(0, _match_highlights.size() - 6)
	for i in range(start_idx, _match_highlights.size()):
		var ev: Dictionary = _match_highlights[i]
		var el := Label.new()
		el.text = "%02d'  %s  %s" % [int(ev.get("min", 1)), str(ev.get("icon", "•")), str(ev.get("text", ""))]
		el.add_theme_font_size_override("font_size", 12)
		el.add_theme_color_override("font_color", UiTheme.COL_TEXT)
		hvb.add_child(el)


func _reset_kickoff() -> void:
	_throw_release_taker = null
	_throw_release_timer = 0.0
	ball.reset_to(Vector3.ZERO)
	for p in players:
		if p.is_sent_off:
			continue
		p.position = p.home_pos
		p.reset_pose()
	if control_mode == "leyenda" and legend_player != null:
		_select_controlled_player(legend_player)
	elif control_mode == "jugador" and not home_players.is_empty():
		var kickoff_p := _find_nearest_player(home_players, Vector3.ZERO, true)
		_select_controlled_player(kickoff_p if kickoff_p != null else home_players[9])
	AudioManager.play_sfx("whistle_start", 1.05, -4.0)


func _update_camera(delta: float, zooming: bool) -> void:
	if _tv_lt_timer > 0.0:
		_tv_lt_timer = maxf(0.0, _tv_lt_timer - delta)
		if _tv_lt_timer <= 0.0 and _tv_lower_third != null:
			_tv_lower_third.visible = false
	if _cam_attrs != null:
		var gfx_q := str(GameData.user_settings.get("gfx_quality", "medio"))
		var want_dof := zooming and gfx_q != "bajo"
		_cam_attrs.dof_blur_far_enabled = want_dof
		if want_dof and camera != null:
			var tgt := _last_scorer_player.position if (_last_scorer_player != null and is_instance_valid(_last_scorer_player)) else ball.position
			_cam_attrs.dof_blur_far_distance = maxf(8.0, camera.position.distance_to(tgt) + 5.5)
	if _walkout_timer > 0.0 and state == "playing":
		_walkout_timer = maxf(0.0, _walkout_timer - delta)
		var t_wo := 1.0 - (_walkout_timer / 1.45)
		var start_p := Vector3(0.0, 4.2, -(PITCH_HALF_Z - 1.5))
		var end_p := Vector3(0.0, 24.0, 31.5)
		camera.position = start_p.lerp(end_p, smoothstep(0.0, 1.0, t_wo))
		camera.fov = lerpf(50.0, 44.0, t_wo)
		camera.look_at(Vector3(0.0, 1.2, 0.0), Vector3.UP)
		return
	if state == "set_piece" and (sp_type == "free_kick" or sp_type == "penalty" or sp_type == "corner"):
		var attack_dir := 1.0 if sp_team == 0 else -1.0
		var goal_center := Vector3(attack_dir * PITCH_HALF_X, 1.4, sp_aim * (GOAL_HALF_Z * 0.55))
		var to_goal := (goal_center - ball.position)
		to_goal.y = 0.0
		var dir_norm := to_goal.normalized() if to_goal.length_squared() > 0.1 else Vector3(attack_dir, 0.0, 0.0)
		var back_dist := 9.2 if sp_type == "penalty" else (11.5 if sp_type == "free_kick" else 13.0)
		var cam_h := 3.6 if sp_type == "penalty" else (4.4 if sp_type == "free_kick" else 6.8)
		var desired_sp := ball.position - dir_norm * back_dist + Vector3(0.0, cam_h, 0.0)
		camera.fov = lerpf(camera.fov, 48.0, minf(1.0, delta * 5.0))
		camera.position = camera.position.lerp(desired_sp, minf(1.0, delta * 5.5))
		var look_sp := ball.position + dir_norm * 14.0 + Vector3(0.0, 1.2, 0.0)
		camera.look_at(look_sp, Vector3.UP)
		return

	var focus := ball.position
	if zooming and _last_scorer_player != null and is_instance_valid(_last_scorer_player):
		focus = _last_scorer_player.position
	elif control_mode == "leyenda" and legend_player != null and not zooming:
		focus = legend_player.position.lerp(ball.position, 0.35)
	elif zooming and controlled_player != null:
		focus = ball.position.lerp(controlled_player.position, 0.45)

	var offset := Vector3(0.0, 24.0, 31.5)
	var target_fov := 44.0
	if zooming:
		offset = Vector3(0.0, 11.5, 16.5)
		target_fov = 38.0
	elif control_mode == "leyenda":
		offset = Vector3(0.0, 18.0, 24.5)
		target_fov = 46.0
	else:
		match _camera_mode:
			"dinamica":
				offset = Vector3(0.0, 18.5, 24.5)
				target_fov = 46.0
			"tactica":
				offset = Vector3(0.0, 31.5, 36.5)
				target_fov = 42.0
			_: # tv_clasica
				offset = Vector3(0.0, 24.0, 31.5)
				target_fov = 44.0

	if not zooming and controlled_player != null:
		var p_spd := Vector2(controlled_player.velocity.x, controlled_player.velocity.z).length()
		if p_spd > 6.2:
			target_fov += clampf((p_spd - 6.2) * 0.95, 0.0, 3.8)
	camera.fov = lerpf(camera.fov, target_fov, minf(1.0, delta * 5.0))
	var desired := Vector3(clampf(focus.x * 0.76, -24.0, 24.0), 0.0, clampf(focus.z * 0.50, -9.5, 9.5)) + offset
	if _cam_shake > 0.005:
		_cam_shake = maxf(0.0, _cam_shake - delta * 1.45)
		desired += Vector3(randf_range(-1.0, 1.0), randf_range(-0.6, 0.6), randf_range(-1.0, 1.0)) * _cam_shake
	camera.position = camera.position.lerp(desired, minf(1.0, delta * 5.0))
	camera.look_at(Vector3(clampf(focus.x * 0.80, -30.0, 30.0), 0.8, clampf(focus.z * 0.56, -13.0, 13.0)), Vector3.UP)


func _sync_jumbotron_screens() -> void:
	if _jumbo_score_labels.is_empty():
		return
	var clk_txt := lbl_clock.text if lbl_clock != null else "1T 00'"
	var txt := "%s  %d - %d  %s\n%s" % [str(home_club.get("short", "LOC")), home_score, away_score, str(away_club.get("short", "VIS")), clk_txt]
	for jl in _jumbo_score_labels:
		if is_instance_valid(jl) and jl.text != txt:
			jl.text = txt


func _update_clock_ui() -> void:
	if lbl_clock == null:
		return
	var raw_min := (elapsed_time / maxf(1.0, match_duration)) * 90.0
	if not halftime_shown and raw_min >= 45.0:
		var extra_1 := maxi(1, int(ceilf(raw_min - 45.0)))
		lbl_clock.text = "1T 45+%d'" % extra_1
	elif raw_min >= 90.0:
		var extra_2 := maxi(1, int(ceilf(raw_min - 90.0)))
		lbl_clock.text = "2T 90+%d'" % extra_2
	else:
		var sim_min := int(clampf(raw_min, 0.0, 90.0))
		var half := "1T" if not halftime_shown else "2T"
		lbl_clock.text = "%s %02d'" % [half, sim_min]
	_sync_jumbotron_screens()


func _show_commentary(msg: String) -> void:
	if lbl_commentary != null:
		lbl_commentary.text = msg
	_commentary_timer = 3.4


func _dismiss_pre_match() -> void:
	if state != "pre_match":
		return
	pre_match_modal.visible = false
	state = "playing"
	_walkout_timer = 1.45
	AudioManager.play_sfx("whistle_start", 1.0, -3.0)
	var comeback_t := str(GameData.match_config.get("comeback_title", ""))
	if not comeback_t.is_empty():
		_show_commentary("¡REMONTADA HISTÓRICA: %s! ¡Vamos a darle la vuelta!" % comeback_t)
	else:
		_show_commentary("¡Pitazo inicial! ¡%s vs %s en vivo!" % [str(home_club["name"]), str(away_club["name"])])


func _trigger_halftime() -> void:
	_reset_live_inputs()
	state = "halftime"
	AudioManager.play_sfx("whistle_end", 1.05, -3.0)
	_populate_halftime_modal()
	halftime_modal.visible = true


func _end_match() -> void:
	state = "full_time"
	AudioManager.play_sfx("whistle_end", 1.0, -2.0)

	var won_trophy := false
	if mode == "career":
		var res := CareerManager.record_match_result(home_score, away_score)
		GameData.last_match_result = res
		if home_score > away_score and (bool(res.get("season_finished", false)) or bool(res.get("won_cup", false)) or str(GameData.match_config.get("competition", "")).to_lower().find("final") != -1):
			won_trophy = true
	elif mode == "exhibition":
		CareerManager.records["total_goals"] = int(CareerManager.records["total_goals"]) + home_score
		CareerManager.records["matches_played"] = int(CareerManager.records["matches_played"]) + 1
		if home_score > away_score and away_score == 0:
			GameData.unlock_achievement("clean_sheet")
		CareerManager.save_now()
	elif mode == "comeback":
		if home_score > away_score:
			GameData.unlock_achievement("comeback_hero")
			won_trophy = true
	elif mode == "tournament":
		GameData.last_match_result = {"home_score": home_score, "away_score": away_score, "won": home_score >= away_score}
		if home_score >= away_score:
			won_trophy = true

	if won_trophy:
		_spawn_trophy_ceremony()

	_populate_fulltime_modal()
	fulltime_modal.visible = true


func _show_set_piece_ui(title_txt: String, btn_txt: String) -> void:
	if set_piece_bar == null:
		return
	lbl_sp_title.text = title_txt
	btn_sp_exec.text = btn_txt
	set_piece_bar.visible = true


func _hide_set_piece_ui() -> void:
	if set_piece_bar != null:
		set_piece_bar.visible = false
	if _sp_aim_arrow != null:
		_sp_aim_arrow.visible = false


func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 10
	add_child(hud_layer)

	var root := MarginContainer.new()
	root.theme = UiTheme.theme_main
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m_left := 18
	var m_right := 18
	var m_top := 12
	var m_bot := 14
	if UiTheme.is_touch:
		var scr := DisplayServer.screen_get_size()
		var safe := DisplayServer.get_display_safe_area()
		if scr.x > 0 and scr.y > 0 and safe.size.x > 0 and safe.size.y > 0:
			var sx := 1280.0 / float(scr.x)
			var sy := 720.0 / float(scr.y)
			m_left = maxi(m_left, int(safe.position.x * sx) + 10)
			m_right = maxi(m_right, int((scr.x - (safe.position.x + safe.size.x)) * sx) + 10)
			m_top = maxi(m_top, int(safe.position.y * sy) + 8)
			m_bot = maxi(m_bot, int((scr.y - (safe.position.y + safe.size.y)) * sy) + 10)
	root.add_theme_constant_override("margin_left", m_left)
	root.add_theme_constant_override("margin_right", m_right)
	root.add_theme_constant_override("margin_top", m_top)
	root.add_theme_constant_override("margin_bottom", m_bot)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(root)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(vbox)

	# Top Bar: Quick Tactics (left) + TV Broadcast Scoreboard (center) + Pause (right)
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(top_bar)

	if mode not in ["skill_drill", "penalties"]:
		btn_tactic_pill = Button.new()
		btn_tactic_pill.text = "Táctica: Equilibrada"
		btn_tactic_pill.focus_mode = Control.FOCUS_NONE
		btn_tactic_pill.custom_minimum_size = Vector2(174, 38)
		btn_tactic_pill.add_theme_font_size_override("font_size", 13)
		btn_tactic_pill.pressed.connect(_toggle_tactic_popup)
		top_bar.add_child(btn_tactic_pill)
	else:
		var sp_tl := Control.new()
		sp_tl.custom_minimum_size = Vector2(110, 0)
		sp_tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_bar.add_child(sp_tl)

	var spacer_l := Control.new()
	spacer_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(spacer_l)

	# Broadcast Scoreboard themed by competition
	var comp_txt := str(GameData.match_config.get("competition", ""))
	if comp_txt.is_empty() or comp_txt == "Partido de Exhibición":
		comp_txt = str(home_club.get("league_name", "PARTIDO EN VIVO"))
	var comp_low := comp_txt.to_lower()
	var sb_accent := UiTheme.COL_ACCENT
	if comp_low.contains("libertadores"):
		sb_accent = Color(0.96, 0.78, 0.24)
	elif comp_low.contains("champions"):
		sb_accent = Color(0.26, 0.62, 1.0)
	elif comp_low.contains("mundial") or comp_low.contains("world") or comp_low.contains("eliminatorias"):
		sb_accent = Color(0.18, 0.88, 0.52)
	elif comp_low.contains("sudamericana") or comp_low.contains("europa"):
		sb_accent = Color(0.98, 0.58, 0.18)
	elif comp_low.contains("copa"):
		sb_accent = Color(0.22, 0.86, 0.96)
	var sb_panel := PanelContainer.new()
	sb_panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.07, 0.14, 0.94), sb_accent, 10, 14, 5, 2, true))
	sb_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(sb_panel)

	var sb_wrap := VBoxContainer.new()
	sb_wrap.add_theme_constant_override("separation", 2)
	sb_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sb_panel.add_child(sb_wrap)

	if mode != "skill_drill":
		var comp_hdr := Label.new()
		comp_hdr.text = comp_txt.to_upper()
		comp_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(comp_hdr, 10, sb_accent)
		comp_hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sb_wrap.add_child(comp_hdr)

	var sb_row := HBoxContainer.new()
	sb_row.add_theme_constant_override("separation", 10)
	sb_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sb_wrap.add_child(sb_row)

	if mode == "skill_drill":
		var drill_names := {
			"target_shot": "TIRO AL BLANCO",
			"slalom": "SLALOM DE REGATE",
			"precision_pass": "PASES DE PRECISIÓN",
			"free_kick_drill": "TIROS LIBRES",
			"crossing_drill": "CENTROS Y VOLEAS",
		}
		var dlbl := Label.new()
		dlbl.text = str(drill_names.get(drill_type, "PRUEBA"))
		UiTheme.style_heading(dlbl, 18, UiTheme.COL_GOLD)
		sb_row.add_child(dlbl)

		lbl_clock = Label.new()
		lbl_clock.text = "45 s  |  PTS: 0"
		UiTheme.style_mono(lbl_clock, 18, UiTheme.COL_ACCENT)
		sb_row.add_child(lbl_clock)
		lbl_home_score = Label.new()
		lbl_away_score = Label.new()
	else:
		# Home club color strip + crest + short + score
		var h_strip := ColorRect.new()
		h_strip.custom_minimum_size = Vector2(5, 32)
		h_strip.color = Color(home_club.get("primary", "#1f6feb"))
		sb_row.add_child(h_strip)

		sb_row.add_child(_make_match_crest(home_club, 42))
		var lh := Label.new()
		lh.text = str(home_club["short"])
		UiTheme.style_heading(lh, 18, Color.WHITE)
		sb_row.add_child(lh)

		lbl_home_score = Label.new()
		lbl_home_score.text = str(home_score)
		UiTheme.style_mono(lbl_home_score, 24, UiTheme.COL_ACCENT)
		sb_row.add_child(lbl_home_score)

		var clk_bg := PanelContainer.new()
		clk_bg.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.08, 0.13, 0.24, 0.96), UiTheme.COL_GOLD, 6, 10, 3, 1))
		clk_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sb_row.add_child(clk_bg)
		var clk_h := HBoxContainer.new()
		clk_h.add_theme_constant_override("separation", 4)
		clk_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clk_bg.add_child(clk_h)
		var wx_str := str(GameData.match_config.get("weather", "dia")).to_lower()
		var wx_icon := "☀️"
		if wx_str.contains("lluvia"):
			wx_icon = "🌧️"
		elif wx_str.contains("nieve"):
			wx_icon = "❄️"
		elif wx_str.contains("noche"):
			wx_icon = "🌙"
		elif wx_str.contains("atardecer"):
			wx_icon = "🌇"
		var wx_lbl := Label.new()
		wx_lbl.text = wx_icon
		wx_lbl.add_theme_font_size_override("font_size", 12)
		wx_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clk_h.add_child(wx_lbl)
		lbl_clock = Label.new()
		lbl_clock.text = "1T 00'"
		lbl_clock.custom_minimum_size = Vector2(72, 0)
		lbl_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_mono(lbl_clock, 16, UiTheme.COL_GOLD)
		clk_h.add_child(lbl_clock)

		lbl_away_score = Label.new()
		lbl_away_score.text = str(away_score)
		UiTheme.style_mono(lbl_away_score, 24, UiTheme.COL_ACCENT)
		sb_row.add_child(lbl_away_score)

		var la := Label.new()
		la.text = str(away_club["short"])
		UiTheme.style_heading(la, 18, Color.WHITE)
		sb_row.add_child(la)
		sb_row.add_child(_make_match_crest(away_club, 42))

		var a_strip := ColorRect.new()
		a_strip.custom_minimum_size = Vector2(5, 32)
		a_strip.color = Color(away_club.get("primary", "#d41a28"))
		sb_row.add_child(a_strip)

	var spacer_r := Control.new()
	spacer_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(spacer_r)

	replay_badge = PanelContainer.new()
	replay_badge.visible = false
	UiTheme.style_pill(replay_badge, UiTheme.COL_DANGER)
	top_bar.add_child(replay_badge)
	var rep_h := HBoxContainer.new()
	rep_h.add_theme_constant_override("separation", 8)
	replay_badge.add_child(rep_h)
	var rep_l := Label.new()
	rep_l.text = "● REPETICIÓN"
	UiTheme.style_heading(rep_l, 13, UiTheme.COL_DANGER)
	rep_h.add_child(rep_l)
	var btn_skip_rep := Button.new()
	btn_skip_rep.text = "SALTAR ⏭"
	btn_skip_rep.focus_mode = Control.FOCUS_NONE
	btn_skip_rep.add_theme_font_size_override("font_size", 11)
	btn_skip_rep.pressed.connect(_finish_goal_replay)
	rep_h.add_child(btn_skip_rep)

	var btn_pause := Button.new()
	btn_pause.text = "❚❚ PAUSA"
	btn_pause.focus_mode = Control.FOCUS_NONE
	btn_pause.custom_minimum_size = Vector2(102, 40)
	btn_pause.pressed.connect(_toggle_pause)
	top_bar.add_child(btn_pause)

	# Commentary Ticker
	lbl_commentary = Label.new()
	lbl_commentary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(lbl_commentary, 17, Color(0.96, 0.98, 1.0))
	UiTheme.add_text_outline(lbl_commentary, 3)
	lbl_commentary.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(lbl_commentary)

	# Interactive Set-Piece / Penalty Aim & Power Panel
	set_piece_bar = PanelContainer.new()
	set_piece_bar.visible = false
	set_piece_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	set_piece_bar.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.08, 0.16, 0.94), UiTheme.COL_GOLD, 12, 18, 10, 2, true))
	vbox.add_child(set_piece_bar)
	var sp_v := VBoxContainer.new()
	sp_v.add_theme_constant_override("separation", 6)
	set_piece_bar.add_child(sp_v)
	lbl_sp_title = Label.new()
	lbl_sp_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(lbl_sp_title, 15, UiTheme.COL_GOLD)
	sp_v.add_child(lbl_sp_title)
	var sp_h := HBoxContainer.new()
	sp_h.add_theme_constant_override("separation", 12)
	sp_v.add_child(sp_h)
	lbl_sp_aim = Label.new()
	lbl_sp_aim.text = "Dirección: CENTRO"
	lbl_sp_aim.custom_minimum_size = Vector2(230, 0)
	UiTheme.style_mono(lbl_sp_aim, 13, Color.WHITE)
	sp_h.add_child(lbl_sp_aim)
	pb_sp_power = ProgressBar.new()
	pb_sp_power.custom_minimum_size = Vector2(160, 18)
	pb_sp_power.show_percentage = false
	sp_h.add_child(pb_sp_power)
	btn_sp_exec = Button.new()
	btn_sp_exec.text = "EJECUTAR"
	btn_sp_exec.focus_mode = Control.FOCUS_NONE
	btn_sp_exec.custom_minimum_size = Vector2(110, 34)
	UiTheme.style_primary_button(btn_sp_exec, UiTheme.COL_ACCENT)
	btn_sp_exec.pressed.connect(func() -> void:
		if state == "penalty_shootout":
			_execute_penalty_kick()
		elif state == "set_piece":
			_execute_set_piece()
	)
	sp_h.add_child(btn_sp_exec)

	# Middle stretch + Goal Banner
	var mid := CenterContainer.new()
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(mid)

	goal_banner = PanelContainer.new()
	goal_banner.visible = false
	goal_banner.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.08, 0.16, 0.95), UiTheme.COL_GOLD, 16, 36, 16, 3, true))
	goal_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid.add_child(goal_banner)

	var gvbox := VBoxContainer.new()
	gvbox.alignment = BoxContainer.ALIGNMENT_CENTER
	goal_banner.add_child(gvbox)
	lbl_goal_title = Label.new()
	lbl_goal_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(lbl_goal_title, 34, UiTheme.COL_GOLD)
	gvbox.add_child(lbl_goal_title)
	lbl_goal_sub = Label.new()
	lbl_goal_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(lbl_goal_sub, 19, Color.WHITE)
	gvbox.add_child(lbl_goal_sub)

	# Bottom Row: Virtual Joystick (left) | Active Player + Radar (center) | 2-row Action Cluster (right)
	var bottom := HBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(bottom)

	joystick = VirtualJoystick.new()
	joystick.visible = (control_mode != "espectador")
	bottom.add_child(joystick)

	var mid_sp := Control.new()
	mid_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(mid_sp)

	var center_col := VBoxContainer.new()
	center_col.size_flags_vertical = Control.SIZE_SHRINK_END
	center_col.alignment = BoxContainer.ALIGNMENT_END
	center_col.add_theme_constant_override("separation", 5)
	center_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(center_col)

	# Live Shot / Pass Power Bar (shown while holding TIRO, COLOCADO, PASE, or FILTRADO)
	power_bar_panel = PanelContainer.new()
	power_bar_panel.visible = false
	power_bar_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	power_bar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	power_bar_panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.08, 0.16, 0.92), UiTheme.COL_GOLD, 8, 12, 4, 1))
	center_col.add_child(power_bar_panel)

	var pwr_h := HBoxContainer.new()
	pwr_h.add_theme_constant_override("separation", 8)
	pwr_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	power_bar_panel.add_child(pwr_h)

	lbl_charge_type = Label.new()
	lbl_charge_type.text = "TIRO"
	UiTheme.style_heading(lbl_charge_type, 12, UiTheme.COL_GOLD)
	lbl_charge_type.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pwr_h.add_child(lbl_charge_type)

	pb_charge = ProgressBar.new()
	pb_charge.custom_minimum_size = Vector2(126, 12)
	pb_charge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pb_charge.value = 0.0
	pb_charge.show_percentage = false
	pb_charge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pwr_h.add_child(pb_charge)

	# Active Player + Stamina bar
	var ap_pill := PanelContainer.new()
	ap_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ap_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ap_pill.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.08, 0.16, 0.88), UiTheme.COL_ACCENT, 8, 12, 4, 1))
	center_col.add_child(ap_pill)

	var ap_h := HBoxContainer.new()
	ap_h.add_theme_constant_override("separation", 10)
	ap_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ap_pill.add_child(ap_h)

	lbl_active_player = Label.new()
	lbl_active_player.text = "#9 Delantero (ST)"
	UiTheme.style_heading(lbl_active_player, 13, UiTheme.COL_ACCENT)
	lbl_active_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ap_h.add_child(lbl_active_player)

	pb_stamina = ProgressBar.new()
	pb_stamina.custom_minimum_size = Vector2(72, 10)
	pb_stamina.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pb_stamina.value = 100.0
	pb_stamina.show_percentage = false
	pb_stamina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ap_h.add_child(pb_stamina)

	# Tactical Minimap / Radar
	if mode not in ["skill_drill", "penalties"]:
		radar = MatchRadarControl.new()
		radar.pitch_half_x = PITCH_HALF_X
		radar.pitch_half_z = PITCH_HALF_Z
		radar.home_color = Color(home_club.get("primary", "#1f6feb"))
		radar.away_color = Color(away_club.get("primary", "#d41a28"))
		radar.visible = bool(GameData.user_settings.get("show_radar", true))
		radar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		center_col.add_child(radar)

	if not UiTheme.is_touch and control_mode != "espectador":
		var hint := Label.new()
		hint.text = "WASD: Mover | J/Esp: Pase/Presión | I: Filtrado/Marca | K: Tiro/Entrada | O: Colocado/Barrida | E: Regate | 1/2/3: Táctica"
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint.add_theme_font_size_override("font_size", 11)
		hint.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0, 0.88))
		UiTheme.add_text_outline(hint, 2)
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		center_col.add_child(hint)

	var sp2 := Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(sp2)

	# Right Action Pad: EA SPORTS FC Mobile 4-button ergonomic multi-touch arc
	action_pad = FCActionPad.new()
	action_pad.visible = (control_mode != "espectador" and mode != "penalties")
	_sync_touch_visibility_for_gamepad()
	action_pad.size_flags_vertical = Control.SIZE_SHRINK_END
	action_pad.pass_down.connect(_on_pass_down)
	action_pad.pass_up.connect(_on_pass_up)
	action_pad.through_down.connect(_on_through_down)
	action_pad.through_up.connect(_on_through_up)
	action_pad.shoot_down.connect(_on_shoot_down)
	action_pad.shoot_up.connect(_on_shoot_up)
	action_pad.finesse_down.connect(_on_finesse_down)
	action_pad.finesse_up.connect(_on_finesse_up)
	action_pad.cross_pressed.connect(_execute_cross)
	action_pad.sprint_changed.connect(func(held: bool) -> void: _sprint_held = held)
	action_pad.skill_pressed.connect(_on_skill_move_pressed)
	action_pad.switch_pressed.connect(_on_switch_pressed)
	bottom.add_child(action_pad)


func _make_action_button(lbl: String, col: Color, sz: Vector2) -> Button:
	var b := Button.new()
	b.text = lbl
	b.custom_minimum_size = sz
	b.focus_mode = Control.FOCUS_NONE
	var n_sb := UiTheme.make_panel_style(Color(col.r, col.g, col.b, 0.86), Color.WHITE, 26, 4, 4, 2)
	var p_sb := UiTheme.make_panel_style(col.darkened(0.22), UiTheme.COL_ACCENT, 26, 4, 4, 2)
	b.add_theme_stylebox_override("normal", n_sb)
	b.add_theme_stylebox_override("hover", n_sb)
	b.add_theme_stylebox_override("pressed", p_sb)
	b.add_theme_font_override("font", UiTheme.font_bold)
	b.add_theme_font_size_override("font_size", 13 if UiTheme.is_touch else 12)
	b.add_theme_color_override("font_color", Color(0.03, 0.06, 0.12))
	return b


func _build_modals() -> void:
	modal_layer = CanvasLayer.new()
	modal_layer.layer = 20
	modal_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(modal_layer)

	# 1. Pre-Match Lineup Intro Modal
	pre_match_modal = ColorRect.new()
	pre_match_modal.color = Color(0.02, 0.04, 0.09, 0.82)
	pre_match_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pre_match_modal.visible = false
	pre_match_modal.theme = UiTheme.theme_main
	modal_layer.add_child(pre_match_modal)

	# 2. Halftime Summary Modal
	halftime_modal = ColorRect.new()
	halftime_modal.color = Color(0.02, 0.04, 0.09, 0.84)
	halftime_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	halftime_modal.visible = false
	halftime_modal.theme = UiTheme.theme_main
	modal_layer.add_child(halftime_modal)

	# 3. Pause + Live Substitutions Modal
	pause_modal = ColorRect.new()
	pause_modal.color = Color(0.02, 0.04, 0.09, 0.82)
	pause_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_modal.visible = false
	pause_modal.theme = UiTheme.theme_main
	modal_layer.add_child(pause_modal)

	# 4. Full-time Broadcast Summary Modal
	fulltime_modal = ColorRect.new()
	fulltime_modal.color = Color(0.02, 0.04, 0.09, 0.86)
	fulltime_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fulltime_modal.visible = false
	fulltime_modal.theme = UiTheme.theme_main
	modal_layer.add_child(fulltime_modal)


func _populate_pre_match_modal() -> void:
	for ch in pre_match_modal.get_children():
		ch.queue_free()
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pre_match_modal.add_child(cc)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(680, 0)
	panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(UiTheme.COL_PANEL, UiTheme.COL_ACCENT, 16, 26, 20, 2, true))
	cc.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var comp_l := Label.new()
	comp_l.text = str(GameData.match_config.get("competition", "PARTIDO EN VIVO")).to_upper()
	comp_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(comp_l, 15, UiTheme.COL_ACCENT)
	vb.add_child(comp_l)

	var vs_row := HBoxContainer.new()
	vs_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vs_row.add_theme_constant_override("separation", 22)
	vb.add_child(vs_row)

	vs_row.add_child(_make_match_crest(home_club, 84))
	var h_col := VBoxContainer.new()
	vs_row.add_child(h_col)
	var hn := Label.new()
	hn.text = str(home_club["name"])
	UiTheme.style_heading(hn, 20, Color.WHITE)
	h_col.add_child(hn)
	var hf := Label.new()
	hf.text = "OVR %d  •  %s • %s" % [int(home_club["ovr"]), str(home_tactics.get("formation", "4-3-3")), str(home_tactics.get("style", "balanced")).capitalize()]
	hf.add_theme_color_override("font_color", UiTheme.COL_GOLD)
	h_col.add_child(hf)

	var vsl := Label.new()
	vsl.text = "VS"
	UiTheme.style_heading(vsl, 26, UiTheme.COL_GOLD)
	vs_row.add_child(vsl)

	var a_col := VBoxContainer.new()
	vs_row.add_child(a_col)
	var an := Label.new()
	an.text = str(away_club["name"])
	an.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UiTheme.style_heading(an, 20, Color.WHITE)
	a_col.add_child(an)
	var af := Label.new()
	af.text = "OVR %d  •  %s • %s" % [int(away_club["ovr"]), str(away_tactics.get("formation", "4-3-3")), str(away_tactics.get("style", "balanced")).capitalize()]
	af.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	af.add_theme_color_override("font_color", UiTheme.COL_INFO)
	a_col.add_child(af)
	vs_row.add_child(_make_match_crest(away_club, 84))

	var meta := Label.new()
	meta.text = "Estadio: %s  •  Clima: %s  •  IA: %s" % [
		str(home_club["stadium"]), weather.capitalize(), str(diff_params.get("label", "Aficionado"))
	]
	meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	meta.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	vb.add_child(meta)

	# Key starters portrait cards preview (TV broadcast lineup)
	if home_players.size() >= 11:
		var lu_title := Label.new()
		lu_title.text = "ALINEACIÓN TITULAR • SALIDA POR EL TÚNEL"
		lu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(lu_title, 11, UiTheme.COL_GOLD)
		vb.add_child(lu_title)

		var cards_row := HBoxContainer.new()
		cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
		cards_row.add_theme_constant_override("separation", 6)
		vb.add_child(cards_row)
		var h_c := Color(home_club.get("primary", "#1f6feb"))
		for i in [0, 2, 5, 8, 9, 10]:
			var sp := home_players[i]
			var card := PanelContainer.new()
			card.custom_minimum_size = Vector2(82, 58)
			card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.07, 0.11, 0.18, 0.94), UiTheme.COL_GOLD if sp.is_captain else h_c, 8, 6, 4, 1))
			cards_row.add_child(card)
			var cvb := VBoxContainer.new()
			cvb.add_theme_constant_override("separation", 1)
			card.add_child(cvb)
			var top_l := Label.new()
			top_l.text = "#%d %s%s" % [sp.jersey_number, sp.tactical_role, " (C)" if sp.is_captain else ""]
			top_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UiTheme.style_heading(top_l, 10, UiTheme.COL_GOLD if sp.is_captain else UiTheme.COL_INFO)
			cvb.add_child(top_l)
			var nm_l := Label.new()
			var parts := sp.player_name.split(" ")
			nm_l.text = parts[parts.size() - 1].left(10)
			nm_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nm_l.add_theme_font_size_override("font_size", 11)
			nm_l.add_theme_color_override("font_color", Color.WHITE)
			cvb.add_child(nm_l)
			var ov_l := Label.new()
			ov_l.text = "OVR %d" % sp.ovr
			ov_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ov_l.add_theme_font_size_override("font_size", 9)
			ov_l.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
			cvb.add_child(ov_l)

	var b_go := Button.new()
	b_go.text = "¡PITAZO INICIAL!"
	b_go.custom_minimum_size = Vector2(220, 44)
	b_go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiTheme.style_primary_button(b_go, UiTheme.COL_ACCENT)
	b_go.pressed.connect(_dismiss_pre_match)
	vb.add_child(b_go)


func _populate_halftime_modal() -> void:
	for ch in halftime_modal.get_children():
		ch.queue_free()
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	halftime_modal.add_child(cc)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(UiTheme.COL_PANEL, UiTheme.COL_GOLD, 16, 26, 22, 2, true))
	cc.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var t := Label.new()
	t.text = "ENTRETIEMPO — 45'"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(t, 26, UiTheme.COL_GOLD)
	vb.add_child(t)

	_add_match_stats_block(vb)
	_add_highlights_block(vb)

	var btn_2nd := Button.new()
	btn_2nd.text = "Iniciar 2.º Tiempo"
	btn_2nd.custom_minimum_size = Vector2(240, 46)
	btn_2nd.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiTheme.style_primary_button(btn_2nd, UiTheme.COL_ACCENT)
	btn_2nd.pressed.connect(func() -> void:
		AudioManager.play_sfx("whistle_start", 1.0, -3.0)
		halftime_modal.visible = false
		_reset_kickoff()
		state = "playing"
		_show_commentary("¡Comienza la segunda mitad!")
	)
	vb.add_child(btn_2nd)


func _populate_pause_modal() -> void:
	for ch in pause_modal.get_children():
		ch.queue_free()
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_modal.add_child(cc)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 0)
	panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(UiTheme.COL_PANEL, UiTheme.COL_GOLD, 16, 24, 20, 2, true))
	cc.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var pt := Label.new()
	pt.text = "PARTIDO EN PAUSA — PIZARRA EN VIVO"
	pt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(pt, 24, UiTheme.COL_GOLD)
	vb.add_child(pt)

	# Quick tactics + Camera strip
	if mode not in ["skill_drill", "penalties"]:
		var tr := HBoxContainer.new()
		tr.add_theme_constant_override("separation", 8)
		vb.add_child(tr)
		for tk in [["ultra_defensiva", "Ultra Defensiva"], ["equilibrada", "Equilibrada"], ["ataque_total", "Ataque Total"]]:
			var tb := Button.new()
			tb.text = str(tk[1])
			tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if live_tactic == str(tk[0]):
				UiTheme.style_primary_button(tb, UiTheme.COL_ACCENT)
			var tk_c := str(tk[0])
			tb.pressed.connect(func() -> void:
				_set_live_tactic(tk_c)
				_populate_pause_modal()
			)
			tr.add_child(tb)

		# Live Camera Selector
		var cam_row := HBoxContainer.new()
		cam_row.add_theme_constant_override("separation", 8)
		vb.add_child(cam_row)
		var cam_lbl := Label.new()
		cam_lbl.text = "CÁMARA:"
		UiTheme.style_heading(cam_lbl, 12, UiTheme.COL_TEXT_MUTED)
		cam_row.add_child(cam_lbl)
		for ck in [["tv_clasica", "TV Clásica"], ["dinamica", "Dinámica"], ["tactica", "Táctica Alta"]]:
			var cb := Button.new()
			cb.text = str(ck[1])
			cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cb.add_theme_font_size_override("font_size", 12)
			if _camera_mode == str(ck[0]):
				UiTheme.style_primary_button(cb, UiTheme.COL_INFO)
			var ck_c := str(ck[0])
			cb.pressed.connect(func() -> void:
				_camera_mode = ck_c
				GameData.user_settings["camera_mode"] = ck_c
				GameData.save_settings()
				AudioManager.play_sfx("click", 1.08, -6.0)
				_populate_pause_modal()
			)
			cam_row.add_child(cb)

		# Live Substitutions section (pick starter out + bench in!)
		var sub_hdr := Label.new()
		sub_hdr.text = "CAMBIOS EN VIVO (%d/%d) — 1) Elige titular que sale (con energía)  2) Elige suplente que entra:" % [subs_made, MAX_SUBS]
		sub_hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UiTheme.style_heading(sub_hdr, 12, UiTheme.COL_TEXT_MUTED)
		vb.add_child(sub_hdr)

		if home_bench.is_empty() or subs_made >= MAX_SUBS:
			var no_s := Label.new()
			no_s.text = "Sin cambios disponibles."
			no_s.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
			vb.add_child(no_s)
		else:
			# Build sorted list of most fatigued outfield starters (top 5 shown)
			var outfield_idx: Array[int] = []
			for i in range(home_players.size()):
				var hp := home_players[i]
				if not hp.is_goalkeeper and not hp.is_sent_off:
					outfield_idx.append(i)
			outfield_idx.sort_custom(func(a: int, b: int) -> bool: return home_players[a].stamina < home_players[b].stamina)
			if _selected_sub_out_idx < 0 or _selected_sub_out_idx >= home_players.size() or home_players[_selected_sub_out_idx].is_goalkeeper or home_players[_selected_sub_out_idx].is_sent_off:
				_selected_sub_out_idx = outfield_idx[0] if not outfield_idx.is_empty() else -1

			var out_row := HBoxContainer.new()
			out_row.add_theme_constant_override("separation", 6)
			vb.add_child(out_row)
			for oi in range(mini(5, outfield_idx.size())):
				var p_idx: int = outfield_idx[oi]
				var hp := home_players[p_idx]
				var ob := Button.new()
				var sname := hp.player_name.split(" ")[-1]
				ob.text = "↓ %s (%d%%)" % [sname, int(hp.stamina * 100.0)]
				ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				ob.add_theme_font_size_override("font_size", 11)
				if _selected_sub_out_idx == p_idx:
					UiTheme.style_primary_button(ob, UiTheme.COL_DANGER)
				var captured_idx := p_idx
				ob.pressed.connect(func() -> void:
					_selected_sub_out_idx = captured_idx
					AudioManager.play_sfx("click", 1.0, -6.0)
					_populate_pause_modal()
				)
				out_row.add_child(ob)

			var sub_row := HBoxContainer.new()
			sub_row.add_theme_constant_override("separation", 8)
			vb.add_child(sub_row)
			for bi in range(mini(4, home_bench.size())):
				var bp: Dictionary = home_bench[bi]
				var sb := Button.new()
				sb.text = "↑ %s (%s %d)" % [str(bp["name"]).split(" ")[-1], str(bp["pos"]), int(bp["ovr"])]
				sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sb.add_theme_font_size_override("font_size", 12)
				var b_idx := bi
				sb.pressed.connect(func() -> void:
					_perform_live_sub(b_idx)
					_populate_pause_modal()
				)
				sub_row.add_child(sb)

	# Action buttons
	var act := HBoxContainer.new()
	act.add_theme_constant_override("separation", 10)
	vb.add_child(act)

	var b_res := Button.new()
	b_res.text = "Reanudar"
	b_res.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.style_primary_button(b_res, UiTheme.COL_ACCENT)
	b_res.pressed.connect(_toggle_pause)
	act.add_child(b_res)

	var b_cfg := Button.new()
	b_cfg.text = "⚙ Ajustes"
	b_cfg.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		SettingsOverlayScript.open(modal_layer, func() -> void:
			if radar != null:
				radar.visible = bool(GameData.user_settings.get("show_radar", true))
			if joystick != null:
				joystick.apply_touch_prefs()
			if action_pad != null:
				action_pad.apply_touch_prefs()
			_sync_touch_visibility_for_gamepad()
		)
	)
	act.add_child(b_cfg)

	if mode not in ["skill_drill", "penalties"] and not _replay_buf.is_empty():
		var b_rep := Button.new()
		b_rep.text = "🎬 Repetición"
		UiTheme.style_primary_button(b_rep, UiTheme.COL_INFO)
		b_rep.pressed.connect(_start_instant_replay_from_pause)
		act.add_child(b_rep)

	var b_rst := Button.new()
	b_rst.text = "Reiniciar"
	b_rst.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene()
	)
	act.add_child(b_rst)

	var b_exit := Button.new()
	b_exit.text = "Salir"
	b_exit.pressed.connect(_exit_to_previous_screen)
	act.add_child(b_exit)


func _perform_live_sub(bench_idx: int) -> void:
	if subs_made >= MAX_SUBS or bench_idx >= home_bench.size():
		return
	var target_out: Footballer3D = null
	if _selected_sub_out_idx >= 0 and _selected_sub_out_idx < home_players.size():
		var cand := home_players[_selected_sub_out_idx]
		if not cand.is_goalkeeper and not cand.is_sent_off:
			target_out = cand
	if target_out == null:
		var min_stam := 2.0
		for p in home_players:
			if not p.is_goalkeeper and not p.is_sent_off and p.stamina < min_stam:
				min_stam = p.stamina
				target_out = p
	if target_out == null:
		return
	var incoming: Dictionary = home_bench[bench_idx]
	var out_name := target_out.player_name
	target_out.apply_substitution(incoming)
	home_bench.remove_at(bench_idx)
	subs_made += 1
	_selected_sub_out_idx = -1
	if _quick_sub_btn != null:
		_quick_sub_btn.visible = false
	AudioManager.play_sfx("confirm", 1.05, -4.0)
	var sim_min := int(clampf((elapsed_time / maxf(1.0, match_duration)) * 90.0, 1.0, 90.0))
	_match_highlights.append({"min": sim_min, "icon": "🔄", "text": "Entra %s por %s" % [target_out.player_name, out_name]})
	_show_tv_lower_third(
		"🔄 SUSTITUCIÓN • %d'" % sim_min,
		"ENTRA: %s" % target_out.player_name.to_upper(),
		"SALE: %s  •  Energía 100%%" % out_name,
		UiTheme.COL_ACCENT
	)
	_show_commentary("CAMBIO: Entra %s por %s (energía al 100%%)." % [target_out.player_name, out_name])
	_refresh_active_player_hud()


func _step_ai_substitutions(delta: float) -> void:
	if mode in ["skill_drill", "penalties"] or away_subs_made >= 3 or away_bench.is_empty():
		return
	var sim_min := (elapsed_time / maxf(1.0, match_duration)) * 90.0
	if sim_min < 58.0 or sim_min > 86.0:
		return
	_ai_sub_timer += delta
	if _ai_sub_timer < 7.5:
		return
	_ai_sub_timer = 0.0
	var worst_p: Footballer3D = null
	var min_s := 0.48 if away_score >= home_score else 0.62
	for ap in away_players:
		if ap.is_goalkeeper or ap.is_sent_off:
			continue
		if ap.stamina < min_s:
			min_s = ap.stamina
			worst_p = ap
	if worst_p == null:
		return
	var best_bi := 0
	var best_ovr := -1
	for bi in range(away_bench.size()):
		var b_info: Dictionary = away_bench[bi]
		if str(b_info.get("pos", "")) == "GK":
			continue
		var ov := int(b_info.get("ovr", 70))
		if ov > best_ovr:
			best_ovr = ov
			best_bi = bi
	var incoming: Dictionary = away_bench[best_bi]
	var out_n := worst_p.player_name
	worst_p.apply_substitution(incoming)
	away_bench.remove_at(best_bi)
	away_subs_made += 1
	_show_commentary("CAMBIO RIVAL (%s): Entra %s por %s." % [str(away_club.get("short", "VIS")), worst_p.player_name, out_n])


func _update_quick_sub_ui(delta: float) -> void:
	if mode in ["skill_drill", "penalties"] or control_mode == "espectador" or hud_layer == null:
		if _quick_sub_btn != null:
			_quick_sub_btn.visible = false
		return
	_quick_sub_accum += delta
	if _quick_sub_accum < 1.0:
		return
	_quick_sub_accum = 0.0
	if subs_made >= MAX_SUBS or home_bench.is_empty():
		if _quick_sub_btn != null:
			_quick_sub_btn.visible = false
		return
	var tired_idx := -1
	var min_st := 0.34
	for i in range(home_players.size()):
		var hp := home_players[i]
		if not hp.is_goalkeeper and not hp.is_sent_off and hp.stamina < min_st:
			min_st = hp.stamina
			tired_idx = i
	if tired_idx < 0:
		if _quick_sub_btn != null:
			_quick_sub_btn.visible = false
		return
	_quick_sub_out_idx = tired_idx
	if _quick_sub_btn == null:
		_quick_sub_btn = Button.new()
		_quick_sub_btn.focus_mode = Control.FOCUS_NONE
		_quick_sub_btn.position = Vector2(18, 60)
		_quick_sub_btn.custom_minimum_size = Vector2(276, 36)
		_quick_sub_btn.add_theme_font_size_override("font_size", 12)
		UiTheme.style_primary_button(_quick_sub_btn, UiTheme.COL_ACCENT)
		_quick_sub_btn.pressed.connect(_execute_quick_sub)
		hud_layer.add_child(_quick_sub_btn)
	var out_p := home_players[tired_idx]
	var in_name := str(home_bench[0].get("name", "Suplente")).split(" ")[-1]
	var out_short := out_p.player_name.split(" ")[-1]
	_quick_sub_btn.text = "🔄 CAMBIO: %s (%d%%) → %s" % [out_short, int(out_p.stamina * 100.0), in_name]
	_quick_sub_btn.visible = (state == "playing")


func _execute_quick_sub() -> void:
	if _quick_sub_out_idx >= 0 and _quick_sub_out_idx < home_players.size() and not home_bench.is_empty() and subs_made < MAX_SUBS:
		_selected_sub_out_idx = _quick_sub_out_idx
		_perform_live_sub(0)


func _update_live_aim_arrow() -> void:
	if _live_aim_arrow == null:
		_live_aim_arrow = Node3D.new()
		var shaft := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.18, 0.02, 1.85)
		shaft.mesh = sm
		shaft.position = Vector3(0.0, 0.04, 1.55)
		shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_live_aim_mat = StandardMaterial3D.new()
		_live_aim_mat.albedo_color = Color(0.16, 0.94, 0.84, 0.50)
		_live_aim_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_live_aim_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		shaft.material_override = _live_aim_mat
		_live_aim_arrow.add_child(shaft)
		var tip := MeshInstance3D.new()
		var tm := PrismMesh.new()
		tm.size = Vector3(0.46, 0.52, 0.03)
		tip.mesh = tm
		tip.rotation_degrees = Vector3(90, 0, 0)
		tip.position = Vector3(0.0, 0.045, 2.65)
		tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tip.material_override = _live_aim_mat
		_live_aim_arrow.add_child(tip)
		_live_aim_arrow.visible = false
		add_child(_live_aim_arrow)
	var show := (state == "playing" and control_mode != "espectador" and controlled_player != null and ball.owner_player == controlled_player)
	_live_aim_arrow.visible = show
	if not show:
		return
	var aim_d := _get_input_aim_dir(controlled_player.facing_dir)
	_live_aim_arrow.position = Vector3(controlled_player.position.x, 0.02, controlled_player.position.z)
	_live_aim_arrow.rotation = Vector3(0.0, atan2(aim_d.x, aim_d.z), 0.0)
	if not _charge_action.is_empty():
		var r := clampf(_charge_time / MAX_CHARGE_TIME, 0.0, 1.0)
		_live_aim_arrow.scale = Vector3(1.0, 1.0, lerpf(1.0, 1.85, r))
		if (_charge_action == "shoot" or _charge_action == "finesse") and r >= 0.60 and r <= 0.82:
			_live_aim_mat.albedo_color = Color(1.0, 0.86, 0.16, 0.88)
		elif _charge_action == "shoot" or _charge_action == "finesse":
			_live_aim_mat.albedo_color = Color(0.98, 0.38, 0.24, 0.72)
		else:
			_live_aim_mat.albedo_color = Color(0.14, 0.96, 0.56, 0.72)
	else:
		_live_aim_arrow.scale = Vector3(1.0, 1.0, 0.95)
		_live_aim_mat.albedo_color = Color(0.16, 0.92, 0.96, 0.42)


func _add_match_stats_block(vb: VBoxContainer) -> void:
	var score_row := HBoxContainer.new()
	score_row.alignment = BoxContainer.ALIGNMENT_CENTER
	score_row.add_theme_constant_override("separation", 18)
	vb.add_child(score_row)
	score_row.add_child(_make_match_crest(home_club, 64))
	var sc_lbl := Label.new()
	sc_lbl.text = "%s  %d - %d  %s" % [str(home_club["short"]), home_score, away_score, str(away_club["short"])]
	UiTheme.style_mono(sc_lbl, 28, Color.WHITE)
	score_row.add_child(sc_lbl)
	score_row.add_child(_make_match_crest(away_club, 64))

	var tot_p := maxf(0.1, home_poss_time + away_poss_time)
	var h_pct := int(round((home_poss_time / tot_p) * 100.0))
	var stats_box := VBoxContainer.new()
	stats_box.add_theme_constant_override("separation", 7)
	vb.add_child(stats_box)

	var pairs := [
		["POSESIÓN", "%d%%" % h_pct, "%d%%" % (100 - h_pct), float(h_pct) / 100.0],
		["REMATES", str(home_shots), str(away_shots), float(home_shots + 1) / float(home_shots + away_shots + 2)],
		["A PUERTA", str(home_shots_on), str(away_shots_on), float(home_shots_on + 1) / float(home_shots_on + away_shots_on + 2)],
		["PASES", str(home_passes), str(away_passes), float(home_passes + 1) / float(home_passes + away_passes + 2)],
		["CÓRNERS / FALTAS", "%d / %d" % [home_corners, home_fouls], "%d / %d" % [away_corners, away_fouls], 0.5],
	]
	for pr in pairs:
		stats_box.add_child(UiTheme.make_stat_comparison_row(str(pr[0]), str(pr[1]), str(pr[2]), float(pr[3])))


func _populate_fulltime_modal() -> void:
	for ch in fulltime_modal.get_children():
		ch.queue_free()

	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fulltime_modal.add_child(cc)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(580, 0)
	panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(UiTheme.COL_PANEL, UiTheme.COL_GOLD, 16, 24, 18, 2, true))
	cc.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	var title := Label.new()
	if mode == "skill_drill":
		title.text = "FINAL DE LA PRUEBA"
	elif mode == "penalties":
		title.text = "¡GANASTE LA TANDA DE PENALES!" if home_score > away_score else "DERROTA EN PENALES"
	elif mode == "comeback":
		title.text = "¡REMONTADA HISTÓRICA COMPLETADA!" if home_score > away_score else "FINAL — NO SE LOGRÓ LA REMONTADA"
	else:
		title.text = "FINAL DEL PARTIDO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(title, 25, UiTheme.COL_GOLD)
	vb.add_child(title)

	if mode == "skill_drill":
		var sc := Label.new()
		sc.text = "Puntaje Final: %d pts" % drill_score
		sc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_mono(sc, 32, UiTheme.COL_ACCENT)
		vb.add_child(sc)
	else:
		if _trophy_stage != null and is_instance_valid(_trophy_stage):
			var tr_lbl := Label.new()
			tr_lbl.text = "🏆 ¡CEREMONIA DE CAMPEÓN! EL TROFEO SE LEVANTA EN EL ESTADIO 🏆"
			tr_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tr_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			UiTheme.style_heading(tr_lbl, 14, UiTheme.COL_GOLD)
			vb.add_child(tr_lbl)
		_add_match_stats_block(vb)
		_add_highlights_block(vb)
		# Compute real 1.0..10.0 player ratings & MVP!
		var h_won := home_score > away_score
		var a_won := away_score > home_score
		var h_cs := away_score == 0
		var a_cs := home_score == 0
		var rated_home: Array[Dictionary] = []
		var mvp_name := "Arquero Destacado"
		var mvp_rating := 6.5
		var mvp_club := str(home_club.get("short", "LOC"))
		for p in players:
			var r := p.get_match_rating(h_won if p.team_id == 0 else a_won, h_cs if p.team_id == 0 else a_cs)
			if r > mvp_rating:
				mvp_rating = r
				mvp_name = p.player_name
				mvp_club = str(home_club.get("short", "LOC")) if p.team_id == 0 else str(away_club.get("short", "VIS"))
			if p.team_id == 0:
				rated_home.append({
					"name": p.player_name,
					"role": p.tactical_role,
					"rating": r,
					"goals": p.match_goals,
					"assists": p.match_assists,
					"yellow_cards": p.yellow_cards,
					"red_card": p.is_sent_off,
				})
		rated_home.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["rating"]) > float(b["rating"]))

		var mvp_lbl := Label.new()
		mvp_lbl.text = "⭐ MVP DEL PARTIDO: %s (%s)  —  %.1f / 10" % [mvp_name, mvp_club, mvp_rating]
		mvp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(mvp_lbl, 15, UiTheme.COL_GOLD)
		vb.add_child(mvp_lbl)

		if not rated_home.is_empty():
			var rat_row := HBoxContainer.new()
			rat_row.alignment = BoxContainer.ALIGNMENT_CENTER
			rat_row.add_theme_constant_override("separation", 6)
			vb.add_child(rat_row)
			for ri in range(mini(4, rated_home.size())):
				var rd: Dictionary = rated_home[ri]
				var pill := PanelContainer.new()
				var rv := float(rd["rating"])
				var rc := UiTheme.COL_GOLD if rv >= 8.2 else (UiTheme.COL_ACCENT if rv >= 7.0 else UiTheme.COL_INFO)
				pill.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.11, 0.19, 0.94), rc, 8, 8, 4, 1))
				var pl := Label.new()
				var ga := ""
				if int(rd["goals"]) > 0:
					ga += " ⚽%d" % int(rd["goals"])
				if int(rd["assists"]) > 0:
					ga += " 🅰%d" % int(rd["assists"])
				pl.text = "%s %.1f%s" % [str(rd["name"]).split(" ")[-1], rv, ga]
				UiTheme.style_mono(pl, 11, rc)
				pill.add_child(pl)
				rat_row.add_child(pill)

		var earned_coins := 10 if home_score > away_score else (5 if home_score == away_score else 3)
		var res_word := "VICTORIA" if home_score > away_score else ("EMPATE" if home_score == away_score else "DERROTA")
		var new_total := int(ShopDataScript.load_state().get("coins", 0))
		if not _coins_awarded:
			_coins_awarded = true
			if mode == "career" and not rated_home.is_empty():
				ShopDataScript.record_career_match_extras(
					CareerManager.active_slot,
					str(home_club.get("short", "LOC")),
					rated_home,
					{"name": mvp_name, "rating": mvp_rating, "club": mvp_club}
				)
			if home_score > away_score and away_score == 0:
				_bonus_coins += 2
				_bonus_reasons.append("+2 Portería en cero")
				ShopDataScript.unlock_achievement("clean_sheet")
			if home_score >= 3:
				_bonus_coins += 2
				_bonus_reasons.append("+2 Hat-trick")
				ShopDataScript.unlock_achievement("hat_trick")
			if home_score > away_score and _was_trailing:
				_bonus_coins += 2
				_bonus_reasons.append("+2 Remontada")
			if _is_derby_match:
				_bonus_coins += 3
				_bonus_reasons.append("+3 Clásico")
			var _daily_notes := ShopDataScript.record_daily_progress(1 if home_score > away_score else 0, home_score, (home_score > away_score and away_score == 0), _is_derby_match)
			for dn in _daily_notes:
				_bonus_reasons.append(dn)
			new_total = ShopDataScript.add_coins(earned_coins + _bonus_coins)
			ShopDataScript.unlock_achievement("first_match")
		var coin_box := PanelContainer.new()
		coin_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		coin_box.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.14, 0.11, 0.03, 0.96), UiTheme.COL_GOLD, 10, 16, 6, 2))
		vb.add_child(coin_box)
		var bonus_txt := ("  (" + ", ".join(_bonus_reasons) + ")") if not _bonus_reasons.is_empty() else ""
		var coin_lbl := Label.new()
		coin_lbl.text = "🪙 +%d MONEDAS (%s)%s  •  Saldo: %d" % [earned_coins + _bonus_coins, res_word, bonus_txt, new_total]
		coin_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(coin_lbl, 13, UiTheme.COL_GOLD)
		coin_box.add_child(coin_lbl)

	var btn_cont := Button.new()
	btn_cont.text = "Volver a Carrera DT" if mode == "career" else ("Volver a Modos Extra" if mode in ["penalties", "comeback", "tournament"] else "Continuar")
	btn_cont.custom_minimum_size = Vector2(240, 46)
	btn_cont.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiTheme.style_primary_button(btn_cont, UiTheme.COL_ACCENT)
	btn_cont.pressed.connect(_exit_to_previous_screen)
	vb.add_child(btn_cont)


func _toggle_pause() -> void:
	if state in ["full_time", "pre_match", "halftime"]:
		return
	var next_p := not get_tree().paused
	if next_p:
		_reset_live_inputs()
	get_tree().paused = next_p
	if next_p:
		_populate_pause_modal()
	pause_modal.visible = next_p
	AudioManager.play_sfx("click")


func _exit_to_previous_screen() -> void:
	get_tree().paused = false
	AudioManager.play_sfx("click")
	AudioManager.set_menu_music()
	if mode == "career":
		get_tree().change_scene_to_file("res://scenes/career_hub.tscn")
	elif mode == "skill_drill":
		get_tree().change_scene_to_file("res://scenes/skill_drills.tscn")
	elif mode in ["penalties", "comeback", "tournament"] and ResourceLoader.exists("res://scenes/extra_modes.tscn"):
		get_tree().change_scene_to_file("res://scenes/extra_modes.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
