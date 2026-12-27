extends Node
## Shared Sports-Broadcast UI theme, typography hierarchy, glassmorphic panels,
## stat bars, settings modal helper, and rich procedural club crest renderer.

const COL_BG_DARK := Color(0.032, 0.052, 0.095, 1.0)
const COL_PANEL := Color(0.068, 0.104, 0.180, 0.94)
const COL_PANEL_GLASS := Color(0.055, 0.088, 0.155, 0.86)
const COL_PANEL_LIGHT := Color(0.105, 0.158, 0.265, 0.96)
const COL_BORDER := Color(0.24, 0.36, 0.56, 0.72)
const COL_BORDER_BRIGHT := Color(0.42, 0.62, 0.88, 0.85)
const COL_ACCENT := Color(0.055, 0.920, 0.525, 1.0)       # Electric pitch emerald
const COL_ACCENT_DARK := Color(0.028, 0.540, 0.300, 1.0)
const COL_GOLD := Color(0.980, 0.745, 0.190, 1.0)         # Championship gold
const COL_DANGER := Color(0.945, 0.255, 0.320, 1.0)
const COL_INFO := Color(0.215, 0.680, 0.990, 1.0)
const COL_PURPLE := Color(0.620, 0.380, 0.960, 1.0)
const COL_TEXT := Color(0.965, 0.976, 0.992, 1.0)
const COL_TEXT_MUTED := Color(0.610, 0.700, 0.840, 1.0)

var theme_main: Theme
var font_bold: FontVariation
var font_regular: FontVariation
var font_mono: FontVariation
var is_touch := false


func _ready() -> void:
	is_touch = DisplayServer.is_touchscreen_available() or OS.has_feature("android") or OS.has_feature("ios") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	font_bold = _make_font("res://assets/fonts/ChakraPetch-Bold.ttf")
	font_regular = _make_font("res://assets/fonts/ChakraPetch-Regular.ttf")
	font_mono = _make_font("res://assets/fonts/SpaceMono-Bold.ttf")
	theme_main = _build_theme()


func _make_font(ttf_path: String) -> FontVariation:
	var fv := FontVariation.new()
	if ResourceLoader.exists(ttf_path):
		fv.base_font = load(ttf_path)
	elif ResourceLoader.exists("res://assets/fonts/ChakraPetch-Bold.ttf"):
		fv.base_font = load("res://assets/fonts/ChakraPetch-Bold.ttf")
	var fallbacks: Array[Font] = []
	if ResourceLoader.exists("res://assets/fonts/NotoSansSymbols2-Regular.ttf"):
		fallbacks.append(load("res://assets/fonts/NotoSansSymbols2-Regular.ttf"))
	if ResourceLoader.exists("res://assets/fonts/NotoEmoji-Regular.ttf"):
		fallbacks.append(load("res://assets/fonts/NotoEmoji-Regular.ttf"))
	fv.fallbacks = fallbacks
	return fv


func _build_theme() -> Theme:
	var t := Theme.new()
	t.default_font = font_regular
	t.default_font_size = 18 if is_touch else 15

	# PanelContainer (glassmorphic dark slate with subtle elevation shadow)
	var panel_sb := make_panel_style(COL_PANEL, COL_BORDER, 12, 16, 12, 1, true)
	t.set_stylebox("panel", "PanelContainer", panel_sb)

	# Button
	var btn_normal := make_panel_style(Color(0.110, 0.168, 0.285, 0.96), Color(0.28, 0.43, 0.66, 0.78), 10, 14, 9, 1)
	var btn_hover := make_panel_style(Color(0.165, 0.245, 0.400, 1.0), COL_ACCENT, 10, 14, 9, 2)
	var btn_pressed := make_panel_style(Color(0.075, 0.125, 0.215, 1.0), COL_ACCENT, 10, 14, 9, 2)
	var btn_disabled := make_panel_style(Color(0.07, 0.09, 0.14, 0.58), Color(0.2, 0.24, 0.32, 0.38), 10, 14, 9, 1)
	t.set_stylebox("normal", "Button", btn_normal)
	t.set_stylebox("hover", "Button", btn_hover)
	t.set_stylebox("pressed", "Button", btn_pressed)
	t.set_stylebox("focus", "Button", btn_hover)
	t.set_stylebox("disabled", "Button", btn_disabled)
	t.set_font("font", "Button", font_bold)
	t.set_font_size("font_size", "Button", 19 if is_touch else 15)
	t.set_color("font_color", "Button", COL_TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", COL_ACCENT)
	t.set_color("font_disabled_color", "Button", Color(0.48, 0.54, 0.64, 0.7))

	# Label
	t.set_font("font", "Label", font_regular)
	t.set_color("font_color", "Label", COL_TEXT)

	# RichTextLabel
	t.set_font("normal_font", "RichTextLabel", font_regular)
	t.set_font("bold_font", "RichTextLabel", font_bold)
	t.set_color("default_color", "RichTextLabel", COL_TEXT)

	# LineEdit
	var le_sb := make_panel_style(Color(0.05, 0.08, 0.15, 0.96), COL_BORDER, 8, 12, 8, 1)
	var le_focus := make_panel_style(Color(0.06, 0.10, 0.18, 1.0), COL_ACCENT, 8, 12, 8, 2)
	t.set_stylebox("normal", "LineEdit", le_sb)
	t.set_stylebox("focus", "LineEdit", le_focus)
	t.set_font("font", "LineEdit", font_regular)
	t.set_color("font_color", "LineEdit", COL_TEXT)

	# OptionButton
	t.set_font("font", "OptionButton", font_bold)
	t.set_color("font_color", "OptionButton", COL_TEXT)

	# ProgressBar
	var pb_bg := make_panel_style(Color(0.045, 0.075, 0.135, 0.94), COL_BORDER, 6, 2, 2, 1)
	var pb_fill := make_panel_style(COL_ACCENT, Color.TRANSPARENT, 6, 2, 2, 0)
	t.set_stylebox("background", "ProgressBar", pb_bg)
	t.set_stylebox("fill", "ProgressBar", pb_fill)

	# HSlider
	var sl_bg := make_panel_style(Color(0.08, 0.12, 0.22, 0.95), COL_BORDER, 4, 0, 4, 1)
	var sl_fill := make_panel_style(COL_ACCENT, Color.TRANSPARENT, 4, 0, 4, 0)
	t.set_stylebox("slider", "HSlider", sl_bg)
	t.set_stylebox("grabber_area", "HSlider", sl_fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", sl_fill)

	return t


func make_panel_style(
	bg: Color,
	border: Color,
	radius := 12,
	pad_h := 14,
	pad_v := 10,
	border_w := 2,
	with_shadow := false
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = border_w
	sb.border_width_right = border_w
	sb.border_width_top = border_w
	sb.border_width_bottom = border_w
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	if with_shadow:
		sb.shadow_color = Color(0.0, 0.01, 0.04, 0.42)
		sb.shadow_size = 8
		sb.shadow_offset = Vector2(0, 4)
	return sb


func make_accent_card_style(accent: Color, bg: Color = COL_PANEL_GLASS, radius := 12, pad_h := 16, pad_v := 12) -> StyleBoxFlat:
	var sb := make_panel_style(bg, Color(accent.r, accent.g, accent.b, 0.45), radius, pad_h, pad_v, 1, true)
	sb.border_width_left = 4
	sb.border_color = accent
	return sb


func style_primary_button(btn: Button, accent: Color = COL_ACCENT, text_col: Color = Color(0.025, 0.06, 0.11, 1.0)) -> void:
	var normal := make_panel_style(accent, accent.lightened(0.28), 10, 16, 10, 2, true)
	var hover := make_panel_style(accent.lightened(0.14), Color.WHITE, 10, 16, 10, 2, true)
	var pressed := make_panel_style(accent.darkened(0.18), accent, 10, 16, 10, 2)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col)
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.add_theme_font_override("font", font_bold)
	if is_touch:
		btn.custom_minimum_size = Vector2(maxf(btn.custom_minimum_size.x, 108.0), maxf(btn.custom_minimum_size.y, 52.0))


func style_pill(panel: PanelContainer, accent: Color) -> void:
	panel.add_theme_stylebox_override(
		"panel",
		make_panel_style(Color(accent.r, accent.g, accent.b, 0.16), Color(accent.r, accent.g, accent.b, 0.78), 20, 12, 5, 1)
	)


func style_heading(lbl: Label, size_px := 24, color: Color = COL_TEXT) -> void:
	lbl.add_theme_font_override("font", font_bold)
	lbl.add_theme_font_size_override("font_size", size_px)
	lbl.add_theme_color_override("font_color", color)


func style_mono(lbl: Label, size_px := 20, color: Color = COL_TEXT) -> void:
	lbl.add_theme_font_override("font", font_mono)
	lbl.add_theme_font_size_override("font_size", size_px)
	lbl.add_theme_color_override("font_color", color)


func add_text_outline(lbl: Label, size_px := 3) -> void:
	lbl.add_theme_constant_override("outline_size", size_px)
	lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.88))


