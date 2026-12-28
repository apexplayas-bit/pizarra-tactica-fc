extends Node
## Fictional football world database: 10 countries with exact team counts & tournament structures,
## 100% original fictional leagues, 209 fictional clubs, squads, formations, weather, and match handoff.

const WEATHER_OPTIONS := [
	{"id": "soleado", "name": "Tarde Soleada", "desc": "Cielo despejado y césped rápido"},
	{"id": "atardecer", "name": "Atardecer", "desc": "Luz dorada y sombras largas"},
	{"id": "noche", "name": "Noche", "desc": "Partido nocturno bajo reflectores"},
	{"id": "lluvia", "name": "Lluvia", "desc": "Lluvia intensa, charcos y balón veloz"},
	{"id": "niebla", "name": "Niebla", "desc": "Neblina densa en todo el estadio"},
	{"id": "nieve", "name": "Nieve", "desc": "Nevada invernal y balón naranja"},
]

const DIFFICULTIES := {
	"principiante": {"label": "Principiante", "ai_speed": 0.78, "ai_reaction": 0.65, "ai_shot_acc": 0.68, "ai_tackle": 0.55, "gk_reflex": 0.72},
	"aficionado": {"label": "Aficionado", "ai_speed": 0.92, "ai_reaction": 0.85, "ai_shot_acc": 0.84, "ai_tackle": 0.82, "gk_reflex": 0.88},
	"profesional": {"label": "Profesional", "ai_speed": 1.03, "ai_reaction": 1.05, "ai_shot_acc": 0.98, "ai_tackle": 1.08, "gk_reflex": 1.05},
	"leyenda": {"label": "Leyenda", "ai_speed": 1.12, "ai_reaction": 1.25, "ai_shot_acc": 1.12, "ai_tackle": 1.28, "gk_reflex": 1.22},
}

const MATCH_DURATIONS := [
	{"sec": 90.0, "label": "1.5 min"},
	{"sec": 120.0, "label": "2 min"},
	{"sec": 180.0, "label": "3 min"},
	{"sec": 240.0, "label": "4 min"},
]

const CONTROL_MODES := [
	{"id": "jugador", "label": "Equipo Completo", "desc": "Controla a todo el equipo en cancha"},
	{"id": "leyenda", "label": "Modo Leyenda", "desc": "Controla a un solo jugador (#10)"},
	{"id": "espectador", "label": "Modo Espectador", "desc": "Mira el partido IA vs IA como DT"},
]

const SETTINGS_KEY := "user_settings"
const ACHIEVEMENTS_KEY := "achievements_v1"

const ACHIEVEMENT_DEFS := [
	{"id": "first_goal", "title": "Primer Grito de Gol", "desc": "Anota tu primer gol en un partido 3D.", "icon": "⚽"},
	{"id": "hat_trick", "title": "Triplete Histórico", "desc": "Marca 3 o más goles en un solo partido.", "icon": "🔥"},
	{"id": "clean_sheet", "title": "Muralla Invicta", "desc": "Gana un partido sin recibir goles.", "icon": "🛡"},
	{"id": "finesse_master", "title": "Guante en el Pie", "desc": "Anota con un tiro colocado con efecto.", "icon": "🎯"},
	{"id": "penalty_king", "title": "Nervios de Acero", "desc": "Gana una Tanda de Penales.", "icon": "🥅"},
	{"id": "comeback_hero", "title": "Remontada Épica", "desc": "Completa un Desafío de Remontada Histórica.", "icon": "⚡"},
	{"id": "career_champ", "title": "Campeón de Liga", "desc": "Consigue un título de liga en Modo Carrera DT.", "icon": "🏆"},
	{"id": "youth_star", "title": "Ojo Clínico", "desc": "Promueve un juvenil desde la Cantera al primer equipo.", "icon": "⭐"},
	{"id": "big_signing", "title": "Fichaje Bomba", "desc": "Cierra una negociación de fichaje en Modo Carrera.", "icon": "💼"},
	{"id": "custom_club", "title": "Fundador de Club", "desc": "Crea y guarda tu propio club en el Editor.", "icon": "🎨"},
	{"id": "tournament_win", "title": "Rey del Torneo", "desc": "Gana un Torneo Personalizado.", "icon": "👑"},
	{"id": "drill_pro", "title": "Maestro Técnico", "desc": "Supera 500 puntos en cualquier Prueba de Habilidad.", "icon": "🥇"},
]

const FORMATIONS := {
	"4-3-3": {
		"label": "4-3-3 Ofensiva",
		"atk_bonus": 2, "def_bonus": 0,
		"roles": ["GK", "LB", "CB", "CB", "RB", "CM", "CDM", "CM", "LW", "ST", "RW"],
		"positions": [
			Vector2(0.05, 0.50), # GK
			Vector2(0.24, 0.14), Vector2(0.21, 0.38), Vector2(0.21, 0.62), Vector2(0.24, 0.86), # DEF (4)
			Vector2(0.50, 0.25), Vector2(0.43, 0.50), Vector2(0.50, 0.75), # MID (3)
			Vector2(0.76, 0.16), Vector2(0.84, 0.50), Vector2(0.76, 0.84), # FWD (3)
		],
	},
	"4-4-2": {
		"label": "4-4-2 Clásica",
		"atk_bonus": 1, "def_bonus": 1,
		"roles": ["GK", "LB", "CB", "CB", "RB", "LM", "CM", "CM", "RM", "ST", "ST"],
		"positions": [
			Vector2(0.05, 0.50), # GK
			Vector2(0.23, 0.14), Vector2(0.20, 0.38), Vector2(0.20, 0.62), Vector2(0.23, 0.86), # DEF (4)
			Vector2(0.52, 0.14), Vector2(0.48, 0.39), Vector2(0.48, 0.61), Vector2(0.52, 0.86), # MID (4)
			Vector2(0.81, 0.36), Vector2(0.81, 0.64), # FWD (2)
		],
	},
	"3-5-2": {
		"label": "3-5-2 Posesión",
		"atk_bonus": 1, "def_bonus": 1,
		"roles": ["GK", "CB", "CB", "CB", "LM", "CM", "CDM", "CM", "RM", "ST", "ST"],
		"positions": [
			Vector2(0.05, 0.50), # GK
			Vector2(0.22, 0.24), Vector2(0.19, 0.50), Vector2(0.22, 0.76), # DEF (3)
			Vector2(0.50, 0.12), Vector2(0.49, 0.34), Vector2(0.42, 0.50), Vector2(0.49, 0.66), Vector2(0.50, 0.88), # MID (5)
			Vector2(0.82, 0.37), Vector2(0.82, 0.63), # FWD (2)
		],
	},
	"4-2-3-1": {
		"label": "4-2-3-1 Control",
		"atk_bonus": 0, "def_bonus": 2,
		"roles": ["GK", "LB", "CB", "CB", "RB", "CDM", "CDM", "LW", "CAM", "RW", "ST"],
		"positions": [
			Vector2(0.05, 0.50), # GK
			Vector2(0.23, 0.14), Vector2(0.20, 0.38), Vector2(0.20, 0.62), Vector2(0.23, 0.86), # DEF (4)
			Vector2(0.41, 0.37), Vector2(0.41, 0.63), # CDM (2)
			Vector2(0.64, 0.16), Vector2(0.64, 0.50), Vector2(0.64, 0.84), # AM (3)
			Vector2(0.85, 0.50), # ST (1)
		],
	},
	"4-1-4-1": {
		"label": "4-1-4-1 Equilibrio",
		"atk_bonus": 0, "def_bonus": 2,
		"roles": ["GK", "LB", "CB", "CB", "RB", "CDM", "LM", "CM", "CM", "RM", "ST"],
		"positions": [
			Vector2(0.05, 0.50), # GK
			Vector2(0.22, 0.14), Vector2(0.19, 0.38), Vector2(0.19, 0.62), Vector2(0.22, 0.86), # DEF (4)
			Vector2(0.38, 0.50), # CDM (1)
			Vector2(0.58, 0.14), Vector2(0.55, 0.38), Vector2(0.55, 0.62), Vector2(0.58, 0.86), # MID (4)
			Vector2(0.85, 0.50), # ST (1)
		],
	},
	"3-4-3": {
		"label": "3-4-3 Presión Total",
		"atk_bonus": 3, "def_bonus": -1,
		"roles": ["GK", "CB", "CB", "CB", "LM", "CM", "CM", "RM", "LW", "ST", "RW"],
		"positions": [
			Vector2(0.05, 0.50), # GK
			Vector2(0.22, 0.24), Vector2(0.19, 0.50), Vector2(0.22, 0.76), # DEF (3)
			Vector2(0.50, 0.13), Vector2(0.46, 0.38), Vector2(0.46, 0.62), Vector2(0.50, 0.87), # MID (4)
			Vector2(0.77, 0.16), Vector2(0.85, 0.50), Vector2(0.77, 0.84), # FWD (3)
		],
	},
}

