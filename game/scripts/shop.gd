extends Node2D
## Sokaktaki bir ev ya da dükkân. Konumu taban ortasıdır. toy_id boşsa süs evidir.

const INK := Color("3D2E2A")
const W := 440.0
const H := 420.0
const ROOF := 170.0

var toy_id := ""
var wall := Color("F4C95D")
var icon := ""  # yer tutucu tabela: "ring" (fırın) | "flower" | "bell" | diğer: domates
## Atanırsa yer tutucu yerine çizilir (DRAW_W genişliğinde, tabana oturur).
var texture: Texture2D = null
const DRAW_W := 480.0
var lights_on := true:
	set(v):
		lights_on = v
		queue_redraw()
## Akşam ışığı: 0 gündüz, 1 içeriden aydınlanmış. Sokak karardıkça ev ışıklı kalır.
var glow := 0.0:
	set(v):
		glow = v
		if lights == null:
			self_modulate = Color.WHITE.lerp(LIT, v)  # ışık katmanı yoksa evin tamamı aydınlanır
		queue_redraw()
## Pencere ışığı katmanı (görselle aynı boyutta, saydam zeminli). tools/art/window_lights.py üretir.
var lights: Texture2D = null
## Kilitli oyuncak: soluk görünür, üstünde yazısız bir kilit rozeti durur.
var locked := false:
	set(v):
		locked = v
		queue_redraw()
var asleep := false
## Uyku baloncuklarının ilerleyişi (0..1, döner).
var bubbles := 0.0:
	set(v):
		bubbles = v
		queue_redraw()

const LIT := Color(2.1, 1.9, 1.25)  # sokağın gece karartmasını dengeleyen sıcak ışık


func hit(global_point: Vector2) -> bool:
	var rect := _tex_rect() if texture != null else Rect2(-W / 2.0, -H - ROOF, W, H + ROOF)
	return rect.has_point(to_local(global_point))


func wobble() -> void:
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.04, 0.96), 0.15)
	t.tween_property(self, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Işıklar söner, ev uykuya dalar: çatıdan yavaş baloncuklar yükselir.
func sleep() -> void:
	if asleep:
		return
	asleep = true
	lights_on = false
	var t := create_tween()
	t.tween_property(self, "glow", 0.0, 1.2).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(self, "scale", Vector2(1.0, 0.97), 0.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)
	var loop := create_tween().set_loops()
	loop.tween_property(self, "bubbles", 1.0, 5.0).from(0.0)


func _draw_bubbles() -> void:
	var top := -_tex_rect().size.y if texture != null else -H - ROOF
	for k in 3:
		var phase := fmod(bubbles + k / 3.0, 1.0)
		var at := Vector2(90.0 + phase * 70.0, top + 60.0 - phase * 190.0)
		var alpha := sin(PI * phase) * 0.9
		# Parlak renk: gece karartmasının altında açık lila görünür.
		draw_circle(at, 10.0 + phase * 20.0, Color(2.2, 2.2, 1.9, alpha))


func _tex_rect() -> Rect2:
	var size := texture.get_size() * (DRAW_W / texture.get_size().x)
	return Rect2(-size.x / 2.0, -size.y, size.x, size.y)


func _draw() -> void:
	if texture != null:
		draw_texture_rect(texture, _tex_rect(), false, Color(0.82, 0.82, 0.86) if locked else Color.WHITE)
		if lights != null and glow > 0.0:
			# Parlak renk: gece karartmasının altında sıcak sarı görünür.
			draw_texture_rect(lights, _tex_rect(), false, Color(2.6, 2.3, 1.7, glow))
		if locked:
			_draw_lock(Vector2(0.0, -_tex_rect().size.y * 0.42))
		if asleep:
			_draw_bubbles()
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
		elif icon == "bell":
			draw_circle(Vector2(0, -H - 24.0), 40.0, Color("F4C95D"))
			draw_circle(Vector2(0, -H + 20.0), 12.0, Color("C98A4B"))
		elif icon == "ring":
			draw_arc(Vector2(0, -H - 20.0), 34.0, 0.0, TAU, 32, Color("C98A4B"), 26.0, true)
		else:
			draw_circle(Vector2(0, -H - 20.0), 42.0, Color("E5624B"))
			draw_circle(Vector2(0, -H - 62.0), 10.0, Color("8DB36B"))
	if locked:
		_draw_lock(Vector2(0.0, -H * 0.3))
	if asleep:
		_draw_bubbles()


## Yazısız kilit rozeti: krem daire içinde küçük bir asma kilit.
func _draw_lock(c: Vector2) -> void:
	draw_circle(c, 74.0, INK)
	draw_circle(c, 68.0, Color("FFF6E9"))
	draw_arc(c + Vector2(0.0, -12.0), 22.0, PI, TAU, 16, INK, 10.0, true)
	draw_rect(Rect2(c.x - 34.0, c.y - 12.0, 68.0, 52.0), INK)
	draw_rect(Rect2(c.x - 28.0, c.y - 6.0, 56.0, 40.0), Color("F4C95D"))
	draw_circle(c + Vector2(0.0, 12.0), 8.0, INK)


func _framed(rect: Rect2, fill: Color) -> void:
	draw_rect(rect, fill)
	draw_rect(rect, INK, false, 5.0)
