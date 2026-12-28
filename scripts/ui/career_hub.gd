extends Control
## Deep Modo Carrera DT Hub with sleek sports-broadcast UI:
## 3 Save Slots, Club Selection (10 leagues + Custom Club), Dashboard (Objectives, Morale/Chemistry),
## Squad & Training & Tactics, Transfer Market (Negotiations/Clauses/Loans/Rumors),
## Regional Youth Academy, Club & Facilities (Stadium/Training/Academy/Sponsors),
## Competitions & Trophy Cabinet, and End-of-Season Awards & Job Offers.

var current_tab := "inicio" # inicio, plantilla, fichajes, cantera, club, competiciones
var selected_league_idx := 5 # Ecuador featured first to showcase upgraded crests
var comp_subtab := "liga" # liga, copa, continental, vitrina
var fichajes_subtab := "mercado" # mercado, rumores
var status_toast := ""
var neg_player_id := ""
var neg_offer_val := 0.0
var fichajes_pos_filter := "TODOS"
var fichajes_search := ""
var fichajes_sort := "ovr" # ovr, price
var squad_pos_filter := "TODOS"
var squad_sort_mode := "ovr" # ovr, age, value, pos
var _active_scroll_sc: ScrollContainer = null
var _scroll_dragging := false
var _scroll_last_y := 0.0


const SettingsOverlayScript := preload("res://scripts/ui/settings_overlay.gd")
const NTDataScript := preload("res://scripts/data/national_teams_data.gd")
const ExtraLeaguesScript := preload("res://scripts/data/extra_leagues_data.gd")
const ShopDataScript := preload("res://scripts/data/shop_data.gd")
const CareerExtrasScript := preload("res://scripts/data/career_extras.gd")
const NT_STATE_PATH := "user://nt_career_state.json"

var _local_nt_id := ""
var _pending_nt_id := ""
var _rejected_nt_key := ""


func _ready() -> void:
	ShopDataScript.load_user_settings_into_game()
	NTDataScript.ensure_registered(GameData)
	ExtraLeaguesScript.ensure_registered(GameData)
	_load_local_nt_state()
	theme = UiTheme.theme_main
	AudioManager.set_menu_music()
	_rebuild_screen()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _register_touch_scroll(sc: ScrollContainer) -> void:
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.mouse_filter = Control.MOUSE_FILTER_PASS
	_active_scroll_sc = sc


func _input(event: InputEvent) -> void:
	if _active_scroll_sc == null or not is_instance_valid(_active_scroll_sc) or not _active_scroll_sc.is_visible_in_tree():
		_scroll_dragging = false
		return
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed and _active_scroll_sc.get_global_rect().has_point(st.position):
			_scroll_dragging = true
			_scroll_last_y = st.position.y
		elif not st.pressed:
			_scroll_dragging = false
	elif event is InputEventScreenDrag and _scroll_dragging:
		var sd := event as InputEventScreenDrag
		var dy: float = sd.position.y - _scroll_last_y
		_scroll_last_y = sd.position.y
		_active_scroll_sc.scroll_vertical = maxi(0, _active_scroll_sc.scroll_vertical - int(dy * 1.15))
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _active_scroll_sc.get_global_rect().has_point(mb.position):
				_scroll_dragging = true
				_scroll_last_y = mb.position.y
			elif not mb.pressed:
				_scroll_dragging = false
	elif event is InputEventMouseMotion and _scroll_dragging:
		var mm := event as InputEventMouseMotion
		var dy_m: float = mm.position.y - _scroll_last_y
		_scroll_last_y = mm.position.y
		if absf(dy_m) > 0.5:
			_active_scroll_sc.scroll_vertical = maxi(0, _active_scroll_sc.scroll_vertical - int(dy_m * 1.15))


func _rebuild_screen() -> void:
	for ch in get_children():
		ch.queue_free()

	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/ui/menu_stadium_night.jpg"):
		bg.texture = load("res://assets/ui/menu_stadium_night.jpg")
	add_child(bg)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.025, 0.048, 0.09, 0.72)
	add_child(dim)

	var top_bar_line := ColorRect.new()
	top_bar_line.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_bar_line.custom_minimum_size = Vector2(0, 3)
	top_bar_line.color = Color(0.24, 0.88, 0.96)
	add_child(top_bar_line)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	if not CareerManager.has_career:
		_build_club_selection(margin)
	else:
		_build_career_dashboard(margin)


func _build_club_selection(parent: Control) -> void:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	parent.add_child(vb)

	# Header + 3 Save Slots Selector
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vb.add_child(hdr)
	var btn_back := Button.new()
	btn_back.text = "← Menú"
	btn_back.custom_minimum_size = Vector2(104, 38)
	btn_back.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)
	hdr.add_child(btn_back)

	var title := Label.new()
	title.text = "CARRERA DT — RANURAS Y SELECCIÓN DE CLUB"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(title, 22, UiTheme.COL_GOLD)
	hdr.add_child(title)

	# 3 Save Slot Cards
	var slots_row := HBoxContainer.new()
	slots_row.add_theme_constant_override("separation", 10)
	vb.add_child(slots_row)
	for s_idx in range(3):
		var sum: Dictionary = CareerManager.slot_summaries[s_idx]
		var sp := PanelContainer.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var is_act := (s_idx == CareerManager.active_slot)
		sp.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_ACCENT if is_act else UiTheme.COL_BORDER, UiTheme.COL_PANEL_LIGHT if is_act else UiTheme.COL_PANEL, 10, 12, 8))
		slots_row.add_child(sp)
		var sh := HBoxContainer.new()
		sh.add_theme_constant_override("separation", 8)
		sp.add_child(sh)
		var sl := Label.new()
		if sum.is_empty():
			sl.text = "Ranura %d: Vacía" % (s_idx + 1)
		else:
			sl.text = "Ranura %d: %s (T%d J%d)" % [s_idx + 1, str(sum["club_name"]), int(sum["season"]), int(sum["matchday"])]
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UiTheme.style_heading(sl, 13, Color.WHITE if is_act else UiTheme.COL_TEXT_MUTED)
		sh.add_child(sl)
		var idx_c := s_idx
		if not sum.is_empty():
			var b_load := Button.new()
			b_load.text = "Cargar"
			UiTheme.style_primary_button(b_load, UiTheme.COL_ACCENT)
			b_load.pressed.connect(func() -> void:
				AudioManager.play_sfx("confirm")
				await CareerManager.load_slot(idx_c)
				_rebuild_screen()
			)
			sh.add_child(b_load)
			var b_del := Button.new()
			b_del.text = "✕"
			b_del.pressed.connect(func() -> void:
				AudioManager.play_sfx("click")
				CareerManager.delete_slot(idx_c)
				_rebuild_screen()
			)
			sh.add_child(b_del)
		else:
			var b_sel := Button.new()
			b_sel.text = "Usar Ranura" if not is_act else "Activa"
			if is_act:
				UiTheme.style_primary_button(b_sel, UiTheme.COL_GOLD)
			b_sel.pressed.connect(func() -> void:
				AudioManager.play_sfx("click")
				CareerManager.active_slot = idx_c
				_load_local_nt_state()
				_rebuild_screen()
			)
			sh.add_child(b_sel)

	# 10 Countries League Bar
	var lg_scroll := ScrollContainer.new()
	lg_scroll.custom_minimum_size = Vector2(0, 54)
	lg_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(lg_scroll)
	var lg_bar := HBoxContainer.new()
	lg_bar.add_theme_constant_override("separation", 8)
	lg_scroll.add_child(lg_bar)

	for i in range(GameData.leagues.size()):
		var lg: Dictionary = GameData.leagues[i]
		if str(lg.get("id", "")) == "NT":
			continue
		var b := Button.new()
		b.text = "%s (%d)" % [str(lg["country"]), int(lg["team_count"])]
		b.custom_minimum_size = Vector2(124, 42)
		if i == selected_league_idx:
			UiTheme.style_primary_button(b, UiTheme.COL_ACCENT)
		var idx_c := i
		b.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			selected_league_idx = idx_c
			_rebuild_screen()
		)
		lg_bar.add_child(b)

	# League info strip
	var cur_lg: Dictionary = GameData.leagues[selected_league_idx]
	var info_p := PanelContainer.new()
	info_p.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_GOLD, UiTheme.COL_PANEL_LIGHT, 10, 14, 8))
	vb.add_child(info_p)
	var info_h := HBoxContainer.new()
	info_h.add_theme_constant_override("separation", 12)
	info_p.add_child(info_h)

	var flag_tr := TextureRect.new()
	flag_tr.custom_minimum_size = Vector2(46, 30)
	flag_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flag_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(str(cur_lg["flag"])):
		flag_tr.texture = load(str(cur_lg["flag"]))
	info_h.add_child(flag_tr)
	info_h.add_child(ExtraLeaguesScript.make_league_logo(str(cur_lg["id"]), 44))

	var info_txt := Label.new()
	info_txt.text = "%s  •  %s  |  Copa: %s  |  Continental: %s" % [
		str(cur_lg["name"]), str(cur_lg["structure"]), str(cur_lg["cup_name"]), str(cur_lg["cont_name"])
	]
	info_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.style_heading(info_txt, 14, Color.WHITE)
	info_h.add_child(info_txt)

	# Clubs Grid
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	sc.add_child(grid)

	for c in GameData.get_league_clubs(str(cur_lg["id"])):
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(UiTheme.COL_PANEL, UiTheme.COL_BORDER, 12, 12, 10, 1, true))
		grid.add_child(card)
		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 6)
		card.add_child(cv)

		cv.add_child(UiTheme.create_club_badge(c, 58))
		var nl := Label.new()
		nl.text = str(c["name"])
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UiTheme.style_heading(nl, 14, Color.WHITE)
		cv.add_child(nl)

		var ml := Label.new()
		ml.text = "OVR %d  •  $%.1fM" % [int(c["ovr"]), float(c["budget"])]
		ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_mono(ml, 12, UiTheme.COL_GOLD)
		cv.add_child(ml)

		var btn_pick := Button.new()
		btn_pick.text = "Dirigir Club"
		UiTheme.style_primary_button(btn_pick, UiTheme.COL_ACCENT)
		var cid := str(c["id"])
		btn_pick.pressed.connect(func() -> void:
			AudioManager.play_sfx("confirm")
			_reset_local_nt_state()
			CareerManager.start_new_career(cid, CareerManager.active_slot)
			current_tab = "inicio"
			_rebuild_screen()
		)
		cv.add_child(btn_pick)


func _build_career_dashboard(parent: Control) -> void:
	var club := GameData.get_club(CareerManager.club_id)
	var lg := GameData.get_league(CareerManager.league_id)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	parent.add_child(vb)

	# --- TOP BAR (FC 27 style: Shield + MODO CARRERA | Status Pill with Crest, Trust Bar & Budget) ---
	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 12)
	vb.add_child(top_h)

	var cyan := Color(0.24, 0.88, 0.96)
	var shield_p := PanelContainer.new()
	shield_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.14, 0.22, 0.92), cyan, 10, 10, 6, 2, true))
	top_h.add_child(shield_p)
	var sh_ic := Label.new()
	sh_ic.text = "🛡"
	sh_ic.add_theme_font_size_override("font_size", 22)
	shield_p.add_child(sh_ic)

	var title_v := VBoxContainer.new()
	title_v.add_theme_constant_override("separation", 0)
	top_h.add_child(title_v)
	var m_title := Label.new()
	m_title.text = "MODO CARRERA"
	UiTheme.style_heading(m_title, 22, Color.WHITE)
	UiTheme.add_text_outline(m_title, 2)
	title_v.add_child(m_title)
	var m_st := ShopDataScript.load_state()
	var dt_name := str(m_st.get("manager_name", "Alejandro Ruiz"))
	var dt_nat := str(m_st.get("manager_nation", "Ecuador"))
	var csub := Label.new()
	csub.text = "DT: %s (%s)  •  TEMP. %d  •  %s  •  OVR %d" % [dt_name.to_upper(), dt_nat, CareerManager.season, str(club.get("name", "")).to_upper(), CareerManager.get_team_ovr()]
	UiTheme.style_heading(csub, 10, cyan)
	title_v.add_child(csub)

	var btn_dt := Button.new()
	btn_dt.text = "✎ DT"
	btn_dt.focus_mode = Control.FOCUS_NONE
	btn_dt.custom_minimum_size = Vector2(56, 30)
	btn_dt.add_theme_font_size_override("font_size", 10)
	btn_dt.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		_open_manager_profile_modal()
	)
	top_h.add_child(btn_dt)

	var tsp := Control.new()
	tsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_h.add_child(tsp)

	# Right Compact Info Pill
	var info_pill := PanelContainer.new()
	info_pill.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.085, 0.14, 0.92), Color(0.24, 0.36, 0.48, 0.72), 10, 12, 6, 1))
	top_h.add_child(info_pill)
	var ip_h := HBoxContainer.new()
	ip_h.add_theme_constant_override("separation", 12)
	info_pill.add_child(ip_h)

	var j_lbl := Label.new()
	j_lbl.text = "JORNADA\n%d/%d" % [mini(CareerManager.matchday, CareerManager.total_matchdays), CareerManager.total_matchdays]
	j_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_mono(j_lbl, 11, Color.WHITE)
	ip_h.add_child(j_lbl)

	ip_h.add_child(UiTheme.create_club_badge(club, 34))

	var trust_v := VBoxContainer.new()
	trust_v.alignment = BoxContainer.ALIGNMENT_CENTER
	trust_v.add_theme_constant_override("separation", 2)
	ip_h.add_child(trust_v)
	var t_lbl := Label.new()
	t_lbl.text = "CONFIANZA: %d%%" % CareerManager.morale
	UiTheme.style_heading(t_lbl, 10, Color(0.84, 0.92, 0.98))
	trust_v.add_child(t_lbl)
	var t_bar := ProgressBar.new()
	t_bar.custom_minimum_size = Vector2(104, 8)
	t_bar.show_percentage = false
	t_bar.min_value = 0
	t_bar.max_value = 100
	t_bar.value = CareerManager.morale
	trust_v.add_child(t_bar)

	var bud_v := VBoxContainer.new()
	bud_v.alignment = BoxContainer.ALIGNMENT_CENTER
	bud_v.add_theme_constant_override("separation", 0)
	ip_h.add_child(bud_v)
	var bl_k := Label.new()
	bl_k.text = "PRESUPUESTO"
	UiTheme.style_heading(bl_k, 9, UiTheme.COL_TEXT_MUTED)
	bud_v.add_child(bl_k)
	var bud_lbl := Label.new()
	bud_lbl.text = "€%.1fM" % CareerManager.budget
	UiTheme.style_mono(bud_lbl, 14, UiTheme.COL_GOLD)
	bud_v.add_child(bud_lbl)

	var sq_val_sum := 0.0
	for _sp in CareerManager.squad:
		sq_val_sum += ShopDataScript.estimate_transfermarkt_value(_sp)
	var val_v := VBoxContainer.new()
	val_v.alignment = BoxContainer.ALIGNMENT_CENTER
	val_v.add_theme_constant_override("separation", 0)
	ip_h.add_child(val_v)
	var vk_l := Label.new()
	vk_l.text = "PLANTEL TM"
	UiTheme.style_heading(vk_l, 9, UiTheme.COL_TEXT_MUTED)
	val_v.add_child(vk_l)
	var vv_l := Label.new()
	vv_l.text = ShopDataScript.format_market_value(sq_val_sum)
	UiTheme.style_mono(vv_l, 13, UiTheme.COL_ACCENT)
	val_v.add_child(vv_l)

	var btn_cfg := Button.new()
	btn_cfg.text = "⚙"
	btn_cfg.tooltip_text = "Ajustes de Gráficos, Controles y Audio"
	btn_cfg.custom_minimum_size = Vector2(38, 38)
	btn_cfg.focus_mode = Control.FOCUS_NONE
	btn_cfg.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		SettingsOverlayScript.open(self)
	)
	top_h.add_child(btn_cfg)

	var btn_slots := Button.new()
	btn_slots.text = "Ranura %d" % (CareerManager.active_slot + 1)
	btn_slots.custom_minimum_size = Vector2(82, 38)
	btn_slots.focus_mode = Control.FOCUS_NONE
	btn_slots.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		CareerManager.save_now()
		CareerManager.has_career = false
		_rebuild_screen()
	)
	top_h.add_child(btn_slots)

	var btn_menu := Button.new()
	btn_menu.text = "Menú"
	btn_menu.custom_minimum_size = Vector2(72, 38)
	btn_menu.focus_mode = Control.FOCUS_NONE
	btn_menu.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		CareerManager.save_now()
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)
	top_h.add_child(btn_menu)

	# --- PILL NAVIGATION TAB BAR ---
	var tab_shell := PanelContainer.new()
	tab_shell.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.075, 0.13, 0.86), Color(0.22, 0.34, 0.46, 0.55), 20, 8, 4, 1))
	vb.add_child(tab_shell)
	var tab_bar := HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 6)
	tab_shell.add_child(tab_bar)

	var tabs := [
		["inicio", "CENTRAL"],
		["plantilla", "PLANTILLA"],
		["fichajes", "FICHAJES"],
		["cantera", "CANTERA"],
		["seleccion", "SELECCIÓN"],
		["club", "OFICINA"],
		["competiciones", "COMPETICIONES"],
	]
	for t in tabs:
		var tb := Button.new()
		tb.text = str(t[1])
		tb.focus_mode = Control.FOCUS_NONE
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 32)
		tb.add_theme_font_size_override("font_size", 11)
		if current_tab == str(t[0]):
			UiTheme.style_primary_button(tb, cyan)
			tb.add_theme_color_override("font_color", Color(0.03, 0.07, 0.12))
		else:
			tb.flat = true
			tb.add_theme_color_override("font_color", Color(0.84, 0.90, 0.96))
		var tk := str(t[0])
		tb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			current_tab = tk
			status_toast = ""
			neg_player_id = ""
			_rebuild_screen()
		)
		tab_bar.add_child(tb)

	if not status_toast.is_empty():
		var toast := Label.new()
		toast.text = status_toast
		toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(toast, 13, UiTheme.COL_GOLD)
		vb.add_child(toast)

	var content := Control.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(content)

	if CareerManager.season_finished:
		var wrap := PanelContainer.new()
		wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		content.add_child(wrap)
		_build_season_summary_view(wrap)
		return

	if current_tab == "inicio":
		_build_tab_inicio(content)
	else:
		var wrap := PanelContainer.new()
		wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		wrap.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.045, 0.08, 0.14, 0.90), UiTheme.COL_BORDER, 12, 12, 10, 1))
		content.add_child(wrap)
		match current_tab:
			"plantilla": _build_tab_plantilla(wrap)
			"fichajes": _build_tab_fichajes(wrap)
			"cantera": _build_tab_cantera(wrap)
			"seleccion": _build_tab_seleccion(wrap)
			"club": _build_tab_club(wrap)
			"competiciones": _build_tab_competiciones(wrap)


