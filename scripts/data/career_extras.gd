class_name CareerExtras
extends RefCounted
## Standalone OTA-safe Career Mode extensions:
## - Academia Juvenil (Cantera) youth prospect generator
## - Clásico / Derby rivalry detector
## - Season Awards (Balón de Oro, Bota de Oro, Guante de Oro, Mejor DT)
## - Automatic backup save before key matches
## - Dynamic Daily Coin Challenges

const DERBY_PAIRS := [
	["barcelona", "emelec"],
	["real madrid", "barcelona"],
	["boca", "river"],
	["peñarol", "nacional"],
	["milan", "inter"],
	["flamengo", "fluminense"],
	["palmeiras", "corinthians"],
	["universitario", "alianza lima"],
	["benfica", "porto"],
	["sporting", "benfica"],
	["galatasaray", "fenerbahçe"],
	["psv", "ajax"],
	["arsenal", "tottenham"],
	["manchester city", "manchester united"],
	["dortmund", "bayern"],
	["millonarios", "nacional"],
	["táchira", "caracas"],
]

const YOUTH_FIRST: Array[String] = ["Mateo", "Lucas", "Thiago", "Nicolás", "Santi", "Leo", "Dylan", "Iker", "Gael", "Bruno", "Enzo", "Martín", "Camilo", "Sebas"]
const YOUTH_LAST: Array[String] = ["Quiñónez", "Mendoza", "Páez", "Valverde", "Salazar", "Rojas", "Gómez", "Silva", "Torres", "Vargas", "Morales", "Castillo"]
const YOUTH_POS: Array[String] = ["DEL", "MED", "DEF", "POR"]


static func is_derby(name_a: String, name_b: String) -> bool:
	var a := name_a.to_lower()
	var b := name_b.to_lower()
	for pair in DERBY_PAIRS:
		var k1 := str(pair[0])
		var k2 := str(pair[1])
		if (a.find(k1) != -1 and b.find(k2) != -1) or (a.find(k2) != -1 and b.find(k1) != -1):
			return true
	return false


static func scout_youth_prospect(seed_num: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_num * 997 + Time.get_ticks_msec()
	var fname := YOUTH_FIRST[rng.randi() % YOUTH_FIRST.size()]
	var lname := YOUTH_LAST[rng.randi() % YOUTH_LAST.size()]
	var pos := YOUTH_POS[rng.randi() % YOUTH_POS.size()]
	var age := rng.randi_range(16, 18)
	var ovr := rng.randi_range(64, 73)
	var pot := rng.randi_range(85, 92)
	return {
		"id": "YTH_%d" % rng.randi_range(1000, 9999),
		"name": "%s %s" % [fname, lname],
		"pos": pos,
		"age": age,
		"ovr": ovr,
		"pot": pot,
		"morale": 88,
		"goals": 0,
		"value": float(pot - 72) * 0.45,
		"contract_type": "permanent",
		"is_youth": true,
		"number": rng.randi_range(30, 49),
	}


static func compute_season_awards(squad: Array, manager_name: String, club_name: String, league_pos: int) -> Dictionary:
	var top_scorer := "Delantero Estelar"
	var top_goals := 0
	var mvp_name := "Estrella del Club"
	var mvp_ovr := 0
	var gk_name := "Arquero Titular"
	for p in squad:
		if typeof(p) != TYPE_DICTIONARY:
			continue
		var g := int(p.get("goals", 0))
		if g >= top_goals:
			top_goals = g
			top_scorer = str(p.get("name", top_scorer))
		var ov := int(p.get("ovr", 70))
		if ov > mvp_ovr:
			mvp_ovr = ov
			mvp_name = str(p.get("name", mvp_name))
		if str(p.get("pos", "")) == "POR":
			gk_name = str(p.get("name", gk_name))
	return {
		"ballon_dor": mvp_name,
		"golden_boot": "%s (%d goles)" % [top_scorer, top_goals],
		"golden_glove": gk_name,
		"best_manager": "%s (%s — #%d)" % [manager_name, club_name, league_pos],
	}


static func backup_career_slot(cm: Node) -> void:
	if cm == null:
		return
	var slot := int(cm.get("active_slot"))
	var src := "user://career_slot_%d.json" % slot
	var dst := "user://career_backup_slot_%d.json" % slot
	if FileAccess.file_exists(src):
		var f := FileAccess.open(src, FileAccess.READ)
		if f != null:
			var txt := f.get_as_text()
			f.close()
			var bf := FileAccess.open(dst, FileAccess.WRITE)
			if bf != null:
				bf.store_string(txt)
				bf.close()
