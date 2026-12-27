class_name MenuSoundtrack
extends RefCounted
## Studio-rendered Latin & Urban Stadium menu soundtrack loader (FluidR3 GM SoundFont).
## Replaces procedural sine beeps with real multi-instrument stereo OGG Vorbis loops.

const TRACK_NAMES: Array[String] = [
	"Noche Latina",
	"Salsa Estadio",
	"Favela Beats",
]

const TRACK_PATHS: Array[String] = [
	"res://assets/audio/noche_latina.ogg",
	"res://assets/audio/salsa_estadio.ogg",
	"res://assets/audio/favela_beats.ogg",
]


static func build_track(track_idx: int) -> AudioStream:
	var idx := posmod(track_idx, TRACK_PATHS.size())
	var path := TRACK_PATHS[idx]
	if ResourceLoader.exists(path):
		var s := load(path) as AudioStreamOggVorbis
		if s != null:
			s.loop = true
			return s
	return null
