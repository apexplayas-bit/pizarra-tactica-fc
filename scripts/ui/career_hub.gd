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


func _ready() -> void:
	theme = UiTheme.theme_main
	AudioManager.set_menu_music()
	_rebuild_screen()


func _rebuild_screen() -> void:
	for ch in get_children():
		ch.queue_free()

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = UiTheme.COL_BG_DARK
	add_child(bg)

	var top_bar_line := ColorRect.new()
	top_bar_line.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_bar_line.custom_minimum_size = Vector2(0, 4)
	top_bar_line.color = UiTheme.COL_ACCENT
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

	# Top Club Broadcast Header
	var top_p := PanelContainer.new()
	top_p.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_ACCENT, UiTheme.COL_PANEL_LIGHT, 12, 16, 10))
	vb.add_child(top_p)

	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 12)
	top_p.add_child(top_h)

	top_h.add_child(UiTheme.create_club_badge(club, 48))

	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_h.add_child(title_v)
	var nat_tag := ("  |  🌍 " + CareerManager.national_team) if not CareerManager.national_team.is_empty() else ""
	var cname := Label.new()
	cname.text = "%s  (OVR %d)%s" % [str(club["name"]), CareerManager.get_team_ovr(), nat_tag]
	UiTheme.style_heading(cname, 19, Color.WHITE)
	title_v.add_child(cname)
	var csub := Label.new()
	csub.text = "%s  •  Temp. %d  •  Jornada %d/%d  •  Moral %d%%  •  Química %d%%" % [
		str(lg["name"]), CareerManager.season,
		mini(CareerManager.matchday, CareerManager.total_matchdays), CareerManager.total_matchdays,
		CareerManager.morale, CareerManager.chemistry
	]
	csub.add_theme_font_size_override("font_size", 12)
	csub.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	title_v.add_child(csub)

	var bud_pill := PanelContainer.new()
	UiTheme.style_pill(bud_pill, UiTheme.COL_GOLD)
	top_h.add_child(bud_pill)
	var bud_lbl := Label.new()
	bud_lbl.text = "$%.1fM" % CareerManager.budget
	UiTheme.style_mono(bud_lbl, 17, UiTheme.COL_GOLD)
	bud_pill.add_child(bud_lbl)

	var btn_slots := Button.new()
	btn_slots.text = "Ranura %d" % (CareerManager.active_slot + 1)
	btn_slots.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		CareerManager.save_now()
		CareerManager.has_career = false
		_rebuild_screen()
	)
	top_h.add_child(btn_slots)

	var btn_menu := Button.new()
	btn_menu.text = "Menú"
	btn_menu.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		CareerManager.save_now()
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)
	top_h.add_child(btn_menu)

	# 6 Sleek Navigation Tabs
	var tab_bar := HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 6)
	vb.add_child(tab_bar)

	var tabs := [
		["inicio", "Inicio"],
		["plantilla", "Plantilla y Entreno"],
		["fichajes", "Fichajes y Rumores"],
		["cantera", "Cantera"],
		["club", "Club y Finanzas"],
		["competiciones", "Competiciones"],
	]
	for t in tabs:
		var tb := Button.new()
		tb.text = str(t[1])
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 38)
		tb.add_theme_font_size_override("font_size", 13)
		if current_tab == str(t[0]):
			UiTheme.style_primary_button(tb, UiTheme.COL_ACCENT)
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
		UiTheme.style_heading(toast, 14, UiTheme.COL_ACCENT)
		vb.add_child(toast)

	var content := PanelContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(content)

	if CareerManager.season_finished:
		_build_season_summary_view(content)
		return

	match current_tab:
		"inicio": _build_tab_inicio(content)
		"plantilla": _build_tab_plantilla(content)
		"fichajes": _build_tab_fichajes(content)
		"cantera": _build_tab_cantera(content)
		"club": _build_tab_club(content)
		"competiciones": _build_tab_competiciones(content)


