extends Node2D
## Karakter: görsel atanırsa onu, yoksa yer tutucuyu çizer (büyük yuvarlak kafa, küçük
## gövde, nokta göz, gülümseme). Canlı dursun diye ağır ağır nefes alır ve arada göz
## kırpar. Göz kırpma, gözün üstüne ten rengi bir daire ve kapalı göz çizgisi çizilerek
## yapılır; gözlerin yeri scripts/eyes_data.gd içindedir (tools/art/eyes.py üretir).

const Eyes := preload("res://scripts/eyes_data.gd")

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
		_eyes = Eyes.EYES.get(v.resource_path, {}) if v != null else {}
		queue_redraw()
const HEIGHT := 440.0
const BREATH_SECONDS := 4.0  # bir nefesin süresi
const BREATH := 0.012  # nefeste boyun uzama oranı
const BLINK_SECONDS := 0.14
## Nefes: gövde ayaklar sabit kalacak şekilde çok az uzayıp kısalır. Üstüne ayrı parça
## giydirilen karakterde kapatılır (parçalar kafayla birlikte oynamaz).
var breathe := true
var _busy := false
var _eyes: Dictionary = {}
var _time := randf() * BREATH_SECONDS  # karakterler aynı anda nefes almasın
var _blink_in := randf_range(1.5, 5.0)
var _closed := 0.0  # göz kapalıyken kalan süre


func _process(delta: float) -> void:
	_time += delta
	var was_closed := _closed > 0.0
	if was_closed:
		_closed -= delta
	else:
		_blink_in -= delta
		if _blink_in <= 0.0:
			_closed = BLINK_SECONDS
			_blink_in = randf_range(2.5, 6.0)
	if breathe or was_closed != (_closed > 0.0):
		queue_redraw()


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
	if breathe:
		# Ayak hizası (alt kenar) sabit kalır.
		var b := sin(_time * TAU / BREATH_SECONDS) * BREATH
		draw_set_transform(Vector2(0.0, HEIGHT / 2.0 * -b), 0.0, Vector2(1.0 - b * 0.4, 1.0 + b))
	var closed := _closed > 0.0
	if texture != null:
		var k := HEIGHT / texture.get_size().y
		var size := texture.get_size() * k
		draw_texture_rect(texture, Rect2(-size / 2.0, size), false)
		if closed and not _eyes.is_empty():
			var r: float = _eyes["r"] * k
			for eye: Vector2 in _eyes["eyes"]:
				var c := eye * k - size / 2.0
				draw_circle(c, r + 2.0, _eyes["skin"])
				_closed_eye(c, r)
		return
	_ellipse(Vector2(0, 80), 75.0, 90.0, body_color)
	if hat:
		_ellipse(Vector2(0, 95), 55.0, 65.0, Color("FFF6E9"))
	_ellipse(Vector2(0, -70), 98.0, 98.0, SKIN)
	if hat:
		_ellipse(Vector2(0, -165), 70.0, 42.0, Color("FFFFFF"))
	for eye: Vector2 in [Vector2(-34, -78), Vector2(34, -78)]:
		if closed:
			_closed_eye(eye, 8.0)
		else:
			draw_circle(eye, 8.0, INK)
	draw_arc(Vector2(0, -52), 26.0, 0.15 * PI, 0.85 * PI, 16, INK, 5.0, true)


## Kapalı göz: aşağı bakan küçük bir yay.
func _closed_eye(center: Vector2, r: float) -> void:
	draw_arc(center - Vector2(0.0, r * 0.5), r, 0.15 * PI, 0.85 * PI, 10, INK, maxf(3.0, r * 0.55), true)


func _ellipse(center: Vector2, rx: float, ry: float, fill: Color) -> void:
	var pts := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, fill)
	pts.append(pts[0])
	draw_polyline(pts, INK, 5.0, true)