func make_stat_comparison_row(stat_name: String, left_val: String, right_val: String, left_ratio: float, left_col: Color = COL_ACCENT, right_col: Color = COL_INFO) -> Control:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)

	var top := HBoxContainer.new()
	vb.add_child(top)
	var ll := Label.new()
	ll.text = left_val
	style_mono(ll, 14, left_col)
	top.add_child(ll)

	var ml := Label.new()
	ml.text = stat_name
	ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	style_heading(ml, 13, COL_TEXT_MUTED)
	top.add_child(ml)

	var rl := Label.new()
	rl.text = right_val
	style_mono(rl, 14, right_col)
	top.add_child(rl)

	var bar := HBoxContainer.new()
	bar.custom_minimum_size = Vector2(0, 7)
	bar.add_theme_constant_override("separation", 2)
	vb.add_child(bar)

	var r_clamped := clampf(left_ratio, 0.05, 0.95)
	var lbar := ColorRect.new()
	lbar.color = left_col
	lbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbar.size_flags_stretch_ratio = r_clamped
	bar.add_child(lbar)

	var rbar := ColorRect.new()
	rbar.color = right_col
	rbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rbar.size_flags_stretch_ratio = 1.0 - r_clamped
	bar.add_child(rbar)

	return vb


func build_settings_modal(parent: Node, on_closed: Callable = Callable()) -> Control:
	var overlay := ColorRect.new()
	overlay.name = "SettingsModal"
	overlay.color = Color(0.02, 0.04, 0.08, 0.82)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.theme = theme_main
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	parent.add_child(overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(cc)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(580, 0)
	panel.add_theme_stylebox_override("panel", make_panel_style(COL_PANEL, COL_ACCENT, 16, 22, 18, 2, true))
	cc.add_child(panel)

	var outer_vb := VBoxContainer.new()
	outer_vb.add_theme_constant_override("separation", 12)
	panel.add_child(outer_vb)

	var title := Label.new()
	title.text = "CONFIGURACIÓN DEL JUEGO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	style_heading(title, 22, COL_GOLD)
	outer_vb.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(540, 380)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer_vb.add_child(scroll)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 12)
	scroll.add_child(vb)

	# Difficulty selector
	var d_lbl := Label.new()
	d_lbl.text = "Dificultad de la IA"
	style_heading(d_lbl, 15, COL_TEXT_MUTED)
	vb.add_child(d_lbl)

	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 8)
	vb.add_child(diff_row)
	var diff_btns: Array[Button] = []
	var diff_keys := ["principiante", "aficionado", "profesional", "leyenda"]
	for dk in diff_keys:
		var dinfo: Dictionary = GameData.DIFFICULTIES[dk]
		var b := Button.new()
		b.text = str(dinfo["label"])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 38)
		diff_row.add_child(b)
		diff_btns.append(b)

	var refresh_diff := func() -> void:
		var cur := str(GameData.user_settings.get("difficulty", "aficionado"))
		for i in range(diff_keys.size()):
			var b := diff_btns[i]
			if diff_keys[i] == cur:
				style_primary_button(b, COL_ACCENT)
			else:
				b.remove_theme_stylebox_override("normal")
				b.remove_theme_color_override("font_color")

	for i in range(diff_keys.size()):
		var key_copy: String = str(diff_keys[i])
		diff_btns[i].pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			GameData.user_settings["difficulty"] = key_copy
			GameData.save_settings()
			refresh_diff.call()
		)
	refresh_diff.call()

	# Match Duration selector
	var dur_lbl := Label.new()
	dur_lbl.text = "Duración de Partido (Predeterminada)"
	style_heading(dur_lbl, 15, COL_TEXT_MUTED)
	vb.add_child(dur_lbl)

	var dur_row := HBoxContainer.new()
	dur_row.add_theme_constant_override("separation", 8)
	vb.add_child(dur_row)
	var dur_btns: Array[Button] = []
	for d_opt in GameData.MATCH_DURATIONS:
		var b := Button.new()
		b.text = str(d_opt["label"])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 38)
		dur_row.add_child(b)
		dur_btns.append(b)

	var refresh_dur := func() -> void:
		var cur_sec := float(GameData.user_settings.get("duration_sec", 120.0))
		for i in range(GameData.MATCH_DURATIONS.size()):
			var b := dur_btns[i]
			if is_equal_approx(float(GameData.MATCH_DURATIONS[i]["sec"]), cur_sec):
				style_primary_button(b, COL_INFO)
			else:
				b.remove_theme_stylebox_override("normal")
				b.remove_theme_color_override("font_color")

	for i in range(GameData.MATCH_DURATIONS.size()):
		var sec_copy := float(GameData.MATCH_DURATIONS[i]["sec"])
		dur_btns[i].pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			GameData.user_settings["duration_sec"] = sec_copy
			GameData.save_settings()
			refresh_dur.call()
		)
	refresh_dur.call()

	# Match Speed (Tempo) selector
	var spd_lbl := Label.new()
	spd_lbl.text = "Velocidad del Partido (Ritmo)"
	style_heading(spd_lbl, 15, COL_TEXT_MUTED)
	vb.add_child(spd_lbl)

	var spd_opts := [
		{"label": "Lenta (Táctica)", "val": 0.72},
		{"label": "Realista", "val": 0.82},
		{"label": "Rápida (Arcade)", "val": 1.00},
	]
	var spd_row := HBoxContainer.new()
	spd_row.add_theme_constant_override("separation", 8)
	vb.add_child(spd_row)
	var spd_btns: Array[Button] = []
	for s_opt in spd_opts:
		var b := Button.new()
		b.text = str(s_opt["label"])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 38)
		spd_row.add_child(b)
		spd_btns.append(b)

	var refresh_spd := func() -> void:
		var cur_spd := float(GameData.user_settings.get("match_speed", 0.82))
		for i in range(spd_opts.size()):
			var b := spd_btns[i]
			if absf(float(spd_opts[i]["val"]) - cur_spd) < 0.04:
				style_primary_button(b, COL_ACCENT)
			else:
				b.remove_theme_stylebox_override("normal")
				b.remove_theme_color_override("font_color")

	for i in range(spd_opts.size()):
		var v_copy := float(spd_opts[i]["val"])
		spd_btns[i].pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			GameData.user_settings["match_speed"] = v_copy
			GameData.save_settings()
			refresh_spd.call()
		)
	refresh_spd.call()

	# Touch Controls & External Gamepad Customization Card (high up so always visible!)
	var tc_card := PanelContainer.new()
	tc_card.add_theme_stylebox_override("panel", make_panel_style(Color(0.05, 0.10, 0.15, 0.94), COL_ACCENT, 10, 14, 12, 1, false))
	vb.add_child(tc_card)

	var tc_vb := VBoxContainer.new()
	tc_vb.add_theme_constant_override("separation", 8)
	tc_card.add_child(tc_vb)

	var tc_head := HBoxContainer.new()
	tc_vb.add_child(tc_head)
	var tc_title := Label.new()
	tc_title.text = "🎮 CONTROLES TÁCTILES Y MANDO"
	tc_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_heading(tc_title, 15, COL_ACCENT)
	tc_head.add_child(tc_title)

	var btn_tc_reset := Button.new()
	btn_tc_reset.text = "Restablecer"
	btn_tc_reset.custom_minimum_size = Vector2(105, 30)
	tc_head.add_child(btn_tc_reset)

	var tc_specs := [
		["Tamaño de Botones", "touch_scale", 0.72, 1.32, 0.04, func(v: float) -> String: return "%d%%" % int(round(v * 100.0))],
		["Opacidad", "touch_opacity", 0.35, 1.0, 0.05, func(v: float) -> String: return "%d%%" % int(round(v * 100.0))],
		["Altura Vertical", "touch_offset_y", 0.0, 60.0, 2.0, func(v: float) -> String: return "+%dpx" % int(round(v))],
		["Margen Horizontal", "touch_margin_x", 0.0, 70.0, 2.0, func(v: float) -> String: return "+%dpx" % int(round(v))],
	]
	var tc_sliders: Array[HSlider] = []
	for sp in tc_specs:
		var th := HBoxContainer.new()
		th.add_theme_constant_override("separation", 10)
		tc_vb.add_child(th)
		var tl := Label.new()
		tl.text = str(sp[0])
		tl.custom_minimum_size = Vector2(180, 0)
		th.add_child(tl)
		var sl := HSlider.new()
		sl.min_value = float(sp[2])
		sl.max_value = float(sp[3])
		sl.step = float(sp[4])
		var def_v := 1.0 if sp[1] == "touch_scale" else (0.85 if sp[1] == "touch_opacity" else 0.0)
		sl.value = float(GameData.user_settings.get(str(sp[1]), def_v))
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		th.add_child(sl)
		tc_sliders.append(sl)
		var fmt: Callable = sp[5]
		var vl := Label.new()
		vl.text = str(fmt.call(sl.value))
		vl.custom_minimum_size = Vector2(56, 0)
		style_mono(vl, 13, COL_GOLD)
		th.add_child(vl)
		var k_tc := str(sp[1])
		sl.value_changed.connect(func(val: float) -> void:
			vl.text = str(fmt.call(val))
			GameData.user_settings[k_tc] = val
			GameData.save_settings()
		)

	var gp_hint := Label.new()
	gp_hint.text = "🕹 Mando Bluetooth/USB: Stick Izq. mover | A Pase | B Tiro | X Centro | Y Filtrado | RB Sprint | LB Cambiar"
	gp_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gp_hint.add_theme_font_size_override("font_size", 11)
	gp_hint.add_theme_color_override("font_color", COL_TEXT_MUTED)
	tc_vb.add_child(gp_hint)

	btn_tc_reset.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameData.user_settings["touch_scale"] = 1.0
		GameData.user_settings["touch_opacity"] = 0.85
		GameData.user_settings["touch_offset_y"] = 0.0
		GameData.user_settings["touch_margin_x"] = 0.0
		GameData.save_settings()
		tc_sliders[0].value = 1.0
		tc_sliders[1].value = 0.85
		tc_sliders[2].value = 0.0
		tc_sliders[3].value = 0.0
	)

	# Independent Volume Sliders
	var vol_specs := [
		["Volumen de Música", "music_vol", func(v: float) -> void: AudioManager.set_music_volume(v)],
		["Volumen de Efectos (SFX)", "sfx_vol", func(v: float) -> void: AudioManager.set_sfx_volume(v)],
		["Volumen de Estadio / Público", "crowd_vol", func(v: float) -> void: AudioManager.set_crowd_volume(v)],
	]
	for spec in vol_specs:
		var vh := HBoxContainer.new()
		vh.add_theme_constant_override("separation", 12)
		vb.add_child(vh)
		var vl := Label.new()
		vl.text = str(spec[0])
		vl.custom_minimum_size = Vector2(230, 0)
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
		style_mono(pct, 14, COL_GOLD)
		vh.add_child(pct)

		var k_vol := str(spec[1])
		var cb: Callable = spec[2]
		sl.value_changed.connect(func(val: float) -> void:
			pct.text = "%d%%" % int(round(val * 100.0))
			GameData.user_settings[k_vol] = val
			cb.call(val)
			GameData.save_settings()
		)

	# Radar toggle
	var rad_row := HBoxContainer.new()
	rad_row.add_theme_constant_override("separation", 12)
	vb.add_child(rad_row)
	var rad_lbl := Label.new()
	rad_lbl.text = "Mostrar Radar Táctico en Partido"
	rad_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rad_row.add_child(rad_lbl)
	var btn_rad := Button.new()
	btn_rad.custom_minimum_size = Vector2(110, 36)
	var update_rad := func() -> void:
		var on := bool(GameData.user_settings.get("show_radar", true))
		btn_rad.text = "ACTIVADO" if on else "OCULTO"
		if on:
			style_primary_button(btn_rad, COL_ACCENT)
		else:
			btn_rad.remove_theme_stylebox_override("normal")
			btn_rad.remove_theme_color_override("font_color")
	btn_rad.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameData.user_settings["show_radar"] = not bool(GameData.user_settings.get("show_radar", true))
		GameData.save_settings()
		update_rad.call()
	)
	update_rad.call()
	rad_row.add_child(btn_rad)

	# GitHub Releases Hybrid OTA Update Section (.pck live in-app + .apk fallback)
	var upd_card := PanelContainer.new()
	upd_card.add_theme_stylebox_override("panel", make_panel_style(Color(0.05, 0.09, 0.16, 0.95), COL_INFO, 10, 14, 12, 1, false))
	vb.add_child(upd_card)

	var upd_vb := VBoxContainer.new()
	upd_vb.add_theme_constant_override("separation", 8)
	upd_card.add_child(upd_vb)

	var upd_head := HBoxContainer.new()
	upd_vb.add_child(upd_head)
	var upd_title := Label.new()
	upd_title.text = "🔄 ACTUALIZACIONES OTA (GITHUB)"
	upd_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_heading(upd_title, 15, COL_INFO)
	upd_head.add_child(upd_title)

	var eff_ver := GameData.get_effective_version()
	var ver_lbl := Label.new()
	ver_lbl.text = "v%s%s" % [eff_ver, " (OTA)" if not GameData.active_ota_version.is_empty() else ""]
	style_mono(ver_lbl, 13, COL_GOLD)
	upd_head.add_child(ver_lbl)

	var repo_row := HBoxContainer.new()
	repo_row.add_theme_constant_override("separation", 8)
	upd_vb.add_child(repo_row)

	var repo_edit := LineEdit.new()
	repo_edit.placeholder_text = "usuario/repositorio (GitHub)"
	repo_edit.text = str(GameData.user_settings.get("update_repo", GameData.DEFAULT_UPDATE_REPO))
	repo_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	repo_edit.custom_minimum_size = Vector2(0, 36)
	repo_row.add_child(repo_edit)

	var btn_check := Button.new()
	btn_check.text = "Buscar"
	btn_check.custom_minimum_size = Vector2(105, 36)
	style_primary_button(btn_check, COL_INFO)
	repo_row.add_child(btn_check)

	var upd_status := Label.new()
	upd_status.text = "Busca parches OTA (.pck) para actualizar el juego al instante sin reinstalar el APK."
	upd_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	upd_status.add_theme_font_size_override("font_size", 12)
	upd_status.add_theme_color_override("font_color", COL_TEXT_MUTED)
	upd_vb.add_child(upd_status)

	var prog_bar := ProgressBar.new()
	prog_bar.min_value = 0.0
	prog_bar.max_value = 100.0
	prog_bar.value = 0.0
	prog_bar.custom_minimum_size = Vector2(0, 18)
	prog_bar.visible = false
	upd_vb.add_child(prog_bar)

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 8)
	upd_vb.add_child(act_row)

	var btn_dl := Button.new()
	btn_dl.text = "⚡ Instalar Parche OTA"
	btn_dl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_dl.custom_minimum_size = Vector2(0, 38)
	btn_dl.visible = false
	style_primary_button(btn_dl, COL_ACCENT)
	act_row.add_child(btn_dl)

	var btn_restore := Button.new()
	btn_restore.text = "↩ Restaurar Base"
	btn_restore.custom_minimum_size = Vector2(145, 38)
	btn_restore.visible = FileAccess.file_exists(GameData.OTA_PCK_PATH)
	act_row.add_child(btn_restore)

	var ota_state: Dictionary = {
		"mode": "", # "pck" or "apk"
		"url": "",
		"tag": "",
		"size": 0,
	}

	var http_api := HTTPRequest.new()
	http_api.timeout = 12.0
	overlay.add_child(http_api)

	var http_pck := HTTPRequest.new()
	http_pck.timeout = 120.0
	http_pck.use_threads = true
	overlay.add_child(http_pck)

	# Lightweight timer to update ProgressBar while downloading .pck
	var prog_timer := Timer.new()
	prog_timer.wait_time = 0.15
	overlay.add_child(prog_timer)
	prog_timer.timeout.connect(func() -> void:
		var got := http_pck.get_downloaded_bytes()
		var tot := http_pck.get_body_size()
		if tot <= 0:
			tot = int(ota_state["size"])
		if tot > 0:
			var pct := clampf(float(got) / float(tot) * 100.0, 0.0, 100.0)
			prog_bar.value = pct
			upd_status.text = "Descargando parche OTA %s... %.1f / %.1f MB (%d%%)" % [
				str(ota_state["tag"]), float(got) / 1048576.0, float(tot) / 1048576.0, int(pct)
			]
		else:
			upd_status.text = "Descargando parche OTA %s... %.2f MB" % [str(ota_state["tag"]), float(got) / 1048576.0]
	)

	btn_restore.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameData.clear_ota_patch()
		btn_restore.visible = false
		ver_lbl.text = "v%s" % GameData.APP_VERSION
		upd_status.text = "✅ Parche OTA eliminado. Reinicia el juego para volver a la versión base v%s." % GameData.APP_VERSION
		upd_status.add_theme_color_override("font_color", COL_GOLD)
	)

	http_pck.request_completed.connect(func(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
		prog_timer.stop()
		btn_check.disabled = false
		btn_dl.disabled = false
		var tmp_path := GameData.OTA_PCK_PATH + ".tmp"
		if result != HTTPRequest.RESULT_SUCCESS or response_code != 200 or not FileAccess.file_exists(tmp_path):
			if FileAccess.file_exists(tmp_path):
				DirAccess.remove_absolute(tmp_path)
			prog_bar.visible = false
			upd_status.text = "⚠ Error al descargar parche OTA (res=%d, HTTP %d)." % [result, response_code]
			upd_status.add_theme_color_override("font_color", COL_GOLD)
			return
		var fchk := FileAccess.open(tmp_path, FileAccess.READ)
		var fsize := fchk.get_length() if fchk != null else 0
		if fchk != null:
			fchk.close()
		if fsize < 1024:
			DirAccess.remove_absolute(tmp_path)
			prog_bar.visible = false
			upd_status.text = "⚠ El archivo .pck descargado está vacío o corrupto."
			upd_status.add_theme_color_override("font_color", COL_GOLD)
			return
		if FileAccess.file_exists(GameData.OTA_PCK_PATH):
			DirAccess.remove_absolute(GameData.OTA_PCK_PATH)
		DirAccess.rename_absolute(tmp_path, GameData.OTA_PCK_PATH)
		var new_tag := str(ota_state["tag"])
		GameData.write_ota_meta({"version": new_tag, "boot_attempts": 0})
		var mounted := ProjectSettings.load_resource_pack(GameData.OTA_PCK_PATH, true)
		if mounted:
			GameData.active_ota_version = new_tag
			prog_bar.value = 100.0
			ver_lbl.text = "v%s (OTA)" % GameData.get_effective_version()
			btn_restore.visible = true
			btn_dl.visible = false
			upd_status.text = "✅ ¡Parche %s aplicado! Recargando juego..." % new_tag
			upd_status.add_theme_color_override("font_color", COL_ACCENT)
			AudioManager.play_sfx("confirm")
			get_tree().paused = false
			get_tree().change_scene_to_file.call_deferred("res://scenes/boot.tscn")
		else:
			GameData.clear_ota_patch()
			prog_bar.visible = false
			upd_status.text = "⚠ No se pudo montar el parche .pck; se mantuvo la versión actual."
			upd_status.add_theme_color_override("font_color", COL_GOLD)
	)

	btn_dl.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		var target_url := str(ota_state["url"])
		if target_url.is_empty():
			return
		if str(ota_state["mode"]) == "pck":
			DirAccess.make_dir_recursive_absolute(GameData.OTA_DIR)
			var tmp_path := GameData.OTA_PCK_PATH + ".tmp"
			if FileAccess.file_exists(tmp_path):
				DirAccess.remove_absolute(tmp_path)
			http_pck.download_file = tmp_path
			btn_dl.disabled = true
			btn_check.disabled = true
			prog_bar.value = 0.0
			prog_bar.visible = true
			upd_status.text = "Conectando descarga OTA %s..." % str(ota_state["tag"])
			upd_status.add_theme_color_override("font_color", COL_INFO)
			var dl_headers := PackedStringArray(["User-Agent: PizarraTacticaFC-Updater"])
			var derr := http_pck.request(target_url, dl_headers)
			if derr == OK:
				prog_timer.start()
			else:
				btn_dl.disabled = false
				btn_check.disabled = false
				prog_bar.visible = false
				upd_status.text = "⚠ Error iniciando descarga OTA (err %d)." % derr
				upd_status.add_theme_color_override("font_color", COL_GOLD)
		else:
			OS.shell_open(target_url)
	)

	var normalize_repo := func(raw: String) -> String:
		var s := raw.strip_edges()
		s = s.trim_prefix("https://github.com/").trim_prefix("http://github.com/").trim_prefix("github.com/")
		s = s.trim_suffix(".git").trim_suffix("/")
		return s

	repo_edit.text_changed.connect(func(new_t: String) -> void:
		GameData.user_settings["update_repo"] = normalize_repo.call(new_t)
		GameData.save_settings()
	)

	http_api.request_completed.connect(func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
		btn_check.disabled = false
		btn_check.text = "Buscar"
		if result != HTTPRequest.RESULT_SUCCESS:
			upd_status.text = "⚠ Sin conexión a GitHub (código %d). Verifica tu internet." % result
			upd_status.add_theme_color_override("font_color", COL_GOLD)
			return
		if response_code == 404:
			upd_status.text = "⚠ Aún no hay Releases publicados en este repositorio (404)."
			upd_status.add_theme_color_override("font_color", COL_GOLD)
			return
		if response_code != 200:
			upd_status.text = "⚠ Error de GitHub API (HTTP %d)." % response_code
			upd_status.add_theme_color_override("font_color", COL_GOLD)
			return
		var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY:
			upd_status.text = "⚠ Respuesta inválida del servidor de GitHub."
			upd_status.add_theme_color_override("font_color", COL_GOLD)
			return
		var rel: Dictionary = parsed
		var tag := str(rel.get("tag_name", "")).strip_edges()
		var rel_url := str(rel.get("html_url", ""))
		var pck_url := ""
		var pck_size := 0
		var apk_url := ""
		var assets: Variant = rel.get("assets", [])
		if typeof(assets) == TYPE_ARRAY:
			for a in (assets as Array):
				if typeof(a) == TYPE_DICTIONARY:
					var ad := a as Dictionary
					var aname := str(ad.get("name", "")).to_lower()
					if aname.ends_with(".pck") and pck_url.is_empty():
						pck_url = str(ad.get("browser_download_url", ""))
						pck_size = int(ad.get("size", 0))
					elif aname.ends_with(".apk") and apk_url.is_empty():
						apk_url = str(ad.get("browser_download_url", ""))
		if tag.is_empty():
			upd_status.text = "⚠ El Release no tiene etiqueta de versión."
			upd_status.add_theme_color_override("font_color", COL_GOLD)
			return
		var cur_ver := GameData.get_effective_version()
		var cmp := GameData.compare_semver(tag, cur_ver)
		if cmp > 0:
			var notes := str(rel.get("body", "")).strip_edges().left(160)
			upd_status.text = "✅ ¡Nueva versión %s disponible!%s" % [tag, ("\n" + notes) if not notes.is_empty() else ""]
			upd_status.add_theme_color_override("font_color", COL_ACCENT)
			ota_state["tag"] = tag
			ota_state["size"] = pck_size
			var clean_r := str(GameData.user_settings.get("update_repo", GameData.DEFAULT_UPDATE_REPO))
			if not pck_url.is_empty():
				ota_state["mode"] = "pck"
				ota_state["url"] = pck_url
				var mb_txt := " (%.1f MB)" % (float(pck_size) / 1048576.0) if pck_size > 0 else ""
				btn_dl.text = "⚡ Instalar Parche OTA %s%s" % [tag, mb_txt]
				btn_dl.visible = true
			elif not clean_r.is_empty():
				ota_state["mode"] = "pck"
				ota_state["url"] = "https://raw.githubusercontent.com/%s/main/ota/patch.pck" % clean_r
				btn_dl.text = "⚡ Instalar Parche OTA %s" % tag
				btn_dl.visible = true
			else:
				ota_state["mode"] = "apk"
				ota_state["url"] = apk_url if not apk_url.is_empty() else rel_url
				btn_dl.text = "⬇ Descargar APK (%s)" % tag if not apk_url.is_empty() else "🌐 Abrir Release (%s)" % tag
				btn_dl.visible = not str(ota_state["url"]).is_empty()
		else:
			upd_status.text = "✅ Estás al día (instalada: v%s / GitHub: %s)." % [cur_ver, tag]
			upd_status.add_theme_color_override("font_color", COL_ACCENT)
			btn_dl.visible = false
	)

	btn_check.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		var clean_repo: String = normalize_repo.call(repo_edit.text)
		repo_edit.text = clean_repo
		GameData.user_settings["update_repo"] = clean_repo
		GameData.save_settings()
		btn_dl.visible = false
		prog_bar.visible = false
		if clean_repo.is_empty() or clean_repo.find("/") == -1:
			upd_status.text = "⚠ Escribe el repositorio con formato usuario/repositorio."
			upd_status.add_theme_color_override("font_color", COL_GOLD)
			return
		btn_check.disabled = true
		btn_check.text = "..."
		upd_status.text = "Buscando parches OTA en github.com/%s..." % clean_repo
		upd_status.add_theme_color_override("font_color", COL_INFO)
		var url := "https://api.github.com/repos/%s/releases/latest" % clean_repo
		var headers := PackedStringArray([
			"User-Agent: PizarraTacticaFC-Updater",
			"Accept: application/vnd.github+json",
		])
		var err := http_api.request(url, headers)
		if err != OK:
			btn_check.disabled = false
			btn_check.text = "Buscar"
			upd_status.text = "⚠ No se pudo iniciar la petición HTTP (err %d)." % err
			upd_status.add_theme_color_override("font_color", COL_GOLD)
	)

	var btn_close := Button.new()
	btn_close.text = "Guardar y Cerrar"
	btn_close.custom_minimum_size = Vector2(0, 42)
	style_primary_button(btn_close, COL_GOLD)
	btn_close.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		overlay.queue_free()
		if on_closed.is_valid():
			on_closed.call()
	)
	outer_vb.add_child(btn_close)
	return overlay