func _build_tab_inicio(parent: Control) -> void:
	var root_h := HBoxContainer.new()
	root_h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_h.add_theme_constant_override("separation", 14)
	parent.add_child(root_h)

	var cyan := Color(0.24, 0.88, 0.96)
	var gold := Color(0.96, 0.80, 0.34)
	var my_c := GameData.get_club(CareerManager.club_id)
	var lg := GameData.get_league(CareerManager.league_id)
	var lid_str := str(CareerManager.league_id)

	CareerManager.sort_standings()
	var table: Array = CareerManager.standings

	# --- LEFT COLUMN: PRÓXIMO PARTIDO Hero Card + 2x2 Action Buttons ---
	var left_v := VBoxContainer.new()
	left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_v.size_flags_stretch_ratio = 1.08
	left_v.add_theme_constant_override("separation", 12)
	root_h.add_child(left_v)

	var fx := CareerManager.get_next_fixture()
	var comp_str := str(fx.get("comp", str(lg.get("name", "Liga")))) if not fx.is_empty() else str(lg.get("name", "Liga"))
	var opp := GameData.get_club(str(fx.get("opponent_id", ""))) if not fx.is_empty() else {}
	var is_home := bool(fx.get("is_home", true)) if not fx.is_empty() else true
	var venue_name := str(my_c.get("stadium", "Estadio")) if is_home else str(opp.get("stadium", "Estadio"))
	var weather_txt := str(fx.get("weather", "soleado")).capitalize() if not fx.is_empty() else "Despejado"

	# Next Match Card with stadium backdrop & glowing cyan border
	var match_card := PanelContainer.new()
	match_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	match_card.size_flags_stretch_ratio = 1.65
	match_card.clip_contents = true
	match_card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.08, 0.14, 0.92), cyan, 14, 0, 0, 2, true))
	left_v.add_child(match_card)

	var mc_bg := TextureRect.new()
	mc_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mc_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/ui/menu_stadium_night.jpg"):
		mc_bg.texture = load("res://assets/ui/menu_stadium_night.jpg")
	match_card.add_child(mc_bg)

	var mc_scrim := ColorRect.new()
	mc_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc_scrim.color = Color(0.02, 0.05, 0.10, 0.56)
	match_card.add_child(mc_scrim)

	var mc_pad := MarginContainer.new()
	mc_pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc_pad.add_theme_constant_override("margin_left", 16)
	mc_pad.add_theme_constant_override("margin_right", 16)
	mc_pad.add_theme_constant_override("margin_top", 10)
	mc_pad.add_theme_constant_override("margin_bottom", 10)
	match_card.add_child(mc_pad)

	var mc_v := VBoxContainer.new()
	mc_v.add_theme_constant_override("separation", 8)
	mc_pad.add_child(mc_v)

	# Card header: gold PRÓXIMO PARTIDO pill + official competition logo
	var mc_hdr := HBoxContainer.new()
	mc_v.add_child(mc_hdr)
	var badge_p := PanelContainer.new()
	badge_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(gold, gold, 6, 12, 4, 0))
	mc_hdr.add_child(badge_p)
	var bp_lbl := Label.new()
	bp_lbl.text = "PRÓXIMO PARTIDO"
	UiTheme.style_heading(bp_lbl, 11, Color(0.05, 0.07, 0.12))
	badge_p.add_child(bp_lbl)

	var msp := Control.new()
	msp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mc_hdr.add_child(msp)

	var c_lbl := Label.new()
	c_lbl.text = comp_str.to_upper()
	UiTheme.style_heading(c_lbl, 12, Color.WHITE)
	mc_hdr.add_child(c_lbl)
	var logo_p := _local_comp_logo_path(comp_str, lid_str)
	if not logo_p.is_empty():
		mc_hdr.add_child(_local_make_comp_logo(logo_p, 44))

	# Crests VS Row
	var vs_row := HBoxContainer.new()
	vs_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vs_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vs_row.add_theme_constant_override("separation", 24)
	mc_v.add_child(vs_row)

	if not fx.is_empty():
		var h_box := VBoxContainer.new()
		h_box.alignment = BoxContainer.ALIGNMENT_CENTER
		h_box.add_theme_constant_override("separation", 6)
		h_box.add_child(UiTheme.create_club_badge(my_c, 82))
		var h_nm := Label.new()
		h_nm.text = str(my_c.get("name", "Local")).to_upper()
		h_nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(h_nm, 13, Color.WHITE)
		UiTheme.add_text_outline(h_nm, 2)
		h_box.add_child(h_nm)
		vs_row.add_child(h_box)

		var vs_lbl := Label.new()
		vs_lbl.text = "VS"
		UiTheme.style_heading(vs_lbl, 24, cyan)
		UiTheme.add_text_outline(vs_lbl, 2)
		vs_row.add_child(vs_lbl)

		var a_box := VBoxContainer.new()
		a_box.alignment = BoxContainer.ALIGNMENT_CENTER
		a_box.add_theme_constant_override("separation", 6)
		a_box.add_child(UiTheme.create_club_badge(opp, 82))
		var a_nm := Label.new()
		a_nm.text = str(opp.get("name", "Rival")).to_upper()
		a_nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(a_nm, 13, Color.WHITE)
		UiTheme.add_text_outline(a_nm, 2)
		a_box.add_child(a_nm)
		vs_row.add_child(a_box)
	else:
		var empty_l := Label.new()
		empty_l.text = "No hay más partidos pendientes en esta temporada."
		UiTheme.style_heading(empty_l, 15, gold)
		vs_row.add_child(empty_l)

	# Bottom stadium & weather bar
	var mc_foot := HBoxContainer.new()
	mc_v.add_child(mc_foot)
	var st_lbl := Label.new()
	st_lbl.text = "🏟 %s  •  %s" % [venue_name, "LOCAL" if is_home else "VISITANTE"]
	st_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.style_heading(st_lbl, 11, Color(0.90, 0.94, 0.98))
	mc_foot.add_child(st_lbl)
	var w_lbl := Label.new()
	w_lbl.text = "☀ %s" % weather_txt
	UiTheme.style_heading(w_lbl, 11, gold)
	mc_foot.add_child(w_lbl)

	# 2x2 Action Buttons Grid
	var act_grid := GridContainer.new()
	act_grid.columns = 2
	act_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	act_grid.size_flags_stretch_ratio = 0.95
	act_grid.add_theme_constant_override("h_separation", 10)
	act_grid.add_theme_constant_override("v_separation", 10)
	left_v.add_child(act_grid)

	var b_play := Button.new()
	b_play.text = "▶  JUGAR PARTIDO"
	b_play.focus_mode = Control.FOCUS_NONE
	b_play.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_play.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b_play.add_theme_stylebox_override("normal", UiTheme.make_panel_style(cyan.lerp(gold, 0.35), Color.WHITE, 10, 12, 10, 1, true))
	b_play.add_theme_stylebox_override("hover", UiTheme.make_panel_style(cyan.lerp(gold, 0.45), Color.WHITE, 10, 12, 10, 2, true))
	b_play.add_theme_color_override("font_color", Color(0.03, 0.06, 0.12))
	b_play.disabled = fx.is_empty()
	b_play.pressed.connect(func() -> void:
		if fx.is_empty():
			return
		AudioManager.play_sfx("confirm")
		GameData.match_config = {
			"mode": "career",
			"home_id": CareerManager.club_id,
			"away_id": str(fx.get("opponent_id", "")),
			"weather": str(fx.get("weather", "soleado")),
			"duration_sec": float(GameData.user_settings.get("duration_sec", 120.0)),
			"difficulty": str(GameData.user_settings.get("difficulty", "aficionado")),
			"control_mode": "jugador",
			"competition": comp_str,
			"drill_type": "target_shot",
			"start_home_score": 0,
			"start_away_score": 0,
			"start_minute": 0,
			"comeback_title": "",
		}
		get_tree().change_scene_to_file("res://scenes/match_3d.tscn")
	)
	act_grid.add_child(b_play)

	var b_sim := Button.new()
	b_sim.text = "⏩  SIMULAR PARTIDO"
	b_sim.focus_mode = Control.FOCUS_NONE
	b_sim.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_sim.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b_sim.add_theme_stylebox_override("normal", UiTheme.make_panel_style(Color(0.07, 0.11, 0.17, 0.94), Color(0.26, 0.36, 0.48, 0.7), 10, 12, 10, 1))
	b_sim.disabled = fx.is_empty()
	b_sim.pressed.connect(func() -> void:
		if fx.is_empty():
			return
		AudioManager.play_sfx("confirm")
		var res := CareerManager.simulate_next_match()
		if not res.is_empty():
			status_toast = "Resultado: %d - %d vs %s (+€%.1fM)" % [int(res["gf"]), int(res["ga"]), str(res["opponent"]), float(res["income"])]
		_rebuild_screen()
	)
	act_grid.add_child(b_sim)

	var b_sq := Button.new()
	b_sq.text = "👥  PLANTILLA"
	b_sq.focus_mode = Control.FOCUS_NONE
	b_sq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_sq.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b_sq.add_theme_stylebox_override("normal", UiTheme.make_panel_style(Color(0.07, 0.11, 0.17, 0.94), Color(0.26, 0.36, 0.48, 0.7), 10, 12, 10, 1))
	b_sq.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		current_tab = "plantilla"
		_rebuild_screen()
	)
	act_grid.add_child(b_sq)

	var b_cfg := Button.new()
	b_cfg.text = "⚙  CONFIGURACIÓN"
	b_cfg.focus_mode = Control.FOCUS_NONE
	b_cfg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_cfg.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b_cfg.add_theme_stylebox_override("normal", UiTheme.make_panel_style(Color(0.07, 0.11, 0.17, 0.94), Color(0.26, 0.36, 0.48, 0.7), 10, 12, 10, 1))
	b_cfg.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		SettingsOverlayScript.open(self)
	)
	act_grid.add_child(b_cfg)

	# --- RIGHT COLUMN: CORREO Y MENSAJES + NOTICIAS + (CLASIFICACIÓN | ESTADO PLANTILLA) ---
	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.size_flags_stretch_ratio = 0.95
	right_v.add_theme_constant_override("separation", 10)
	root_h.add_child(right_v)

	# Card 1: CORREO Y MENSAJES (Board Objectives & Inbox)
	var mail_c := PanelContainer.new()
	mail_c.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.10, 0.16, 0.90), Color(0.24, 0.36, 0.48, 0.65), 12, 14, 10, 1))
	right_v.add_child(mail_c)
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 5)
	mail_c.add_child(mv)
	var mt := Label.new()
	mt.text = "CORREO Y MENSAJES"
	UiTheme.style_heading(mt, 12, Color.WHITE)
	mv.add_child(mt)
	if CareerManager.board_objectives.is_empty():
		var om := Label.new()
		om.text = "📋 Directiva: Pelear por el título de %s" % str(lg.get("name", "Liga"))
		om.add_theme_font_size_override("font_size", 11)
		om.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
		mv.add_child(om)
	else:
		for bo in CareerManager.board_objectives.slice(0, 2):
			var done := bool(bo.get("done", false))
			var ol := Label.new()
			ol.text = "%s %s (+€%.1fM)" % ["✅" if done else "📩", str(bo.get("label", "Objetivo")), float(bo.get("reward", 0.0))]
			ol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ol.add_theme_font_size_override("font_size", 11)
			ol.add_theme_color_override("font_color", UiTheme.COL_ACCENT if done else Color(0.86, 0.91, 0.96))
			mv.add_child(ol)

	# National Team Call-up: active flag OR random official invitation letter (Aceptar / Rechazar)
	var nt_row := HBoxContainer.new()
	nt_row.add_theme_constant_override("separation", 6)
	mv.add_child(nt_row)
	var cur_nt_id := _safe_nt_id()
	if not cur_nt_id.is_empty() and GameData.clubs.has(cur_nt_id):
		var nt_c := GameData.get_club(cur_nt_id)
		nt_row.add_child(NTDataScript.get_flag_badge(nt_c, 28))
		var nt_comp := _safe_nt_comp()
		var nt_lbl := Label.new()
		nt_lbl.text = "%s (%s) • %s" % [str(nt_c.get("name", "")), str(nt_c.get("confederation", "")), nt_comp]
		nt_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nt_lbl.add_theme_font_size_override("font_size", 11)
		nt_lbl.add_theme_color_override("font_color", gold)
		nt_row.add_child(nt_lbl)
		var b_nt_play := Button.new()
		b_nt_play.text = "▶ Jugar"
		b_nt_play.focus_mode = Control.FOCUS_NONE
		b_nt_play.custom_minimum_size = Vector2(74, 26)
		b_nt_play.add_theme_font_size_override("font_size", 10)
		UiTheme.style_primary_button(b_nt_play, gold)
		b_nt_play.add_theme_color_override("font_color", Color(0.05, 0.07, 0.12))
		b_nt_play.pressed.connect(func() -> void:
			AudioManager.play_sfx("confirm")
			var rival_id := _safe_nt_rival()
			GameData.match_config = {
				"mode": "exhibition",
				"home_id": cur_nt_id,
				"away_id": rival_id,
				"weather": "soleado",
				"duration_sec": float(GameData.user_settings.get("duration_sec", 120.0)),
				"difficulty": str(GameData.user_settings.get("difficulty", "aficionado")),
				"control_mode": "jugador",
				"competition": nt_comp,
				"drill_type": "target_shot",
				"start_home_score": 0,
				"start_away_score": 0,
				"start_minute": 0,
				"comeback_title": "",
			}
			get_tree().change_scene_to_file("res://scenes/match_3d.tscn")
		)
		nt_row.add_child(b_nt_play)
	else:
		var offer_id := _ensure_random_nt_offer()
		if not offer_id.is_empty() and GameData.clubs.has(offer_id):
			var off_c := GameData.get_club(offer_id)
			var off_comp := "Copa del Mundo" if (CareerManager.season % 2) == 0 else str(off_c.get("continental_comp", "Copa del Mundo"))
			nt_row.add_child(NTDataScript.get_flag_badge(off_c, 26))
			var olbl := Label.new()
			olbl.text = "📩 Carta: %s (%s) — %s" % [str(off_c.get("name", "")), str(off_c.get("confederation", "")), off_comp]
			olbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			olbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			olbl.add_theme_font_size_override("font_size", 10)
			olbl.add_theme_color_override("font_color", cyan)
			nt_row.add_child(olbl)
			var b_acc := Button.new()
			b_acc.text = "✓"
			b_acc.focus_mode = Control.FOCUS_NONE
			b_acc.custom_minimum_size = Vector2(30, 26)
			UiTheme.style_primary_button(b_acc, UiTheme.COL_ACCENT)
			b_acc.pressed.connect(func() -> void:
				AudioManager.play_sfx("confirm")
				_safe_accept_nt(offer_id)
				status_toast = "🌍 ¡Ahora diriges a la Selección de %s!" % str(off_c.get("name", ""))
				_rebuild_screen()
			)
			nt_row.add_child(b_acc)
			var b_dec := Button.new()
			b_dec.text = "✕"
			b_dec.focus_mode = Control.FOCUS_NONE
			b_dec.custom_minimum_size = Vector2(30, 26)
			b_dec.pressed.connect(func() -> void:
				AudioManager.play_sfx("click")
				_reject_nt_offer()
				status_toast = "Has rechazado la oferta de %s." % str(off_c.get("name", ""))
				_rebuild_screen()
			)
			nt_row.add_child(b_dec)
		else:
			var wait_l := Label.new()
			wait_l.text = "📭 Sin cartas de selección pendientes esta jornada."
			wait_l.add_theme_font_size_override("font_size", 10)
			wait_l.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
			nt_row.add_child(wait_l)

	# Card 2: NOTICIAS
	var news_c := PanelContainer.new()
	news_c.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.10, 0.16, 0.90), Color(0.24, 0.36, 0.48, 0.65), 12, 14, 10, 1))
	right_v.add_child(news_c)
	var nv := VBoxContainer.new()
	nv.add_theme_constant_override("separation", 4)
	news_c.add_child(nv)
	var nt := Label.new()
	nt.text = "NOTICIAS"
	UiTheme.style_heading(nt, 11, cyan)
	nv.add_child(nt)
	var nh := Label.new()
	nh.text = "PREVIA JORNADA %d: %s LISTO PARA GANAR" % [mini(CareerManager.matchday, CareerManager.total_matchdays), str(my_c.get("short", "CLUB"))]
	nh.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.style_heading(nh, 14, Color.WHITE)
	nv.add_child(nh)
	var ns := Label.new()
	ns.text = str(CareerManager.news_feed[0]) if not CareerManager.news_feed.is_empty() else "El vestuario mantiene la concentración al máximo."
	ns.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ns.add_theme_font_size_override("font_size", 11)
	ns.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	nv.add_child(ns)

	# Bottom Split Row: CLASIFICACIÓN (Top 4 + button) | ESTADO DE LA PLANTILLA
	var bot_h := HBoxContainer.new()
	bot_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bot_h.add_theme_constant_override("separation", 10)
	right_v.add_child(bot_h)

	# Mini Standings Card
	var st_c := PanelContainer.new()
	st_c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_c.size_flags_stretch_ratio = 1.15
	st_c.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.10, 0.16, 0.90), Color(0.24, 0.36, 0.48, 0.65), 12, 12, 8, 1))
	bot_h.add_child(st_c)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 4)
	st_c.add_child(sv)
	var st_t := Label.new()
	st_t.text = "CLASIFICACIÓN %s" % str(lg.get("name", "LIGA")).to_upper().left(16)
	UiTheme.style_heading(st_t, 11, Color.WHITE)
	sv.add_child(st_t)

	for i in range(mini(4, table.size())):
		var row_d: Dictionary = table[i]
		var tc := GameData.get_club(str(row_d.get("club_id", "")))
		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 6)
		sv.add_child(rh)
		var r_pos := Label.new()
		r_pos.text = "%d" % (i + 1)
		r_pos.custom_minimum_size = Vector2(14, 0)
		UiTheme.style_mono(r_pos, 11, cyan if str(row_d.get("club_id", "")) == CareerManager.club_id else UiTheme.COL_TEXT_MUTED)
		rh.add_child(r_pos)
		rh.add_child(UiTheme.create_club_badge(tc, 18))
		var r_nm := Label.new()
		r_nm.text = str(tc.get("name", "")).left(14)
		r_nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r_nm.add_theme_font_size_override("font_size", 11)
		r_nm.add_theme_color_override("font_color", gold if str(row_d.get("club_id", "")) == CareerManager.club_id else Color.WHITE)
		rh.add_child(r_nm)
		var r_pts := Label.new()
		r_pts.text = "%d Pts" % int(row_d.get("pts", 0))
		UiTheme.style_mono(r_pts, 11, Color.WHITE)
		rh.add_child(r_pts)

	var b_tbl := Button.new()
	b_tbl.text = "Ver Tabla Completa"
	b_tbl.focus_mode = Control.FOCUS_NONE
	b_tbl.custom_minimum_size = Vector2(0, 26)
	b_tbl.add_theme_font_size_override("font_size", 10)
	UiTheme.style_primary_button(b_tbl, cyan)
	b_tbl.add_theme_color_override("font_color", Color(0.03, 0.06, 0.12))
	b_tbl.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		current_tab = "competiciones"
		_rebuild_screen()
	)
	sv.add_child(b_tbl)

	# Squad Status Card
	var sq_c := PanelContainer.new()
	sq_c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sq_c.size_flags_stretch_ratio = 0.85
	sq_c.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.10, 0.16, 0.90), Color(0.24, 0.36, 0.48, 0.65), 12, 12, 8, 1))
	bot_h.add_child(sq_c)
	var sqv := VBoxContainer.new()
	sqv.add_theme_constant_override("separation", 6)
	sq_c.add_child(sqv)
	var sq_t := Label.new()
	sq_t.text = "ESTADO PLANTILLA"
	UiTheme.style_heading(sq_t, 11, Color.WHITE)
	sqv.add_child(sq_t)

	for item_pair in [
		["OVR Equipo", str(CareerManager.get_team_ovr()), gold],
		["Moral", "%d%%" % CareerManager.morale, UiTheme.COL_ACCENT],
		["Química", "%d%%" % CareerManager.chemistry, cyan],
		["Formación", str(CareerManager.formation), Color.WHITE],
	]:
		var sh := HBoxContainer.new()
		sqv.add_child(sh)
		var sk := Label.new()
		sk.text = str(item_pair[0])
		sk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sk.add_theme_font_size_override("font_size", 11)
		sk.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
		sh.add_child(sk)
		var sv_l := Label.new()
		sv_l.text = str(item_pair[1])
		UiTheme.style_mono(sv_l, 11, item_pair[2])
		sh.add_child(sv_l)


