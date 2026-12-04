extends "base.gd"
## Kodla üretilen sesler: hepsi üretiliyor mu, duyulur düzeyde mi, kırpılma (bozulma)
## ya da baştaki ve sondaki "çıt" sesi var mı? Sesin kulağa nasıl geldiğini ölçmez.
## Klasör verilirse sesleri WAV olarak da kaydeder (dinlemek için).

const EDGE_MAX := 400  # ilk ve son örnek sıfıra yakın olmalı (16 bit: en çok 32767)
const PEAK_MIN := 3000
const PEAK_MAX := 32000


func _run() -> void:
	var sfx: Node = root.get_node("Sfx")
	await _wait(2.0)  # sesler arka planda üretilir
	var players := 0
	for c in sfx.get_children():
		if c is AudioStreamPlayer:
			players += 1
	_check("every sound has a player", players == sfx.SOUNDS.size(), [players, sfx.SOUNDS.size()])

	var t0 := Time.get_ticks_msec()
	for id: String in sfx.SOUNDS:
		var s: Array = sfx.SOUNDS[id]
		var wav: AudioStreamWAV = sfx._make(s[0], s[1], s[2])
		var n := wav.data.size() / 2
		var peak := 0
		for i in n:
			peak = maxi(peak, absi(wav.data.decode_s16(i * 2)))
		var edge := maxi(absi(wav.data.decode_s16(0)), absi(wav.data.decode_s16((n - 1) * 2)))
		var seconds: float = float(n) / float(sfx.RATE)
		_check("sound " + id, peak >= PEAK_MIN and peak <= PEAK_MAX and edge <= EDGE_MAX and absf(seconds - s[2]) < 0.01, "peak=%d edge=%d %.2fs" % [peak, edge, seconds])
		if shots != "":
			wav.save_to_wav(shots.path_join("sfx_" + id + ".wav"))
	print("generation ms: ", Time.get_ticks_msec() - t0)

	sfx.play("tap")
	sfx.strike("n0")
	sfx.play("no_such_sound")  # bilinmeyen ses sessizce atlanır
	_check("unknown sound is ignored", true)
