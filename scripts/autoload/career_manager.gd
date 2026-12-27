extends Node
## Deep Career Mode DT state manager:
## 3 Save Slots, Transfer Negotiations & Loans, Regional Scouts, Weekly Training,
## Dressing Room Morale & Chemistry, Injuries & Suspensions, Board Objectives,
## Upgradable Stadium/Facilities, Sponsors, Transfer Rumors, Trophy Cabinet,
## Season Awards (Balón de Oro), and End-of-Season Club / National Team Offers.

const SAVE_KEY_RECORDS := "lifetime_records"
const SLOT_KEYS := ["career_slot_1", "career_slot_2", "career_slot_3"]

const REGIONAL_SCOUTS := [
	{"id": "LATAM", "name": "Ojeador Sudamérica", "cost": 1.2, "pot_bonus": 2, "desc": "Talento técnico y regateadores"},
	{"id": "BR", "name": "Ojeador Brasil", "cost": 1.6, "pot_bonus": 4, "desc": "Extremos veloces y delanteros"},
	{"id": "EU", "name": "Ojeador Europa", "cost": 2.0, "pot_bonus": 5, "desc": "Mediocampistas tácticos y centrales"},
	{"id": "US", "name": "Ojeador Norteamérica", "cost": 1.1, "pot_bonus": 1, "desc": "Atletas físicos y porteros"},
]

const SPONSORS := [
	{"id": "solaris", "name": "Solaris Energía", "per_match": 0.45, "win_bonus": 0.35, "title_bonus": 3.0, "desc": "Ingreso estable por partido + bono victoria"},
	{"id": "aurum", "name": "Aurum Banca", "per_match": 0.25, "win_bonus": 0.65, "title_bonus": 6.0, "desc": "Gran recompensa por victorias y títulos"},
	{"id": "velo", "name": "Velo Deportes", "per_match": 0.55, "win_bonus": 0.20, "title_bonus": 2.5, "desc": "Alto ingreso fijo ideal para reconstrucción"},
]

var active_slot := 0
var slot_summaries: Array[Dictionary] = [{}, {}, {}]

var has_career := false
var club_id := ""
var league_id := ""
var season := 1
var matchday := 1
var total_matchdays := 19
var budget := 20.0
var formation := "4-3-3"
var tactic := "equilibrada"

# Deep Career Systems
var morale := 75 # 0..100
var chemistry := 72 # 0..100
var trained_this_week := false
var stadium_level := 1 # 1..5
var training_level := 1 # 1..5
var academy_level := 1 # 1..5
var sponsor_id := "solaris"
var national_team := "" # Name of accepted national team
var national_team_id := "" # NT_00..NT_15 ID of accepted national team
var board_objectives: Array[Dictionary] = []
var trophy_cabinet: Array[Dictionary] = []
var transfer_rumors: Array[String] = []
var job_offers: Array[Dictionary] = []

var squad: Array[Dictionary] = []
var youth_academy: Array[Dictionary] = []
var transfer_market: Array[Dictionary] = []
var news_feed: Array[String] = []

var standings: Array[Dictionary] = []
var schedule: Array[Dictionary] = []

var domestic_cup_round := 0
var domestic_cup_alive := true
var domestic_cup_winner := ""
var domestic_cup_matches: Array[Dictionary] = []

var cont_cup_round := 0
var cont_cup_alive := true
var cont_cup_winner := ""
var cont_cup_matches: Array[Dictionary] = []

var season_finished := false
var season_summary: Dictionary = {}

var records: Dictionary = {
	"total_goals": 0,
	"matches_played": 0,
	"league_titles": 0,
	"cup_titles": 0,
	"cont_titles": 0,
	"best_drill_target": 0,
	"best_drill_slalom": 0,
	"best_drill_pass": 0,
	"best_drill_fk": 0,
	"best_drill_cross": 0,
}

var _unsub_auto_save: Callable


func _ready() -> void:
	_load_persisted_data()
	_register_auto_save()


func _exit_tree() -> void:
	if _unsub_auto_save.is_valid():
		_unsub_auto_save.call()


func _active_slot_key() -> String:
	return SLOT_KEYS[clampi(active_slot, 0, SLOT_KEYS.size() - 1)]


func _register_auto_save() -> void:
	_unsub_auto_save = PillowfortStorage.on_auto_save(func(_reason: String) -> Dictionary:
		var out := {SAVE_KEY_RECORDS: records}
		if has_career:
			out[_active_slot_key()] = serialize_career()
		return out
	, {"intervalMs": 15000})


func _load_persisted_data() -> void:
	var rec_res: Dictionary = await PillowfortStorage.get_value(SAVE_KEY_RECORDS, null)
	if rec_res.get("ok", false) and rec_res.get("data") is Dictionary:
		var raw_r: Dictionary = rec_res["data"]
		for k in records.keys():
			if raw_r.has(k):
				records[k] = int(raw_r[k])

	# Load summaries for all 3 slots and hydrate the first occupied slot (slot 0 preferred)
	var hydrated := false
	for idx in range(SLOT_KEYS.size()):
		var res: Dictionary = await PillowfortStorage.get_value(SLOT_KEYS[idx], null)
		if res.get("ok", false) and res.get("data") is Dictionary:
			var raw: Dictionary = res["data"]
			var cid := str(raw.get("club_id", ""))
			if not cid.is_empty() and GameData.clubs.has(cid):
				slot_summaries[idx] = {
					"club_id": cid,
					"club_name": str(GameData.get_club(cid)["name"]),
					"season": int(raw.get("season", 1)),
					"matchday": int(raw.get("matchday", 1)),
					"budget": float(raw.get("budget", 15.0)),
				}
				if not hydrated:
					active_slot = idx
					_hydrate_career(raw)
					hydrated = true


func load_slot(slot_idx: int) -> void:
	active_slot = clampi(slot_idx, 0, SLOT_KEYS.size() - 1)
	var res: Dictionary = await PillowfortStorage.get_value(_active_slot_key(), null)
	if res.get("ok", false) and res.get("data") is Dictionary:
		_hydrate_career(res["data"])
	else:
		has_career = false


func delete_slot(slot_idx: int) -> void:
	var idx := clampi(slot_idx, 0, SLOT_KEYS.size() - 1)
	PillowfortStorage.delete_key(SLOT_KEYS[idx])
	slot_summaries[idx] = {}
	if idx == active_slot:
		has_career = false