func _build_tab_plantilla(parent: Control) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	parent.add_child(h)

	# Left: Tactical Board + Weekly Training
	var left_v := VBoxContainer.new()
	left_v.custom_minimum_size = Vector2(340, 0)
	left_v.add_theme_constant_override("separation", 8)
	h.add_child(left_v)

	var th := Label.new()
	th.text = "PIZARRA TÁCTICA Y ENTRENO"
	UiTheme.style_heading(th, 16, UiTheme.COL_GOLD)
	left_v.add_child(th)

	var f_row := GridContainer.new()
	f_row.columns = 3
	f_row.add_theme_constant_override("h_separation", 5)
	f_row.add_theme_constant_override("v_separation", 5)
	left_v.add_child(f_row)
	for fk in GameData.FORMATIONS.keys():
		var fb := Button.new()
		fb.text = str(fk)
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.add_theme_font_size_override("font_size", 12)
		if CareerManager.formation == str(fk):
			UiTheme.style_primary_button(fb, UiTheme.COL_ACCENT)
		var f_copy := str(fk)
		fb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			CareerManager.formation = f_copy
			CareerManager.save_now()
			_rebuild_screen()
		)
		f_row.add_child(fb)

	var btn_best_xi := Button.new()
	btn_best_xi.text = "⚡ Mejor XI Automático"
	btn_best_xi.custom_minimum_size = Vector2(0, 34)
	UiTheme.style_primary_button(btn_best_xi, UiTheme.COL_GOLD)
	btn_best_xi.pressed.connect(func() -> void:
		status_toast = CareerManager.auto_pick_best_xi()
		AudioManager.play_sfx("confirm")
		_rebuild_screen()
	)
	left_v.add_child(btn_best_xi)

	var extra_row := HBoxContainer.new()
	extra_row.add_theme_constant_override("separation", 6)
	left_v.add_child(extra_row)

	var btn_cantera := Button.new()
	btn_cantera.text = "🌱 Cantera (+Juvenil)"
	btn_cantera.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_cantera.custom_minimum_size = Vector2(0, 34)
	btn_cantera.pressed.connect(func() -> void:
		var kid: Dictionary = CareerExtrasScript.scout_youth_prospect(CareerManager.season * 10 + CareerManager.matchday + CareerManager.squad.size())
		CareerManager.squad.append(kid)
		CareerManager.save_now()
		CareerExtrasScript.backup_career_slot(CareerManager)
		status_toast = "🌱 Promovido de Cantera: %s (%s, %d años, POT %d)" % [str(kid["name"]), str(kid["pos"]), int(kid["age"]), int(kid["pot"])]
		AudioManager.play_sfx("confirm")
		_rebuild_screen()
	)
	extra_row.add_child(btn_cantera)

	var btn_awards := Button.new()
	btn_awards.text = "🏅 Premios DT"
	btn_awards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_awards.custom_minimum_size = Vector2(0, 34)
	btn_awards.pressed.connect(func() -> void:
		var st_m := ShopDataScript.load_state()
		var my_p := int(CareerManager.get_club_position()) if CareerManager.has_method("get_club_position") else 1
		var aw := CareerExtrasScript.compute_season_awards(CareerManager.squad, str(st_m.get("manager_name", "DT")), str(GameData.get_club(CareerManager.club_id).get("name", "Club")), my_p)
		status_toast = "🏅 Balón: %s | Bota: %s | Guante: %s | Mejor DT: %s" % [str(aw["ballon_dor"]), str(aw["golden_boot"]), str(aw["golden_glove"]), str(aw["best_manager"])]
		AudioManager.play_sfx("click")
		_rebuild_screen()
	)
	extra_row.add_child(btn_awards)

	var btn_backup := Button.new()
	btn_backup.text = "💾 Respaldo"
	btn_backup.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_backup.custom_minimum_size = Vector2(0, 34)
	btn_backup.pressed.connect(func() -> void:
		CareerExtrasScript.backup_career_slot(CareerManager)
		var slot_idx := int(CareerManager.get("active_slot"))
		status_toast = "💾 Respaldo guardado correctamente (ranura %d)." % (slot_idx + 1)
		AudioManager.play_sfx("click")
		_rebuild_screen()
	)
	extra_row.add_child(btn_backup)

	# Tactical Style Selector (persisted & applied in 3D matches)
	var cur_style := str(GameData.user_settings.get("career_tactic_style", "balanced"))
	var st_row := HBoxContainer.new()
	st_row.add_theme_constant_override("separation", 4)
	left_v.add_child(st_row)
	for sp_t in [["balanced", "Equil."], ["possession", "Posesión"], ["counter", "Contra"], ["high_press", "Presión"], ["park_bus", "Defens."]]:
		var sb_t := Button.new()
		sb_t.text = str(sp_t[1])
		sb_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb_t.add_theme_font_size_override("font_size", 10)
		var sk_c := str(sp_t[0])
		if cur_style == sk_c:
			UiTheme.style_primary_button(sb_t, UiTheme.COL_INFO)
		sb_t.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			GameData.user_settings["career_tactic_style"] = sk_c
			ShopDataScript.save_user_settings(GameData.user_settings)
			status_toast = "Estilo táctico actualizado: %s" % str(sp_t[1])
			_rebuild_screen()
		)
		st_row.add_child(sb_t)

	# Dressing Room Actions: Team Talk & Physio Recovery
	var ex_data := ShopDataScript.get_career_match_extras(CareerManager.active_slot)
	var talk_done := int(ex_data.get("last_talk_md", -1)) == CareerManager.matchday and int(ex_data.get("last_talk_s", -1)) == CareerManager.season
	var boost_done := int(ex_data.get("last_boost_md", -1)) == CareerManager.matchday and int(ex_data.get("last_boost_s", -1)) == CareerManager.season

	var mgmt_row := HBoxContainer.new()
	mgmt_row.add_theme_constant_override("separation", 6)
	left_v.add_child(mgmt_row)

	var btn_talk := Button.new()
	btn_talk.text = "🗣 Charla OK" if talk_done else "🗣 Charla (+Confianza)"
	btn_talk.disabled = talk_done
	btn_talk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_talk.custom_minimum_size = Vector2(0, 32)
	btn_talk.add_theme_font_size_override("font_size", 11)
	if not talk_done:
		UiTheme.style_primary_button(btn_talk, UiTheme.COL_ACCENT)
	btn_talk.pressed.connect(func() -> void:
		CareerManager.morale = clampi(CareerManager.morale + 6, 0, 100)
		for p_m in CareerManager.squad:
			p_m["morale"] = clampi(int(p_m.get("morale", 75)) + 7, 30, 99)
		CareerManager.save_now()
		var d_ex := ShopDataScript.get_career_match_extras(CareerManager.active_slot)
		d_ex["last_talk_md"] = CareerManager.matchday
		d_ex["last_talk_s"] = CareerManager.season
		ShopDataScript.save_career_match_extras(CareerManager.active_slot, d_ex)
		status_toast = "🗣 Gran charla de vestuario: Confianza +6%% y moral del plantel al alza."
		AudioManager.play_sfx("confirm")
		_rebuild_screen()
	)
	mgmt_row.add_child(btn_talk)

	var btn_physio := Button.new()
	btn_physio.text = "🏥 Fisio (€0.6M)"
	btn_physio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_physio.custom_minimum_size = Vector2(0, 32)
	btn_physio.add_theme_font_size_override("font_size", 11)
	btn_physio.pressed.connect(func() -> void:
		if CareerManager.budget < 0.6:
			status_toast = "Presupuesto insuficiente (€0.6M requeridos para fisioterapia)."
			AudioManager.play_sfx("click")
		else:
			CareerManager.budget = maxf(0.0, CareerManager.budget - 0.6)
			var healed := 0
			for p_h in CareerManager.squad:
				var inj := int(p_h.get("injured_weeks", 0))
				if inj > 0:
					p_h["injured_weeks"] = maxi(0, inj - 1)
					healed += 1
				p_h["morale"] = clampi(int(p_h.get("morale", 75)) + 4, 30, 99)
			CareerManager.save_now()
			status_toast = "🏥 Sesión médica completada (%d lesionados acelerados + recuperación física)." % healed
			AudioManager.play_sfx("confirm")
		_rebuild_screen()
	)
	mgmt_row.add_child(btn_physio)

	# Weekly Training Bar
	var tr_lbl := Label.new()
	tr_lbl.text = "Entrenamiento Semanal (Nv. %d):" % CareerManager.training_level
	UiTheme.style_heading(tr_lbl, 13, UiTheme.COL_INFO)
	left_v.add_child(tr_lbl)

	var tr_row := HBoxContainer.new()
	tr_row.add_theme_constant_override("separation", 5)
	left_v.add_child(tr_row)
	for focus_pair in [["definicion", "DEL"], ["pase", "MED"], ["defensa", "DEF"], ["porteria", "POR"]]:
		var tb := Button.new()
		tb.text = str(focus_pair[1])
		tb.disabled = CareerManager.trained_this_week
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var fk_c := str(focus_pair[0])
		tb.pressed.connect(func() -> void:
			var r := CareerManager.run_weekly_training(fk_c)
			status_toast = str(r["msg"])
			AudioManager.play_sfx("confirm" if bool(r["ok"]) else "click")
			_rebuild_screen()
		)
		tr_row.add_child(tb)

	var board := TacticalBoardDraw.new()
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.formation_key = CareerManager.formation
	left_v.add_child(board)

	# Right: Filter/Sort Bar + Squad List with TM Values & Individual +1 OVR Training
	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 6)
	h.add_child(right_v)

	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 5)
	right_v.add_child(filter_row)
	for pf in ["TODOS", "POR", "DEF", "MED", "DEL"]:
		var pfb := Button.new()
		pfb.text = pf
		pfb.add_theme_font_size_override("font_size", 11)
		pfb.custom_minimum_size = Vector2(46, 28)
		if squad_pos_filter == pf:
			UiTheme.style_primary_button(pfb, UiTheme.COL_ACCENT)
		var pf_c := str(pf)
		pfb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			squad_pos_filter = pf_c
			_rebuild_screen()
		)
		filter_row.add_child(pfb)
	var fsp := Control.new()
	fsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_row.add_child(fsp)
	for sm_pair in [["ovr", "OVR↓"], ["value", "TM↓"], ["age", "Edad↑"], ["pos", "Pos"]]:
		var smb := Button.new()
		smb.text = str(sm_pair[1])
		smb.add_theme_font_size_override("font_size", 11)
		smb.custom_minimum_size = Vector2(48, 28)
		if squad_sort_mode == str(sm_pair[0]):
			UiTheme.style_primary_button(smb, UiTheme.COL_GOLD)
		var sm_c := str(sm_pair[0])
		smb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			squad_sort_mode = sm_c
			_rebuild_screen()
		)
		filter_row.add_child(smb)

	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_v.add_child(sc)
	_register_touch_scroll(sc)
	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 6)
	sc.add_child(sv)

	var filtered_sq: Array[Dictionary] = []
	for p_raw in CareerManager.squad:
		if squad_pos_filter == "TODOS" or str(p_raw.get("pos", "")) == squad_pos_filter:
			filtered_sq.append(p_raw)
	filtered_sq.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if squad_sort_mode == "age":
			return int(a.get("age", 25)) < int(b.get("age", 25))
		elif squad_sort_mode == "value":
			return ShopDataScript.estimate_transfermarkt_value(a) > ShopDataScript.estimate_transfermarkt_value(b)
		elif squad_sort_mode == "pos":
			var ord_map := {"POR": 0, "DEF": 1, "MED": 2, "DEL": 3}
			var pa := int(ord_map.get(str(a.get("pos", "MED")), 2))
			var pb := int(ord_map.get(str(b.get("pos", "MED")), 2))
			if pa != pb:
				return pa < pb
			return int(a.get("ovr", 70)) > int(b.get("ovr", 70))
		return int(a.get("ovr", 70)) > int(b.get("ovr", 70))
	)

	for p in filtered_sq:
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.08, 0.13, 0.22, 0.92), UiTheme.COL_BORDER, 8, 10, 5, 1))
		sv.add_child(row)
		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 7)
		row.add_child(rh)

		var pos_l := Label.new()
		pos_l.text = str(p["pos"])
		pos_l.custom_minimum_size = Vector2(38, 0)
		UiTheme.style_heading(pos_l, 12, UiTheme.COL_ACCENT)
		rh.add_child(pos_l)

		var extra_tag := ""
		if int(p.get("injured_weeks", 0)) > 0:
			extra_tag += " [🏥 %dj]" % int(p["injured_weeks"])
		var ban_g := maxi(int(p.get("suspended_matches", 0)), ShopDataScript.get_suspension_games(CareerManager.active_slot, str(p["name"])))
		if ban_g > 0:
			extra_tag += " [🟥 Sanc. %dp]" % ban_g
		else:
			var y_acc := int(ex_data.get("yellows", {}).get(str(p["name"]), 0))
			if y_acc > 0:
				extra_tag += " [🟨 %d/3]" % y_acc
		if str(p.get("contract_type", "permanent")) == "loan":
			extra_tag += " [Cedido]"

		var form_score := (int(p.get("morale", 75)) - 60) + int(p.get("goals", 0)) * 5 - int(p.get("injured_weeks", 0)) * 20
		var form_l := Label.new()
		if form_score >= 22:
			form_l.text = "▲"
			form_l.add_theme_color_override("font_color", Color(0.14, 0.90, 0.48))
		elif form_score >= 8:
			form_l.text = "▬"
			form_l.add_theme_color_override("font_color", Color(0.96, 0.80, 0.22))
		else:
			form_l.text = "▼"
			form_l.add_theme_color_override("font_color", Color(0.95, 0.30, 0.28))
		form_l.custom_minimum_size = Vector2(16, 0)
		form_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rh.add_child(form_l)

		var name_l := Label.new()
		name_l.text = "%s (%d)%s" % [str(p["name"]), int(p["age"]), extra_tag]
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_l.add_theme_font_size_override("font_size", 12)
		rh.add_child(name_l)

		var tm_v := ShopDataScript.estimate_transfermarkt_value(p)
		var ovr_l := Label.new()
		ovr_l.text = "%d/%d • %s" % [int(p["ovr"]), int(p["pot"]), ShopDataScript.format_market_value(tm_v)]
		UiTheme.style_mono(ovr_l, 11, UiTheme.COL_GOLD)
		rh.add_child(ovr_l)

		var pid := str(p["id"])
		var can_boost := not boost_done and int(p.get("ovr", 70)) < int(p.get("pot", 70)) and CareerManager.budget >= 1.8
		var b_tr := Button.new()
		b_tr.text = "+1"
		b_tr.tooltip_text = "Entrenamiento individual (+1 OVR por €1.8M, 1x/jornada)"
		b_tr.custom_minimum_size = Vector2(36, 28)
		b_tr.add_theme_font_size_override("font_size", 11)
		b_tr.disabled = not can_boost
		if can_boost:
			UiTheme.style_primary_button(b_tr, UiTheme.COL_INFO)
		b_tr.pressed.connect(func() -> void:
			for sp_u in CareerManager.squad:
				if str(sp_u.get("id", "")) == pid:
					sp_u["ovr"] = mini(int(sp_u.get("pot", 99)), int(sp_u.get("ovr", 70)) + 1)
					CareerManager.budget = maxf(0.0, CareerManager.budget - 1.8)
					CareerManager.save_now()
					var d_b := ShopDataScript.get_career_match_extras(CareerManager.active_slot)
					d_b["last_boost_md"] = CareerManager.matchday
					d_b["last_boost_s"] = CareerManager.season
					ShopDataScript.save_career_match_extras(CareerManager.active_slot, d_b)
					status_toast = "🏋 %s subió a OVR %d (+1 entrenamiento individual)." % [str(sp_u["name"]), int(sp_u["ovr"])]
					AudioManager.play_sfx("confirm")
					break
			_rebuild_screen()
		)
		rh.add_child(b_tr)

		var b_st := Button.new()
		b_st.text = "Titular" if bool(p.get("starter", false)) else "Sup."
		b_st.custom_minimum_size = Vector2(64, 28)
		b_st.add_theme_font_size_override("font_size", 11)
		if bool(p.get("starter", false)):
			UiTheme.style_primary_button(b_st, UiTheme.COL_ACCENT)
		b_st.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			CareerManager.toggle_starter(pid)
			_rebuild_screen()
		)
		rh.add_child(b_st)

		var b_sell := Button.new()
		b_sell.text = "Vender"
		b_sell.custom_minimum_size = Vector2(62, 28)
		b_sell.add_theme_font_size_override("font_size", 11)
		b_sell.pressed.connect(func() -> void:
			var r := CareerManager.sell_player(pid)
			status_toast = str(r["msg"])
			AudioManager.play_sfx("confirm" if bool(r["ok"]) else "click")
			_rebuild_screen()
		)
		rh.add_child(b_sell)


