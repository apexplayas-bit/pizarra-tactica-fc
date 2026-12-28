extends Control
## Extra Modes Hub: Custom Tournament (8-club knockout), Direct Penalty Shootout,
## Historical Comeback Challenges, Club/Crest/Kit Editor, and Achievements/Medals.

var active_tab := "penales" # penales, torneo, remontadas, editor, logros
var status_msg := ""

# Penalty quick-pick
var pen_home_id := "EC_00"
var pen_away_id := "ES_00"

# Editor working state
var ed_name := ""
var ed_short := ""
var ed_stadium := ""
var ed_pri := "#0ea5e9"
var ed_sec := "#0f172a"
var ed_acc := "#f59e0b"
var ed_shape := 2
var ed_pat := 1
var ed_emb := 1

const COLOR_SWATCHES := [
	"#0ea5e9", "#1d4ed8", "#dc2626", "#16a34a", "#eab308",
	"#f97316", "#7c3aed", "#ec4899", "#0f172a", "#f8fafc",
]

const COMEBACKS := [
	{
		"title": "Noche Mágica en Casa Blanca (Libertadores)",
		"desc": "Minuto 65', LDU Quito cae 0-2 ante Flamengo en el Rodrigo Paz Delgado. ¡Remonta en la altura!",
		"home_id": "EC_01", "away_id": "BR_00", "weather": "noche",
		"start_h": 0, "start_a": 2, "start_min": 65,
	},
	{
		"title": "Milagro en el Monumental Bajo la Lluvia",
		"desc": "Minuto 68', River Plate pierde 1-3 ante Inter de Milán bajo un diluvio intenso. ¡Haz historia!",
		"home_id": "AR_00", "away_id": "IT_00", "weather": "lluvia",
		"start_h": 1, "start_a": 3, "start_min": 68,
	},
	{
		"title": "Remontada en el Bernabéu (Champions)",
		"desc": "Minuto 72', Real Madrid abajo 0-1 ante Manchester City. ¡Dos goles para clasificar!",
		"home_id": "ES_00", "away_id": "EN_00", "weather": "atardecer",
		"start_h": 0, "start_a": 1, "start_min": 72,
	},
	{
		"title": "Tormenta Invernal en Múnich",
		"desc": "Minuto 60', Bayern Múnich pierde 0-2 contra PSG bajo una nevada feroz con balón naranja.",
		"home_id": "DE_00", "away_id": "FR_00", "weather": "nieve",
		"start_h": 0, "start_a": 2, "start_min": 60,
	},
]


func _ready() -> void:
	theme = UiTheme.theme_main
	AudioManager.set_menu_music()
	_load_editor_state()
	_check_tournament_return()
	_rebuild()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _load_editor_state() -> void:
	var cc: Dictionary = GameData.user_settings.get("custom_club", {})
	ed_name = str(cc.get("name", "Atlético Pizarra FC"))
	ed_short = str(cc.get("short", "APZ"))
	ed_stadium = str(cc.get("stadium", "Estadio Pizarra Arena"))
	ed_pri = str(cc.get("primary", "#0ea5e9"))
	ed_sec = str(cc.get("secondary", "#0f172a"))
	ed_acc = str(cc.get("accent", "#f59e0b"))
	ed_shape = int(cc.get("shape", 2))
	ed_pat = int(cc.get("pattern", 1))
	ed_emb = int(cc.get("emblem", 1))


func _check_tournament_return() -> void:
	var t: Dictionary = GameData.custom_tournament
	if t.is_empty() or not bool(t.get("in_match", false)):
		return
	t["in_match"] = false
	var res: Dictionary = GameData.last_match_result
	if res.is_empty():
		return
	active_tab = "torneo"
	var won := bool(res.get("won", false))
	var r_idx := int(t.get("round", 0))
	if won:
		t["round"] = r_idx + 1
		if int(t["round"]) >= 3:
			t["champion"] = str(GameData.get_club(str(t["my_club_id"]))["name"])
			GameData.unlock_achievement("tournament_win")
			status_msg = "🏆 ¡CAMPEÓN DEL TORNEO PERSONALIZADO! ¡Ceremonia de Trofeo desbloqueada!"
		else:
			status_msg = "¡Victoria %d-%d! Avanzas a la siguiente ronda." % [int(res.get("home_score", 1)), int(res.get("away_score", 0))]
	else:
		t["eliminated"] = true
		status_msg = "Eliminado en ronda %d (%d-%d). ¡Inténtalo de nuevo!" % [r_idx + 1, int(res.get("home_score", 0)), int(res.get("away_score", 1))]