var _club_crest_cache: Dictionary = {}


func get_competition_logo_path(comp_name: String, league_id := "") -> String:
	var low := comp_name.to_lower()
	if low.find("champions league") != -1:
		return "res://assets/crests/intl_ucl.png"
	if low.find("europa league") != -1:
		return "res://assets/crests/intl_uel.png"
	if low.find("libertadores") != -1:
		return "res://assets/crests/intl_lib.png"
	if low.find("sudamericana") != -1:
		return "res://assets/crests/intl_sud.png"
	if low.find("concacaf") != -1:
		return "res://assets/crests/intl_ccc.png"
	if low.find("mundial") != -1:
		return "res://assets/crests/intl_cwc.png"
	if low.find("copa") != -1 or low.find("cup") != -1 or low.find("pokal") != -1 or low.find("coupe") != -1:
		if not league_id.is_empty():
			var cp := "res://assets/crests/cup_%s.png" % league_id
			if ResourceLoader.exists(cp):
				return cp
	if not league_id.is_empty():
		var lp := "res://assets/crests/league_%s.png" % league_id
		if ResourceLoader.exists(lp):
			return lp
	return ""


func get_trophy_path(comp_name: String, league_id := "") -> String:
	var low := comp_name.to_lower()
	if low.find("champions league") != -1:
		return "res://assets/trophies/intl_ucl.png"
	if low.find("europa league") != -1:
		return "res://assets/trophies/intl_uel.png"
	if low.find("libertadores") != -1:
		return "res://assets/trophies/intl_lib.png"
	if low.find("sudamericana") != -1:
		return "res://assets/trophies/intl_sud.png"
	if low.find("concacaf") != -1:
		return "res://assets/trophies/intl_ccc.png"
	if low.find("mundial") != -1:
		return "res://assets/trophies/intl_cwc.png"
	if low.find("copa") != -1 or low.find("cup") != -1 or low.find("pokal") != -1 or low.find("coupe") != -1:
		if not league_id.is_empty():
			var cp := "res://assets/trophies/cup_%s.png" % league_id
			if ResourceLoader.exists(cp):
				return cp
	if not league_id.is_empty():
		var lp := "res://assets/trophies/league_%s.png" % league_id
		if ResourceLoader.exists(lp):
			return lp
	return ""


