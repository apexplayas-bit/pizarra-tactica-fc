class_name ExtraLeaguesData
extends RefCounted
## Standalone OTA-updatable database of 8 new real leagues (137 clubs):
## UY (Uruguay), VE (Venezuela), PE (Perú), PT (Portugal),
## RU (Rusia), PL (Polonia), NL (Países Bajos), TR (Turquía).
## Applies ALL 10 authentic kit sheets (ES, EN, IT, DE, FR, CO, US, AR, BR, EC)
## using player_3d pattern codes: 0=vertical stripes, 1=diagonal sash,
## 2=horizontal chest band, 3=half split, 4=solid w/ trim.
## Also provides per-team tactical AI identity profiles.
## IMPORTANT: Always use typed Array[Dictionary] so GameData.get_league_clubs()
## never fails runtime type checks on Android base APK v1.0.0!

const EXTRA_LEAGUES := [
	{
		"id": "UY", "country": "Uruguay", "name": "Primera División",
		"cup_name": "Copa AUF Uruguay", "cont_name": "CONMEBOL Libertadores",
		"team_count": 16, "structure": "Apertura, Intermedio y Clausura (16 clubes)",
		"rounds": 30, "has_conferences": false, "has_playoffs": true,
		"flag": "res://assets/flags/flag_UY.png",
		"crest": "res://assets/crests/league_UY.png",
		"region": "CONMEBOL",
		"teams": [
			["C.A. Peñarol", "PEN", "#f5c400", "#111111", "#ffffff", 0, 78, "Estadio Campeón del Siglo", "#111111"],
			["Club Nacional de Football", "NAC", "#f5f7fa", "#0b3c8c", "#d91a2a", 4, 78, "Gran Parque Central", "#0b3c8c"],
			["Defensor Sporting", "DEF", "#5a2d82", "#f5f7fa", "#d91a2a", 4, 74, "Estadio Luis Franzini", "#5a2d82"],
			["Danubio F.C.", "DAN", "#f5f7fa", "#14161a", "#14161a", 1, 73, "Jardines del Hipódromo", "#f5f7fa"],
			["Liverpool F.C.", "LIV", "#12151c", "#0f4c9c", "#ffffff", 0, 75, "Estadio Belvedere", "#12151c"],
			["C.A. Boston River", "BOS", "#c81d25", "#0f6e3a", "#ffffff", 0, 73, "Estadio Campeones Olímpicos", "#0f6e3a"],
			["Montevideo Wanderers", "WAN", "#f5f7fa", "#121417", "#c9a227", 0, 72, "Parque Alfredo Víctor Viera", "#121417"],
			["Cerro Largo F.C.", "CLG", "#0c3f8a", "#f5f7fa", "#1e293b", 4, 71, "Estadio Ubilla", "#0c3f8a"],
			["Racing Club de Montevideo", "RAC", "#0c7a3e", "#f5f7fa", "#111111", 0, 72, "Parque Osvaldo Roberto", "#0c7a3e"],
			["C.A. Progreso", "PRO", "#f2c100", "#c81d25", "#111111", 0, 71, "Parque Paladino", "#c81d25"],
			["Club Atlético Cerro", "CER", "#48a9e6", "#f5f7fa", "#143d6b", 0, 70, "Estadio Luis Tróccoli", "#143d6b"],
			["C.A. River Plate", "RIV", "#d92128", "#f5f7fa", "#111111", 0, 72, "Parque Saroldi", "#111111"],
			["C.A. Fénix", "FEN", "#5b2d86", "#f5f7fa", "#c9a227", 3, 70, "Parque Capurro", "#5b2d86"],
			["Deportivo Maldonado", "MAL", "#c81d25", "#0f6e3a", "#ffffff", 0, 70, "Estadio Domingo Burgueño", "#0f6e3a"],
			["Miramar Misiones", "MIR", "#14161a", "#f5f7fa", "#d91a2a", 0, 69, "Parque Méndez Piana", "#14161a"],
			["Rampla Juniors", "RAM", "#0f7a3d", "#d92128", "#ffffff", 0, 69, "Estadio Olímpico", "#0f7a3d"],
		],
	},
	{
		"id": "VE", "country": "Venezuela", "name": "Liga FUTVE",
		"cup_name": "Copa Venezuela", "cont_name": "CONMEBOL Libertadores",
		"team_count": 14, "structure": "Apertura y Clausura (14 clubes)",
		"rounds": 26, "has_conferences": false, "has_playoffs": true,
		"flag": "res://assets/flags/flag_VE.png",
		"crest": "res://assets/crests/intl_lib.png",
		"region": "CONMEBOL",
		"teams": [
			["Deportivo Táchira", "TAC", "#f5c400", "#111111", "#ffffff", 0, 74, "Polideportivo Pueblo Nuevo", "#111111"],
			["Caracas F.C.", "CAR", "#c81d25", "#14161a", "#f5c400", 4, 73, "Estadio Olímpico de la UCV", "#14161a"],
			["Carabobo F.C.", "CBO", "#6e1d2b", "#f5f7fa", "#c9a227", 4, 73, "Polideportivo Misael Delgado", "#6e1d2b"],
			["Estudiantes de Mérida", "EST", "#f5f7fa", "#d91a2a", "#0f4c9c", 0, 70, "Estadio Metropolitano de Mérida", "#d91a2a"],
			["Monagas S.C.", "MON", "#102854", "#c81d25", "#f5c400", 0, 71, "Estadio Monumental de Maturín", "#102854"],
			["Metropolitanos F.C.", "MET", "#4b2369", "#f5f7fa", "#c9a227", 4, 72, "Estadio Olímpico de la UCV", "#4b2369"],
			["Deportivo La Guaira", "DLG", "#e86a17", "#1e3a8a", "#ffffff", 4, 72, "Estadio Olímpico de la UCV", "#1e3a8a"],
			["Academia Puerto Cabello", "APC", "#e86a17", "#102e6e", "#ffffff", 4, 71, "Estadio La Bombonerita", "#102e6e"],
			["Portuguesa F.C.", "POR", "#c81d25", "#111111", "#ffffff", 0, 70, "Estadio General José A. Páez", "#111111"],
			["Zamora F.C.", "ZAM", "#f5f7fa", "#121417", "#c9a227", 0, 70, "Estadio Agustín Tovar", "#121417"],
			["Rayo Zuliano", "RAY", "#0d47a1", "#f5c400", "#ffffff", 0, 69, "Estadio Pachencho Romero", "#0d47a1"],
			["Angostura F.C.", "ANG", "#11284d", "#f5c400", "#ffffff", 4, 68, "Estadio Ricardo Tulio Maya", "#11284d"],
			["UCV F.C.", "UCV", "#f5c400", "#0b3c8c", "#c81d25", 4, 70, "Estadio Olímpico de la UCV", "#0b3c8c"],
			["Inter de Barinas", "IDB", "#1565c0", "#f5f7fa", "#d91a2a", 0, 68, "Estadio Agustín Tovar", "#1565c0"],
		],
	},
	{
		"id": "PE", "country": "Perú", "name": "Liga 1",
		"cup_name": "Copa Bicentenario", "cont_name": "CONMEBOL Libertadores",
		"team_count": 18, "structure": "Apertura y Clausura (18 clubes)",
		"rounds": 34, "has_conferences": false, "has_playoffs": true,
		"flag": "res://assets/flags/flag_PE.png",
		"crest": "res://assets/crests/league_PE.png",
		"region": "CONMEBOL",
		"teams": [
			["Universitario", "UNI", "#f3e5c3", "#7a1420", "#111111", 4, 77, "Estadio Monumental U", "#f3e5c3"],
			["Alianza Lima", "ALI", "#0b2559", "#f5f7fa", "#c9a227", 0, 76, "Estadio Alejandro Villanueva", "#0b2559"],
			["Sporting Cristal", "CRI", "#4db6e5", "#f5f7fa", "#c9a227", 4, 76, "Estadio Alberto Gallardo", "#f5f7fa"],
			["F.B.C. Melgar", "MEL", "#c81d25", "#14161a", "#f5f7fa", 3, 75, "Estadio Monumental de la UNSA", "#14161a"],
			["Cienciano", "CIE", "#d91a2a", "#f5f7fa", "#c9a227", 4, 73, "Estadio Inca Garcilaso", "#d91a2a"],
			["Cusco F.C.", "CUS", "#14161a", "#d4af37", "#ffffff", 4, 72, "Estadio Inca Garcilaso", "#14161a"],
			["Sport Huancayo", "SHU", "#c81d25", "#0f7a3d", "#ffffff", 4, 72, "Estadio Huancayo", "#c81d25"],
			["A.D.T. Tarma", "ADT", "#4db6e5", "#f5f7fa", "#103a8c", 4, 71, "Estadio Unión Tarma", "#4db6e5"],
			["Atlético Grau", "GRA", "#f5c400", "#c81d25", "#111111", 0, 72, "Estadio Campeones del 36", "#c81d25"],
			["Deportivo Garcilaso", "GAR", "#38a3dc", "#f5f7fa", "#111111", 4, 71, "Estadio Inca Garcilaso", "#38a3dc"],
			["Alianza Atlético", "AAS", "#0b3c8c", "#f5f7fa", "#111111", 4, 70, "Estadio Campeones del 36", "#0b3c8c"],
			["Sport Boys", "SBA", "#f4a7b9", "#14161a", "#ffffff", 4, 70, "Estadio Miguel Grau", "#14161a"],
			["U.T.C. Cajamarca", "UTC", "#c8a96e", "#7a1420", "#111111", 4, 69, "Estadio Héroes de San Ramón", "#7a1420"],
			["Los Chankas", "CHK", "#6e261f", "#f5f7fa", "#c9a227", 4, 69, "Estadio Los Chankas", "#6e261f"],
			["Comerciantes Unidos", "COM", "#6a1b9a", "#f5c400", "#ffffff", 4, 69, "Estadio Juan Maldonado", "#6a1b9a"],
			["César Vallejo", "UCV", "#102854", "#f36c21", "#f5f7fa", 4, 71, "Estadio Mansiche", "#102854"],
			["Juan Pablo II", "JP2", "#f5c400", "#0b3c8c", "#f5f7fa", 4, 68, "Estadio de Chongoyape", "#0b3c8c"],
			["Deportivo Moquegua", "MOQ", "#137a3f", "#f5c400", "#f5f7fa", 4, 68, "Estadio 25 de Noviembre", "#137a3f"],
		],
	},
	{
		"id": "PT", "country": "Portugal", "name": "Liga Portugal",
		"cup_name": "Taça de Portugal", "cont_name": "UEFA Champions League",
		"team_count": 18, "structure": "Liga todos contra todos (34 jornadas)",
		"rounds": 34, "has_conferences": false, "has_playoffs": false,
		"flag": "res://assets/flags/flag_PT.png",
		"crest": "res://assets/crests/league_PT.png",
		"region": "UEFA",
		"teams": [
			["Sporting CP", "SCP", "#008057", "#f5f7fa", "#c9a227", 2, 83, "Estádio José Alvalade", "#111111"],
			["S.L. Benfica", "SLB", "#e31b23", "#f5f7fa", "#c9a227", 4, 83, "Estádio da Luz", "#f5f7fa"],
			["F.C. Porto", "FCP", "#004e9e", "#f5f7fa", "#c9a227", 0, 82, "Estádio do Dragão", "#004e9e"],
			["S.C. Braga", "SCB", "#c81d25", "#f5f7fa", "#c9a227", 4, 79, "Estádio Municipal de Braga", "#f5f7fa"],
			["Vitória S.C.", "VSC", "#f5f7fa", "#14161a", "#c9a227", 4, 77, "Estádio D. Afonso Henriques", "#f5f7fa"],
			["Moreirense F.C.", "MFC", "#0f7a3d", "#f5f7fa", "#111111", 0, 75, "Parque Joaquim de Almeida Freitas", "#111111"],
			["F.C. Famalicão", "FAM", "#0b2d6b", "#f5f7fa", "#f5c400", 4, 75, "Estádio Municipal de Famalicão", "#0b2d6b"],
			["F.C. Arouca", "ARO", "#f5c400", "#0b3c8c", "#111111", 4, 74, "Estádio Municipal de Arouca", "#0b3c8c"],
			["Gil Vicente F.C.", "GIL", "#d91a2a", "#0b3c8c", "#f5f7fa", 4, 74, "Estádio Cidade de Barcelos", "#0b3c8c"],
			["Rio Ave F.C.", "RIO", "#0c7a3e", "#f5f7fa", "#111111", 0, 74, "Estádio dos Arcos", "#0c7a3e"],
			["Boavista F.C.", "BFC", "#14161a", "#f5f7fa", "#c9a227", 0, 73, "Estádio do Bessa", "#14161a"],
			["G.D. Estoril Praia", "EST", "#f5c400", "#0b3c8c", "#ffffff", 4, 73, "Estádio António Coimbra", "#0b3c8c"],
			["C.D. Santa Clara", "SCL", "#c81d25", "#f5f7fa", "#111111", 4, 74, "Estádio de São Miguel", "#c81d25"],
			["S.C. Farense", "FAR", "#14161a", "#f5f7fa", "#0f7a3d", 3, 72, "Estádio de São Luís", "#14161a"],
			["C.F. Estrela da Amadora", "EAM", "#c81d25", "#0f7a3d", "#f5f7fa", 0, 72, "Estádio José Gomes", "#c81d25"],
			["C.D. Nacional", "CDN", "#14161a", "#f5f7fa", "#c9a227", 0, 72, "Estádio da Madeira", "#14161a"],
			["Casa Pia A.C.", "CPK", "#14161a", "#f5f7fa", "#c81d25", 4, 73, "Estádio Pina Manique", "#14161a"],
			["AVS Futebol SAD", "AVS", "#d91a2a", "#f5f7fa", "#111111", 4, 71, "Estádio do CD Aves", "#d91a2a"],
		],
	},
	{
		"id": "RU", "country": "Rusia", "name": "Russian Premier League",
		"cup_name": "Copa de Rusia", "cont_name": "UEFA Champions League",
		"team_count": 16, "structure": "Liga todos contra todos (30 jornadas)",
		"rounds": 30, "has_conferences": false, "has_playoffs": false,
		"flag": "res://assets/flags/flag_RU.png",
		"crest": "res://assets/crests/league_RU.png",
		"region": "UEFA",
		"teams": [
			["Zenit St. Petersburg", "ZEN", "#00a0e3", "#f5f7fa", "#003d7a", 4, 81, "Gazprom Arena", "#00a0e3"],
			["Spartak Moscow", "SPA", "#d91a2a", "#f5f7fa", "#111111", 2, 79, "Lukoil Arena", "#f5f7fa"],
			["CSKA Moscow", "CSK", "#d91a2a", "#0b3c8c", "#f5c400", 0, 79, "VEB Arena", "#0b3c8c"],
			["FC Krasnodar", "KRA", "#0b5e35", "#14161a", "#f5f7fa", 4, 79, "Krasnodar Stadium", "#14161a"],
			["Dynamo Moscow", "DYN", "#0b4ea2", "#f5f7fa", "#c9a227", 4, 78, "VTB Arena", "#0b4ea2"],
			["Lokomotiv Moscow", "LOK", "#c81d25", "#0f7a3d", "#f5f7fa", 4, 78, "RZD Arena", "#0f7a3d"],
			["FC Rostov", "ROS", "#f5c400", "#0b3c8c", "#ffffff", 4, 76, "Rostov Arena", "#0b3c8c"],
			["Rubin Kazan", "RUB", "#7a1428", "#0f7a3d", "#f5f7fa", 4, 75, "Ak Bars Arena", "#7a1428"],
			["Krylia Sovetov", "KRY", "#0b5ba8", "#f5f7fa", "#0b2559", 4, 74, "Solidarnost Samara Arena", "#0b5ba8"],
			["Akhmat Grozny", "AKH", "#0f7a3d", "#f5f7fa", "#14161a", 4, 73, "Akhmat Arena", "#0f7a3d"],
			["Pari NN", "PNN", "#0b5ba8", "#48a9e6", "#f5f7fa", 4, 72, "Nizhny Novgorod Stadium", "#0b5ba8"],
			["FC Ural", "URA", "#f36c21", "#14161a", "#f5f7fa", 4, 72, "Ekaterinburg Arena", "#14161a"],
			["Fakel Voronezh", "FAK", "#0b4ea2", "#f5f7fa", "#d91a2a", 4, 71, "Central Profsoyuz Stadium", "#0b4ea2"],
			["FC Orenburg", "ORE", "#0b4ea2", "#f5f7fa", "#111111", 4, 72, "Gazovik Stadium", "#0b4ea2"],
			["FC Sochi", "SOC", "#0b2d6b", "#48a9e6", "#f5c400", 4, 73, "Fisht Olympic Stadium", "#0b2d6b"],
			["Khimki", "KHI", "#c81d25", "#14161a", "#f5f7fa", 0, 71, "Arena Khimki", "#14161a"],
		],
	},
	{
		"id": "PL", "country": "Polonia", "name": "Ekstraklasa",
		"cup_name": "Puchar Polski", "cont_name": "UEFA Europa League",
		"team_count": 18, "structure": "Liga todos contra todos (34 jornadas)",
		"rounds": 34, "has_conferences": false, "has_playoffs": false,
		"flag": "res://assets/flags/flag_PL.png",
		"crest": "res://assets/crests/league_PL.png",
		"region": "UEFA",
		"teams": [
			["Jagiellonia Białystok", "JAG", "#f5c400", "#d91a2a", "#111111", 0, 76, "Chorten Arena", "#d91a2a"],
			["Śląsk Wrocław", "SLA", "#0f7a3d", "#f5f7fa", "#d91a2a", 4, 74, "Tarczyński Arena", "#0f7a3d"],
			["Legia Warszawa", "LEG", "#f5f7fa", "#0f7a3d", "#d91a2a", 1, 77, "Stadion Wojska Polskiego", "#f5f7fa"],
			["Lech Poznań", "LEC", "#0b4ea2", "#f5f7fa", "#c9a227", 4, 77, "Enea Stadion", "#0b4ea2"],
			["Pogoń Szczecin", "POG", "#6e1d2b", "#0b2559", "#f5c400", 0, 75, "Stadion Floriana Krygiera", "#0b2559"],
			["Raków Częstochowa", "RAK", "#d91a2a", "#0b3c8c", "#f5f7fa", 4, 76, "Miejski Stadion Piłkarski", "#0b3c8c"],
			["Górnik Zabrze", "GOR", "#f5f7fa", "#0b3c8c", "#d91a2a", 4, 74, "Arena Zabrze", "#f5f7fa"],
			["Widzew Łódź", "WID", "#c81d25", "#f5f7fa", "#111111", 4, 73, "Stadion Widzewa", "#c81d25"],
			["Piast Gliwice", "PIA", "#0b4ea2", "#d91a2a", "#f5f7fa", 4, 73, "Stadion im. Piotra Wieczorka", "#0b4ea2"],
			["Zagłębie Lubin", "ZAG", "#f36c21", "#f5f7fa", "#0f7a3d", 4, 73, "KGHM Zagłębie Arena", "#14161a"],
			["KS Cracovia", "CRA", "#d91a2a", "#f5f7fa", "#111111", 0, 74, "Stadion Józefa Piłsudskiego", "#f5f7fa"],
			["Stal Mielec", "STA", "#0b4ea2", "#f5f7fa", "#f5c400", 4, 71, "Stadion Stali Mielec", "#0b4ea2"],
			["Radomiak Radom", "RAD", "#0f7a3d", "#f5f7fa", "#111111", 4, 72, "Stadion im. Braci Czachorów", "#0f7a3d"],
			["Korona Kielce", "KOR", "#f5c400", "#d91a2a", "#111111", 0, 71, "Exbud Arena", "#d91a2a"],
			["Motor Lublin", "MOT", "#f5c400", "#0b3c8c", "#f5f7fa", 4, 72, "Motor Lublin Arena", "#0b3c8c"],
			["Lechia Gdańsk", "LGD", "#0f7a3d", "#f5f7fa", "#111111", 0, 72, "Polsat Plus Arena", "#0f7a3d"],
			["GKS Katowice", "GKS", "#f5c400", "#14161a", "#0f7a3d", 4, 72, "Arena Katowice", "#14161a"],
			["Puszcza Niepołomice", "PUS", "#c81d25", "#f5f7fa", "#0f7a3d", 4, 70, "Stadion Miejski", "#c81d25"],
		],
	},
	{
		"id": "NL", "country": "Países Bajos", "name": "Eredivisie",
		"cup_name": "KNVB Beker", "cont_name": "UEFA Champions League",
		"team_count": 18, "structure": "Liga todos contra todos (34 jornadas)",
		"rounds": 34, "has_conferences": false, "has_playoffs": false,
		"flag": "res://assets/flags/flag_NL.png",
		"crest": "res://assets/crests/intl_ucl.png",
		"region": "UEFA",
		"teams": [
			["PSV Eindhoven", "PSV", "#d91a2a", "#f5f7fa", "#111111", 0, 82, "Philips Stadion", "#14161a"],
			["Feyenoord", "FEY", "#d91a2a", "#f5f7fa", "#14161a", 3, 81, "De Kuip", "#14161a"],
			["Ajax", "AJA", "#f5f7fa", "#d91a2a", "#111111", 4, 81, "Johan Cruyff ArenA", "#f5f7fa"],
			["AZ Alkmaar", "AZA", "#d91a2a", "#f5f7fa", "#111111", 4, 78, "AFAS Stadion", "#f5f7fa"],
			["FC Twente", "TWE", "#c81d25", "#f5f7fa", "#111111", 4, 78, "De Grolsch Veste", "#c81d25"],
			["FC Utrecht", "UTR", "#d91a2a", "#f5f7fa", "#111111", 1, 76, "Stadion Galgenwaard", "#f5f7fa"],
			["NEC Nijmegen", "NEC", "#c81d25", "#0f7a3d", "#14161a", 3, 74, "Goffertstadion", "#14161a"],
			["Go Ahead Eagles", "GAE", "#c81d25", "#f5c400", "#111111", 0, 74, "De Adelaarshorst", "#c81d25"],
			["Sparta Rotterdam", "SPR", "#d91a2a", "#f5f7fa", "#14161a", 0, 74, "Het Kasteel", "#14161a"],
			["Fortuna Sittard", "FOR", "#f5c400", "#0f7a3d", "#111111", 4, 73, "Fortuna Sittard Stadion", "#0f7a3d"],
			["SC Heerenveen", "HEE", "#0b4ea2", "#f5f7fa", "#d91a2a", 0, 74, "Abe Lenstra Stadion", "#f5f7fa"],
			["PEC Zwolle", "ZWO", "#0b5ba8", "#f5f7fa", "#111111", 2, 72, "MAC³PARK Stadion", "#f5f7fa"],
			["FC Groningen", "GRO", "#0f7a3d", "#f5f7fa", "#111111", 0, 73, "Euroborg", "#f5f7fa"],
			["Willem II", "WIL", "#d91a2a", "#0b3c8c", "#f5f7fa", 0, 72, "Koning Willem II Stadion", "#f5f7fa"],
			["Almere City", "ALM", "#c81d25", "#f5f7fa", "#14161a", 4, 71, "Yanmar Stadion", "#14161a"],
			["Heracles Almelo", "HER", "#14161a", "#f5f7fa", "#111111", 0, 72, "Asito Stadion", "#14161a"],
			["RKC Waalwijk", "RKC", "#f5c400", "#0b4ea2", "#f5f7fa", 4, 71, "Mandemakers Stadion", "#0b4ea2"],
			["NAC Breda", "NAC", "#f5c400", "#14161a", "#f5f7fa", 1, 72, "Rat Verlegh Stadion", "#14161a"],
		],
	},
	{
		"id": "TR", "country": "Turquía", "name": "Süper Lig",
		"cup_name": "Türkiye Kupası", "cont_name": "UEFA Champions League",
		"team_count": 19, "structure": "Liga todos contra todos (36 jornadas)",
		"rounds": 36, "has_conferences": false, "has_playoffs": false,
		"flag": "res://assets/flags/flag_TR.png",
		"crest": "res://assets/crests/intl_uel.png",
		"region": "UEFA",
		"teams": [
			["Galatasaray", "GAL", "#c81d25", "#f5a800", "#111111", 3, 82, "RAMS Park", "#c81d25"],
			["Fenerbahçe", "FEN", "#f5c400", "#0b2559", "#ffffff", 0, 82, "Ülker Stadium", "#f5f7fa"],
			["Beşiktaş JK", "BJK", "#f5f7fa", "#14161a", "#d91a2a", 4, 80, "Tüpraş Stadium", "#14161a"],
			["Trabzonspor", "TRA", "#6e1d35", "#38a3dc", "#f5f7fa", 0, 78, "Papara Park", "#6e1d35"],
			["Başakşehir", "BAS", "#f36c21", "#0b2559", "#f5f7fa", 4, 76, "Başakşehir Fatih Terim", "#0b2559"],
			["Kasımpaşa", "KAS", "#0b3c8c", "#f5f7fa", "#111111", 0, 74, "Recep Tayyip Erdoğan", "#0b3c8c"],
			["Sivasspor", "SIV", "#d91a2a", "#f5f7fa", "#111111", 0, 74, "BG Group 4 Eylül", "#d91a2a"],
			["Alanyaspor", "ALA", "#f36c21", "#0f7a3d", "#f5f7fa", 0, 74, "Gain Park", "#f36c21"],
			["Antalyaspor", "ANT", "#d91a2a", "#f5f7fa", "#111111", 0, 74, "Corendon Airlines Park", "#d91a2a"],
			["Adana Demirspor", "ADS", "#0b3c8c", "#38a3dc", "#f5f7fa", 0, 72, "Yeni Adana Stadium", "#0b3c8c"],
			["Samsunspor", "SAM", "#d91a2a", "#f5f7fa", "#111111", 4, 75, "Samsun 19 Mayıs", "#f5f7fa"],
			["Kayserispor", "KAY", "#f5c400", "#d91a2a", "#111111", 4, 73, "RHG Enertürk Enerji", "#d91a2a"],
			["Hatayspor", "HAT", "#6e1d2b", "#f5f7fa", "#0f7a3d", 4, 72, "Mersin Arena", "#6e1d2b"],
			["Konyaspor", "KON", "#0f7a3d", "#f5f7fa", "#111111", 0, 73, "Medaş Konya Büyükşehir", "#0f7a3d"],
			["Gaziantep FK", "GFK", "#c81d25", "#14161a", "#f5f7fa", 4, 73, "Gaziantep Stadium", "#14161a"],
			["Çaykur Rizespor", "RIZ", "#0f7a3d", "#0b3c8c", "#f5f7fa", 0, 73, "Çaykur Didi Stadium", "#0b3c8c"],
			["Eyüpspor", "EYU", "#5b2d86", "#f5c400", "#f5f7fa", 4, 74, "Recep Tayyip Erdoğan", "#5b2d86"],
			["Göztepe", "GOZ", "#f5c400", "#c81d25", "#111111", 3, 75, "Gürsel Aksel Stadium", "#c81d25"],
			["Kocaelispor", "KOC", "#0f7a3d", "#14161a", "#f5f7fa", 0, 73, "Yıldız Entegre Kocaeli", "#14161a"],
		],
	},
]

