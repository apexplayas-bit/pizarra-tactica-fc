extends Control
## Lightweight OTA bootstrapper with crash-loop protection.
## Loads user://ota/patch.pck (if installed & valid) before entering MainMenu so
## all updated scenes, scripts, kits, crests, models, and textures take effect live.


const LOADING_TIPS := [
	"Mantén Tiro entre 60% y 82% para activar el Tiro Perfecto (Timed Finishing).",
	"En Ajustes puedes elegir Calidad Gráfica Bajo, Medio o Alto para optimizar FPS en Android.",
	"Usa la Charla de Vestuario y la Rueda de Prensa en Modo Carrera para subir la Confianza.",
	"Puedes arrastrar y redimensionar el joystick y los botones en Ajustes > Personalizar Controles.",
	"Busca cualquier jugador de los 210 clubes reales en Fichajes con precios estilo Transfermarkt.",
]


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.06, 0.11, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cc)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	cc.add_child(vb)

	var lbl := Label.new()
	lbl.text = "PLAYMAKER FC"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_heading(lbl, 30, UiTheme.COL_GOLD)
	vb.add_child(lbl)

	var sub := Label.new()
	sub.text = "Cargando estadio, plantillas y actualización..."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", UiTheme.COL_INFO)
	vb.add_child(sub)

	var tip := Label.new()
	tip.text = "💡 Consejo: %s" % LOADING_TIPS[randi() % LOADING_TIPS.size()]
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.custom_minimum_size = Vector2(520, 0)
	tip.add_theme_font_size_override("font_size", 13)
	tip.add_theme_color_override("font_color", UiTheme.COL_TEXT)
	vb.add_child(tip)

	_apply_ota_if_present()
	get_tree().change_scene_to_file.call_deferred("res://scenes/main_menu.tscn")


func _apply_ota_if_present() -> void:
	if not FileAccess.file_exists(GameData.OTA_PCK_PATH):
		GameData.active_ota_version = ""
		return

	var meta := GameData.read_ota_meta()
	var patch_ver := str(meta.get("version", ""))
	var attempts := int(meta.get("boot_attempts", 0))

	# If base APK was upgraded to >= patch version, discard obsolete OTA patch
	if not patch_ver.is_empty() and GameData.compare_semver(patch_ver, GameData.APP_VERSION) <= 0:
		GameData.clear_ota_patch()
		return

	# Safe-boot guard: if the previous patch crashed twice before reaching MainMenu, roll back
	if attempts >= 2:
		push_warning("OTA patch rolled back after repeated boot failures.")
		GameData.clear_ota_patch()
		return

	meta["boot_attempts"] = attempts + 1
	GameData.write_ota_meta(meta)

	var ok := ProjectSettings.load_resource_pack(GameData.OTA_PCK_PATH, true)
	if ok:
		GameData.active_ota_version = patch_ver
	else:
		push_warning("Failed to mount OTA patch.pck; reverting to base version.")
		GameData.clear_ota_patch()