func _rebuild() -> void:
	for ch in get_children():
		ch.queue_free()
	var _ts_sc := load("res://scripts/ui/touch_scroll.gd")
	if _ts_sc != null:
		add_child(_ts_sc.new())

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = UiTheme.COL_BG_DARK
	add_child(bg)

	var top_acc := ColorRect.new()
	top_acc.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_acc.custom_minimum_size = Vector2(0, 4)
	top_acc.color = UiTheme.COL_PURPLE
	add_child(top_acc)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	margin.add_child(vb)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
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
	title.text = "MODOS EXTRA, EDITOR Y LOGROS"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(title, 26, UiTheme.COL_PURPLE)
	hdr.add_child(title)

	var b_guide := Button.new()
	b_guide.text = "🎮 Guía"
	b_guide.focus_mode = Control.FOCUS_NONE
	b_guide.custom_minimum_size = Vector2(106, 40)
	UiTheme.style_primary_button(b_guide, UiTheme.COL_ACCENT)
	b_guide.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		var ov := ColorRect.new()
		ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ov.color = Color(0.01, 0.02, 0.05, 0.82)
		var cc := CenterContainer.new()
		cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ov.add_child(cc)
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(460, 0)
		card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.08, 0.14, 0.98), UiTheme.COL_ACCENT, 14, 22, 18, 2))
		cc.add_child(card)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 8)
		card.add_child(cv)
		var gt := Label.new()
		gt.text = "🎮 GUÍA RÁPIDA DE CONTROLES"
		gt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(gt, 18, UiTheme.COL_GOLD)
		cv.add_child(gt)
		for row_txt in [
			"• Pase + Sprint: ejecuta pared rápida 1-2 (el pasador pica al espacio)",
			"• Pase cargado: centro elevado / cambio de frente automático",
			"• Tiro colocado: curva con efecto Magnus hacia el segundo palo",
			"• Tácticas Rápidas (arriba izq.): Presión Alta / Contraataque / Posesión",
			"• Calidad Gráfica (Ajustes): Bajo / Medio / Alto para optimizar FPS",
			"• Control Bluetooth / USB-C: oculta los botones táctiles automáticamente",
		]:
			var rl := Label.new()
			rl.text = row_txt
			rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			UiTheme.style_heading(rl, 12, Color(0.90, 0.94, 0.98))
			cv.add_child(rl)
		var b_ok := Button.new()
		b_ok.text = "Cerrar"
		b_ok.focus_mode = Control.FOCUS_NONE
		b_ok.custom_minimum_size = Vector2(140, 36)
		b_ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		UiTheme.style_primary_button(b_ok, UiTheme.COL_GOLD)
		b_ok.pressed.connect(func() -> void: ov.queue_free())
		cv.add_child(b_ok)
		add_child(ov)
	)
	hdr.add_child(b_guide)

	# Tabs
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	vb.add_child(tab_row)
	for pair in [
		["penales", "🥅 Penales"],
		["torneo", "🏆 Torneo Personalizado"],
		["remontadas", "⚡ Remontadas"],
		["editor", "🎨 Editor de Club"],
		["logros", "🏅 Logros (%d/%d)" % [GameData.unlocked_achievements.size(), GameData.ACHIEVEMENT_DEFS.size()]],
	]:
		var tb := Button.new()
		tb.text = str(pair[1])
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0, 40)
		if active_tab == str(pair[0]):
			UiTheme.style_primary_button(tb, UiTheme.COL_ACCENT)
		var tk := str(pair[0])
		tb.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			active_tab = tk
			status_msg = ""
			_rebuild()
		)
		tab_row.add_child(tb)

	if not status_msg.is_empty():
		var toast := Label.new()
		toast.text = status_msg
		toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(toast, 15, UiTheme.COL_GOLD)
		vb.add_child(toast)

	var content := PanelContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(content)

	match active_tab:
		"penales": _build_tab_penales(content)
		"torneo": _build_tab_torneo(content)
		"remontadas": _build_tab_remontadas(content)
		"editor": _build_tab_editor(content)
		"logros": _build_tab_logros(content)


