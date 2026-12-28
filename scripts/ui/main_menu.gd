extends Control
## Redesigned EA SPORTS FC-style Main Menu for Pizarra Táctica FC (OTA v1.0.5).
## Matches the night-stadium layout: gold/cyan hero cards, sub-nav bar, and bottom ticker.

var _btn_mute: Button
var _diff_pill_lbl: Label
var _active_nav := "inicio"
var _bg_tex: TextureRect = null
var _bg_anim_t := 0.0


const SettingsOverlayScript := preload("res://scripts/ui/settings_overlay.gd")
const NTDataScript := preload("res://scripts/data/national_teams_data.gd")
const ExtraLeaguesScript := preload("res://scripts/data/extra_leagues_data.gd")
const ShopDataScript := preload("res://scripts/data/shop_data.gd")
const SoundtrackScript := preload("res://scripts/audio/menu_soundtrack.gd")


func _ready() -> void:
	ShopDataScript.load_user_settings_into_game()
	NTDataScript.ensure_registered(GameData)
	ExtraLeaguesScript.ensure_registered(GameData)
	theme = UiTheme.theme_main
	_apply_menu_track(int(ShopDataScript.load_state().get("music_track", 0)))
	_build_ui()
	GameData.mark_ota_boot_success()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	_bg_anim_t += delta
	if _bg_tex != null and is_instance_valid(_bg_tex):
		var sc := 1.04 + sin(_bg_anim_t * 0.22) * 0.03
		_bg_tex.pivot_offset = _bg_tex.size * 0.5
		_bg_tex.scale = Vector2(sc, sc)
		_bg_tex.position = Vector2(sin(_bg_anim_t * 0.16) * 10.0, cos(_bg_anim_t * 0.12) * 6.0)


func _apply_menu_track(track_idx: int) -> void:
	var mp: AudioStreamPlayer = AudioManager.get("music_player") as AudioStreamPlayer
	if mp != null:
		mp.stream = SoundtrackScript.build_track(track_idx)
		if not AudioManager.muted:
			mp.play()
	else:
		AudioManager.set_menu_music()


