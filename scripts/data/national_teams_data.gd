class_name NationalTeamsData
extends RefCounted
## Standalone OTA-updatable database of 16 National Teams with real flags,
## confederations, continental cups, stadiums, and authentic 16-player squads.
## Call ensure_registered(GameData) from scene scripts so it works even on base APK v1.0.0!

const TEAMS := [
	["Ecuador", "ECU", "#f2c12e", "#103a8c", "#d41e2a", "res://assets/flags/flag_EC.png", "CONMEBOL", "Copa América", 81, "Estadio Rodrigo Paz Delgado (Quito)"],
	["Argentina", "ARG", "#74acdf", "#ffffff", "#f2c12e", "res://assets/flags/flag_AR.png", "CONMEBOL", "Copa América", 87, "Estadio Monumental (Buenos Aires)"],
	["Brasil", "BRA", "#ffdf00", "#009c3b", "#002776", "res://assets/flags/flag_BR.png", "CONMEBOL", "Copa América", 86, "Estádio do Maracanã (Río)"],
	["Colombia", "COL", "#fcd116", "#003893", "#ce1126", "res://assets/flags/flag_CO.png", "CONMEBOL", "Copa América", 82, "Estadio Metropolitano (Barranquilla)"],
	["Uruguay", "URU", "#6cb4e8", "#181a20", "#f2c12e", "res://assets/flags/flag_UY.png", "CONMEBOL", "Copa América", 83, "Estadio Centenario (Montevideo)"],
	["España", "ESP", "#c60b1e", "#ffc400", "#113a8c", "res://assets/flags/flag_ES.png", "UEFA", "Eurocopa", 86, "Estadio Santiago Bernabéu (Madrid)"],
	["Inglaterra", "ENG", "#f5f7fa", "#0f2c6b", "#cf142b", "res://assets/flags/flag_EN.png", "UEFA", "Eurocopa", 86, "Wembley Stadium (Londres)"],
	["Francia", "FRA", "#0d2c6c", "#f5f7fa", "#ef4135", "res://assets/flags/flag_FR.png", "UEFA", "Eurocopa", 87, "Stade de France (París)"],
	["Alemania", "GER", "#f5f7fa", "#14161a", "#d41a28", "res://assets/flags/flag_DE.png", "UEFA", "Eurocopa", 85, "Allianz Arena (Múnich)"],
	["Italia", "ITA", "#0066cc", "#f5f7fa", "#009246", "res://assets/flags/flag_IT.png", "UEFA", "Eurocopa", 84, "Stadio Olimpico (Roma)"],
	["Portugal", "POR", "#da291c", "#006633", "#ffcc00", "res://assets/flags/flag_PT.png", "UEFA", "Eurocopa", 85, "Estádio da Luz (Lisboa)"],
	["Países Bajos", "NED", "#f36c21", "#f5f7fa", "#21468b", "res://assets/flags/flag_NL.png", "UEFA", "Eurocopa", 84, "Johan Cruyff ArenA (Ámsterdam)"],
	["Estados Unidos", "USA", "#f5f7fa", "#0a3161", "#b31942", "res://assets/flags/flag_US.png", "CONCACAF", "Copa Oro", 80, "MetLife Stadium (Nueva York)"],
	["México", "MEX", "#006847", "#f5f7fa", "#ce1126", "res://assets/flags/flag_MX.png", "CONCACAF", "Copa Oro", 79, "Estadio Azteca (CDMX)"],
	["Japón", "JPN", "#0a2a66", "#f5f7fa", "#bc002d", "res://assets/flags/flag_JP.png", "AFC", "Copa Asiática", 80, "Japan National Stadium (Tokio)"],
	["Marruecos", "MAR", "#c1272d", "#006233", "#f5f7fa", "res://assets/flags/flag_MA.png", "CAF", "Copa Africana", 81, "Stade Mohammed V (Casablanca)"],
	["Chile", "CHI", "#d52b1e", "#0039a6", "#f5f7fa", "res://assets/flags/flag_CL.png", "CONMEBOL", "Copa América", 77, "Estadio Nacional (Santiago)"],
	["Perú", "PER", "#f5f7fa", "#d91023", "#d91023", "res://assets/flags/flag_PE.png", "CONMEBOL", "Copa América", 76, "Estadio Nacional (Lima)"],
	["Paraguay", "PAR", "#d52b1e", "#0038a8", "#f5f7fa", "res://assets/flags/flag_PY.png", "CONMEBOL", "Copa América", 78, "Defensores del Chaco (Asunción)"],
	["Bolivia", "BOL", "#007934", "#f9e300", "#d52b1e", "res://assets/flags/flag_BO.png", "CONMEBOL", "Copa América", 73, "Estadio Hernando Siles (La Paz)"],
	["Venezuela", "VEN", "#6e1d2b", "#f5c400", "#f5f7fa", "res://assets/flags/flag_VE.png", "CONMEBOL", "Copa América", 76, "Estadio Monumental (Maturín)"],
	["Bélgica", "BEL", "#e31b23", "#111111", "#fdda24", "res://assets/flags/flag_BE.png", "UEFA", "Eurocopa", 83, "King Baudouin Stadium (Bruselas)"],
	["Croacia", "CRO", "#f5f7fa", "#e31b23", "#0b3c8c", "res://assets/flags/flag_HR.png", "UEFA", "Eurocopa", 82, "Stadion Maksimir (Zagreb)"],
	["Senegal", "SEN", "#00853f", "#fdef42", "#e31b23", "res://assets/flags/flag_SN.png", "CAF", "Copa Africana", 80, "Stade Abdoulaye Wade (Dakar)"],
	["Corea del Sur", "KOR", "#cd2e3a", "#0047a0", "#f5f7fa", "res://assets/flags/flag_KR.png", "AFC", "Copa Asiática", 79, "Seoul World Cup Stadium (Seúl)"],
]