func create_comp_logo(res_path: String, px_size := 42, light_backing := true) -> Control:
	var holder := PanelContainer.new()
	holder.custom_minimum_size = Vector2(px_size, px_size)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if light_backing:
		holder.add_theme_stylebox_override("panel", make_panel_style(Color(0.95, 0.97, 1.0, 0.94), Color(0.75, 0.84, 0.95, 0.45), 10, 4, 4, 1))
	else:
		holder.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(px_size - 8, px_size - 8)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not res_path.is_empty() and ResourceLoader.exists(res_path):
		tr.texture = load(res_path) as Texture2D
	holder.add_child(tr)
	return holder


func create_club_badge(club: Dictionary, px_size := 44) -> Control:
	var cid := str(club.get("id", ""))
	if cid.begins_with("NT_"):
		var fpath := str(club.get("flag", ""))
		if not fpath.is_empty() and ResourceLoader.exists(fpath):
			var ftex := load(fpath) as Texture2D
			if ftex != null:
				var ftr := TextureRect.new()
				ftr.texture = ftex
				ftr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				ftr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ftr.custom_minimum_size = Vector2(px_size, int(round(px_size * 0.72)))
				ftr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				ftr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				ftr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				return ftr
	if not cid.is_empty() and cid != "CUSTOM_00":
		var tex: Texture2D = null
		if _club_crest_cache.has(cid):
			tex = _club_crest_cache[cid]
		else:
			var path := "res://assets/club_crests/%s.png" % cid
			if ResourceLoader.exists(path):
				tex = load(path)
			_club_crest_cache[cid] = tex
		if tex != null:
			var tr := TextureRect.new()
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.custom_minimum_size = Vector2(px_size, px_size)
			tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			return tr

	var badge := ClubBadgeControl.new()
	badge.custom_minimum_size = Vector2(px_size, px_size)
	badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.setup(club, font_bold)
	return badge


