class_name ExtraLeaguesData
extends RefCounted
## Standalone OTA-updatable database of 8 new real leagues (137 clubs):
## UY (Uruguay), VE (Venezuela), PE (Perú), PT (Portugal),
## RU (Rusia), PL (Polonia), NL (Países Bajos), TR (Turquía).
## Also applies authentic Ecuador LigaPro kit colors and provides
## per-team tactical AI identity profiles (defense, attack, formation).
## Call ensure_registered(GameData) from scene scripts so it works on base APK v1.0.0!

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
			["C.A. Peñarol", "PEN", "#f5c400", "#111111", "#ffffff", 1, 78, "Estadio Campeón del Siglo"],
			["Club Nacional de Football", "NAC", "#0b3c8c", "#d91a2a", "#ffffff", 0, 78, "Gran Parque Central"],
			["Defensor Sporting", "DEF", "#5a2d82", "#ffffff", "#d91a2a", 0, 74, "Estadio Luis Franzini"],
			["Danubio F.C.", "DAN", "#f5f7fa", "#14161a", "#14161a", 3, 73, "Jardines del Hipódromo"],
			["Liverpool F.C.", "LIV", "#12151c", "#0f4c9c", "#ffffff", 1, 75, "Estadio Belvedere"],
			["C.A. Boston River", "BOS", "#c81d25", "#0f6e3a", "#ffffff", 1, 73, "Estadio Campeones Olímpicos"],
			["Montevideo Wanderers", "WAN", "#f5f7fa", "#121417", "#c9a227", 1, 72, "Parque Alfredo Víctor Viera"],
			["Cerro Largo F.C.", "CLG", "#0c3f8a", "#ffffff", "#1e293b", 0, 71, "Estadio Ubilla"],
			["Racing Club de Montevideo", "RAC", "#0c7a3e", "#ffffff", "#111111", 1, 72, "Parque Osvaldo Roberto"],
			["C.A. Progreso", "PRO", "#f2c100", "#c81d25", "#111111", 1, 71, "Parque Paladino"],
			["Club Atlético Cerro", "CER", "#48a9e6", "#f5f7fa", "#143d6b", 1, 70, "Estadio Luis Tróccoli"],
			["C.A. River Plate", "RIV", "#d92128", "#f5f7fa", "#111111", 1, 72, "Parque Saroldi"],
			["C.A. Fénix", "FEN", "#5b2d86", "#f5f7fa", "#c9a227", 0, 70, "Parque Capurro"],
			["Deportivo Maldonado", "MAL", "#c81d25", "#0f6e3a", "#ffffff", 1, 70, "Estadio Domingo Burgueño"],
			["Miramar Misiones", "MIR", "#14161a", "#f5f7fa", "#d91a2a", 1, 69, "Parque Méndez Piana"],
			["Rampla Juniors", "RAM", "#0f7a3d", "#d92128", "#ffffff", 1, 69, "Estadio Olímpico"],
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
			["Deportivo Táchira", "TAC", "#f5c400", "#111111", "#ffffff", 1, 74, "Polideportivo Pueblo Nuevo"],
			["Caracas F.C.", "CAR", "#c81d25", "#14161a", "#f5c400", 0, 73, "Estadio Olímpico de la UCV"],
			["Carabobo F.C.", "CBO", "#6e1d2b", "#f5f7fa", "#c9a227", 0, 73, "Polideportivo Misael Delgado"],
			["Estudiantes de Mérida", "EST", "#f5f7fa", "#d91a2a", "#0f4c9c", 1, 70, "Estadio Metropolitano de Mérida"],
			["Monagas S.C.", "MON", "#102854", "#c81d25", "#f5c400", 1, 71, "Estadio Monumental de Maturín"],
			["Metropolitanos F.C.", "MET", "#4b2369", "#f5f7fa", "#c9a227", 0, 72, "Estadio Olímpico de la UCV"],
			["Deportivo La Guaira", "DLG", "#e86a17", "#1e3a8a", "#ffffff", 0, 72, "Estadio Olímpico de la UCV"],
			["Academia Puerto Cabello", "APC", "#e86a17", "#102e6e", "#ffffff", 0, 71, "Estadio La Bombonerita"],
			["Portuguesa F.C.", "POR", "#c81d25", "#111111", "#ffffff", 1, 70, "Estadio General José A. Páez"],
			["Zamora F.C.", "ZAM", "#f5f7fa", "#121417", "#c9a227", 1, 70, "Estadio Agustín Tovar"],
			["Rayo Zuliano", "RAY", "#0d47a1", "#f5c400", "#ffffff", 1, 69, "Estadio Pachencho Romero"],
			["Angostura F.C.", "ANG", "#11284d", "#f5c400", "#ffffff", 0, 68, "Estadio Ricardo Tulio Maya"],
			["UCV F.C.", "UCV", "#f5c400", "#0b3c8c", "#c81d25", 0, 70, "Estadio Olímpico de la UCV"],
			["Inter de Barinas", "IDB", "#1565c0", "#f5f7fa", "#d91a2a", 1, 68, "Estadio Agustín Tovar"],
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
			["Universitario", "UNI", "#f3e5c3", "#7a1420", "#111111", 0, 77, "Estadio Monumental U"],
			["Alianza Lima", "ALI", "#0b2559", "#f5f7fa", "#c9a227", 1, 76, "Estadio Alejandro Villanueva"],
			["Sporting Cristal", "CRI", "#4db6e5", "#f5f7fa", "#c9a227", 0, 76, "Estadio Alberto Gallardo"],
			["F.B.C. Melgar", "MEL", "#c81d25", "#14161a", "#f5f7fa", 0, 75, "Estadio Monumental de la UNSA"],
			["Cienciano", "CIE", "#d91a2a", "#f5f7fa", "#c9a227", 0, 73, "Estadio Inca Garcilaso"],
			["Cusco F.C.", "CUS", "#14161a", "#d4af37", "#ffffff", 0, 72, "Estadio Inca Garcilaso"],
			["Sport Huancayo", "SHU", "#c81d25", "#0f7a3d", "#ffffff", 0, 72, "Estadio Huancayo"],
			["A.D.T. Tarma", "ADT", "#4db6e5", "#f5f7fa", "#103a8c", 0, 71, "Estadio Unión Tarma"],
			["Atlético Grau", "GRA", "#f5c400", "#c81d25", "#111111", 1, 72, "Estadio Campeones del 36"],
			["Deportivo Garcilaso", "GAR", "#38a3dc", "#f5f7fa", "#111111", 0, 71, "Estadio Inca Garcilaso"],
			["Alianza Atlético", "AAS", "#0b3c8c", "#f5f7fa", "#111111", 0, 70, "Estadio Campeones del 36"],
			["Sport Boys", "SBA", "#f4a7b9", "#14161a", "#ffffff", 0, 70, "Estadio Miguel Grau"],
			["U.T.C. Cajamarca", "UTC", "#c8a96e", "#7a1420", "#111111", 0, 69, "Estadio Héroes de San Ramón"],
			["Los Chankas", "CHK", "#6e261f", "#f5f7fa", "#c9a227", 0, 69, "Estadio Los Chankas"],
			["Comerciantes Unidos", "COM", "#6a1b9a", "#f5c400", "#ffffff", 0, 69, "Estadio Juan Maldonado"],
			["César Vallejo", "UCV", "#102854", "#f36c21", "#f5f7fa", 0, 71, "Estadio Mansiche"],
			["Juan Pablo II", "JP2", "#f5c400", "#0b3c8c", "#f5f7fa", 0, 68, "Estadio de Chongoyape"],
			["Deportivo Moquegua", "MOQ", "#137a3f", "#f5c400", "#f5f7fa", 0, 68, "Estadio 25 de Noviembre"],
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
			["Sporting CP", "SCP", "#008057", "#f5f7fa", "#c9a227", 2, 83, "Estádio José Alvalade"],
			["S.L. Benfica", "SLB", "#e31b23", "#f5f7fa", "#c9a227", 0, 83, "Estádio da Luz"],
			["F.C. Porto", "FCP", "#004e9e", "#f5f7fa", "#c9a227", 1, 82, "Estádio do Dragão"],
			["S.C. Braga", "SCB", "#c81d25", "#f5f7fa", "#c9a227", 0, 79, "Estádio Municipal de Braga"],
			["Vitória S.C.", "VSC", "#f5f7fa", "#14161a", "#c9a227", 0, 77, "Estádio D. Afonso Henriques"],
			["Moreirense F.C.", "MFC", "#0f7a3d", "#f5f7fa", "#111111", 1, 75, "Parque Joaquim de Almeida Freitas"],
			["F.C. Famalicão", "FAM", "#0b2d6b", "#f5f7fa", "#f5c400", 0, 75, "Estádio Municipal de Famalicão"],
			["F.C. Arouca", "ARO", "#f5c400", "#0b3c8c", "#111111", 0, 74, "Estádio Municipal de Arouca"],
			["Gil Vicente F.C.", "GIL", "#d91a2a", "#0b3c8c", "#f5f7fa", 0, 74, "Estádio Cidade de Barcelos"],
			["Rio Ave F.C.", "RIO", "#0c7a3e", "#f5f7fa", "#111111", 1, 74, "Estádio dos Arcos"],
			["Boavista F.C.", "BFC", "#14161a", "#f5f7fa", "#c9a227", 1, 73, "Estádio do Bessa"],
			["G.D. Estoril Praia", "EST", "#f5c400", "#0b3c8c", "#ffffff", 0, 73, "Estádio António Coimbra"],
			["C.D. Santa Clara", "SCL", "#c81d25", "#f5f7fa", "#111111", 0, 74, "Estádio de São Miguel"],
			["S.C. Farense", "FAR", "#14161a", "#f5f7fa", "#0f7a3d", 0, 72, "Estádio de São Luís"],
			["C.F. Estrela da Amadora", "EAM", "#c81d25", "#0f7a3d", "#f5f7fa", 1, 72, "Estádio José Gomes"],
			["C.D. Nacional", "CDN", "#14161a", "#f5f7fa", "#c9a227", 1, 72, "Estádio da Madeira"],
			["Casa Pia A.C.", "CPK", "#14161a", "#f5f7fa", "#c81d25", 0, 73, "Estádio Pina Manique"],
			["AVS Futebol SAD", "AVS", "#d91a2a", "#f5f7fa", "#111111", 0, 71, "Estádio do CD Aves"],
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
			["Zenit St. Petersburg", "ZEN", "#00a0e3", "#f5f7fa", "#003d7a", 0, 81, "Gazprom Arena"],
			["Spartak Moscow", "SPA", "#d91a2a", "#f5f7fa", "#111111", 0, 79, "Lukoil Arena"],
			["CSKA Moscow", "CSK", "#d91a2a", "#0b3c8c", "#f5c400", 1, 79, "VEB Arena"],
			["FC Krasnodar", "KRA", "#0b5e35", "#14161a", "#f5f7fa", 0, 79, "Krasnodar Stadium"],
			["Dynamo Moscow", "DYN", "#0b4ea2", "#f5f7fa", "#c9a227", 0, 78, "VTB Arena"],
			["Lokomotiv Moscow", "LOK", "#c81d25", "#0f7a3d", "#f5f7fa", 0, 78, "RZD Arena"],
			["FC Rostov", "ROS", "#f5c400", "#0b3c8c", "#ffffff", 0, 76, "Rostov Arena"],
			["Rubin Kazan", "RUB", "#7a1428", "#0f7a3d", "#f5f7fa", 0, 75, "Ak Bars Arena"],
			["Krylia Sovetov", "KRY", "#0b5ba8", "#f5f7fa", "#0b2559", 0, 74, "Solidarnost Samara Arena"],
			["Akhmat Grozny", "AKH", "#0f7a3d", "#f5f7fa", "#14161a", 0, 73, "Akhmat Arena"],
			["Pari NN", "PNN", "#0b5ba8", "#48a9e6", "#f5f7fa", 0, 72, "Nizhny Novgorod Stadium"],
			["FC Ural", "URA", "#f36c21", "#14161a", "#f5f7fa", 0, 72, "Ekaterinburg Arena"],
			["Fakel Voronezh", "FAK", "#0b4ea2", "#f5f7fa", "#d91a2a", 0, 71, "Central Profsoyuz Stadium"],
			["FC Orenburg", "ORE", "#0b4ea2", "#f5f7fa", "#111111", 0, 72, "Gazovik Stadium"],
			["FC Sochi", "SOC", "#0b2d6b", "#48a9e6", "#f5c400", 0, 73, "Fisht Olympic Stadium"],
			["Khimki", "KHI", "#c81d25", "#14161a", "#f5f7fa", 1, 71, "Arena Khimki"],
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
			["Jagiellonia Białystok", "JAG", "#f5c400", "#d91a2a", "#111111", 1, 76, "Chorten Arena"],
			["Śląsk Wrocław", "SLA", "#0f7a3d", "#f5f7fa", "#d91a2a", 0, 74, "Tarczyński Arena"],
			["Legia Warszawa", "LEG", "#f5f7fa", "#0f7a3d", "#d91a2a", 3, 77, "Stadion Wojska Polskiego"],
			["Lech Poznań", "LEC", "#0b4ea2", "#f5f7fa", "#c9a227", 0, 77, "Enea Stadion"],
			["Pogoń Szczecin", "POG", "#6e1d2b", "#0b2559", "#f5c400", 1, 75, "Stadion Floriana Krygiera"],
			["Raków Częstochowa", "RAK", "#d91a2a", "#0b3c8c", "#f5f7fa", 0, 76, "Miejski Stadion Piłkarski"],
			["Górnik Zabrze", "GOR", "#f5f7fa", "#0b3c8c", "#d91a2a", 0, 74, "Arena Zabrze"],
			["Widzew Łódź", "WID", "#c81d25", "#f5f7fa", "#111111", 0, 73, "Stadion Widzewa"],
			["Piast Gliwice", "PIA", "#0b4ea2", "#d91a2a", "#f5f7fa", 0, 73, "Stadion im. Piotra Wieczorka"],
			["Zagłębie Lubin", "ZAG", "#f36c21", "#f5f7fa", "#0f7a3d", 0, 73, "KGHM Zagłębie Arena"],
			["KS Cracovia", "CRA", "#d91a2a", "#f5f7fa", "#111111", 1, 74, "Stadion Józefa Piłsudskiego"],
			["Stal Mielec", "STA", "#0b4ea2", "#f5f7fa", "#f5c400", 0, 71, "Stadion Stali Mielec"],
			["Radomiak Radom", "RAD", "#0f7a3d", "#f5f7fa", "#111111", 0, 72, "Stadion im. Braci Czachorów"],
			["Korona Kielce", "KOR", "#f5c400", "#d91a2a", "#111111", 1, 71, "Exbud Arena"],
			["Motor Lublin", "MOT", "#f5c400", "#0b3c8c", "#f5f7fa", 0, 72, "Motor Lublin Arena"],
			["Lechia Gdańsk", "LGD", "#0f7a3d", "#f5f7fa", "#111111", 1, 72, "Polsat Plus Arena"],
			["GKS Katowice", "GKS", "#f5c400", "#14161a", "#0f7a3d", 0, 72, "Arena Katowice"],
			["Puszcza Niepołomice", "PUS", "#c81d25", "#f5f7fa", "#0f7a3d", 0, 70, "Stadion Miejski"],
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
			["PSV Eindhoven", "PSV", "#d91a2a", "#f5f7fa", "#111111", 1, 82, "Philips Stadion"],
			["Feyenoord", "FEY", "#d91a2a", "#f5f7fa", "#14161a", 0, 81, "De Kuip"],
			["Ajax", "AJA", "#f5f7fa", "#d91a2a", "#111111", 0, 81, "Johan Cruyff ArenA"],
			["AZ Alkmaar", "AZA", "#d91a2a", "#f5f7fa", "#111111", 0, 78, "AFAS Stadion"],
			["FC Twente", "TWE", "#c81d25", "#f5f7fa", "#111111", 0, 78, "De Grolsch Veste"],
			["FC Utrecht", "UTR", "#d91a2a", "#f5f7fa", "#111111", 3, 76, "Stadion Galgenwaard"],
			["NEC Nijmegen", "NEC", "#c81d25", "#0f7a3d", "#14161a", 0, 74, "Goffertstadion"],
			["Go Ahead Eagles", "GAE", "#c81d25", "#f5c400", "#111111", 1, 74, "De Adelaarshorst"],
			["Sparta Rotterdam", "SPR", "#d91a2a", "#f5f7fa", "#14161a", 1, 74, "Het Kasteel"],
			["Fortuna Sittard", "FOR", "#f5c400", "#0f7a3d", "#111111", 0, 73, "Fortuna Sittard Stadion"],
			["SC Heerenveen", "HEE", "#0b4ea2", "#f5f7fa", "#d91a2a", 1, 74, "Abe Lenstra Stadion"],
			["PEC Zwolle", "ZWO", "#0b5ba8", "#f5f7fa", "#111111", 2, 72, "MAC³PARK Stadion"],
			["FC Groningen", "GRO", "#0f7a3d", "#f5f7fa", "#111111", 1, 73, "Euroborg"],
			["Willem II", "WIL", "#d91a2a", "#0b3c8c", "#f5f7fa", 1, 72, "Koning Willem II Stadion"],
			["Almere City", "ALM", "#c81d25", "#f5f7fa", "#14161a", 0, 71, "Yanmar Stadion"],
			["Heracles Almelo", "HER", "#14161a", "#f5f7fa", "#111111", 1, 72, "Asito Stadion"],
			["RKC Waalwijk", "RKC", "#f5c400", "#0b4ea2", "#f5f7fa", 0, 71, "Mandemakers Stadion"],
			["NAC Breda", "NAC", "#f5c400", "#14161a", "#f5f7fa", 3, 72, "Rat Verlegh Stadion"],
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
			["Galatasaray", "GAL", "#c81d25", "#f5a800", "#111111", 0, 82, "RAMS Park"],
			["Fenerbahçe", "FEN", "#f5c400", "#0b2559", "#ffffff", 1, 82, "Ülker Stadium"],
			["Beşiktaş JK", "BJK", "#14161a", "#f5f7fa", "#d91a2a", 1, 80, "Tüpraş Stadium"],
			["Trabzonspor", "TRA", "#6e1d35", "#38a3dc", "#f5f7fa", 1, 78, "Papara Park"],
			["Başakşehir", "BAS", "#f36c21", "#0b2559", "#f5f7fa", 0, 76, "Başakşehir Fatih Terim"],
			["Kasımpaşa", "KAS", "#0b3c8c", "#f5f7fa", "#111111", 1, 74, "Recep Tayyip Erdoğan"],
			["Sivasspor", "SIV", "#d91a2a", "#f5f7fa", "#111111", 1, 74, "BG Group 4 Eylül"],
			["Alanyaspor", "ALA", "#f36c21", "#0f7a3d", "#f5f7fa", 1, 74, "Gain Park"],
			["Antalyaspor", "ANT", "#d91a2a", "#f5f7fa", "#111111", 1, 74, "Corendon Airlines Park"],
			["Adana Demirspor", "ADS", "#0b3c8c", "#38a3dc", "#f5f7fa", 1, 72, "Yeni Adana Stadium"],
			["Samsunspor", "SAM", "#d91a2a", "#f5f7fa", "#111111", 0, 75, "Samsun 19 Mayıs"],
			["Kayserispor", "KAY", "#f5c400", "#d91a2a", "#111111", 0, 73, "RHG Enertürk Enerji"],
			["Hatayspor", "HAT", "#6e1d2b", "#f5f7fa", "#0f7a3d", 0, 72, "Mersin Arena"],
			["Konyaspor", "KON", "#0f7a3d", "#f5f7fa", "#111111", 1, 73, "Medaş Konya Büyükşehir"],
			["Gaziantep FK", "GFK", "#c81d25", "#14161a", "#f5f7fa", 0, 73, "Gaziantep Stadium"],
			["Çaykur Rizespor", "RIZ", "#0f7a3d", "#0b3c8c", "#f5f7fa", 1, 73, "Çaykur Didi Stadium"],
			["Eyüpspor", "EYU", "#5b2d86", "#f5c400", "#f5f7fa", 0, 74, "Recep Tayyip Erdoğan"],
			["Göztepe", "GOZ", "#f5c400", "#c81d25", "#111111", 0, 75, "Gürsel Aksel Stadium"],
			["Kocaelispor", "KOC", "#0f7a3d", "#14161a", "#f5f7fa", 1, 73, "Yıldız Entegre Kocaeli"],
		],
	},
]