func save_now() -> void:
	PillowfortStorage.set_value(SAVE_KEY_RECORDS, records)
	if has_career:
		var data := serialize_career()
		PillowfortStorage.set_value(_active_slot_key(), data)
		slot_summaries[active_slot] = {
			"club_id": club_id,
			"club_name": str(GameData.get_club(club_id)["name"]),
			"season": season,
			"matchday": matchday,
			"budget": budget,
		}


func serialize_career() -> Dictionary:
	return {
		"schemaVersion": 2,
		"club_id": club_id,
		"league_id": league_id,
		"season": season,
		"matchday": matchday,
		"total_matchdays": total_matchdays,
		"budget": budget,
		"formation": formation,
		"tactic": tactic,
		"morale": morale,
		"chemistry": chemistry,
		"trained_this_week": trained_this_week,
		"stadium_level": stadium_level,
		"training_level": training_level,
		"academy_level": academy_level,
		"sponsor_id": sponsor_id,
		"national_team": national_team,
		"national_team_id": national_team_id,
		"board_objectives": board_objectives,
		"trophy_cabinet": trophy_cabinet,
		"transfer_rumors": transfer_rumors,
		"job_offers": job_offers,
		"squad": squad,
		"youth_academy": youth_academy,
		"transfer_market": transfer_market,
		"news_feed": news_feed,
		"standings": standings,
		"schedule": schedule,
		"domestic_cup_round": domestic_cup_round,
		"domestic_cup_alive": domestic_cup_alive,
		"domestic_cup_winner": domestic_cup_winner,
		"domestic_cup_matches": domestic_cup_matches,
		"cont_cup_round": cont_cup_round,
		"cont_cup_alive": cont_cup_alive,
		"cont_cup_winner": cont_cup_winner,
		"cont_cup_matches": cont_cup_matches,
		"season_finished": season_finished,
		"season_summary": season_summary,
	}


func _hydrate_career(raw: Dictionary) -> void:
	var cid := str(raw.get("club_id", ""))
	if cid.is_empty() or not GameData.clubs.has(cid):
		return
	has_career = true
	club_id = cid
	league_id = str(raw.get("league_id", GameData.get_club(cid)["league_id"]))
	season = maxi(1, int(raw.get("season", 1)))
	matchday = maxi(1, int(raw.get("matchday", 1)))
	total_matchdays = maxi(10, int(raw.get("total_matchdays", 19)))
	budget = float(raw.get("budget", 15.0))
	formation = str(raw.get("formation", "4-3-3"))
	tactic = str(raw.get("tactic", "equilibrada"))
	morale = clampi(int(raw.get("morale", 75)), 10, 100)
	chemistry = clampi(int(raw.get("chemistry", 72)), 10, 100)
	trained_this_week = bool(raw.get("trained_this_week", false))
	stadium_level = clampi(int(raw.get("stadium_level", 1)), 1, 5)
	training_level = clampi(int(raw.get("training_level", 1)), 1, 5)
	academy_level = clampi(int(raw.get("academy_level", 1)), 1, 5)
	sponsor_id = str(raw.get("sponsor_id", "solaris"))
	national_team = str(raw.get("national_team", ""))
	national_team_id = str(raw.get("national_team_id", ""))

	board_objectives.clear()
	if raw.get("board_objectives") is Array:
		for bo in raw["board_objectives"]:
			if bo is Dictionary:
				board_objectives.append(bo)
	if board_objectives.is_empty():
		_generate_board_objectives()

	trophy_cabinet.clear()
	if raw.get("trophy_cabinet") is Array:
		for tr in raw["trophy_cabinet"]:
			if tr is Dictionary:
				trophy_cabinet.append(tr)

	transfer_rumors.clear()
	if raw.get("transfer_rumors") is Array:
		for r in raw["transfer_rumors"]:
			transfer_rumors.append(str(r))
	if transfer_rumors.is_empty():
		_refresh_transfer_rumors()

	job_offers.clear()
	if raw.get("job_offers") is Array:
		for jo in raw["job_offers"]:
			if jo is Dictionary:
				job_offers.append(jo)

	squad.clear()
	if raw.get("squad") is Array:
		for p in raw["squad"]:
			if p is Dictionary:
				squad.append(p)
	if squad.is_empty():
		squad = GameData.generate_squad_for_club(club_id)

	youth_academy.clear()
	if raw.get("youth_academy") is Array:
		for y in raw["youth_academy"]:
			if y is Dictionary:
				youth_academy.append(y)

	transfer_market.clear()
	if raw.get("transfer_market") is Array:
		for m in raw["transfer_market"]:
			if m is Dictionary:
				transfer_market.append(m)

	news_feed.clear()
	if raw.get("news_feed") is Array:
		for n in raw["news_feed"]:
			news_feed.append(str(n))

	standings.clear()
	if raw.get("standings") is Array:
		for s in raw["standings"]:
			if s is Dictionary:
				standings.append(s)

	schedule.clear()
	if raw.get("schedule") is Array:
		for fx in raw["schedule"]:
			if fx is Dictionary:
				schedule.append(fx)

	domestic_cup_round = int(raw.get("domestic_cup_round", 0))
	domestic_cup_alive = bool(raw.get("domestic_cup_alive", true))
	domestic_cup_winner = str(raw.get("domestic_cup_winner", ""))
	domestic_cup_matches.clear()
	if raw.get("domestic_cup_matches") is Array:
		for dm in raw["domestic_cup_matches"]:
			if dm is Dictionary:
				domestic_cup_matches.append(dm)

	cont_cup_round = int(raw.get("cont_cup_round", 0))
	cont_cup_alive = bool(raw.get("cont_cup_alive", true))
	cont_cup_winner = str(raw.get("cont_cup_winner", ""))
	cont_cup_matches.clear()
	if raw.get("cont_cup_matches") is Array:
		for cm in raw["cont_cup_matches"]:
			if cm is Dictionary:
				cont_cup_matches.append(cm)

	season_finished = bool(raw.get("season_finished", false))
	if raw.get("season_summary") is Dictionary:
		season_summary = raw["season_summary"]


