extends Node
## Audio manager for menu music, stadium crowd ambience, reactive crowd chants,
## and realistic match SFX with independent volume controls.

var music_player: AudioStreamPlayer
var crowd_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var sfx_streams: Dictionary = {}

var muted := false
var music_volume := 0.75
var sfx_volume := 0.85
var crowd_volume := 0.75

var current_mode := "menu" # "menu" or "match"
var _audio_unlocked := false
var _sfx_idx := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music_player = AudioStreamPlayer.new()
	add_child(music_player)

	crowd_player = AudioStreamPlayer.new()
	add_child(crowd_player)

	for i in range(8):
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx_players.append(p)

	_apply_volumes()
	_load_streams()
	_deferred_start_music()


func _load_streams() -> void:
	if ResourceLoader.exists("res://assets/audio/menu_theme.mp3"):
		var m := load("res://assets/audio/menu_theme.mp3")
		if m is AudioStreamMP3:
			m.loop = true
		music_player.stream = m
	if ResourceLoader.exists("res://assets/audio/crowd_ambience.mp3"):
		var c := load("res://assets/audio/crowd_ambience.mp3")
		if c is AudioStreamMP3:
			c.loop = true
		crowd_player.stream = c

	var sfx_map := {
		"whistle_start": "res://assets/audio/sfx_whistle_start.wav",
		"whistle_end": "res://assets/audio/sfx_whistle_end.wav",
		"foul_whistle": "res://assets/audio/sfx_foul_whistle.wav",
		"kick_pass": "res://assets/audio/sfx_kick_pass.wav",
		"kick_shot": "res://assets/audio/sfx_kick_shot.wav",
		"goal": "res://assets/audio/sfx_goal_cheer.wav",
		"tackle": "res://assets/audio/sfx_tackle.wav",
		"click": "res://assets/audio/sfx_ui_click.wav",
		"confirm": "res://assets/audio/sfx_ui_confirm.wav",
		"post": "res://assets/audio/sfx_post_hit.wav",
		"net_swish": "res://assets/audio/sfx_net_swish.wav",
		"card": "res://assets/audio/sfx_card.wav",
		"crowd_chant": "res://assets/audio/sfx_crowd_chant.wav",
		"crowd_gasp": "res://assets/audio/sfx_crowd_gasp.wav",
	}
	for k in sfx_map.keys():
		var path: String = sfx_map[k]
		if ResourceLoader.exists(path):
			sfx_streams[k] = load(path)


func _deferred_start_music() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if not muted and current_mode == "menu" and music_player.stream != null and not music_player.playing:
		music_player.play()


func _input(event: InputEvent) -> void:
	if not _audio_unlocked and (event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventKey):
		if event.is_pressed():
			_audio_unlocked = true
			if not muted:
				if current_mode == "menu" and music_player.stream != null and not music_player.playing:
					music_player.play()
				elif current_mode == "match" and crowd_player.stream != null and not crowd_player.playing:
					crowd_player.play()


func _lin_to_db_safe(val: float, base_db: float) -> float:
	if val <= 0.01:
		return -80.0
	return base_db + linear_to_db(clampf(val, 0.01, 1.0))


func _apply_volumes() -> void:
	if music_player != null:
		music_player.volume_db = _lin_to_db_safe(music_volume, -8.0)
	if crowd_player != null:
		crowd_player.volume_db = _lin_to_db_safe(crowd_volume, -12.0)


func set_music_volume(val: float) -> void:
	music_volume = clampf(val, 0.0, 1.0)
	_apply_volumes()


func set_sfx_volume(val: float) -> void:
	sfx_volume = clampf(val, 0.0, 1.0)


func set_crowd_volume(val: float) -> void:
	crowd_volume = clampf(val, 0.0, 1.0)
	_apply_volumes()


func set_menu_music() -> void:
	current_mode = "menu"
	if crowd_player.playing:
		crowd_player.stop()
	if not muted and music_player.stream != null and not music_player.playing:
		music_player.play()


func set_match_ambience() -> void:
	current_mode = "match"
	if music_player.playing:
		music_player.stop()
	if not muted and crowd_player.stream != null and not crowd_player.playing:
		crowd_player.play()


func play_sfx(name_key: String, pitch_scale := 1.0, vol_db := -4.0) -> void:
	if muted or not sfx_streams.has(name_key):
		return
	var scale_v := crowd_volume if name_key in ["goal", "crowd_chant", "crowd_gasp"] else sfx_volume
	if scale_v <= 0.01:
		return
	var p := sfx_players[_sfx_idx % sfx_players.size()]
	_sfx_idx += 1
	p.stream = sfx_streams[name_key]
	p.pitch_scale = pitch_scale
	p.volume_db = _lin_to_db_safe(scale_v, vol_db)
	p.play()


func toggle_mute() -> bool:
	muted = not muted
	if muted:
		music_player.stop()
		crowd_player.stop()
	else:
		if current_mode == "menu" and music_player.stream != null:
			music_player.play()
		elif current_mode == "match" and crowd_player.stream != null:
			crowd_player.play()
	return muted