class ClubBadgeControl extends Control:
	var primary: Color = Color(0.15, 0.45, 0.9)
	var secondary: Color = Color.WHITE
	var accent: Color = Color(0.95, 0.8, 0.2)
	var pattern: int = 0
	var shape: int = 0   # 0=Classic Shield, 1=Circle/Roundel, 2=Modern Chevron, 3=Inverted Triangle, 4=Hexagon/Diamond, 5=Crested Shield
	var emblem: int = 0  # 0=None, 1=Star, 2=Crown, 3=Lightning, 4=Mountain, 5=Diamond, 6=Ball, 7=Twin Stars
	var short_name: String = "PFC"
	var badge_font: Font = null

	func setup(club: Dictionary, f: Font) -> void:
		primary = Color(club.get("primary", "#1f6feb"))
		secondary = Color(club.get("secondary", "#ffffff"))
		accent = Color(club.get("accent", "#f5b82e"))
		pattern = int(club.get("pattern", 0))
		shape = int(club.get("shape", int(club.get("pattern", 0)) % 6))
		emblem = int(club.get("emblem", 0))
		short_name = str(club.get("short", "PFC"))
		badge_font = f
		queue_redraw()

	func _shape_polygon(ox: float, oy: float, s: float, inset: float = 0.0) -> PackedVector2Array:
		var cx := ox + s * 0.5
		var cy := oy + s * 0.5
		var r := s * (0.45 - inset)
		var pts := PackedVector2Array()
		match shape % 6:
			1: # Circle / Roundel
				for i in range(24):
					var ang := (float(i) / 24.0) * TAU - PI * 0.5
					pts.append(Vector2(cx + cos(ang) * r, cy + sin(ang) * r))
			2: # Modern Chevron / Pointed Shield
				var k := 1.0 - inset * 2.1
				pts = PackedVector2Array([
					Vector2(cx, cy - s * 0.44 * k),
					Vector2(cx + s * 0.42 * k, cy - s * 0.30 * k),
					Vector2(cx + s * 0.38 * k, cy + s * 0.14 * k),
					Vector2(cx, cy + s * 0.46 * k),
					Vector2(cx - s * 0.38 * k, cy + s * 0.14 * k),
					Vector2(cx - s * 0.42 * k, cy - s * 0.30 * k),
				])
			3: # Inverted Triangle / Pennant
				var k := 1.0 - inset * 2.1
				pts = PackedVector2Array([
					Vector2(cx - s * 0.43 * k, cy - s * 0.38 * k),
					Vector2(cx + s * 0.43 * k, cy - s * 0.38 * k),
					Vector2(cx + s * 0.36 * k, cy - s * 0.10 * k),
					Vector2(cx, cy + s * 0.46 * k),
					Vector2(cx - s * 0.36 * k, cy - s * 0.10 * k),
				])
			4: # Hexagon / Diamond Crest
				var k := 1.0 - inset * 2.0
				pts = PackedVector2Array([
					Vector2(cx, cy - s * 0.46 * k),
					Vector2(cx + s * 0.41 * k, cy - s * 0.21 * k),
					Vector2(cx + s * 0.41 * k, cy + s * 0.21 * k),
					Vector2(cx, cy + s * 0.46 * k),
					Vector2(cx - s * 0.41 * k, cy + s * 0.21 * k),
					Vector2(cx - s * 0.41 * k, cy - s * 0.21 * k),
				])
			5: # Royal Crested Shield (wide shoulders + pointed base)
				var k := 1.0 - inset * 2.1
				pts = PackedVector2Array([
					Vector2(cx - s * 0.34 * k, cy - s * 0.43 * k),
					Vector2(cx, cy - s * 0.37 * k),
					Vector2(cx + s * 0.34 * k, cy - s * 0.43 * k),
					Vector2(cx + s * 0.43 * k, cy - s * 0.22 * k),
					Vector2(cx + s * 0.35 * k, cy + s * 0.20 * k),
					Vector2(cx, cy + s * 0.46 * k),
					Vector2(cx - s * 0.35 * k, cy + s * 0.20 * k),
					Vector2(cx - s * 0.43 * k, cy - s * 0.22 * k),
				])
			_: # 0: Classic Football Shield
				var k := 1.0 - inset * 2.1
				pts = PackedVector2Array([
					Vector2(cx, cy - s * 0.45 * k),
					Vector2(cx + s * 0.40 * k, cy - s * 0.32 * k),
					Vector2(cx + s * 0.36 * k, cy + s * 0.16 * k),
					Vector2(cx + s * 0.18 * k, cy + s * 0.36 * k),
					Vector2(cx, cy + s * 0.46 * k),
					Vector2(cx - s * 0.18 * k, cy + s * 0.36 * k),
					Vector2(cx - s * 0.36 * k, cy + s * 0.16 * k),
					Vector2(cx - s * 0.40 * k, cy - s * 0.32 * k),
				])
		return pts

	func _draw_star(center: Vector2, outer_r: float, col: Color) -> void:
		var pts := PackedVector2Array()
		var inner_r := outer_r * 0.42
		for i in range(10):
			var ang := -PI * 0.5 + float(i) * PI / 5.0
			var rr := outer_r if (i % 2 == 0) else inner_r
			pts.append(center + Vector2(cos(ang), sin(ang)) * rr)
		draw_colored_polygon(pts, col)

	func _draw() -> void:
		var s := minf(size.x, size.y)
		if s < 8.0:
			s = minf(custom_minimum_size.x, custom_minimum_size.y)
		var ox := (size.x - s) * 0.5
		var oy := (size.y - s) * 0.5
		var cx := ox + s * 0.5
		var cy := oy + s * 0.5

		# Soft drop shadow
		var shad_pts := _shape_polygon(ox, oy + s * 0.03, s, -0.01)
		draw_colored_polygon(shad_pts, Color(0.0, 0.0, 0.0, 0.35))

		# Outer metallic border backing
		var outer_pts := _shape_polygon(ox, oy, s, 0.0)
		draw_colored_polygon(outer_pts, accent)

		# Inner primary field
		var inner_pts := _shape_polygon(ox, oy, s, 0.045)
		draw_colored_polygon(inner_pts, primary)

		# Heraldic pattern clipped aesthetically inside the crest bounds
		match pattern % 8:
			0: # Classic vertical stripes (3 bands)
				draw_rect(Rect2(cx - s * 0.24, cy - s * 0.28, s * 0.11, s * 0.56), secondary)
				draw_rect(Rect2(cx - s * 0.055, cy - s * 0.32, s * 0.11, s * 0.64), secondary)
				draw_rect(Rect2(cx + s * 0.13, cy - s * 0.28, s * 0.11, s * 0.56), secondary)
			1: # Diagonal sash
				var sash := PackedVector2Array([
					Vector2(cx - s * 0.29, cy + s * 0.14),
					Vector2(cx + s * 0.19, cy - s * 0.30),
					Vector2(cx + s * 0.29, cy - s * 0.16),
					Vector2(cx - s * 0.19, cy + s * 0.28),
				])
				draw_colored_polygon(sash, secondary)
			2: # Vertical half split
				var half := PackedVector2Array([
					Vector2(cx, cy - s * 0.35),
					Vector2(cx + s * 0.30, cy - s * 0.22),
					Vector2(cx + s * 0.26, cy + s * 0.16),
					Vector2(cx, cy + s * 0.36),
				])
				draw_colored_polygon(half, secondary)
			3: # Bold horizontal band
				draw_rect(Rect2(cx - s * 0.31, cy - s * 0.12, s * 0.62, s * 0.24), secondary)
			4: # Sharp chevron V
				var chev := PackedVector2Array([
					Vector2(cx - s * 0.30, cy - s * 0.18),
					Vector2(cx, cy + s * 0.06),
					Vector2(cx + s * 0.30, cy - s * 0.18),
					Vector2(cx + s * 0.27, cy - s * 0.02),
					Vector2(cx, cy + s * 0.22),
					Vector2(cx - s * 0.27, cy - s * 0.02),
				])
				draw_colored_polygon(chev, secondary)
			5: # Heraldic quarters
				draw_rect(Rect2(cx - s * 0.26, cy - s * 0.26, s * 0.26, s * 0.26), secondary)
				draw_rect(Rect2(cx, cy, s * 0.26, s * 0.26), secondary)
			6: # Cross / Plus
				draw_rect(Rect2(cx - s * 0.075, cy - s * 0.30, s * 0.15, s * 0.60), secondary)
				draw_rect(Rect2(cx - s * 0.29, cy - s * 0.075, s * 0.58, s * 0.15), secondary)
			7: # Rising diamond / sunburst core
				var diam := PackedVector2Array([
					Vector2(cx, cy - s * 0.28),
					Vector2(cx + s * 0.26, cy),
					Vector2(cx, cy + s * 0.28),
					Vector2(cx - s * 0.26, cy),
				])
				draw_colored_polygon(diam, secondary)

		# Subtle gloss bevel across upper half
		var gloss := PackedVector2Array([
			Vector2(cx - s * 0.32, cy - s * 0.30),
			Vector2(cx + s * 0.32, cy - s * 0.30),
			Vector2(cx + s * 0.28, cy - s * 0.06),
			Vector2(cx - s * 0.28, cy - s * 0.06),
		])
		draw_colored_polygon(gloss, Color(1.0, 1.0, 1.0, 0.10))

		# Emblem motif in upper area
		if s >= 24.0:
			match emblem % 8:
				1: # Single star
					_draw_star(Vector2(cx, cy - s * 0.22), s * 0.095, accent)
				2: # Mini crown
					var cr := PackedVector2Array([
						Vector2(cx - s * 0.14, cy - s * 0.17),
						Vector2(cx - s * 0.17, cy - s * 0.28),
						Vector2(cx - s * 0.06, cy - s * 0.22),
						Vector2(cx, cy - s * 0.31),
						Vector2(cx + s * 0.06, cy - s * 0.22),
						Vector2(cx + s * 0.17, cy - s * 0.28),
						Vector2(cx + s * 0.14, cy - s * 0.17),
					])
					draw_colored_polygon(cr, accent)
				3: # Lightning bolt
					var bolt := PackedVector2Array([
						Vector2(cx + s * 0.03, cy - s * 0.31),
						Vector2(cx - s * 0.09, cy - s * 0.19),
						Vector2(cx + s * 0.01, cy - s * 0.19),
						Vector2(cx - s * 0.04, cy - s * 0.09),
						Vector2(cx + s * 0.10, cy - s * 0.22),
						Vector2(cx, cy - s * 0.22),
					])
					draw_colored_polygon(bolt, accent)
				4: # Andean mountain peak
					var mtn := PackedVector2Array([
						Vector2(cx - s * 0.20, cy - s * 0.14),
						Vector2(cx - s * 0.05, cy - s * 0.30),
						Vector2(cx + s * 0.04, cy - s * 0.21),
						Vector2(cx + s * 0.11, cy - s * 0.28),
						Vector2(cx + s * 0.21, cy - s * 0.14),
					])
					draw_colored_polygon(mtn, accent)
				5: # Center gem diamond
					var gem := PackedVector2Array([
						Vector2(cx, cy - s * 0.30),
						Vector2(cx + s * 0.10, cy - s * 0.21),
						Vector2(cx, cy - s * 0.12),
						Vector2(cx - s * 0.10, cy - s * 0.21),
					])
					draw_colored_polygon(gem, accent)
				6: # Stylized football
					draw_circle(Vector2(cx, cy - s * 0.21), s * 0.09, Color.WHITE)
					draw_arc(Vector2(cx, cy - s * 0.21), s * 0.09, 0.0, TAU, 16, Color(0.1, 0.12, 0.18), maxf(1.2, s * 0.025))
				7: # Twin stars
					_draw_star(Vector2(cx - s * 0.12, cy - s * 0.22), s * 0.072, accent)
					_draw_star(Vector2(cx + s * 0.12, cy - s * 0.22), s * 0.072, accent)

		# Crisp outer rim outline
		var rim := outer_pts.duplicate()
		rim.append(outer_pts[0])
		draw_polyline(rim, accent.lightened(0.18), maxf(1.6, s * 0.048), true)

		# Monogram banner
		if badge_font != null and s >= 26.0:
			var fsize := int(clampf(s * 0.24, 9.0, 22.0))
			var txt_rect := Rect2(ox + s * 0.13, oy + s * 0.44, s * 0.74, s * 0.27)
			draw_rect(txt_rect, Color(0.03, 0.06, 0.12, 0.88))
			draw_rect(txt_rect, accent, false, maxf(1.0, s * 0.025))
			draw_string(badge_font, Vector2(ox + s * 0.15, oy + s * 0.65), short_name, HORIZONTAL_ALIGNMENT_CENTER, s * 0.70, fsize, Color.WHITE)
