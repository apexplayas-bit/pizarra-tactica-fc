extends Control
## Clean, modern EA SPORTS FC Mobile-inspired Main Menu for Pizarra Táctica FC.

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

	# Sleek dark sports gradient tint
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.045, 0.09, 0.80)
	add_child(dim)

	# Top emerald accent line
	var top_line := ColorRect.new()
	top_line.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_line.custom_minimum_size = Vector2(0, 4)
	top_line.color = UiTheme.COL_ACCENT
	add_child(top_line)

	# Responsive safe-area margin
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 18)
	margin.add_child(root_v)

	# --- TOP BAR (Clean, minimal, touch-friendly) ---
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	root_v.add_child(top)

	var brand_v := VBoxContainer.new()
	brand_v.add_theme_constant_override("separation", 0)
	top.add_child(brand_v)

	var title := Label.new()
	title.text = "PIZARRA TÁCTICA FC"
	UiTheme.style_heading(title, 28, Color.WHITE)
	UiTheme.add_text_outline(title, 3)
	brand_v.add_child(title)

	var ver_sub := Label.new()
	var v_str := GameData.get_effective_version()
	ver_sub.text = "10 LIGAS REALES  •  210 CLUBES  •  v%s%s" % [v_str, " OTA" if not GameData.active_ota_version.is_empty() else ""]
	UiTheme.style_heading(ver_sub, 11, UiTheme.COL_ACCENT)
	brand_v.add_child(ver_sub)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	var diff_pill := PanelContainer.new()
	UiTheme.style_pill(diff_pill, UiTheme.COL_GOLD)
	top.add_child(diff_pill)
	_diff_pill_lbl = Label.new()
	_refresh_diff_pill()
	UiTheme.style_heading(_diff_pill_lbl, 13, UiTheme.COL_GOLD)
	diff_pill.add_child(_diff_pill_lbl)

	var btn_cfg := Button.new()
	btn_cfg.text = "⚙ Ajustes"
	btn_cfg.custom_minimum_size = Vector2(124, 44)
	btn_cfg.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		UiTheme.build_settings_modal(self, _refresh_diff_pill)
	)
	top.add_child(btn_cfg)

	_btn_mute = Button.new()
	_btn_mute.text = "🔇" if AudioManager.muted else "🔊"
	_btn_mute.custom_minimum_size = Vector2(52, 44)
	_btn_mute.pressed.connect(func() -> void:
		var m := AudioManager.toggle_mute()
		_btn_mute.text = "🔇" if m else "🔊"
	)
	top.add_child(_btn_mute)

	# --- MAIN HUB GRID (FC Mobile style: 1 Hero Play Card + 2x2 Mode Tiles) ---
	var hub := HBoxContainer.new()
	hub.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hub.add_theme_constant_override("separation", 18)
	root_v.add_child(hub)

	# LEFT HERO CARD: Quick 3D Match / Featured Club
	var feat_club := GameData.get_club(CareerManager.club_id) if CareerManager.has_career else GameData.get_club("EC_01")
	var hero_btn := _make_hero_play_card(feat_club)
	hero_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_btn.size_flags_stretch_ratio = 0.92
	hero_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		get_tree().change_scene_to_file("res://scenes/exhibition_setup.tscn")
	)
	hub.add_child(hero_btn)

	# RIGHT 2x2 TILE GRID: Career, Drills, Extra Modes, Settings/OTA
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.size_flags_stretch_ratio = 1.38
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	hub.add_child(grid)

	# Tile 1: Career Mode
	var car_title := "MODO CARRERA"
	var car_sub := "Dirige tu club, ficha jugadores y gana títulos"
	if CareerManager.has_career:
		var ac := GameData.get_club(CareerManager.club_id)
		car_title = "CONTINUAR CARRERA"
		car_sub = "%s • T%d J%d • $%.1fM" % [str(ac["short"]), CareerManager.season, mini(CareerManager.matchday, CareerManager.total_matchdays), CareerManager.budget]
	var tile_career := _make_hub_tile("🏆", car_title, car_sub, UiTheme.COL_ACCENT, CareerManager.has_career)
	tile_career.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		get_tree().change_scene_to_file("res://scenes/career_hub.tscn")
	)
	grid.add_child(tile_career)

	# Tile 2: Extra Modes & Tournaments
	var tile_extra := _make_hub_tile("⭐", "TORNEOS Y EXTRAS", "Copa, Penales, Remontadas y Editor", UiTheme.COL_PURPLE, false)
	tile_extra.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		get_tree().change_scene_to_file("res://scenes/extra_modes.tscn")
	)
	grid.add_child(tile_extra)

	# Tile 3: Skill Drills
	var tile_drills := _make_hub_tile("🎯", "ENTRENAMIENTO", "Tiros libres, centros, slalom y pases", UiTheme.COL_INFO, false)
	tile_drills.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		get_tree().change_scene_to_file("res://scenes/skill_drills.tscn")
	)
	grid.add_child(tile_drills)

	# Tile 4: Settings & OTA Updates
	var tile_ota := _make_hub_tile("🔄", "AJUSTES Y OTA", "Dificultad, audio y actualizaciones GitHub", UiTheme.COL_GOLD, false)
	tile_ota.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		UiTheme.build_settings_modal(self, _refresh_diff_pill)
	)
	grid.add_child(tile_ota)


