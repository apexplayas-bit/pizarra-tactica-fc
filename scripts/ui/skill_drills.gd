extends Control
## Expanded Skill Drills (Pruebas de Habilidad 3D) selection screen with 5 drills.

func _ready() -> void:
	theme = UiTheme.theme_main
	AudioManager.set_menu_music()
	var _ts_sd := load("res://scripts/ui/touch_scroll.gd")
	if _ts_sd != null:
		add_child(_ts_sd.new())
	_build_ui()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = UiTheme.COL_BG_DARK
	add_child(bg)

	var top_acc := ColorRect.new()
	top_acc.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_acc.custom_minimum_size = Vector2(0, 4)
	top_acc.color = UiTheme.COL_INFO
	add_child(top_acc)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	margin.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	var b_back := Button.new()
	b_back.text = "← Menú"
	b_back.custom_minimum_size = Vector2(106, 40)
	b_back.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)
	hdr.add_child(b_back)

	var title := Label.new()
	title.text = "PRUEBAS DE HABILIDAD 3D"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(title, 28, UiTheme.COL_INFO)
	hdr.add_child(title)

	var sp := Control.new()
	sp.custom_minimum_size = Vector2(106, 0)
	hdr.add_child(sp)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	vb.add_child(grid)

	var rec := CareerManager.records
	var drills := [
		{
			"id": "target_shot", "name": "TIRO AL BLANCO",
			"desc": "Apunta y dispara al aro dorado móvil en la portería. Encadena aciertos para multiplicar tu combo.",
			"best": int(rec.get("best_drill_target", 0)),
			"color": UiTheme.COL_GOLD,
		},
		{
			"id": "slalom", "name": "SLALOM DE REGATE",
			"desc": "Conduce el balón a toda velocidad por las puertas iluminadas y define con un gol al final.",
			"best": int(rec.get("best_drill_slalom", 0)),
			"color": UiTheme.COL_ACCENT,
		},
		{
			"id": "precision_pass", "name": "PASES DE PRECISIÓN",
			"desc": "Encuentra al compañero marcado con el aro celeste y conecta pases precisos en movimiento.",
			"best": int(rec.get("best_drill_pass", 0)),
			"color": UiTheme.COL_INFO,
		},
		{
			"id": "free_kick_drill", "name": "TIROS LIBRES CON BARRERA",
			"desc": "Supera la barrera con Tiro Colocado (O/F) y clava el balón en el aro dorado.",
			"best": int(rec.get("best_drill_fk", 0)),
			"color": UiTheme.COL_PURPLE,
		},
		{
			"id": "crossing_drill", "name": "CENTROS Y VOLEAS",
			"desc": "Envía centros precisos desde la banda para que tu delantero remate de volea.",
			"best": int(rec.get("best_drill_cross", 0)),
			"color": Color(0.96, 0.48, 0.16),
		},
	]

	for d in drills:
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var col: Color = d["color"]
		panel.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(col, UiTheme.COL_PANEL, 14, 18, 16))
		grid.add_child(panel)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 10)
		panel.add_child(cv)

		var tl := Label.new()
		tl.text = str(d["name"])
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(tl, 18, col)
		cv.add_child(tl)

		var dl := Label.new()
		dl.text = str(d["desc"])
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		dl.add_theme_font_size_override("font_size", 14)
		dl.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
		cv.add_child(dl)

		var bl := Label.new()
		bl.text = "Mejor Puntaje: %d pts" % int(d["best"])
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_mono(bl, 14, Color.WHITE)
		cv.add_child(bl)

		var btn := Button.new()
		btn.text = "Iniciar Prueba"
		btn.custom_minimum_size = Vector2(0, 42)
		UiTheme.style_primary_button(btn, col)
		var did := str(d["id"])
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("confirm")
			GameData.match_config = {
				"mode": "skill_drill",
				"home_id": CareerManager.club_id if CareerManager.has_career else "EC_00",
				"away_id": "ES_00",
				"weather": "soleado",
				"duration_sec": 45.0,
				"difficulty": str(GameData.user_settings.get("difficulty", "aficionado")),
				"control_mode": "jugador",
				"competition": "Prueba de Habilidad",
				"drill_type": did,
				"start_home_score": 0, "start_away_score": 0, "start_minute": 0, "comeback_title": "",
			}
			get_tree().change_scene_to_file("res://scenes/match_3d.tscn")
		)
		cv.add_child(btn)