# Authentic real Ecuador LigaPro Serie A kits (primary, secondary, accent, pattern)
const EC_KIT_OVERRIDES := {
	"Barcelona SC": ["#f5d000", "#111111", "#c81d25", 0],
	"Emelec": ["#0b4ea2", "#f5f7fa", "#58a6ff", 3],
	"LDU Quito": ["#f5f7fa", "#0b2559", "#c9a227", 0],
	"Independiente del Valle": ["#14161a", "#0b3c8c", "#e91e63", 1],
	"El Nacional": ["#d91a2a", "#0b2559", "#f5f7fa", 0],
	"Aucas": ["#f5c400", "#c81d25", "#111111", 2],
	"Deportivo Cuenca": ["#d91a2a", "#14161a", "#f5c400", 0],
	"Universidad Católica": ["#38a3dc", "#f5f7fa", "#0b2559", 0],
	"Delfín SC": ["#f5d000", "#0b4ea2", "#ffffff", 0],
	"Orense SC": ["#0f7a3d", "#f5f7fa", "#f5c400", 0],
	"Macará": ["#48a9e6", "#f5f7fa", "#0b2559", 0],
	"Técnico Universitario": ["#d91a2a", "#f5f7fa", "#111111", 1],
	"Mushuc Runa": ["#0f7a3d", "#f5f7fa", "#d91a2a", 0],
	"Libertad FC": ["#f36c21", "#14161a", "#f5f7fa", 0],
	"Imbabura SC": ["#0b3c8c", "#f5f7fa", "#c81d25", 0],
	"Cumbayá FC": ["#0b2559", "#f5f7fa", "#d91a2a", 0],
	"Manta FC": ["#38a3dc", "#f5f7fa", "#0b2559", 0],
	"Vinotinto FC": ["#6e1d2b", "#f5f7fa", "#c9a227", 0],
}