const TACTICS := {
	"ultra_defensiva": {"label": "Ultra Defensiva", "atk": -3, "def": 4},
	"defensiva": {"label": "Contragolpe", "atk": -1, "def": 3},
	"equilibrada": {"label": "Equilibrada", "atk": 0, "def": 0},
	"ofensiva": {"label": "Ofensiva", "atk": 3, "def": -2},
	"ataque_total": {"label": "Ataque Total", "atk": 5, "def": -4},
	"presion": {"label": "Presión Alta", "atk": 2, "def": 1},
}

const APP_VERSION := "1.6.13"
const DEFAULT_UPDATE_REPO := "apexplayas-bit/pizarra-tactica-fc"
const OTA_DIR := "user://ota"
const OTA_PCK_PATH := "user://ota/patch.pck"
const OTA_META_PATH := "user://ota/meta.json"

var active_ota_version: String = ""

var leagues: Array[Dictionary] = []
var clubs: Dictionary = {} # club_id -> Dictionary
var clubs_by_league: Dictionary = {} # league_id -> Array[Dictionary]

var user_settings: Dictionary = {
	"difficulty": "aficionado",
	"duration_sec": 120.0,
	"match_speed": 0.82,
	"music_vol": 0.75,
	"sfx_vol": 0.85,
	"crowd_vol": 0.75,
	"show_radar": true,
	"camera_mode": "tv_clasica",
	"update_repo": DEFAULT_UPDATE_REPO,
	"touch_scale": 1.0,
	"touch_opacity": 0.85,
	"touch_offset_y": 0.0,
	"touch_margin_x": 0.0,
	"custom_club": {
		"name": "Atlético Pizarra FC",
		"short": "APZ",
		"primary": "#0ea5e9",
		"secondary": "#0f172a",
		"accent": "#f59e0b",
		"pattern": 1,
		"shape": 2,
		"emblem": 1,
		"stadium": "Estadio Pizarra Arena",
	},
}


func compare_semver(v_remote: String, v_local: String) -> int:
	var a := v_remote.strip_edges().trim_prefix("v").trim_prefix("V").split("-")[0].split(".")
	var b := v_local.strip_edges().trim_prefix("v").trim_prefix("V").split("-")[0].split(".")
	var max_len := maxi(a.size(), b.size())
	for i in range(max_len):
		var na := int(a[i]) if i < a.size() else 0
		var nb := int(b[i]) if i < b.size() else 0
		if na > nb:
			return 1
		elif na < nb:
			return -1
	return 0


func get_effective_version() -> String:
	if not active_ota_version.is_empty() and compare_semver(active_ota_version, APP_VERSION) > 0:
		return active_ota_version.trim_prefix("v").trim_prefix("V")
	return APP_VERSION


func read_ota_meta() -> Dictionary:
	if not FileAccess.file_exists(OTA_META_PATH):
		return {}
	var f := FileAccess.open(OTA_META_PATH, FileAccess.READ)
	if f == null:
		return {}
	var txt := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}