func _build_ui() -> void:
	for ch in get_children():
		ch.queue_free()

	# Full-bleed night stadium backdrop with subtle live camera drift
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/ui/menu_stadium_night.jpg"):
		bg.texture = load("res://assets/ui/menu_stadium_night.jpg")
	elif ResourceLoader.exists("res://assets/ui/menu_stadium_bg.png"):
		bg.texture = load("res://assets/ui/menu_stadium_bg.png")
	add_child(bg)
	_bg_tex = bg

	# Atmospheric dark navy gradient vignette
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.04, 0.08, 0.60)
	add_child(dim)

	# Safe margin container
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	margin.add_child(root_v)

	# --- TOP BAR: Gold Trophy + Brand | Profile / Version / Audio Pill ---
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	root_v.add_child(top)

	var trophy_lbl := Label.new()
	trophy_lbl.text = "🏆"
	trophy_lbl.add_theme_font_size_override("font_size", 30)
	top.add_child(trophy_lbl)

	var brand_v := VBoxContainer.new()
	brand_v.add_theme_constant_override("separation", 0)
	top.add_child(brand_v)

	var title := Label.new()
	title.text = "PIZARRA TÁCTICA FC"
	UiTheme.style_heading(title, 26, Color(0.98, 0.86, 0.44))
	UiTheme.add_text_outline(title, 3)
	brand_v.add_child(title)

	var ver_sub := Label.new()
	var v_str := GameData.get_effective_version()
	ver_sub.text = "10 LIGAS REALES  •  210 CLUBES  •  v%s%s" % [v_str, " OTA" if not GameData.active_ota_version.is_empty() else ""]
	UiTheme.style_heading(ver_sub, 10, UiTheme.COL_ACCENT)
	brand_v.add_child(ver_sub)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	# Profile / Status Pill (top-right FC style)
	var prof_panel := PanelContainer.new()
	prof_panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.09, 0.14, 0.88), Color(0.28, 0.36, 0.48, 0.7), 10, 12, 6, 1))
	top.add_child(prof_panel)

	var prof_h := HBoxContainer.new()
	prof_h.add_theme_constant_override("separation", 10)
	prof_panel.add_child(prof_h)

	var feat_club := GameData.get_club(CareerManager.club_id) if CareerManager.has_career else GameData.get_club("ES_01")
	prof_h.add_child(UiTheme.create_club_badge(feat_club, 32))

	var prof_v := VBoxContainer.new()
	prof_v.add_theme_constant_override("separation", 1)
	prof_h.add_child(prof_v)

	var pname := Label.new()
	pname.text = str(feat_club.get("short", "DT")) if CareerManager.has_career else "MÁNAGER PRO"
	UiTheme.style_heading(pname, 13, Color.WHITE)
	prof_v.add_child(pname)

	_diff_pill_lbl = Label.new()
	_refresh_diff_pill()
	UiTheme.style_heading(_diff_pill_lbl, 10, UiTheme.COL_ACCENT)
	prof_v.add_child(_diff_pill_lbl)

	var btn_coins := Button.new()
	var _coins_v := int(ShopDataScript.load_state().get("coins", 0))
	btn_coins.text = "🪙 %d" % _coins_v
	btn_coins.custom_minimum_size = Vector2(88, 42)
	btn_coins.focus_mode = Control.FOCUS_NONE
	btn_coins.add_theme_stylebox_override("normal", UiTheme.make_panel_style(Color(0.16, 0.12, 0.03, 0.94), UiTheme.COL_GOLD, 10, 10, 4, 2))
	btn_coins.add_theme_color_override("font_color", UiTheme.COL_GOLD)
	btn_coins.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		if ResourceLoader.exists("res://scenes/shop.tscn"):
			get_tree().change_scene_to_file("res://scenes/shop.tscn")
	)
	top.add_child(btn_coins)

	var btn_track := Button.new()
	var _cur_tr := int(ShopDataScript.load_state().get("music_track", 0))
	btn_track.text = "♪ %s" % SoundtrackScript.TRACK_NAMES[posmod(_cur_tr, SoundtrackScript.TRACK_NAMES.size())]
	btn_track.custom_minimum_size = Vector2(138, 42)
	btn_track.focus_mode = Control.FOCUS_NONE
	btn_track.add_theme_font_size_override("font_size", 11)
	btn_track.pressed.connect(func() -> void:
		var st := ShopDataScript.load_state()
		var next_t := (int(st.get("music_track", 0)) + 1) % SoundtrackScript.TRACK_NAMES.size()
		st["music_track"] = next_t
		ShopDataScript.save_state(st)
		_apply_menu_track(next_t)
		btn_track.text = "♪ %s" % SoundtrackScript.TRACK_NAMES[next_t]
	)
	top.add_child(btn_track)

	_btn_mute = Button.new()
	_btn_mute.text = "🔇" if AudioManager.muted else "🔊"
	_btn_mute.custom_minimum_size = Vector2(44, 42)
	_btn_mute.focus_mode = Control.FOCUS_NONE
	_btn_mute.pressed.connect(func() -> void:
		var m := AudioManager.toggle_mute()
		_btn_mute.text = "🔇" if m else "🔊"
	)
	top.add_child(_btn_mute)

	# --- SUB-NAV BAR (MENÚ DE INICIO | INICIO  JUGAR  CARRERA  TORNEOS  AJUSTES) ---
	var nav_row := HBoxContainer.new()
	nav_row.add_theme_constant_override("separation", 14)
	root_v.add_child(nav_row)

	var menu_lbl := Label.new()
	menu_lbl.text = "MENÚ DE INICIO"
	UiTheme.style_heading(menu_lbl, 16, Color.WHITE)
	nav_row.add_child(menu_lbl)

	var nav_sp := Control.new()
	nav_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav_row.add_child(nav_sp)

	var nav_pill := PanelContainer.new()
	nav_pill.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.07, 0.12, 0.80), Color(0.24, 0.34, 0.46, 0.5), 18, 12, 4, 1))
	nav_row.add_child(nav_pill)
	var nav_h := HBoxContainer.new()
	nav_h.add_theme_constant_override("separation", 6)
	nav_pill.add_child(nav_h)

	var nav_items := [
		["inicio", "INICIO", func() -> void: pass],
		["jugar", "JUGAR", func() -> void: get_tree().change_scene_to_file("res://scenes/exhibition_setup.tscn")],
		["carrera", "CARRERA", func() -> void: get_tree().change_scene_to_file("res://scenes/career_hub.tscn")],
		["torneos", "TORNEOS", func() -> void: get_tree().change_scene_to_file("res://scenes/extra_modes.tscn")],
		["tienda", "TIENDA", func() -> void: get_tree().change_scene_to_file("res://scenes/shop.tscn")],
		["ajustes", "AJUSTES", func() -> void: SettingsOverlayScript.open(self, _refresh_diff_pill)],
	]
	for item in nav_items:
		var nb := Button.new()
		nb.text = str(item[1])
		nb.focus_mode = Control.FOCUS_NONE
		nb.custom_minimum_size = Vector2(72, 28)
		nb.add_theme_font_size_override("font_size", 11)
		if _active_nav == str(item[0]):
			UiTheme.style_primary_button(nb, Color(0.95, 0.98, 1.0))
			nb.add_theme_color_override("font_color", Color(0.04, 0.08, 0.14))
		else:
			nb.flat = true
			nb.add_theme_color_override("font_color", Color(0.82, 0.88, 0.94))
		var cb: Callable = item[2]
		nb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			cb.call()
		)
		nav_h.add_child(nb)

	var nav_sp2 := Control.new()
	nav_sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav_row.add_child(nav_sp2)

	# --- MAIN ASYMMETRIC FC-STYLE GRID ---
	var grid_h := HBoxContainer.new()
	grid_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_h.add_theme_constant_override("separation", 14)
	root_v.add_child(grid_h)

	# LEFT COLUMN: Big Gold-Border PARTIDO RÁPIDO + Wide Cyan-Border OPCIONES
	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 1.05
	left_col.add_theme_constant_override("separation", 12)
	grid_h.add_child(left_col)

	var btn_quick := _make_photo_card(
		"PARTIDO RÁPIDO",
		"Salta al campo de inmediato\ncon tu equipo o selección",
		"JUGAR YA  |  1vs1",
		"res://assets/ui/card_quick_match.jpg",
		Color(0.96, 0.80, 0.34),
		true
	)
	btn_quick.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn_quick.size_flags_stretch_ratio = 2.15
	btn_quick.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		get_tree().change_scene_to_file("res://scenes/exhibition_setup.tscn")
	)
	left_col.add_child(btn_quick)

	var btn_opts := _make_options_card()
	btn_opts.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn_opts.size_flags_stretch_ratio = 0.92
	btn_opts.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		SettingsOverlayScript.open(self, _refresh_diff_pill)
	)
	left_col.add_child(btn_opts)

	# RIGHT COLUMN: Tall MODO CARRERA + Split (ENTRENAMIENTO | TORNEOS | TIENDA)
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_stretch_ratio = 1.05
	right_col.add_theme_constant_override("separation", 12)
	grid_h.add_child(right_col)

	var car_title := "MODO CARRERA"
	var car_sub := "Dirige tu club y selección\nhacia la gloria mundial"
	var car_badge := "MÁNAGER  |  DT"
	if CareerManager.has_career:
		var ac := GameData.get_club(CareerManager.club_id)
		car_title = "CONTINUAR CARRERA"
		car_sub = "%s  •  Temp. %d  •  J%d\nPresupuesto: €%.1fM" % [str(ac.get("name", "")), CareerManager.season, mini(CareerManager.matchday, CareerManager.total_matchdays), CareerManager.budget]
		car_badge = "PARTIDA ACTIVA"
	var btn_career := _make_photo_card(
		car_title,
		car_sub,
		car_badge,
		"res://assets/ui/card_career_huddle.jpg",
		Color(0.28, 0.88, 0.96),
		false
	)
	btn_career.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn_career.size_flags_stretch_ratio = 2.15
	btn_career.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		get_tree().change_scene_to_file("res://scenes/career_hub.tscn")
	)
	right_col.add_child(btn_career)

	var bot_row := HBoxContainer.new()
	bot_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bot_row.size_flags_stretch_ratio = 0.92
	bot_row.add_theme_constant_override("separation", 10)
	right_col.add_child(bot_row)

	var btn_drill := _make_compact_card("ENTRENAR", "Retos 3D", "🎯", UiTheme.COL_ACCENT)
	btn_drill.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		get_tree().change_scene_to_file("res://scenes/skill_drills.tscn")
	)
	bot_row.add_child(btn_drill)

	var btn_tourn := _make_compact_card("TORNEOS", "Extras y logros", "🏆", UiTheme.COL_GOLD)
	btn_tourn.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		get_tree().change_scene_to_file("res://scenes/extra_modes.tscn")
	)
	bot_row.add_child(btn_tourn)

	var btn_shop := _make_compact_card("TIENDA", "Balones y botas", "🛍", Color(0.24, 0.88, 0.96))
	btn_shop.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		get_tree().change_scene_to_file("res://scenes/shop.tscn")
	)
	bot_row.add_child(btn_shop)

	# --- BOTTOM TICKER BAR ---
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	root_v.add_child(foot)

	var last_lbl := Label.new()
	if CareerManager.has_career:
		var mc := GameData.get_club(CareerManager.club_id)
		last_lbl.text = "⚽  CLUB ACTIVO: %s  •  OVR %d  •  MORAL %d%%" % [str(mc.get("name", "")).to_upper(), CareerManager.get_team_ovr(), CareerManager.morale]
	else:
		last_lbl.text = "⚽  10 LIGAS REALES  •  210 CLUBES  •  CONTROLES TÁCTILES Y MANDO BLUETOOTH"
	UiTheme.style_heading(last_lbl, 11, Color(0.86, 0.90, 0.96))
	foot.add_child(last_lbl)

	var fsp := Control.new()
	fsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(fsp)

	var ota_lbl := Label.new()
	ota_lbl.text = "🅰 Seleccionar   🔄 OTA GitHub Activo"
	UiTheme.style_heading(ota_lbl, 11, UiTheme.COL_TEXT_MUTED)
	foot.add_child(ota_lbl)


