extends Node2D
## Akşam göğü ve kapanış ekranı. Sokağın üstündeki ayrı bir katmanda durur.
## dusk: ay ve yıldızlar belirir. closing: perde iner, ay ortaya gelip uyur.

const VEIL := Color("2B2D4F")
const MOON := Color("F9E7A6")
const INK := Color("3D2E2A")
const STAR_COUNT := 14

var dusk := 0.0:
	set(v):
		dusk = v
		queue_redraw()
var closing := 0.0:
	set(v):
		closing = v
		queue_redraw()

var _time := 0.0
var _spark := -1  # dokunuşla parlayan yıldız
var _spark_left := 0.0


func _ready() -> void:
	get_viewport().size_changed.connect(queue_redraw)


func _process(delta: float) -> void:
	if dusk <= 0.0:
		return
	_time += delta
	_spark_left = maxf(0.0, _spark_left - delta)
	queue_redraw()


## Dokunulan yere en yakın yıldızı kısa süre parlatır.
func twinkle(point: Vector2) -> void:
	var best := INF
	for i in STAR_COUNT:
		var d := _star(i).distance_to(point)
		if d < best:
			best = d
			_spark = i
	_spark_left = 1.2


func _star(i: int) -> Vector2:
	var view := get_viewport_rect().size
	# Sabit, dağınık bir düzen: her açılışta aynı yıldızlar.
	var fx := fmod(0.13 + i * 0.618, 1.0)
	var fy := fmod(0.21 + i * 0.377, 1.0)
	return Vector2(60.0 + fx * (view.x - 120.0), 40.0 + fy * view.y * 0.2)  # yalnızca gökyüzünde, çatıların üstünde


func _draw() -> void:
	if dusk <= 0.0:
		return
	var view := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, view), Color(VEIL, closing * 0.82))

	for i in STAR_COUNT:
		var glow := 0.55 + 0.25 * sin(_time * 0.8 + i * 1.7)
		var r := 7.0 + (i % 3) * 2.0
		if i == _spark and _spark_left > 0.0:
			glow = 1.0
			r += 10.0 * sin(PI * _spark_left / 1.2)
		draw_circle(_star(i), r, Color(MOON, dusk * glow))

	var e := smoothstep(0.0, 1.0, closing)
	var c := Vector2(view.x - 400.0, 180.0).lerp(Vector2(view.x / 2.0, view.y * 0.42), e)
	var r := lerpf(90.0, 210.0, e) * (1.0 + 0.02 * sin(_time * 0.9) * e)  # yavaş nefes
	draw_circle(c, r * 1.25, Color(MOON, dusk * 0.12))
	draw_circle(c, r, Color(MOON, dusk))
	if e > 0.0:
		# Uyuyan yüz: kapalı gözler, küçük gülümseme, yanaklar.
		var ink := Color(INK, e)
		var w := r * 0.045
		draw_arc(c + Vector2(-r * 0.36, -r * 0.08), r * 0.15, 0.15 * PI, 0.85 * PI, 16, ink, w, true)
		draw_arc(c + Vector2(r * 0.36, -r * 0.08), r * 0.15, 0.15 * PI, 0.85 * PI, 16, ink, w, true)
		draw_arc(c + Vector2(0.0, r * 0.18), r * 0.14, 0.2 * PI, 0.8 * PI, 16, ink, w, true)
		draw_circle(c + Vector2(-r * 0.56, r * 0.2), r * 0.11, Color(Color("E5624B"), e * 0.35))
		draw_circle(c + Vector2(r * 0.56, r * 0.2), r * 0.11, Color(Color("E5624B"), e * 0.35))