func _build_tab_penales(parent: Control) -> void:
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)
	parent.add_child(vb)

	var h := Label.new()
	h.text = "TANDA DE PENALES DIRECTA 3D"
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(h, 24, UiTheme.COL_GOLD)
	vb.add_child(h)

	var desc := Label.new()
	desc.text = "5 lanzamientos alternados + muerte súbita. Apunta y patea como delantero, luego elige hacia qué palo lanzarte como arquero."
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
	vb.add_child(desc)

	var hc := GameData.get_club(pen_home_id)
	var ac := GameData.get_club(pen_away_id)
	var vs := HBoxContainer.new()
	vs.alignment = BoxContainer.ALIGNMENT_CENTER
	vs.add_theme_constant_override("separation", 28)
	vb.add_child(vs)

	var hv := VBoxContainer.new()
	hv.alignment = BoxContainer.ALIGNMENT_CENTER
	vs.add_child(hv)
	hv.add_child(UiTheme.create_club_badge(hc, 92))
	var hl := Label.new()
	hl.text = str(hc["name"])
	UiTheme.style_heading(hl, 16, Color.WHITE)
	hv.add_child(hl)
	var b_h := Button.new()
	b_h.text = "Cambiar Local"
	b_h.pressed.connect(func() -> void:
		var ks := GameData.clubs.keys()
		pen_home_id = str(ks[randi_range(0, ks.size() - 1)])
		_rebuild()
	)
	hv.add_child(b_h)

	var vsl := Label.new()
	vsl.text = "VS"
	UiTheme.style_heading(vsl, 28, UiTheme.COL_GOLD)
	vs.add_child(vsl)

	var av := VBoxContainer.new()
	av.alignment = BoxContainer.ALIGNMENT_CENTER
	vs.add_child(av)
	av.add_child(UiTheme.create_club_badge(ac, 92))
	var al := Label.new()
	al.text = str(ac["name"])
	UiTheme.style_heading(al, 16, Color.WHITE)
	av.add_child(al)
	var b_a := Button.new()
	b_a.text = "Cambiar Rival"
	b_a.pressed.connect(func() -> void:
		var ks := GameData.clubs.keys()
		pen_away_id = str(ks[randi_range(0, ks.size() - 1)])
		_rebuild()
	)
	av.add_child(b_a)

	var b_go := Button.new()
	b_go.text = "¡INICIAR TANDA DE PENALES!"
	b_go.custom_minimum_size = Vector2(280, 50)
	b_go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiTheme.style_primary_button(b_go, UiTheme.COL_ACCENT)
	b_go.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		GameData.match_config = {
			"mode": "penalties",
			"home_id": pen_home_id,
			"away_id": pen_away_id,
			"weather": "noche",
			"duration_sec": 90.0,
			"difficulty": str(GameData.user_settings.get("difficulty", "aficionado")),
			"control_mode": "jugador",
			"competition": "Tanda de Penales",
			"drill_type": "target_shot",
			"start_home_score": 0, "start_away_score": 0, "start_minute": 0, "comeback_title": "",
		}
		get_tree().change_scene_to_file("res://scenes/match_3d.tscn")
	)
	vb.add_child(b_go)