func _make_photo_card(heading: String, subtitle: String, badge_txt: String, img_path: String, border_col: Color, hero: bool) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.clip_contents = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var sb_n := UiTheme.make_panel_style(Color(0.05, 0.08, 0.13, 0.90), border_col, 14, 0, 0, 2 if hero else 1, true)
	var sb_h := UiTheme.make_panel_style(Color(0.08, 0.13, 0.20, 0.95), border_col.lightened(0.2), 14, 0, 0, 3, true)
	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_h)

	if ResourceLoader.exists(img_path):
		var tex_r := TextureRect.new()
		tex_r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tex_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tex_r.texture = load(img_path)
		tex_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(tex_r)

	# Dark top-left scrim for ultra crisp text readability
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.02, 0.04, 0.09, 0.44)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(scrim)

	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", 18)
	pad.add_theme_constant_override("margin_right", 16)
	pad.add_theme_constant_override("margin_top", 14)
	pad.add_theme_constant_override("margin_bottom", 14)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(pad)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(hdr)

	var t := Label.new()
	t.text = heading
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_heading(t, 22 if hero else 20, Color.WHITE)
	UiTheme.add_text_outline(t, 3)
	hdr.add_child(t)

	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_theme_stylebox_override("panel", UiTheme.make_panel_style(border_col if hero else Color(0.75, 0.84, 0.92, 0.88), border_col, 4, 8, 3, 0))
	hdr.add_child(pill)
	var pl := Label.new()
	pl.text = badge_txt
	pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_heading(pl, 10, Color(0.05, 0.07, 0.12))
	pill.add_child(pl)

	var sub := Label.new()
	sub.text = subtitle
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", Color(0.92, 0.95, 0.99))
	UiTheme.add_text_outline(sub, 2)
	vb.add_child(sub)

	return btn


