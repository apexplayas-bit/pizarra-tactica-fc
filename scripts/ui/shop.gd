extends Control
## Playmaker FC Tienda (Shop) — Buy & equip 3D Balls, Boots, Stadiums, and Special Kits.

const ShopDataScript := preload("res://scripts/data/shop_data.gd")
const TouchScrollScript := preload("res://scripts/ui/touch_scroll.gd")

var _cat := "balones" # balones, botas, estadios, kits
var _status := ""


func _ready() -> void:
	theme = UiTheme.theme_main
	_rebuild_ui()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _rebuild_ui() -> void:
	for ch in get_children():
		ch.queue_free()
	add_child(TouchScrollScript.new())

	var st := ShopDataScript.load_state()
	var coins := int(st.get("coins", 0))
	var owned: Array = st.get("owned", [])
	var equipped: Dictionary = st.get("equipped", {})

	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/ui/menu_stadium_night.jpg"):
		bg.texture = load("res://assets/ui/menu_stadium_night.jpg") as Texture2D
	add_child(bg)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.045, 0.09, 0.78)
	add_child(dim)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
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
	b_back.focus_mode = Control.FOCUS_NONE
	b_back.custom_minimum_size = Vector2(96, 38)
	b_back.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)
	hdr.add_child(b_back)

	var title := Label.new()
	title.text = "🛍 TIENDA PLAYMAKER FC"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(title, 24, UiTheme.COL_GOLD)
	hdr.add_child(title)

	var coin_p := PanelContainer.new()
	coin_p.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.10, 0.09, 0.03, 0.94), UiTheme.COL_GOLD, 16, 14, 6, 2))
	hdr.add_child(coin_p)
	var coin_l := Label.new()
	coin_l.text = "🪙 %d Monedas" % coins
	UiTheme.style_mono(coin_l, 15, UiTheme.COL_GOLD)
	coin_p.add_child(coin_l)

	# Category tabs
	var tab_shell := PanelContainer.new()
	tab_shell.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.04, 0.075, 0.13, 0.88), Color(0.22, 0.34, 0.46, 0.6), 18, 8, 4, 1))
	vb.add_child(tab_shell)
	var tab_h := HBoxContainer.new()
	tab_h.add_theme_constant_override("separation", 6)
	tab_shell.add_child(tab_h)

	for spec in [["balones", "⚽ BALONES"], ["botas", "👟 BOTAS"], ["estadios", "🏟 ESTADIOS"], ["kits", "👕 EQUIPACIONES"]]:
		var b := Button.new()
		b.text = str(spec[1])
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 34)
		var is_act := (_cat == str(spec[0]))
		if is_act:
			UiTheme.style_primary_button(b, UiTheme.COL_ACCENT)
			b.add_theme_color_override("font_color", Color(0.03, 0.06, 0.12))
		else:
			b.flat = true
			b.add_theme_color_override("font_color", Color(0.84, 0.90, 0.96))
		var kc := str(spec[0])
		b.pressed.connect(func() -> void:
			AudioManager.play_sfx("click")
			_cat = kc
			_status = ""
			_rebuild_ui()
		)
		tab_h.add_child(b)

	# Daily Challenges progress strip
	var d_claimed: Dictionary = st.get("daily_claimed", {})
	var d_bar := PanelContainer.new()
	d_bar.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.08, 0.14, 0.90), UiTheme.COL_GOLD.darkened(0.25), 10, 10, 6, 1))
	vb.add_child(d_bar)
	var d_row := HBoxContainer.new()
	d_row.add_theme_constant_override("separation", 10)
	d_bar.add_child(d_row)
	var d_lbl := Label.new()
	d_lbl.text = "🎯 RETOS:"
	UiTheme.style_heading(d_lbl, 11, UiTheme.COL_GOLD)
	d_row.add_child(d_lbl)
	var d_specs := [
		["d_win2", "2 Victorias", int(st.get("daily_wins", 0)), 2, 15],
		["d_gol3", "3 Goles", int(st.get("daily_goals", 0)), 3, 15],
		["d_cs1", "Valla Invicta", int(st.get("daily_cs", 0)), 1, 20],
		["d_derby", "Clásico", int(st.get("daily_derby", 0)), 1, 25],
	]
	for ds in d_specs:
		var done := bool(d_claimed.get(str(ds[0]), false))
		var chip := Label.new()
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var cur_v := mini(int(ds[2]), int(ds[3]))
		chip.text = ("%s ✓ (+%d)" % [str(ds[1]), int(ds[4])]) if done else ("%s %d/%d (+%d)" % [str(ds[1]), cur_v, int(ds[3]), int(ds[4])])
		UiTheme.style_heading(chip, 10, UiTheme.COL_EMERALD if done else Color(0.84, 0.90, 0.96))
		d_row.add_child(chip)

	if not _status.is_empty():
		var sl := Label.new()
		sl.text = _status
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(sl, 13, UiTheme.COL_ACCENT)
		vb.add_child(sl)

	# Items Grid
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	sc.add_child(grid)

	for item in ShopDataScript.CATALOG:
		if str(item["cat"]) != _cat:
			continue
		var iid := str(item["id"])
		var price := int(item["price"])
		var is_owned: bool = (iid in owned) or price == 0
		var is_eq: bool = str(equipped.get(_cat, "")) == iid

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var brd := UiTheme.COL_GOLD if is_eq else (UiTheme.COL_ACCENT if is_owned else Color(0.24, 0.36, 0.48, 0.7))
		card.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.055, 0.095, 0.16, 0.94), brd, 14, 16, 14, 2 if is_eq else 1, is_eq))
		grid.add_child(card)

		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 8)
		card.add_child(cv)

		# Swatch circle preview
		var sw_c := CenterContainer.new()
		cv.add_child(sw_c)
		var sw := PanelContainer.new()
		sw.custom_minimum_size = Vector2(68, 68)
		sw.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color.from_string(str(item["color"]), Color.WHITE), Color.WHITE, 34, 4, 4, 2))
		sw_c.add_child(sw)
		var emoji := Label.new()
		emoji.text = "⚽" if _cat == "balones" else ("👟" if _cat == "botas" else ("🏟" if _cat == "estadios" else "👕"))
		emoji.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		emoji.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		emoji.add_theme_font_size_override("font_size", 28)
		sw.add_child(emoji)

		var nm := Label.new()
		nm.text = str(item["name"])
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.style_heading(nm, 15, Color.WHITE)
		cv.add_child(nm)

		var desc := Label.new()
		desc.text = str(item["desc"])
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 11)
		desc.add_theme_color_override("font_color", UiTheme.COL_TEXT_MUTED)
		cv.add_child(desc)

		var btn := Button.new()
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(0, 36)
		if is_eq:
			btn.text = "✓ EQUIPADO"
			btn.disabled = true
			UiTheme.style_primary_button(btn, UiTheme.COL_GOLD)
		elif is_owned:
			btn.text = "Equipar"
			UiTheme.style_primary_button(btn, UiTheme.COL_ACCENT)
			btn.pressed.connect(func() -> void:
				AudioManager.play_sfx("confirm")
				var cur := ShopDataScript.load_state()
				var eq: Dictionary = cur.get("equipped", {})
				eq[_cat] = iid
				cur["equipped"] = eq
				ShopDataScript.save_state(cur)
				if _cat == "balones":
					GameData.match_config["ball_style"] = str(item["val"])
				_status = "✅ Equipado: %s" % str(item["name"])
				_rebuild_ui()
			)
		else:
			btn.text = "Comprar • %d 🪙" % price
			btn.disabled = coins < price
			UiTheme.style_primary_button(btn, UiTheme.COL_INFO if coins >= price else Color(0.25, 0.30, 0.38))
			btn.pressed.connect(func() -> void:
				var cur := ShopDataScript.load_state()
				if int(cur.get("coins", 0)) < price:
					_status = "⚠ No tienes suficientes monedas."
					_rebuild_ui()
					return
				cur["coins"] = int(cur.get("coins", 0)) - price
				var ow: Array = cur.get("owned", [])
				if not (iid in ow):
					ow.append(iid)
				cur["owned"] = ow
				var eq: Dictionary = cur.get("equipped", {})
				eq[_cat] = iid
				cur["equipped"] = eq
				ShopDataScript.save_state(cur)
				if _cat == "balones":
					GameData.match_config["ball_style"] = str(item["val"])
				AudioManager.play_sfx("confirm")
				ShopDataScript.unlock_achievement("shop_buyer", self)
				_status = "🎉 ¡Comprado y equipado: %s!" % str(item["name"])
				_rebuild_ui()
			)
		cv.add_child(btn)
