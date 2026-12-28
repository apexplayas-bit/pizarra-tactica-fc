class_name ShopData
extends RefCounted
## Standalone OTA-updatable Shop, Coins, Manager Profile, and Expanded Achievements store.
## Persists cleanly to user://playmaker_store.json so it works identically on base APK v1.0.0.

const SAVE_PATH := "user://playmaker_store.json"

const CATALOG := [
	# Balones 3D
	{"id": "ball_clasico",     "cat": "balones",  "name": "Balón Clásico",         "price": 0,   "desc": "Balón oficial de torneo",               "val": "clasico",   "color": "#f8fafc"},
	{"id": "ball_dorado",      "cat": "balones",  "name": "Balón Pro Oro",         "price": 250, "desc": "Edición campeones en blanco y oro",     "val": "dorado",    "color": "#f5c542"},
	{"id": "ball_neon",        "cat": "balones",  "name": "Balón Neón Nocturno",   "price": 320, "desc": "Alta visibilidad bajo reflectores",     "val": "neon",      "color": "#10f08f"},
	{"id": "ball_naranja",     "cat": "balones",  "name": "Balón Invierno Pro",    "price": 180, "desc": "Naranja de lluvia y nieve",             "val": "naranja",   "color": "#fb7014"},
	{"id": "ball_champions",   "cat": "balones",  "name": "Balón Estrellas UCL",   "price": 360, "desc": "Edición noche mágica de Champions",     "val": "dorado",    "color": "#1d4ed8"},
	{"id": "ball_libertadores","cat": "balones",  "name": "Balón Gloria Eterna",   "price": 340, "desc": "Fuego dorado de CONMEBOL Libertadores", "val": "naranja",   "color": "#eab308"},
	{"id": "ball_retro",       "cat": "balones",  "name": "Balón Retro 1970",      "price": 210, "desc": "Cuero clásico de los mundiales",        "val": "clasico",   "color": "#b45309"},
	# Botas / Tacos
	{"id": "boot_clasica",     "cat": "botas",    "name": "Botas Clásicas",        "price": 0,   "desc": "Tacos equilibrados de cuero",           "val": "clasica",   "color": "#1f2937"},
	{"id": "boot_neon",        "cat": "botas",    "name": "Botas Velocidad Neón",  "price": 220, "desc": "Diseño ligero verde eléctrico",         "val": "neon",      "color": "#14e888"},
	{"id": "boot_oro",         "cat": "botas",    "name": "Botas Oro Campeón",     "price": 450, "desc": "Edición limitada Balón de Oro",         "val": "oro",       "color": "#f5b818"},
	{"id": "boot_furia",       "cat": "botas",    "name": "Botas Rojo Furia",      "price": 280, "desc": "Tacos agresivos de delantero",          "val": "furia",     "color": "#ef2a35"},
	{"id": "boot_galaxia",     "cat": "botas",    "name": "Botas Galaxia Azul",    "price": 300, "desc": "Acabado metálico zafiro pro",           "val": "galaxia",   "color": "#38bdf8"},
	{"id": "boot_platino",     "cat": "botas",    "name": "Botas Platino Elite",   "price": 390, "desc": "Plateado ultraligero de final",         "val": "platino",   "color": "#cbd5e1"},
	{"id": "boot_carbono",     "cat": "botas",    "name": "Botas Carbono Stealth", "price": 260, "desc": "Negro mate de máxima tracción",         "val": "carbono",   "color": "#0f172a"},
	# Estadios / Canchas
	{"id": "stad_clasico",     "cat": "estadios", "name": "Césped Clásico",        "price": 0,   "desc": "Estadio principal iluminado",           "val": "clasico",   "color": "#1e7a3a"},
	{"id": "stad_esmeralda",   "cat": "estadios", "name": "Arena Esmeralda HD",    "price": 400, "desc": "Césped vibrante con franjas pro",       "val": "esmeralda", "color": "#0ea862"},
	{"id": "stad_dorada",      "cat": "estadios", "name": "Estadio Dorado Final",  "price": 550, "desc": "Atmósfera de gran final mundial",       "val": "dorada",    "color": "#d4a62a"},
	{"id": "stad_neon",        "cat": "estadios", "name": "Arena Nocturna Neón",   "price": 480, "desc": "Reflectores cian y ambiente eléctrico", "val": "neon",      "color": "#06b6d4"},
	{"id": "stad_copa",        "cat": "estadios", "name": "Estadio Monumental",    "price": 520, "desc": "Tarde dorada de gran clásico",          "val": "copa",      "color": "#ca8a04"},
	# Equipaciones Especiales
	{"id": "kit_default",      "cat": "kits",     "name": "Uniforme Oficial",      "price": 0,   "desc": "Kit oficial del club o selección",      "val": "default",   "color": "#38bdf8"},
	{"id": "kit_leyenda",      "cat": "kits",     "name": "Edición Leyenda",       "price": 500, "desc": "Negro y oro de colección",              "val": "leyenda",   "color": "#111827"},
	{"id": "kit_campeon",      "cat": "kits",     "name": "Edición Campeón",       "price": 380, "desc": "Blanco real con detalles cian",         "val": "campeon",   "color": "#e2e8f0"},
	{"id": "kit_retro_oro",    "cat": "kits",     "name": "Kit Retro Dorado",      "price": 420, "desc": "Dorado clásico con cuello negro",       "val": "retro_oro", "color": "#f59e0b"},
	{"id": "kit_galactico",    "cat": "kits",     "name": "Kit Galáctico Cian",    "price": 460, "desc": "Azul profundo con líneas láser cian",   "val": "galactico", "color": "#0284c7"},
]

