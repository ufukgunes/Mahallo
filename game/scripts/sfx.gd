extends Node
## Yumuşak ses çalıcı. Aynı ses üst üste binmez.
## Ses dosyaları gelene kadar tonlar kodla üretilir (yumuşak, sönümlenen sinüs).

const RATE := 22050
## ad -> [frekans Hz, süre sn]
const TONES := {
	"tap": [440.0, 0.18],
	"pick": [523.25, 0.2],
	"drop": [392.0, 0.25],
	"pop": [659.25, 0.2],
	"ding": [783.99, 0.7],
	"night_a": [392.0, 1.6],
	"night_b": [329.63, 1.6],
	"sleep": [261.63, 1.6],
	# Müzik dükkânı: pentatonik ksilofon, davul, çanlar.
	"n0": [523.25, 0.9],
	"n1": [587.33, 0.9],
	"n2": [659.25, 0.9],
	"n3": [783.99, 0.9],
	"n4": [880.0, 0.9],
	"n5": [1046.5, 0.9],
	"n6": [1174.66, 0.9],
	"n7": [1318.51, 0.9],
	"drum": [110.0, 0.35],
	"b0": [1567.98, 1.4],
	"b1": [1760.0, 1.4],
	"b2": [2093.0, 1.4],
}

var _players: Dictionary = {}


func _ready() -> void:
	for id: String in TONES:
		var player := AudioStreamPlayer.new()
		player.stream = _tone(TONES[id][0], TONES[id][1])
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


func _tone(freq: float, dur: float) -> AudioStreamWAV:
	var count := int(RATE * dur)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in count:
		var t := float(i) / RATE
		var envelope := minf(t / 0.02, 1.0) * exp(-4.0 * t / dur)
		bytes.encode_s16(i * 2, int(sin(TAU * freq * t) * envelope * 0.5 * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = bytes
	return wav