func _make_hero_play_card(club: Dictionary) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.focus_mode = Control.FOCUS_NONE
	var bg_n := Color(0.05, 0.14, 0.12, 0.92)
	var bg_h := Color(0.07, 0.20, 0.16, 0.96)
	btn.add_theme_stylebox_override("normal", UiTheme.make_panel_style(bg_n, UiTheme.COL_ACCENT, 18, 22, 22, 2, true))
	btn.add_theme_stylebox_override("hover", UiTheme.make_panel_style(bg_h, UiTheme.COL_ACCENT, 18, 22, 22, 3, true))
	btn.add_theme_stylebox_override("pressed", UiTheme.make_panel_style(bg_n.darkened(0.18), UiTheme.COL_GOLD, 18, 22, 22, 2))

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vb)

	var badge_center := CenterContainer.new()
	badge_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(badge_center)
	var badge := UiTheme.create_club_badge(club, 118)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_center.add_child(badge)

	var kicker := Label.new()
	kicker.text = "JUGAR AHORA"
	kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kicker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_heading(kicker, 13, UiTheme.COL_ACCENT)
	vb.add_child(kicker)

	var t := Label.new()
	t.text = "PARTIDO RÁPIDO 3D"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_heading(t, 26, Color.WHITE)
	vb.add_child(t)

	var sub := Label.new()
	sub.text = "Elige entre 210 clubes reales,\n6 climas y controles FC Mobile"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	vb.add_child(sub)

	var cta_pill := PanelContainer.new()
	cta_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cta_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cta_pill.add_theme_stylebox_override("panel", UiTheme.make_panel_style(UiTheme.COL_ACCENT, Color.WHITE, 20, 26, 9, 1))
	vb.add_child(cta_pill)
	var cta_lbl := Label.new()
	cta_lbl.text = "▶  INICIAR PARTIDO"
	cta_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_heading(cta_lbl, 15, Color(0.03, 0.06, 0.11))
	cta_pill.add_child(cta_lbl)

	return btn


func _make_hub_tile(icon: String, heading: String, subtitle: String, accent: Color, highlight: bool) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_NONE
	var base := Color(0.055, 0.10, 0.17, 0.88) if not highlight else Color(0.06, 0.15, 0.16, 0.92)
	var hov := Color(0.09, 0.16, 0.26, 0.95)
	btn.add_theme_stylebox_override("normal", UiTheme.make_panel_style(base, accent.darkened(0.15) if not highlight else accent, 16, 18, 16, 2, true))
	btn.add_theme_stylebox_override("hover", UiTheme.make_panel_style(hov, accent, 16, 18, 16, 2, true))
	btn.add_theme_stylebox_override("pressed", UiTheme.make_panel_style(base.darkened(0.16), accent, 16, 18, 16, 2))

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 8)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vb)

	var ic_pill := PanelContainer.new()
	ic_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ic_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic_pill.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(accent.r, accent.g, accent.b, 0.22), accent, 14, 14, 8, 1))
	vb.add_child(ic_pill)
	var ic_lbl := Label.new()
	ic_lbl.text = icon
	ic_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic_lbl.add_theme_font_size_override("font_size", 28)
	ic_pill.add_child(ic_lbl)

	var t := Label.new()
	t.text = heading
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_heading(t, 19, Color.WHITE)
	vb.add_child(t)

	var s := Label.new()
	s.text = subtitle
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_theme_font_size_override("font_size", 13)
	s.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	vb.add_child(s)

	return btn


func _refresh_diff_pill() -> void:
	if _diff_pill_lbl == null:
		return
	var dk := str(GameData.user_settings.get("difficulty", "aficionado"))
	var dlabel := str(GameData.DIFFICULTIES.get(dk, {}).get("label", "Aficionado"))
	var dur_m := float(GameData.user_settings.get("duration_sec", 120.0)) / 60.0
	_diff_pill_lbl.text = "%s  •  %d min" % [dlabel.to_upper(), int(round(dur_m))]
