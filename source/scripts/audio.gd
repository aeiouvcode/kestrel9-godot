class_name K9Audio
extends Node


var enabled: = true
var players: Array[AudioStreamPlayer] = []
var pool_size: = 12
var ambient_player: AudioStreamPlayer

func _ready() -> void :
	for i in pool_size:
		var p: = AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	ambient_player = AudioStreamPlayer.new()
	add_child(ambient_player)

func _make_wav(samples: PackedFloat32Array, mix_rate: = 22050) -> AudioStreamWAV:
	var data: = PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		var v: int = int(clamp(samples[i], -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, v)
	var wav: = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = mix_rate
	wav.stereo = false
	wav.data = data
	return wav

func _noise_burst(dur: float, cutoff_mult: float, vol: float) -> AudioStreamWAV:
	var rate: = 22050
	var n: = int(dur * rate)
	var samples: = PackedFloat32Array()
	samples.resize(n)
	var lp: = 0.0
	for i in n:
		var t: = float(i) / n
		var env: float = exp( - t * 9.0)
		var raw: = randf() * 2.0 - 1.0
		lp += cutoff_mult * (raw - lp)
		var thump: = sin(TAU * 90.0 * i / rate) * exp( - t * 14.0) * 0.5
		samples[i] = (lp * 1.6 + thump) * env * vol
	return _make_wav(samples, rate)

func _tone(freq0: float, freq1: float, dur: float, vol: float, wave: = "sine") -> AudioStreamWAV:
	var rate: = 22050
	var n: = int(dur * rate)
	var samples: = PackedFloat32Array()
	samples.resize(n)
	var phase: = 0.0
	for i in n:
		var t: = float(i) / n
		var f: float = lerp(freq0, freq1, t)
		phase += TAU * f / rate
		var v: = sin(phase)
		if wave == "square": v = sign(v) * 0.6
		elif wave == "saw": v = fmod(phase, TAU) / PI - 1.0
		samples[i] = v * exp( - t * 6.0) * vol
	return _make_wav(samples, rate)

var sounds: = {}

func build_sounds() -> void :
	sounds["pistol"] = _noise_burst(0.12, 0.5, 0.8)
	sounds["smg"] = _noise_burst(0.08, 0.65, 0.6)
	sounds["carbine"] = _noise_burst(0.14, 0.42, 0.9)
	sounds["shotgun"] = _noise_burst(0.28, 0.25, 1.1)
	sounds["sniper"] = _noise_burst(0.45, 0.16, 1.2)
	sounds["enemy"] = _noise_burst(0.14, 0.3, 0.4)
	sounds["dry"] = _tone(2400, 2400, 0.04, 0.15, "square")
	sounds["reload"] = _tone(1400, 700, 0.2, 0.2, "square")
	sounds["hit"] = _tone(700, 500, 0.07, 0.25, "triangle" if false else "sine")
	sounds["headshot"] = _tone(1200, 1800, 0.09, 0.35)
	sounds["hurt"] = _tone(160, 60, 0.22, 0.5, "saw")
	sounds["beep"] = _tone(880, 880, 0.12, 0.28)
	sounds["radio"] = _tone(1200, 1200, 0.15, 0.3)
	sounds["good"] = _tone(660, 990, 0.2, 0.3)
	sounds["bad"] = _tone(220, 110, 0.32, 0.5, "saw")
	sounds["boom"] = _noise_burst(0.9, 0.1, 1.3)
	sounds["win"] = _tone(523, 1046, 0.6, 0.3)
	sounds["lose"] = _tone(392, 262, 0.6, 0.3)

func play(name: String) -> void :
	if not enabled or not sounds.has(name): return
	for p in players:
		if not p.playing:
			p.stream = sounds[name]
			p.play()
			return

func ambient(on: bool) -> void :

	if on:
		if ambient_player.playing: return
		if not sounds.has("ambient"):
			var rate: = 22050
			var n: = rate * 3
			var samples: = PackedFloat32Array()
			samples.resize(n)
			var lp: = 0.0
			for i in n:
				lp += 0.04 * ((randf() * 2.0 - 1.0) - lp)
				samples[i] = lp * 1.2 + sin(TAU * 55.0 * i / rate) * 0.05
			var w: = _make_wav(samples, rate)
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_begin = 0
			w.loop_end = n
			sounds["ambient"] = w
		ambient_player.stream = sounds["ambient"]
		ambient_player.volume_db = -14.0
		ambient_player.play()
	else:
		ambient_player.stop()
