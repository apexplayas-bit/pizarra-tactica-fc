class_name SettingsOverlay
extends RefCounted
## Standalone OTA-updatable Settings Modal for Pizarra Táctica FC.
## Loaded via preload/class_name from scene scripts so ALL new settings
## (Match Speed, Touch Control Customization, Auto-Hide on Gamepad, OTA Updater)
## always appear immediately on base APK v1.0.0 without relying on UiTheme autoload!


const ShopDataScript := preload("res://scripts/data/shop_data.gd")


static func _persist_settings() -> void:
	GameData.save_settings()
	ShopDataScript.save_user_settings(GameData.user_settings)


static func open(parent: Node, on_closed: Callable = Callable()) -> Control:
	ShopDataScript.load_user_settings_into_game()
	var overlay := ColorRect.new()
	overlay.name = "SettingsModal"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.01, 0.025, 0.06, 0.80)
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	parent.add_child(overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(cc)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(590, 480)
	panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(UiTheme.COL_PANEL, UiTheme.COL_ACCENT, 16, 20, 14, 2, true))
	cc.add_child(panel)

	var outer_vb := VBoxContainer.new()
	outer_vb.add_theme_constant_override("separation", 10)
	panel.add_child(outer_vb)

	var title := Label.new()
	title.text = "CONFIGURACIÓN DEL JUEGO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(title, 20, UiTheme.COL_GOLD)
	outer_vb.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(540, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer_vb.add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 10)
	scroll.add_child(vb)

	# 1. Difficulty
	var d_lbl := Label.new()
	d_lbl.text = "Dificultad de la IA"
	UiTheme.style_heading(d_lbl, 14, UiTheme.COL_TEXT_MUTED)
	vb.add_child(d_lbl)

	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 6)
	vb.add_child(diff_row)
	var diff_btns: Array[Button] = []
	var diff_keys: Array[String] = ["principiante", "aficionado", "profesional", "leyenda"]
	for dk in diff_keys:
		var dinfo: Dictionary = GameData.DIFFICULTIES.get(dk, {"label": dk.capitalize()})
		var b := Button.new()
		b.text = str(dinfo.get("label", dk))
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 36)
		diff_row.add_child(b)
		diff_btns.append(b)

	var refresh_diff := func() -> void:
		var cur := str(GameData.user_settings.get("difficulty", "aficionado"))
		for i in range(diff_keys.size()):
			var b := diff_btns[i]
			if diff_keys[i] == cur:
				UiTheme.style_primary_button(b, UiTheme.COL_ACCENT)
			else:
				b.remove_theme_stylebox_override("normal")
				b.remove_theme_color_override("font_color")

	for i in range(diff_keys.size()):
		var k_c: String = diff_keys[i]
		diff_btns[i].pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			GameData.user_settings["difficulty"] = k_c
			_persist_settings()
			refresh_diff.call()
		)
	refresh_diff.call()

	# 2. Match Duration
	var dur_lbl := Label.new()
	dur_lbl.text = "Duración de Partido"
	UiTheme.style_heading(dur_lbl, 14, UiTheme.COL_TEXT_MUTED)
	vb.add_child(dur_lbl)

	var dur_row := HBoxContainer.new()
	dur_row.add_theme_constant_override("separation", 6)
	vb.add_child(dur_row)
	var dur_btns: Array[Button] = []
	for d_opt in GameData.MATCH_DURATIONS:
		var b := Button.new()
		b.text = str(d_opt["label"])
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 36)
		dur_row.add_child(b)
		dur_btns.append(b)

	var refresh_dur := func() -> void:
		var cur_sec := float(GameData.user_settings.get("duration_sec", 120.0))
		for i in range(GameData.MATCH_DURATIONS.size()):
			var b := dur_btns[i]
			if is_equal_approx(float(GameData.MATCH_DURATIONS[i]["sec"]), cur_sec):
				UiTheme.style_primary_button(b, UiTheme.COL_INFO)
			else:
				b.remove_theme_stylebox_override("normal")
				b.remove_theme_color_override("font_color")

	for i in range(GameData.MATCH_DURATIONS.size()):
		var sec_c := float(GameData.MATCH_DURATIONS[i]["sec"])
		dur_btns[i].pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			GameData.user_settings["duration_sec"] = sec_c
			_persist_settings()
			refresh_dur.call()
		)
	refresh_dur.call()

	# 2b. GRAPHICS QUALITY (FPS / Móvil)
	var gfx_lbl := Label.new()
	gfx_lbl.text = "📱 Calidad Gráfica (FPS)"
	UiTheme.style_heading(gfx_lbl, 14, UiTheme.COL_INFO)
	vb.add_child(gfx_lbl)
	var gfx_row := HBoxContainer.new()
	gfx_row.add_theme_constant_override("separation", 6)
	vb.add_child(gfx_row)
	var gfx_desc := Label.new()
	gfx_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gfx_desc.add_theme_font_size_override("font_size", 11)
	gfx_desc.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	var gfx_desc_map := {
		"bajo": "Máximo FPS en Android: sin sombras dinámicas, partículas reducidas, público optimizado y sin DOF.",
		"medio": "Equilibrado: sombras suaves, haces de reflectores, charcos en lluvia, banderas, DOF en goles y LOD.",
		"alto": "Calidad máxima: sombras extendidas, máximo detalle de césped/lluvia, 18 banderas y efectos completos.",
	}
	var gfx_opts: Array[String] = ["bajo", "medio", "alto"]
	var gfx_btns: Array[Button] = []
	for g_key in gfx_opts:
		var gb := Button.new()
		gb.text = g_key.capitalize()
		gb.focus_mode = Control.FOCUS_NONE
		gb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gb.custom_minimum_size = Vector2(0, 34)
		var g_c := g_key
		gb.pressed.connect(func() -> void:
			GameData.user_settings["gfx_quality"] = g_c
			_persist_settings()
			AudioManager.play_sfx("click")
			gfx_desc.text = str(gfx_desc_map.get(g_c, ""))
			for j in range(gfx_opts.size()):
				if gfx_opts[j] == g_c:
					UiTheme.style_primary_button(gfx_btns[j], UiTheme.COL_INFO)
				else:
					gfx_btns[j].remove_theme_stylebox_override("normal")
		)
		gfx_row.add_child(gb)
		gfx_btns.append(gb)
	var cur_gfx := str(GameData.user_settings.get("gfx_quality", "medio"))
	gfx_desc.text = str(gfx_desc_map.get(cur_gfx, ""))
	for j in range(gfx_opts.size()):
		if gfx_opts[j] == cur_gfx:
			UiTheme.style_primary_button(gfx_btns[j], UiTheme.COL_INFO)
	vb.add_child(gfx_desc)

	# 3. MATCH SPEED (Ritmo del Partido) — prominently visible!
	var spd_lbl := Label.new()
	spd_lbl.text = "⚡ Velocidad del Partido (Ritmo)"
	UiTheme.style_heading(spd_lbl, 14, UiTheme.COL_ACCENT)
	vb.add_child(spd_lbl)

	var spd_opts: Array[Dictionary] = [
		{"label": "Lenta (Táctica)", "val": 0.72},
		{"label": "Realista", "val": 0.82},
		{"label": "Rápida (Arcade)", "val": 1.00},
	]
	var spd_row := HBoxContainer.new()
	spd_row.add_theme_constant_override("separation", 6)
	vb.add_child(spd_row)
	var spd_btns: Array[Button] = []
	for s_opt in spd_opts:
		var b := Button.new()
		b.text = str(s_opt["label"])
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 38)
		spd_row.add_child(b)
		spd_btns.append(b)

	var refresh_spd := func() -> void:
		var cur_spd := float(GameData.user_settings.get("match_speed", 0.82))
		for i in range(spd_opts.size()):
			var b := spd_btns[i]
			if absf(float(spd_opts[i]["val"]) - cur_spd) < 0.04:
				UiTheme.style_primary_button(b, UiTheme.COL_ACCENT)
			else:
				b.remove_theme_stylebox_override("normal")
				b.remove_theme_color_override("font_color")

	for i in range(spd_opts.size()):
		var v_c := float(spd_opts[i]["val"])
		spd_btns[i].pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			GameData.user_settings["match_speed"] = v_c
			_persist_settings()
			refresh_spd.call()
		)
	refresh_spd.call()

	# 4. TOUCH CONTROLS & BLUETOOTH/USB-C GAMEPAD CARD — right near the top!
	var tc_card := PanelContainer.new()
	tc_card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.10, 0.16, 0.96), UiTheme.COL_ACCENT, 10, 14, 10, 2, false))
	vb.add_child(tc_card)

	var tc_vb := VBoxContainer.new()
	tc_vb.add_theme_constant_override("separation", 7)
	tc_card.add_child(tc_vb)

	var tc_head := HBoxContainer.new()
	tc_vb.add_child(tc_head)
	var tc_title := Label.new()
	tc_title.text = "🎮 CONTROLES TÁCTILES Y MANDO BT/USB-C"
	tc_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.style_heading(tc_title, 14, UiTheme.COL_ACCENT)
	tc_head.add_child(tc_title)

	var btn_tc_reset := Button.new()
	btn_tc_reset.text = "Restablecer"
	btn_tc_reset.focus_mode = Control.FOCUS_NONE
	btn_tc_reset.custom_minimum_size = Vector2(96, 28)
	tc_head.add_child(btn_tc_reset)

	var tc_specs: Array = [
		["Tamaño de Botones", "touch_scale", 0.72, 1.32, 0.04, 1.0, "%d%%", 100.0],
		["Opacidad", "touch_opacity", 0.35, 1.0, 0.05, 0.85, "%d%%", 100.0],
		["Altura Vertical", "touch_offset_y", 0.0, 60.0, 2.0, 0.0, "+%dpx", 1.0],
		["Margen Horizontal", "touch_margin_x", 0.0, 70.0, 2.0, 0.0, "+%dpx", 1.0],
	]
	var tc_sliders: Array[HSlider] = []
	for sp in tc_specs:
		var th := HBoxContainer.new()
		th.add_theme_constant_override("separation", 10)
		tc_vb.add_child(th)
		var tl := Label.new()
		tl.text = str(sp[0])
		tl.custom_minimum_size = Vector2(170, 0)
		th.add_child(tl)
		var sl := HSlider.new()
		sl.min_value = float(sp[2])
		sl.max_value = float(sp[3])
		sl.step = float(sp[4])
		sl.value = float(GameData.user_settings.get(str(sp[1]), float(sp[5])))
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		th.add_child(sl)
		tc_sliders.append(sl)
		var fmt_s := str(sp[6])
		var mult := float(sp[7])
		var vl := Label.new()
		vl.text = fmt_s % int(round(sl.value * mult))
		vl.custom_minimum_size = Vector2(54, 0)
		UiTheme.style_mono(vl, 13, UiTheme.COL_GOLD)
		th.add_child(vl)
		var k_tc := str(sp[1])
		sl.value_changed.connect(func(val: float) -> void:
			vl.text = fmt_s % int(round(val * mult))
			GameData.user_settings[k_tc] = val
			_persist_settings()
		)

	# Auto-hide touch controls when Bluetooth / USB-C controller is connected
	var ah_row := HBoxContainer.new()
	ah_row.add_theme_constant_override("separation", 8)
	tc_vb.add_child(ah_row)
	var ah_lbl := Label.new()
	ah_lbl.text = "Ocultar táctil si hay mando BT / USB-C"
	ah_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ah_lbl.add_theme_font_size_override("font_size", 12)
	ah_row.add_child(ah_lbl)
	var btn_ah := Button.new()
	btn_ah.focus_mode = Control.FOCUS_NONE
	btn_ah.custom_minimum_size = Vector2(110, 30)
	var update_ah := func() -> void:
		var on := bool(GameData.user_settings.get("auto_hide_touch_gamepad", true))
		btn_ah.text = "ACTIVADO" if on else "NO"
		if on:
			UiTheme.style_primary_button(btn_ah, UiTheme.COL_ACCENT)
		else:
			btn_ah.remove_theme_stylebox_override("normal")
			btn_ah.remove_theme_color_override("font_color")
	btn_ah.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameData.user_settings["auto_hide_touch_gamepad"] = not bool(GameData.user_settings.get("auto_hide_touch_gamepad", true))
		_persist_settings()
		update_ah.call()
	)
	update_ah.call()
	ah_row.add_child(btn_ah)

	var gp_cnt := Input.get_connected_joypads().size()
	var gp_hint := Label.new()
	gp_hint.text = "🕹 Mando detectado (%d conectado/s) | A Pase · B Tiro · X Centro · Y Filtrado · RB Sprint · LB Cambiar" % gp_cnt
	gp_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gp_hint.add_theme_font_size_override("font_size", 11)
	gp_hint.add_theme_color_override("font_color", UiTheme.COL_ACCENT if gp_cnt > 0 else UiTheme.COL_TEXT_MUTED)
	tc_vb.add_child(gp_hint)

	btn_tc_reset.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameData.user_settings["touch_scale"] = 1.0
		GameData.user_settings["touch_opacity"] = 0.85
		GameData.user_settings["touch_offset_y"] = 0.0
		GameData.user_settings["touch_margin_x"] = 0.0
		GameData.user_settings["joy_off_x"] = 0.0
		GameData.user_settings["joy_off_y"] = 0.0
		GameData.user_settings["pad_off_x"] = 0.0
		GameData.user_settings["pad_off_y"] = 0.0
		GameData.user_settings["auto_hide_touch_gamepad"] = true
		_persist_settings()
		tc_sliders[0].value = 1.0
		tc_sliders[1].value = 0.85
		tc_sliders[2].value = 0.0
		tc_sliders[3].value = 0.0
		update_ah.call()
	)

	var btn_edit_hud := Button.new()
	btn_edit_hud.text = "🎛 Personalizar Tamaño y Posición (Arrastrar en Pantalla)"
	btn_edit_hud.focus_mode = Control.FOCUS_NONE
	btn_edit_hud.custom_minimum_size = Vector2(0, 38)
	UiTheme.style_primary_button(btn_edit_hud, UiTheme.COL_INFO)
	btn_edit_hud.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		_open_controls_editor(overlay, func() -> void:
			tc_sliders[0].value = float(GameData.user_settings.get("touch_scale", 1.0))
			tc_sliders[1].value = float(GameData.user_settings.get("touch_opacity", 0.85))
			tc_sliders[2].value = float(GameData.user_settings.get("touch_offset_y", 0.0))
			tc_sliders[3].value = float(GameData.user_settings.get("touch_margin_x", 0.0))
		)
	)
	tc_vb.add_child(btn_edit_hud)

	# 5. Volumes
	var vol_specs: Array = [
		["Volumen de Música", "music_vol", func(v: float) -> void: AudioManager.set_music_volume(v)],
		["Volumen de Efectos (SFX)", "sfx_vol", func(v: float) -> void: AudioManager.set_sfx_volume(v)],
		["Volumen de Estadio / Público", "crowd_vol", func(v: float) -> void: AudioManager.set_crowd_volume(v)],
	]
	for spec in vol_specs:
		var vh := HBoxContainer.new()
		vh.add_theme_constant_override("separation", 10)
		vb.add_child(vh)
		var vl := Label.new()
		vl.text = str(spec[0])
		vl.custom_minimum_size = Vector2(220, 0)
		vh.add_child(vl)
		var sl := HSlider.new()
		sl.min_value = 0.0
		sl.max_value = 1.0
		sl.step = 0.05
		sl.value = float(GameData.user_settings.get(str(spec[1]), 0.8))
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vh.add_child(sl)
		var pct := Label.new()
		pct.text = "%d%%" % int(round(sl.value * 100.0))
		pct.custom_minimum_size = Vector2(46, 0)
		UiTheme.style_mono(pct, 13, UiTheme.COL_GOLD)
		vh.add_child(pct)
		var k_vol := str(spec[1])
		var cb: Callable = spec[2]
		sl.value_changed.connect(func(val: float) -> void:
			pct.text = "%d%%" % int(round(val * 100.0))
			GameData.user_settings[k_vol] = val
			cb.call(val)
			_persist_settings()
		)

	# 6. Radar Toggle
	var rad_row := HBoxContainer.new()
	vb.add_child(rad_row)
	var rad_lbl := Label.new()
	rad_lbl.text = "Mostrar Radar Táctico en Partido"
	rad_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rad_row.add_child(rad_lbl)
	var btn_rad := Button.new()
	btn_rad.focus_mode = Control.FOCUS_NONE
	btn_rad.custom_minimum_size = Vector2(110, 34)
	var update_rad := func() -> void:
		var on := bool(GameData.user_settings.get("show_radar", true))
		btn_rad.text = "ACTIVADO" if on else "OCULTO"
		if on:
			UiTheme.style_primary_button(btn_rad, UiTheme.COL_ACCENT)
		else:
			btn_rad.remove_theme_stylebox_override("normal")
			btn_rad.remove_theme_color_override("font_color")
	btn_rad.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameData.user_settings["show_radar"] = not bool(GameData.user_settings.get("show_radar", true))
		_persist_settings()
		update_rad.call()
	)
	update_rad.call()
	rad_row.add_child(btn_rad)

	# 7. OTA Updater Card (GitHub Releases)
	_append_ota_card(overlay, vb)

	var btn_close := Button.new()
	btn_close.text = "Guardar y Cerrar"
	btn_close.focus_mode = Control.FOCUS_NONE
	btn_close.custom_minimum_size = Vector2(0, 40)
	UiTheme.style_primary_button(btn_close, UiTheme.COL_GOLD)
	btn_close.pressed.connect(func() -> void:
		_persist_settings()
		AudioManager.play_sfx("confirm")
		overlay.queue_free()
		if on_closed.is_valid():
			on_closed.call()
	)
	outer_vb.add_child(btn_close)
	return overlay


