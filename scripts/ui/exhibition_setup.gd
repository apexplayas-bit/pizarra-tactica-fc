extends Control
## Redesigned EA SPORTS FC-style Exhibition Team Selector (OTA v1.0.9).
## Rock-solid Android-tested 3-column layout:
## - Left/Right showcase cards: real crest/flag, club name, stars, circular ATT/MID/DEF rings, kit & league.
## - Center: league selector bar (with National Teams!), dual VS club carousel, stadium, ball, weather, time, IA & Play.

var home_league_idx := 5 # Ecuador
var home_club_idx := 0
var away_league_idx := 6 # España
var away_club_idx := 0
var use_custom_home := false
var active_side := 0 # 0 = editing LOCAL league, 1 = editing VISITANTE league

var weather_idx := 0
var ball_idx := 0
var difficulty_key := "aficionado"
var duration_sec := 120.0
var control_mode_idx := 0

const BALL_STYLES := [
	{"id": "clasico", "label": "Clásico"},
	{"id": "dorado",  "label": "Pro Oro"},
	{"id": "neon",    "label": "Neón"},
	{"id": "naranja", "label": "Naranja"},
]

const COL_CYAN := Color(0.22, 0.88, 0.96)
const COL_CORAL := Color(0.94, 0.34, 0.36)
const COL_GOLD := Color(0.96, 0.80, 0.34)


const NTDataScript := preload("res://scripts/data/national_teams_data.gd")
const ExtraLeaguesScript := preload("res://scripts/data/extra_leagues_data.gd")


func _ready() -> void:
	NTDataScript.ensure_registered(GameData)
	ExtraLeaguesScript.ensure_registered(GameData)
	theme = UiTheme.theme_main
	difficulty_key = str(GameData.user_settings.get("difficulty", "aficionado"))
	duration_sec = float(GameData.user_settings.get("duration_sec", 120.0))
	_rebuild_ui()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _get_side_league(is_home: bool) -> Dictionary:
	if is_home and use_custom_home:
		return GameData.leagues[5]
	var cnt: int = maxi(1, GameData.leagues.size())
	var idx: int = posmod(home_league_idx if is_home else away_league_idx, cnt)
	return GameData.leagues[idx]


func _get_side_club(is_home: bool) -> Dictionary:
	if is_home and use_custom_home:
		return GameData.get_club("CUSTOM_00")
	var lg: Dictionary = _get_side_league(is_home)
	var clubs: Array[Dictionary] = GameData.get_league_clubs(str(lg.get("id", "ES")))
	if clubs.is_empty():
		return GameData.get_club("ES_01")
	var c_idx: int = posmod(home_club_idx if is_home else away_club_idx, clubs.size())
	if is_home:
		home_club_idx = c_idx
	else:
		away_club_idx = c_idx
	return clubs[c_idx]


func _compute_ratings(club: Dictionary) -> Vector3i:
	var ovr: int = int(club.get("ovr", 76))
	var h: int = abs(str(club.get("id", "X")).hash())
	var att: int = clampi(ovr + ((h % 5) - 1), 58, 96)
	var mid: int = clampi(ovr + (((h >> 3) % 3) - 1), 58, 96)
	var df: int = clampi(ovr - 1 + (((h >> 5) % 4) - 1), 56, 95)
	return Vector3i(att, mid, df)


func _stars_for_ovr(ovr: int) -> String:
	var n: int = clampi(int(round((float(ovr) - 52.0) / 8.0)), 1, 5)
	return "★".repeat(n) + "☆".repeat(5 - n)


func _short_league_code(lg: Dictionary) -> String:
	var lid: String = str(lg.get("id", "LG"))
	if lid == "NT":
		return "🌍 NT"
	return lid