func _build_tab_fichajes(parent: Control) -> void:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	parent.add_child(vb)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	vb.add_child(top)
	for st in [["mercado", "Mercado y Negociaciones"], ["rumores", "Noticias y Rumores"]]:
		var b := Button.new()
		b.text = str(st[1])
		if fichajes_subtab == str(st[0]):
			UiTheme.style_primary_button(b, UiTheme.COL_GOLD)
		var k := str(st[0])
		b.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			fichajes_subtab = k
			_rebuild_screen()
		)
		top.add_child(b)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)

	var b_ref := Button.new()
	b_ref.text = "Actualizar Mercado"
	b_ref.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		CareerManager.refresh_transfer_market()
		_rebuild_screen()
	)
	top.add_child(b_ref)

	if fichajes_subtab == "rumores":
		for r in CareerManager.transfer_rumors:
			var rp := PanelContainer.new()
			rp.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_INFO, UiTheme.COL_PANEL_LIGHT, 10, 14, 10))
			vb.add_child(rp)
			var rl := Label.new()
			rl.text = "📰  " + r
			rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			rp.add_child(rl)
		return

	# Filter & Search Toolbar (FC style)
	var filter_bar := HBoxContainer.new()
	filter_bar.add_theme_constant_override("separation", 6)
	vb.add_child(filter_bar)
	for pos_k in ["TODOS", "POR", "DEF", "MED", "DEL"]:
		var fb := Button.new()
		fb.text = pos_k
		fb.focus_mode = Control.FOCUS_NONE
		fb.custom_minimum_size = Vector2(62, 30)
		if fichajes_pos_filter == pos_k:
			UiTheme.style_primary_button(fb, UiTheme.COL_ACCENT)
			fb.add_theme_color_override("font_color", Color(0.03, 0.06, 0.12))
		var pk: String = str(pos_k)
		fb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			fichajes_pos_filter = pk
			_rebuild_screen()
		)
		filter_bar.add_child(fb)

	var srch := LineEdit.new()
	srch.placeholder_text = "🔎 Buscar jugador o club (todos los equipos)..."
	srch.text = fichajes_search
	srch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	srch.custom_minimum_size = Vector2(150, 32)
	srch.text_submitted.connect(func(new_t: String) -> void:
		fichajes_search = new_t.strip_edges()
		_rebuild_screen()
	)
	filter_bar.add_child(srch)

	var b_search := Button.new()
	b_search.text = "Buscar"
	b_search.focus_mode = Control.FOCUS_NONE
	b_search.custom_minimum_size = Vector2(68, 32)
	UiTheme.style_primary_button(b_search, UiTheme.COL_INFO)
	b_search.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		fichajes_search = srch.text.strip_edges()
		_rebuild_screen()
	)
	filter_bar.add_child(b_search)

	if not fichajes_search.is_empty():
		var b_clr := Button.new()
		b_clr.text = "×"
		b_clr.focus_mode = Control.FOCUS_NONE
		b_clr.custom_minimum_size = Vector2(32, 32)
		b_clr.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			fichajes_search = ""
			_rebuild_screen()
		)
		filter_bar.add_child(b_clr)

	var b_sort := Button.new()
	b_sort.text = "OVR ↓" if fichajes_sort == "ovr" else "Precio ↑"
	b_sort.focus_mode = Control.FOCUS_NONE
	b_sort.custom_minimum_size = Vector2(82, 32)
	b_sort.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		fichajes_sort = "price" if fichajes_sort == "ovr" else "ovr"
		_rebuild_screen()
	)
	filter_bar.add_child(b_sort)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(sc)
	_register_touch_scroll(sc)
	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 7)
	sc.add_child(sv)

	var filtered_market: Array[Dictionary] = []
	var seen_ids: Dictionary = {}
	var q_low := fichajes_search.to_lower()
	# Apply Transfermarkt realistic valuations to current market list
	for p_raw in CareerManager.transfer_market:
		var tm_v := ShopDataScript.estimate_transfermarkt_value(p_raw)
		if float(p_raw.get("value", 0.0)) < tm_v * 0.65 or float(p_raw.get("value", 0.0)) > tm_v * 1.65:
			p_raw["value"] = tm_v
			p_raw["asking_price"] = snappedf(tm_v * 1.08, 0.1)
			p_raw["release_clause"] = snappedf(tm_v * 1.40, 0.1)
			p_raw["loan_fee"] = snappedf(maxf(0.2, tm_v * 0.18), 0.1)
		var p_pos := str(p_raw.get("pos", ""))
		if fichajes_pos_filter != "TODOS" and p_pos != fichajes_pos_filter:
			continue
		if not q_low.is_empty():
			var hay := (str(p_raw.get("name", "")) + " " + str(p_raw.get("from_club_name", ""))).to_lower()
			if not hay.contains(q_low):
				continue
		filtered_market.append(p_raw)
		seen_ids[str(p_raw.get("id", ""))] = true

	# Global database search across ALL 209+ clubs whenever a search query is entered!
	if not q_low.is_empty():
		var owned_names: Dictionary = {}
		for sq_p in CareerManager.squad:
			owned_names[str(sq_p.get("name", "")).to_lower()] = true
		var found_global := 0
		for cid in GameData.clubs.keys():
			if cid == CareerManager.club_id or cid == "CUSTOM_00":
				continue
			var c_info: Dictionary = GameData.clubs[cid]
			var c_name := str(c_info.get("name", ""))
			var club_matches := c_name.to_lower().contains(q_low)
			var sq_list := GameData.generate_squad_for_club(cid, 0)
			for sp_raw in sq_list:
				var sp_name := str(sp_raw.get("name", ""))
				if not club_matches and not sp_name.to_lower().contains(q_low):
					continue
				if owned_names.has(sp_name.to_lower()):
					continue
				var sp_id := str(sp_raw.get("id", ""))
				if seen_ids.has(sp_id):
					continue
				var sp_pos := str(sp_raw.get("pos", ""))
				if fichajes_pos_filter != "TODOS" and sp_pos != fichajes_pos_filter:
					continue
				var p_copy: Dictionary = sp_raw.duplicate(true)
				var tm_val := ShopDataScript.estimate_transfermarkt_value(p_copy)
				p_copy["value"] = tm_val
				p_copy["asking_price"] = snappedf(tm_val * 1.12, 0.1)
				p_copy["release_clause"] = snappedf(tm_val * 1.45, 0.1)
				p_copy["loan_fee"] = snappedf(maxf(0.2, tm_val * 0.18), 0.1)
				p_copy["from_club_id"] = cid
				p_copy["from_club_name"] = c_name
				p_copy["from_flag"] = str(c_info.get("flag", ""))
				p_copy["_global_hit"] = true
				filtered_market.append(p_copy)
				seen_ids[sp_id] = true
				found_global += 1
				if found_global >= 35:
					break
			if found_global >= 35:
				break
	if fichajes_sort == "price":
		filtered_market.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a.get("asking_price", a.get("value", 0.0))) < float(b.get("asking_price", b.get("value", 0.0)))
		)
	else:
		filtered_market.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a.get("ovr", 0)) > int(b.get("ovr", 0))
		)

	if filtered_market.is_empty():
		var empty_l := Label.new()
		empty_l.text = "No se encontraron jugadores para '%s'." % fichajes_search if not fichajes_search.is_empty() else "No hay jugadores que coincidan con el filtro."
		empty_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(empty_l, 13, UiTheme.COL_TEXT_MUTED)
		sv.add_child(empty_l)
	elif not q_low.is_empty():
		var res_hdr := Label.new()
		res_hdr.text = "🌐 %d resultado(s) encontrados en todo el mundo (Valores Transfermarkt)" % filtered_market.size()
		UiTheme.style_heading(res_hdr, 11, UiTheme.COL_INFO)
		sv.add_child(res_hdr)

	for p in filtered_market:
		var pid := str(p["id"])
		var p_ovr := int(p["ovr"])
		var p_pos := str(p["pos"])
		var pos_col := Color(0.95, 0.62, 0.14) if p_pos == "POR" else (Color(0.24, 0.62, 0.98) if p_pos == "DEF" else (Color(0.20, 0.88, 0.56) if p_pos == "MED" else Color(0.96, 0.34, 0.36)))
		var ovr_col := Color(0.16, 0.92, 0.52) if p_ovr >= 80 else (UiTheme.COL_GOLD if p_ovr >= 75 else Color(0.76, 0.84, 0.94))
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.10, 0.18, 0.94), UiTheme.COL_ACCENT if pid == neg_player_id else pos_col.darkened(0.45), 10, 12, 8, 1))
		sv.add_child(row)
		var rv := VBoxContainer.new()
		rv.add_theme_constant_override("separation", 6)
		row.add_child(rv)

		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 10)
		rv.add_child(rh)

		var pos_badge := PanelContainer.new()
		pos_badge.add_theme_stylebox_override("panel", UiTheme.make_panel_style(pos_col.darkened(0.65), pos_col, 6, 8, 4, 1))
		var pos_l := Label.new()
		pos_l.text = p_pos
		pos_l.custom_minimum_size = Vector2(34, 0)
		pos_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(pos_l, 11, pos_col.lightened(0.25))
		pos_badge.add_child(pos_l)
		rh.add_child(pos_badge)

		var fl := TextureRect.new()
		fl.custom_minimum_size = Vector2(30, 20)
		fl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var fpath := str(p.get("from_flag", ""))
		if not fpath.is_empty() and ResourceLoader.exists(fpath):
			fl.texture = load(fpath)
		rh.add_child(fl)

		var info_v := VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 1)
		rh.add_child(info_v)
		var name_l := Label.new()
		name_l.text = str(p["name"])
		UiTheme.style_heading(name_l, 14, Color.WHITE)
		info_v.add_child(name_l)
		var sub_l := Label.new()
		sub_l.text = "%d años  •  %s  •  VM: %s" % [int(p["age"]), str(p.get("from_club_name", "Agente Libre")), ShopDataScript.format_market_value(float(p["value"]))]
		UiTheme.style_heading(sub_l, 10, UiTheme.COL_TEXT_MUTED)
		info_v.add_child(sub_l)

		var ovr_p := PanelContainer.new()
		ovr_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.03, 0.06, 0.12, 0.95), ovr_col, 7, 9, 4, 1))
		var ovr_l := Label.new()
		ovr_l.text = "%d" % p_ovr
		UiTheme.style_mono(ovr_l, 14, ovr_col)
		ovr_p.add_child(ovr_l)
		rh.add_child(ovr_p)

		var asking := float(p.get("asking_price", p["value"]))
		var clause := float(p.get("release_clause", float(p["value"]) * 1.40))
		var loan_f := float(p.get("loan_fee", float(p["value"]) * 0.18))
		var stats := Label.new()
		stats.text = ShopDataScript.format_market_value(asking)
		stats.custom_minimum_size = Vector2(72, 0)
		stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		UiTheme.style_mono(stats, 13, UiTheme.COL_GOLD)
		rh.add_child(stats)

		var b_neg := Button.new()
		b_neg.text = "Cerrar" if pid == neg_player_id else "Negociar"
		b_neg.focus_mode = Control.FOCUS_NONE
		b_neg.custom_minimum_size = Vector2(92, 34)
		UiTheme.style_primary_button(b_neg, UiTheme.COL_GOLD if pid == neg_player_id else UiTheme.COL_ACCENT)
		var p_ref: Dictionary = p
		b_neg.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			if neg_player_id != pid and bool(p_ref.get("_global_hit", false)):
				var already := false
				for em in CareerManager.transfer_market:
					if str(em.get("id", "")) == pid:
						already = true
						break
				if not already:
					var ins := p_ref.duplicate(true)
					ins.erase("_global_hit")
					CareerManager.transfer_market.append(ins)
			neg_player_id = "" if neg_player_id == pid else pid
			neg_offer_val = snappedf(asking * 0.90, 0.1)
			_rebuild_screen()
		)
		rh.add_child(b_neg)

		# Expanded FC 27-style Interactive Negotiation Room
		if pid == neg_player_id:
			var neg_card := PanelContainer.new()
			neg_card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.08, 0.14, 0.96), UiTheme.COL_ACCENT, 10, 14, 12, 1))
			rv.add_child(neg_card)
			var nvb := VBoxContainer.new()
			nvb.add_theme_constant_override("separation", 8)
			neg_card.add_child(nvb)

			var ratio := clampf(neg_offer_val / maxf(0.1, asking), 0.0, 1.5)
			var chance_pct := int(clampf((ratio - 0.72) / 0.30 * 100.0, 5.0, 99.0))
			var mood_txt := "MOLESTOS" if ratio < 0.80 else ("EXIGENTES" if ratio < 0.92 else ("ABIERTOS" if ratio < 1.02 else "TRATO CASI HECHO"))
			var mood_col := UiTheme.COL_DANGER if ratio < 0.80 else (UiTheme.COL_GOLD if ratio < 0.92 else UiTheme.COL_ACCENT)

			var top_n := HBoxContainer.new()
			top_n.add_theme_constant_override("separation", 10)
			nvb.add_child(top_n)
			var nt := Label.new()
			nt.text = "🤝 SALA DE NEGOCIACIÓN — %s" % str(p.get("from_club_name", "Club")).to_upper()
			nt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UiTheme.style_heading(nt, 13, UiTheme.COL_INFO)
			top_n.add_child(nt)

			var m_lbl := Label.new()
			m_lbl.text = "%s  •  Prob: %d%%" % [mood_txt, chance_pct]
			UiTheme.style_mono(m_lbl, 12, mood_col)
			top_n.add_child(m_lbl)

			var prob_pb := ProgressBar.new()
			prob_pb.min_value = 0.0
			prob_pb.max_value = 100.0
			prob_pb.value = float(chance_pct)
			prob_pb.show_percentage = false
			prob_pb.custom_minimum_size = Vector2(0, 8)
			prob_pb.modulate = mood_col
			nvb.add_child(prob_pb)

			var sl_row := HBoxContainer.new()
			sl_row.add_theme_constant_override("separation", 10)
			nvb.add_child(sl_row)
			var sl_lbl := Label.new()
			sl_lbl.text = "Oferta:"
			sl_row.add_child(sl_lbl)
			var offer_sl := HSlider.new()
			offer_sl.min_value = maxf(0.5, snappedf(asking * 0.65, 0.5))
			offer_sl.max_value = maxf(offer_sl.min_value + 1.0, snappedf(asking * 1.35, 0.5))
			offer_sl.step = 0.5
			offer_sl.value = clampf(neg_offer_val, offer_sl.min_value, offer_sl.max_value)
			offer_sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sl_row.add_child(offer_sl)

			var offer_val_lbl := Label.new()
			offer_val_lbl.text = "$%.1fM" % neg_offer_val
			offer_val_lbl.custom_minimum_size = Vector2(68, 0)
			UiTheme.style_mono(offer_val_lbl, 14, UiTheme.COL_GOLD)
			sl_row.add_child(offer_val_lbl)

			var b_offer := Button.new()
			b_offer.text = "Enviar Oferta ($%.1fM)" % neg_offer_val
			UiTheme.style_primary_button(b_offer, UiTheme.COL_ACCENT)

			offer_sl.value_changed.connect(func(v: float) -> void:
				neg_offer_val = snappedf(v, 0.1)
				var r2 := clampf(neg_offer_val / maxf(0.1, asking), 0.0, 1.5)
				var cp2 := int(clampf((r2 - 0.72) / 0.30 * 100.0, 5.0, 99.0))
				var mt2 := "MOLESTOS" if r2 < 0.80 else ("EXIGENTES" if r2 < 0.92 else ("ABIERTOS" if r2 < 1.02 else "TRATO CASI HECHO"))
				var mc2 := UiTheme.COL_DANGER if r2 < 0.80 else (UiTheme.COL_GOLD if r2 < 0.92 else UiTheme.COL_ACCENT)
				offer_val_lbl.text = "$%.1fM" % neg_offer_val
				b_offer.text = "Enviar Oferta ($%.1fM)" % neg_offer_val
				m_lbl.text = "%s  •  Prob: %d%%" % [mt2, cp2]
				m_lbl.add_theme_color_override("font_color", mc2)
				prob_pb.value = float(cp2)
				prob_pb.modulate = mc2
			)

			var nh := HBoxContainer.new()
			nh.add_theme_constant_override("separation", 8)
			nvb.add_child(nh)

			for preset in [["-10%", asking * 0.90], ["Pide", asking], ["+5%", asking * 1.05]]:
				var bp := Button.new()
				bp.text = str(preset[0])
				var pv := snappedf(float(preset[1]), 0.1)
				bp.pressed.connect(func() -> void:
					offer_sl.value = pv
				)
				nh.add_child(bp)

			b_offer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b_offer.pressed.connect(func() -> void:
				var r := CareerManager.negotiate_transfer(pid, neg_offer_val, "offer")
				status_toast = str(r["msg"])
				AudioManager.play_sfx("confirm" if bool(r["ok"]) else "click")
				if bool(r["ok"]):
					neg_player_id = ""
				_rebuild_screen()
			)
			nh.add_child(b_offer)

			var b_cl := Button.new()
			b_cl.text = "Cláusula ($%.1fM)" % clause
			UiTheme.style_primary_button(b_cl, UiTheme.COL_GOLD)
			b_cl.pressed.connect(func() -> void:
				var r := CareerManager.negotiate_transfer(pid, clause, "clause")
				status_toast = str(r["msg"])
				AudioManager.play_sfx("confirm" if bool(r["ok"]) else "click")
				neg_player_id = ""
				_rebuild_screen()
			)
			nh.add_child(b_cl)

			var b_loan := Button.new()
			b_loan.text = "Cesión ($%.1fM)" % loan_f
			UiTheme.style_primary_button(b_loan, UiTheme.COL_INFO)
			b_loan.pressed.connect(func() -> void:
				var r := CareerManager.negotiate_transfer(pid, loan_f, "loan_option")
				status_toast = str(r["msg"])
				AudioManager.play_sfx("confirm" if bool(r["ok"]) else "click")
				neg_player_id = ""
				_rebuild_screen()
			)
			nh.add_child(b_loan)


