extends Control
## Sleek Sports-Broadcast Main Menu for Pizarra Táctica FC.

var _btn_mute: Button
var _diff_pill_lbl: Label


func _ready() -> void:
	theme = UiTheme.theme_main
	AudioManager.set_menu_music()
	_build_ui()
	GameData.mark_ota_boot_success()


func _build_ui() -> void:
	for ch in get_children():
		ch.queue_free()

	# Full-bleed stadium backdrop
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/ui/menu_stadium_bg.png"):
		bg.texture = load("res://assets/ui/menu_stadium_bg.png")
	add_child(bg)

	# Deep sports-broadcast gradient tint overlay
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.025, 0.048, 0.095, 0.78)
	add_child(dim)

	# Subtle top emerald accent bar
	var top_line := ColorRect.new()
	top_line.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_line.custom_minimum_size = Vector2(0, 4)
	top_line.color = UiTheme.COL_ACCENT
	add_child(top_line)

	# Safe-margin root
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 16)
	margin.add_child(root_v)

	# Top broadcast header bar
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	root_v.add_child(top)

	var tag := PanelContainer.new()
	UiTheme.style_pill(tag, UiTheme.COL_ACCENT)
	top.add_child(tag)
	var tag_lbl := Label.new()
	tag_lbl.text = "10 LIGAS  •  209 CLUBES  •  EDICIÓN BROADCAST 3D"
	UiTheme.style_heading(tag_lbl, 13, UiTheme.COL_ACCENT)
	tag.add_child(tag_lbl)

	var diff_pill := PanelContainer.new()
	UiTheme.style_pill(diff_pill, UiTheme.COL_GOLD)
	top.add_child(diff_pill)
	_diff_pill_lbl = Label.new()
	_refresh_diff_pill()
	UiTheme.style_heading(_diff_pill_lbl, 13, UiTheme.COL_GOLD)
	diff_pill.add_child(_diff_pill_lbl)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	var btn_cfg := Button.new()
	btn_cfg.text = "⚙ Ajustes"
	btn_cfg.custom_minimum_size = Vector2(116, 38)
	btn_cfg.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		UiTheme.build_settings_modal(self, _refresh_diff_pill)
	)
	top.add_child(btn_cfg)

	_btn_mute = Button.new()
	_btn_mute.text = "🔇 Silencio" if AudioManager.muted else "🔊 Sonido"
	_btn_mute.custom_minimum_size = Vector2(116, 38)
	_btn_mute.pressed.connect(func() -> void:
		var m := AudioManager.toggle_mute()
		_btn_mute.text = "🔇 Silencio" if m else "🔊 Sonido"
	)
	top.add_child(_btn_mute)

	# Center Split
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 28)
	root_v.add_child(body)

	# Left Column: Brand Title + Mode Cards
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.32
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_theme_constant_override("separation", 12)
	body.add_child(left)

	var kicker := Label.new()
	kicker.text = "SIMULADOR TÁCTICO DE FÚTBOL"
	UiTheme.style_heading(kicker, 13, UiTheme.COL_ACCENT)
	left.add_child(kicker)

	var title := Label.new()
	title.text = "PIZARRA TÁCTICA FC"
	UiTheme.style_heading(title, 48, Color.WHITE)
	UiTheme.add_text_outline(title, 4)
	left.add_child(title)

	var sub := Label.new()
	sub.text = "Dirige tu club en ligas, copas y torneos continentales o salta directo a partidos 3D con clima dinámico."
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	left.add_child(sub)

	var sp_sm := Control.new()
	sp_sm.custom_minimum_size = Vector2(0, 4)
	left.add_child(sp_sm)

	# Career Mode Card
	var career_title := "MODO CARRERA DT"
	var career_desc := "Negocia fichajes y cesiones, entrena tu plantilla, desarrolla la cantera y conquista títulos."
	if CareerManager.has_career:
		var active_c := GameData.get_club(CareerManager.club_id)
		career_title = "CONTINUAR CARRERA — %s" % str(active_c["name"]).to_upper()
		career_desc = "Temporada %d  •  Jornada %d/%d  •  Presupuesto $%.1fM" % [
			CareerManager.season,
			mini(CareerManager.matchday, CareerManager.total_matchdays),
			CareerManager.total_matchdays,
			CareerManager.budget,
		]
	var btn_career := _make_mode_card(career_title, career_desc, "DT", UiTheme.COL_ACCENT, true)
	btn_career.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		get_tree().change_scene_to_file("res://scenes/career_hub.tscn")
	)
	left.add_child(btn_career)

	# Exhibition Card
	var btn_exh := _make_mode_card(
		"PARTIDO DE EXHIBICIÓN 3D",
		"209 clubes con escudos únicos, 6 climas, 4 dificultades, Modo Leyenda y Modo Espectador.",
		"3D",
		UiTheme.COL_GOLD,
		false
	)
	btn_exh.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		get_tree().change_scene_to_file("res://scenes/exhibition_setup.tscn")
	)
	left.add_child(btn_exh)

	# Bottom compact row for Skill Drills & Extra Modes (if available)
	var sub_modes := HBoxContainer.new()
	sub_modes.add_theme_constant_override("separation", 12)
	left.add_child(sub_modes)

	var btn_drills := _make_compact_card(
		"PRUEBAS DE HABILIDAD",
		"Tiros, slalom, pases y tiros libres",
		UiTheme.COL_INFO
	)
	btn_drills.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		get_tree().change_scene_to_file("res://scenes/skill_drills.tscn")
	)
	sub_modes.add_child(btn_drills)

	var has_extra := ResourceLoader.exists("res://scenes/extra_modes.tscn")
	var btn_extra := _make_compact_card(
		"MODOS EXTRA Y EDITOR" if has_extra else "AJUSTES Y DIFICULTAD",
		"Torneo, Penales, Remontadas y Editor" if has_extra else "Dificultad IA, duración y audio",
		UiTheme.COL_PURPLE if has_extra else UiTheme.COL_GOLD
	)
	btn_extra.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		if has_extra:
			get_tree().change_scene_to_file("res://scenes/extra_modes.tscn")
		else:
			UiTheme.build_settings_modal(self, _refresh_diff_pill)
	)
	sub_modes.add_child(btn_extra)

	# Right Column: Broadcast Showcase Panel
	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_stretch_ratio = 0.85
	right_panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.055, 0.090, 0.165, 0.72), UiTheme.COL_BORDER, 16, 18, 16, 1, true))
	body.add_child(right_panel)

	var right_v := VBoxContainer.new()
	right_v.add_theme_constant_override("separation", 10)
	right_panel.add_child(right_v)

	# Featured club header inside showcase
	var feat_club := GameData.get_club(CareerManager.club_id) if CareerManager.has_career else GameData.get_club("EC_00")
	var feat_h := HBoxContainer.new()
	feat_h.add_theme_constant_override("separation", 10)
	right_v.add_child(feat_h)
	feat_h.add_child(UiTheme.create_club_badge(feat_club, 46))
	var feat_v := VBoxContainer.new()
	feat_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feat_h.add_child(feat_v)
	var fl1 := Label.new()
	fl1.text = "CLUB ACTIVO" if CareerManager.has_career else "CLUB DESTACADO"
	UiTheme.style_heading(fl1, 11, UiTheme.COL_ACCENT)
	feat_v.add_child(fl1)
	var fl2 := Label.new()
	fl2.text = "%s  (OVR %d)" % [str(feat_club["name"]), int(feat_club["ovr"])]
	UiTheme.style_heading(fl2, 16, Color.WHITE)
	feat_v.add_child(fl2)

	var hero_img := TextureRect.new()
	hero_img.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/ui/chibi_player_hero.png"):
		hero_img.texture = load("res://assets/ui/chibi_player_hero.png")
	right_v.add_child(hero_img)

	# Quick Career Stats Grid
	var rec := CareerManager.records
	var stats_h := HBoxContainer.new()
	stats_h.add_theme_constant_override("separation", 8)
	right_v.add_child(stats_h)
	var titles_total := int(rec.get("league_titles", 0)) + int(rec.get("cup_titles", 0)) + int(rec.get("cont_titles", 0))
	var ach_count := GameData.unlocked_achievements.size()
	for pair in [
		["PARTIDOS", str(int(rec.get("matches_played", 0))), UiTheme.COL_TEXT],
		["GOLES", str(int(rec.get("total_goals", 0))), UiTheme.COL_ACCENT],
		["TÍTULOS", str(titles_total), UiTheme.COL_GOLD],
		["LOGROS", "%d/%d" % [ach_count, GameData.ACHIEVEMENT_DEFS.size()], UiTheme.COL_INFO],
	]:
		var sp_card := PanelContainer.new()
		sp_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp_card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.07, 0.13, 0.90), UiTheme.COL_BORDER, 8, 6, 6, 1))
		stats_h.add_child(sp_card)
		var sv := VBoxContainer.new()
		sv.alignment = BoxContainer.ALIGNMENT_CENTER
		sp_card.add_child(sv)
		var val_l := Label.new()
		val_l.text = str(pair[1])
		val_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_mono(val_l, 16, pair[2])
		sv.add_child(val_l)
		var key_l := Label.new()
		key_l.text = str(pair[0])
		key_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(key_l, 10, UiTheme.COL_TEXT_MUTED)
		sv.add_child(key_l)

	# Bottom Broadcast Footer Strip (10 flags + quick hint)
	var foot_panel := PanelContainer.new()
	foot_panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.045, 0.078, 0.145, 0.92), UiTheme.COL_BORDER, 10, 14, 8, 1))
	root_v.add_child(foot_panel)

	var foot_h := HBoxContainer.new()
	foot_h.add_theme_constant_override("separation", 12)
	foot_panel.add_child(foot_h)

	var flags_row := HBoxContainer.new()
	flags_row.add_theme_constant_override("separation", 6)
	foot_h.add_child(flags_row)
	for lg in GameData.leagues:
		var fl := TextureRect.new()
		fl.custom_minimum_size = Vector2(28, 19)
		fl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists(str(lg["flag"])):
			fl.texture = load(str(lg["flag"]))
		flags_row.add_child(fl)

	var fsp := Control.new()
	fsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot_h.add_child(fsp)

	var f_lbl := Label.new()
	f_lbl.text = "Controles: Joystick / WASD  •  Pase / Filtrado / Tiro Colocado / Regate / Barrida"
	f_lbl.add_theme_font_size_override("font_size", 13)
	f_lbl.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	foot_h.add_child(f_lbl)