# Authentic real home kits extracted directly from the 10 uploaded kit sheets:
# Format: "match substring": [primary, secondary, accent, pattern(0=stripes,1=sash,2=band,3=half,4=solid), shorts]
const ALL_KIT_OVERRIDES := {
	# === ECUADOR (LigaPro Serie A) ===
	"LDU Quito": ["#f5f7fa", "#d91a2a", "#0b2559", 4, "#f5f7fa"],
	"Barcelona SC": ["#f5d000", "#111111", "#c81d25", 4, "#14161a"],
	"Emelec": ["#0b4ea2", "#b0b7c3", "#f5f7fa", 1, "#0b4ea2"],
	"Independiente del Valle": ["#14161a", "#0b5ba8", "#e91e63", 0, "#14161a"],
	"El Nacional": ["#d91a2a", "#0b2559", "#f5c400", 1, "#d91a2a"],
	"Aucas": ["#f5c400", "#c81d25", "#111111", 4, "#d91a2a"],
	"Delfín": ["#0b4ea2", "#f5c400", "#f5f7fa", 4, "#0b4ea2"],
	"Universidad Católica": ["#6eb8e8", "#f5f7fa", "#0b2559", 4, "#f5f7fa"],
	"Macará": ["#6eb8e8", "#0b2559", "#f5f7fa", 4, "#0b2559"],
	"Técnico Universitario": ["#d91a2a", "#f5f7fa", "#111111", 0, "#f5f7fa"],
	"Deportivo Cuenca": ["#d91a2a", "#14161a", "#f5c400", 4, "#14161a"],
	"Orense": ["#0f7a3d", "#c9a227", "#f5f7fa", 4, "#0f7a3d"],
	"Mushuc Runa": ["#f5f7fa", "#0f7a3d", "#d91a2a", 4, "#0f7a3d"],
	"Libertad": ["#f36c21", "#14161a", "#f5f7fa", 4, "#14161a"],
	"Imbabura": ["#0b4ea2", "#d91a2a", "#f5f7fa", 3, "#0b4ea2"],
	"Cumbayá": ["#16a39a", "#f5f7fa", "#14161a", 4, "#16a39a"],

	# === ESPAÑA (LaLiga) ===
	"Real Madrid": ["#f5f7fa", "#14161a", "#c9a227", 4, "#f5f7fa"],
	"Barcelona": ["#004d98", "#a50044", "#edbb00", 0, "#002b5c"],
	"Atlético de Madrid": ["#d91a2a", "#f5f7fa", "#0b3c8c", 0, "#0b4ea2"],
	"Athletic Club": ["#d91a2a", "#f5f7fa", "#14161a", 0, "#14161a"],
	"Real Sociedad": ["#0067b1", "#f5f7fa", "#0b2559", 0, "#f5f7fa"],
	"Real Betis": ["#0bb363", "#f5f7fa", "#14161a", 0, "#f5f7fa"],
	"Villarreal": ["#ffe114", "#005187", "#005187", 4, "#ffe114"],
	"Valencia": ["#f5f7fa", "#14161a", "#f36c21", 4, "#14161a"],
	"Sevilla": ["#f5f7fa", "#d91a2a", "#14161a", 4, "#f5f7fa"],
	"Girona": ["#d91a2a", "#f5f7fa", "#0b4ea2", 0, "#0b4ea2"],
	"Celta": ["#8ecae6", "#f5f7fa", "#d91a2a", 4, "#f5f7fa"],
	"Osasuna": ["#d91a2a", "#0b2559", "#14161a", 4, "#0b2559"],
	"Getafe": ["#0b4ea2", "#f5f7fa", "#d91a2a", 4, "#0b4ea2"],
	"Alavés": ["#0056a3", "#f5f7fa", "#14161a", 0, "#0056a3"],
	"Rayo Vallecano": ["#f5f7fa", "#d91a2a", "#c9a227", 1, "#f5f7fa"],
	"Mallorca": ["#d91a2a", "#14161a", "#c9a227", 4, "#14161a"],
	"Las Palmas": ["#f5d000", "#0b4ea2", "#f5f7fa", 4, "#0b4ea2"],
	"Espanyol": ["#007fc8", "#f5f7fa", "#d91a2a", 0, "#0b4ea2"],
	"Valladolid": ["#6f2d8c", "#f5f7fa", "#c9a227", 0, "#f5f7fa"],
	"Leganés": ["#0056a3", "#f5f7fa", "#0f7a3d", 0, "#f5f7fa"],

	# === INGLATERRA (Premier League) ===
	"Manchester City": ["#6cabdd", "#f5f7fa", "#1c2c5b", 4, "#f5f7fa"],
	"Arsenal": ["#ef0107", "#f5f7fa", "#063672", 4, "#f5f7fa"],
	"Liverpool": ["#c8102e", "#f5f7fa", "#f6eb61", 4, "#c8102e"],
	"Aston Villa": ["#670e36", "#95bfe5", "#f5f7fa", 4, "#f5f7fa"],
	"Tottenham": ["#f5f7fa", "#132257", "#132257", 4, "#132257"],
	"Chelsea": ["#034694", "#f5f7fa", "#dba111", 4, "#034694"],
	"Newcastle": ["#14161a", "#f5f7fa", "#00b2a9", 0, "#14161a"],
	"Manchester United": ["#da291c", "#f5f7fa", "#14161a", 4, "#f5f7fa"],
	"West Ham": ["#7a263a", "#1bb1e7", "#f3d459", 4, "#f5f7fa"],
	"Brighton": ["#0057b8", "#f5f7fa", "#ffcd00", 0, "#0057b8"],
	"Bournemouth": ["#da291c", "#14161a", "#c9a227", 0, "#14161a"],
	"Crystal Palace": ["#1b458f", "#c4122e", "#f5f7fa", 0, "#1b458f"],
	"Wolverhampton": ["#fdb913", "#14161a", "#f5f7fa", 4, "#14161a"],
	"Fulham": ["#f5f7fa", "#14161a", "#cc0000", 4, "#14161a"],
	"Everton": ["#003399", "#f5f7fa", "#003399", 4, "#f5f7fa"],
	"Brentford": ["#e30613", "#f5f7fa", "#14161a", 0, "#14161a"],
	"Nottingham Forest": ["#dd0000", "#f5f7fa", "#14161a", 4, "#f5f7fa"],
	"Leicester": ["#003090", "#f5f7fa", "#fdbe11", 4, "#f5f7fa"],
	"Ipswich": ["#0044a9", "#f5f7fa", "#d91a2a", 4, "#f5f7fa"],
	"Southampton": ["#d71920", "#f5f7fa", "#14161a", 0, "#14161a"],

	# === ITALIA (Serie A) ===
	"Inter": ["#010e80", "#14161a", "#f5c400", 0, "#14161a"],
	"AC Milan": ["#fb090b", "#14161a", "#f5f7fa", 0, "#14161a"],
	"Juventus": ["#f5f7fa", "#14161a", "#c9a227", 0, "#f5f7fa"],
	"Napoli": ["#12a0d7", "#f5f7fa", "#003c82", 4, "#f5f7fa"],
	"Roma": ["#8e1f2f", "#f0bc42", "#f5f7fa", 4, "#8e1f2f"],
	"Lazio": ["#87d8f7", "#f5f7fa", "#0b2559", 4, "#f5f7fa"],
	"Atalanta": ["#1e71b8", "#14161a", "#f5f7fa", 0, "#14161a"],
	"Fiorentina": ["#482e92", "#f5f7fa", "#c9a227", 4, "#482e92"],
	"Bologna": ["#a21c26", "#1a2f48", "#f5f7fa", 0, "#f5f7fa"],
	"Torino": ["#8a1e03", "#f5f7fa", "#c9a227", 4, "#f5f7fa"],
	"Monza": ["#e30613", "#f5f7fa", "#14161a", 4, "#e30613"],
	"Genoa": ["#9e1b32", "#003057", "#c9a227", 3, "#003057"],
	"Cagliari": ["#a31c24", "#002350", "#f5f7fa", 3, "#002350"],
	"Hellas Verona": ["#0033a0", "#ffdd00", "#f5f7fa", 4, "#0033a0"],
	"Udinese": ["#f5f7fa", "#14161a", "#c9a227", 0, "#14161a"],
	"Empoli": ["#00579c", "#f5f7fa", "#c9a227", 4, "#00579c"],
	"Lecce": ["#f5c400", "#c81d25", "#0b2559", 0, "#0b2559"],
	"Parma": ["#f5f7fa", "#14161a", "#f5c400", 4, "#f5f7fa"],
	"Como": ["#005baa", "#f5f7fa", "#14161a", 4, "#005baa"],
	"Venezia": ["#14161a", "#f36c21", "#0f7a3d", 4, "#14161a"],

	# === ALEMANIA (Bundesliga) ===
	"Bayer Leverkusen": ["#14161a", "#e32221", "#f5f7fa", 4, "#14161a"],
	"Bayern": ["#dc052d", "#f5f7fa", "#0066b2", 4, "#dc052d"],
	"Stuttgart": ["#f5f7fa", "#e32219", "#14161a", 2, "#f5f7fa"],
	"RB Leipzig": ["#f5f7fa", "#dd0741", "#001f47", 4, "#dd0741"],
	"Borussia Dortmund": ["#fde100", "#14161a", "#f5f7fa", 4, "#14161a"],
	"Eintracht Frankfurt": ["#14161a", "#e1000f", "#f5f7fa", 0, "#14161a"],
	"Hoffenheim": ["#1961b5", "#f5f7fa", "#14161a", 4, "#f5f7fa"],
	"Heidenheim": ["#e2001a", "#003087", "#f5f7fa", 0, "#003087"],
	"Werder Bremen": ["#1d9053", "#f5f7fa", "#14161a", 0, "#f5f7fa"],
	"Freiburg": ["#d91a2a", "#14161a", "#f5f7fa", 4, "#d91a2a"],
	"Augsburg": ["#f5f7fa", "#ba3733", "#46714d", 4, "#f5f7fa"],
	"Wolfsburg": ["#65b32e", "#f5f7fa", "#14161a", 3, "#65b32e"],
	"Mönchengladbach": ["#f5f7fa", "#14161a", "#0f7a3d", 4, "#f5f7fa"],
	"Union Berlin": ["#d4011d", "#f5f7fa", "#f5c400", 4, "#d4011d"],
	"Bochum": ["#005ca9", "#f5f7fa", "#14161a", 4, "#0b2559"],
	"Mainz": ["#c3141e", "#f5f7fa", "#14161a", 4, "#f5f7fa"],
	"St. Pauli": ["#624839", "#f5f7fa", "#d91a2a", 4, "#624839"],
	"Holstein Kiel": ["#0066b2", "#f5f7fa", "#d91a2a", 4, "#f5f7fa"],

	# === FRANCIA (Ligue 1) ===
	"Paris Saint-Germain": ["#004170", "#da291c", "#f5f7fa", 4, "#004170"],
	"Marseille": ["#f5f7fa", "#2faee0", "#f5f7fa", 4, "#f5f7fa"],
	"Monaco": ["#e51b24", "#f5f7fa", "#c9a227", 1, "#f5f7fa"],
	"Olympique Lyonnais": ["#f5f7fa", "#da291c", "#14387f", 4, "#f5f7fa"],
	"Lille": ["#e01e13", "#0b2559", "#f5f7fa", 4, "#0b2559"],
	"Lens": ["#f5c400", "#d91a2a", "#14161a", 0, "#d91a2a"],
	"Nice": ["#d91a2a", "#14161a", "#f5f7fa", 0, "#14161a"],
	"Rennes": ["#d91a2a", "#14161a", "#f5f7fa", 4, "#14161a"],
	"Reims": ["#d71920", "#f5f7fa", "#14161a", 4, "#f5f7fa"],
	"Strasbourg": ["#0066b3", "#f5f7fa", "#d91a2a", 4, "#f5f7fa"],
	"Brest": ["#e31b23", "#f5f7fa", "#14161a", 4, "#e31b23"],
	"Nantes": ["#fce500", "#00843d", "#f5f7fa", 4, "#fce500"],
	"Toulouse": ["#663399", "#f5f7fa", "#14161a", 4, "#663399"],
	"Montpellier": ["#002b5c", "#f36c21", "#f5f7fa", 4, "#002b5c"],
	"Auxerre": ["#f5f7fa", "#0055a4", "#f5f7fa", 4, "#f5f7fa"],
	"Saint-Étienne": ["#00994c", "#f5f7fa", "#14161a", 4, "#00994c"],
	"Angers": ["#14161a", "#f5f7fa", "#c9a227", 0, "#14161a"],
	"Le Havre": ["#5cb2e0", "#0b2559", "#f5f7fa", 3, "#0b2559"],

	# === COLOMBIA (Liga BetPlay) ===
	"Millonarios": ["#004ea8", "#f5f7fa", "#c9a227", 4, "#f5f7fa"],
	"Atlético Nacional": ["#00843d", "#f5f7fa", "#14161a", 0, "#f5f7fa"],
	"Junior": ["#d91a2a", "#f5f7fa", "#0b2559", 0, "#0b2559"],
	"Santa Fe": ["#d91a2a", "#f5f7fa", "#14161a", 4, "#f5f7fa"],
	"América de Cali": ["#d91a2a", "#f5f7fa", "#14161a", 4, "#d91a2a"],
	"Independiente Medellín": ["#d91a2a", "#0b2559", "#f5f7fa", 4, "#0b2559"],
	"Deportivo Cali": ["#0f7a3d", "#f5f7fa", "#14161a", 4, "#f5f7fa"],
	"Deportes Tolima": ["#6e1d2b", "#d4af37", "#f5f7fa", 4, "#6e1d2b"],
	"Once Caldas": ["#f5f7fa", "#0f7a3d", "#d91a2a", 4, "#f5f7fa"],
	"Águilas Doradas": ["#d4af37", "#14161a", "#f5f7fa", 4, "#d4af37"],
	"Deportivo Pereira": ["#f5c400", "#d91a2a", "#14161a", 0, "#d91a2a"],
	"La Equidad": ["#0f7a3d", "#f5f7fa", "#14161a", 4, "#0f7a3d"],
	"Bucaramanga": ["#f5d000", "#0f7a3d", "#14161a", 4, "#0f7a3d"],
	"Envigado": ["#f36c21", "#0f7a3d", "#f5f7fa", 4, "#f36c21"],
	"Jaguares": ["#48a9e6", "#f5f7fa", "#f5c400", 4, "#48a9e6"],
	"Alianza": ["#14161a", "#f5c400", "#f5f7fa", 2, "#14161a"],
	"Patriotas": ["#d91a2a", "#0f7a3d", "#14161a", 4, "#14161a"],
	"Boyacá Chicó": ["#f36c21", "#0b4ea2", "#f5f7fa", 4, "#0b4ea2"],
	"Fortaleza CEIF": ["#f5f7fa", "#0b3c8c", "#d91a2a", 4, "#0b2559"],
	"Deportivo Pasto": ["#d91a2a", "#0b3c8c", "#f5f7fa", 4, "#0b3c8c"],

	# === ARGENTINA (Liga Profesional) ===
	"River Plate": ["#f5f7fa", "#d91a2a", "#14161a", 1, "#14161a"],
	"Boca Juniors": ["#0033a0", "#f5c400", "#f5f7fa", 2, "#0033a0"],
	"Racing Club": ["#6eb8e8", "#f5f7fa", "#0b2559", 0, "#0b2559"],
	"Independiente": ["#d91a2a", "#f5f7fa", "#0b2559", 4, "#0b2559"],
	"San Lorenzo": ["#0b2d6b", "#d91a2a", "#f5f7fa", 0, "#0b2d6b"],
	"Vélez Sarsfield": ["#f5f7fa", "#004ea8", "#f5f7fa", 4, "#f5f7fa"],
	"Estudiantes": ["#d91a2a", "#f5f7fa", "#14161a", 0, "#14161a"],
	"Gimnasia": ["#f5f7fa", "#0b2559", "#f5f7fa", 2, "#f5f7fa"],
	"Newell": ["#d91a2a", "#14161a", "#f5f7fa", 3, "#14161a"],
	"Rosario Central": ["#f5c400", "#0b3c8c", "#f5f7fa", 0, "#0b3c8c"],
	"Huracán": ["#f5f7fa", "#d91a2a", "#f5f7fa", 4, "#f5f7fa"],
	"Talleres": ["#0b2559", "#f5f7fa", "#c9a227", 0, "#f5f7fa"],
	"Belgrano": ["#5cb8e6", "#14161a", "#f5f7fa", 4, "#14161a"],
	"Lanús": ["#6e1d2b", "#f5f7fa", "#c9a227", 4, "#6e1d2b"],
	"Banfield": ["#f5f7fa", "#0f7a3d", "#f5f7fa", 1, "#f5f7fa"],
	"Argentinos Juniors": ["#d91a2a", "#f5f7fa", "#0b2559", 1, "#d91a2a"],
	"Defensa y Justicia": ["#f5d000", "#0f7a3d", "#f5f7fa", 4, "#0f7a3d"],
	"Godoy Cruz": ["#0b5ba8", "#f5f7fa", "#14161a", 0, "#0b5ba8"],

	# === BRASIL (Brasileirão) ===
	"Palmeiras": ["#006437", "#f5f7fa", "#c9a227", 4, "#f5f7fa"],
	"Flamengo": ["#c8102e", "#14161a", "#f5f7fa", 2, "#f5f7fa"],
	"Atlético Mineiro": ["#14161a", "#f5f7fa", "#c9a227", 0, "#14161a"],
	"São Paulo": ["#f5f7fa", "#d91a2a", "#14161a", 2, "#f5f7fa"],
	"Fluminense": ["#7a1428", "#0f7a3d", "#f5f7fa", 0, "#f5f7fa"],
	"Botafogo": ["#14161a", "#f5f7fa", "#c9a227", 0, "#14161a"],
	"Grêmio": ["#0d80bf", "#14161a", "#f5f7fa", 0, "#14161a"],
	"Internacional": ["#d91a2a", "#f5f7fa", "#14161a", 4, "#f5f7fa"],
	"Cruzeiro": ["#0055a4", "#f5f7fa", "#c9a227", 4, "#f5f7fa"],
	"Corinthians": ["#f5f7fa", "#14161a", "#c9a227", 4, "#14161a"],
	"Athletico Paranaense": ["#d91a2a", "#14161a", "#f5f7fa", 1, "#14161a"],
	"Bahia": ["#f5f7fa", "#0066b3", "#d91a2a", 2, "#0066b3"],
	"Vasco da Gama": ["#14161a", "#f5f7fa", "#d91a2a", 1, "#14161a"],
	"Fortaleza": ["#0b4ea2", "#d91a2a", "#f5f7fa", 2, "#0b4ea2"],
	"Bragantino": ["#f5f7fa", "#d91a2a", "#f5c400", 4, "#d91a2a"],
	"Cuiabá": ["#006837", "#f5c400", "#f5f7fa", 4, "#006837"],
	"Vitória": ["#d91a2a", "#14161a", "#f5f7fa", 2, "#14161a"],
	"Juventude": ["#0f7a3d", "#f5f7fa", "#14161a", 0, "#0f7a3d"],
	"Criciúma": ["#f5c400", "#14161a", "#f5f7fa", 2, "#14161a"],
	"Atlético Goianiense": ["#d91a2a", "#14161a", "#f5f7fa", 2, "#14161a"],

	# === ESTADOS UNIDOS (MLS) ===
	"Inter Miami": ["#f7b5cd", "#14161a", "#f5f7fa", 4, "#f7b5cd"],
	"Columbus Crew": ["#fce300", "#14161a", "#f5f7fa", 4, "#14161a"],
	"LAFC": ["#14161a", "#c39e6d", "#f5f7fa", 4, "#14161a"],
	"LA Galaxy": ["#f5f7fa", "#00245d", "#ffd200", 1, "#f5f7fa"],
	"Seattle Sounders": ["#5d9741", "#005595", "#f5f7fa", 4, "#005595"],
	"New York City": ["#6cace4", "#041e42", "#f5781e", 4, "#6cace4"],
	"New York Red Bulls": ["#f5f7fa", "#ed1e36", "#ffc800", 4, "#ed1e36"],
	"Atlanta United": ["#80000a", "#14161a", "#a19060", 0, "#14161a"],
	"Cincinnati": ["#003087", "#fe5000", "#f5f7fa", 4, "#003087"],
	"Philadelphia Union": ["#071b2c", "#b19b69", "#58a6ff", 4, "#071b2c"],
	"Nashville": ["#ece83a", "#1f1646", "#f5f7fa", 4, "#ece83a"],
	"Orlando City": ["#633492", "#f5f7fa", "#c9a227", 4, "#633492"],
	"St. Louis": ["#dd004a", "#0b2559", "#f5f7fa", 4, "#0b2559"],
	"Houston Dynamo": ["#ff6b00", "#14161a", "#f5f7fa", 4, "#ff6b00"],
	"Real Salt Lake": ["#b30838", "#013a81", "#f1cb00", 4, "#013a81"],
	"Portland Timbers": ["#00482b", "#d69a00", "#f5f7fa", 4, "#00482b"],
	"Vancouver Whitecaps": ["#f5f7fa", "#00245e", "#9dc2ea", 4, "#00245e"],
	"Minnesota United": ["#5c768d", "#9bc4e2", "#14161a", 4, "#8a99a8"],
}