func _build_tab_cantera(parent: Control) -> void:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	parent.add_child(vb)

	var hl := Label.new()
	hl.text = "OJEADORES REGIONALES Y CANTERA (ACADEMIA NV. %d)" % CareerManager.academy_level
	UiTheme.style_heading(hl, 16, UiTheme.COL_ACCENT)
	vb.add_child(hl)

	var scout_row := HBoxContainer.new()
	scout_row.add_theme_constant_override("separation", 8)
	vb.add_child(scout_row)
	for rs in CareerManager.REGIONAL_SCOUTS:
		var b := Button.new()
		b.text = "%s\n$%.1fM" % [str(rs["name"]), float(rs["cost"])]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 52)
		b.add_theme_font_size_override("font_size", 12)
		var rid := str(rs["id"])
		b.pressed.connect(func() -> void:
			var r := CareerManager.scout_youth_player(rid)
			status_toast = str(r["msg"])
			AudioManager.play_sfx("confirm" if bool(r["ok"]) else "click")
			_rebuild_screen()
		)
		scout_row.add_child(b)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(sc)
	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 6)
	sc.add_child(sv)

	for y in CareerManager.youth_academy:
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_ACCENT, UiTheme.COL_PANEL_LIGHT, 8, 12, 8))
		sv.add_child(row)
		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 10)
		row.add_child(rh)

		var lbl := Label.new()
		lbl.text = "[%s] %s  •  %d años  •  OVR %d  •  Potencial %d" % [
			str(y["pos"]), str(y["name"]), int(y["age"]), int(y["ovr"]), int(y["pot"])
		]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UiTheme.style_heading(lbl, 14, Color.WHITE)
		rh.add_child(lbl)

		var yid := str(y["id"])
		var b_pro := Button.new()
		b_pro.text = "Promover"
		UiTheme.style_primary_button(b_pro, UiTheme.COL_ACCENT)
		b_pro.pressed.connect(func() -> void:
			var r := CareerManager.promote_youth_player(yid)
			status_toast = str(r["msg"])
			AudioManager.play_sfx("confirm")
			_rebuild_screen()
		)
		rh.add_child(b_pro)


func _build_tab_club(parent: Control) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	parent.add_child(h)

	# Left: Upgradable Facilities
	var lv := VBoxContainer.new()
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.add_theme_constant_override("separation", 10)
	h.add_child(lv)

	var lh := Label.new()
	lh.text = "ESTADIO E INSTALACIONES"
	UiTheme.style_heading(lh, 16, UiTheme.COL_GOLD)
	lv.add_child(lh)

	for fac in [
		["stadium", "Estadio del Club", CareerManager.stadium_level, "Aumenta los ingresos por taquilla en cada partido local."],
		["training", "Centro de Entrenamiento", CareerManager.training_level, "Incrementa la probabilidad de subir +1 OVR cada semana."],
		["academy", "Academia Juvenil", CareerManager.academy_level, "Aumenta el potencial máximo de los juveniles descubiertos."],
	]:
		var fp := PanelContainer.new()
		fp.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_INFO, UiTheme.COL_PANEL_LIGHT, 10, 14, 10))
		lv.add_child(fp)
		var fh := HBoxContainer.new()
		fh.add_theme_constant_override("separation", 10)
		fp.add_child(fh)
		var fv := VBoxContainer.new()
		fv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fh.add_child(fv)
		var ft := Label.new()
		ft.text = "%s — Nivel %d/5" % [str(fac[1]), int(fac[2])]
		UiTheme.style_heading(ft, 15, Color.WHITE)
		fv.add_child(ft)
		var fd := Label.new()
		fd.text = str(fac[3])
		fd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fd.add_theme_font_size_override("font_size", 12)
		fd.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
		fv.add_child(fd)

		var f_id := str(fac[0])
		var lvl := int(fac[2])
		var b_up := Button.new()
		b_up.text = "MÁX" if lvl >= 5 else "Mejorar ($%.1fM)" % (2.5 * float(lvl))
		b_up.disabled = lvl >= 5
		if lvl < 5:
			UiTheme.style_primary_button(b_up, UiTheme.COL_ACCENT)
		b_up.pressed.connect(func() -> void:
			var r := CareerManager.upgrade_facility(f_id)
			status_toast = str(r["msg"])
			AudioManager.play_sfx("confirm" if bool(r["ok"]) else "click")
			_rebuild_screen()
		)
		fh.add_child(b_up)

	# Right: Sponsors
	var rv := VBoxContainer.new()
	rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv.add_theme_constant_override("separation", 10)
	h.add_child(rv)

	var rh := Label.new()
	rh.text = "PATROCINADORES Y BONOS"
	UiTheme.style_heading(rh, 16, UiTheme.COL_ACCENT)
	rv.add_child(rh)

	for sp in CareerManager.SPONSORS:
		var active := (str(sp["id"]) == CareerManager.sponsor_id)
		var spp := PanelContainer.new()
		spp.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_GOLD if active else UiTheme.COL_BORDER, UiTheme.COL_PANEL_LIGHT, 10, 14, 10))
		rv.add_child(spp)
		var sh := HBoxContainer.new()
		sh.add_theme_constant_override("separation", 10)
		spp.add_child(sh)
		var sv := VBoxContainer.new()
		sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sh.add_child(sv)
		var st := Label.new()
		st.text = str(sp["name"]) + (" (ACTIVO)" if active else "")
		UiTheme.style_heading(st, 15, UiTheme.COL_GOLD if active else Color.WHITE)
		sv.add_child(st)
		var sd := Label.new()
		sd.text = "$%.2fM/partido • +$%.2fM victoria • +$%.1fM título" % [float(sp["per_match"]), float(sp["win_bonus"]), float(sp["title_bonus"])]
		sd.add_theme_font_size_override("font_size", 12)
		sd.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
		sv.add_child(sd)

		var sid := str(sp["id"])
		var b_sp := Button.new()
		b_sp.text = "Firmado" if active else "Firmar"
		b_sp.disabled = active
		if not active:
			UiTheme.style_primary_button(b_sp, UiTheme.COL_GOLD)
		b_sp.pressed.connect(func() -> void:
			AudioManager.play_sfx("confirm")
			CareerManager.select_sponsor(sid)
			status_toast = "Patrocinador actualizado."
			_rebuild_screen()
		)
		sh.add_child(b_sp)

	# Club Valuation (Transfermarkt) & Board Budget Injection on left column
	var ex_c := ShopDataScript.get_career_match_extras(CareerManager.active_slot)
	var total_val := 0.0
	var age_sum := 0.0
	var mvp_p_name := "-"
	var mvp_p_val := 0.0
	for p_v in CareerManager.squad:
		var pv := ShopDataScript.estimate_transfermarkt_value(p_v)
		total_val += pv
		age_sum += float(p_v.get("age", 25))
		if pv > mvp_p_val:
			mvp_p_val = pv
			mvp_p_name = str(p_v.get("name", "-"))
	var avg_age := age_sum / float(maxi(1, CareerManager.squad.size()))

	var fin_card := PanelContainer.new()
	fin_card.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_GOLD, UiTheme.COL_PANEL_LIGHT, 10, 14, 10))
	lv.add_child(fin_card)
	var fin_v := VBoxContainer.new()
	fin_v.add_theme_constant_override("separation", 6)
	fin_card.add_child(fin_v)
	var fin_t := Label.new()
	fin_t.text = "💼 DIRECTIVA Y VALUACIÓN TRANSFERMARKT"
	UiTheme.style_heading(fin_t, 14, UiTheme.COL_GOLD)
	fin_v.add_child(fin_t)
	var fin_s := Label.new()
	fin_s.text = "Valor Plantel: %s  •  Edad Media: %.1f años\nJugador más valioso: %s (%s)" % [
		ShopDataScript.format_market_value(total_val), avg_age, mvp_p_name, ShopDataScript.format_market_value(mvp_p_val)
	]
	fin_s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fin_s.add_theme_font_size_override("font_size", 12)
	fin_s.add_theme_color_override("font_color", UiTheme.COL_TEXT)
	fin_v.add_child(fin_s)

	var board_used := int(ex_c.get("board_grant_season", -1)) == CareerManager.season
	var b_grant := Button.new()
	b_grant.text = "Fondos solicitados esta temporada" if board_used else "💼 Pedir Inyección de Presupuesto (+€5.0M)"
	b_grant.disabled = board_used or CareerManager.morale < 60
	if not b_grant.disabled:
		UiTheme.style_primary_button(b_grant, UiTheme.COL_GOLD)
	b_grant.pressed.connect(func() -> void:
		CareerManager.budget += 5.0
		CareerManager.morale = clampi(CareerManager.morale - 8, 20, 100)
		CareerManager.save_now()
		var d_g := ShopDataScript.get_career_match_extras(CareerManager.active_slot)
		d_g["board_grant_season"] = CareerManager.season
		ShopDataScript.save_career_match_extras(CareerManager.active_slot, d_g)
		status_toast = "💼 La directiva aprobó +€5.0M extra (Confianza -8%% por mayor exigencia)."
		AudioManager.play_sfx("confirm")
		_rebuild_screen()
	)
	fin_v.add_child(b_grant)

	# Press Conference Card on right column (1x per matchday)
	var press_done := int(ex_c.get("press_md", -1)) == CareerManager.matchday and int(ex_c.get("press_s", -1)) == CareerManager.season
	var pr_card := PanelContainer.new()
	pr_card.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_ACCENT, UiTheme.COL_PANEL_LIGHT, 10, 14, 10))
	rv.add_child(pr_card)
	var pr_v := VBoxContainer.new()
	pr_v.add_theme_constant_override("separation", 6)
	pr_card.add_child(pr_v)
	var pr_t := Label.new()
	pr_t.text = "🎙 RUEDA DE PRENSA" + (" (COMPLETADA)" if press_done else " (DISPONIBLE)")
	UiTheme.style_heading(pr_t, 14, UiTheme.COL_ACCENT)
	pr_v.add_child(pr_t)
	var pr_row := HBoxContainer.new()
	pr_row.add_theme_constant_override("separation", 6)
	pr_v.add_child(pr_row)
	for pr_opt in [
		["motivar", "Motivar (+5% Conf.)", UiTheme.COL_ACCENT],
		["cantera", "Respaldar Cantera", UiTheme.COL_INFO],
		["comercial", "Exigir (+€1.2M)", UiTheme.COL_GOLD],
	]:
		var pb := Button.new()
		pb.text = str(pr_opt[1])
		pb.disabled = press_done
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.add_theme_font_size_override("font_size", 11)
		if not press_done:
			UiTheme.style_primary_button(pb, pr_opt[2])
		var pk := str(pr_opt[0])
		pb.pressed.connect(func() -> void:
			var d_p := ShopDataScript.get_career_match_extras(CareerManager.active_slot)
			d_p["press_md"] = CareerManager.matchday
			d_p["press_s"] = CareerManager.season
			ShopDataScript.save_career_match_extras(CareerManager.active_slot, d_p)
			if pk == "motivar":
				CareerManager.morale = clampi(CareerManager.morale + 5, 0, 100)
				status_toast = "🎙 Declaraciones positivas: Confianza +5%% y afición ilusionada."
			elif pk == "cantera":
				var kid: Dictionary = CareerExtrasScript.scout_youth_prospect(CareerManager.season * 17 + CareerManager.matchday + CareerManager.squad.size() + 3)
				CareerManager.squad.append(kid)
				status_toast = "🎙 Cantera respaldada: promovido %s (%s, POT %d)." % [str(kid["name"]), str(kid["pos"]), int(kid["pot"])]
			else:
				CareerManager.budget += 1.2
				CareerManager.morale = clampi(CareerManager.morale - 3, 20, 100)
				status_toast = "🎙 Rueda de prensa ambiciosa: +€1.2M de bonus comercial (Confianza -3%%)."
			CareerManager.save_now()
			AudioManager.play_sfx("confirm")
			_rebuild_screen()
		)
		pr_row.add_child(pb)