func start_new_career(selected_club_id: String, slot_idx := -1) -> void:
	if slot_idx >= 0:
		active_slot = clampi(slot_idx, 0, SLOT_KEYS.size() - 1)
	var club := GameData.get_club(selected_club_id)
	has_career = true
	club_id = selected_club_id
	league_id = str(club["league_id"])
	season = 1
	budget = float(club["budget"])
	formation = "4-3-3"
	tactic = "equilibrada"
	morale = 78
	chemistry = 74
	trained_this_week = false
	stadium_level = 1
	training_level = 1
	academy_level = 1
	sponsor_id = "solaris"
	national_team = ""
	trophy_cabinet.clear()
	job_offers.clear()

	squad = GameData.generate_squad_for_club(club_id)
	youth_academy.clear()
	for _i in range(3):
		youth_academy.append(GameData.generate_youth_prospect(str(club["region"]), int(club["ovr"])))
	news_feed = [
		"¡Bienvenido como nuevo DT de %s!" % str(club["name"]),
		"Patrocinador oficial firmado: Solaris Energía.",
	]
	_setup_season()
	save_now()


func switch_club_offer(new_club_id: String, is_national := false, nat_name := "") -> void:
	if is_national:
		if new_club_id.begins_with("NT_"):
			accept_national_team(new_club_id)
		else:
			national_team = nat_name
			# Match by name if legacy offer
			for nt in GameData.get_national_teams():
				if nat_name.find(str(nt.get("name", ""))) != -1:
					national_team_id = str(nt["id"])
					national_team = str(nt["name"])
					break
			news_feed.push_front("¡Nombrado seleccionador de %s!" % national_team)
			save_now()
		return
	var club := GameData.get_club(new_club_id)
	club_id = new_club_id
	league_id = str(club["league_id"])
	budget = float(club["budget"])
	squad = GameData.generate_squad_for_club(club_id, season)
	morale = 80
	chemistry = 70
	news_feed.push_front("¡Nuevo desafío! Has asumido como DT de %s." % str(club["name"]))
	start_next_season()


func accept_national_team(nt_id: String) -> void:
	var nt := GameData.get_club(nt_id)
	national_team_id = nt_id
	national_team = str(nt.get("name", "Selección"))
	var comp := get_national_tournament_name()
	news_feed.push_front("🌍 ¡Convocado como DT de %s (%s)! Próximo torneo: %s." % [national_team, str(nt.get("confederation", "")), comp])
	save_now()


func get_national_tournament_name() -> String:
	if national_team_id.is_empty():
		return "Copa del Mundo"
	var nt := GameData.get_club(national_team_id)
	if (season % 2) == 0:
		return "Copa del Mundo"
	return str(nt.get("continental_comp", "Copa del Mundo"))


func get_national_rival_id() -> String:
	var nts := GameData.get_national_teams()
	if nts.is_empty():
		return "NT_01"
	var my_nt := GameData.get_club(national_team_id)
	var my_conf := str(my_nt.get("confederation", ""))
	var is_wc := (season % 2) == 0
	var pool: Array[String] = []
	for nt in nts:
		var id_s := str(nt["id"])
		if id_s == national_team_id:
			continue
		if is_wc or str(nt.get("confederation", "")) == my_conf:
			pool.append(id_s)
	if pool.is_empty():
		for nt in nts:
			if str(nt["id"]) != national_team_id:
				pool.append(str(nt["id"]))
	return pool[(season * 7 + matchday) % pool.size()] if not pool.is_empty() else "NT_01"


func start_next_season() -> void:
	season += 1
	# Return expired loans, age & grow players
	var kept: Array[Dictionary] = []
	for p in squad:
		if str(p.get("contract_type", "permanent")) == "loan":
			news_feed.push_front("Fin de cesión: %s regresa a su club de origen." % str(p["name"]))
			continue
		p["age"] = int(p["age"]) + 1
		p["goals"] = 0
		p["assists"] = 0
		p["injured_weeks"] = 0
		p["suspended_matches"] = 0
		if int(p["age"]) <= 23 and int(p["ovr"]) < int(p["pot"]):
			p["ovr"] = mini(int(p["pot"]), int(p["ovr"]) + randi_range(1, 3))
		elif int(p["age"]) >= 32:
			p["ovr"] = maxi(58, int(p["ovr"]) - randi_range(1, 2))
		kept.append(p)
	squad = kept
	var club := GameData.get_club(club_id)
	if youth_academy.size() < 4:
		youth_academy.append(GameData.generate_youth_prospect(str(club["region"]), get_team_ovr()))
	news_feed.push_front("Inicio de la Temporada %d. ¡A por todos los títulos!" % season)
	_setup_season()
	save_now()


func _generate_board_objectives() -> void:
	var lg := GameData.get_league(league_id)
	var target_pos := 3 if get_team_ovr() >= 78 else (6 if get_team_ovr() >= 73 else 10)
	board_objectives = [
		{"id": "league_pos", "label": "Terminar en el Top %d de %s" % [target_pos, str(lg["name"])], "target": target_pos, "done": false, "reward": 3.5},
		{"id": "cup_run", "label": "Llegar a Semifinales de %s" % str(lg["cup_name"]), "target": 1, "done": false, "reward": 2.0},
		{"id": "youth_promote", "label": "Promover 1 juvenil de la Cantera", "target": 1, "done": false, "reward": 1.5},
	]


func _refresh_transfer_rumors() -> void:
	transfer_rumors.clear()
	var ids := GameData.clubs.keys()
	ids.shuffle()
	var templates := [
		"RUMOR: %s prepara una oferta millonaria por una figura de %s.",
		"MERCADO: Ojeadores de %s siguen de cerca a una joya juvenil de %s.",
		"ÚLTIMA HORA: %s negocia una cesión con opción de compra con %s.",
		"BOMBAZO: El DT de %s busca reforzar el mediocampo desde %s.",
	]
	for i in range(5):
		if i * 2 + 1 < ids.size():
			var c1 := str(GameData.get_club(ids[i * 2])["name"])
			var c2 := str(GameData.get_club(ids[i * 2 + 1])["name"])
			transfer_rumors.append(templates[i % templates.size()] % [c1, c2])