const STAR_PLAYERS := {
	"UY_00": [["Washington Aguerre", "POR", 1, 75, 31], ["Javier Méndez", "DEF", 23, 75, 29], ["Guzmán Rodríguez", "DEF", 4, 76, 24], ["Maximiliano Olivera", "DEF", 15, 76, 32], ["Damián García", "MED", 5, 77, 21], ["Leonardo Fernández", "MED", 8, 82, 26], ["Maximiliano Silvera", "DEL", 11, 77, 27]],
	"UY_01": [["Luis Mejía", "POR", 12, 76, 33], ["Sebastián Coates", "DEF", 4, 79, 34], ["Diego Polenta", "DEF", 23, 74, 32], ["Christian Oliva", "MED", 19, 76, 28], ["Mauricio Pereyra", "MED", 10, 76, 34], ["Rubén Bentancourt", "DEL", 9, 75, 31], ["Nicolás López", "DEL", 7, 78, 31]],
	"PE_00": [["Sebastián Britos", "POR", 1, 76, 36], ["Aldo Corzo", "DEF", 29, 75, 35], ["Williams Riveros", "DEF", 3, 76, 32], ["Matías Di Benedetto", "DEF", 5, 75, 32], ["Andy Polo", "MED", 24, 77, 30], ["Edison Flores", "DEL", 19, 78, 30], ["Alex Valera", "DEL", 20, 77, 28]],
	"PE_01": [["Ángelo Campos", "POR", 1, 74, 31], ["Carlos Zambrano", "DEF", 5, 77, 35], ["Renzo Garcés", "DEF", 6, 75, 28], ["Catriel Cabellos", "MED", 27, 74, 20], ["Hernán Barcos", "DEL", 9, 76, 40], ["Paolo Guerrero", "DEL", 34, 76, 41]],
	"PE_02": [["Diego Enríquez", "POR", 12, 74, 22], ["Ignácio da Silva", "DEF", 14, 76, 28], ["Yoshimar Yotún", "MED", 19, 77, 34], ["Santiago González", "DEL", 7, 77, 25], ["Martín Cauteruccio", "DEL", 9, 78, 37]],
	"PT_00": [["Franco Israel", "POR", 1, 78, 24], ["Gonçalo Inácio", "DEF", 25, 83, 23], ["Ousmane Diomande", "DEF", 26, 82, 21], ["Morten Hjulmand", "MED", 42, 83, 25], ["Pedro Gonçalves", "MED", 8, 84, 26], ["Francisco Trincão", "DEL", 17, 82, 25], ["Viktor Gyökeres", "DEL", 9, 86, 26]],
	"PT_01": [["Anatoliy Trubin", "POR", 1, 82, 23], ["António Silva", "DEF", 4, 81, 21], ["Nicolás Otamendi", "DEF", 30, 81, 36], ["Fredrik Aursnes", "MED", 8, 81, 29], ["Orkun Kökçü", "MED", 10, 82, 24], ["Ángel Di María", "DEL", 11, 83, 36], ["Vangelis Pavlidis", "DEL", 14, 81, 26]],
	"PT_02": [["Diogo Costa", "POR", 99, 85, 25], ["Alan Varela", "MED", 22, 81, 23], ["Nico González", "MED", 16, 80, 23], ["Pepê", "DEL", 11, 81, 27], ["Galeno", "DEL", 13, 81, 27], ["Samu Aghehowa", "DEL", 9, 80, 20]],
	"NL_00": [["Walter Benítez", "POR", 1, 81, 32], ["Olivier Boscagli", "DEF", 18, 80, 27], ["Jerdy Schouten", "MED", 22, 81, 28], ["Joey Veerman", "MED", 23, 82, 26], ["Malik Tillman", "MED", 7, 80, 22], ["Johan Bakayoko", "DEL", 11, 81, 21], ["Luuk de Jong", "DEL", 9, 82, 34]],
	"NL_01": [["Justin Bijlow", "POR", 1, 79, 27], ["Dávid Hancko", "DEF", 33, 82, 27], ["Quinten Timber", "MED", 8, 81, 23], ["Igor Paixão", "DEL", 14, 79, 24], ["Santiago Giménez", "DEL", 29, 82, 23]],
	"NL_02": [["Remko Pasveer", "POR", 22, 76, 41], ["Jorrel Hato", "DEF", 4, 80, 18], ["Jordan Henderson", "MED", 6, 79, 34], ["Kenneth Taylor", "MED", 8, 79, 22], ["Brian Brobbey", "DEL", 9, 80, 22], ["Steven Berghuis", "DEL", 23, 79, 33]],
	"TR_00": [["Fernando Muslera", "POR", 1, 81, 38], ["Davinson Sánchez", "DEF", 6, 81, 28], ["Lucas Torreira", "MED", 34, 82, 28], ["Gabriel Sara", "MED", 20, 80, 25], ["Dries Mertens", "MED", 10, 80, 37], ["Barış Alper Yılmaz", "DEL", 53, 80, 24], ["Victor Osimhen", "DEL", 45, 87, 26]],
	"TR_01": [["Dominik Livaković", "POR", 40, 81, 30], ["Çağlar Söyüncü", "DEF", 4, 79, 28], ["Fred", "MED", 35, 81, 31], ["Sebastian Szymański", "MED", 53, 80, 25], ["Dušan Tadić", "DEL", 10, 81, 36], ["Youssef En-Nesyri", "DEL", 19, 81, 27], ["Edin Džeko", "DEL", 9, 81, 38]],
	"TR_02": [["Mert Günok", "POR", 34, 79, 35], ["Gedson Fernandes", "MED", 83, 80, 26], ["Rafa Silva", "MED", 27, 82, 31], ["Ciro Immobile", "DEL", 17, 81, 34]],
	"RU_00": [["Evgeny Latyshonok", "POR", 1, 77, 26], ["Nino", "DEF", 27, 79, 27], ["Wilmar Barrios", "MED", 5, 80, 31], ["Wendel", "MED", 8, 82, 27], ["Claudinho", "MED", 11, 81, 27], ["Mateo Cassierra", "DEL", 30, 79, 27]],
	"PL_02": [["Kacper Tobiasz", "POR", 1, 74, 22], ["Rafał Augustyniak", "DEF", 8, 74, 31], ["Bartosz Kapustka", "MED", 67, 75, 28], ["Luquinhas", "MED", 82, 76, 28], ["Marc Gual", "DEL", 28, 76, 28]],
	"VE_00": [["Jesús Camargo", "POR", 1, 72, 26], ["Pablo Camacho", "DEF", 2, 71, 34], ["Maurice Cova", "MED", 15, 75, 32], ["Bryan Castillo", "DEL", 9, 72, 23]],
}