const ACHIEVEMENTS := [
	{"id": "first_match",    "title": "Debut en la Cancha",    "desc": "Juega tu primer partido 3D",              "reward": 100},
	{"id": "first_goal",     "title": "Goleador Nato",         "desc": "Marca tu primer gol en un partido",       "reward": 120},
	{"id": "hat_trick",      "title": "Triplete Histórico",    "desc": "Anota 3 goles en un solo partido",        "reward": 250},
	{"id": "clean_sheet",    "title": "Muralla Defensiva",     "desc": "Gana un partido sin recibir goles",       "reward": 180},
	{"id": "career_start",   "title": "Nuevo Mánager",         "desc": "Inicia una carrera DT con tu perfil",     "reward": 100},
	{"id": "nt_coach",       "title": "Seleccionador Nacional","desc": "Acepta la carta de una Selección",        "reward": 220},
	{"id": "first_signing",  "title": "Bombazo en el Mercado", "desc": "Realiza un fichaje en Modo Carrera",      "reward": 160},
	{"id": "cup_run",        "title": "Camino a la Gloria",    "desc": "Avanza de ronda en una Copa",             "reward": 200},
	{"id": "world_class",    "title": "Nivel Leyenda",         "desc": "Gana un partido en dificultad Leyenda",   "reward": 350},
	{"id": "shop_buyer",     "title": "Coleccionista",         "desc": "Compra tu primer artículo en la Tienda",  "reward": 150},
	{"id": "custom_tourn",   "title": "Organizador Pro",       "desc": "Crea un Torneo Personalizado",            "reward": 140},
	{"id": "skill_master",   "title": "Rey del Entreno",       "desc": "Completa un reto de habilidad 3D",        "reward": 160},
]


static func load_state() -> Dictionary:
	var def := {
		"coins": 650,
		"owned": ["ball_clasico", "boot_clasica", "stad_clasico", "kit_default"],
		"equipped": {"balones": "ball_clasico", "botas": "boot_clasica", "estadios": "stad_clasico", "kits": "kit_default"},
		"unlocked_ach": {},
		"manager_name": "Alejandro Ruiz",
		"manager_nation": "Ecuador",
		"manager_flag": "res://assets/flags/flag_EC.png",
		"music_track": 0,
	}
	if not FileAccess.file_exists(SAVE_PATH):
		return def
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return def
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return def
	var d: Dictionary = parsed
	for k in def.keys():
		if not d.has(k):
			d[k] = def[k]
	return d


static func get_equipped_ball_style() -> String:
	var st := load_state()
	var eq: Dictionary = st.get("equipped", {})
	var bid := str(eq.get("balones", "ball_clasico"))
	for item in CATALOG:
		if str(item["id"]) == bid:
			return str(item.get("val", "clasico"))
	return "clasico"