func _setup_season() -> void:
	season_finished = false
	season_summary = {}
	job_offers.clear()
	matchday = 1
	trained_this_week = false
	_generate_board_objectives()
	_refresh_transfer_rumors()

	var lg := GameData.get_league(league_id)
	var lg_clubs := GameData.get_league_clubs(league_id)

	standings.clear()
	for c in lg_clubs:
		standings.append({
			"club_id": str(c["id"]),
			"pj": 0, "g": 0, "e": 0, "p": 0, "gf": 0, "gc": 0, "pts": 0,
		})

	var opponents: Array[String] = []
	for c in lg_clubs:
		if str(c["id"]) != club_id:
			opponents.append(str(c["id"]))
	opponents.shuffle()

	var target_league_rounds: int = int(lg["rounds"])
	var league_opps: Array[String] = []
	while league_opps.size() < target_league_rounds:
		var cycle := opponents.duplicate()
		cycle.shuffle()
		for o in cycle:
			if league_opps.size() < target_league_rounds:
				league_opps.append(o)

	domestic_cup_round = 0
	domestic_cup_alive = true
	domestic_cup_winner = ""
	domestic_cup_matches.clear()

	cont_cup_round = 0
	cont_cup_alive = true
	cont_cup_winner = ""
	cont_cup_matches.clear()

	var uefa_lids := ["IT", "EN", "ES", "DE", "FR"]
	var conmebol_lids := ["EC", "AR", "BR", "CO"]
	var foreign_clubs: Array[String] = []
	for cid in GameData.clubs.keys():
		if cid == "CUSTOM_00":
			continue
		var c_lid := str(GameData.clubs[cid]["league_id"])
		if c_lid == league_id:
			continue
		if league_id in uefa_lids and c_lid in uefa_lids:
			foreign_clubs.append(cid)
		elif league_id in conmebol_lids and c_lid in conmebol_lids:
			foreign_clubs.append(cid)
		elif league_id == "US" and (c_lid in conmebol_lids or c_lid == "US"):
			foreign_clubs.append(cid)
	if foreign_clubs.is_empty():
		for cid in GameData.clubs.keys():
			if str(GameData.clubs[cid]["league_id"]) != league_id and cid != "CUSTOM_00":
				foreign_clubs.append(cid)
	foreign_clubs.shuffle()

	var weathers := ["soleado", "atardecer", "noche", "lluvia", "soleado", "niebla"]
	schedule.clear()
	var md := 1
	var cup_slots := [5, 11, target_league_rounds - 2]
	var cont_slots := [7, 13, target_league_rounds]

	for i in range(league_opps.size()):
		schedule.append({
			"matchday": md,
			"comp": str(lg["name"]),
			"comp_type": "league",
			"opponent_id": league_opps[i],
			"is_home": (i % 2 == 0),
			"weather": weathers[i % weathers.size()],
			"played": false,
			"gf": 0, "ga": 0,
		})
		md += 1

		var l_idx := i + 1
		if l_idx in cup_slots:
			var r_idx := cup_slots.find(l_idx)
			var r_names := ["Cuartos", "Semifinal", "Final"]
			schedule.append({
				"matchday": md,
				"comp": "%s (%s)" % [str(lg["cup_name"]), r_names[r_idx]],
				"comp_type": "cup",
				"cup_round": r_idx,
				"opponent_id": opponents[(r_idx + 2) % opponents.size()],
				"is_home": r_idx != 1,
				"weather": "noche",
				"played": false,
				"gf": 0, "ga": 0,
			})
			md += 1

		if l_idx in cont_slots:
			var cr_idx := cont_slots.find(l_idx)
			var cr_names := ["Cuartos", "Semifinal", "Final"]
			schedule.append({
				"matchday": md,
				"comp": "%s (%s)" % [str(lg["cont_name"]), cr_names[cr_idx]],
				"comp_type": "continental",
				"cup_round": cr_idx,
				"opponent_id": foreign_clubs[cr_idx % foreign_clubs.size()],
				"is_home": cr_idx != 1,
				"weather": "noche",
				"played": false,
				"gf": 0, "ga": 0,
			})
			md += 1

	# Add real playoff & final stages for leagues with playoff formats (LigaPro, Liga BetPlay, MLS)
	if bool(lg.get("has_playoffs", false)) and opponents.size() >= 2:
		var po_semi := "Semifinal Playoffs — %s" % str(lg["name"])
		var po_final := "Gran Final — %s" % str(lg["name"])
		if league_id == "US":
			po_semi = "Final de Conferencia MLS"
			po_final = "MLS Cup Final"
		elif league_id == "CO":
			po_semi = "Cuadrangular Final — Liga BetPlay"
			po_final = "Gran Final — Liga BetPlay"
		elif league_id == "EC":
			po_semi = "Semifinal — LigaPro Serie A"
			po_final = "Gran Final — LigaPro Serie A"
		schedule.append({
			"matchday": md,
			"comp": po_semi,
			"comp_type": "league",
			"opponent_id": opponents[0],
			"is_home": true,
			"weather": "noche",
			"played": false,
			"gf": 0, "ga": 0,
		})
		md += 1
		schedule.append({
			"matchday": md,
			"comp": po_final,
			"comp_type": "league",
			"opponent_id": opponents[1],
			"is_home": true,
			"weather": "atardecer",
			"played": false,
			"gf": 0, "ga": 0,
		})
		md += 1

	total_matchdays = schedule.size()
	refresh_transfer_market()


func get_team_ovr() -> int:
	if squad.is_empty():
		return int(GameData.get_club(club_id)["ovr"])
	var starters: Array[Dictionary] = []
	for p in squad:
		if bool(p.get("starter", false)):
			starters.append(p)
	if starters.is_empty():
		starters = squad
	var total := 0
	for p in starters:
		total += int(p["ovr"])
	return int(round(float(total) / float(starters.size())))


func get_active_sponsor() -> Dictionary:
	for sp in SPONSORS:
		if str(sp["id"]) == sponsor_id:
			return sp
	return SPONSORS[0]


func select_sponsor(sp_id: String) -> void:
	sponsor_id = sp_id
	var sp := get_active_sponsor()
	news_feed.push_front("Nuevo patrocinador firmado: %s." % str(sp["name"]))
	save_now()