func _rebuild_ui() -> void:
	for ch in get_children():
		ch.queue_free()

	var home_c: Dictionary = _get_side_club(true)
	var away_c: Dictionary = _get_side_club(false)
	var home_lg: Dictionary = _get_side_league(true)
	var away_lg: Dictionary = _get_side_league(false)
	var cur_lg: Dictionary = home_lg if active_side == 0 else away_lg
	var cur_lg_idx: int = home_league_idx if active_side == 0 else away_league_idx
	var lg_count: int = maxi(1, GameData.leagues.size())

	# Full-bleed night stadium backdrop
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/ui/menu_stadium_night.jpg"):
		bg.texture = load("res://assets/ui/menu_stadium_night.jpg") as Texture2D
	add_child(bg)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.045, 0.09, 0.72)
	add_child(dim)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 8)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 8)
	margin.add_child(root_v)

	# --- TOP BAR ---
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	root_v.add_child(top)

	var btn_back := Button.new()
	btn_back.text = "← Menú"
	btn_back.focus_mode = Control.FOCUS_NONE
	btn_back.custom_minimum_size = Vector2(88, 34)
	btn_back.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)
	top.add_child(btn_back)

	var brand_v := VBoxContainer.new()
	brand_v.add_theme_constant_override("separation", 0)
	top.add_child(brand_v)
	var b_t := Label.new()
	b_t.text = "PIZARRA TÁCTICA FC"
	UiTheme.style_heading(b_t, 13, COL_CYAN)
	brand_v.add_child(b_t)
	var b_s := Label.new()
	b_s.text = "PARTIDO AMISTOSO"
	UiTheme.style_heading(b_s, 9, UiTheme.COL_TEXT_MUTED)
	brand_v.add_child(b_s)

	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.alignment = BoxContainer.ALIGNMENT_CENTER
	title_v.add_theme_constant_override("separation", 0)
	top.add_child(title_v)
	var title := Label.new()
	title.text = "SELECCIÓN DE EQUIPOS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(title, 20, Color.WHITE)
	UiTheme.add_text_outline(title, 2)
	title_v.add_child(title)

	var b_loc := Button.new()
	b_loc.text = "🎮 LOCAL"
	b_loc.focus_mode = Control.FOCUS_NONE
	b_loc.custom_minimum_size = Vector2(88, 32)
	if active_side == 0:
		UiTheme.style_primary_button(b_loc, COL_CYAN)
		b_loc.add_theme_color_override("font_color", Color(0.03, 0.06, 0.12))
	b_loc.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		active_side = 0
		_rebuild_ui()
	)
	top.add_child(b_loc)

	var b_vis := Button.new()
	b_vis.text = "VISITANTE 🎮"
	b_vis.focus_mode = Control.FOCUS_NONE
	b_vis.custom_minimum_size = Vector2(102, 32)
	if active_side == 1:
		UiTheme.style_primary_button(b_vis, COL_CORAL)
		b_vis.add_theme_color_override("font_color", Color.WHITE)
	b_vis.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		active_side = 1
		_rebuild_ui()
	)
	top.add_child(b_vis)

	var btn_rand := Button.new()
	btn_rand.text = "🎲"
	btn_rand.focus_mode = Control.FOCUS_NONE
	btn_rand.custom_minimum_size = Vector2(38, 32)
	btn_rand.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		use_custom_home = false
		home_league_idx = randi_range(0, lg_count - 1)
		away_league_idx = randi_range(0, lg_count - 1)
		home_club_idx = randi_range(0, 15)
		away_club_idx = randi_range(0, 15)
		_rebuild_ui()
	)
	top.add_child(btn_rand)

	# --- MAIN 3-COLUMN SHOWCASE ---
	var mid_h := HBoxContainer.new()
	mid_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_h.add_theme_constant_override("separation", 10)
	root_v.add_child(mid_h)

	# LEFT SHOWCASE CARD (HOME)
	mid_h.add_child(_build_team_showcase(true, home_c, home_lg, COL_CYAN))

	# CENTER: League Bar + Dual VS Club Carousel
	var center_v := VBoxContainer.new()
	center_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_v.size_flags_stretch_ratio = 1.24
	center_v.add_theme_constant_override("separation", 8)
	mid_h.add_child(center_v)

	# Selected League Logo + Name Pill
	var sel_lg_dict: Dictionary = GameData.leagues[posmod(cur_lg_idx, lg_count)]
	var lg_info_row := HBoxContainer.new()
	lg_info_row.alignment = BoxContainer.ALIGNMENT_CENTER
	lg_info_row.add_theme_constant_override("separation", 8)
	center_v.add_child(lg_info_row)
	lg_info_row.add_child(ExtraLeaguesScript.make_league_logo(str(sel_lg_dict.get("id", "")), 42))
	var lg_name_lbl := Label.new()
	lg_name_lbl.text = "%s — %s (%d/%d)" % [str(sel_lg_dict.get("country", "")), str(sel_lg_dict.get("name", "")), posmod(cur_lg_idx, lg_count) + 1, lg_count]
	UiTheme.style_heading(lg_name_lbl, 13, Color.WHITE)
	lg_info_row.add_child(lg_name_lbl)

	# Simple, rock-solid League Selector Bar (zero nested anchors inside Button!)
	var lg_bar_p := PanelContainer.new()
	lg_bar_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.09, 0.15, 0.92), COL_CYAN if active_side == 0 else COL_CORAL, 10, 6, 4, 1))
	center_v.add_child(lg_bar_p)

	var lg_h := HBoxContainer.new()
	lg_h.alignment = BoxContainer.ALIGNMENT_CENTER
	lg_h.add_theme_constant_override("separation", 4)
	lg_bar_p.add_child(lg_h)

	var b_lp := Button.new()
	b_lp.text = "◀"
	b_lp.focus_mode = Control.FOCUS_NONE
	b_lp.custom_minimum_size = Vector2(30, 34)
	b_lp.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		if active_side == 0:
			use_custom_home = false
			home_league_idx = posmod(home_league_idx - 1, lg_count)
			home_club_idx = 0
		else:
			away_league_idx = posmod(away_league_idx - 1, lg_count)
			away_club_idx = 0
		_rebuild_ui()
	)
	lg_h.add_child(b_lp)

	var offsets: Array[int] = [-2, -1, 0, 1, 2]
	for off in offsets:
		var li: int = posmod(cur_lg_idx + off, lg_count)
		var l_d: Dictionary = GameData.leagues[li]
		var is_sel: bool = (off == 0)
		var lb := Button.new()
		lb.text = _short_league_code(l_d)
		lb.focus_mode = Control.FOCUS_NONE
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lb.custom_minimum_size = Vector2(46, 34)
		lb.add_theme_font_size_override("font_size", 11 if is_sel else 10)
		var border: Color = (COL_CYAN if active_side == 0 else COL_CORAL) if is_sel else Color(0.24, 0.34, 0.44, 0.5)
		lb.add_theme_stylebox_override("normal", UiTheme.make_panel_style(Color(0.11, 0.19, 0.28, 0.96) if is_sel else Color(0.07, 0.11, 0.18, 0.72), border, 8, 4, 2, 2 if is_sel else 1, is_sel))
		lb.add_theme_color_override("font_color", Color.WHITE if is_sel else Color(0.76, 0.84, 0.92))
		var li_c: int = li
		lb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			if active_side == 0:
				use_custom_home = false
				home_league_idx = li_c
				home_club_idx = 0
			else:
				away_league_idx = li_c
				away_club_idx = 0
			_rebuild_ui()
		)
		lg_h.add_child(lb)

	var b_ln := Button.new()
	b_ln.text = "▶"
	b_ln.focus_mode = Control.FOCUS_NONE
	b_ln.custom_minimum_size = Vector2(30, 34)
	b_ln.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		if active_side == 0:
			use_custom_home = false
			home_league_idx = posmod(home_league_idx + 1, lg_count)
			home_club_idx = 0
		else:
			away_league_idx = posmod(away_league_idx + 1, lg_count)
			away_club_idx = 0
		_rebuild_ui()
	)
	lg_h.add_child(b_ln)

	# Dual Vertical Club Carousel with glowing VS
	var car_p := PanelContainer.new()
	car_p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	car_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.075, 0.13, 0.88), Color(0.24, 0.36, 0.48, 0.6), 12, 8, 6, 1))
	center_v.add_child(car_p)

	var car_h := HBoxContainer.new()
	car_h.alignment = BoxContainer.ALIGNMENT_CENTER
	car_h.add_theme_constant_override("separation", 8)
	car_p.add_child(car_h)

	car_h.add_child(_build_club_column(true, home_lg, COL_CYAN))

	var vs_v := VBoxContainer.new()
	vs_v.alignment = BoxContainer.ALIGNMENT_CENTER
	car_h.add_child(vs_v)
	var vs_lbl := Label.new()
	vs_lbl.text = "VS"
	vs_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(vs_lbl, 26, COL_GOLD)
	UiTheme.add_text_outline(vs_lbl, 3)
	vs_v.add_child(vs_lbl)

	car_h.add_child(_build_club_column(false, away_lg, COL_GOLD))

	# RIGHT SHOWCASE CARD (AWAY)
	mid_h.add_child(_build_team_showcase(false, away_c, away_lg, COL_CORAL))

	# --- BOTTOM FULL-WIDTH MATCH SETTINGS & PLAY BAR ---
	var opts_p := PanelContainer.new()
	opts_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.09, 0.15, 0.94), Color(0.28, 0.40, 0.54, 0.72), 12, 12, 8, 1))
	root_v.add_child(opts_p)

	var opts_h := HBoxContainer.new()
	opts_h.alignment = BoxContainer.ALIGNMENT_CENTER
	opts_h.add_theme_constant_override("separation", 8)
	opts_p.add_child(opts_h)

	var st_lbl := Label.new()
	st_lbl.text = "🏟 %s" % str(home_c.get("stadium", "Estadio")).left(22)
	UiTheme.style_heading(st_lbl, 11, Color(0.86, 0.92, 0.98))
	opts_h.add_child(st_lbl)

	var cur_w: Dictionary = GameData.WEATHER_OPTIONS[posmod(weather_idx, GameData.WEATHER_OPTIONS.size())]
	var b_w := Button.new()
	b_w.text = "☀ %s" % str(cur_w.get("name", "Soleado"))
	b_w.focus_mode = Control.FOCUS_NONE
	b_w.custom_minimum_size = Vector2(96, 34)
	b_w.add_theme_font_size_override("font_size", 11)
	b_w.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		weather_idx = posmod(weather_idx + 1, GameData.WEATHER_OPTIONS.size())
		_rebuild_ui()
	)
	opts_h.add_child(b_w)

	var cur_b: Dictionary = BALL_STYLES[posmod(ball_idx, BALL_STYLES.size())]
	var b_ball := Button.new()
	b_ball.text = "⚽ %s" % str(cur_b["label"])
	b_ball.focus_mode = Control.FOCUS_NONE
	b_ball.custom_minimum_size = Vector2(92, 34)
	b_ball.add_theme_font_size_override("font_size", 11)
	b_ball.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		ball_idx = posmod(ball_idx + 1, BALL_STYLES.size())
		_rebuild_ui()
	)
	opts_h.add_child(b_ball)

	var b_dur := Button.new()
	b_dur.text = "⏱ %d min" % int(round(duration_sec / 60.0))
	b_dur.focus_mode = Control.FOCUS_NONE
	b_dur.custom_minimum_size = Vector2(76, 34)
	b_dur.add_theme_font_size_override("font_size", 11)
	b_dur.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		var idx: int = 0
		for i in range(GameData.MATCH_DURATIONS.size()):
			if is_equal_approx(float(GameData.MATCH_DURATIONS[i]["sec"]), duration_sec):
				idx = i
				break
		duration_sec = float(GameData.MATCH_DURATIONS[posmod(idx + 1, GameData.MATCH_DURATIONS.size())]["sec"])
		_rebuild_ui()
	)
	opts_h.add_child(b_dur)

	var d_keys: Array[String] = ["principiante", "aficionado", "profesional", "leyenda"]
	var b_dif := Button.new()
	b_dif.text = "IA: %s" % str(GameData.DIFFICULTIES.get(difficulty_key, {}).get("label", "Aficionado"))
	b_dif.focus_mode = Control.FOCUS_NONE
	b_dif.custom_minimum_size = Vector2(104, 34)
	b_dif.add_theme_font_size_override("font_size", 11)
	b_dif.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		var ni: int = posmod(d_keys.find(difficulty_key) + 1, d_keys.size())
		difficulty_key = d_keys[ni]
		GameData.user_settings["difficulty"] = difficulty_key
		_rebuild_ui()
	)
	opts_h.add_child(b_dif)

	var cm_lbl_txt: String = str(GameData.CONTROL_MODES[posmod(control_mode_idx, GameData.CONTROL_MODES.size())]["label"])
	var b_cm := Button.new()
	b_cm.text = cm_lbl_txt
	b_cm.focus_mode = Control.FOCUS_NONE
	b_cm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_cm.custom_minimum_size = Vector2(96, 34)
	b_cm.add_theme_font_size_override("font_size", 10)
	b_cm.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		control_mode_idx = posmod(control_mode_idx + 1, GameData.CONTROL_MODES.size())
		_rebuild_ui()
	)
	opts_h.add_child(b_cm)

	var b_cust := Button.new()
	b_cust.text = "Ligas" if use_custom_home else "★ Mi Club"
	b_cust.focus_mode = Control.FOCUS_NONE
	b_cust.custom_minimum_size = Vector2(78, 34)
	b_cust.add_theme_font_size_override("font_size", 10)
	if use_custom_home:
		UiTheme.style_primary_button(b_cust, UiTheme.COL_PURPLE, Color.WHITE)
	b_cust.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		use_custom_home = not use_custom_home
		_rebuild_ui()
	)
	opts_h.add_child(b_cust)

	var btn_play := Button.new()
	btn_play.text = "▶  ¡JUGAR!"
	btn_play.focus_mode = Control.FOCUS_NONE
	btn_play.custom_minimum_size = Vector2(126, 38)
	UiTheme.style_primary_button(btn_play, COL_CYAN.lerp(COL_GOLD, 0.35))
	btn_play.add_theme_color_override("font_color", Color(0.03, 0.06, 0.12))
	btn_play.pressed.connect(_start_match)
	opts_h.add_child(btn_play)


