extends Control
## Sleek Broadcast Exhibition Match Setup: 10 leagues / 209 clubs + Custom Club,
## 6 weather/time-of-day options, 4 difficulty tiers, match duration, and control mode.

var home_league_idx := 5 # Ecuador featured by default so player sees upgraded crests right away!
var home_club_idx := 0
var away_league_idx := 6 # España
var away_club_idx := 0
var use_custom_home := false

var weather_idx := 0
var difficulty_key := "aficionado"
var duration_sec := 120.0
var control_mode_idx := 0

var home_card_box: VBoxContainer
var away_card_box: VBoxContainer
var weather_buttons: Array[Button] = []
var diff_buttons: Array[Button] = []
var dur_buttons: Array[Button] = []
var ctrl_buttons: Array[Button] = []


func _ready() -> void:
	theme = UiTheme.theme_main
	difficulty_key = str(GameData.user_settings.get("difficulty", "aficionado"))
	duration_sec = float(GameData.user_settings.get("duration_sec", 120.0))
	_build_ui()
	_refresh_team_card(true)
	_refresh_team_card(false)
	_refresh_option_styles()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = UiTheme.COL_BG_DARK
	add_child(bg)

	var top_bar_accent := ColorRect.new()
	top_bar_accent.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_bar_accent.custom_minimum_size = Vector2(0, 4)
	top_bar_accent.color = UiTheme.COL_GOLD
	add_child(top_bar_accent)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	margin.add_child(root_v)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_v.add_child(hdr)
	var btn_back := Button.new()
	btn_back.text = "← Menú"
	btn_back.custom_minimum_size = Vector2(106, 40)
	btn_back.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)
	hdr.add_child(btn_back)

	var title := Label.new()
	title.text = "PARTIDO DE EXHIBICIÓN 3D"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(title, 26, UiTheme.COL_GOLD)
	hdr.add_child(title)

	var btn_rand := Button.new()
	btn_rand.text = "🎲 Aleatorio"
	btn_rand.custom_minimum_size = Vector2(118, 40)
	btn_rand.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		use_custom_home = false
		home_league_idx = randi_range(0, GameData.leagues.size() - 1)
		away_league_idx = randi_range(0, GameData.leagues.size() - 1)
		home_club_idx = randi_range(0, 15)
		away_club_idx = randi_range(0, 15)
		_refresh_team_card(true)
		_refresh_team_card(false)
	)
	hdr.add_child(btn_rand)

	# Split Team Pickers (Local vs Visitante)
	var teams_row := HBoxContainer.new()
	teams_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	teams_row.add_theme_constant_override("separation", 16)
	root_v.add_child(teams_row)

	var home_panel := PanelContainer.new()
	home_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_panel.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_ACCENT, UiTheme.COL_PANEL, 14, 18, 14))
	teams_row.add_child(home_panel)
	home_card_box = VBoxContainer.new()
	home_card_box.add_theme_constant_override("separation", 8)
	home_panel.add_child(home_card_box)

	var vs_box := VBoxContainer.new()
	vs_box.alignment = BoxContainer.ALIGNMENT_CENTER
	teams_row.add_child(vs_box)
	var vs_pill := PanelContainer.new()
	UiTheme.style_pill(vs_pill, UiTheme.COL_GOLD)
	vs_box.add_child(vs_pill)
	var vs_lbl := Label.new()
	vs_lbl.text = "VS"
	UiTheme.style_heading(vs_lbl, 26, UiTheme.COL_GOLD)
	vs_pill.add_child(vs_lbl)

	var away_panel := PanelContainer.new()
	away_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	away_panel.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_INFO, UiTheme.COL_PANEL, 14, 18, 14))
	teams_row.add_child(away_panel)
	away_card_box = VBoxContainer.new()
	away_card_box.add_theme_constant_override("separation", 8)
	away_panel.add_child(away_card_box)

	# Bottom Match Settings Panel (2 clean rows: Weather/Difficulty + Duration/Control/Play)
	var cfg_panel := PanelContainer.new()
	cfg_panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(UiTheme.COL_PANEL_GLASS, UiTheme.COL_BORDER, 14, 16, 12, 1, true))
	root_v.add_child(cfg_panel)

	var cfg_v := VBoxContainer.new()
	cfg_v.add_theme_constant_override("separation", 10)
	cfg_panel.add_child(cfg_v)

	# Row 1: Weather & Time of Day
	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 8)
	cfg_v.add_child(row1)

	var w_lbl := Label.new()
	w_lbl.text = "Clima:"
	w_lbl.custom_minimum_size = Vector2(68, 0)
	UiTheme.style_heading(w_lbl, 14, UiTheme.COL_TEXT_MUTED)
	row1.add_child(w_lbl)

	for i in range(GameData.WEATHER_OPTIONS.size()):
		var wo: Dictionary = GameData.WEATHER_OPTIONS[i]
		var wb := Button.new()
		wb.text = str(wo["name"])
		wb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wb.custom_minimum_size = Vector2(0, 34)
		wb.add_theme_font_size_override("font_size", 13)
		var idx_copy := i
		wb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			weather_idx = idx_copy
			_refresh_option_styles()
		)
		row1.add_child(wb)
		weather_buttons.append(wb)

	# Row 2: Difficulty + Duration + Control Mode + Play button
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 8)
	cfg_v.add_child(row2)

	var dif_lbl := Label.new()
	dif_lbl.text = "IA:"
	UiTheme.style_heading(dif_lbl, 14, UiTheme.COL_TEXT_MUTED)
	row2.add_child(dif_lbl)

	var diff_keys := ["principiante", "aficionado", "profesional", "leyenda"]
	for dk in diff_keys:
		var db := Button.new()
		db.text = str(GameData.DIFFICULTIES[dk]["label"])
		db.custom_minimum_size = Vector2(96, 36)
		db.add_theme_font_size_override("font_size", 13)
		var dk_copy: String = str(dk)
		db.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			difficulty_key = dk_copy
			GameData.user_settings["difficulty"] = dk_copy
			_refresh_option_styles()
		)
		row2.add_child(db)
		diff_buttons.append(db)

	var dur_lbl := Label.new()
	dur_lbl.text = " Tiempo:"
	UiTheme.style_heading(dur_lbl, 14, UiTheme.COL_TEXT_MUTED)
	row2.add_child(dur_lbl)

	for d_opt in GameData.MATCH_DURATIONS:
		var tb := Button.new()
		tb.text = str(d_opt["label"])
		tb.custom_minimum_size = Vector2(68, 36)
		tb.add_theme_font_size_override("font_size", 13)
		var sec_val := float(d_opt["sec"])
		tb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			duration_sec = sec_val
			_refresh_option_styles()
		)
		row2.add_child(tb)
		dur_buttons.append(tb)

	# Row 3: Control Mode + Play CTA
	var row3 := HBoxContainer.new()
	row3.add_theme_constant_override("separation", 10)
	cfg_v.add_child(row3)

	var cm_lbl := Label.new()
	cm_lbl.text = "Modo:"
	cm_lbl.custom_minimum_size = Vector2(68, 0)
	UiTheme.style_heading(cm_lbl, 14, UiTheme.COL_TEXT_MUTED)
	row3.add_child(cm_lbl)

	for i in range(GameData.CONTROL_MODES.size()):
		var cm: Dictionary = GameData.CONTROL_MODES[i]
		var cb := Button.new()
		cb.text = str(cm["label"])
		cb.custom_minimum_size = Vector2(142, 38)
		cb.add_theme_font_size_override("font_size", 13)
		var idx_c := i
		cb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			control_mode_idx = idx_c
			_refresh_option_styles()
		)
		row3.add_child(cb)
		ctrl_buttons.append(cb)

	var sp_r := Control.new()
	sp_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row3.add_child(sp_r)

	var btn_play := Button.new()
	btn_play.text = "¡SALTAR A LA CANCHA 3D!"
	btn_play.custom_minimum_size = Vector2(250, 44)
	UiTheme.style_primary_button(btn_play, UiTheme.COL_ACCENT)
	btn_play.pressed.connect(_start_match)
	row3.add_child(btn_play)


