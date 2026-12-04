extends Node
## Yumuşak ses çalıcı. Aynı ses üst üste binmez.
## Ses dosyaları gelene kadar sesler kodla üretilir. Her sesin bir tınısı var:
## birkaç sönümlenen sinüs (kısmi ses) toplanır, böylece çubuk, çan, davul ve su
## damlası birbirinden ayrılır. Hepsi yumuşak başlar ve yumuşak biter.

const RATE := 22050
## ad -> [tını, frekans Hz, süre sn]
const SOUNDS := {
	"tap": ["soft", 440.0, 0.2],
	"pick": ["drop", 520.0, 0.16],
	"drop": ["soft", 330.0, 0.28],
	"pop": ["drop", 700.0, 0.14],
	"bubble": ["drop", 420.0, 0.22],
	"ding": ["bell", 783.99, 1.1],
	"night_a": ["pad", 392.0, 2.0],
	"night_b": ["pad", 329.63, 2.0],
	"sleep": ["pad", 261.63, 2.2],
	# Müzik dükkânı: pentatonik ksilofon, davul, çanlar.
	"n0": ["bar", 523.25, 0.9],
	"n1": ["bar", 587.33, 0.9],
	"n2": ["bar", 659.25, 0.9],
	"n3": ["bar", 783.99, 0.9],
	"n4": ["bar", 880.0, 0.9],
	"n5": ["bar", 1046.5, 0.9],
	"n6": ["bar", 1174.66, 0.9],
	"n7": ["bar", 1318.51, 0.9],
	"drum": ["drum", 95.0, 0.45],
	"b0": ["bell", 1567.98, 1.6],
	"b1": ["bell", 1760.0, 1.6],
	"b2": ["bell", 2093.0, 1.6],
}
## tını -> kısmi sesler: [frekans çarpanı, şiddet, sönüm hızı]. Sönüm hızı büyüdükçe
## o kısmi ses daha çabuk kaybolur (vuruş anındaki parlaklık).
const PARTIALS := {
	"soft": [[1.0, 1.0, 5.0], [2.0, 0.18, 9.0]],
	"drop": [[1.0, 1.0, 5.0]],
	"bar": [[1.0, 1.0, 5.0], [3.0, 0.3, 14.0], [6.27, 0.12, 30.0]],
	"bell": [[1.0, 1.0, 4.0], [2.0, 0.45, 5.0], [2.76, 0.3, 7.0], [5.4, 0.12, 12.0]],
	"pad": [[1.0, 1.0, 2.5], [0.5, 0.5, 2.5], [2.0, 0.15, 4.0]],
	"drum": [[1.0, 1.0, 6.0], [1.59, 0.35, 12.0]],
}
const ATTACK := {"pad": 0.25, "soft": 0.012, "drop": 0.01}  # diğerleri 0.004 sn
const FADE_OUT := 0.03

var _players: Dictionary = {}
var _thread: Thread


## Sesler arka planda üretilir ki açılış beklemesin; hazır olmayan ses sessiz geçer.
func _ready() -> void:
	apply_setting()
	_thread = Thread.new()
	_thread.start(_build_all)


## Ebeveyn panelindeki ses ayarı: kapalıysa bütün sesler susar.
func apply_setting() -> void:
	AudioServer.set_bus_mute(0, not bool(Save.data["settings"].get("sound", true)))


func _exit_tree() -> void:
	if _thread != null:
		_thread.wait_to_finish()


func _build_all() -> void:
	for id: String in SOUNDS:
		var stream: AudioStream = _find_audio_file(id)
		if stream == null:
			var s: Array = SOUNDS[id]
			stream = _make(s[0], s[1], s[2])
		_add_player.call_deferred(id, stream)


func _find_audio_file(id: String) -> AudioStream:
	for ext: String in [".ogg", ".wav", ".mp3"]:
		var path: String = "res://audio/" + id + ext
		if ResourceLoader.exists(path):
			var res = load(path)
			if res is AudioStream:
				return res
	return null


func _add_player(id: String, stream: AudioStream) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = -12.0
	add_child(player)
	_players[id] = player


func play(id: String) -> void:
	var player: AudioStreamPlayer = _players.get(id)
	if player == null or player.playing:
		return
	player.play()


## Çalgılar için: ses çalıyorsa baştan başlar (yine üst üste binmez).
func strike(id: String) -> void:
	var player: AudioStreamPlayer = _players.get(id)
	if player != null:
		player.play()


func _make(kind: String, freq: float, dur: float) -> AudioStreamWAV:
	var count := int(RATE * dur)
	var parts: Array = PARTIALS[kind]
	var n := parts.size()
	var attack: float = ATTACK.get(kind, 0.004)
	# Kısmi ses başına: örnek başı faz adımı, şiddet ve örnek başı sönüm çarpanı.
	var step := PackedFloat32Array()
	var amp := PackedFloat64Array()
	var decay := PackedFloat32Array()
	var phase := PackedFloat64Array()
	var total := 0.0
	for p: Array in parts:
		step.append(TAU * freq * float(p[0]) / RATE)
		amp.append(float(p[1]))
		decay.append(exp(-float(p[2]) / count))
		phase.append(0.0)
		total += float(p[1])
	var gain := 0.55 * 32767.0 / total
	var is_drop := kind == "drop"
	var is_drum := kind == "drum"
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var noise := 0.0
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in count:
		var t := float(i) / RATE
		# Su damlası yukarı, davul aşağı kayar; diğerlerinde perde sabit.
		var bend := 1.0
		if is_drop:
			bend = 1.0 + 0.9 * (t / dur) * (t / dur)
		elif is_drum:
			bend = 1.0 + 0.8 * exp(-30.0 * t)
		var v := 0.0
		for k in n:
			phase[k] += step[k] * bend
			v += sin(phase[k]) * amp[k]
			amp[k] *= decay[k]
		if is_drum:
			# Derinin tokmak sesi: çok kısa, boğuk bir hışırtı.
			noise = lerpf(noise, rng.randf_range(-1.0, 1.0), 0.25)
			v = v * 0.85 + noise * 0.35 * total * exp(-45.0 * t)
		var envelope := minf(t / attack, 1.0) * minf((dur - t) / FADE_OUT, 1.0)
		bytes.encode_s16(i * 2, int(clampf(v * envelope * gain, -32767.0, 32767.0)))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = bytes
	return wav
