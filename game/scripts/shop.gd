extends Node2D
## Sokaktaki bir ev ya da dükkân. Konumu taban ortasıdır. toy_id boşsa süs evidir.

const INK := Color("3D2E2A")
const W := 440.0
const H := 420.0
const ROOF := 170.0

var toy_id := ""
var wall := Color("F4C95D")
var icon := ""  # "ring" (fırın) | "circle" (pazar) | ""
## Atanırsa yer tutucu yerine çizilir (DRAW_W genişliğinde, tabana oturur).
var texture: Texture2D = null
const DRAW_W := 480.0
var lights_on := true:
	set(v):
		lights_on = v
		queue_redraw()


func hit(global_point: Vector2) -> bool:
	var rect := _tex_rect() if texture != null else Rect2(-W / 2.0, -H - ROOF, W, H + ROOF)
	return rect.has_point(to_local(global_point))


func wobble() -> void:
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.04, 0.96), 0.15)
	t.tween_property(self, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _tex_rect() -> Rect2:
	var size := texture.get_size() * (DRAW_W / texture.get_size().x)
	return Rect2(-size.x / 2.0, -size.y, size.x, size.y)


func _draw() -> void:
	if texture != null:
		draw_texture_rect(texture, _tex_rect(), false)
		return
	var body := Rect2(-W / 2.0, -H, W, H)
	draw_rect(body, wall)
	draw_rect(body, INK, false, 6.0)
	var roof := PackedVector2Array([Vector2(-W / 2.0 - 30.0, -H), Vector2(0.0, -H - ROOF), Vector2(W / 2.0 + 30.0, -H)])
	draw_colored_polygon(roof, Color("E5624B"))
	roof.append(roof[0])
	draw_polyline(roof, INK, 6.0, true)

	var glass := Color("FFE9A8") if lights_on else Color("5A5470")
	if toy_id == "":
		_framed(Rect2(-60, -190, 120, 190), Color("C98A4B"))
		_framed(Rect2(-170, -330, 90, 100), glass)
		_framed(Rect2(80, -330, 90, 100), glass)
	else:
		# Dükkân: geniş açık kapı, tente ve yazısız tabela.
		_framed(Rect2(-150, -230, 300, 230), glass)
		_framed(Rect2(-190, -280, 380, 50), Color("FFF6E9"))
		draw_circle(Vector2(0, -H - 20.0), 78.0, INK)
		draw_circle(Vector2(0, -H - 20.0), 72.0, Color("FFF6E9"))
		if icon == "flower":
			for k in 5:
				draw_circle(Vector2(0, -H - 20.0) + Vector2.from_angle(TAU * k / 5.0) * 30.0, 20.0, Color("7A5C8E"))
			draw_circle(Vector2(0, -H - 20.0), 16.0, Color("F4C95D"))
		elif icon == "ring":
			draw_arc(Vector2(0, -H - 20.0), 34.0, 0.0, TAU, 32, Color("C98A4B"), 26.0, true)
		else:
			draw_circle(Vector2(0, -H - 20.0), 42.0, Color("E5624B"))
			draw_circle(Vector2(0, -H - 62.0), 10.0, Color("8DB36B"))


func _framed(rect: Rect2, fill: Color) -> void:
	draw_rect(rect, fill)
	draw_rect(rect, INK, false, 5.0)
