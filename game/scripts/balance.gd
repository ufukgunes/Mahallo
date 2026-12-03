extends Node2D
## İki kefeli terazi. Konumu taban ortasıdır. tilt: radyan, artı = sağ kefe aşağı.
## Görseller (gövde, kol, kefe) varsa onlarla, yoksa basit çizgilerle çizilir.

const Piece := preload("res://scripts/piece.gd")

const ASSETS := "res://assets/market/"
const INK := Color("3D2E2A")
const ARM := 190.0
const POST := 280.0
const PAN_WIDTH := 210.0
## Kol ucundan kefenin içine (nesnelerin oturduğu yere) olan düşey mesafe
const DROP := 215.0

var tilt := 0.0:
	set(v):
		tilt = v
		queue_redraw()

var _base: Texture2D
var _beam: Texture2D
var _pan: Texture2D


func _ready() -> void:
	_base = Piece.tex(ASSETS + "scale_base.png")
	_beam = Piece.tex(ASSETS + "scale_beam.png")
	_pan = Piece.tex(ASSETS + "scale_pan.png")


## side: -1 sol, +1 sağ. Kefenin içinin yerel konumu.
func pan_pos(side: int) -> Vector2:
	return _beam_end(side) + Vector2(0.0, DROP)


func _beam_end(side: int) -> Vector2:
	return Vector2(cos(tilt) * ARM * side, -POST + sin(tilt) * ARM * side)


func _draw() -> void:
	if _base == null or _beam == null or _pan == null:
		_draw_placeholder()
		return
	var base_size := _base.get_size() * ((POST + 30.0) / _base.get_size().y)
	draw_texture_rect(_base, Rect2(-base_size.x / 2.0, -base_size.y, base_size.x, base_size.y), false)
	var pan_size := _pan.get_size() * (PAN_WIDTH / _pan.get_size().x)
	for side: int in [-1, 1]:
		var end := _beam_end(side)
		draw_texture_rect(_pan, Rect2(end.x - pan_size.x / 2.0, end.y, pan_size.x, pan_size.y), false)
	# Kol görseli kalın çizilmiş; yüksekliği sabit tutularak inceltilir.
	var beam_size := Vector2(ARM * 2.0 + 50.0, 52.0)
	draw_set_transform(Vector2(0.0, -POST), tilt)
	draw_texture_rect(_beam, Rect2(-beam_size / 2.0, beam_size), false)
	draw_set_transform(Vector2.ZERO)


func _draw_placeholder() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-110, 0), Vector2(-60, -40), Vector2(60, -40), Vector2(110, 0)]), Color("C98A4B"))
	draw_line(Vector2(0, -40), Vector2(0, -POST), INK, 18.0, true)
	draw_line(_beam_end(-1), _beam_end(1), INK, 14.0, true)
	draw_circle(Vector2(0, -POST), 20.0, Color("F4C95D"))
	for side: int in [-1, 1]:
		var end := _beam_end(side)
		var pan := pan_pos(side)
		draw_line(end, pan + Vector2(-90, 0), INK, 4.0, true)
		draw_line(end, pan + Vector2(90, 0), INK, 4.0, true)
		draw_arc(pan + Vector2(0, -30), 100.0, 0.1 * PI, 0.9 * PI, 24, Color("8CC7E0"), 16.0, true)