func upgrade_facility(fac_type: String) -> Dictionary:
	var cur := stadium_level if fac_type == "stadium" else (training_level if fac_type == "training" else academy_level)
	if cur >= 5:
		return {"ok": false, "msg": "Instalación ya está al nivel máximo (Nv. 5)."}
	var cost := snappedf(2.5 * float(cur), 0.1)
	if budget < cost:
		return {"ok": false, "msg": "Presupuesto insuficiente ($%.1fM requeridos)." % cost}
	budget = snappedf(budget - cost, 0.1)
	var label := ""
	if fac_type == "stadium":
		stadium_level += 1
		label = "Estadio ampliado a Nivel %d (+ingresos por taquilla)" % stadium_level
	elif fac_type == "training":
		training_level += 1
		label = "Centro de Entrenamiento mejorado a Nivel %d" % training_level
	else:
		academy_level += 1
		label = "Academia Juvenil mejorada a Nivel %d" % academy_level
	news_feed.push_front("Infraestructura: %s." % label)
	save_now()
	return {"ok": true, "msg": label}


func run_weekly_training(focus: String) -> Dictionary:
	if trained_this_week:
		return {"ok": false, "msg": "Ya completaste el entrenamiento de esta jornada."}
	trained_this_week = true
	var target_pos := "DEL"
	if focus == "pase":
		target_pos = "MED"
	elif focus == "defensa":
		target_pos = "DEF"
	elif focus == "porteria":
		target_pos = "POR"

	var boosted_names: Array[String] = []
	var chance := 0.35 + float(training_level) * 0.11
	for p in squad:
		if str(p["pos"]) == target_pos and int(p.get("injured_weeks", 0)) <= 0:
			if int(p["ovr"]) < int(p["pot"]) and randf() < chance:
				p["ovr"] = mini(int(p["pot"]), int(p["ovr"]) + 1)
				boosted_names.append(str(p["name"]))
	morale = clampi(morale + 3, 10, 100)
	chemistry = clampi(chemistry + 4, 10, 100)
	var msg := "Entrenamiento completado (+Moral, +Química)."
	if not boosted_names.is_empty():
		msg = "¡Mejora +1 OVR para %s! (+Química)" % ", ".join(boosted_names.slice(0, 2))
	news_feed.push_front("Entrenamiento: " + msg)
	save_now()
	return {"ok": true, "msg": msg}


func get_next_fixture() -> Dictionary:
	for fx in schedule:
		if not bool(fx["played"]):
			if str(fx["comp_type"]) == "cup" and not domestic_cup_alive:
				fx["played"] = true
				continue
			if str(fx["comp_type"]) == "continental" and not cont_cup_alive:
				fx["played"] = true
				continue
			return fx
	return {}


func refresh_transfer_market() -> void:
	transfer_market.clear()
	var all_ids := GameData.clubs.keys()
	all_ids.shuffle()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var count := 0
	for cid in all_ids:
		if cid == club_id or cid == "CUSTOM_00":
			continue
		var c := GameData.get_club(cid)
		var temp_squad := GameData.generate_squad_for_club(cid, season + matchday)
		var pick: Dictionary = temp_squad[rng.randi_range(0, temp_squad.size() - 1)]
		pick["from_club_id"] = cid
		pick["from_club_name"] = str(c["name"])
		pick["from_flag"] = str(c["flag"])
		pick["release_clause"] = snappedf(float(pick["value"]) * 1.35, 0.1)
		pick["asking_price"] = snappedf(float(pick["value"]) * rng.randf_range(1.02, 1.18), 0.1)
		pick["loan_fee"] = snappedf(maxf(0.5, float(pick["value"]) * 0.22), 0.1)
		transfer_market.append(pick)
		count += 1
		if count >= 14:
			break


func negotiate_transfer(player_id: String, offer_amount: float, mode_type := "offer") -> Dictionary:
	# mode_type: "offer", "clause", "loan", "loan_option"
	for i in range(transfer_market.size()):
		var p: Dictionary = transfer_market[i]
		if str(p["id"]) == player_id:
			var cost := offer_amount
			var is_loan := (mode_type == "loan" or mode_type == "loan_option")
			if mode_type == "clause":
				cost = float(p.get("release_clause", float(p["value"]) * 1.35))
			elif is_loan:
				cost = float(p.get("loan_fee", float(p["value"]) * 0.22))
				if mode_type == "loan_option":
					cost = snappedf(cost * 1.25, 0.1)

			if budget < cost:
				return {"ok": false, "msg": "Presupuesto insuficiente ($%.1fM requeridos)." % cost}

			# Negotiation logic for standard offers
			if mode_type == "offer":
				var asking := float(p.get("asking_price", float(p["value"])))
				if offer_amount < asking * 0.85:
					var counter := snappedf(asking * 0.94, 0.1)
					p["asking_price"] = counter
					return {"ok": false, "msg": "Oferta rechazada. %s contraoferta $%.1fM." % [str(p.get("from_club_name", "El club")), counter]}

			budget = snappedf(budget - cost, 0.1)
			var bought := p.duplicate(true)
			bought["starter"] = false
			bought["contract_type"] = "loan" if is_loan else "permanent"
			bought["buy_option"] = float(p["value"]) if mode_type == "loan_option" else 0.0
			bought.erase("from_club_id")
			bought.erase("from_club_name")
			bought.erase("from_flag")
			squad.append(bought)
			transfer_market.remove_at(i)
			morale = clampi(morale + 4, 10, 100)
			GameData.unlock_achievement("big_signing")

			var tag := "Cesión cerrada" if is_loan else ("Cláusula pagada" if mode_type == "clause" else "Fichaje acordado")
			news_feed.push_front("¡%s! %s (%d OVR) llega por $%.1fM." % [tag, str(bought["name"]), int(bought["ovr"]), cost])
			save_now()
			return {"ok": true, "msg": "%s: %s ($%.1fM)" % [tag, str(bought["name"]), cost]}
	return {"ok": false, "msg": "Jugador no disponible."}


func buy_player(player_id: String) -> Dictionary:
	for p in transfer_market:
		if str(p["id"]) == player_id:
			return negotiate_transfer(player_id, float(p.get("asking_price", p["value"])), "offer")
	return {"ok": false, "msg": "Jugador no disponible."}