func _build_tab_torneo(parent: Control) -> void:
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	parent.add_child(vb)

	var t: Dictionary = GameData.custom_tournament
	if t.is_empty():
		var h := Label.new()
		h.text = "COPA PERSONALIZADA — ELIMINACIÓN DIRECTA (8 CLUBES)"
		h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(h, 22, UiTheme.COL_GOLD)
		vb.add_child(h)

		var d := Label.new()
		d.text = "Crea un torneo relámpago de 8 clubes (Cuartos, Semifinal y Final) con tu club personalizado o uno de las 10 ligas."
		d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
		vb.add_child(d)

		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 14)
		vb.add_child(row)

		for pick in [["CUSTOM_00", "Jugar con Mi Club Creado"], ["EC_00", "Jugar con Rayo del Valle"], ["ES_00", "Jugar con Corona Castellana"]]:
			var b := Button.new()
			b.text = str(pick[1])
			b.custom_minimum_size = Vector2(220, 48)
			UiTheme.style_primary_button(b, UiTheme.COL_ACCENT if str(pick[0]) == "CUSTOM_00" else UiTheme.COL_GOLD)
			var cid := str(pick[0])
			b.pressed.connect(func() -> void:
				AudioManager.play_sfx("confirm")
				_start_custom_tournament(cid)
				_rebuild()
			)
			row.add_child(b)
		return

	var r_idx := int(t.get("round", 0))
	var r_names := ["CUARTOS DE FINAL", "SEMIFINAL", "GRAN FINAL"]
	var my_c := GameData.get_club(str(t["my_club_id"]))

	if not str(t.get("champion", "")).is_empty():
		var ch_l := Label.new()
		ch_l.text = "🏆 ¡%s CAMPEÓN DE LA COPA PERSONALIZADA! 🏆" % str(t["champion"]).to_upper()
		ch_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(ch_l, 26, UiTheme.COL_GOLD)
		vb.add_child(ch_l)
		vb.add_child(UiTheme.create_club_badge(my_c, 108))
		var b_new := Button.new()
		b_new.text = "Crear Nuevo Torneo"
		b_new.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		UiTheme.style_primary_button(b_new, UiTheme.COL_ACCENT)
		b_new.pressed.connect(func() -> void:
			GameData.custom_tournament = {}
			_rebuild()
		)
		vb.add_child(b_new)
		return

	if bool(t.get("eliminated", false)):
		var el := Label.new()
		el.text = "Eliminado del Torneo en %s." % r_names[clampi(r_idx, 0, 2)]
		el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(el, 22, UiTheme.COL_DANGER)
		vb.add_child(el)
		var b_rst := Button.new()
		b_rst.text = "Nuevo Torneo"
		b_rst.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		UiTheme.style_primary_button(b_rst, UiTheme.COL_GOLD)
		b_rst.pressed.connect(func() -> void:
			GameData.custom_tournament = {}
			_rebuild()
		)
		vb.add_child(b_rst)
		return

	var opps: Array = t["opponents"]
	var opp_id := str(opps[clampi(r_idx, 0, opps.size() - 1)])
	var opp_c := GameData.get_club(opp_id)

	var rh := Label.new()
	rh.text = "TORNEO PERSONALIZADO — %s" % r_names[clampi(r_idx, 0, 2)]
	rh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(rh, 22, UiTheme.COL_GOLD)
	vb.add_child(rh)

	var vs := HBoxContainer.new()
	vs.alignment = BoxContainer.ALIGNMENT_CENTER
	vs.add_theme_constant_override("separation", 24)
	vb.add_child(vs)
	vs.add_child(UiTheme.create_club_badge(my_c, 84))
	var vl := Label.new()
	vl.text = "%s\nVS\n%s" % [str(my_c["name"]), str(opp_c["name"])]
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(vl, 18, Color.WHITE)
	vs.add_child(vl)
	vs.add_child(UiTheme.create_club_badge(opp_c, 84))

	var b_play := Button.new()
	b_play.text = "¡JUGAR %s EN 3D!" % r_names[clampi(r_idx, 0, 2)]
	b_play.custom_minimum_size = Vector2(280, 48)
	b_play.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiTheme.style_primary_button(b_play, UiTheme.COL_ACCENT)
	b_play.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		t["in_match"] = true
		GameData.match_config = {
			"mode": "tournament",
			"home_id": str(t["my_club_id"]),
			"away_id": opp_id,
			"weather": "noche" if r_idx == 2 else "atardecer",
			"duration_sec": float(GameData.user_settings.get("duration_sec", 120.0)),
			"difficulty": str(GameData.user_settings.get("difficulty", "aficionado")),
			"control_mode": "jugador",
			"competition": "Copa Personalizada (%s)" % r_names[clampi(r_idx, 0, 2)],
			"drill_type": "target_shot",
			"start_home_score": 0, "start_away_score": 0, "start_minute": 0, "comeback_title": "",
		}
		get_tree().change_scene_to_file("res://scenes/match_3d.tscn")
	)
	vb.add_child(b_play)


func _start_custom_tournament(my_cid: String) -> void:
	var pool := GameData.clubs.keys()
	pool.shuffle()
	var opps: Array[String] = []
	for cid in pool:
		if cid != my_cid and cid != "CUSTOM_00":
			opps.append(cid)
			if opps.size() >= 3:
				break
	GameData.custom_tournament = {
		"my_club_id": my_cid,
		"opponents": opps,
		"round": 0,
		"eliminated": false,
		"champion": "",
		"in_match": false,
	}