static func _open_controls_editor(parent: Node, on_saved: Callable = Callable()) -> Control:
	var ed := ColorRect.new()
	ed.name = "ControlsEditor"
	ed.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ed.color = Color(0.03, 0.16, 0.08, 0.94)
	ed.process_mode = Node.PROCESS_MODE_ALWAYS
	parent.add_child(ed)

	# Faint pitch markings for visual context
	var mid_line := ColorRect.new()
	mid_line.color = Color(1, 1, 1, 0.18)
	mid_line.set_anchors_preset(Control.PRESET_CENTER_TOP)
	mid_line.offset_left = -2
	mid_line.offset_right = 2
	mid_line.anchor_bottom = 1.0
	ed.add_child(mid_line)

	var hdr := Label.new()
	hdr.text = "ARRASTRA EL JOYSTICK Y LOS BOTONES DONDE PREFIERAS"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hdr.offset_top = 18
	UiTheme.style_heading(hdr, 18, UiTheme.COL_GOLD)
	ed.add_child(hdr)

	var cur_scale := clampf(float(GameData.user_settings.get("touch_scale", 1.0)), 0.72, 1.32)
	var cur_alpha := clampf(float(GameData.user_settings.get("touch_opacity", 0.85)), 0.35, 1.0)
	var jx := float(GameData.user_settings.get("joy_off_x", 0.0))
	var jy := float(GameData.user_settings.get("joy_off_y", 0.0))
	var px := float(GameData.user_settings.get("pad_off_x", 0.0))
	var py := float(GameData.user_settings.get("pad_off_y", 0.0))

	# Draggable Joystick preview
	var joy_box := PanelContainer.new()
	joy_box.custom_minimum_size = Vector2(150, 150) * cur_scale
	joy_box.position = Vector2(clampf(95.0 + jx, 12.0, 520.0), clampf(470.0 + jy, 140.0, 620.0))
	joy_box.modulate.a = cur_alpha
	joy_box.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.08, 0.90, 0.54, 0.25), UiTheme.COL_ACCENT, 75, 6, 6, 3))
	var jl := Label.new()
	jl.text = "JOYSTICK\n(Arrastrar)"
	jl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	jl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiTheme.style_heading(jl, 12, Color.WHITE)
	joy_box.add_child(jl)
	ed.add_child(joy_box)

	# Draggable Action Pad preview
	var pad_box := PanelContainer.new()
	pad_box.custom_minimum_size = Vector2(240, 175) * cur_scale
	pad_box.position = Vector2(clampf(960.0 + px, 640.0, 1180.0), clampf(455.0 + py, 140.0, 610.0))
	pad_box.modulate.a = cur_alpha
	pad_box.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.14, 0.62, 0.96, 0.25), UiTheme.COL_INFO, 26, 6, 6, 3))
	var pl := Label.new()
	pl.text = "BOTONES DE ACCIÓN\nTIRO • PASE • SPRINT\n(Arrastrar)"
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiTheme.style_heading(pl, 12, Color.WHITE)
	pad_box.add_child(pl)
	ed.add_child(pad_box)

	var drag_state := {"target": ""}
	joy_box.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			if ev.button_index == MOUSE_BUTTON_LEFT:
				drag_state["target"] = "joy" if ev.pressed else ""
		elif ev is InputEventScreenTouch:
			drag_state["target"] = "joy" if ev.pressed else ""
		elif (ev is InputEventMouseMotion or ev is InputEventScreenDrag) and drag_state["target"] == "joy":
			joy_box.position.x = clampf(joy_box.position.x + ev.relative.x, 12.0, 520.0)
			joy_box.position.y = clampf(joy_box.position.y + ev.relative.y, 130.0, 620.0)
	)
	pad_box.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			if ev.button_index == MOUSE_BUTTON_LEFT:
				drag_state["target"] = "pad" if ev.pressed else ""
		elif ev is InputEventScreenTouch:
			drag_state["target"] = "pad" if ev.pressed else ""
		elif (ev is InputEventMouseMotion or ev is InputEventScreenDrag) and drag_state["target"] == "pad":
			pad_box.position.x = clampf(pad_box.position.x + ev.relative.x, 620.0, 1200.0)
			pad_box.position.y = clampf(pad_box.position.y + ev.relative.y, 130.0, 620.0)
	)

	# Bottom compact toolbar inside editor
	var bar := PanelContainer.new()
	bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	bar.position = Vector2(270, 60)
	bar.custom_minimum_size = Vector2(740, 0)
	bar.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.08, 0.14, 0.96), UiTheme.COL_ACCENT, 12, 16, 12, 2))
	ed.add_child(bar)
	var bvb := VBoxContainer.new()
	bvb.add_theme_constant_override("separation", 8)
	bar.add_child(bvb)

	var sl_row := HBoxContainer.new()
	sl_row.add_theme_constant_override("separation", 12)
	bvb.add_child(sl_row)
	var s_lbl := Label.new()
	s_lbl.text = "Tamaño: %d%%" % int(round(cur_scale * 100.0))
	s_lbl.custom_minimum_size = Vector2(110, 0)
	sl_row.add_child(s_lbl)
	var sc_sl := HSlider.new()
	sc_sl.min_value = 0.72
	sc_sl.max_value = 1.32
	sc_sl.step = 0.04
	sc_sl.value = cur_scale
	sc_sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc_sl.value_changed.connect(func(v: float) -> void:
		s_lbl.text = "Tamaño: %d%%" % int(round(v * 100.0))
		joy_box.custom_minimum_size = Vector2(150, 150) * v
		joy_box.size = joy_box.custom_minimum_size
		pad_box.custom_minimum_size = Vector2(240, 175) * v
		pad_box.size = pad_box.custom_minimum_size
	)
	sl_row.add_child(sc_sl)

	var a_lbl := Label.new()
	a_lbl.text = "Opacidad: %d%%" % int(round(cur_alpha * 100.0))
	a_lbl.custom_minimum_size = Vector2(115, 0)
	sl_row.add_child(a_lbl)
	var al_sl := HSlider.new()
	al_sl.min_value = 0.35
	al_sl.max_value = 1.0
	al_sl.step = 0.05
	al_sl.value = cur_alpha
	al_sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	al_sl.value_changed.connect(func(v: float) -> void:
		a_lbl.text = "Opacidad: %d%%" % int(round(v * 100.0))
		joy_box.modulate.a = v
		pad_box.modulate.a = v
	)
	sl_row.add_child(al_sl)

	var pre_row := HBoxContainer.new()
	pre_row.add_theme_constant_override("separation", 8)
	bvb.add_child(pre_row)
	var presets := [
		["Clásico FC", 1.0, 0.0, 0.0, 0.0, 0.0],
		["Compacto", 0.84, -30.0, 35.0, 40.0, 35.0],
		["Amplio", 1.18, 20.0, -25.0, -45.0, -25.0],
		["Pulgar Alto", 1.0, 35.0, -90.0, -35.0, -90.0],
	]
	for pr in presets:
		var pb := Button.new()
		pb.text = str(pr[0])
		pb.focus_mode = Control.FOCUS_NONE
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var p_sc := float(pr[1])
		var p_jx := float(pr[2])
		var p_jy := float(pr[3])
		var p_px := float(pr[4])
		var p_py := float(pr[5])
		pb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			sc_sl.value = p_sc
			joy_box.position = Vector2(clampf(95.0 + p_jx, 12.0, 520.0), clampf(470.0 + p_jy, 140.0, 620.0))
			pad_box.position = Vector2(clampf(960.0 + p_px, 640.0, 1180.0), clampf(455.0 + p_py, 140.0, 610.0))
		)
		pre_row.add_child(pb)

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 10)
	bvb.add_child(act_row)
	var b_cancel := Button.new()
	b_cancel.text = "Cancelar"
	b_cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_cancel.pressed.connect(func() -> void: ed.queue_free())
	act_row.add_child(b_cancel)

	var b_save := Button.new()
	b_save.text = "✓ Guardar Disposición"
	b_save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.style_primary_button(b_save, UiTheme.COL_ACCENT)
	b_save.pressed.connect(func() -> void:
		GameData.user_settings["touch_scale"] = sc_sl.value
		GameData.user_settings["touch_opacity"] = al_sl.value
		GameData.user_settings["joy_off_x"] = clampf(joy_box.position.x - 95.0, -80.0, 160.0)
		GameData.user_settings["joy_off_y"] = clampf(joy_box.position.y - 470.0, -140.0, 70.0)
		GameData.user_settings["pad_off_x"] = clampf(pad_box.position.x - 960.0, -180.0, 90.0)
		GameData.user_settings["pad_off_y"] = clampf(pad_box.position.y - 455.0, -140.0, 70.0)
		_persist_settings()
		AudioManager.play_sfx("confirm")
		ed.queue_free()
		if on_saved.is_valid():
			on_saved.call()
	)
	act_row.add_child(b_save)
	return ed