const REGION_NAMES := {
	"CONMEBOL": {
		"first": ["Diego", "Mateo", "Lucas", "Sebastián", "Santiago", "Nicolás", "Martín", "Agustín", "Facundo", "Rodrigo", "Carlos", "Luis", "Andrés", "Gabriel", "Juan"],
		"last": ["Gómez", "Rodríguez", "González", "Fernández", "López", "Martínez", "Pérez", "Sánchez", "Romero", "Torres", "Díaz", "Silva", "Rojas", "Mendoza", "Vargas"],
	},
	"UEFA": {
		"first": ["Lucas", "Tomas", "Viktor", "Marco", "Stefan", "Jakub", "Lukas", "Nikola", "Emre", "Burak", "Pedro", "Tiago", "Daan", "Bram", "Artem"],
		"last": ["Silva", "Santos", "Ferreira", "De Vries", "Bakker", "Kowalski", "Nowak", "Yılmaz", "Demir", "Kaya", "Smirnov", "Petrov", "Ivanov", "Visser", "Costa"],
	},
}


static func ensure_registered(gd: Node) -> void:
	if gd == null:
		return
	var clubs_dict: Dictionary = gd.get("clubs")
	var by_lg: Dictionary = gd.get("clubs_by_league")
	var leagues_arr: Array = gd.get("leagues")
	if clubs_dict == null or by_lg == null or leagues_arr == null:
		return

	# 1. Register all 8 new leagues and their 137 clubs using TYPED Array[Dictionary]!
	for lg_def in EXTRA_LEAGUES:
		var lid := str(lg_def["id"])
		var teams_raw: Array = lg_def["teams"]
		var list_for_lg: Array[Dictionary] = []
		for idx in range(teams_raw.size()):
			var e: Array = teams_raw[idx]
			var cid := "%s_%02d" % [lid, idx]
			var club_d: Dictionary = {
				"id": cid,
				"name": str(e[0]),
				"short": str(e[1]),
				"primary": str(e[2]),
				"secondary": str(e[3]),
				"accent": str(e[4]),
				"shape": idx % 4,
				"pattern": int(e[5]),
				"emblem": 1,
				"league_id": lid,
				"league_name": str(lg_def["name"]),
				"country": str(lg_def["country"]),
				"flag": str(lg_def["flag"]),
				"region": str(lg_def["region"]),
				"confederation": str(lg_def["region"]),
				"continental_comp": str(lg_def["cont_name"]),
				"conference": str(lg_def["region"]),
				"ovr": int(e[6]),
				"budget": float(int(e[6]) - 60) * 1.4,
				"is_national": false,
				"stadium": str(e[7]),
				"shorts": str(e[8]) if e.size() > 8 else str(e[3]),
			}
			clubs_dict[cid] = club_d
			list_for_lg.append(club_d)
		by_lg[lid] = list_for_lg

		var has_lg := false
		for existing in leagues_arr:
			if typeof(existing) == TYPE_DICTIONARY and str(existing.get("id", "")) == lid:
				has_lg = true
				break
		if not has_lg:
			leagues_arr.append({
				"id": lid,
				"country": str(lg_def["country"]),
				"name": str(lg_def["name"]),
				"cup_name": str(lg_def["cup_name"]),
				"cont_name": str(lg_def["cont_name"]),
				"team_count": int(lg_def["team_count"]),
				"structure": str(lg_def["structure"]),
				"rounds": int(lg_def["rounds"]),
				"has_conferences": bool(lg_def["has_conferences"]),
				"has_playoffs": bool(lg_def["has_playoffs"]),
				"flag": str(lg_def["flag"]),
				"crest": str(lg_def["crest"]),
				"region": str(lg_def["region"]),
			})

	# 2. Apply ALL 10 authentic kit sheets (ES, EN, IT, DE, FR, CO, US, AR, BR, EC)
	var sorted_keys: Array[String] = []
	for k in ALL_KIT_OVERRIDES.keys():
		sorted_keys.append(str(k))
	sorted_keys.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())

	for cid in clubs_dict.keys():
		var c: Dictionary = clubs_dict[cid]
		var cname := str(c.get("name", "")).to_lower()
		for key in sorted_keys:
			var kl := key.to_lower()
			if kl == "inter" and cname.find("miami") != -1:
				continue
			if kl == "inter" and cname.find("barinas") != -1:
				continue
			if kl == "inter" and cname.find("internacional") != -1:
				continue
			if kl == "junior" and (cname.find("boca") != -1 or cname.find("argentinos") != -1 or cname.find("rampla") != -1):
				continue
			if cname.find(kl) != -1:
				var k: Array = ALL_KIT_OVERRIDES[key]
				c["primary"] = str(k[0])
				c["secondary"] = str(k[1])
				c["accent"] = str(k[2])
				c["pattern"] = int(k[3])
				if k.size() > 4:
					c["shorts"] = str(k[4])
				break


