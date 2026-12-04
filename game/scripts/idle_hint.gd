extends Node
## Boşta ipucu. Çocuk bir süre ekrana dokunmazsa `hint` sinyali verir; sahne bununla
## dokunulabilecek bir şeyi sessizce kıpırdatır. Yazı ve öğretici olmadığı için ilk
## adımı böyle gösteririz. Gece olunca ipucu verilmez.

signal hint

const Pointer := preload("res://scripts/pointer.gd")
const Piece := preload("res://scripts/piece.gd")
const AFTER := 8.0  # ilk ipucundan önceki sessizlik (sn)
const EVERY := 6.0  # sonraki ipuçlarının aralığı (sn)

var _idle := 0.0


func _ready() -> void:
	# Başka bir düğüm olayı tüketse bile her dokunuş burada görülür.
	get_window().window_input.connect(_seen)


func _exit_tree() -> void:
	get_window().window_input.disconnect(_seen)


func _input(event: InputEvent) -> void:
	_seen(event)


func _seen(event: InputEvent) -> void:
	if Pointer.kind(event) != Pointer.NONE:
		_idle = 0.0


func _process(delta: float) -> void:
	if Bedtime.is_night or Piece.dragging():
		_idle = 0.0
		return
	_idle += delta
	if _idle >= AFTER:
		_idle = AFTER - EVERY
		hint.emit()