func sell_player(player_id: String) -> Dictionary:
	if squad.size() <= 11:
		return {"ok": false, "msg": "Necesitas al menos 11 jugadores en la plantilla."}
	for i in range(squad.size()):
		var p: Dictionary = squad[i]
		if str(p["id"]) == player_id:
			if str(p.get("contract_type", "permanent")) == "loan":
				squad.remove_at(i)
				save_now()
				return {"ok": true, "msg": "Cesión cancelada: %s regresó a su club." % str(p["name"])}
			var price := snappedf(float(p["value"]) * 0.9, 0.1)
			budget = snappedf(budget + price, 0.1)
			squad.remove_at(i)
			news_feed.push_front("Venta cerrada: %s transferido por $%.1fM." % [str(p["name"]), price])
			save_now()
			return {"ok": true, "msg": "Vendido por $%.1fM." % price}
	return {"ok": false, "msg": "Jugador no encontrado."}


func toggle_starter(player_id: String) -> void:
	for p in squad:
		if str(p["id"]) == player_id:
			p["starter"] = not bool(p.get("starter", false))
			save_now()
			return


func auto_pick_best_xi() -> String:
	if squad.is_empty():
		return "Plantilla vacía."
	# Clear current starters
	for p in squad:
		p["starter"] = false
	# Collect healthy & available players sorted by OVR descending
	var avail: Array[Dictionary] = []
	for p in squad:
		if int(p.get("injured_weeks", 0)) <= 0 and int(p.get("suspended_matches", 0)) <= 0:
			avail.append(p)
	if avail.size() < 11:
		avail = squad.duplicate()
	avail.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["ovr"]) > int(b["ovr"]))

	# Pick 1 GK + 4 DEF + 3 MED + 3 DEL (fallback to highest remaining OVR)
	var quotas := {"POR": 1, "DEF": 4, "MED": 3, "DEL": 3}
	var picked := 0
	for pos_key in ["POR", "DEF", "MED", "DEL"]:
		var need: int = int(quotas[pos_key])
		for p in avail:
			if need <= 0:
				break
			if not bool(p["starter"]) and str(p["pos"]) == pos_key:
				p["starter"] = true
				need -= 1
				picked += 1
	for p in avail:
		if picked >= 11:
			break
		if not bool(p["starter"]):
			p["starter"] = true
			picked += 1

	# Move starters to the front of squad array so Match 3D spawns the chosen XI!
	squad.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sa := 1 if bool(a.get("starter", false)) else 0
		var sb := 1 if bool(b.get("starter", false)) else 0
		if sa != sb:
			return sa > sb
		var pos_order := {"POR": 0, "DEF": 1, "MED": 2, "DEL": 3}
		var pa := int(pos_order.get(str(a["pos"]), 2))
		var pb := int(pos_order.get(str(b["pos"]), 2))
		if pa != pb:
			return pa < pb
		return int(a["ovr"]) > int(b["ovr"])
	)
	save_now()
	return "Mejor XI titular seleccionado automáticamente (OVR %d)." % get_team_ovr()


func scout_youth_player(region_id := "") -> Dictionary:
	var scout_def: Dictionary = REGIONAL_SCOUTS[0]
	for rs in REGIONAL_SCOUTS:
		if str(rs["id"]) == region_id:
			scout_def = rs
			break
	var scout_cost := float(scout_def["cost"])
	if budget < scout_cost:
		return {"ok": false, "msg": "Necesitas $%.1fM para enviar a %s." % [scout_cost, str(scout_def["name"])]}
	if youth_academy.size() >= 6:
		return {"ok": false, "msg": "La Cantera está llena (máx. 6 juveniles)."}
	budget = snappedf(budget - scout_cost, 0.1)
	var prospect := GameData.generate_youth_prospect(str(scout_def["id"]), get_team_ovr() + academy_level)
	prospect["pot"] = clampi(int(prospect["pot"]) + int(scout_def["pot_bonus"]) + academy_level, 78, 96)
	youth_academy.append(prospect)
	news_feed.push_front("%s descubrió a %s (%d años, POT %d)." % [str(scout_def["name"]), str(prospect["name"]), int(prospect["age"]), int(prospect["pot"])])
	save_now()
	return {"ok": true, "msg": "Nuevo talento hallado: %s (POT %d)" % [str(prospect["name"]), int(prospect["pot"])]}


func promote_youth_player(player_id: String) -> Dictionary:
	for i in range(youth_academy.size()):
		var y: Dictionary = youth_academy[i]
		if str(y["id"]) == player_id:
			var promoted := y.duplicate(true)
			promoted["contract_type"] = "permanent"
			squad.append(promoted)
			youth_academy.remove_at(i)
			for bo in board_objectives:
				if str(bo["id"]) == "youth_promote":
					bo["done"] = true
			GameData.unlock_achievement("youth_star")
			news_feed.push_front("¡%s promovido de la Cantera al primer equipo!" % str(promoted["name"]))
			save_now()
			return {"ok": true, "msg": "%s ahora forma parte del primer equipo." % str(promoted["name"])}
	return {"ok": false, "msg": "Juvenil no encontrado."}


func simulate_next_match() -> Dictionary:
	var fx := get_next_fixture()
	if fx.is_empty():
		_finish_season_if_needed()
		return {}
	var my_ovr := get_team_ovr()
	var f_data: Dictionary = GameData.FORMATIONS.get(formation, {"atk_bonus": 0, "def_bonus": 0})
	var t_data: Dictionary = GameData.TACTICS.get(tactic, {"atk": 0, "def": 0})
	var opp := GameData.get_club(str(fx["opponent_id"]))
	var opp_ovr := int(opp["ovr"])

	var morale_bonus := int(round((float(morale + chemistry) * 0.5 - 70.0) * 0.1))
	var my_power := my_ovr + int(f_data["atk_bonus"]) + int(t_data["atk"]) + morale_bonus + (2 if bool(fx["is_home"]) else 0)
	var opp_power := opp_ovr + (2 if not bool(fx["is_home"]) else 0)
	var diff := clampf(float(my_power - opp_power) * 0.08, -1.2, 1.4)

	var gf := maxi(0, int(round(randfn(1.45 + diff * 0.65, 1.05))))
	var ga := maxi(0, int(round(randfn(1.25 - diff * 0.45, 0.95))))
	if str(fx["comp_type"]) != "league" and gf == ga:
		if randf() < 0.52 + diff * 0.12:
			gf += 1
		else:
			ga += 1

	return record_match_result(gf, ga)