static func get_equipped_boot_color() -> Color:
	var st := load_state()
	var eq: Dictionary = st.get("equipped", {})
	var bid := str(eq.get("botas", "boot_clasica"))
	for item in CATALOG:
		if str(item["id"]) == bid:
			return Color(str(item.get("color", "#1f2937")))
	return Color(0.12, 0.16, 0.22)


static func get_equipped_stadium() -> String:
	var st := load_state()
	var eq: Dictionary = st.get("equipped", {})
	var sid := str(eq.get("estadios", "stad_clasico"))
	for item in CATALOG:
		if str(item["id"]) == sid:
			return str(item.get("val", "clasico"))
	return "clasico"


static func record_daily_progress(wins_add: int, goals_add: int, clean_sheet: bool, played_derby: bool) -> Array[String]:
	var st := load_state()
	var day_key := Time.get_date_string_from_system()
	if str(st.get("daily_key", "")) != day_key:
		st["daily_key"] = day_key
		st["daily_wins"] = 0
		st["daily_goals"] = 0
		st["daily_cs"] = 0
		st["daily_derby"] = 0
		st["daily_claimed"] = {}
	st["daily_wins"] = int(st.get("daily_wins", 0)) + wins_add
	st["daily_goals"] = int(st.get("daily_goals", 0)) + goals_add
	if clean_sheet:
		st["daily_cs"] = int(st.get("daily_cs", 0)) + 1
	if played_derby:
		st["daily_derby"] = int(st.get("daily_derby", 0)) + 1
	var claimed: Dictionary = st.get("daily_claimed", {})
	var notices: Array[String] = []
	var checks := [
		["d_win2", int(st["daily_wins"]) >= 2, 15, "Reto: 2 victorias (+15 🪙)"],
		["d_gol3", int(st["daily_goals"]) >= 3, 15, "Reto: 3 goles (+15 🪙)"],
		["d_cs1", int(st["daily_cs"]) >= 1, 20, "Reto: Portería en cero (+20 🪙)"],
		["d_derby", int(st["daily_derby"]) >= 1, 25, "Reto: Juega un Clásico (+25 🪙)"],
	]
	for ch in checks:
		var cid := str(ch[0])
		if bool(ch[1]) and not claimed.has(cid):
			claimed[cid] = true
			st["coins"] = int(st.get("coins", 0)) + int(ch[2])
			notices.append(str(ch[3]))
	st["daily_claimed"] = claimed
	save_state(st)
	return notices


static func save_state(st: Dictionary) -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(st))
		f.close()


static func add_coins(amount: int) -> int:
	var st := load_state()
	st["coins"] = maxi(0, int(st.get("coins", 0)) + amount)
	save_state(st)
	return int(st["coins"])


static func unlock_achievement(ach_id: String, host: Node = null) -> bool:
	var st := load_state()
	var unl: Dictionary = st.get("unlocked_ach", {})
	if unl.has(ach_id):
		return false
	var meta: Dictionary = {}
	for a in ACHIEVEMENTS:
		if str(a["id"]) == ach_id:
			meta = a
			break
	if meta.is_empty():
		return false
	unl[ach_id] = true
	st["unlocked_ach"] = unl
	var reward := int(meta.get("reward", 100))
	st["coins"] = int(st.get("coins", 0)) + reward
	save_state(st)
	if host != null:
		show_achievement_toast(host, str(meta["title"]), reward)
	return true


static func show_achievement_toast(host: Node, title: String, reward: int) -> void:
	var toast := PanelContainer.new()
	toast.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	toast.offset_left = 260
	toast.offset_right = -260
	toast.offset_top = 14
	toast.offset_bottom = 66
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.05, 0.11, 0.18, 0.96), UiTheme.COL_GOLD, 12, 16, 8, 2, true))
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast.add_child(h)
	var ic := Label.new()
	ic.text = "🏆"
	ic.add_theme_font_size_override("font_size", 22)
	h.add_child(ic)
	var lbl := Label.new()
	lbl.text = "LOGRO DESBLOQUEADO: %s  (+%d 🪙)" % [title.to_upper(), reward]
	UiTheme.style_heading(lbl, 12, UiTheme.COL_GOLD)
	h.add_child(lbl)
	host.add_child(toast)
	var tw := host.create_tween()
	tw.tween_interval(2.8)
	tw.tween_property(toast, "modulate:a", 0.0, 0.5)
	tw.tween_callback(toast.queue_free)