func _build_tab_inicio(parent: Control) -> void:
	var h := HBoxContainer.new()
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 16)
	parent.add_child(h)

	var my_c := GameData.get_club(CareerManager.club_id)
	var lg := GameData.get_league(CareerManager.league_id)
	var lid_str := str(CareerManager.league_id)

	# Compute current league rank & points safely
	var rank_str := "—"
	var pts_str := "0"
	CareerManager.sort_standings()
	var table: Array = CareerManager.standings
	for i in range(table.size()):
		if typeof(table[i]) == TYPE_DICTIONARY and str(table[i].get("club_id", "")) == CareerManager.club_id:
			rank_str = "%dº" % (i + 1)
			pts_str = str(int(table[i].get("pts", 0)))
			break

	# LEFT: Rich Matchday & Competition Card
	var left_card := PanelContainer.new()
	left_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_card.size_flags_stretch_ratio = 1.18
	left_card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.095, 0.17, 0.96), UiTheme.COL_ACCENT, 14, 18, 16, 2, true))
	h.add_child(left_card)

	var left_v := VBoxContainer.new()
	left_v.alignment = BoxContainer.ALIGNMENT_CENTER
	left_v.add_theme_constant_override("separation", 12)
	left_card.add_child(left_v)

	var fx := CareerManager.get_next_fixture()
	if not fx.is_empty():
		var opp := GameData.get_club(str(fx.get("opponent_id", "")))
		var comp_str := str(fx.get("comp", str(lg.get("name", "Liga"))))
		var is_home := bool(fx.get("is_home", true))
		var venue_name := str(my_c.get("stadium", "Estadio")) if is_home else str(opp.get("stadium", "Estadio"))

		# Competition Header with Official Logo & Trophy
		var comp_hdr := HBoxContainer.new()
		comp_hdr.alignment = BoxContainer.ALIGNMENT_CENTER
		comp_hdr.add_theme_constant_override("separation", 10)
		left_v.add_child(comp_hdr)

		var logo_p := UiTheme.get_competition_logo_path(comp_str, lid_str)
		if not logo_p.is_empty():
			comp_hdr.add_child(UiTheme.create_comp_logo(logo_p, 44, true))

		var comp_tv := VBoxContainer.new()
		comp_tv.alignment = BoxContainer.ALIGNMENT_CENTER
		comp_hdr.add_child(comp_tv)
		var clbl := Label.new()
		clbl.text = "PRÓXIMO PARTIDO  •  JORNADA %d/%d" % [mini(CareerManager.matchday, CareerManager.total_matchdays), CareerManager.total_matchdays]
		clbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(clbl, 12, UiTheme.COL_ACCENT)
		comp_tv.add_child(clbl)
		var cn_lbl := Label.new()
		cn_lbl.text = comp_str.to_upper()
		cn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(cn_lbl, 17, UiTheme.COL_GOLD)
		comp_tv.add_child(cn_lbl)

		var tr_p := UiTheme.get_trophy_path(comp_str, lid_str)
		if not tr_p.is_empty():
			comp_hdr.add_child(UiTheme.create_comp_logo(tr_p, 44, false))

		# Matchup Row with Real Club Crests
		var vs_row := HBoxContainer.new()
		vs_row.alignment = BoxContainer.ALIGNMENT_CENTER
		vs_row.add_theme_constant_override("separation", 22)
		left_v.add_child(vs_row)

		var h_box := VBoxContainer.new()
		h_box.alignment = BoxContainer.ALIGNMENT_CENTER
		h_box.add_child(UiTheme.create_club_badge(my_c, 84))
		var h_nm := Label.new()
		h_nm.text = str(my_c.get("name", "Local"))
		h_nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(h_nm, 15, Color.WHITE)
		h_box.add_child(h_nm)
		vs_row.add_child(h_box)

		var mid_vs := VBoxContainer.new()
		mid_vs.alignment = BoxContainer.ALIGNMENT_CENTER
		var vs_t := Label.new()
		vs_t.text = "VS"
		vs_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(vs_t, 24, UiTheme.COL_GOLD)
		mid_vs.add_child(vs_t)
		var ha_lbl := Label.new()
		ha_lbl.text = "LOCAL" if is_home else "VISITANTE"
		ha_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ha_lbl.add_theme_font_size_override("font_size", 11)
		ha_lbl.add_theme_color_override("font_color", UiTheme.COL_ACCENT if is_home else UiTheme.COL_INFO)
		mid_vs.add_child(ha_lbl)
		vs_row.add_child(mid_vs)

		var a_box := VBoxContainer.new()
		a_box.alignment = BoxContainer.ALIGNMENT_CENTER
		a_box.add_child(UiTheme.create_club_badge(opp, 84))
		var a_nm := Label.new()
		a_nm.text = str(opp.get("name", "Rival"))
		a_nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(a_nm, 15, Color.WHITE)
		a_box.add_child(a_nm)
		vs_row.add_child(a_box)

		var meta := Label.new()
		meta.text = "🏟 %s   •   Rival OVR %d   •   Clima: %s   •   %s" % [
			venue_name, int(opp.get("ovr", 75)), str(fx.get("weather", "soleado")).capitalize(), CareerManager.formation
		]
		meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		meta.add_theme_font_size_override("font_size", 12)
		meta.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
		left_v.add_child(meta)

		var act_row := HBoxContainer.new()
		act_row.alignment = BoxContainer.ALIGNMENT_CENTER
		act_row.add_theme_constant_override("separation", 12)
		left_v.add_child(act_row)

		var b_play := Button.new()
		b_play.text = "▶ ¡JUGAR EN 3D!"
		b_play.custom_minimum_size = Vector2(195, 48)
		UiTheme.style_primary_button(b_play, UiTheme.COL_ACCENT)
		b_play.pressed.connect(func() -> void:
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
		act_row.add_child(b_play)

		var b_sim := Button.new()
		b_sim.text = "⚡ Simular Partido"
		b_sim.custom_minimum_size = Vector2(175, 48)
		UiTheme.style_primary_button(b_sim, UiTheme.COL_GOLD)
		b_sim.pressed.connect(func() -> void:
			AudioManager.play_sfx("confirm")
			var res := CareerManager.simulate_next_match()
			if not res.is_empty():
				status_toast = "Resultado: %d - %d vs %s (+$%.1fM)" % [int(res["gf"]), int(res["ga"]), str(res["opponent"]), float(res["income"])]
			_rebuild_screen()
		)
		act_row.add_child(b_sim)
	else:
		var empty_l := Label.new()
		empty_l.text = "No hay más partidos pendientes en esta temporada.\nRevisa la pestaña Competiciones."
		empty_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(empty_l, 16, UiTheme.COL_GOLD)
		left_v.add_child(empty_l)

	# RIGHT: Competition Status Snapshot + Board Objectives + News
	var right_card := PanelContainer.new()
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.size_flags_stretch_ratio = 0.86
	right_card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.085, 0.15, 0.94), UiTheme.COL_BORDER, 14, 16, 14, 1))
	h.add_child(right_card)

	var right_v := VBoxContainer.new()
	right_v.add_theme_constant_override("separation", 9)
	right_card.add_child(right_v)

	# Quick Competition Stat Pills
	var stat_row := HBoxContainer.new()
	stat_row.add_theme_constant_override("separation", 8)
	right_v.add_child(stat_row)
	for st in [["POSICIÓN", rank_str, UiTheme.COL_GOLD], ["PUNTOS", pts_str, UiTheme.COL_ACCENT], ["TEMP.", "T%d" % CareerManager.season, UiTheme.COL_INFO]]:
		var sp := PanelContainer.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.08, 0.13, 0.22, 0.9), st[2], 8, 8, 6, 1))
		stat_row.add_child(sp)
		var sv := VBoxContainer.new()
		sv.alignment = BoxContainer.ALIGNMENT_CENTER
		sp.add_child(sv)
		var k := Label.new()
		k.text = str(st[0])
		k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		k.add_theme_font_size_override("font_size", 10)
		k.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
		sv.add_child(k)
		var v := Label.new()
		v.text = str(st[1])
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_mono(v, 18, st[2])
		sv.add_child(v)

	var oh := Label.new()
	oh.text = "OBJETIVOS DE LA DIRECTIVA"
	UiTheme.style_heading(oh, 14, UiTheme.COL_GOLD)
	right_v.add_child(oh)

	for bo in CareerManager.board_objectives:
		var done := bool(bo.get("done", false))
		var ol := Label.new()
		ol.text = "%s %s (+$%.1fM)" % ["✅" if done else "○", str(bo.get("label", "Objetivo")), float(bo.get("reward", 0.0))]
		ol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ol.add_theme_font_size_override("font_size", 12)
		ol.add_theme_color_override("font_color", UiTheme.COL_ACCENT if done else UiTheme.COL_TEXT)
		right_v.add_child(ol)

	var nh := Label.new()
	nh.text = "NOTICIAS DEL VESTUARIO"
	UiTheme.style_heading(nh, 14, UiTheme.COL_INFO)
	right_v.add_child(nh)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_v.add_child(sc)
	var nv := VBoxContainer.new()
	nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nv.add_theme_constant_override("separation", 5)
	sc.add_child(nv)
	for item in CareerManager.news_feed:
		var lbl := Label.new()
		lbl.text = "• " + item
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 13)
		nv.add_child(lbl)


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

	# Right: Squad List with Injury/Suspension/Loan badges
	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_child(sc)
	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 6)
	sc.add_child(sv)

	for p in CareerManager.squad:
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.08, 0.13, 0.22, 0.92), UiTheme.COL_BORDER, 8, 10, 5, 1))
		sv.add_child(row)
		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 8)
		row.add_child(rh)

		var pos_l := Label.new()
		pos_l.text = str(p["pos"])
		pos_l.custom_minimum_size = Vector2(40, 0)
		UiTheme.style_heading(pos_l, 13, UiTheme.COL_ACCENT)
		rh.add_child(pos_l)

		var extra_tag := ""
		if int(p.get("injured_weeks", 0)) > 0:
			extra_tag += " [🏥 %dj]" % int(p["injured_weeks"])
		if int(p.get("suspended_matches", 0)) > 0:
			extra_tag += " [🟥 Susp]"
		if str(p.get("contract_type", "permanent")) == "loan":
			extra_tag += " [Cedido]"

		var name_l := Label.new()
		name_l.text = "%s (%d)%s" % [str(p["name"]), int(p["age"]), extra_tag]
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_l.add_theme_font_size_override("font_size", 13)
		rh.add_child(name_l)

		var ovr_l := Label.new()
		ovr_l.text = "OVR %d | POT %d" % [int(p["ovr"]), int(p["pot"])]
		UiTheme.style_mono(ovr_l, 12, UiTheme.COL_GOLD)
		rh.add_child(ovr_l)

		var pid := str(p["id"])
		var b_st := Button.new()
		b_st.text = "Titular" if bool(p.get("starter", false)) else "Sup."
		b_st.custom_minimum_size = Vector2(72, 30)
		b_st.add_theme_font_size_override("font_size", 12)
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
		b_sell.custom_minimum_size = Vector2(68, 30)
		b_sell.add_theme_font_size_override("font_size", 12)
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

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(sc)
	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 6)
	sc.add_child(sv)

	for p in CareerManager.transfer_market:
		var pid := str(p["id"])
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.08, 0.13, 0.22, 0.92), UiTheme.COL_ACCENT if pid == neg_player_id else UiTheme.COL_BORDER, 8, 12, 6, 1))
		sv.add_child(row)
		var rv := VBoxContainer.new()
		rv.add_theme_constant_override("separation", 6)
		row.add_child(rv)

		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 10)
		rv.add_child(rh)

		var fl := TextureRect.new()
		fl.custom_minimum_size = Vector2(28, 19)
		fl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var fpath := str(p.get("from_flag", ""))
		if not fpath.is_empty() and ResourceLoader.exists(fpath):
			fl.texture = load(fpath)
		rh.add_child(fl)

		var info := Label.new()
		info.text = "[%s] %s (%d) — %s" % [str(p["pos"]), str(p["name"]), int(p["age"]), str(p.get("from_club_name", "Libre"))]
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rh.add_child(info)

		var asking := float(p.get("asking_price", p["value"]))
		var clause := float(p.get("release_clause", float(p["value"]) * 1.35))
		var loan_f := float(p.get("loan_fee", float(p["value"]) * 0.22))
		var stats := Label.new()
		stats.text = "OVR %d | Pide $%.1fM" % [int(p["ovr"]), asking]
		UiTheme.style_mono(stats, 12, UiTheme.COL_GOLD)
		rh.add_child(stats)

		var b_neg := Button.new()
		b_neg.text = "Negociar"
		b_neg.custom_minimum_size = Vector2(92, 32)
		UiTheme.style_primary_button(b_neg, UiTheme.COL_ACCENT)
		b_neg.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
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
	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 4)
	sc.add_child(sv)

	if comp_subtab == "liga":
		CareerManager.sort_standings()
		var hdr := Label.new()
		hdr.text = "POS   CLUB                                   PJ   G    E    P    DG   PTS"
		UiTheme.style_mono(hdr, 13, UiTheme.COL_GOLD)
		sv.add_child(hdr)
		for i in range(CareerManager.standings.size()):
			var r: Dictionary = CareerManager.standings[i]
			var c := GameData.get_club(str(r["club_id"]))
			var dg := int(r["gf"]) - int(r["gc"])
			var is_me := str(r["club_id"]) == CareerManager.club_id
			var line := Label.new()
			line.text = "%2d.   %-34s  %2d   %2d   %2d   %2d  %+3d   %3d" % [
				i + 1, str(c["name"]).left(34), int(r["pj"]), int(r["g"]), int(r["e"]), int(r["p"]), dg, int(r["pts"])
			]
			UiTheme.style_mono(line, 13, UiTheme.COL_ACCENT if is_me else UiTheme.COL_TEXT)
			sv.add_child(line)
	elif comp_subtab == "copa":
		var st_lbl := Label.new()
		st_lbl.text = "Estado en %s: %s" % [str(lg["cup_name"]), "En competencia" if CareerManager.domestic_cup_alive else "Eliminado"]
		UiTheme.style_heading(st_lbl, 16, UiTheme.COL_ACCENT if CareerManager.domestic_cup_alive else UiTheme.COL_DANGER)
		sv.add_child(st_lbl)
		for m in CareerManager.domestic_cup_matches:
			var ml := Label.new()
			ml.text = "• %s vs %s  →  %s (%s)" % [str(m["round"]), str(m["opponent"]), str(m["score"]), "Victoria" if bool(m["won"]) else "Derrota"]
			sv.add_child(ml)
	elif comp_subtab == "continental":
		var st_lbl := Label.new()
		st_lbl.text = "Estado en %s: %s" % [str(lg["cont_name"]), "En competencia" if CareerManager.cont_cup_alive else "Eliminado"]
		UiTheme.style_heading(st_lbl, 16, UiTheme.COL_ACCENT if CareerManager.cont_cup_alive else UiTheme.COL_DANGER)
		sv.add_child(st_lbl)
		for m in CareerManager.cont_cup_matches:
			var ml := Label.new()
			ml.text = "• %s vs %s  →  %s (%s)" % [str(m["round"]), str(m["opponent"]), str(m["score"]), "Victoria" if bool(m["won"]) else "Derrota"]
			sv.add_child(ml)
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
		gh.text = "\nGOLEADORES DE LA TEMPORADA"
		UiTheme.style_heading(gh, 15, UiTheme.COL_INFO)
		sv.add_child(gh)
		var sorted_sq := CareerManager.squad.duplicate()
		sorted_sq.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("goals", 0)) > int(b.get("goals", 0)))
		for p in sorted_sq:
			if int(p.get("goals", 0)) > 0:
				var gl := Label.new()
				gl.text = "• %s (%s) — %d goles" % [str(p["name"]), str(p["pos"]), int(p["goals"])]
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