func _make_options_card() -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cyan := Color(0.24, 0.88, 0.96)
	btn.add_theme_stylebox_override("normal", UiTheme.make_panel_style(Color(0.05, 0.10, 0.15, 0.88), cyan, 12, 18, 12, 2, true))
	btn.add_theme_stylebox_override("hover", UiTheme.make_panel_style(Color(0.08, 0.16, 0.24, 0.95), cyan.lightened(0.2), 12, 18, 12, 2, true))
	btn.add_theme_stylebox_override("pressed", UiTheme.make_panel_style(Color(0.04, 0.08, 0.12, 0.95), UiTheme.COL_GOLD, 12, 18, 12, 2))

	var h := HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 14)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(h)

	var pad_l := MarginContainer.new()
	pad_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad_l.add_theme_constant_override("margin_left", 18)
	pad_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(pad_l)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 3)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad_l.add_child(vb)

	var t := Label.new()
	t.text = "OPCIONES"
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_heading(t, 20, Color.WHITE)
	vb.add_child(t)

	var s := Label.new()
	s.text = "Personaliza controles, audio, velocidad y actualizaciones OTA"
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_theme_font_size_override("font_size", 12)
	s.add_theme_color_override("font_color", Color(0.84, 0.92, 0.98))
	vb.add_child(s)

	var pad_r := MarginContainer.new()
	pad_r.add_theme_constant_override("margin_right", 18)
	pad_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(pad_r)

	var ic := Label.new()
	ic.text = "⚙"
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.add_theme_font_size_override("font_size", 46)
	ic.add_theme_color_override("font_color", Color(0.82, 0.94, 1.0, 0.92))
	pad_r.add_child(ic)

	return btn


func _make_compact_card(heading: String, subtitle: String, icon: String, accent: Color) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn.add_theme_stylebox_override("normal", UiTheme.make_panel_style(Color(0.06, 0.10, 0.15, 0.88), accent.darkened(0.25), 12, 14, 10, 1, true))
	btn.add_theme_stylebox_override("hover", UiTheme.make_panel_style(Color(0.10, 0.15, 0.22, 0.95), accent, 12, 14, 10, 2, true))
	btn.add_theme_stylebox_override("pressed", UiTheme.make_panel_style(Color(0.05, 0.08, 0.12, 0.95), accent, 12, 14, 10, 2))

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 4)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vb)

	var ic := Label.new()
	ic.text = icon
	ic.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.add_theme_font_size_override("font_size", 32)
	vb.add_child(ic)

	var t := Label.new()
	t.text = heading
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_heading(t, 15, Color.WHITE)
	vb.add_child(t)

	var s := Label.new()
	s.text = subtitle
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_theme_font_size_override("font_size", 11)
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