static func get_equipped_kit_override() -> Dictionary:
	var st := load_state()
	var eq: Dictionary = st.get("equipped", {})
	var kid := str(eq.get("kits", "kit_default"))
	match kid:
		"kit_leyenda":
			return {"primary": Color("#111827"), "secondary": Color("#f5c542"), "shorts": Color("#0b0f19"), "pattern": 4}
		"kit_campeon":
			return {"primary": Color("#f1f5f9"), "secondary": Color("#06b6d4"), "shorts": Color("#e2e8f0"), "pattern": 2}
		"kit_retro_oro":
			return {"primary": Color("#eab308"), "secondary": Color("#111827"), "shorts": Color("#111827"), "pattern": 1}
		"kit_galactico":
			return {"primary": Color("#0369a1"), "secondary": Color("#38bdf8"), "shorts": Color("#0c4a6e"), "pattern": 0}
	return {}


static func _extras_path(slot: int) -> String:
	return "user://career_extras_%d.json" % maxi(0, slot)


static func get_career_match_extras(slot: int) -> Dictionary:
	var def := {
		"scorers": {},      # player_name -> {"goals": int, "assists": int, "club": String, "rating_sum": float, "apps": int}
		"yellows": {},      # player_name -> int (accumulated yellows; 3 => 1-match ban)
		"suspensions": {},  # player_name -> int (remaining matches banned)
		"last_mvp": {},
	}
	var path := _extras_path(slot)
	if not FileAccess.file_exists(path):
		return def
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return def
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return def
	var d: Dictionary = parsed
	for k in def.keys():
		if not d.has(k):
			d[k] = def[k]
	return d


static func save_career_match_extras(slot: int, data: Dictionary) -> void:
	var f := FileAccess.open(_extras_path(slot), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))
		f.close()


static func record_career_match_extras(slot: int, club_short: String, player_rows: Array, mvp_info: Dictionary) -> void:
	var d := get_career_match_extras(slot)
	var scorers: Dictionary = d.get("scorers", {})
	var yellows: Dictionary = d.get("yellows", {})
	var susp: Dictionary = d.get("suspensions", {})

	# First decrement existing bans served during this match
	var to_clear: Array[String] = []
	for pname in susp.keys():
		var rem := int(susp[pname]) - 1
		if rem <= 0:
			to_clear.append(str(pname))
		else:
			susp[pname] = rem
	for pname in to_clear:
		susp.erase(pname)

	# Record match stats, goals, assists, ratings, and new suspensions
	for row in player_rows:
		var pname := str(row.get("name", ""))
		if pname.is_empty():
			continue
		var goals := int(row.get("goals", 0))
		var assists := int(row.get("assists", 0))
		var rating := float(row.get("rating", 6.5))
		var yc := int(row.get("yellow_cards", 0))
		var rc := bool(row.get("red_card", false))
		var entry: Dictionary = scorers.get(pname, {"goals": 0, "assists": 0, "club": club_short, "rating_sum": 0.0, "apps": 0})
		entry["goals"] = int(entry.get("goals", 0)) + goals
		entry["assists"] = int(entry.get("assists", 0)) + assists
		entry["club"] = club_short
		entry["rating_sum"] = float(entry.get("rating_sum", 0.0)) + rating
		entry["apps"] = int(entry.get("apps", 0)) + 1
		scorers[pname] = entry

		if rc:
			susp[pname] = maxi(int(susp.get(pname, 0)), 1)
		elif yc > 0:
			var acc := int(yellows.get(pname, 0)) + yc
			if acc >= 3:
				yellows[pname] = acc - 3
				susp[pname] = maxi(int(susp.get(pname, 0)), 1)
			else:
				yellows[pname] = acc

	d["scorers"] = scorers
	d["yellows"] = yellows
	d["suspensions"] = susp
	d["last_mvp"] = mvp_info
	save_career_match_extras(slot, d)