const SQUADS := {
	"NT_00": [["Hernán Galíndez", "POR", 1, 79, 37], ["Ángelo Preciado", "DEF", 17, 79, 26], ["Willian Pacho", "DEF", 6, 84, 23], ["Piero Hincapié", "DEF", 3, 83, 23], ["Pervis Estupiñán", "DEF", 7, 83, 27], ["Moisés Caicedo", "MED", 23, 86, 23], ["Alan Franco", "MED", 21, 79, 26], ["Kendry Páez", "MED", 16, 78, 18], ["Jeremy Sarmiento", "MED", 10, 78, 22], ["Gonzalo Plata", "DEL", 19, 80, 24], ["Enner Valencia", "DEL", 13, 82, 35], ["Moisés Ramírez", "POR", 12, 76, 24], ["Félix Torres", "DEF", 2, 79, 28], ["Carlos Gruezo", "MED", 8, 77, 29], ["Kevin Rodríguez", "DEL", 11, 77, 24], ["John Yeboah", "DEL", 15, 77, 24]],
	"NT_01": [["Emiliano Martínez", "POR", 23, 88, 32], ["Nahuel Molina", "DEF", 26, 83, 26], ["Cristian Romero", "DEF", 13, 87, 26], ["Lisandro Martínez", "DEF", 25, 85, 27], ["Nicolás Tagliafico", "DEF", 3, 82, 32], ["Rodrigo De Paul", "MED", 7, 85, 30], ["Enzo Fernández", "MED", 24, 84, 24], ["Alexis Mac Allister", "MED", 20, 86, 26], ["Lionel Messi", "DEL", 10, 90, 37], ["Julián Álvarez", "DEL", 9, 85, 25], ["Lautaro Martínez", "DEL", 22, 88, 27], ["Gerónimo Rulli", "POR", 12, 80, 32], ["Nicolás Otamendi", "DEF", 19, 82, 36], ["Leandro Paredes", "MED", 5, 81, 30], ["Alejandro Garnacho", "DEL", 17, 81, 20], ["Nicolás González", "DEL", 15, 81, 26]],
	"NT_02": [["Alisson Becker", "POR", 1, 88, 32], ["Danilo", "DEF", 2, 81, 33], ["Marquinhos", "DEF", 4, 87, 30], ["Gabriel Magalhães", "DEF", 14, 86, 27], ["Guilherme Arana", "DEF", 16, 80, 27], ["Bruno Guimarães", "MED", 5, 86, 27], ["Lucas Paquetá", "MED", 8, 84, 27], ["Rodrygo", "DEL", 10, 86, 24], ["Raphinha", "DEL", 11, 86, 28], ["Vinícius Jr.", "DEL", 7, 90, 24], ["Endrick", "DEL", 9, 80, 18], ["Ederson", "POR", 23, 87, 31], ["Éder Militão", "DEF", 3, 86, 27], ["Casemiro", "MED", 18, 83, 32], ["Savinho", "DEL", 20, 82, 20], ["Gabriel Martinelli", "DEL", 22, 83, 23]],
	"NT_03": [["Camilo Vargas", "POR", 12, 80, 35], ["Daniel Muñoz", "DEF", 21, 82, 28], ["Dávinson Sánchez", "DEF", 23, 82, 28], ["Jhon Lucumí", "DEF", 3, 81, 26], ["Johan Mojica", "DEF", 17, 79, 32], ["Jefferson Lerma", "MED", 16, 81, 30], ["Richard Ríos", "MED", 6, 80, 24], ["James Rodríguez", "MED", 10, 83, 33], ["Jhon Arias", "MED", 11, 82, 27], ["Luis Díaz", "DEL", 7, 86, 28], ["Jhon Córdoba", "DEL", 24, 80, 31], ["David Ospina", "POR", 1, 77, 36], ["Yerry Mina", "DEF", 13, 79, 30], ["Juan F. Quintero", "MED", 20, 80, 31], ["Jhon Durán", "DEL", 9, 80, 21], ["Rafael Santos Borré", "DEL", 19, 78, 29]],
	"NT_04": [["Sergio Rochet", "POR", 1, 81, 31], ["Nahitan Nández", "DEF", 8, 80, 29], ["Ronald Araújo", "DEF", 4, 86, 25], ["José M. Giménez", "DEF", 2, 84, 30], ["Mathías Olivera", "DEF", 16, 81, 27], ["Manuel Ugarte", "MED", 5, 82, 23], ["Federico Valverde", "MED", 15, 89, 26], ["Nicolás De la Cruz", "MED", 7, 82, 27], ["Facundo Pellistri", "DEL", 11, 79, 23], ["Maximiliano Araújo", "DEL", 20, 79, 24], ["Darwin Núñez", "DEL", 9, 83, 25], ["Santiago Mele", "POR", 23, 77, 27], ["Sebastián Cáceres", "DEF", 3, 79, 25], ["Rodrigo Bentancur", "MED", 6, 82, 27], ["Giorgian De Arrascaeta", "MED", 10, 83, 30], ["Brian Rodríguez", "DEL", 17, 78, 24]],
	"NT_05": [["Unai Simón", "POR", 23, 84, 27], ["Dani Carvajal", "DEF", 2, 86, 33], ["Robin Le Normand", "DEF", 3, 83, 28], ["Aymeric Laporte", "DEF", 14, 84, 30], ["Marc Cucurella", "DEF", 24, 83, 26], ["Rodri", "MED", 16, 91, 28], ["Fabián Ruiz", "MED", 8, 85, 28], ["Pedri", "MED", 20, 87, 22], ["Nico Williams", "DEL", 17, 86, 22], ["Lamine Yamal", "DEL", 19, 85, 17], ["Álvaro Morata", "DEL", 7, 83, 32], ["David Raya", "POR", 1, 84, 29], ["Pau Cubarsí", "DEF", 5, 80, 18], ["Gavi", "MED", 6, 84, 20], ["Dani Olmo", "MED", 10, 85, 26], ["Mikel Oyarzabal", "DEL", 21, 82, 27]],
	"NT_06": [["Jordan Pickford", "POR", 1, 83, 30], ["Kyle Walker", "DEF", 2, 84, 34], ["John Stones", "DEF", 5, 85, 30], ["Marc Guéhi", "DEF", 6, 82, 24], ["Luke Shaw", "DEF", 3, 82, 29], ["Declan Rice", "MED", 4, 87, 26], ["Jude Bellingham", "MED", 10, 90, 21], ["Cole Palmer", "MED", 24, 86, 22], ["Phil Foden", "DEL", 11, 88, 24], ["Bukayo Saka", "DEL", 7, 87, 23], ["Harry Kane", "DEL", 9, 90, 31], ["Aaron Ramsdale", "POR", 13, 80, 26], ["Trent Alexander-Arnold", "DEF", 8, 86, 26], ["Kobbie Mainoo", "MED", 26, 80, 19], ["Anthony Gordon", "DEL", 18, 82, 23], ["Ollie Watkins", "DEL", 19, 84, 29]],
	"NT_07": [["Mike Maignan", "POR", 16, 87, 29], ["Jules Koundé", "DEF", 5, 85, 26], ["Dayot Upamecano", "DEF", 4, 84, 26], ["William Saliba", "DEF", 17, 87, 23], ["Theo Hernández", "DEF", 22, 86, 27], ["Aurélien Tchouaméni", "MED", 8, 86, 24], ["Eduardo Camavinga", "MED", 6, 85, 22], ["Antoine Griezmann", "MED", 7, 86, 33], ["Ousmane Dembélé", "DEL", 11, 86, 27], ["Bradley Barcola", "DEL", 20, 83, 22], ["Kylian Mbappé", "DEL", 10, 91, 26], ["Brice Samba", "POR", 1, 81, 30], ["Ibrahima Konaté", "DEF", 24, 84, 25], ["N'Golo Kanté", "MED", 13, 84, 33], ["Randal Kolo Muani", "DEL", 12, 81, 26], ["Marcus Thuram", "DEL", 9, 84, 27]],
	"NT_08": [["Marc-André ter Stegen", "POR", 1, 88, 32], ["Joshua Kimmich", "DEF", 6, 87, 29], ["Jonathan Tah", "DEF", 4, 85, 28], ["Antonio Rüdiger", "DEF", 2, 88, 31], ["David Raum", "DEF", 3, 81, 26], ["Robert Andrich", "MED", 8, 82, 30], ["Pascal Groß", "MED", 5, 81, 33], ["Jamal Musiala", "MED", 10, 88, 21], ["Florian Wirtz", "MED", 17, 88, 21], ["Kai Havertz", "DEL", 7, 84, 25], ["Deniz Undav", "DEL", 13, 81, 28], ["Oliver Baumann", "POR", 12, 81, 34], ["Nico Schlotterbeck", "DEF", 15, 84, 25], ["Leroy Sané", "DEL", 19, 84, 29], ["Serge Gnabry", "DEL", 20, 82, 29], ["Niclas Füllkrug", "DEL", 9, 82, 31]],
	"NT_09": [["Gianluigi Donnarumma", "POR", 1, 88, 25], ["Giovanni Di Lorenzo", "DEF", 2, 83, 31], ["Riccardo Calafiori", "DEF", 5, 83, 22], ["Alessandro Bastoni", "DEF", 23, 87, 25], ["Federico Dimarco", "DEF", 3, 85, 27], ["Nicolò Barella", "MED", 18, 87, 27], ["Samuele Ricci", "MED", 6, 80, 23], ["Davide Frattesi", "MED", 16, 83, 25], ["Federico Chiesa", "DEL", 14, 83, 27], ["Giacomo Raspadori", "DEL", 10, 80, 24], ["Mateo Retegui", "DEL", 9, 82, 25], ["Guglielmo Vicario", "POR", 12, 84, 28], ["Alessandro Buongiorno", "DEF", 4, 83, 25], ["Sandro Tonali", "MED", 8, 84, 24], ["Lorenzo Pellegrini", "MED", 7, 83, 28], ["Moise Kean", "DEL", 11, 81, 24]],
	"NT_10": [["Diogo Costa", "POR", 22, 85, 25], ["João Cancelo", "DEF", 20, 85, 30], ["Rúben Dias", "DEF", 4, 88, 27], ["Gonçalo Inácio", "DEF", 14, 83, 23], ["Nuno Mendes", "DEF", 19, 84, 22], ["Vitinha", "MED", 23, 86, 24], ["Bruno Fernandes", "MED", 8, 88, 30], ["Bernardo Silva", "MED", 10, 88, 30], ["Rafael Leão", "DEL", 17, 86, 25], ["Diogo Jota", "DEL", 21, 84, 28], ["Cristiano Ronaldo", "DEL", 7, 86, 39], ["José Sá", "POR", 12, 80, 31], ["António Silva", "DEF", 24, 81, 21], ["João Palhinha", "MED", 6, 84, 29], ["João Félix", "DEL", 11, 82, 25], ["Pedro Neto", "DEL", 18, 82, 24]],
	"NT_11": [["Bart Verbruggen", "POR", 1, 80, 22], ["Denzel Dumfries", "DEF", 22, 83, 28], ["Stefan de Vrij", "DEF", 6, 83, 32], ["Virgil van Dijk", "DEF", 4, 89, 33], ["Nathan Aké", "DEF", 5, 84, 29], ["Ryan Gravenberch", "MED", 8, 83, 22], ["Tijjani Reijnders", "MED", 14, 84, 26], ["Xavi Simons", "MED", 7, 84, 21], ["Jeremie Frimpong", "DEL", 12, 84, 24], ["Cody Gakpo", "DEL", 11, 84, 25], ["Joshua Zirkzee", "DEL", 9, 81, 23], ["Mark Flekken", "POR", 13, 79, 31], ["Matthijs de Ligt", "DEF", 3, 84, 25], ["Frenkie de Jong", "MED", 21, 86, 27], ["Donyell Malen", "DEL", 18, 82, 25], ["Brian Brobbey", "DEL", 19, 80, 22]],
	"NT_12": [["Matt Turner", "POR", 1, 78, 30], ["Sergiño Dest", "DEF", 2, 79, 24], ["Chris Richards", "DEF", 3, 79, 24], ["Tim Ream", "DEF", 13, 77, 37], ["Antonee Robinson", "DEF", 5, 82, 27], ["Tyler Adams", "MED", 4, 80, 25], ["Weston McKennie", "MED", 8, 81, 26], ["Giovanni Reyna", "MED", 7, 79, 22], ["Timothy Weah", "DEL", 21, 79, 24], ["Christian Pulisic", "DEL", 10, 84, 26], ["Folarin Balogun", "DEL", 20, 79, 23], ["Ethan Horvath", "POR", 18, 75, 29], ["Cameron Carter-Vickers", "DEF", 15, 78, 27], ["Yunus Musah", "MED", 6, 78, 22], ["Brenden Aaronson", "MED", 11, 77, 24], ["Ricardo Pepi", "DEL", 9, 78, 22]],
	"NT_13": [["Luis Malagón", "POR", 1, 79, 27], ["Jorge Sánchez", "DEF", 2, 76, 27], ["César Montes", "DEF", 3, 79, 27], ["Johan Vásquez", "DEF", 5, 80, 26], ["Jesús Gallardo", "DEF", 23, 77, 30], ["Edson Álvarez", "MED", 4, 82, 27], ["Luis Chávez", "MED", 24, 79, 28], ["Orbelín Pineda", "MED", 17, 79, 28], ["Alexis Vega", "DEL", 10, 78, 27], ["Hirving Lozano", "DEL", 22, 81, 29], ["Santiago Giménez", "DEL", 9, 82, 23], ["Guillermo Ochoa", "POR", 13, 76, 39], ["Israel Reyes", "DEF", 15, 76, 24], ["Luis Romo", "MED", 7, 78, 29], ["Uriel Antuna", "DEL", 14, 77, 27], ["Julián Quiñones", "DEL", 16, 79, 27]],
	"NT_14": [["Zion Suzuki", "POR", 1, 77, 22], ["Yukinari Sugawara", "DEF", 2, 79, 24], ["Takehiro Tomiyasu", "DEF", 16, 82, 26], ["Ko Itakura", "DEF", 4, 80, 27], ["Hiroki Ito", "DEF", 21, 80, 25], ["Wataru Endo", "MED", 6, 82, 31], ["Hidemasa Morita", "MED", 5, 80, 29], ["Takefusa Kubo", "MED", 20, 84, 23], ["Ritsu Doan", "DEL", 10, 81, 26], ["Kaoru Mitoma", "DEL", 7, 83, 27], ["Ayase Ueda", "DEL", 9, 79, 26], ["Keisuke Osako", "POR", 12, 74, 25], ["Shogo Taniguchi", "DEF", 3, 76, 33], ["Daichi Kamada", "MED", 15, 80, 28], ["Takumi Minamino", "MED", 8, 80, 29], ["Kyogo Furuhashi", "DEL", 11, 79, 29]],
	"NT_15": [["Yassine Bounou", "POR", 1, 85, 33], ["Achraf Hakimi", "DEF", 2, 87, 26], ["Romain Saïss", "DEF", 6, 79, 34], ["Nayef Aguerd", "DEF", 5, 82, 28], ["Noussair Mazraoui", "DEF", 3, 82, 27], ["Sofyan Amrabat", "MED", 4, 81, 28], ["Azzedine Ounahi", "MED", 8, 79, 24], ["Brahim Díaz", "MED", 10, 83, 25], ["Hakim Ziyech", "DEL", 7, 81, 31], ["Abde Ezzalzouli", "DEL", 16, 79, 23], ["Youssef En-Nesyri", "DEL", 19, 82, 27], ["Munir Mohamedi", "POR", 12, 75, 35], ["Chadi Riad", "DEF", 15, 76, 21], ["Bilal El Khannouss", "MED", 23, 78, 20], ["Amine Adli", "DEL", 21, 79, 24], ["Soufiane Rahimi", "DEL", 9, 79, 28]],
	"NT_16": [["Brayan Cortés", "POR", 23, 76, 29], ["Mauricio Isla", "DEF", 4, 75, 36], ["Guillermo Maripán", "DEF", 3, 78, 30], ["Paulo Díaz", "DEF", 5, 80, 30], ["Gabriel Suazo", "DEF", 2, 78, 27], ["Erick Pulgar", "MED", 13, 77, 31], ["Rodrigo Echeverría", "MED", 18, 77, 29], ["Darío Osorio", "DEL", 8, 77, 21], ["Alexis Sánchez", "DEL", 10, 80, 36], ["Eduardo Vargas", "DEL", 11, 76, 35], ["Ben Brereton", "DEL", 22, 77, 25], ["Gabriel Arias", "POR", 1, 75, 37], ["Igor Lichnovsky", "DEF", 16, 75, 30], ["Arturo Vidal", "MED", 8, 77, 37], ["Víctor Dávila", "DEL", 9, 76, 27], ["Lucas Cepeda", "DEL", 14, 74, 22]],
	"NT_17": [["Pedro Gallese", "POR", 1, 79, 34], ["Luis Advíncula", "DEF", 17, 78, 35], ["Carlos Zambrano", "DEF", 5, 77, 35], ["Alexander Callens", "DEF", 22, 77, 32], ["Marcos López", "DEF", 6, 76, 25], ["Renato Tapia", "MED", 13, 79, 29], ["Sergio Peña", "MED", 8, 76, 29], ["Piero Quispe", "MED", 7, 75, 23], ["Edison Flores", "DEL", 20, 77, 30], ["Gianluca Lapadula", "DEL", 9, 78, 34], ["Bryan Reyna", "DEL", 11, 75, 26], ["Carlos Cáceda", "POR", 12, 73, 33], ["Miguel Araujo", "DEF", 15, 75, 30], ["Wilder Cartagena", "MED", 16, 76, 30], ["Andy Polo", "DEL", 14, 76, 30], ["Alex Valera", "DEL", 19, 76, 28]],
	"NT_18": [["Gatito Fernández", "POR", 12, 76, 36], ["Juan Cáceres", "DEF", 4, 75, 24], ["Gustavo Gómez", "DEF", 15, 83, 31], ["Omar Alderete", "DEF", 3, 79, 28], ["Junior Alonso", "DEF", 6, 78, 31], ["Andrés Cubas", "MED", 14, 78, 28], ["Diego Gómez", "MED", 8, 78, 21], ["Miguel Almirón", "MED", 10, 81, 30], ["Julio Enciso", "DEL", 19, 79, 21], ["Antonio Sanabria", "DEL", 9, 78, 28], ["Ramón Sosa", "DEL", 11, 78, 25], ["Carlos Coronel", "POR", 1, 74, 28], ["Fabián Balbuena", "DEF", 5, 77, 33], ["Mathías Villasanti", "MED", 23, 78, 27], ["Ángel Romero", "DEL", 11, 76, 32], ["Adam Bareiro", "DEL", 18, 76, 28]],
	"NT_19": [["Guillermo Viscarra", "POR", 23, 74, 31], ["Diego Medina", "DEF", 3, 72, 22], ["Luis Haquín", "DEF", 4, 74, 27], ["Marcelo Suárez", "DEF", 2, 72, 23], ["Roberto Fernández", "DEF", 17, 74, 25], ["Héctor Cuéllar", "MED", 6, 73, 24], ["Gabriel Villamil", "MED", 15, 74, 23], ["Ramiro Vaca", "MED", 10, 76, 25], ["Miguel Terceros", "DEL", 7, 75, 20], ["Carmelo Algarañaz", "DEL", 11, 73, 28], ["Lucas Chávez", "DEL", 19, 72, 21], ["Carlos Lampe", "POR", 1, 73, 37], ["José Sagredo", "DEF", 21, 72, 30], ["Boris Céspedes", "MED", 8, 72, 29], ["Jeyson Chura", "DEL", 9, 72, 22], ["Enzo Monteiro", "DEL", 18, 71, 20]],
	"NT_20": [["Rafael Romo", "POR", 22, 77, 34], ["Jon Aramburu", "DEF", 4, 77, 22], ["Yordan Osorio", "DEF", 3, 76, 30], ["Nahuel Ferraresi", "DEF", 2, 77, 26], ["Miguel Navarro", "DEF", 15, 75, 25], ["José Martínez", "MED", 13, 76, 30], ["Yangel Herrera", "MED", 6, 81, 27], ["Jefferson Savarino", "MED", 7, 78, 28], ["Yeferson Soteldo", "DEL", 10, 79, 27], ["Salomón Rondón", "DEL", 23, 79, 35], ["Eduard Bello", "DEL", 11, 76, 29], ["Joel Graterol", "POR", 1, 74, 27], ["Wilker Ángel", "DEF", 20, 74, 31], ["Cristian Cásseres Jr.", "MED", 18, 76, 25], ["Darwin Machís", "DEL", 14, 76, 31], ["Jhonder Cádiz", "DEL", 9, 76, 29]],
	"NT_21": [["Koen Casteels", "POR", 1, 83, 32], ["Timothy Castagne", "DEF", 21, 80, 29], ["Wout Faes", "DEF", 4, 79, 26], ["Arthur Theate", "DEF", 3, 81, 24], ["Maxim De Cuyper", "DEF", 5, 79, 24], ["Amadou Onana", "MED", 24, 83, 23], ["Youri Tielemans", "MED", 8, 82, 27], ["Kevin De Bruyne", "MED", 7, 90, 33], ["Jérémy Doku", "DEL", 11, 84, 22], ["Leandro Trossard", "DEL", 9, 83, 30], ["Romelu Lukaku", "DEL", 10, 84, 31], ["Matz Sels", "POR", 13, 80, 32], ["Zeno Debast", "DEF", 2, 79, 21], ["Orel Mangala", "MED", 18, 79, 26], ["Charles De Ketelaere", "DEL", 17, 81, 23], ["Loïs Openda", "DEL", 20, 83, 24]],
	"NT_22": [["Dominik Livaković", "POR", 1, 81, 30], ["Josip Stanišić", "DEF", 2, 81, 24], ["Josip Šutalo", "DEF", 6, 80, 24], ["Joško Gvardiol", "DEF", 4, 86, 22], ["Borna Sosa", "DEF", 19, 78, 26], ["Marcelo Brozović", "MED", 11, 82, 32], ["Mateo Kovačić", "MED", 8, 85, 30], ["Luka Modrić", "MED", 10, 86, 39], ["Lovro Majer", "MED", 7, 80, 26], ["Ivan Perišić", "DEL", 14, 79, 35], ["Andrej Kramarić", "DEL", 9, 82, 33], ["Nediljko Labrović", "POR", 12, 76, 25], ["Duje Ćaleta-Car", "DEF", 5, 78, 28], ["Mario Pašalić", "MED", 15, 81, 29], ["Luka Sučić", "MED", 18, 79, 22], ["Ante Budimir", "DEL", 16, 80, 33]],
	"NT_23": [["Édouard Mendy", "POR", 16, 82, 32], ["Youssouf Sabaly", "DEF", 21, 77, 31], ["Kalidou Koulibaly", "DEF", 3, 82, 33], ["Moussa Niakhaté", "DEF", 19, 79, 28], ["Ismail Jakobs", "DEF", 14, 77, 25], ["Idrissa Gueye", "MED", 5, 79, 35], ["Pape Matar Sarr", "MED", 17, 81, 22], ["Pape Gueye", "MED", 26, 79, 25], ["Ismaïla Sarr", "DEL", 18, 80, 26], ["Sadio Mané", "DEL", 10, 84, 32], ["Nicolas Jackson", "DEL", 7, 81, 23], ["Mory Diaw", "POR", 1, 75, 31], ["Abdou Diallo", "DEF", 22, 78, 28], ["Lamine Camara", "MED", 15, 77, 21], ["Iliman Ndiaye", "DEL", 13, 79, 24], ["Habib Diallo", "DEL", 20, 78, 29]],
	"NT_24": [["Jo Hyeon-woo", "POR", 21, 76, 33], ["Seol Young-woo", "DEF", 22, 76, 26], ["Kim Min-jae", "DEF", 4, 85, 28], ["Kim Young-gwon", "DEF", 19, 75, 34], ["Lee Ki-je", "DEF", 3, 74, 33], ["Hwang In-beom", "MED", 6, 80, 28], ["Park Yong-woo", "MED", 5, 75, 31], ["Lee Jae-sung", "MED", 10, 79, 32], ["Lee Kang-in", "DEL", 18, 83, 23], ["Son Heung-min", "DEL", 7, 87, 32], ["Hwang Hee-chan", "DEL", 11, 80, 28], ["Kim Seung-gyu", "POR", 1, 74, 34], ["Jung Seung-hyun", "DEF", 15, 74, 30], ["Hong Hyun-seok", "MED", 8, 76, 25], ["Jeong Woo-yeong", "DEL", 17, 76, 25], ["Cho Gue-sung", "DEL", 9, 76, 26]],
}