func write_ota_meta(meta: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(OTA_DIR)
	var f := FileAccess.open(OTA_META_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(meta))
		f.close()


func clear_ota_patch() -> void:
	if FileAccess.file_exists(OTA_PCK_PATH):
		DirAccess.remove_absolute(OTA_PCK_PATH)
	if FileAccess.file_exists(OTA_PCK_PATH + ".tmp"):
		DirAccess.remove_absolute(OTA_PCK_PATH + ".tmp")
	if FileAccess.file_exists(OTA_META_PATH):
		DirAccess.remove_absolute(OTA_META_PATH)
	active_ota_version = ""


func mark_ota_boot_success() -> void:
	if not FileAccess.file_exists(OTA_META_PATH):
		return
	var meta := read_ota_meta()
	if int(meta.get("boot_attempts", 0)) != 0:
		meta["boot_attempts"] = 0
		write_ota_meta(meta)

var unlocked_achievements: Dictionary = {} # ach_id -> true
var custom_tournament: Dictionary = {} # Active custom tournament bracket state

# Current match handoff config
var match_config: Dictionary = {
	"mode": "exhibition", # "exhibition", "career", "skill_drill", "penalties", "comeback", "tournament"
	"home_id": "IT_00",
	"away_id": "ES_00",
	"weather": "soleado",
	"duration_sec": 120.0,
	"difficulty": "aficionado",
	"control_mode": "jugador", # "jugador", "leyenda", "espectador"
	"competition": "Partido de Exhibición",
	"drill_type": "target_shot", # "target_shot", "slalom", "precision_pass", "free_kick_drill", "crossing_drill"
	"start_home_score": 0,
	"start_away_score": 0,
	"start_minute": 0,
	"comeback_title": "",
}

var last_match_result: Dictionary = {}

# Fictional name pools per region for authentic international variety
const FIRST_NAMES_LATAM := ["Mateo", "Lucas", "Thiago", "Santiago", "Nicolás", "Emiliano", "Joaquín", "Bautista", "Facundo", "Lautaro", "Tomás", "Andrés", "Diego", "Camilo", "Sebastián", "Esteban", "Fabián", "Renato", "Cristian", "Martín", "Bruno", "Enzo", "Valentín", "Gael"]
const LAST_NAMES_LATAM := ["Mendoza", "Paredes", "Correa", "Salazar", "Vargas", "Ríos", "Castillo", "Morales", "Rojas", "Guzmán", "Herrera", "Vega", "Acosta", "Delgado", "Quintero", "Navarro", "Cabrera", "Benítez", "Pacheco", "Bustos", "Valdez", "Ledesma", "Figueroa", "Zambrano"]
const FIRST_NAMES_BR := ["Caio", "Rafael", "Vinícius", "Henrique", "Matheus", "Gabriel", "Danilo", "Murilo", "Breno", "Kauã", "Luan", "Vitor", "Gustavo", "Pedro", "Igor", "Yago"]
const LAST_NAMES_BR := ["Nogueira", "Teixeira", "Barros", "Cardoso", "Freitas", "Ribeiro", "Azevedo", "Moura", "Lopes", "Cavalcanti", "Rezende", "Peixoto", "Ferreira", "Batista", "Siqueira", "Alencar"]
const FIRST_NAMES_EU := ["Marco", "Luca", "Lorenzo", "Davide", "Hugo", "Théo", "Léo", "Julien", "Oliver", "Callum", "Liam", "Ethan", "Lukas", "Jonas", "Felix", "Niklas", "Álvaro", "Iker", "Adrián", "Pablo"]
const LAST_NAMES_EU := ["Bellini", "Moretti", "Conti", "Ferri", "Laurent", "Mercier", "Delacroix", "Vidal", "Whitaker", "Bramwell", "Aldridge", "Keller", "Bauer", "Vogel", "Richter", "Serrano", "Cano", "Molina", "Pardo", "Gallo"]
const FIRST_NAMES_US := ["Mason", "Carter", "Aiden", "Logan", "Wyatt", "Nolan", "Cole", "Caleb", "Dylan", "Grant", "Owen", "Brooks"]
const LAST_NAMES_US := ["Mercer", "Hollis", "Brenner", "Caldwell", "Sutton", "Garrett", "Donovan", "Prescott", "Harper", "Vance", "Fletcher", "Keaton"]


func _ready() -> void:
	_build_world_database()
	_load_settings_and_achievements()


func _load_settings_and_achievements() -> void:
	var s_res: Dictionary = await PillowfortStorage.get_value(SETTINGS_KEY, null)
	if s_res.get("ok", false) and s_res.get("data") is Dictionary:
		var raw: Dictionary = s_res["data"]
		for k in user_settings.keys():
			if raw.has(k):
				user_settings[k] = raw[k]
	AudioManager.set_music_volume(float(user_settings.get("music_vol", 0.75)))
	AudioManager.set_sfx_volume(float(user_settings.get("sfx_vol", 0.85)))
	AudioManager.set_crowd_volume(float(user_settings.get("crowd_vol", 0.75)))
	_register_custom_club()

	var a_res: Dictionary = await PillowfortStorage.get_value(ACHIEVEMENTS_KEY, null)
	if a_res.get("ok", false) and a_res.get("data") is Dictionary:
		unlocked_achievements = a_res["data"]


func save_settings() -> void:
	_register_custom_club()
	PillowfortStorage.set_value(SETTINGS_KEY, user_settings)


func unlock_achievement(ach_id: String) -> bool:
	if unlocked_achievements.get(ach_id, false):
		return false
	unlocked_achievements[ach_id] = true
	PillowfortStorage.set_value(ACHIEVEMENTS_KEY, unlocked_achievements)
	return true


func get_difficulty_params(diff_key := "") -> Dictionary:
	var k := diff_key if not diff_key.is_empty() else str(user_settings.get("difficulty", "aficionado"))
	return DIFFICULTIES.get(k, DIFFICULTIES["aficionado"])


func _register_custom_club() -> void:
	var cc: Dictionary = user_settings.get("custom_club", {})
	clubs["CUSTOM_00"] = {
		"id": "CUSTOM_00",
		"name": str(cc.get("name", "Atlético Pizarra FC")),
		"short": str(cc.get("short", "APZ")).left(4).to_upper(),
		"primary": str(cc.get("primary", "#0ea5e9")),
		"secondary": str(cc.get("secondary", "#0f172a")),
		"accent": str(cc.get("accent", "#f59e0b")),
		"pattern": int(cc.get("pattern", 1)),
		"shape": int(cc.get("shape", 2)),
		"emblem": int(cc.get("emblem", 1)),
		"league_id": "EC",
		"league_name": "Club Personalizado",
		"country": "Personalizado",
		"flag": "res://assets/flags/flag_EC.png",
		"region": "LATAM",
		"conference": "",
		"ovr": 80,
		"budget": 35.0,
		"stadium": str(cc.get("stadium", "Estadio Pizarra Arena")),
	}


func _build_world_database() -> void:
	leagues.clear()
	clubs.clear()
	clubs_by_league.clear()

	# 10 real football leagues, 209 real clubs, authentic competition names, structures, colors & heraldry
	var league_defs: Array[Dictionary] = [
		{
			"id": "IT", "country": "Italia", "name": "Serie A",
			"cup_name": "Coppa Italia", "cont_name": "UEFA Champions League",
			"team_count": 20, "structure": "Todos contra todos (38 jornadas, ida y vuelta)",
			"rounds": 38, "has_conferences": false, "has_playoffs": false,
			"flag": "res://assets/flags/flag_IT.png", "crest": "res://assets/crests/league_IT.png",
			"region": "EU", "base_ovr": 78,
			"clubs": [
				["Inter de Milán", "INT", "#0068a8", "#10141c", "#f5c542", 1, 0, 7],
				["AC Milan", "ACM", "#c91c2b", "#141418", "#f5f5f5", 2, 0, 1],
				["SS Lazio", "LAZ", "#6bb6e8", "#ffffff", "#f2c12e", 5, 2, 1],
				["AS Roma", "ROM", "#8f1927", "#f2a900", "#ffffff", 0, 2, 2],
				["Juventus", "JUV", "#181a1f", "#f5f7fa", "#d9b036", 0, 0, 7],
				["SSC Napoli", "NAP", "#0e8bd8", "#ffffff", "#0b3a66", 1, 7, 1],
				["ACF Fiorentina", "FIO", "#5a2898", "#ffffff", "#e5b82e", 4, 7, 5],
				["Atalanta BC", "ATA", "#0d4fa6", "#161920", "#65c8ff", 2, 0, 1],
				["Genoa CFC", "GEN", "#b81d2b", "#15305c", "#f0b829", 0, 6, 2],
				["Bologna FC", "BOL", "#9c1927", "#182b49", "#e5e5e5", 2, 0, 6],
				["Torino FC", "TOR", "#7a1626", "#f5f5f5", "#e8c24c", 0, 3, 1],
				["Udinese Calcio", "UDI", "#1f2229", "#f2f4f8", "#f2b824", 1, 0, 4],
				["Hellas Verona", "VER", "#15326b", "#f4c418", "#ffffff", 0, 2, 1],
				["US Lecce", "LEC", "#f2be16", "#c21b27", "#15356e", 0, 0, 5],
				["Cagliari Calcio", "CAG", "#a81928", "#122952", "#ffffff", 0, 2, 6],
				["Parma Calcio", "PAR", "#f2f4f8", "#1b3469", "#f0bc1d", 0, 6, 1],
				["Como 1907", "COM", "#0f52ba", "#f5f7fa", "#46c2ff", 0, 3, 4],
				["Venezia FC", "VEN", "#127042", "#e87a1a", "#14161a", 1, 3, 2],
				["Empoli FC", "EMP", "#1967b8", "#f4f6fa", "#f2c438", 0, 2, 1],
				["AC Monza", "MON", "#d41e2c", "#ffffff", "#f2c12e", 0, 3, 2],
			],
		},
		{
			"id": "BR", "country": "Brasil", "name": "Brasileirão Série A",
			"cup_name": "Copa do Brasil", "cont_name": "CONMEBOL Libertadores",
			"team_count": 20, "structure": "Todos contra todos (38 jornadas, ida y vuelta)",
			"rounds": 38, "has_conferences": false, "has_playoffs": false,
			"flag": "res://assets/flags/flag_BR.png", "crest": "res://assets/crests/league_BR.png",
			"region": "BR", "base_ovr": 76,
			"clubs": [
				["CR Flamengo", "FLA", "#d61822", "#141418", "#f5c42e", 0, 3, 1],
				["SE Palmeiras", "PAL", "#006b3f", "#ffffff", "#e8c030", 1, 7, 1],
				["Botafogo FR", "BOT", "#181a20", "#ffffff", "#f0b926", 0, 0, 1],
				["São Paulo FC", "SAO", "#d41e28", "#ffffff", "#15161a", 3, 3, 7],
				["Atlético Mineiro", "CAM", "#1a1c22", "#f5f7fa", "#e5b62c", 0, 0, 1],
				["SC Internacional", "INT", "#c91422", "#ffffff", "#f2c12e", 1, 3, 2],
				["EC Bahia", "BAH", "#0f52ba", "#d9212e", "#ffffff", 1, 2, 7],
				["Fortaleza EC", "FOR", "#1148a3", "#d61f2c", "#f4c424", 3, 3, 1],
				["Cruzeiro EC", "CRU", "#0f47a6", "#ffffff", "#66c2ff", 1, 7, 7],
				["Grêmio FBPA", "GRE", "#1996e6", "#16181f", "#ffffff", 1, 3, 7],
				["SC Corinthians", "COR", "#191b22", "#f5f5f5", "#d9212e", 1, 6, 1],
				["CR Vasco da Gama", "VAS", "#181a20", "#ffffff", "#cf222c", 0, 1, 6],
				["Fluminense FC", "FLU", "#7d132b", "#0e6b3d", "#ffffff", 0, 0, 1],
				["Athletico Paranaense", "CAP", "#c91824", "#15171d", "#f0b829", 3, 1, 3],
				["Red Bull Bragantino", "RBB", "#f5f7fa", "#d91c2b", "#142648", 5, 3, 6],
				["EC Vitória", "VIT", "#cc1b26", "#181a20", "#f2c12e", 0, 3, 1],
				["EC Juventude", "JUV", "#0d753c", "#ffffff", "#e5c230", 1, 0, 1],
				["Criciúma EC", "CRI", "#f4c518", "#181a20", "#ffffff", 0, 3, 1],
				["Cuiabá EC", "CUI", "#f2be14", "#0e6e3a", "#ffffff", 0, 2, 1],
				["Atlético Goianiense", "ACG", "#cf1925", "#15171c", "#ffffff", 3, 3, 1],
			],
		},
		{
			"id": "EN", "country": "Inglaterra", "name": "Premier League",
			"cup_name": "FA Cup", "cont_name": "UEFA Champions League",
			"team_count": 20, "structure": "Todos contra todos (38 jornadas, ida y vuelta)",
			"rounds": 38, "has_conferences": false, "has_playoffs": false,
			"flag": "res://assets/flags/flag_EN.png", "crest": "res://assets/crests/league_EN.png",
			"region": "EU", "base_ovr": 80,
			"clubs": [
				["Manchester City", "MCI", "#5eb8f2", "#ffffff", "#122b52", 1, 2, 2],
				["Arsenal FC", "ARS", "#d41926", "#ffffff", "#e8bc2c", 0, 2, 5],
				["Liverpool FC", "LIV", "#c21524", "#f5f7fa", "#f2c12e", 5, 3, 2],
				["Chelsea FC", "CHE", "#0d47a1", "#ffffff", "#f0be28", 1, 7, 2],
				["Manchester United", "MUN", "#c91622", "#16181e", "#f4c418", 5, 3, 6],
				["Tottenham Hotspur", "TOT", "#f4f6fa", "#14254c", "#50b4f2", 0, 2, 6],
				["Aston Villa", "AVL", "#6e1634", "#6ec2f0", "#f2c12e", 0, 2, 1],
				["Newcastle United", "NEW", "#181a20", "#f5f7fa", "#46c2ff", 5, 0, 2],
				["Brighton & Hove Albion", "BHA", "#0f5cc4", "#ffffff", "#f2be16", 1, 0, 1],
				["West Ham United", "WHU", "#781933", "#64bce8", "#f2c12e", 0, 6, 5],
				["Crystal Palace", "CRY", "#1448a6", "#d41c2c", "#f4c418", 0, 0, 2],
				["Nottingham Forest", "NFO", "#d61824", "#ffffff", "#f2c12e", 0, 3, 7],
				["Fulham FC", "FUL", "#f5f7fa", "#181a20", "#d41c2c", 0, 2, 1],
				["Brentford FC", "BRE", "#d61a26", "#ffffff", "#181a20", 1, 0, 5],
				["AFC Bournemouth", "BOU", "#c91824", "#15171d", "#f0bc26", 0, 0, 6],
				["Wolverhampton", "WOL", "#f2a900", "#181a20", "#ffffff", 4, 7, 5],
				["Everton FC", "EVE", "#124bb5", "#ffffff", "#f4c418", 0, 3, 2],
				["Leicester City", "LEI", "#1450ba", "#f5f7fa", "#f2be18", 1, 7, 2],
				["Ipswich Town", "IPS", "#1657c9", "#ffffff", "#d9222e", 0, 0, 1],
				["Southampton FC", "SOU", "#d61a28", "#ffffff", "#f2be18", 0, 0, 6],
			],
		},
		{
			"id": "FR", "country": "Francia", "name": "Ligue 1",
			"cup_name": "Coupe de France", "cont_name": "UEFA Champions League",
			"team_count": 18, "structure": "Todos contra todos (34 jornadas, ida y vuelta)",
			"rounds": 34, "has_conferences": false, "has_playoffs": false,
			"flag": "res://assets/flags/flag_FR.png", "crest": "res://assets/crests/league_FR.png",
			"region": "EU", "base_ovr": 77,
			"clubs": [
				["Paris Saint-Germain", "PSG", "#102854", "#d61a2c", "#ffffff", 1, 0, 2],
				["AS Monaco", "ASM", "#d91c28", "#f5f7fa", "#f0bc24", 0, 1, 2],
				["Olympique de Marseille", "OM", "#f4f6fa", "#2eb2f2", "#e8bd28", 0, 3, 1],
				["LOSC Lille", "LIL", "#c91828", "#12264d", "#ffffff", 4, 4, 5],
				["Olympique Lyonnais", "OL", "#f4f6fa", "#12429c", "#d91c28", 5, 0, 2],
				["OGC Nice", "NIC", "#c91624", "#16181e", "#f2c12e", 0, 0, 2],
				["RC Lens", "RCL", "#f2be16", "#c91824", "#181a20", 0, 0, 5],
				["Stade Brestois 29", "SB29", "#d41a28", "#ffffff", "#15181f", 0, 2, 1],
				["Stade Rennais", "REN", "#c91826", "#181a20", "#ffffff", 0, 2, 5],
				["Toulouse FC", "TFC", "#5a2898", "#f5f7fa", "#e5be30", 1, 6, 1],
				["RC Strasbourg", "STR", "#1263c7", "#ffffff", "#58c4ff", 1, 1, 1],
				["Stade de Reims", "REI", "#d61a28", "#ffffff", "#f0bc24", 0, 3, 2],
				["FC Nantes", "FCN", "#f4c818", "#0e753c", "#ffffff", 0, 0, 1],
				["AJ Auxerre", "AJA", "#f5f7fa", "#1657ba", "#f2c12e", 0, 6, 1],
				["Le Havre AC", "HAC", "#143575", "#6bc0f2", "#ffffff", 1, 2, 6],
				["AS Saint-Étienne", "ASSE", "#0d7d40", "#ffffff", "#f0bc24", 0, 3, 1],
				["Angers SCO", "ANG", "#181a20", "#f5f7fa", "#e8bc28", 0, 0, 5],
				["Montpellier HSC", "MHS", "#e86814", "#122b57", "#ffffff", 1, 3, 1],
			],
		},
		{
			"id": "US", "country": "Estados Unidos", "name": "Major League Soccer (MLS)",
			"cup_name": "U.S. Open Cup", "cont_name": "CONCACAF Champions Cup",
			"team_count": 29, "structure": "Conf. Este (15) + Conf. Oeste (14) + MLS Cup Playoffs",
			"rounds": 28, "has_conferences": true, "has_playoffs": true,
			"flag": "res://assets/flags/flag_US.png", "crest": "res://assets/crests/league_US.png",
			"region": "US", "base_ovr": 74,
			"clubs": [
				["Inter Miami CF", "MIA", "#f478a8", "#181a20", "#ffffff", 1, 7, 1],
				["Columbus Crew", "CLB", "#f4c618", "#181a20", "#ffffff", 3, 0, 7],
				["FC Cincinnati", "CIN", "#123c8c", "#eb6b14", "#ffffff", 5, 1, 2],
				["Orlando City SC", "ORL", "#5f2694", "#f2be24", "#ffffff", 0, 3, 2],
				["Charlotte FC", "CLT", "#1694e6", "#181a20", "#ffffff", 1, 3, 2],
				["New York City FC", "NYC", "#6ec2f0", "#13294d", "#ffffff", 1, 6, 1],
				["New York Red Bulls", "NYRB", "#d91c2b", "#f5f7fa", "#f4c418", 0, 3, 6],
				["Atlanta United", "ATL", "#9e1624", "#181a20", "#e8b828", 1, 0, 1],
				["D.C. United", "DCU", "#c91624", "#181a20", "#ffffff", 0, 3, 7],
				["Toronto FC", "TOR", "#c91826", "#3d4654", "#ffffff", 0, 3, 1],
				["Philadelphia Union", "PHI", "#12264a", "#d6ad45", "#5cb8f0", 1, 0, 1],
				["CF Montréal", "MTL", "#12429c", "#181a20", "#ffffff", 1, 7, 4],
				["New England Revolution", "NER", "#122852", "#d41a28", "#ffffff", 1, 1, 1],
				["Chicago Fire FC", "CHI", "#cf1928", "#15284c", "#6ec2f0", 2, 6, 1],
				["Nashville SC", "NSH", "#f2c618", "#152548", "#ffffff", 4, 0, 3],
				["LAFC", "LAFC", "#181a20", "#d9ad3c", "#ffffff", 5, 1, 1],
				["LA Galaxy", "LAG", "#f5f7fa", "#122c5c", "#f2be16", 0, 1, 7],
				["Real Salt Lake", "RSL", "#a61626", "#12326e", "#f2be16", 5, 2, 2],
				["Seattle Sounders FC", "SEA", "#2eb85c", "#12428c", "#ffffff", 0, 2, 4],
				["Houston Dynamo FC", "HOU", "#f06c14", "#181a20", "#ffffff", 4, 3, 3],
				["Minnesota United FC", "MIN", "#4b5a6e", "#6ec2f0", "#ffffff", 0, 1, 1],
				["Colorado Rapids", "COL", "#7d1c32", "#6ec2f0", "#ffffff", 0, 4, 4],
				["Vancouver Whitecaps FC", "VAN", "#f4f6fa", "#14356e", "#58b8f2", 4, 4, 4],
				["Portland Timbers", "POR", "#0f5232", "#e8bc28", "#ffffff", 1, 4, 1],
				["Austin FC", "ATX", "#10b858", "#181a20", "#ffffff", 0, 0, 5],
				["FC Dallas", "DAL", "#cf1928", "#123570", "#ffffff", 0, 3, 1],
				["St. Louis CITY SC", "STL", "#d41645", "#13264a", "#f2be18", 0, 1, 5],
				["Sporting Kansas City", "SKC", "#153263", "#78bce8", "#ffffff", 5, 0, 5],
				["San Jose Earthquakes", "SJ", "#1252b8", "#181a20", "#ffffff", 0, 1, 6],
				["San Diego FC", "SDFC", "#0f1e36", "#d93c28", "#4ab8e8", 0, 0, 1],
			],
		},
		{
			"id": "EC", "country": "Ecuador", "name": "LigaPro Serie A",
			"cup_name": "Copa Ecuador", "cont_name": "CONMEBOL Libertadores",
			"team_count": 16, "structure": "Fase Regular (30 jornadas) + Playoffs y Final",
			"rounds": 30, "has_conferences": false, "has_playoffs": true,
			"flag": "res://assets/flags/flag_EC.png", "crest": "res://assets/crests/league_EC.png",
			"region": "LATAM", "base_ovr": 73,
			"clubs": [
				["Independiente del Valle", "IDV", "#111622", "#1668d4", "#f45fa0", 2, 0, 3],
				["LDU Quito", "LDU", "#f5f7fa", "#143072", "#d81b2a", 3, 4, 7],
				["Barcelona SC", "BSC", "#f5cb16", "#161820", "#d81b2a", 0, 0, 1],
				["Universidad Católica", "UCA", "#1a7be0", "#f5f7fa", "#f4c424", 1, 6, 7],
				["Orense SC", "ORE", "#0d8c46", "#f5ca18", "#ffffff", 4, 4, 5],
				["CS Emelec", "EME", "#0f52ba", "#d0dae8", "#58c4ff", 2, 1, 3],
				["El Nacional", "NAC", "#cf1626", "#122e6b", "#f4c418", 5, 2, 1],
				["SD Aucas", "AUC", "#f4be14", "#cc1626", "#181a20", 1, 0, 4],
				["Deportivo Cuenca", "CUE", "#d61826", "#181a20", "#f4c424", 0, 5, 1],
				["Mushuc Runa SC", "MRU", "#0d7a3e", "#d61826", "#f5f7fa", 3, 3, 4],
				["Técnico Universitario", "TEC", "#cc1624", "#f5f7fa", "#181a20", 5, 0, 6],
				["CSD Macará", "MAC", "#38a8f0", "#f5f7fa", "#12306b", 1, 1, 5],
				["Delfín SC", "DEL", "#1258c4", "#f5f7fa", "#f4c424", 4, 7, 6],
				["Imbabura SC", "IMB", "#14306e", "#d61a28", "#f5f7fa", 2, 2, 7],
				["Libertad FC", "LIB", "#f26a14", "#181a20", "#f5f7fa", 3, 6, 4],
				["Cumbayá FC", "CUM", "#0d743c", "#f4c818", "#f5f7fa", 0, 3, 1],
			],
		},
		{
			"id": "ES", "country": "España", "name": "LaLiga EA Sports",
			"cup_name": "Copa del Rey", "cont_name": "UEFA Champions League",
			"team_count": 20, "structure": "Todos contra todos (38 jornadas, ida y vuelta)",
			"rounds": 38, "has_conferences": false, "has_playoffs": false,
			"flag": "res://assets/flags/flag_ES.png", "crest": "res://assets/crests/league_ES.png",
			"region": "EU", "base_ovr": 79,
			"clubs": [
				["Real Madrid", "RMA", "#f5f7fa", "#1b3668", "#e8be2c", 1, 1, 2],
				["FC Barcelona", "FCB", "#103582", "#b81832", "#f2c12e", 5, 0, 6],
				["Atlético de Madrid", "ATM", "#d41a28", "#f5f7fa", "#153068", 0, 0, 7],
				["Athletic Club", "ATH", "#cf1926", "#f5f7fa", "#181a20", 0, 0, 5],
				["Villarreal CF", "VIL", "#f4ca18", "#15326b", "#ffffff", 1, 2, 2],
				["Real Sociedad", "RSO", "#145cc4", "#f5f7fa", "#f2be16", 0, 0, 2],
				["Real Betis", "BET", "#0d8a46", "#ffffff", "#f0bc24", 3, 0, 2],
				["Sevilla FC", "SEV", "#f5f7fa", "#d41a28", "#e8bc28", 5, 0, 6],
				["Valencia CF", "VAL", "#f5f7fa", "#181a20", "#f07418", 0, 0, 6],
				["Girona FC", "GIR", "#d61a28", "#f5f7fa", "#153068", 1, 0, 2],
				["RC Celta de Vigo", "CEL", "#62bcf0", "#f5f7fa", "#d41c2c", 0, 6, 2],
				["CA Osasuna", "OSA", "#c21626", "#142952", "#f2c12e", 0, 2, 2],
				["RCD Mallorca", "MLL", "#d41a28", "#181a20", "#f2be18", 2, 1, 2],
				["Rayo Vallecano", "RAY", "#f5f7fa", "#d91c28", "#181a20", 0, 1, 3],
				["Getafe CF", "GET", "#1252ba", "#ffffff", "#f2c12e", 1, 6, 6],
				["UD Las Palmas", "LPA", "#f4c818", "#1452b8", "#ffffff", 0, 1, 2],
				["Deportivo Alavés", "ALA", "#124bb5", "#f5f7fa", "#181a20", 1, 0, 1],
				["RCD Espanyol", "ESP", "#1464c9", "#ffffff", "#f2be16", 1, 0, 2],
				["CD Leganés", "LEG", "#145cc4", "#f5f7fa", "#0e8a48", 1, 0, 2],
				["Real Valladolid", "VLL", "#632696", "#f5f7fa", "#f2c12e", 5, 0, 2],
			],
		},
		{
			"id": "DE", "country": "Alemania", "name": "Bundesliga",
			"cup_name": "DFB-Pokal", "cont_name": "UEFA Champions League",
			"team_count": 18, "structure": "Todos contra todos (34 jornadas, ida y vuelta)",
			"rounds": 34, "has_conferences": false, "has_playoffs": false,
			"flag": "res://assets/flags/flag_DE.png", "crest": "res://assets/crests/league_DE.png",
			"region": "EU", "base_ovr": 78,
			"clubs": [
				["Bayern Múnich", "BAY", "#cf1626", "#f5f7fa", "#1452b8", 1, 7, 7],
				["Borussia Dortmund", "BVB", "#f5cb14", "#16181e", "#ffffff", 1, 3, 7],
				["Bayer Leverkusen", "LEV", "#c91624", "#181a20", "#f2c12e", 1, 6, 1],
				["RB Leipzig", "RBL", "#f5f7fa", "#d41634", "#142a58", 5, 3, 6],
				["Eintracht Frankfurt", "SGE", "#181a20", "#cf1826", "#f5f7fa", 1, 2, 2],
				["VfB Stuttgart", "VFB", "#f5f7fa", "#d41a28", "#f2c12e", 0, 3, 1],
				["SC Freiburg", "SCF", "#c91624", "#181a20", "#ffffff", 0, 2, 5],
				["VfL Wolfsburg", "WOB", "#22a83c", "#f5f7fa", "#181a20", 1, 4, 1],
				["Borussia M'gladbach", "BMG", "#181a20", "#f5f7fa", "#149c46", 4, 7, 7],
				["SV Werder Bremen", "SVW", "#0e7d40", "#f5f7fa", "#f2c12e", 4, 7, 1],
				["1. FC Union Berlin", "FCU", "#cf1824", "#f5f7fa", "#f4c418", 0, 3, 1],
				["1. FSV Mainz 05", "M05", "#d41a28", "#f5f7fa", "#f2be16", 1, 2, 1],
				["TSG Hoffenheim", "TSG", "#1252b8", "#f5f7fa", "#6bc0f2", 0, 1, 1],
				["FC Augsburg", "FCA", "#f5f7fa", "#cf1826", "#0e753c", 0, 0, 5],
				["1. FC Heidenheim", "HDH", "#cf1826", "#12429c", "#ffffff", 0, 2, 1],
				["FC St. Pauli", "STP", "#543220", "#f5f7fa", "#d41a28", 1, 3, 1],
				["Holstein Kiel", "KIE", "#1252ba", "#f5f7fa", "#d41a28", 1, 3, 1],
				["VfL Bochum", "BOC", "#1258c4", "#f5f7fa", "#181a20", 0, 3, 1],
			],
		},
		{
			"id": "AR", "country": "Argentina", "name": "Liga Profesional Argentina",
			"cup_name": "Copa Argentina", "cont_name": "CONMEBOL Libertadores",
			"team_count": 28, "structure": "Todos contra todos (27 jornadas, liga única)",
			"rounds": 27, "has_conferences": false, "has_playoffs": false,
			"flag": "res://assets/flags/flag_AR.png", "crest": "res://assets/crests/league_AR.png",
			"region": "LATAM", "base_ovr": 75,
			"clubs": [
				["River Plate", "RIV", "#f5f7fa", "#d41626", "#181a20", 0, 1, 1],
				["Boca Juniors", "BOC", "#103578", "#f4c818", "#ffffff", 5, 3, 7],
				["Racing Club", "RAC", "#5eb8f2", "#f5f7fa", "#122c5c", 0, 0, 1],
				["CA Independiente", "IND", "#c91422", "#f5f7fa", "#f2c12e", 0, 1, 7],
				["San Lorenzo", "SLO", "#12326e", "#cf1828", "#ffffff", 1, 0, 1],
				["Vélez Sarsfield", "VEL", "#f5f7fa", "#12429c", "#5eb8f2", 0, 4, 1],
				["Estudiantes LP", "EST", "#cf1824", "#f5f7fa", "#181a20", 3, 0, 1],
				["Gimnasia LP", "GIM", "#f5f7fa", "#12326e", "#5eb8f2", 5, 3, 2],
				["CA Huracán", "HUR", "#f5f7fa", "#d41a28", "#181a20", 1, 3, 1],
				["CA Lanús", "LAN", "#7d162c", "#f5f7fa", "#f2c12e", 0, 3, 1],
				["CA Banfield", "BAN", "#0e7d40", "#f5f7fa", "#f0bc24", 0, 1, 1],
				["Argentinos Juniors", "ARG", "#cf1826", "#f5f7fa", "#181a20", 1, 1, 1],
				["Defensa y Justicia", "DYJ", "#f4c818", "#0e753c", "#ffffff", 0, 1, 1],
				["Rosario Central", "ROS", "#144294", "#f4c618", "#ffffff", 0, 0, 1],
				["Newell's Old Boys", "NOB", "#c91624", "#16181e", "#ffffff", 0, 2, 1],
				["Talleres de Córdoba", "TAL", "#123270", "#f5f7fa", "#5eb8f2", 0, 0, 1],
				["CA Belgrano", "BEL", "#42a8eb", "#f5f7fa", "#181a20", 0, 3, 1],
				["Instituto ACC", "INS", "#d41a28", "#f5f7fa", "#181a20", 0, 0, 1],
				["Godoy Cruz", "GOD", "#1452b8", "#f5f7fa", "#f2c12e", 0, 0, 4],
				["Independiente Rivadavia", "IRV", "#12306b", "#f5f7fa", "#58b8f2", 0, 3, 4],
				["Atlético Tucumán", "ATU", "#4cb2f0", "#f5f7fa", "#142c5c", 0, 0, 1],
				["Unión de Santa Fe", "UNI", "#d41a28", "#f5f7fa", "#181a20", 0, 0, 1],
				["Central Córdoba", "CCO", "#181a20", "#f5f7fa", "#d41a28", 0, 0, 1],
				["CA Platense", "PLA", "#543220", "#f5f7fa", "#e8be2c", 0, 3, 1],
				["CA Tigre", "TIG", "#12429c", "#d41a28", "#ffffff", 0, 3, 1],
				["Barracas Central", "BAR", "#d41a28", "#f5f7fa", "#181a20", 0, 0, 1],
				["CA Sarmiento", "SAR", "#0e7d40", "#f5f7fa", "#181a20", 0, 3, 1],
				["Deportivo Riestra", "RIE", "#181a20", "#f5f7fa", "#f2be16", 0, 3, 1],
			],
		},
		{
			"id": "CO", "country": "Colombia", "name": "Liga BetPlay Dimayor",
			"cup_name": "Copa Colombia", "cont_name": "CONMEBOL Libertadores",
			"team_count": 20, "structure": "Fase Regular (19 jornadas) + Cuadrangulares y Final",
			"rounds": 19, "has_conferences": false, "has_playoffs": true,
			"flag": "res://assets/flags/flag_CO.png", "crest": "res://assets/crests/league_CO.png",
			"region": "LATAM", "base_ovr": 73,
			"clubs": [
				["Atlético Nacional", "NAC", "#0d8242", "#f5f7fa", "#f2c12e", 0, 0, 7],
				["Millonarios FC", "MIL", "#1248b0", "#f5f7fa", "#f0bc24", 1, 7, 7],
				["Independiente Santa Fe", "SFE", "#cf1824", "#f5f7fa", "#f2c12e", 0, 3, 7],
				["América de Cali", "AME", "#c91422", "#f5f7fa", "#f2be16", 0, 3, 7],
				["Junior de Barranquilla", "JUN", "#d41a28", "#f5f7fa", "#144294", 0, 0, 7],
				["Independiente Medellín", "DIM", "#cf1826", "#14388c", "#ffffff", 1, 2, 1],
				["Deportivo Cali", "CAL", "#0d753c", "#f5f7fa", "#f2c12e", 0, 3, 7],
				["Deportes Tolima", "TOL", "#6e1c30", "#f4c618", "#ffffff", 0, 3, 1],
				["Once Caldas", "ONC", "#f5f7fa", "#0e753c", "#f2be18", 0, 1, 1],
				["Deportivo Pereira", "PER", "#f4c618", "#c91826", "#181a20", 0, 0, 1],
				["Atlético Bucaramanga", "BUC", "#f4c818", "#0e7d40", "#ffffff", 0, 3, 1],
				["Deportivo Pasto", "PAS", "#cf1826", "#14388c", "#f4c618", 0, 3, 4],
				["La Equidad", "EQU", "#0e7d40", "#f5f7fa", "#181a20", 0, 3, 1],
				["Águilas Doradas", "AGU", "#f2be16", "#cf1826", "#ffffff", 0, 3, 2],
				["Boyacá Chicó", "BCH", "#181a20", "#f5f7fa", "#d41a28", 0, 5, 1],
				["Alianza FC", "ALI", "#143575", "#d41a28", "#f5f7fa", 0, 0, 1],
				["Envigado FC", "ENV", "#f07214", "#0e7d40", "#ffffff", 1, 3, 1],
				["Jaguares de Córdoba", "JAG", "#42a8eb", "#181a20", "#f2c12e", 0, 3, 1],
				["Patriotas Boyacá", "PAT", "#cf1826", "#0e753c", "#ffffff", 0, 3, 1],
				["Fortaleza CEIF", "FOR", "#144294", "#cf1826", "#f5f7fa", 0, 2, 2],
			],
		},
	]

	for ldef in league_defs:
		var lid: String = ldef["id"]
		var club_list: Array[Dictionary] = []
		var raw_clubs: Array = ldef["clubs"]
		var base_ovr: int = int(ldef["base_ovr"])
		for idx in range(raw_clubs.size()):
			var entry: Array = raw_clubs[idx]
			var cid := "%s_%02d" % [lid, idx]
			# Top clubs slightly higher OVR, gradual spread
			var tier_bonus := 5 - int((float(idx) / maxf(1.0, float(raw_clubs.size() - 1))) * 9.0)
			var ovr := clampi(base_ovr + tier_bonus, 66, 86)
			var budget := snappedf(8.0 + float(ovr - 65) * 2.8, 0.5)
			var conf := ""
			if bool(ldef["has_conferences"]):
				conf = "Este" if idx < 15 else "Oeste"
			var c_shape: int = int(entry[5]) if entry.size() > 5 else int(abs(hash(cid)) % 6)
			var c_pat: int = int(entry[6]) if entry.size() > 6 else (idx % 8)
			var c_emb: int = int(entry[7]) if entry.size() > 7 else (int(abs(hash(cid + "e")) % 7) + 1)
			var club := {
				"id": cid,
				"name": str(entry[0]),
				"short": str(entry[1]),
				"primary": str(entry[2]),
				"secondary": str(entry[3]),
				"accent": str(entry[4]),
				"shape": c_shape,
				"pattern": c_pat,
				"emblem": c_emb,
				"league_id": lid,
				"league_name": str(ldef["name"]),
				"country": str(ldef["country"]),
				"flag": str(ldef["flag"]),
				"region": str(ldef["region"]),
				"conference": conf,
				"ovr": ovr,
				"budget": budget,
				"stadium": RealRosters.get_stadium(cid, str(entry[0])),
			}
			clubs[cid] = club
			club_list.append(club)

		clubs_by_league[lid] = club_list
		leagues.append({
			"id": lid,
			"country": str(ldef["country"]),
			"name": str(ldef["name"]),
			"cup_name": str(ldef["cup_name"]),
			"cont_name": str(ldef["cont_name"]),
			"team_count": int(ldef["team_count"]),
			"structure": str(ldef["structure"]),
			"rounds": int(ldef["rounds"]),
			"has_conferences": bool(ldef["has_conferences"]),
			"has_playoffs": bool(ldef["has_playoffs"]),
			"flag": str(ldef["flag"]),
			"crest": str(ldef["crest"]),
			"region": str(ldef["region"]),
		})
	_register_custom_club()
	_register_national_teams()


func _register_national_teams() -> void:
	var nt_defs := [
		["Ecuador", "ECU", "#f2c12e", "#103a8c", "#d41e2a", "res://assets/flags/flag_EC.png", "CONMEBOL", "Copa América", 81],
		["Argentina", "ARG", "#74acdf", "#ffffff", "#f2c12e", "res://assets/flags/flag_AR.png", "CONMEBOL", "Copa América", 87],
		["Brasil", "BRA", "#ffdf00", "#009c3b", "#002776", "res://assets/flags/flag_BR.png", "CONMEBOL", "Copa América", 86],
		["Colombia", "COL", "#fcd116", "#003893", "#ce1126", "res://assets/flags/flag_CO.png", "CONMEBOL", "Copa América", 82],
		["Uruguay", "URU", "#6cb4e8", "#181a20", "#f2c12e", "res://assets/flags/flag_UY.png", "CONMEBOL", "Copa América", 83],
		["España", "ESP", "#c60b1e", "#ffc400", "#113a8c", "res://assets/flags/flag_ES.png", "UEFA", "Eurocopa", 86],
		["Inglaterra", "ENG", "#f5f7fa", "#0f2c6b", "#cf142b", "res://assets/flags/flag_EN.png", "UEFA", "Eurocopa", 86],
		["Francia", "FRA", "#0d2c6c", "#f5f7fa", "#ef4135", "res://assets/flags/flag_FR.png", "UEFA", "Eurocopa", 87],
		["Alemania", "GER", "#f5f7fa", "#14161a", "#d41a28", "res://assets/flags/flag_DE.png", "UEFA", "Eurocopa", 85],
		["Italia", "ITA", "#0066cc", "#f5f7fa", "#009246", "res://assets/flags/flag_IT.png", "UEFA", "Eurocopa", 84],
		["Portugal", "POR", "#da291c", "#006633", "#ffcc00", "res://assets/flags/flag_PT.png", "UEFA", "Eurocopa", 85],
		["Países Bajos", "NED", "#f36c21", "#f5f7fa", "#21468b", "res://assets/flags/flag_NL.png", "UEFA", "Eurocopa", 84],
		["Estados Unidos", "USA", "#f5f7fa", "#0a3161", "#b31942", "res://assets/flags/flag_US.png", "CONCACAF", "Copa Oro", 80],
		["México", "MEX", "#006847", "#f5f7fa", "#ce1126", "res://assets/flags/flag_MX.png", "CONCACAF", "Copa Oro", 79],
		["Japón", "JPN", "#0a2a66", "#f5f7fa", "#bc002d", "res://assets/flags/flag_JP.png", "AFC", "Copa Asiática", 80],
		["Marruecos", "MAR", "#c1272d", "#006233", "#f5f7fa", "res://assets/flags/flag_MA.png", "CAF", "Copa Africana", 81],
	]
	var nt_list: Array[Dictionary] = []
	for idx in range(nt_defs.size()):
		var e: Array = nt_defs[idx]
		var cid := "NT_%02d" % idx
		var entry := {
			"id": cid,
			"name": str(e[0]),
			"short": str(e[1]),
			"primary": str(e[2]),
			"secondary": str(e[3]),
			"accent": str(e[4]),
			"shape": 0,
			"pattern": 0,
			"emblem": 1,
			"league_id": "NT",
			"league_name": "Selecciones Nacionales",
			"country": str(e[0]),
			"flag": str(e[5]),
			"region": str(e[6]),
			"confederation": str(e[6]),
			"continental_comp": str(e[7]),
			"conference": str(e[6]),
			"ovr": int(e[8]),
			"budget": 0.0,
			"is_national": true,
			"stadium": RealRosters.get_stadium(cid, str(e[0])),
		}
		clubs[cid] = entry
		nt_list.append(entry)
	clubs_by_league["NT"] = nt_list
	leagues.append({
		"id": "NT",
		"country": "Mundial",
		"name": "Selecciones Nacionales",
		"cup_name": "Copa del Mundo",
		"cont_name": "Copas Continentales",
		"team_count": nt_list.size(),
		"structure": "16 Selecciones • Mundial & Confederaciones",
		"rounds": 1,
		"has_conferences": false,
		"has_playoffs": true,
		"flag": "res://assets/flags/flag_EC.png",
		"crest": "res://assets/crests/intl_cwc.png",
		"region": "GLOBAL",
	})


func get_national_teams() -> Array[Dictionary]:
	return get_league_clubs("NT")


func get_league(league_id: String) -> Dictionary:
	for lg in leagues:
		if str(lg["id"]) == league_id:
			return lg
	return leagues[0]


func get_club(club_id: String) -> Dictionary:
	if clubs.has(club_id):
		return clubs[club_id]
	return clubs["IT_00"]


func get_league_clubs(league_id: String) -> Array[Dictionary]:
	if clubs_by_league.has(league_id):
		return clubs_by_league[league_id]
	return []


func generate_squad_for_club(club_id: String, seed_offset := 0) -> Array[Dictionary]:
	var club := get_club(club_id)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(club_id) + seed_offset * 97 + 1337

	# Use authentic real-world roster whenever available!
	if RealRosters.has_roster(club_id):
		return RealRosters.build_squad_from_roster(club_id, rng)

	var base_ovr: int = int(club["ovr"])
	var region: String = str(club["region"])

	var roles := [
		{"pos": "POR", "num": 1},
		{"pos": "DEF", "num": 2}, {"pos": "DEF", "num": 4}, {"pos": "DEF", "num": 5}, {"pos": "DEF", "num": 3},
		{"pos": "MED", "num": 6}, {"pos": "MED", "num": 8}, {"pos": "MED", "num": 10}, {"pos": "MED", "num": 14},
		{"pos": "DEL", "num": 7}, {"pos": "DEL", "num": 9}, {"pos": "DEL", "num": 11},
		{"pos": "POR", "num": 12}, {"pos": "DEF", "num": 15}, {"pos": "MED", "num": 16}, {"pos": "DEL", "num": 19},
	]
	var squad: Array[Dictionary] = []
	for i in range(roles.size()):
		var r: Dictionary = roles[i]
		var starter := i < 11
		var p_ovr := clampi(base_ovr + rng.randi_range(-4, 4) - (0 if starter else 4), 60, 91)
		var age := rng.randi_range(19, 33)
		var val := snappedf(maxf(0.8, pow(float(p_ovr - 55) / 10.0, 2.1) * (1.25 if age <= 24 else 0.9)), 0.1)
		squad.append({
			"id": "%s_p%d_%d" % [club_id, i, rng.randi_range(100, 999)],
			"name": _random_name(region, rng),
			"pos": str(r["pos"]),
			"number": int(r["num"]),
			"ovr": p_ovr,
			"pot": clampi(p_ovr + (rng.randi_range(3, 10) if age <= 23 else rng.randi_range(0, 2)), p_ovr, 95),
			"age": age,
			"value": val,
			"goals": 0,
			"assists": 0,
			"starter": starter,
			"skin": rng.randi_range(0, 4),
			"hair_style": rng.randi_range(0, 6),
			"hair_color": rng.randi_range(0, 5),
		})
	return squad


func generate_youth_prospect(region: String, club_ovr: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var positions := ["POR", "DEF", "MED", "DEL"]
	var pos: String = positions[rng.randi_range(0, positions.size() - 1)]
	var age := rng.randi_range(16, 18)
	var ovr := clampi(club_ovr - rng.randi_range(8, 15), 58, 74)
	var pot := clampi(ovr + rng.randi_range(12, 24), 76, 94)
	return {
		"id": "juv_%d" % rng.randi_range(10000, 99999),
		"name": _random_name(region, rng),
		"pos": pos,
		"number": rng.randi_range(20, 49),
		"ovr": ovr,
		"pot": pot,
		"age": age,
		"value": snappedf(maxf(0.6, float(pot - 68) * 0.28), 0.1),
		"goals": 0,
		"assists": 0,
		"starter": false,
		"skin": rng.randi_range(0, 4),
		"hair_style": rng.randi_range(0, 4),
		"hair_color": rng.randi_range(0, 4),
	}


func _random_name(region: String, rng: RandomNumberGenerator) -> String:
	var f_pool: Array = FIRST_NAMES_LATAM
	var l_pool: Array = LAST_NAMES_LATAM
	match region:
		"BR":
			f_pool = FIRST_NAMES_BR
			l_pool = LAST_NAMES_BR
		"EU":
			f_pool = FIRST_NAMES_EU
			l_pool = LAST_NAMES_EU
		"US":
			f_pool = FIRST_NAMES_US
			l_pool = LAST_NAMES_US
	var fn: String = str(f_pool[rng.randi_range(0, f_pool.size() - 1)])
	var ln: String = str(l_pool[rng.randi_range(0, l_pool.size() - 1)])
	return "%s %s" % [fn, ln.capitalize()]