static func get_suspension_games(slot: int, player_name: String) -> int:
	var d := get_career_match_extras(slot)
	var susp: Dictionary = d.get("suspensions", {})
	return int(susp.get(player_name, 0))


const SETTINGS_JSON_PATH := "user://playmaker_settings.json"


static func save_user_settings(settings_dict: Dictionary) -> void:
	var f := FileAccess.open(SETTINGS_JSON_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(settings_dict))
		f.close()


static func load_user_settings_into_game() -> void:
	if not FileAccess.file_exists(SETTINGS_JSON_PATH):
		return
	var f := FileAccess.open(SETTINGS_JSON_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var d: Dictionary = parsed
	for k in d.keys():
		GameData.user_settings[k] = d[k]
	AudioManager.set_music_volume(float(GameData.user_settings.get("music_vol", 0.75)))
	AudioManager.set_sfx_volume(float(GameData.user_settings.get("sfx_vol", 0.85)))
	AudioManager.set_crowd_volume(float(GameData.user_settings.get("crowd_vol", 0.75)))


static func estimate_transfermarkt_value(p: Dictionary) -> float:
	var ovr := int(p.get("ovr", 72))
	var age := int(p.get("age", 25))
	var pot := maxi(ovr, int(p.get("pot", ovr)))
	var pos := str(p.get("pos", "MED")).to_upper()

	# Piecewise Transfermarkt curve (€ Millions) calibrated to real market values
	var base := 0.5
	if ovr >= 91:
		base = lerpf(155.0, 200.0, clampf(float(ovr - 91) / 3.0, 0.0, 1.0))
	elif ovr >= 88:
		base = lerpf(105.0, 150.0, float(ovr - 88) / 3.0)
	elif ovr >= 85:
		base = lerpf(62.0, 100.0, float(ovr - 85) / 3.0)
	elif ovr >= 82:
		base = lerpf(32.0, 58.0, float(ovr - 82) / 3.0)
	elif ovr >= 79:
		base = lerpf(15.0, 30.0, float(ovr - 79) / 3.0)
	elif ovr >= 75:
		base = lerpf(6.0, 14.0, float(ovr - 75) / 4.0)
	elif ovr >= 70:
		base = lerpf(1.6, 5.5, float(ovr - 70) / 5.0)
	else:
		base = clampf(0.2 + float(ovr - 55) * 0.09, 0.2, 1.5)

	# Age curve (Transfermarkt heavily values prime 22-27 & wonderkids)
	var age_mult := 1.0
	if age <= 20:
		age_mult = 1.18 + float(clampi(pot - ovr, 0, 15)) * 0.025
	elif age <= 23:
		age_mult = 1.12 + float(clampi(pot - ovr, 0, 12)) * 0.015
	elif age <= 27:
		age_mult = 1.00
	elif age <= 29:
		age_mult = 0.80
	elif age <= 31:
		age_mult = 0.56
	elif age <= 33:
		age_mult = 0.34
	elif age <= 35:
		age_mult = 0.20
	else:
		age_mult = 0.12

	# Position multiplier
	var pos_mult := 1.0
	if pos in ["DEL", "ST", "LW", "RW", "CF"]:
		pos_mult = 1.12
	elif pos in ["MED", "CAM", "CM", "LM", "RM", "CDM"]:
		pos_mult = 1.00
	elif pos in ["DEF", "CB", "LB", "RB"]:
		pos_mult = 0.88
	elif pos in ["POR", "GK"]:
		pos_mult = 0.72

	var val := maxf(0.2, base * age_mult * pos_mult)
	if val >= 20.0:
		return snappedf(val, 1.0)
	elif val >= 5.0:
		return snappedf(val, 0.5)
	return snappedf(val, 0.1)


static func format_market_value(val_m: float) -> String:
	if val_m < 1.0:
		return "€%dK" % int(round(val_m * 1000.0))
	if val_m >= 20.0:
		return "€%dM" % int(round(val_m))
	return "€%.1fM" % val_m