func _build_tab_competiciones(parent: Control) -> void:
	var lg := GameData.get_league(CareerManager.league_id)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	parent.add_child(vb)

	var sub_bar := HBoxContainer.new()
	sub_bar.add_theme_constant_override("separation", 8)
	vb.add_child(sub_bar)
	for st in [["liga", str(lg["name"])], ["copa", str(lg["cup_name"])], ["continental", str(lg["cont_name"])], ["vitrina", "Vitrina y Goleadores"]]:
		var b := Button.new()
		b.text = str(st[1])
		if comp_subtab == str(st[0]):
			UiTheme.style_primary_button(b, UiTheme.COL_GOLD)
		var k := str(st[0])
		b.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			comp_subtab = k
			_rebuild_screen()
		)
		sub_bar.add_child(b)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(sc)
	_register_touch_scroll(sc)
	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 4)
	sc.add_child(sv)

	if comp_subtab == "liga":
		CareerManager.sort_standings()
		var my_rank := 1
		for ri_q in range(CareerManager.standings.size()):
			if str(CareerManager.standings[ri_q].get("club_id", "")) == CareerManager.club_id:
				my_rank = ri_q + 1
				break
		var lid_q := str(lg.get("id", ""))
		var is_conmebol_lg := lid_q in ["EC", "AR", "BR", "CO", "UY", "PE", "VE"] or str(lg.get("region", "")) == "CONMEBOL"
		var is_concacaf_lg := lid_q == "US" or str(lg.get("region", "")) == "CONCACAF"
		var top_cup := "CONMEBOL Libertadores" if is_conmebol_lg else ("CONCACAF Champions Cup" if is_concacaf_lg else "UEFA Champions League")
		var sec_cup := "CONMEBOL Sudamericana" if is_conmebol_lg else ("Leagues Cup" if is_concacaf_lg else "UEFA Europa League")
		var q_status := "Clasificas a %s (Grupos)" % top_cup if my_rank <= 4 else ("Clasificas a %s (Grupos)" % sec_cup if my_rank <= 6 else "Fuera de puestos internacionales")
		var q_leg := Label.new()
		q_leg.text = "🟢 1°–4°: %s   •   🔵 5°–6°: %s   |   Tu puesto #%d: %s" % [top_cup, sec_cup, my_rank, q_status]
		q_leg.add_theme_font_size_override("font_size", 11)
		q_leg.add_theme_color_override("font_color", UiTheme.COL_ACCENT if my_rank <= 4 else (UiTheme.COL_INFO if my_rank <= 6 else UiTheme.COL_TEXT_MUTED))
		sv.add_child(q_leg)

		var hdr := HBoxContainer.new()
		hdr.add_theme_constant_override("separation", 6)
		sv.add_child(hdr)
		for col_spec in [["POS", 34], ["CLUB", 0], ["PJ", 32], ["G", 28], ["E", 28], ["P", 28], ["DG", 38], ["PTS", 42]]:
			var hl := Label.new()
			hl.text = str(col_spec[0])
			if int(col_spec[1]) > 0:
				hl.custom_minimum_size = Vector2(int(col_spec[1]), 0)
				hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			else:
				hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			UiTheme.style_mono(hl, 11, UiTheme.COL_GOLD)
			hdr.add_child(hl)
		for i in range(CareerManager.standings.size()):
			var r: Dictionary = CareerManager.standings[i]
			var cid_r := str(r.get("club_id", ""))
			var c := GameData.get_club(cid_r)
			var dg := int(r.get("gf", 0)) - int(r.get("gc", 0))
			var is_me := (cid_r == CareerManager.club_id)
			var row_p := PanelContainer.new()
			row_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.08, 0.16, 0.24, 0.90) if is_me else Color(0.05, 0.08, 0.14, 0.55), UiTheme.COL_ACCENT if is_me else Color(0.18, 0.26, 0.36, 0.35), 6, 8, 4, 1 if is_me else 0))
			sv.add_child(row_p)
			var rh := HBoxContainer.new()
			rh.add_theme_constant_override("separation", 6)
			row_p.add_child(rh)
			var lp := Label.new()
			lp.text = "%d" % (i + 1)
			lp.custom_minimum_size = Vector2(34, 0)
			lp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UiTheme.style_mono(lp, 12, UiTheme.COL_ACCENT if is_me else UiTheme.COL_TEXT_MUTED)
			rh.add_child(lp)
			var club_h := HBoxContainer.new()
			club_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			club_h.add_theme_constant_override("separation", 6)
			club_h.add_child(UiTheme.create_club_badge(c, 22))
			var ln := Label.new()
			ln.text = str(c.get("name", ""))
			ln.add_theme_font_size_override("font_size", 12)
			ln.add_theme_color_override("font_color", UiTheme.COL_GOLD if is_me else Color.WHITE)
			club_h.add_child(ln)
			rh.add_child(club_h)
			for val_s in [[str(int(r.get("pj", 0))), 32], [str(int(r.get("g", 0))), 28], [str(int(r.get("e", 0))), 28], [str(int(r.get("p", 0))), 28], ["%+d" % dg, 38], [str(int(r.get("pts", 0))), 42]]:
				var vl := Label.new()
				vl.text = str(val_s[0])
				vl.custom_minimum_size = Vector2(int(val_s[1]), 0)
				vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				UiTheme.style_mono(vl, 12, UiTheme.COL_GOLD if int(val_s[1]) == 42 else Color.WHITE)
				rh.add_child(vl)
	elif comp_subtab == "copa":
		_build_knockout_view(sv, str(lg.get("cup_name", "Copa Nacional")), "res://assets/crests/cup_%s.png" % str(lg.get("id", "EC")), CareerManager.domestic_cup_alive, CareerManager.domestic_cup_matches, CareerManager.domestic_cup_winner, ["Octavos de Final", "Cuartos de Final", "Semifinal", "Final"])
	elif comp_subtab == "continental":
		var c_logo := _local_comp_logo_path(str(lg.get("cont_name", "")), str(lg.get("id", "")))
		_build_continental_groups_view(sv, str(lg.get("cont_name", "Copa Continental")), str(lg.get("region", "UEFA")), c_logo)
		_build_knockout_view(sv, str(lg.get("cont_name", "Copa Continental")), c_logo, CareerManager.cont_cup_alive, CareerManager.cont_cup_matches, CareerManager.cont_cup_winner, ["Octavos de Final", "Cuartos de Final", "Semifinal", "Final"])
	else:
		var vh := Label.new()
		vh.text = "🏆 VITRINA DE TROFEOS DEL DT (%d títulos)" % CareerManager.trophy_cabinet.size()
		UiTheme.style_heading(vh, 16, UiTheme.COL_GOLD)
		sv.add_child(vh)
		if CareerManager.trophy_cabinet.is_empty():
			var emp := Label.new()
			emp.text = "Aún no has ganado trofeos en esta carrera. ¡Conquista la Liga o las Copas!"
			emp.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
			sv.add_child(emp)
		else:
			for tr in CareerManager.trophy_cabinet:
				var tl := Label.new()
				tl.text = "🏆 Temporada %d — %s (%s)" % [int(tr["season"]), str(tr["title"]), str(tr["club"])]
				UiTheme.style_heading(tl, 14, UiTheme.COL_ACCENT)
				sv.add_child(tl)

		var gh := Label.new()
		gh.text = "\nGOLEADORES, ASISTENTES Y CALIFICACIONES"
		UiTheme.style_heading(gh, 15, UiTheme.COL_INFO)
		sv.add_child(gh)
		var ex := ShopDataScript.get_career_match_extras(CareerManager.active_slot)
		var ex_sc: Dictionary = ex.get("scorers", {})
		var last_mvp: Dictionary = ex.get("last_mvp", {})
		if not last_mvp.is_empty():
			var mvpl := Label.new()
			mvpl.text = "⭐ Último MVP: %s (%s) — %.1f / 10" % [str(last_mvp.get("name", "")), str(last_mvp.get("club", "")), float(last_mvp.get("rating", 7.0))]
			UiTheme.style_heading(mvpl, 13, UiTheme.COL_GOLD)
			sv.add_child(mvpl)
		var leader_rows: Array[Dictionary] = []
		for p in CareerManager.squad:
			var pn := str(p["name"])
			var ex_row: Dictionary = ex_sc.get(pn, {})
			var g_tot := int(p.get("goals", 0)) + int(ex_row.get("goals", 0))
			var a_tot := int(ex_row.get("assists", 0))
			var apps := int(ex_row.get("apps", 0))
			var avg_r := (float(ex_row.get("rating_sum", 0.0)) / float(apps)) if apps > 0 else 0.0
			if g_tot > 0 or a_tot > 0 or apps > 0:
				leader_rows.append({"name": pn, "pos": str(p["pos"]), "g": g_tot, "a": a_tot, "r": avg_r})
		leader_rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if int(a["g"]) != int(b["g"]):
				return int(a["g"]) > int(b["g"])
			if int(a["a"]) != int(b["a"]):
				return int(a["a"]) > int(b["a"])
			return float(a["r"]) > float(b["r"])
		)
		if leader_rows.is_empty():
			var em_l := Label.new()
			em_l.text = "Juega partidos 3D para registrar goles, asistencias y calificaciones."
			em_l.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
			sv.add_child(em_l)
		else:
			for lr in leader_rows.slice(0, 10):
				var gl := Label.new()
				var r_str := (" • Prom: %.1f" % float(lr["r"])) if float(lr["r"]) > 0.0 else ""
				gl.text = "• %s (%s) — ⚽ %d  •  🅰 %d%s" % [str(lr["name"]), str(lr["pos"]), int(lr["g"]), int(lr["a"]), r_str]
				sv.add_child(gl)


func _build_season_summary_view(parent: Control) -> void:
	var s := CareerManager.season_summary
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	parent.add_child(vb)

	var t := Label.new()
	t.text = "GALA DE FIN DE TEMPORADA %d" % int(s.get("season", 1))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(t, 28, UiTheme.COL_GOLD)
	vb.add_child(t)

	var body := Label.new()
	body.text = "Liga: %s  •  Campeón: %s\nTu Posición: #%d de %d  •  Premios + Objetivos: +$%.1fM\n🥇 Balón de Oro / MVP: %s\n⚽ Goleador del Equipo: %s" % [
		str(s.get("league_name", "")), str(s.get("champion", "")),
		int(s.get("my_pos", 1)), int(s.get("total_teams", 20)), float(s.get("prize", 2.5)),
		str(s.get("ballon_dor", "")), str(s.get("top_scorer", "")),
	]
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(body, 16, Color.WHITE)
	vb.add_child(body)

	# End-of-season Club & National Team Offers
	if not CareerManager.job_offers.is_empty():
		var oh := Label.new()
		oh.text = "OFERTAS DE CLUBES Y SELECCIONES"
		oh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(oh, 15, UiTheme.COL_INFO)
		vb.add_child(oh)

		var orow := HBoxContainer.new()
		orow.alignment = BoxContainer.ALIGNMENT_CENTER
		orow.add_theme_constant_override("separation", 10)
		vb.add_child(orow)
		for jo in CareerManager.job_offers:
			var b_jo := Button.new()
			b_jo.text = str(jo["label"])
			var is_nat := bool(jo.get("is_national", false))
			var cid := str(jo.get("club_id", ""))
			var nname := str(jo.get("nat_name", ""))
			b_jo.pressed.connect(func() -> void:
				AudioManager.play_sfx("confirm")
				CareerManager.switch_club_offer(cid, is_nat, nname)
				current_tab = "inicio"
				_rebuild_screen()
			)
			orow.add_child(b_jo)

	var b_next := Button.new()
	b_next.text = "Continuar en mi Club (Temporada %d)" % (CareerManager.season + 1)
	b_next.custom_minimum_size = Vector2(300, 48)
	b_next.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiTheme.style_primary_button(b_next, UiTheme.COL_ACCENT)
	b_next.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		CareerManager.start_next_season()
		current_tab = "inicio"
		_rebuild_screen()
	)
	vb.add_child(b_next)