# Signature real stars for flagship clubs (rest generated realistically from regional names)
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

	# 1. Register all 8 new leagues and their 137 clubs
	for lg_def in EXTRA_LEAGUES:
		var lid := str(lg_def["id"])
		var teams_raw: Array = lg_def["teams"]
		var list_for_lg: Array = []
		for idx in range(teams_raw.size()):
			var e: Array = teams_raw[idx]
			var cid := "%s_%02d" % [lid, idx]
			var club_d := {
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

	# 2. Apply authentic Ecuador LigaPro Serie A kit colors/patterns
	for cid in clubs_dict.keys():
		var c: Dictionary = clubs_dict[cid]
		if str(c.get("league_id", "")) == "EC":
			var cname := str(c.get("name", ""))
			for key in EC_KIT_OVERRIDES.keys():
				if cname.to_lower().find(key.to_lower()) != -1 or key.to_lower().find(cname.to_lower()) != -1:
					var k: Array = EC_KIT_OVERRIDES[key]
					c["primary"] = str(k[0])
					c["secondary"] = str(k[1])
					c["accent"] = str(k[2])
					c["pattern"] = int(k[3])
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

	# Insert known real stars into matching slots first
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
	## Unique tactical AI identity per club/nation driving defensive line height,
	## pressing trigger distance, attacking width, and pass directness in match_3d.
	var h: int = abs(club_id.hash())
	var styles: Array[String] = ["pressing", "possession", "counter", "wing_play", "balanced"]
	var style: String = styles[h % styles.size()]
	var formations: Array[String] = ["4-3-3", "4-2-3-1", "4-4-2", "3-5-2", "5-3-2"]
	var formation: String = formations[(h / 7) % formations.size()]

	# Iconic tactical overrides for famous teams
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

	# Slightly higher defensive confidence for stronger teams
	line_height += clampf(float(club_ovr - 75) * 0.25, -2.5, 3.0)
	return {
		"style": style,
		"formation": formation,
		"line_height": line_height,
		"press_dist": press_dist,
		"width_mult": width_mult,
		"pass_direct": pass_direct,
	}
