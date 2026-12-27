extends Control
## Lightweight OTA bootstrapper with crash-loop protection.
## Loads user://ota/patch.pck (if installed & valid) before entering MainMenu so
## all updated scenes, scripts, kits, crests, models, and textures take effect live.


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.06, 0.11, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var lbl := Label.new()
	lbl.text = "PIZARRA TÁCTICA FC"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UiTheme.style_heading(lbl, 28, UiTheme.COL_GOLD)
	add_child(lbl)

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