static func get_all_teams() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for idx in range(TEAMS.size()):
		var e: Array = TEAMS[idx]
		var cid := "NT_%02d" % idx
		out.append({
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
			"stadium": str(e[9]),
		})
	return out


static func ensure_registered(gd: Node) -> void:
	if gd == null:
		return
	var clubs_dict: Dictionary = gd.get("clubs")
	var by_lg: Dictionary = gd.get("clubs_by_league")
	var leagues_arr: Array = gd.get("leagues")
	if clubs_dict == null or by_lg == null or leagues_arr == null:
		return
	var nt_list: Array[Dictionary] = get_all_teams()
	for entry in nt_list:
		var cid := str(entry["id"])
		clubs_dict[cid] = entry
	by_lg["NT"] = nt_list
	var has_nt := false
	for lg in leagues_arr:
		if typeof(lg) == TYPE_DICTIONARY and str(lg.get("id", "")) == "NT":
			has_nt = true
			break
	if not has_nt:
		leagues_arr.append({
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


static func get_conf_logo(conf_name: String, px_size: int = 36) -> Control:
	var p := "res://assets/crests/conf_%s.png" % conf_name.to_upper()
	if ResourceLoader.exists(p):
		var tex := load(p) as Texture2D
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
	var lbl := Label.new()
	lbl.text = conf_name
	UiTheme.style_heading(lbl, 11, Color.WHITE)
	return lbl


static func get_flag_badge(club: Dictionary, px_size: int = 44) -> Control:
	var cid := str(club.get("id", ""))
	if cid.begins_with("NT_"):
		var crest_p := "res://assets/nt_crests/%s.png" % cid
		if ResourceLoader.exists(crest_p):
			var ctex := load(crest_p) as Texture2D
			if ctex != null:
				var ctr := TextureRect.new()
				ctr.texture = ctex
				ctr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				ctr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ctr.custom_minimum_size = Vector2(px_size, px_size)
				ctr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				ctr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				ctr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				return ctr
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
	return UiTheme.create_club_badge(club, px_size)


static func get_squad(nt_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not SQUADS.has(nt_id):
		return out
	var entries: Array = SQUADS[nt_id]
	for i in range(entries.size()):
		var e: Array = entries[i]
		var pname := str(e[0])
		out.append({
			"id": "%s_r%d" % [nt_id, i],
			"name": pname,
			"pos": str(e[1]),
			"number": int(e[2]),
			"ovr": int(e[3]),
			"pot": clampi(int(e[3]) + 3, int(e[3]), 96),
			"age": int(e[4]),
			"value": 10.0,
			"goals": 0,
			"assists": 0,
			"starter": i < 11,
			"skin": int(abs(hash(pname + "s")) % 5),
			"hair_style": int(abs(hash(pname + "h")) % 7),
			"hair_color": int(abs(hash(pname + "c")) % 6),
		})
	return out