class TacticalBoardDraw extends Control:
	var formation_key := "4-3-3"

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.08, 0.36, 0.16, 1.0))
		draw_rect(r.grow(-8.0), Color(0.92, 0.96, 0.92, 0.7), false, 2.0)
		draw_line(Vector2(r.size.x * 0.5, 8.0), Vector2(r.size.x * 0.5, r.size.y - 8.0), Color(1, 1, 1, 0.5), 2.0)
		draw_arc(r.size * 0.5, minf(r.size.x, r.size.y) * 0.14, 0, TAU, 32, Color(1, 1, 1, 0.5), 2.0)

		var pts: Array = GameData.FORMATIONS.get(formation_key, GameData.FORMATIONS["4-3-3"])["positions"]
		for i in range(pts.size()):
			var p: Vector2 = pts[i]
			var pos := Vector2(lerpf(26.0, r.size.x - 26.0, p.x), lerpf(24.0, r.size.y - 24.0, p.y))
			var col := UiTheme.COL_GOLD if i == 0 else UiTheme.COL_ACCENT
			draw_circle(pos, 11.0, col)
			draw_arc(pos, 11.0, 0, TAU, 24, Color.WHITE, 2.0)


func _open_national_callup_modal() -> void:
	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.01, 0.025, 0.06, 0.82)
	add_child(overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(cc)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(720, 440)
	panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.045, 0.08, 0.14, 0.98), Color(0.24, 0.88, 0.96), 16, 18, 14, 2, true))
	cc.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	var title := Label.new()
	title.text = "🌍 CONVOCATORIA DE SELECCIONES NACIONALES"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(title, 18, UiTheme.COL_GOLD)
	vb.add_child(title)

	var sub := Label.new()
	sub.text = "Elige una selección para dirigir en Copa del Mundo y su torneo continental (CONMEBOL / UEFA / CONCACAF / AFC / CAF)."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 11)
	sub.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	vb.add_child(sub)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(sc)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	sc.add_child(grid)

	var nt_items: Array[Dictionary] = _safe_nt_list()
	if nt_items.is_empty():
		var msg := Label.new()
		msg.text = "Reinicia la app completamente una vez para activar las 16 selecciones nacionales y sus banderas."
		msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(msg, 13, UiTheme.COL_GOLD)
		vb.add_child(msg)

	for nt in nt_items:
		var nt_id := str(nt.get("id", ""))
		var is_cur := (nt_id == _safe_nt_id())
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.07, 0.12, 0.20, 0.94), UiTheme.COL_GOLD if is_cur else Color(0.24, 0.36, 0.48, 0.7), 10, 8, 8, 2 if is_cur else 1))
		grid.add_child(card)

		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)

		cv.add_child(NTDataScript.get_flag_badge(nt, 56))
		var nm := Label.new()
		nm.text = str(nt.get("name", ""))
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(nm, 12, Color.WHITE)
		cv.add_child(nm)

		var info := Label.new()
		info.text = "%s • OVR %d\n%s" % [str(nt.get("confederation", "")), int(nt.get("ovr", 80)), str(nt.get("continental_comp", ""))]
		info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		info.add_theme_font_size_override("font_size", 9)
		info.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
		cv.add_child(info)

		var btn := Button.new()
		btn.text = "Activa" if is_cur else "Dirigir"
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(0, 26)
		btn.add_theme_font_size_override("font_size", 10)
		UiTheme.style_primary_button(btn, UiTheme.COL_GOLD if is_cur else Color(0.24, 0.88, 0.96))
		btn.add_theme_color_override("font_color", Color(0.04, 0.07, 0.12))
		var id_copy := nt_id
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("confirm")
			_safe_accept_nt(id_copy)
			overlay.queue_free()
			_rebuild_screen()
		)
		cv.add_child(btn)

	var btn_close := Button.new()
	btn_close.text = "Cerrar"
	btn_close.focus_mode = Control.FOCUS_NONE
	btn_close.custom_minimum_size = Vector2(0, 36)
	btn_close.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		overlay.queue_free()
	)
	vb.add_child(btn_close)


func _local_comp_logo_path(comp_name: String, league_id: String = "") -> String:
	var low := comp_name.to_lower()
	if low.find("champions") != -1:
		return "res://assets/crests/intl_ucl.png"
	if low.find("europa") != -1:
		return "res://assets/crests/intl_uel.png"
	if low.find("libertadores") != -1:
		return "res://assets/crests/intl_lib.png"
	if low.find("sudamericana") != -1:
		return "res://assets/crests/intl_sud.png"
	if low.find("concacaf") != -1:
		return "res://assets/crests/intl_ccc.png"
	if low.find("mundial") != -1:
		return "res://assets/crests/intl_cwc.png"
	if not league_id.is_empty():
		var lp := "res://assets/crests/league_%s.png" % league_id
		if ResourceLoader.exists(lp):
			return lp
	return ""


func _local_make_comp_logo(res_path: String, px_size: int = 28) -> Control:
	var holder := PanelContainer.new()
	holder.custom_minimum_size = Vector2(px_size, px_size)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.95, 0.97, 1.0, 0.94), Color(0.75, 0.84, 0.95, 0.45), 6, 3, 3, 1))
	if not res_path.is_empty() and ResourceLoader.exists(res_path):
		var tex := load(res_path) as Texture2D
		if tex != null:
			var tr := TextureRect.new()
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(px_size - 6, px_size - 6)
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			holder.add_child(tr)
	return holder


func _safe_nt_list() -> Array[Dictionary]:
	return NTDataScript.get_all_teams()


func _safe_nt_id() -> String:
	if not _local_nt_id.is_empty():
		return _local_nt_id
	var v: Variant = CareerManager.get("national_team_id")
	return str(v) if v != null else ""


func _safe_nt_comp() -> String:
	var id_s := _safe_nt_id()
	if not id_s.is_empty() and GameData.clubs.has(id_s):
		var my_conf := str(GameData.clubs[id_s].get("confederation", "CONMEBOL"))
		if (CareerManager.season % 2) == 0:
			if CareerManager.matchday <= 8:
				return "Eliminatorias Mundialistas (%s)" % my_conf
			return "Copa del Mundo — Fase Final"
		return str(GameData.clubs[id_s].get("continental_comp", "Copa Continental"))
	return "Eliminatorias Mundialistas"


func _safe_nt_rival() -> String:
	var my_id := _safe_nt_id()
	var nts := NTDataScript.get_all_teams()
	var my_conf := str(GameData.clubs.get(my_id, {}).get("confederation", "CONMEBOL"))
	# Only mix confederations during the World Cup Final Tournament (season even & matchday > 8)
	var is_wc_finals := (CareerManager.season % 2) == 0 and CareerManager.matchday > 8
	var pool: Array[String] = []
	for nt in nts:
		var cid := str(nt["id"])
		if cid == my_id:
			continue
		if is_wc_finals or str(nt.get("confederation", "")) == my_conf:
			pool.append(cid)
	if pool.is_empty():
		# Single-nation confederation fallback: regional friendly against same tier
		return my_id
	return pool[(CareerManager.season * 7 + CareerManager.matchday) % pool.size()]


func _safe_accept_nt(nt_id: String) -> void:
	_local_nt_id = nt_id
	_pending_nt_id = ""
	_save_local_nt_state()
	if CareerManager.has_method("accept_national_team"):
		CareerManager.call("accept_national_team", nt_id)


func _build_continental_groups_view(sv: VBoxContainer, comp_title: String, region: String, logo_path: String) -> void:
	var is_lib := comp_title.to_lower().find("libertadores") != -1 or region == "CONMEBOL"
	var grp_hdr := PanelContainer.new()
	grp_hdr.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_GOLD if is_lib else UiTheme.COL_INFO, Color(0.05, 0.09, 0.16, 0.94), 10, 12, 8))
	sv.add_child(grp_hdr)
	var gh := HBoxContainer.new()
	gh.add_theme_constant_override("separation", 10)
	grp_hdr.add_child(gh)
	if not logo_path.is_empty():
		gh.add_child(_local_make_comp_logo(logo_path, 42))
	var gt := Label.new()
	gt.text = "%s — FASE DE GRUPOS (8 Grupos • 4 Equipos por Grupo)" % comp_title.to_upper()
	UiTheme.style_heading(gt, 14, UiTheme.COL_GOLD if is_lib else UiTheme.COL_INFO)
	gh.add_child(gt)

	var sub_lbl := Label.new()
	sub_lbl.text = "Formato clásico: los 2 primeros de cada grupo clasifican a Octavos de Final • 6 jornadas (ida y vuelta)"
	sub_lbl.add_theme_font_size_override("font_size", 11)
	sub_lbl.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	sv.add_child(sub_lbl)

	# Build authentic 32-team pool from real clubs in that confederation
	var allowed_lgs: Array[String] = []
	if is_lib:
		allowed_lgs = ["BR", "AR", "EC", "CO", "UY", "PE", "VE"]
	else:
		allowed_lgs = ["ES", "EN", "IT", "DE", "FR", "PT", "NL", "TR", "RU", "PL"]
	var pool: Array[Dictionary] = []
	var my_club := GameData.get_club(CareerManager.club_id)
	if not my_club.is_empty():
		pool.append(my_club)
	for lid in allowed_lgs:
		for c in GameData.get_league_clubs(lid):
			if str(c.get("id", "")) == CareerManager.club_id:
				continue
			pool.append(c)
	pool.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if str(a.get("id", "")) == CareerManager.club_id:
			return true
		if str(b.get("id", "")) == CareerManager.club_id:
			return false
		return int(a.get("ovr", 70)) > int(b.get("ovr", 70))
	)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s_s%d" % [comp_title, CareerManager.season])
	var selected: Array[Dictionary] = []
	for i in range(mini(32, pool.size())):
		selected.append(pool[i])
	# Shuffle teams 1..31 deterministically while keeping user club in Group A
	for i in range(selected.size() - 1, 1, -1):
		var j := rng.randi_range(1, i)
		var tmp: Dictionary = selected[i]
		selected[i] = selected[j]
		selected[j] = tmp

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	sv.add_child(grid)

	var letters: Array[String] = ["A", "B", "C", "D", "E", "F", "G", "H"]
	var pj_prog := mini(6, int(CareerManager.matchday / 2))
	for gi in range(8):
		var g_card := PanelContainer.new()
		g_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var has_me := (gi == 0)
		g_card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.11, 0.19, 0.94), UiTheme.COL_ACCENT if has_me else Color(0.24, 0.34, 0.46, 0.6), 10, 8, 8, 2 if has_me else 1))
		grid.add_child(g_card)
		var gv := VBoxContainer.new()
		gv.add_theme_constant_override("separation", 3)
		g_card.add_child(gv)

		var g_title := Label.new()
		g_title.text = "GRUPO %s%s" % [letters[gi], "  ★ TU GRUPO" if has_me else ""]
		UiTheme.style_heading(g_title, 12, UiTheme.COL_ACCENT if has_me else UiTheme.COL_GOLD)
		gv.add_child(g_title)

		var rows: Array[Dictionary] = []
		for ti in range(4):
			var idx := gi * 4 + ti
			if idx >= selected.size():
				break
			var tc: Dictionary = selected[idx]
			var t_ovr := int(tc.get("ovr", 75))
			var w := 0
			var d := 0
			var l := 0
			var gd := 0
			for _m in range(pj_prog):
				var roll := rng.randi_range(0, 100)
				var edge := clampi((t_ovr - 76) * 2, -18, 24)
				if roll < 42 + edge:
					w += 1; gd += rng.randi_range(1, 3)
				elif roll < 68 + edge / 2:
					d += 1
				else:
					l += 1; gd -= rng.randi_range(1, 2)
			rows.append({
				"club": tc,
				"pj": pj_prog,
				"g": w,
				"e": d,
				"p": l,
				"dg": gd,
				"pts": w * 3 + d,
			})
		rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if int(a["pts"]) != int(b["pts"]):
				return int(a["pts"]) > int(b["pts"])
			return int(a["dg"]) > int(b["dg"])
		)
		for ri in range(rows.size()):
			var rr: Dictionary = rows[ri]
			var rc: Dictionary = rr["club"]
			var is_mine := (str(rc.get("id", "")) == CareerManager.club_id)
			var row_h := HBoxContainer.new()
			row_h.add_theme_constant_override("separation", 6)
			gv.add_child(row_h)

			var pos_l := Label.new()
			pos_l.text = "%d" % (ri + 1)
			pos_l.custom_minimum_size = Vector2(16, 0)
			UiTheme.style_mono(pos_l, 11, UiTheme.COL_ACCENT if ri < 2 else UiTheme.COL_TEXT_MUTED)
			row_h.add_child(pos_l)
			row_h.add_child(UiTheme.create_club_badge(rc, 22))
			var nm := Label.new()
			nm.text = str(rc.get("short", rc.get("name", "")))
			nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			nm.add_theme_font_size_override("font_size", 11)
			nm.add_theme_color_override("font_color", UiTheme.COL_GOLD if is_mine else Color.WHITE)
			row_h.add_child(nm)
			var stat_l := Label.new()
			stat_l.text = "%dPJ %+d %dPTS" % [int(rr["pj"]), int(rr["dg"]), int(rr["pts"])]
			stat_l.add_theme_font_size_override("font_size", 10)
			stat_l.add_theme_color_override("font_color", UiTheme.COL_ACCENT if ri < 2 else UiTheme.COL_TEXT_MUTED)
			row_h.add_child(stat_l)


func _build_knockout_view(sv: VBoxContainer, comp_title: String, logo_path: String, is_alive: bool, matches: Array, winner_name: String, rounds: Array) -> void:
	var hdr_p := PanelContainer.new()
	hdr_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.11, 0.19, 0.94), UiTheme.COL_GOLD if is_alive else UiTheme.COL_DANGER, 12, 14, 10, 1))
	sv.add_child(hdr_p)
	var hh := HBoxContainer.new()
	hh.add_theme_constant_override("separation", 12)
	hdr_p.add_child(hh)
	if not logo_path.is_empty():
		hh.add_child(_local_make_comp_logo(logo_path, 52))
	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hh.add_child(hv)
	var ht := Label.new()
	ht.text = comp_title.to_upper()
	UiTheme.style_heading(ht, 16, UiTheme.COL_GOLD)
	hv.add_child(ht)
	var hs := Label.new()
	if not winner_name.is_empty():
		hs.text = "🏆 Campeón: %s" % winner_name
		hs.add_theme_color_override("font_color", UiTheme.COL_GOLD)
	elif is_alive:
		hs.text = "En competencia — Avanza ganando cada llave eliminatoria"
		hs.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
	else:
		hs.text = "Eliminado en esta temporada"
		hs.add_theme_color_override("font_color", UiTheme.COL_DANGER)
	hs.add_theme_font_size_override("font_size", 12)
	hv.add_child(hs)

	# Visual round-by-round bracket strip
	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", 8)
	sv.add_child(grid)
	for i in range(rounds.size()):
		var rname := str(rounds[i])
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var played := i < matches.size()
		var won := bool(matches[i].get("won", false)) if played else false
		var brd := (UiTheme.COL_ACCENT if won else UiTheme.COL_DANGER) if played else (UiTheme.COL_GOLD if i == matches.size() and is_alive else Color(0.24, 0.34, 0.44, 0.5))
		card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.10, 0.17, 0.92), brd, 10, 10, 8, 2 if (i == matches.size() and is_alive) else 1))
		grid.add_child(card)
		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)
		var rt := Label.new()
		rt.text = rname.to_upper()
		rt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(rt, 10, brd)
		cv.add_child(rt)
		if played:
			var m: Dictionary = matches[i]
			var opp_l := Label.new()
			opp_l.text = "vs %s" % str(m.get("opponent", "Rival")).left(18)
			opp_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			opp_l.add_theme_font_size_override("font_size", 11)
			cv.add_child(opp_l)
			var sc_l := Label.new()
			sc_l.text = "%s  (%s)" % [str(m.get("score", "-")), "GANADO" if won else "ELIM."]
			sc_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UiTheme.style_mono(sc_l, 11, UiTheme.COL_ACCENT if won else UiTheme.COL_DANGER)
			cv.add_child(sc_l)
		elif i == matches.size() and is_alive:
			var nx := Label.new()
			nx.text = "PRÓXIMA RONDA\n(En curso)"
			nx.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nx.add_theme_font_size_override("font_size", 10)
			nx.add_theme_color_override("font_color", UiTheme.COL_GOLD)
			cv.add_child(nx)
		else:
			var pd := Label.new()
			pd.text = "Por definir"
			pd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			pd.add_theme_font_size_override("font_size", 10)
			pd.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
			cv.add_child(pd)


func _nt_state_path() -> String:
	return "user://nt_career_state_slot%d.json" % CareerManager.active_slot


func _reset_local_nt_state() -> void:
	_local_nt_id = ""
	_pending_nt_id = ""
	_rejected_nt_key = ""
	var p := _nt_state_path()
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(p)
	CareerManager.set("national_team_id", "")