func _refresh_team_card(is_home: bool) -> void:
	var box := home_card_box if is_home else away_card_box
	for ch in box.get_children():
		ch.queue_free()

	var club: Dictionary
	var lg: Dictionary
	if is_home and use_custom_home:
		club = GameData.get_club("CUSTOM_00")
		lg = GameData.leagues[5]
	else:
		var l_idx := home_league_idx if is_home else away_league_idx
		var c_idx := home_club_idx if is_home else away_club_idx
		lg = GameData.leagues[l_idx]
		var lg_clubs := GameData.get_league_clubs(str(lg["id"]))
		c_idx = posmod(c_idx, lg_clubs.size())
		if is_home:
			home_club_idx = c_idx
		else:
			away_club_idx = c_idx
		club = lg_clubs[c_idx]

	var top_role := HBoxContainer.new()
	box.add_child(top_role)
	var role_lbl := Label.new()
	role_lbl.text = "EQUIPO LOCAL (TÚ)" if is_home else "EQUIPO VISITANTE (IA)"
	role_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.style_heading(role_lbl, 15, UiTheme.COL_ACCENT if is_home else UiTheme.COL_INFO)
	top_role.add_child(role_lbl)

	if is_home:
		var b_cust := Button.new()
		b_cust.text = "Usar Ligas" if use_custom_home else "Mi Club Creado"
		b_cust.custom_minimum_size = Vector2(120, 28)
		b_cust.add_theme_font_size_override("font_size", 12)
		if use_custom_home:
			UiTheme.style_primary_button(b_cust, UiTheme.COL_PURPLE, Color.WHITE)
		b_cust.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			use_custom_home = not use_custom_home
			_refresh_team_card(true)
		)
		top_role.add_child(b_cust)

	# League Selector Row (hidden when using custom club)
	if not (is_home and use_custom_home):
		var lg_row := HBoxContainer.new()
		lg_row.add_theme_constant_override("separation", 8)
		box.add_child(lg_row)

		var b_lp := Button.new()
		b_lp.text = "◀"
		b_lp.custom_minimum_size = Vector2(40, 36)
		b_lp.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			if is_home:
				home_league_idx = posmod(home_league_idx - 1, GameData.leagues.size())
				home_club_idx = 0
			else:
				away_league_idx = posmod(away_league_idx - 1, GameData.leagues.size())
				away_club_idx = 0
			_refresh_team_card(is_home)
		)
		lg_row.add_child(b_lp)

		var fl := TextureRect.new()
		fl.custom_minimum_size = Vector2(38, 26)
		fl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists(str(lg["flag"])):
			fl.texture = load(str(lg["flag"]))
		lg_row.add_child(fl)

		var lg_info := Label.new()
		lg_info.text = "%s — %s" % [str(lg["country"]), str(lg["name"])]
		lg_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lg_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(lg_info, 14, Color.WHITE)
		lg_row.add_child(lg_info)

		var b_ln := Button.new()
		b_ln.text = "▶"
		b_ln.custom_minimum_size = Vector2(40, 36)
		b_ln.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			if is_home:
				home_league_idx = posmod(home_league_idx + 1, GameData.leagues.size())
				home_club_idx = 0
			else:
				away_league_idx = posmod(away_league_idx + 1, GameData.leagues.size())
				away_club_idx = 0
			_refresh_team_card(is_home)
		)
		lg_row.add_child(b_ln)

	# Club Crest + Selector Row
	var cl_row := HBoxContainer.new()
	cl_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cl_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cl_row.add_theme_constant_override("separation", 14)
	box.add_child(cl_row)

	if not (is_home and use_custom_home):
		var b_cp := Button.new()
		b_cp.text = "◀"
		b_cp.custom_minimum_size = Vector2(44, 44)
		b_cp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b_cp.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			if is_home:
				home_club_idx -= 1
			else:
				away_club_idx -= 1
			_refresh_team_card(is_home)
		)
		cl_row.add_child(b_cp)

	var center_v := VBoxContainer.new()
	center_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_v.alignment = BoxContainer.ALIGNMENT_CENTER
	center_v.add_theme_constant_override("separation", 6)
	cl_row.add_child(center_v)

	center_v.add_child(UiTheme.create_club_badge(club, 108))

	var cname := Label.new()
	cname.text = str(club["name"])
	cname.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(cname, 22, Color.WHITE)
	center_v.add_child(cname)

	var ovr_pill := PanelContainer.new()
	ovr_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiTheme.style_pill(ovr_pill, UiTheme.COL_GOLD)
	center_v.add_child(ovr_pill)
	var cmeta := Label.new()
	cmeta.text = "OVR %d  •  %s" % [int(club["ovr"]), str(club["stadium"])]
	UiTheme.style_heading(cmeta, 13, UiTheme.COL_GOLD)
	ovr_pill.add_child(cmeta)

	if not (is_home and use_custom_home):
		var b_cn := Button.new()
		b_cn.text = "▶"
		b_cn.custom_minimum_size = Vector2(44, 44)
		b_cn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b_cn.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			if is_home:
				home_club_idx += 1
			else:
				away_club_idx += 1
			_refresh_team_card(is_home)
		)
		cl_row.add_child(b_cn)


