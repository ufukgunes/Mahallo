extends Node2D
## İki kefeli terazi. Konumu taban ortasıdır. tilt: radyan, artı = sağ kefe aşağı.

const INK := Color("3D2E2A")
const ARM := 190.0
const POST := 280.0
const DROP := 120.0

var tilt := 0.0:
	set(v):
		tilt = v
		queue_redraw()


## side: -1 sol, +1 sağ. Kefenin yerel konumu.
func pan_pos(side: int) -> Vector2:
	return _beam_end(side) + Vector2(0.0, DROP)


func _beam_end(side: int) -> Vector2:
	return Vector2(cos(tilt) * ARM * side, -POST + sin(tilt) * ARM * side)


func _draw() -> void:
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