func _build_tab_remontadas(parent: Control) -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	parent.add_child(grid)

	for cb in COMEBACKS:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_GOLD, UiTheme.COL_PANEL_LIGHT, 12, 16, 12))
		grid.add_child(card)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 8)
		card.add_child(cv)

		var tl := Label.new()
		tl.text = "⚡ " + str(cb["title"])
		UiTheme.style_heading(tl, 17, UiTheme.COL_GOLD)
		cv.add_child(tl)

		var dl := Label.new()
		dl.text = str(cb["desc"])
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		dl.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
		cv.add_child(dl)

		var btn := Button.new()
		btn.text = "Aceptar Desafío"
		UiTheme.style_primary_button(btn, UiTheme.COL_ACCENT)
		var cb_copy: Dictionary = cb
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("confirm")
			GameData.match_config = {
				"mode": "comeback",
				"home_id": str(cb_copy["home_id"]),
				"away_id": str(cb_copy["away_id"]),
				"weather": str(cb_copy["weather"]),
				"duration_sec": 120.0,
				"difficulty": str(GameData.user_settings.get("difficulty", "aficionado")),
				"control_mode": "jugador",
				"competition": "Remontada Histórica",
				"drill_type": "target_shot",
				"start_home_score": int(cb_copy["start_h"]),
				"start_away_score": int(cb_copy["start_a"]),
				"start_minute": int(cb_copy["start_min"]),
				"comeback_title": str(cb_copy["title"]),
			}
			get_tree().change_scene_to_file("res://scenes/match_3d.tscn")
		)
		cv.add_child(btn)


func _build_tab_editor(parent: Control) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	parent.add_child(h)

	# Left: Live Crest Preview
	var lv := VBoxContainer.new()
	lv.custom_minimum_size = Vector2(280, 0)
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	lv.add_theme_constant_override("separation", 10)
	h.add_child(lv)

	var preview_club := {
		"name": ed_name, "short": ed_short,
		"primary": ed_pri, "secondary": ed_sec, "accent": ed_acc,
		"shape": ed_shape, "pattern": ed_pat, "emblem": ed_emb,
	}
	lv.add_child(UiTheme.create_club_badge(preview_club, 146))
	var pn := Label.new()
	pn.text = ed_name
	pn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(pn, 20, Color.WHITE)
	lv.add_child(pn)
	var ps := Label.new()
	ps.text = ed_stadium
	ps.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ps.add_theme_color_override("font_color", UiTheme.COL_GOLD)
	lv.add_child(ps)

	# Right: Controls
	var rv := VBoxContainer.new()
	rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv.add_theme_constant_override("separation", 8)
	h.add_child(rv)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	rv.add_child(name_row)
	var le_name := LineEdit.new()
	le_name.text = ed_name
	le_name.placeholder_text = "Nombre del Club"
	le_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	le_name.text_changed.connect(func(t: String) -> void: ed_name = t)
	name_row.add_child(le_name)

	var le_short := LineEdit.new()
	le_short.text = ed_short
	le_short.max_length = 4
	le_short.custom_minimum_size = Vector2(90, 0)
	le_short.text_changed.connect(func(t: String) -> void: ed_short = t.to_upper())
	name_row.add_child(le_short)

	# Shape, Pattern, Emblem cyclers
	var cyc_row := HBoxContainer.new()
	cyc_row.add_theme_constant_override("separation", 8)
	rv.add_child(cyc_row)

	var b_sh := Button.new()
	b_sh.text = "Forma Escudo (%d/6)" % ((ed_shape % 6) + 1)
	b_sh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_sh.pressed.connect(func() -> void:
		ed_shape = (ed_shape + 1) % 6
		_rebuild()
	)
	cyc_row.add_child(b_sh)

	var b_pa := Button.new()
	b_pa.text = "Diseño (%d/8)" % ((ed_pat % 8) + 1)
	b_pa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_pa.pressed.connect(func() -> void:
		ed_pat = (ed_pat + 1) % 8
		_rebuild()
	)
	cyc_row.add_child(b_pa)

	var b_em := Button.new()
	b_em.text = "Emblema (%d/8)" % ((ed_emb % 8) + 1)
	b_em.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_em.pressed.connect(func() -> void:
		ed_emb = (ed_emb + 1) % 8
		_rebuild()
	)
	cyc_row.add_child(b_em)

	# Color swatch rows (Primary, Secondary, Accent)
	for slot in [["Color Principal:", "pri"], ["Color Secundario:", "sec"], ["Color Borde / Detalle:", "acc"]]:
		var crow := HBoxContainer.new()
		crow.add_theme_constant_override("separation", 6)
		rv.add_child(crow)
		var cl := Label.new()
		cl.text = str(slot[0])
		cl.custom_minimum_size = Vector2(160, 0)
		crow.add_child(cl)
		var sk := str(slot[1])
		for hex in COLOR_SWATCHES:
			var sw := Button.new()
			sw.custom_minimum_size = Vector2(32, 28)
			sw.add_theme_stylebox_override("normal", UiTheme.make_panel_style(Color(hex), Color.WHITE, 6, 2, 2, 1))
			var hx: String = str(hex)
			sw.pressed.connect(func() -> void:
				AudioManager.play_sfx("click")
				if sk == "pri": ed_pri = hx
				elif sk == "sec": ed_sec = hx
				else: ed_acc = hx
				_rebuild()
			)
			crow.add_child(sw)

	var b_save := Button.new()
	b_save.text = "Guardar Mi Club Personalizado"
	b_save.custom_minimum_size = Vector2(0, 44)
	UiTheme.style_primary_button(b_save, UiTheme.COL_ACCENT)
	b_save.pressed.connect(func() -> void:
		AudioManager.play_sfx("confirm")
		GameData.user_settings["custom_club"] = {
			"name": ed_name if not ed_name.strip_edges().is_empty() else "Atlético Pizarra FC",
			"short": ed_short if not ed_short.strip_edges().is_empty() else "APZ",
			"stadium": ed_stadium,
			"primary": ed_pri, "secondary": ed_sec, "accent": ed_acc,
			"shape": ed_shape, "pattern": ed_pat, "emblem": ed_emb,
		}
		GameData.save_settings()
		GameData.unlock_achievement("custom_club")
		status_msg = "¡Club guardado! Ya puedes usarlo en Exhibición y Torneo Personalizado."
		_rebuild()
	)
	rv.add_child(b_save)