func _build_team_showcase(is_home: bool, club: Dictionary, lg: Dictionary, accent: Color) -> Control:
	var outer := VBoxContainer.new()
	outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer.size_flags_stretch_ratio = 0.78
	outer.add_theme_constant_override("separation", 6)

	var card := PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.085, 0.14, 0.90), accent, 12, 10, 8, 2, true))
	outer.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 6)
	card.add_child(vb)

	var pill := PanelContainer.new()
	pill.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if is_home else Control.SIZE_SHRINK_END
	pill.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(accent.r, accent.g, accent.b, 0.28), accent, 6, 10, 2, 1))
	vb.add_child(pill)
	var pl := Label.new()
	pl.text = "LOCAL • JUGADOR 1" if is_home else "VISITANTE • IA"
	UiTheme.style_heading(pl, 9, Color.WHITE)
	pill.add_child(pl)

	var crest_c := CenterContainer.new()
	vb.add_child(crest_c)
	var is_nt_show := str(club.get("id", "")).begins_with("NT_")
	crest_c.add_child(NTDataScript.get_flag_badge(club, 108) if is_nt_show else UiTheme.create_club_badge(club, 98))

	var nm := Label.new()
	nm.text = str(club.get("name", "Club")).to_upper()
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.style_heading(nm, 13, Color.WHITE)
	vb.add_child(nm)

	var ovr: int = int(club.get("ovr", 76))
	var stars := Label.new()
	stars.text = _stars_for_ovr(ovr)
	stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stars.add_theme_font_size_override("font_size", 13)
	stars.add_theme_color_override("font_color", COL_GOLD)
	vb.add_child(stars)

	# Crisp circular ATT / MID / DEF badges (fixed 54x54, never stretched!)
	var ratings: Vector3i = _compute_ratings(club)
	var stat_row := HBoxContainer.new()
	stat_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stat_row.add_theme_constant_override("separation", 8)
	vb.add_child(stat_row)
	for pair in [["ATT", ratings.x], ["MID", ratings.y], ["DEF", ratings.z]]:
		var ring := PanelContainer.new()
		ring.custom_minimum_size = Vector2(54, 54)
		ring.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ring.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ring.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.12, 0.18, 0.96), COL_CYAN, 27, 2, 2, 2))
		stat_row.add_child(ring)
		var sv := VBoxContainer.new()
		sv.alignment = BoxContainer.ALIGNMENT_CENTER
		sv.add_theme_constant_override("separation", 0)
		ring.add_child(sv)
		var sk := Label.new()
		sk.text = str(pair[0])
		sk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(sk, 8, Color(0.76, 0.88, 0.96))
		sv.add_child(sk)
		var sval := Label.new()
		sval.text = str(pair[1])
		sval.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_mono(sval, 14, Color.WHITE)
		sv.add_child(sval)

	# Bottom micro row: Kit Swatch | League Label
	var bot := HBoxContainer.new()
	bot.add_theme_constant_override("separation", 6)
	outer.add_child(bot)

	var kit_p := PanelContainer.new()
	kit_p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kit_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.085, 0.14, 0.90), Color(0.26, 0.36, 0.48, 0.65), 8, 6, 5, 1))
	bot.add_child(kit_p)
	var kv := VBoxContainer.new()
	kv.alignment = BoxContainer.ALIGNMENT_CENTER
	kv.add_theme_constant_override("separation", 2)
	kit_p.add_child(kv)
	var sw_h := HBoxContainer.new()
	sw_h.alignment = BoxContainer.ALIGNMENT_CENTER
	sw_h.add_theme_constant_override("separation", 4)
	kv.add_child(sw_h)
	var c1 := ColorRect.new()
	c1.custom_minimum_size = Vector2(18, 18)
	c1.color = Color.from_string(str(club.get("primary", "#0ea5e9")), Color.WHITE)
	sw_h.add_child(c1)
	var c2 := ColorRect.new()
	c2.custom_minimum_size = Vector2(18, 18)
	c2.color = Color.from_string(str(club.get("secondary", "#94a3b8")), Color.GRAY)
	sw_h.add_child(c2)
	var kl := Label.new()
	kl.text = "UNIFORME"
	kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(kl, 8, UiTheme.COL_TEXT_MUTED)
	kv.add_child(kl)

	var lg_p := PanelContainer.new()
	lg_p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lg_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.085, 0.14, 0.90), Color(0.26, 0.36, 0.48, 0.65), 8, 6, 5, 1))
	bot.add_child(lg_p)
	var lv := VBoxContainer.new()
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	lv.add_theme_constant_override("separation", 1)
	lg_p.add_child(lv)
	var l_lbl := Label.new()
	l_lbl.text = str(lg.get("country", "")).to_upper()
	l_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(l_lbl, 10, Color.WHITE)
	lv.add_child(l_lbl)
	var l_sub := Label.new()
	l_sub.text = str(lg.get("name", "")).left(14)
	l_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l_sub.add_theme_font_size_override("font_size", 8)
	l_sub.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	lv.add_child(l_sub)

	return outer


