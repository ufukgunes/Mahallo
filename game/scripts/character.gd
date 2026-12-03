extends Node2D
## Yer tutucu karakter: büyük yuvarlak kafa, küçük gövde, nokta göz, gülümseme.

const INK := Color("3D2E2A")
const SKIN := Color("F3D2B3")

var body_color := Color("8CC7E0"):
	set(v):
		body_color = v
		queue_redraw()
var hat := false
## Atanırsa yer tutucu yerine çizilir (HEIGHT yüksekliğinde, ortalanmış).
var texture: Texture2D = null:
	set(v):
		texture = v
		queue_redraw()
const HEIGHT := 440.0
var _busy := false


func cheer() -> void:
	if _busy:
		return
	_busy = true
	var base := position.y
	var t := create_tween()
	for i in 2:
		t.tween_property(self, "position:y", base - 40.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		t.tween_property(self, "position:y", base, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: _busy = false)


func _draw() -> void:
	if texture != null:
		var size := texture.get_size() * (HEIGHT / texture.get_size().y)
		draw_texture_rect(texture, Rect2(-size / 2.0, size), false)
		return
	_ellipse(Vector2(0, 80), 75.0, 90.0, body_color)
	if hat:
		_ellipse(Vector2(0, 95), 55.0, 65.0, Color("FFF6E9"))
	_ellipse(Vector2(0, -70), 98.0, 98.0, SKIN)
	if hat:
		_ellipse(Vector2(0, -165), 70.0, 42.0, Color("FFFFFF"))
	draw_circle(Vector2(-34, -78), 8.0, INK)
	draw_circle(Vector2(34, -78), 8.0, INK)
	draw_arc(Vector2(0, -52), 26.0, 0.15 * PI, 0.85 * PI, 16, INK, 5.0, true)


func _ellipse(center: Vector2, rx: float, ry: float, fill: Color) -> void:
	var pts := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, fill)
	pts.append(pts[0])
	draw_polyline(pts, INK, 5.0, true)