func record_match_result(my_goals: int, opp_goals: int) -> Dictionary:
	var fx := get_next_fixture()
	if fx.is_empty():
		return {}
	fx["played"] = true
	fx["gf"] = my_goals
	fx["ga"] = opp_goals

	var opp := GameData.get_club(str(fx["opponent_id"]))
	var comp_type := str(fx["comp_type"])

	# Tick down injuries & suspensions, and roll rare new injury/suspension
	for p in squad:
		if int(p.get("injured_weeks", 0)) > 0:
			p["injured_weeks"] = int(p["injured_weeks"]) - 1
		if int(p.get("suspended_matches", 0)) > 0:
			p["suspended_matches"] = int(p["suspended_matches"]) - 1

	if randf() < 0.12 and squad.size() > 12:
		var unlucky: Dictionary = squad[randi_range(1, squad.size() - 1)]
		if randf() < 0.55:
			unlucky["injured_weeks"] = randi_range(1, 3)
			news_feed.push_front("Parte Médico: %s lesionado (%d jornadas)." % [str(unlucky["name"]), int(unlucky["injured_weeks"])])
		else:
			unlucky["suspended_matches"] = 1
			news_feed.push_front("Disciplina: %s suspendido 1 partido por acumulación de tarjetas." % str(unlucky["name"]))

	# Distribute goals & assists
	var scorers: Array[String] = []
	var attackers: Array[Dictionary] = []
	for p in squad:
		if str(p["pos"]) != "POR" and int(p.get("injured_weeks", 0)) <= 0:
			attackers.append(p)
	for _g in range(my_goals):
		if not attackers.is_empty():
			var scorer: Dictionary = attackers[randi_range(0, attackers.size() - 1)]
			scorer["goals"] = int(scorer.get("goals", 0)) + 1
			scorers.append(str(scorer["name"]))

	records["total_goals"] = int(records["total_goals"]) + my_goals
	records["matches_played"] = int(records["matches_played"]) + 1
	if my_goals > opp_goals and opp_goals == 0:
		GameData.unlock_achievement("clean_sheet")

	# Morale & Chemistry update
	if my_goals > opp_goals:
		morale = clampi(morale + 5, 10, 100)
		chemistry = clampi(chemistry + 2, 10, 100)
	elif my_goals == opp_goals:
		morale = clampi(morale + 1, 10, 100)
	else:
		morale = clampi(morale - 6, 10, 100)

	# Match income: Stadium level ticket sales + Sponsor per-match + win bonus
	var sp := get_active_sponsor()
	var ticket_inc := (0.25 * float(stadium_level)) if bool(fx.get("is_home", true)) else 0.1
	var sp_inc := float(sp["per_match"]) + (float(sp["win_bonus"]) if my_goals > opp_goals else 0.0)
	var income := snappedf(ticket_inc + sp_inc, 0.1)
	budget = snappedf(budget + income, 0.1)

	if comp_type == "league":
		_apply_standings_result(club_id, str(fx["opponent_id"]), my_goals, opp_goals)
		_simulate_other_league_matches(str(fx["opponent_id"]))
		sort_standings()
	elif comp_type == "cup":
		var won := my_goals >= opp_goals
		domestic_cup_matches.append({
			"round": str(fx["comp"]),
			"opponent": str(opp["name"]),
			"score": "%d - %d" % [my_goals, opp_goals],
			"won": won,
		})
		if won:
			domestic_cup_round += 1
			for bo in board_objectives:
				if str(bo["id"]) == "cup_run" and domestic_cup_round >= 1:
					bo["done"] = true
			if domestic_cup_round >= 3:
				domestic_cup_winner = str(GameData.get_club(club_id)["name"])
				budget = snappedf(budget + 4.5 + float(sp["title_bonus"]) * 0.5, 0.1)
				records["cup_titles"] = int(records["cup_titles"]) + 1
				trophy_cabinet.append({"season": season, "title": str(GameData.get_league(league_id)["cup_name"]), "club": str(GameData.get_club(club_id)["name"])})
				news_feed.push_front("¡CAMPEÓN DE %s! Premio de $4.5M." % str(GameData.get_league(league_id)["cup_name"]))
		else:
			domestic_cup_alive = false
			domestic_cup_winner = str(opp["name"])
			news_feed.push_front("Eliminados de %s ante %s (%d-%d)." % [str(GameData.get_league(league_id)["cup_name"]), str(opp["name"]), my_goals, opp_goals])
	elif comp_type == "continental":
		var won := my_goals >= opp_goals
		cont_cup_matches.append({
			"round": str(fx["comp"]),
			"opponent": str(opp["name"]),
			"score": "%d - %d" % [my_goals, opp_goals],
			"won": won,
		})
		if won:
			cont_cup_round += 1
			if cont_cup_round >= 3:
				cont_cup_winner = str(GameData.get_club(club_id)["name"])
				budget = snappedf(budget + 8.0 + float(sp["title_bonus"]), 0.1)
				records["cont_titles"] = int(records["cont_titles"]) + 1
				trophy_cabinet.append({"season": season, "title": str(GameData.get_league(league_id)["cont_name"]), "club": str(GameData.get_club(club_id)["name"])})
				news_feed.push_front("¡GLORIA CONTINENTAL! Campeón de %s (+$8.0M)." % str(GameData.get_league(league_id)["cont_name"]))
		else:
			cont_cup_alive = false
			cont_cup_winner = str(opp["name"])
			news_feed.push_front("Fin del camino en %s frente a %s (%d-%d)." % [str(GameData.get_league(league_id)["cont_name"]), str(opp["name"]), my_goals, opp_goals])

	var res_word := "Victoria" if my_goals > opp_goals else ("Empate" if my_goals == opp_goals else "Derrota")
	news_feed.push_front("%s %d-%d vs %s (%s)" % [res_word, my_goals, opp_goals, str(opp["name"]), str(fx["comp"])])
	if news_feed.size() > 14:
		news_feed.resize(14)

	matchday += 1
	trained_this_week = false
	if matchday % 3 == 0:
		refresh_transfer_market()
		_refresh_transfer_rumors()

	_finish_season_if_needed()
	save_now()
	return {
		"comp": str(fx["comp"]),
		"opponent": str(opp["name"]),
		"gf": my_goals,
		"ga": opp_goals,
		"scorers": scorers,
		"income": income,
	}