static func _append_ota_card(overlay: Node, vb: VBoxContainer) -> void:
	var upd_card := PanelContainer.new()
	upd_card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.09, 0.16, 0.95), UiTheme.COL_INFO, 10, 14, 10, 1, false))
	vb.add_child(upd_card)
	var upd_vb := VBoxContainer.new()
	upd_vb.add_theme_constant_override("separation", 6)
	upd_card.add_child(upd_vb)

	var upd_head := HBoxContainer.new()
	upd_vb.add_child(upd_head)
	var upd_title := Label.new()
	upd_title.text = "🔄 ACTUALIZACIONES OTA (GITHUB)"
	upd_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.style_heading(upd_title, 14, UiTheme.COL_INFO)
	upd_head.add_child(upd_title)

	var ver_lbl := Label.new()
	var eff := GameData.get_effective_version()
	ver_lbl.text = "v%s%s" % [eff, " (OTA)" if not GameData.active_ota_version.is_empty() else ""]
	UiTheme.style_mono(ver_lbl, 12, UiTheme.COL_GOLD)
	upd_head.add_child(ver_lbl)

	var repo_row := HBoxContainer.new()
	repo_row.add_theme_constant_override("separation", 8)
	upd_vb.add_child(repo_row)
	var repo_edit := LineEdit.new()
	repo_edit.text = str(GameData.user_settings.get("update_repo", GameData.DEFAULT_UPDATE_REPO))
	repo_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	repo_row.add_child(repo_edit)
	var btn_check := Button.new()
	btn_check.text = "Buscar"
	btn_check.focus_mode = Control.FOCUS_NONE
	btn_check.custom_minimum_size = Vector2(96, 34)
	UiTheme.style_primary_button(btn_check, UiTheme.COL_INFO)
	repo_row.add_child(btn_check)

	var upd_status := Label.new()
	upd_status.text = "Descarga parches OTA (.pck) sin reinstalar el APK."
	upd_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	upd_status.add_theme_font_size_override("font_size", 11)
	upd_status.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	upd_vb.add_child(upd_status)

	var prog_bar := ProgressBar.new()
	prog_bar.visible = false
	prog_bar.custom_minimum_size = Vector2(0, 16)
	upd_vb.add_child(prog_bar)

	var btn_dl := Button.new()
	btn_dl.visible = false
	btn_dl.custom_minimum_size = Vector2(0, 36)
	UiTheme.style_primary_button(btn_dl, UiTheme.COL_ACCENT)
	upd_vb.add_child(btn_dl)

	var ota_state: Dictionary = {"url": "", "tag": "", "size": 0}
	var http_api := HTTPRequest.new()
	http_api.timeout = 12.0
	overlay.add_child(http_api)
	var http_pck := HTTPRequest.new()
	http_pck.timeout = 120.0
	http_pck.use_threads = true
	overlay.add_child(http_pck)

	http_pck.request_completed.connect(func(result: int, code: int, _h: PackedStringArray, _b: PackedByteArray) -> void:
		btn_check.disabled = false
		btn_dl.disabled = false
		var tmp_path := GameData.OTA_PCK_PATH + ".tmp"
		if result != HTTPRequest.RESULT_SUCCESS or code != 200 or not FileAccess.file_exists(tmp_path):
			prog_bar.visible = false
			upd_status.text = "⚠ Error descargando parche OTA (HTTP %d)." % code
			return
		if FileAccess.file_exists(GameData.OTA_PCK_PATH):
			DirAccess.remove_absolute(GameData.OTA_PCK_PATH)
		DirAccess.rename_absolute(tmp_path, GameData.OTA_PCK_PATH)
		var tag := str(ota_state["tag"])
		GameData.write_ota_meta({"version": tag, "boot_attempts": 0})
		if ProjectSettings.load_resource_pack(GameData.OTA_PCK_PATH, true):
			GameData.active_ota_version = tag
			prog_bar.value = 100.0
			upd_status.text = "✅ ¡Parche %s aplicado! Recargando..." % tag
			overlay.get_tree().paused = false
			overlay.get_tree().change_scene_to_file.call_deferred("res://scenes/boot.tscn")
	)

	btn_dl.pressed.connect(func() -> void:
		DirAccess.make_dir_recursive_absolute(GameData.OTA_DIR)
		http_pck.download_file = GameData.OTA_PCK_PATH + ".tmp"
		btn_dl.disabled = true
		btn_check.disabled = true
		prog_bar.visible = true
		prog_bar.value = 35.0
		upd_status.text = "Descargando %s..." % str(ota_state["tag"])
		http_pck.request(str(ota_state["url"]), PackedStringArray(["User-Agent: PizarraTacticaFC-Updater"]))
	)

	http_api.request_completed.connect(func(result: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
		btn_check.disabled = false
		btn_check.text = "Buscar"
		if result != HTTPRequest.RESULT_SUCCESS or code != 200:
			upd_status.text = "⚠ Error consultando GitHub (HTTP %d)." % code
			return
		var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY:
			return
		var rel: Dictionary = parsed
		var tag := str(rel.get("tag_name", "")).strip_edges()
		var pck_url := ""
		var pck_size := 0
		var assets: Variant = rel.get("assets", [])
		if typeof(assets) == TYPE_ARRAY:
			for a in (assets as Array):
				if typeof(a) == TYPE_DICTIONARY and str(a.get("name", "")).to_lower().ends_with(".pck"):
					pck_url = str(a.get("browser_download_url", ""))
					pck_size = int(a.get("size", 0))
					break
		if GameData.compare_semver(tag, GameData.get_effective_version()) > 0 and not pck_url.is_empty():
			ota_state["url"] = pck_url
			ota_state["tag"] = tag
			ota_state["size"] = pck_size
			btn_dl.text = "⚡ Instalar Parche OTA %s (%.1f MB)" % [tag, float(pck_size) / 1048576.0]
			btn_dl.visible = true
			upd_status.text = "✅ ¡Nueva versión %s disponible!" % tag
		else:
			btn_dl.visible = false
			upd_status.text = "✅ Estás al día (v%s)." % GameData.get_effective_version()
	)

	btn_check.pressed.connect(func() -> void:
		var clean := repo_edit.text.strip_edges().trim_prefix("https://github.com/").trim_suffix("/")
		GameData.user_settings["update_repo"] = clean
		_persist_settings()
		btn_check.disabled = true
		btn_check.text = "..."
		btn_dl.visible = false
		http_api.request("https://api.github.com/repos/%s/releases/latest" % clean, PackedStringArray(["User-Agent: PizarraTacticaFC-Updater", "Accept: application/vnd.github+json"]))
	)