static func is_extra_club(club_id: String) -> bool:
	for lid in ["UY", "VE", "PE", "PT", "RU", "PL", "NL", "TR"]:
		if club_id.begins_with(lid + "_"):
			return true
	return false


static func get_league_logo_path(league_id: String) -> String:
	var p := "res://assets/crests/league_%s.png" % league_id
	if ResourceLoader.exists(p):
		return p
	for lg_def in EXTRA_LEAGUES:
		if str(lg_def["id"]) == league_id:
			return str(lg_def["crest"])
	return ""


static func make_league_logo(league_id: String, px_size: int = 28) -> Control:
	var p := get_league_logo_path(league_id)
	var holder := PanelContainer.new()
	holder.custom_minimum_size = Vector2(px_size, px_size)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.95, 0.97, 1.0, 0.95)
	sb.corner_radius_top_left = 6
	sb.corner_radius_top_right = 6
	sb.corner_radius_bottom_left = 6
	sb.corner_radius_bottom_right = 6
	sb.content_margin_left = 2
	sb.content_margin_right = 2
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	holder.add_theme_stylebox_override("panel", sb)
	if not p.is_empty() and ResourceLoader.exists(p):
		var tex := load(p) as Texture2D
		if tex != null:
			var tr := TextureRect.new()
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			holder.add_child(tr)
	return holder