func _build_club_column(is_home: bool, lg: Dictionary, glow_col: Color) -> Control:
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 4)

	var clubs: Array[Dictionary] = GameData.get_league_clubs(str(lg.get("id", "ES")))
	var cur_idx: int = posmod(home_club_idx if is_home else away_club_idx, maxi(1, clubs.size()))

	var b_up := Button.new()
	b_up.text = "▲"
	b_up.focus_mode = Control.FOCUS_NONE
	b_up.custom_minimum_size = Vector2(0, 22)
	b_up.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		active_side = 0 if is_home else 1
		if is_home:
			use_custom_home = false
			home_club_idx -= 1
		else:
			away_club_idx -= 1
		_rebuild_ui()
	)
	vb.add_child(b_up)

	var col_offsets: Array[int] = [-1, 0, 1]
	for off in col_offsets:
		if clubs.is_empty():
			continue
		var ci: int = posmod(cur_idx + off, clubs.size())
		var c: Dictionary = clubs[ci]
		var is_sel: bool = (off == 0)
		var slot := Button.new()
		slot.text = ""
		slot.focus_mode = Control.FOCUS_NONE
		slot.custom_minimum_size = Vector2(0, 76 if is_sel else 48)
		var bg_c := Color(0.08, 0.13, 0.21, 0.94) if is_sel else Color(0.06, 0.10, 0.16, 0.72)
		var brd: Color = glow_col if is_sel else Color(0.24, 0.34, 0.44, 0.45)
		slot.add_theme_stylebox_override("normal", UiTheme.make_panel_style(bg_c, brd, 10, 6, 4, 2 if is_sel else 1, is_sel))
		slot.add_theme_stylebox_override("hover", UiTheme.make_panel_style(bg_c.lightened(0.08), glow_col, 10, 6, 4, 2, true))

		var sh := HBoxContainer.new()
		sh.alignment = BoxContainer.ALIGNMENT_CENTER
		sh.add_theme_constant_override("separation", 6)
		sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		slot.add_child(sh)

		var is_nt_row := str(c.get("id", "")).begins_with("NT_")
		var badge_sz := (58 if is_sel else 42) if is_nt_row else (54 if is_sel else 38)
		var badge := NTDataScript.get_flag_badge(c, badge_sz) if is_nt_row else UiTheme.create_club_badge(c, badge_sz)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sh.add_child(badge)

		var nl := Label.new()
		nl.text = str(c.get("name", "")).to_upper().left(12) if is_sel else str(c.get("short", ""))
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UiTheme.style_heading(nl, 11 if is_sel else 10, Color.WHITE if is_sel else Color(0.76, 0.84, 0.92))
		sh.add_child(nl)

		var ci_c: int = ci
		slot.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			active_side = 0 if is_home else 1
			if is_home:
				use_custom_home = false
				home_club_idx = ci_c
			else:
				away_club_idx = ci_c
			_rebuild_ui()
		)
		vb.add_child(slot)

	var b_dn := Button.new()
	b_dn.text = "▼"
	b_dn.focus_mode = Control.FOCUS_NONE
	b_dn.custom_minimum_size = Vector2(0, 22)
	b_dn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		active_side = 0 if is_home else 1
		if is_home:
			use_custom_home = false
			home_club_idx += 1
		else:
			away_club_idx += 1
		_rebuild_ui()
	)
	vb.add_child(b_dn)

	return vb