func _build_tab_logros(parent: Control) -> void:
	var shop_scr := load("res://scripts/data/shop_data.gd")
	var st_d: Dictionary = shop_scr.load_state()
	var unl: Dictionary = st_d.get("unlocked_ach", {})
	var coins := int(st_d.get("coins", 0))

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	parent.add_child(outer)

	var hdr := HBoxContainer.new()
	outer.add_child(hdr)
	var cnt_l := Label.new()
	cnt_l.text = "🏆 LOGROS PLAYMAKER FC  —  %d / %d desbloqueados" % [unl.size(), shop_scr.ACHIEVEMENTS.size()]
	cnt_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.style_heading(cnt_l, 15, UiTheme.COL_GOLD)
	hdr.add_child(cnt_l)
	var coin_l := Label.new()
	coin_l.text = "🪙 %d Monedas" % coins
	UiTheme.style_mono(coin_l, 14, UiTheme.COL_GOLD)
	hdr.add_child(coin_l)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	sc.add_child(grid)

	for ach in shop_scr.ACHIEVEMENTS:
		var aid := str(ach["id"])
		var unlocked := bool(unl.get(aid, false)) or bool(GameData.unlocked_achievements.get(aid, false))
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UiTheme.make_accent_card_style(UiTheme.COL_GOLD if unlocked else UiTheme.COL_BORDER, UiTheme.COL_PANEL_LIGHT if unlocked else UiTheme.COL_PANEL, 10, 12, 10))
		grid.add_child(card)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)
		var tl := Label.new()
		tl.text = "%s %s" % ["🏆" if unlocked else "🔒", str(ach["title"])]
		UiTheme.style_heading(tl, 13, UiTheme.COL_GOLD if unlocked else UiTheme.COL_TEXT_MUTED)
		cv.add_child(tl)
		var dl := Label.new()
		dl.text = str(ach["desc"])
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_size_override("font_size", 11)
		dl.add_theme_color_override("font_color", UiTheme.COL_TEXT if unlocked else UiTheme.COL_TEXT_MUTED)
		cv.add_child(dl)
		var st := Label.new()
		st.text = ("✓ DESBLOQUEADO (+%d 🪙)" if unlocked else "Recompensa: +%d 🪙") % int(ach["reward"])
		UiTheme.style_heading(st, 10, UiTheme.COL_ACCENT if unlocked else Color(0.55, 0.62, 0.72))
		cv.add_child(st)