static func build_squad(club: Dictionary) -> Array[Dictionary]:
	var cid := str(club.get("id", ""))
	var ovr := int(club.get("ovr", 73))
	var region := str(club.get("region", "UEFA"))
	var pool: Dictionary = REGION_NAMES.get(region, REGION_NAMES["UEFA"])
	var fnames: Array = pool["first"]
	var lnames: Array = pool["last"]
	var stars: Array = STAR_PLAYERS.get(cid, [])

	var rng := RandomNumberGenerator.new()
	rng.seed = cid.hash() + 2026

	var pos_slots: Array[String] = [
		"POR", "DEF", "DEF", "DEF", "DEF",
		"MED", "MED", "MED",
		"DEL", "DEL", "DEL",
		"POR", "DEF", "MED", "DEL", "DEL"
	]
	var used_nums: Dictionary = {}
	var out: Array[Dictionary] = []

	var filled_slots: Dictionary = {}
	for st in stars:
		var spos := str(st[1])
		for si in range(pos_slots.size()):
			if not filled_slots.has(si) and pos_slots[si] == spos:
				var num := int(st[2])
				used_nums[num] = true
				filled_slots[si] = _make_player(str(st[0]), spos, num, int(st[3]), int(st[4]))
				break

	for si in range(pos_slots.size()):
		if filled_slots.has(si):
			out.append(filled_slots[si])
		else:
			var ppos := pos_slots[si]
			var pname := "%s %s" % [str(fnames[rng.randi() % fnames.size()]), str(lnames[rng.randi() % lnames.size()])]
			var pnum := rng.randi_range(1, 39)
			if ppos == "POR" and si == 0:
				pnum = 1
			while used_nums.has(pnum):
				pnum = (pnum % 98) + 1
			used_nums[pnum] = true
			var delta := rng.randi_range(-3, 2)
			if si >= 11:
				delta -= 3
			var povr := clampi(ovr + delta, 60, 88)
			var page := rng.randi_range(19, 32)
			out.append(_make_player(pname, ppos, pnum, povr, page))
	return out