func _refresh_option_styles() -> void:
	for i in range(weather_buttons.size()):
		var b := weather_buttons[i]
		if i == weather_idx:
			UiTheme.style_primary_button(b, UiTheme.COL_GOLD)
		else:
			b.remove_theme_stylebox_override("normal")
			b.remove_theme_color_override("font_color")

	var diff_keys := ["principiante", "aficionado", "profesional", "leyenda"]
	for i in range(diff_buttons.size()):
		var b := diff_buttons[i]
		if diff_keys[i] == difficulty_key:
			UiTheme.style_primary_button(b, UiTheme.COL_ACCENT)
		else:
			b.remove_theme_stylebox_override("normal")
			b.remove_theme_color_override("font_color")

	for i in range(dur_buttons.size()):
		var b := dur_buttons[i]
		if is_equal_approx(float(GameData.MATCH_DURATIONS[i]["sec"]), duration_sec):
			UiTheme.style_primary_button(b, UiTheme.COL_INFO)
		else:
			b.remove_theme_stylebox_override("normal")
			b.remove_theme_color_override("font_color")

	for i in range(ctrl_buttons.size()):
		var b := ctrl_buttons[i]
		if i == control_mode_idx:
			UiTheme.style_primary_button(b, UiTheme.COL_PURPLE, Color.WHITE)
		else:
			b.remove_theme_stylebox_override("normal")
			b.remove_theme_color_override("font_color")


func _start_match() -> void:
	AudioManager.play_sfx("confirm")
	var h_id := "CUSTOM_00"
	if not use_custom_home:
		var h_lg: Dictionary = GameData.leagues[home_league_idx]
		var h_club: Dictionary = GameData.get_league_clubs(str(h_lg["id"]))[home_club_idx]
		h_id = str(h_club["id"])
	var a_lg: Dictionary = GameData.leagues[away_league_idx]
	var a_club: Dictionary = GameData.get_league_clubs(str(a_lg["id"]))[away_club_idx]

	GameData.match_config = {
		"mode": "exhibition",
		"home_id": h_id,
		"away_id": str(a_club["id"]),
		"weather": str(GameData.WEATHER_OPTIONS[weather_idx]["id"]),
		"duration_sec": duration_sec,
		"difficulty": difficulty_key,
		"control_mode": str(GameData.CONTROL_MODES[control_mode_idx]["id"]),
		"competition": "Partido de Exhibición",
		"drill_type": "target_shot",
		"start_home_score": 0,
		"start_away_score": 0,
		"start_minute": 0,
		"comeback_title": "",
	}
	get_tree().change_scene_to_file("res://scenes/match_3d.tscn")