func _apply_standings_result(cid_a: String, cid_b: String, ga_score: int, gb_score: int) -> void:
	for row in standings:
		var cid := str(row["club_id"])
		if cid == cid_a:
			row["pj"] = int(row["pj"]) + 1
			row["gf"] = int(row["gf"]) + ga_score
			row["gc"] = int(row["gc"]) + gb_score
			if ga_score > gb_score:
				row["g"] = int(row["g"]) + 1
				row["pts"] = int(row["pts"]) + 3
			elif ga_score == gb_score:
				row["e"] = int(row["e"]) + 1
				row["pts"] = int(row["pts"]) + 1
			else:
				row["p"] = int(row["p"]) + 1
		elif cid == cid_b:
			row["pj"] = int(row["pj"]) + 1
			row["gf"] = int(row["gf"]) + gb_score
			row["gc"] = int(row["gc"]) + ga_score
			if gb_score > ga_score:
				row["g"] = int(row["g"]) + 1
				row["pts"] = int(row["pts"]) + 3
			elif ga_score == gb_score:
				row["e"] = int(row["e"]) + 1
				row["pts"] = int(row["pts"]) + 1
			else:
				row["p"] = int(row["p"]) + 1


func _simulate_other_league_matches(exclude_opp: String) -> void:
	var pool: Array[String] = []
	for row in standings:
		var cid := str(row["club_id"])
		if cid != club_id and cid != exclude_opp:
			pool.append(cid)
	pool.shuffle()
	var i := 0
	while i + 1 < pool.size():
		var a := pool[i]
		var b := pool[i + 1]
		var oa := int(GameData.get_club(a)["ovr"])
		var ob := int(GameData.get_club(b)["ovr"])
		var d := clampf(float(oa - ob) * 0.06, -0.9, 0.9)
		var sa := maxi(0, int(round(randfn(1.35 + d * 0.5, 0.95))))
		var sb := maxi(0, int(round(randfn(1.15 - d * 0.4, 0.90))))
		_apply_standings_result(a, b, sa, sb)
		i += 2


func sort_standings() -> void:
	standings.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["pts"]) != int(b["pts"]):
			return int(a["pts"]) > int(b["pts"])
		var dga := int(a["gf"]) - int(a["gc"])
		var dgb := int(b["gf"]) - int(b["gc"])
		if dga != dgb:
			return dga > dgb
		return int(a["gf"]) > int(b["gf"])
	)


func _finish_season_if_needed() -> void:
	if not get_next_fixture().is_empty():
		return
	if season_finished:
		return
	season_finished = true
	sort_standings()
	var my_pos := 1
	for i in range(standings.size()):
		if str(standings[i]["club_id"]) == club_id:
			my_pos = i + 1
			break
	var champ_id := str(standings[0]["club_id"]) if not standings.is_empty() else club_id
	var champ_name := str(GameData.get_club(champ_id)["name"])
	var sp := get_active_sponsor()
	var prize := 10.0 if my_pos == 1 else (6.0 if my_pos <= 4 else 2.5)
	if my_pos == 1:
		prize += float(sp["title_bonus"])
		records["league_titles"] = int(records["league_titles"]) + 1
		GameData.unlock_achievement("career_champ")
		trophy_cabinet.append({"season": season, "title": str(GameData.get_league(league_id)["name"]), "club": str(GameData.get_club(club_id)["name"])})

	# Board objective bonuses
	var obj_bonus := 0.0
	for bo in board_objectives:
		if str(bo["id"]) == "league_pos" and my_pos <= int(bo["target"]):
			bo["done"] = true
		if bool(bo["done"]):
			obj_bonus += float(bo["reward"])
	budget = snappedf(budget + prize + obj_bonus, 0.1)

	# Top scorer & Balón de Oro
	var top_p := {"name": "Sin goles", "goals": 0, "ovr": 75}
	var mvp_p := squad[0] if not squad.is_empty() else top_p
	for p in squad:
		if int(p.get("goals", 0)) > int(top_p["goals"]):
			top_p = p
		if int(p.get("ovr", 0)) + int(p.get("goals", 0)) * 2 > int(mvp_p.get("ovr", 0)) + int(mvp_p.get("goals", 0)) * 2:
			mvp_p = p

	# Generate End-of-Season Club & National Team Offers
	job_offers.clear()
	var all_c := GameData.clubs.keys()
	all_c.shuffle()
	for cid in all_c:
		if cid != club_id and cid != "CUSTOM_00":
			var c := GameData.get_club(cid)
			if int(c["ovr"]) >= get_team_ovr() - 2:
				job_offers.append({"is_national": false, "club_id": cid, "label": "%s (%s, OVR %d)" % [str(c["name"]), str(c["country"]), int(c["ovr"])]})
				if job_offers.size() >= 2:
					break
	var nts := GameData.get_national_teams()
	if not nts.is_empty():
		var nt_idx := season % nts.size()
		var nt_pick: Dictionary = nts[nt_idx]
		var nt_comp := "Copa del Mundo" if ((season + 1) % 2) == 0 else str(nt_pick.get("continental_comp", "Copa del Mundo"))
		job_offers.append({
			"is_national": true,
			"club_id": str(nt_pick["id"]),
			"nat_name": str(nt_pick["name"]),
			"label": "🌍 Selección de %s (%s • %s)" % [str(nt_pick["name"]), str(nt_pick.get("confederation", "")), nt_comp],
		})

	season_summary = {
		"season": season,
		"league_name": str(GameData.get_league(league_id)["name"]),
		"champion": champ_name,
		"my_pos": my_pos,
		"total_teams": standings.size(),
		"prize": prize + obj_bonus,
		"top_scorer": "%s (%d goles)" % [str(top_p["name"]), int(top_p["goals"])],
		"ballon_dor": "%s (OVR %d)" % [str(mvp_p["name"]), int(mvp_p.get("ovr", 80))],
		"cup_winner": domestic_cup_winner if not domestic_cup_winner.is_empty() else "Otro club",
		"cont_winner": cont_cup_winner if not cont_cup_winner.is_empty() else "Otro club",
	}
	save_now()


func record_drill_score(drill_type: String, score: int) -> void:
	var key := "best_drill_target"
	if drill_type == "slalom":
		key = "best_drill_slalom"
	elif drill_type == "precision_pass":
		key = "best_drill_pass"
	elif drill_type == "free_kick_drill":
		key = "best_drill_fk"
	elif drill_type == "crossing_drill":
		key = "best_drill_cross"
	if score > int(records.get(key, 0)):
		records[key] = score
		save_now()