func _refresh_diff_pill() -> void:
	if _diff_pill_lbl == null:
		return
	var dk := str(GameData.user_settings.get("difficulty", "aficionado"))
	var dlabel := str(GameData.DIFFICULTIES.get(dk, GameData.DIFFICULTIES["aficionado"])["label"])
	var dur_m := float(GameData.user_settings.get("duration_sec", 120.0)) / 60.0
	_diff_pill_lbl.text = "IA: %s  •  %.1f MIN" % [dlabel.to_upper(), dur_m]


func _make_mode_card(title_txt: String, desc_txt: String, badge_txt: String, accent: Color, is_primary: bool) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(440, 74)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var bg := Color(accent.r, accent.g, accent.b, 0.22) if is_primary else Color(0.075, 0.120, 0.215, 0.92)
	var bg_h := Color(accent.r, accent.g, accent.b, 0.34)
	btn.add_theme_stylebox_override("normal", UiTheme.make_accent_card_style(accent, bg, 12, 18, 10))
	btn.add_theme_stylebox_override("hover", UiTheme.make_accent_card_style(Color.WHITE, bg_h, 12, 18, 10))
	btn.add_theme_stylebox_override("pressed", UiTheme.make_accent_card_style(accent, bg.darkened(0.2), 12, 18, 10))
	btn.text = "[%s]  %s\n%s" % [badge_txt, title_txt, desc_txt]
	btn.add_theme_font_override("font", UiTheme.font_bold)
	btn.add_theme_font_size_override("font_size", 15)
	btn.add_theme_color_override("font_color", Color.WHITE)
	return btn


func _make_compact_card(title_txt: String, desc_txt: String, accent: Color) -> Button:
	var btn := Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(200, 64)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var bg := Color(0.075, 0.120, 0.215, 0.92)
	var bg_h := Color(accent.r, accent.g, accent.b, 0.28)
	btn.add_theme_stylebox_override("normal", UiTheme.make_accent_card_style(accent, bg, 12, 14, 8))
	btn.add_theme_stylebox_override("hover", UiTheme.make_accent_card_style(Color.WHITE, bg_h, 12, 14, 8))
	btn.add_theme_stylebox_override("pressed", UiTheme.make_accent_card_style(accent, bg.darkened(0.2), 12, 14, 8))
	btn.text = "%s\n%s" % [title_txt, desc_txt]
	btn.add_theme_font_override("font", UiTheme.font_bold)
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color.WHITE)
	return btn
