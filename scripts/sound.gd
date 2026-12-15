extends Node
## Процедурный звук: тихий эмбиент и короткие эффекты синтезируются при запуске.
## Никаких внешних аудиофайлов проекту не нужно.

const RATE := 22050
const AMBIENT_LEN := 8.0

var enabled := true
var _ambient: AudioStreamPlayer
var _players: Array[AudioStreamPlayer] = []
var _next_player := 0
var _sfx: Dictionary = {}
var _hover_cooldown := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ambient = AudioStreamPlayer.new()
	_ambient.name = "Ambient"
	add_child(_ambient)
	_ambient.stream = _make_ambient()
	_ambient.volume_db = -11.0
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_build_sfx()
	_ambient.play()


func _process(delta: float) -> void:
	_hover_cooldown = maxf(0.0, _hover_cooldown - delta)


func set_enabled(value: bool) -> void:
	enabled = value
	_ambient.stream_paused = not enabled
	for p in _players:
		p.stream_paused = not enabled


func toggle() -> void:
	set_enabled(not enabled)
	if enabled:
		play("click")


func play(sound_name: String) -> void:
	if not enabled or not _sfx.has(sound_name):
		return
	if sound_name == "hover":
		if _hover_cooldown > 0.0:
			return
		_hover_cooldown = 0.05
	var p := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	p.stream = _sfx[sound_name]
	p.volume_db = 0.0 if sound_name != "door" and sound_name != "steps" else -3.0
	p.play()


# ---------------------------------------------------------------------------
#  Синтез
# ---------------------------------------------------------------------------

func _wav(data: PackedByteArray, frames: int, looped: bool = false) -> AudioStreamWAV:
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = data
	if looped:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = frames
	return s


func _make_ambient() -> AudioStreamWAV:
	# Все частоты кратны 1/8 Гц, поэтому петля длиной 8 секунд бесшовна.
	var n := int(RATE * AMBIENT_LEN)
	var data := PackedByteArray()
	data.resize(n * 2)
	var tw := TAU
	for i in n:
		var t := float(i) / float(RATE)
		var breathe := 0.78 + 0.22 * sin(tw * 0.125 * t)
		var swell := 0.72 + 0.28 * sin(tw * 0.25 * t + 1.1)
		var v := 0.0
		v += 0.050 * sin(tw * 146.875 * t) * breathe
		v += 0.031 * sin(tw * 220.0 * t + 0.4) * swell
		v += 0.022 * sin(tw * 174.875 * t + 1.7) * breathe
		v += 0.014 * sin(tw * 293.75 * t + 0.9) * swell
		v += 0.011 * sin(tw * 220.125 * t + 2.4) * (0.5 + 0.5 * sin(tw * 0.375 * t))
		v += 0.006 * sin(tw * 587.5 * t) * (0.5 + 0.5 * sin(tw * 0.25 * t + 2.0))
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	return _wav(data, n, true)


func _tone(f0: float, f1: float, dur: float, vol: float, attack: float = 0.01, decay: float = 2.5, wobble: float = 0.0, harmonics: float = 0.0) -> AudioStreamWAV:
	var n := int(RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in n:
		var t := float(i) / float(RATE)
		var k := float(i) / float(n)
		var f := lerpf(f0, f1, k) * (1.0 + wobble * sin(TAU * 7.0 * t))
		phase += TAU * f / float(RATE)
		var env := minf(t / maxf(attack, 0.001), 1.0) * exp(-decay * k)
		var v := sin(phase)
		if harmonics > 0.0:
			v += harmonics * sin(phase * 2.0) * 0.5 + harmonics * 0.35 * sin(phase * 3.0)
		v *= env * vol
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	return _wav(data, n)


func _noise_sweep(dur: float, vol: float, bright0: float, bright1: float, decay: float = 3.0, seed_v: int = 7) -> AudioStreamWAV:
	var n := int(RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var low := 0.0
	for i in n:
		var k := float(i) / float(n)
		var a := lerpf(0.015, 0.45, k * k)
		var white := rng.randf_range(-1.0, 1.0)
		low += (white - low) * a
		var env := sin(PI * clampf(k * 1.4, 0.0, 1.0)) * exp(-decay * k)
		var v := low * env * vol * 3.2
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	return _wav(data, n)


func _layer(parts: Array) -> AudioStreamWAV:
	# parts: [[stream, offset_sec, gain], ...] -> одна дорожка
	var total := 0
	for part in parts:
		var s: AudioStreamWAV = part[0]
		total = maxi(total, int(float(part[1]) * RATE) + int(s.data.size() / 2))
	var mix := PackedFloat32Array()
	mix.resize(total)
	for part in parts:
		var s: AudioStreamWAV = part[0]
		var start := int(float(part[1]) * RATE)
		var gain: float = part[2]
		var count := int(s.data.size() / 2)
		for i in count:
			var idx := (start + i) * 2
			if idx + 1 < s.data.size():
				mix[start + i] += float(s.data.decode_s16(idx)) / 32767.0 * gain
	var data := PackedByteArray()
	data.resize(total * 2)
	for i in total:
		data.encode_s16(i * 2, int(clampf(mix[i], -1.0, 1.0) * 32767.0))
	return _wav(data, total)


func _build_sfx() -> void:
	_sfx["hover"] = _tone(880.0, 1180.0, 0.07, 0.11, 0.004, 4.5)
	_sfx["click"] = _layer([
		[_tone(620.0, 760.0, 0.09, 0.16, 0.004, 3.0, 0.0, 0.15), 0.0, 1.0],
		[_tone(930.0, 1080.0, 0.12, 0.10, 0.004, 3.2), 0.055, 1.0],
	])
	_sfx["back"] = _layer([
		[_tone(540.0, 380.0, 0.14, 0.13, 0.004, 3.0), 0.0, 1.0],
		[_tone(300.0, 240.0, 0.12, 0.08, 0.004, 3.5), 0.05, 1.0],
	])
	_sfx["door"] = _layer([
		[_tone(68.0, 120.0, 0.7, 0.30, 0.08, 2.2, 0.0, 0.3), 0.0, 1.0],
		[_tone(230.0, 420.0, 0.55, 0.055, 0.05, 1.6, 0.035, 0.45), 0.04, 1.0],
		[_noise_sweep(0.8, 0.09, 0.0, 1.0, 2.2, 11), 0.02, 1.0],
		[_tone(150.0, 95.0, 0.16, 0.24, 0.005, 4.0, 0.0, 0.2), 0.62, 1.0],
	])
	_sfx["steps"] = _layer([
		[_tone(82.0, 58.0, 0.16, 0.28, 0.004, 4.5, 0.0, 0.25), 0.0, 1.0],
		[_noise_sweep(0.16, 0.12, 0.05, 0.5, 4.5, 21), 0.0, 1.0],
		[_tone(74.0, 52.0, 0.16, 0.24, 0.004, 4.5, 0.0, 0.25), 0.24, 1.0],
		[_noise_sweep(0.16, 0.10, 0.05, 0.5, 4.5, 23), 0.24, 1.0],
	])
	_sfx["enter"] = _layer([
		[_noise_sweep(0.9, 0.10, 0.0, 1.0, 1.8, 31), 0.0, 1.0],
		[_tone(196.0, 147.0, 0.7, 0.10, 0.15, 2.0, 0.0, 0.2), 0.05, 1.0],
		[_tone(587.3, 587.3, 0.7, 0.045, 0.05, 2.8), 0.25, 1.0],
		[_tone(880.0, 880.0, 0.7, 0.032, 0.05, 2.8), 0.33, 1.0],
	])
