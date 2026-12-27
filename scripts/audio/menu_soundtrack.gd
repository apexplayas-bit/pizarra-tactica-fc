class_name MenuSoundtrack
extends RefCounted
## Standalone OTA-updatable 3-track procedural EA FC-style menu soundtrack generator.
## Generates crisp looping stereo-feel AudioStreamWAV tracks in memory with zero external bloat.

const TRACK_NAMES: Array[String] = [
	"Stadium Anthem",
	"Midnight Pulse",
	"Copa Vibes",
]


static func build_track(track_idx: int) -> AudioStreamWAV:
	var idx := posmod(track_idx, TRACK_NAMES.size())
	var mix_rate := 22050
	var bpm := 118.0 if idx == 0 else (126.0 if idx == 1 else 108.0)
	var beat_sec := 60.0 / bpm
	var bars := 4
	var dur_sec := beat_sec * 4.0 * bars
	var n_samples := int(mix_rate * dur_sec)

	var chords: Array = []
	var bass_roots: Array[float] = []
	var lead_notes: Array[float] = []
	if idx == 0:
		# Stadium Anthem (uplifting major progression: C - G - Am - F)
		chords = [[261.63, 329.63, 392.00], [196.00, 246.94, 293.66], [220.00, 261.63, 329.63], [174.61, 220.00, 261.63]]
		bass_roots = [65.41, 98.00, 110.00, 87.31]
		lead_notes = [523.25, 659.25, 587.33, 523.25, 587.33, 659.25, 783.99, 659.25]
	elif idx == 1:
		# Midnight Pulse (modern electronic synthwave: Dm - Bb - F - C)
		chords = [[293.66, 349.23, 440.00], [233.08, 293.66, 349.23], [174.61, 220.00, 261.63], [261.63, 329.63, 392.00]]
		bass_roots = [73.42, 58.27, 87.31, 65.41]
		lead_notes = [587.33, 523.25, 440.00, 523.25, 698.46, 659.25, 587.33, 523.25]
	else:
		# Copa Vibes (warm tropical-latino bounce: Am - F - C - G)
		chords = [[220.00, 261.63, 329.63], [174.61, 220.00, 261.63], [261.63, 329.63, 392.00], [196.00, 246.94, 293.66]]
		bass_roots = [110.00, 87.31, 65.41, 98.00]
		lead_notes = [440.00, 523.25, 659.25, 523.25, 587.33, 523.25, 440.00, 392.00]

	var data := PackedByteArray()
	data.resize(n_samples * 2)
	var bar_sec := beat_sec * 4.0
	var eighth_sec := beat_sec * 0.5

	for i in range(n_samples):
		var t := float(i) / float(mix_rate)
		var bar := int(t / bar_sec) % bars
		var beat_f := fmod(t, beat_sec) / beat_sec
		var eighth_i := int(t / eighth_sec) % lead_notes.size()
		var eighth_f := fmod(t, eighth_sec) / eighth_sec

		# Warm pad chord
		var ch: Array = chords[bar]
		var pad := (sin(TAU * float(ch[0]) * t) + sin(TAU * float(ch[1]) * t) + sin(TAU * float(ch[2]) * t)) * 0.085
		var env_pad := 0.72 + 0.28 * sin(TAU * 0.25 * t)

		# Punchy bassline
		var br: float = bass_roots[bar]
		var bass := sin(TAU * br * t) * 0.20 * (0.65 + 0.35 * (1.0 - beat_f))

		# Plucky melodic synth lead
		var lfreq: float = lead_notes[eighth_i]
		var l_env := exp(-eighth_f * (4.2 if idx == 1 else 3.2))
		var lead := (sin(TAU * lfreq * t) + 0.35 * sin(TAU * lfreq * 2.0 * t)) * 0.095 * l_env

		# Subtle kick drum on beats
		var kick_env := exp(-beat_f * 14.0)
		var kick_f := 48.0 + 75.0 * kick_env
		var kick := sin(TAU * kick_f * t) * kick_env * (0.24 if idx == 1 else 0.18)

		# Soft hi-hat off-beat shimmer
		var hh_env := exp(-absf(beat_f - 0.5) * 28.0)
		var hh := sin(float(i) * 1.97 + sin(float(i) * 0.53)) * hh_env * 0.035

		var sample := clampf((pad * env_pad + bass + lead + kick + hh) * 0.72, -0.95, 0.95)
		var pcm := int(sample * 32767.0)
		data[i * 2] = pcm & 0xFF
		data[i * 2 + 1] = (pcm >> 8) & 0xFF

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = mix_rate
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = n_samples
	wav.data = data
	return wav