func _start_match() -> void:
	AudioManager.play_sfx("confirm")
	var h_id := "CUSTOM_00"
	if not use_custom_home:
		var h_lg: Dictionary = _get_side_league(true)
		var h_clubs: Array[Dictionary] = GameData.get_league_clubs(str(h_lg.get("id", "ES")))
		h_id = str(h_clubs[posmod(home_club_idx, h_clubs.size())]["id"])
	var a_lg: Dictionary = _get_side_league(false)
	var a_clubs: Array[Dictionary] = GameData.get_league_clubs(str(a_lg.get("id", "ES")))
	var a_id := str(a_clubs[posmod(away_club_idx, a_clubs.size())]["id"])

	GameData.match_config = {
		"mode": "exhibition",
		"home_id": h_id,
		"away_id": a_id,
		"weather": str(GameData.WEATHER_OPTIONS[posmod(weather_idx, GameData.WEATHER_OPTIONS.size())]["id"]),
		"ball_style": str(BALL_STYLES[posmod(ball_idx, BALL_STYLES.size())]["id"]),
		"duration_sec": duration_sec,
		"difficulty": difficulty_key,
		"control_mode": str(GameData.CONTROL_MODES[posmod(control_mode_idx, GameData.CONTROL_MODES.size())]["id"]),
		"competition": "Amistoso 3D",
		"drill_type": "target_shot",
		"start_home_score": 0,
		"start_away_score": 0,
		"start_minute": 0,
		"comeback_title": "",
	}
	get_tree().change_scene_to_file("res://scenes/match_3d.tscn")