func _load_local_nt_state() -> void:
	_local_nt_id = ""
	_pending_nt_id = ""
	_rejected_nt_key = ""
	var p := _nt_state_path()
	if not FileAccess.file_exists(p):
		return
	var f := FileAccess.open(p, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		var d: Dictionary = parsed
		_local_nt_id = str(d.get("active_id", ""))
		_pending_nt_id = str(d.get("pending_id", ""))
		_rejected_nt_key = str(d.get("rejected_key", ""))


func _save_local_nt_state() -> void:
	var f := FileAccess.open(_nt_state_path(), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({
			"active_id": _local_nt_id,
			"pending_id": _pending_nt_id,
			"rejected_key": _rejected_nt_key,
		}))
		f.close()


func _ensure_random_nt_offer() -> String:
	var key := "%s_s%d_b%d" % [CareerManager.club_id, CareerManager.season, int(CareerManager.matchday / 3)]
	if _rejected_nt_key == key:
		return ""
	if not _pending_nt_id.is_empty() and GameData.clubs.has(_pending_nt_id):
		return _pending_nt_id
	var nts := NTDataScript.get_all_teams()
	if nts.is_empty():
		return ""
	# Performance-based tiering: top 4 position or season >= 2 unlocks elite nations (OVR 85+)
	var my_pos: int = int(CareerManager.get_club_position()) if CareerManager.has_method("get_club_position") else 8
	var elite_ok: bool = (my_pos <= 4 and CareerManager.matchday >= 3) or CareerManager.season > 1
	var candidates: Array[String] = []
	for nt in nts:
		var ovr_v := int(nt.get("ovr", 80))
		if elite_ok or ovr_v <= 84:
			candidates.append(str(nt["id"]))
	if candidates.is_empty():
		for nt in nts:
			candidates.append(str(nt["id"]))
	var seed_idx: int = abs((CareerManager.club_id + key + "_slot%d" % CareerManager.active_slot).hash()) % candidates.size()
	_pending_nt_id = candidates[seed_idx]
	_save_local_nt_state()
	return _pending_nt_id


func _reject_nt_offer() -> void:
	var key := "%s_s%d_b%d" % [CareerManager.club_id, CareerManager.season, int(CareerManager.matchday / 3)]
	_rejected_nt_key = key
	_pending_nt_id = ""
	_save_local_nt_state()


func _open_manager_profile_modal() -> void:
	var st := ShopDataScript.load_state()
	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.01, 0.025, 0.06, 0.84)
	add_child(overlay)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(cc)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 340)
	panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.09, 0.16, 0.98), Color(0.24, 0.88, 0.96), 14, 20, 16, 2, true))
	cc.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	var t := Label.new()
	t.text = "👤 PERFIL DEL DIRECTOR TÉCNICO"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(t, 18, UiTheme.COL_GOLD)
	vb.add_child(t)

	var name_l := Label.new()
	name_l.text = "Nombre del Técnico:"
	UiTheme.style_heading(name_l, 12, UiTheme.COL_TEXT_MUTED)
	vb.add_child(name_l)
	var edit_name := LineEdit.new()
	edit_name.text = str(st.get("manager_name", "Alejandro Ruiz"))
	edit_name.placeholder_text = "Escribe tu nombre de DT..."
	vb.add_child(edit_name)

	var nat_l := Label.new()
	nat_l.text = "Nacionalidad:"
	UiTheme.style_heading(nat_l, 12, UiTheme.COL_TEXT_MUTED)
	vb.add_child(nat_l)

	var sel_nat := [str(st.get("manager_nation", "Ecuador")), str(st.get("manager_flag", "res://assets/flags/flag_EC.png"))]
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 120)
	vb.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	sc.add_child(grid)

	var nat_btns: Array[Button] = []
	var all_nts := NTDataScript.get_all_teams()
	for nt in all_nts:
		var nb := Button.new()
		nb.text = str(nt.get("name", ""))
		nb.focus_mode = Control.FOCUS_NONE
		nb.custom_minimum_size = Vector2(0, 30)
		nb.add_theme_font_size_override("font_size", 10)
		var nn := str(nt.get("name", ""))
		var nf := str(nt.get("flag", ""))
		if nn == sel_nat[0]:
			UiTheme.style_primary_button(nb, UiTheme.COL_ACCENT)
		nb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			sel_nat[0] = nn
			sel_nat[1] = nf
			for b2 in nat_btns:
				if b2.text == nn:
					UiTheme.style_primary_button(b2, UiTheme.COL_ACCENT)
				else:
					b2.remove_theme_stylebox_override("normal")
					b2.remove_theme_color_override("font_color")
		)
		nat_btns.append(nb)
		grid.add_child(nb)

	var act := HBoxContainer.new()
	act.add_theme_constant_override("separation", 10)
	vb.add_child(act)
	var b_save := Button.new()
	b_save.text = "Guardar Perfil DT"
	b_save.focus_mode = Control.FOCUS_NONE
	b_save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.style_primary_button(b_save, UiTheme.COL_GOLD)
	b_save.pressed.connect(func() -> void:
		var cur := ShopDataScript.load_state()
		var clean_n := edit_name.text.strip_edges()
		if not clean_n.is_empty():
			cur["manager_name"] = clean_n
		cur["manager_nation"] = sel_nat[0]
		cur["manager_flag"] = sel_nat[1]
		ShopDataScript.save_state(cur)
		AudioManager.play_sfx("confirm")
		overlay.queue_free()
		_rebuild_screen()
	)
	act.add_child(b_save)
	var b_cancel := Button.new()
	b_cancel.text = "Cancelar"
	b_cancel.focus_mode = Control.FOCUS_NONE
	b_cancel.pressed.connect(func() -> void:
		overlay.queue_free()
	)
	act.add_child(b_cancel)


func _build_tab_seleccion(parent: Control) -> void:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	parent.add_child(vb)

	var cur_nt_id := _safe_nt_id()
	if cur_nt_id.is_empty() or not GameData.clubs.has(cur_nt_id):
		# Show confederation logos + current random invitation letter!
		var hdr := Label.new()
		hdr.text = "🌍 SELECCIÓN NACIONAL Y CONFEDERACIONES"
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(hdr, 18, UiTheme.COL_GOLD)
		vb.add_child(hdr)

		var conf_row := HBoxContainer.new()
		conf_row.alignment = BoxContainer.ALIGNMENT_CENTER
		conf_row.add_theme_constant_override("separation", 16)
		vb.add_child(conf_row)
		for cname in ["CONMEBOL", "UEFA", "CAF", "AFC", "CONCACAF", "OFC"]:
			var cv := VBoxContainer.new()
			cv.alignment = BoxContainer.ALIGNMENT_CENTER
			cv.add_child(NTDataScript.get_conf_logo(cname, 42))
			var cl := Label.new()
			cl.text = cname
			cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UiTheme.style_heading(cl, 9, UiTheme.COL_TEXT_MUTED)
			cv.add_child(cl)
			conf_row.add_child(cv)

		var offer_id := _ensure_random_nt_offer()
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.11, 0.19, 0.96), Color(0.24, 0.88, 0.96), 14, 20, 16, 2))
		vb.add_child(card)
		var ov := VBoxContainer.new()
		ov.alignment = BoxContainer.ALIGNMENT_CENTER
		ov.add_theme_constant_override("separation", 10)
		card.add_child(ov)
		if not offer_id.is_empty() and GameData.clubs.has(offer_id):
			var oc := GameData.get_club(offer_id)
			var ocomp := "Copa del Mundo" if (CareerManager.season % 2) == 0 else str(oc.get("continental_comp", "Copa del Mundo"))
			var oh := HBoxContainer.new()
			oh.alignment = BoxContainer.ALIGNMENT_CENTER
			oh.add_theme_constant_override("separation", 16)
			oh.add_child(NTDataScript.get_flag_badge(oc, 68))
			oh.add_child(NTDataScript.get_conf_logo(str(oc.get("confederation", "UEFA")), 52))
			ov.add_child(oh)
			var msg := Label.new()
			msg.text = "📩 CARTA OFICIAL DE LA FEDERACIÓN DE %s\nTe invitamos a dirigir la Selección en %s (%s)." % [str(oc.get("name", "")).to_upper(), ocomp, str(oc.get("confederation", ""))]
			msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UiTheme.style_heading(msg, 14, Color.WHITE)
			ov.add_child(msg)
			var btns := HBoxContainer.new()
			btns.alignment = BoxContainer.ALIGNMENT_CENTER
			btns.add_theme_constant_override("separation", 14)
			ov.add_child(btns)
			var ba := Button.new()
			ba.text = "✓ Aceptar Invitación"
			ba.custom_minimum_size = Vector2(180, 40)
			UiTheme.style_primary_button(ba, UiTheme.COL_ACCENT)
			ba.pressed.connect(func() -> void:
				AudioManager.play_sfx("confirm")
				_safe_accept_nt(offer_id)
				ShopDataScript.unlock_achievement("nt_coach", self)
				status_toast = "🌍 ¡Nombrado DT de %s!" % str(oc.get("name", ""))
				_rebuild_screen()
			)
			btns.add_child(ba)
			var bd := Button.new()
			bd.text = "✕ Rechazar"
			bd.custom_minimum_size = Vector2(130, 40)
			bd.pressed.connect(func() -> void:
				AudioManager.play_sfx("click")
				_reject_nt_offer()
				_rebuild_screen()
			)
			btns.add_child(bd)
		else:
			var wl := Label.new()
			wl.text = "📭 No tienes ofertas de Selección pendientes en este momento.\nAvanza jornadas para recibir una nueva carta oficial."
			wl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			UiTheme.style_heading(wl, 14, UiTheme.COL_TEXT_MUTED)
			ov.add_child(wl)
		return

	# Active National Team Dashboard
	var nt_c := GameData.get_club(cur_nt_id)
	var nt_conf := str(nt_c.get("confederation", "CONMEBOL"))
	var nt_comp := _safe_nt_comp()
	var rival_id := _safe_nt_rival()
	var rival_c := GameData.get_club(rival_id)

	var top_p := PanelContainer.new()
	top_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.06, 0.11, 0.20, 0.96), UiTheme.COL_GOLD, 12, 16, 12, 2))
	vb.add_child(top_p)
	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 14)
	top_p.add_child(th)
	th.add_child(NTDataScript.get_flag_badge(nt_c, 64))
	th.add_child(NTDataScript.get_conf_logo(nt_conf, 48))
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(tv)
	var tt := Label.new()
	tt.text = "SELECCIÓN DE %s  (OVR %d)" % [str(nt_c.get("name", "")).to_upper(), int(nt_c.get("ovr", 82))]
	UiTheme.style_heading(tt, 18, Color.WHITE)
	tv.add_child(tt)
	var ts := Label.new()
	ts.text = "%s  •  Torneo: %s  •  Próximo rival: vs %s" % [nt_conf, nt_comp, str(rival_c.get("name", "Rival"))]
	UiTheme.style_heading(ts, 12, UiTheme.COL_GOLD)
	tv.add_child(ts)

	# Confederation-only tournament table (strictly no mixed confederations!)
	var conf_p := PanelContainer.new()
	conf_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.09, 0.16, 0.94), Color(0.24, 0.36, 0.48, 0.7), 10, 12, 8, 1))
	vb.add_child(conf_p)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 4)
	conf_p.add_child(cv)
	var ch := Label.new()
	var is_wc_finals_now := (CareerManager.season % 2) == 0 and CareerManager.matchday > 8
	ch.text = "TABLA %s — %s" % ["MUNDIAL (FASE FINAL)" if is_wc_finals_now else nt_conf, nt_comp.to_upper()]
	UiTheme.style_heading(ch, 12, UiTheme.COL_ACCENT)
	cv.add_child(ch)
	var conf_teams: Array[Dictionary] = []
	for nt_entry in NTDataScript.get_all_teams():
		if is_wc_finals_now or str(nt_entry.get("confederation", "")) == nt_conf:
			conf_teams.append(nt_entry)
	var c_pj := mini(6, int(CareerManager.matchday / 2))
	var c_rng := RandomNumberGenerator.new()
	c_rng.seed = hash("%s_%s_s%d" % [nt_conf, nt_comp, CareerManager.season])
	for ci in range(conf_teams.size()):
		var ct: Dictionary = conf_teams[ci]
		var cw := 0
		var cd := 0
		var cl := 0
		for _m in range(c_pj):
			var roll := c_rng.randi_range(0, 100)
			if roll < 45 + (int(ct.get("ovr", 80)) - 81) * 3:
				cw += 1
			elif roll < 72:
				cd += 1
			else:
				cl += 1
		var row_c := HBoxContainer.new()
		row_c.add_theme_constant_override("separation", 8)
		cv.add_child(row_c)
		row_c.add_child(NTDataScript.get_flag_badge(ct, 24))
		var nm_c := Label.new()
		nm_c.text = "%s (%s)" % [str(ct.get("name", "")), str(ct.get("confederation", ""))]
		nm_c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm_c.add_theme_font_size_override("font_size", 11)
		nm_c.add_theme_color_override("font_color", UiTheme.COL_GOLD if str(ct.get("id", "")) == cur_nt_id else Color.WHITE)
		row_c.add_child(nm_c)
		var st_c := Label.new()
		st_c.text = "%dPJ  %dG-%dE-%dP  %dPTS" % [c_pj, cw, cd, cl, cw * 3 + cd]
		st_c.add_theme_font_size_override("font_size", 11)
		st_c.add_theme_color_override("font_color", UiTheme.COL_ACCENT if ci < 2 else UiTheme.COL_TEXT_MUTED)
		row_c.add_child(st_c)

	var bp := Button.new()
	bp.text = "▶ JUGAR %s" % nt_comp.to_upper()
	bp.custom_minimum_size = Vector2(210, 44)
	UiTheme.style_primary_button(bp, UiTheme.COL_ACCENT)
	bp.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		GameData.match_config = {
			"mode": "exhibition",
			"home_id": cur_nt_id,
			"away_id": rival_id,
			"weather": "soleado",
			"duration_sec": float(GameData.user_settings.get("duration_sec", 120.0)),
			"difficulty": str(GameData.user_settings.get("difficulty", "aficionado")),
			"control_mode": "jugador",
			"competition": nt_comp,
			"drill_type": "target_shot",
			"start_home_score": 0,
			"start_away_score": 0,
			"start_minute": 0,
			"comeback_title": "",
		}
		get_tree().change_scene_to_file("res://scenes/match_3d.tscn")
	)
	th.add_child(bp)

	# International Calendar & Real 16-Player Squad
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 12)
	vb.add_child(split)

	var cal_v := VBoxContainer.new()
	cal_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cal_v.add_theme_constant_override("separation", 6)
	split.add_child(cal_v)
	var ct := Label.new()
	ct.text = "CALENDARIO INTERNACIONAL — %s" % nt_comp.to_upper()
	UiTheme.style_heading(ct, 13, Color(0.24, 0.88, 0.96))
	cal_v.add_child(ct)
	for rnd in ["Fecha 1 (Grupos)", "Fecha 2 (Grupos)", "Cuartos de Final", "Semifinal", "Gran Final"]:
		var rp := PanelContainer.new()
		rp.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.09, 0.15, 0.85), Color(0.24, 0.36, 0.48, 0.6), 8, 10, 6, 1))
		cal_v.add_child(rp)
		var rl := Label.new()
		rl.text = "📅 %s  —  %s vs %s" % [rnd, str(nt_c.get("short", "")), str(rival_c.get("short", "RIV")) if rnd == "Fecha 1 (Grupos)" else "Por definir"]
		rl.add_theme_font_size_override("font_size", 11)
		rp.add_child(rl)

	var sq_v := VBoxContainer.new()
	sq_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(sq_v)
	var st := Label.new()
	st.text = "CONVOCATORIA REAL (16 JUGADORES)"
	UiTheme.style_heading(st, 13, UiTheme.COL_GOLD)
	sq_v.add_child(st)
	var sq_sc := ScrollContainer.new()
	sq_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sq_v.add_child(sq_sc)
	var sq_list := VBoxContainer.new()
	sq_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sq_list.add_theme_constant_override("separation", 3)
	sq_sc.add_child(sq_list)
	for p in NTDataScript.get_squad(cur_nt_id):
		var pl := Label.new()
		pl.text = "#%02d [%s] %s  —  OVR %d" % [int(p["number"]), str(p["pos"]), str(p["name"]), int(p["ovr"])]
		UiTheme.style_mono(pl, 11, Color.WHITE if bool(p["starter"]) else UiTheme.COL_TEXT_MUTED)
		sq_list.add_child(pl)