static func _make_player(pname: String, pos: String, num: int, ovr: int, age: int) -> Dictionary:
	var spd := ovr + (4 if pos == "DEL" else (2 if pos == "MED" else (-4 if pos == "POR" else -1)))
	var sho := ovr + (5 if pos == "DEL" else (-2 if pos == "DEF" else (-12 if pos == "POR" else 1)))
	var pas := ovr + (4 if pos == "MED" else (1 if pos == "DEL" else -2))
	var def_s := ovr + (6 if pos == "DEF" else (1 if pos == "MED" else -10))
	return {
		"name": pname,
		"pos": pos,
		"number": num,
		"ovr": ovr,
		"age": age,
		"pace": clampi(spd, 45, 97),
		"shooting": clampi(sho, 35, 97),
		"passing": clampi(pas, 45, 97),
		"defending": clampi(def_s, 35, 97),
		"stamina": clampi(ovr + 3, 62, 95),
		"value": float(max(1, ovr - 58)) * 1.1,
	}


static func get_club_tactics(club_id: String, club_ovr: int = 75) -> Dictionary:
	var h: int = abs(club_id.hash())
	var styles: Array[String] = ["pressing", "possession", "counter", "wing_play", "balanced"]
	var style: String = styles[h % styles.size()]
	var formations: Array[String] = ["4-3-3", "4-2-3-1", "4-4-2", "3-5-2", "5-3-2"]
	var formation: String = formations[(h / 7) % formations.size()]

	if club_id in ["ES_00", "ES_01", "NL_02", "NT_05", "EN_01", "DE_00"]:
		style = "possession"
	elif club_id in ["PT_00", "EN_00", "DE_01", "TR_00", "NT_07", "NT_01"]:
		style = "pressing"
	elif club_id in ["IT_01", "ES_02", "NT_04", "NT_15", "UY_00"]:
		style = "counter"
	elif club_id in ["PT_01", "NL_00", "BR_00", "NT_02", "NT_00"]:
		style = "wing_play"

	var line_height := 0.0
	var press_dist := 11.5
	var width_mult := 1.0
	var pass_direct := 0.5
	match style:
		"pressing":
			line_height = 5.5
			press_dist = 15.5
			width_mult = 1.06
			pass_direct = 0.65
		"possession":
			line_height = 3.5
			press_dist = 12.5
			width_mult = 1.12
			pass_direct = 0.30
		"counter":
			line_height = -4.5
			press_dist = 9.0
			width_mult = 0.94
			pass_direct = 0.85
		"wing_play":
			line_height = 2.0
			press_dist = 12.0
			width_mult = 1.24
			pass_direct = 0.58
		_:
			line_height = 0.5
			press_dist = 11.5
			width_mult = 1.0
			pass_direct = 0.50

	line_height += clampf(float(club_ovr - 75) * 0.25, -2.5, 3.0)
	return {
		"style": style,
		"formation": formation,
		"line_height": line_height,
		"press_dist": press_dist,
		"width_mult": width_mult,
		"pass_direct": pass_direct,
	}
