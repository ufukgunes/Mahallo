extends Node2D
## Mahalle Fırını: hamuru sürükle -> kalıpta şekil ver (simit/pide) -> fırına koy
## -> pişince müşteriye uzat. Başarısızlık yok; her bırakış bir tepki alır.
## Görseller assets/bakery/ altından yüklenir; eksik olan yer tutucu şekille çizilir.

const Piece := preload("res://scripts/piece.gd")
const Character := preload("res://scripts/character.gd")
const RoundButton := preload("res://scripts/round_button.gd")

const ASSETS := "res://assets/bakery/"
const INK := Color("3D2E2A")
const RAW := Color("F6E7C8")
const BAKED := Color("C98A4B")
const COUNTER_Y := 734.0
const DOUGH_HOME := Vector2(300, 830)
## radius: şekil verilmiş ekmeğin yarı genişliği
const MOLDS := [
	{"shape": "ring", "pos": Vector2(660, 830), "asset": "simit", "radius": 100.0},
	{"shape": "boat", "pos": Vector2(960, 830), "asset": "pide", "radius": 135.0},
]
const OVEN := Vector2(1340, 580)
const OVEN_SIZE := Vector2(520, 468)
const CUSTOMER := Vector2(1730, 540)
const BAKE_SECONDS := 3.0
const MAX_PIECES := 6
const CUSTOMER_COUNT := 3
const CUSTOMER_COLORS := ["8CC7E0", "8DB36B", "7A5C8E", "E5624B", "F4C95D"]

var oven_glow := 0.0:
	set(v):
		oven_glow = v
		_front.queue_redraw()

var _bg: Texture2D
var _oven: Texture2D
var _baker: Node2D
var _home: Node2D
var _customer: Node2D
var _front: Node2D  # tezgâh, kalıplar ve fırın: karakterlerin önünde çizilir
var _oven_busy := false
var _served := 0


func _ready() -> void:
	_bg = Piece.tex(ASSETS + "bakery_bg.png")
	_oven = Piece.tex(ASSETS + "oven.png")

	var cam := Camera2D.new()
	cam.position = Vector2(960, 540)
	add_child(cam)

	_baker = Character.new()
	_baker.hat = true
	_baker.body_color = Color("E5624B")
	_baker.texture = Piece.tex(ASSETS + "baker.png")
	_baker.position = Vector2(300, 540)
	add_child(_baker)
	_customer = Character.new()
	_customer.position = CUSTOMER
	add_child(_customer)

	_front = Node2D.new()
	_front.draw.connect(_draw_front)
	add_child(_front)

	_home = RoundButton.new()
	_home.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/street.tscn"))
	add_child(_home)
	_place_home()

	_served = int(Save.get_toy("bakery", "served", 0))
	get_viewport().size_changed.connect(func() -> void:
		_place_home()
		queue_redraw()
		_front.queue_redraw())
	_next_customer()
	_spawn_dough()


func _spawn_dough() -> void:
	var count := 0
	for child in get_children():
		if child is Piece:
			count += 1
			if child.get_meta("stage") == "dough":
				return
	if count >= MAX_PIECES:
		return
	var p := Piece.new()
	p.color = RAW
	p.radius = 95.0
	p.texture = Piece.tex(ASSETS + "dough.png")
	p.position = DOUGH_HOME
	p.set_meta("stage", "dough")
	p.dropped.connect(_on_dropped)
	add_child(p)
	p.appear()


func _on_dropped(p: Piece) -> void:
	match String(p.get_meta("stage")):
		"dough":
			for mold: Dictionary in MOLDS:
				if p.position.distance_to(mold["pos"]) < 170.0:
					p.shape = mold["shape"]
					var tex := Piece.tex(ASSETS + String(mold["asset"]) + ".png")
					if tex != null:
						p.texture = tex
						p.radius = mold["radius"]
						p.pale = 1.0
					p.set_meta("stage", "shaped")
					p.glide_to(mold["pos"])
					p.pop()
					Sfx.play("pop")
					_spawn_dough()
					return
		"shaped":
			if not _oven_busy and p.position.distance_to(OVEN) < 260.0:
				_bake(p)
				return
		"baked":
			if p.position.distance_to(CUSTOMER) < 280.0:
				_give(p)
				return
	Sfx.play("drop")


func _bake(p: Piece) -> void:
	_oven_busy = true
	p.draggable = false
	p.set_meta("stage", "baking")
	Sfx.play("pop")
	var t := create_tween()
	t.tween_property(p, "position", OVEN + Vector2(0, 10), 0.5).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(p, "scale", Vector2(0.6, 0.6), 0.5)
	t.parallel().tween_property(self, "oven_glow", 1.0, 0.8)
	t.tween_property(p, "color", BAKED, BAKE_SECONDS)
	t.parallel().tween_property(p, "pale", 0.0, BAKE_SECONDS)
	t.tween_property(p, "position", Vector2(OVEN.x, DOUGH_HOME.y), 0.7).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(p, "scale", Vector2.ONE, 0.7)
	t.parallel().tween_property(self, "oven_glow", 0.0, 1.0)
	t.tween_callback(func() -> void:
		_oven_busy = false
		p.set_meta("stage", "baked")
		p.draggable = true
		p.pop()
		_baker.cheer()
		Sfx.play("ding"))


func _give(p: Piece) -> void:
	p.draggable = false
	p.set_meta("stage", "given")
	_customer.cheer()
	Sfx.play("ding")
	_served += 1
	Save.set_toy("bakery", "served", _served)
	var t := create_tween()
	t.tween_property(p, "position", CUSTOMER + Vector2(0, 90), 0.4).set_trans(Tween.TRANS_SINE)
	t.tween_interval(0.8)
	t.tween_property(p, "modulate:a", 0.0, 0.6)
	t.parallel().tween_property(_customer, "modulate:a", 0.0, 0.6)
	t.tween_callback(func() -> void:
		p.queue_free()
		_next_customer()
		_spawn_dough())


func _next_customer() -> void:
	_customer.body_color = Color(String(CUSTOMER_COLORS[_served % CUSTOMER_COLORS.size()]))
	_customer.texture = Piece.tex(ASSETS + "customer_%d.png" % (_served % CUSTOMER_COUNT + 1))
	create_tween().tween_property(_customer, "modulate:a", 1.0, 0.6)


## Ev düğmesi her ekran oranında sol üst köşede durur.
func _place_home() -> void:
	var view := get_viewport_rect().size
	_home.position = Vector2(960.0 - maxf(1920.0, view.x) / 2.0 + 110.0, 540.0 - maxf(1080.0, view.y) / 2.0 + 110.0)


## Arka planın çizileceği alan: 16:9'dan geniş ekranlarda yatayda yayılır.
func _bg_rect() -> Rect2:
	var w := maxf(1920.0, get_viewport_rect().size.x)
	return Rect2(960.0 - w / 2.0, 0.0, w, 1080.0)


## Arka: duvar (ve varsa arka plan görseli). Karakterler bunun önünde durur.
func _draw() -> void:
	draw_rect(Rect2(-4000, -4000, 9920, 9000), Color("FBF3E2"))
	if _bg != null:
		draw_texture_rect(_bg, _bg_rect(), false)
	else:
		for y: float in [250.0, 400.0]:
			draw_rect(Rect2(520, y, 520, 18), Color("C98A4B"))


## Ön: tezgâh, kalıp izleri ve fırın. Karakterlerin bacaklarını tezgâh örter.
func _draw_front() -> void:
	_front.draw_rect(Rect2(-4000, COUNTER_Y, 9920, 220), Color("D49A58"))
	_front.draw_rect(Rect2(-4000, COUNTER_Y + 180, 9920, 4000), Color("B87438"))
	if _bg != null:
		var k := _bg.get_size().y / 1080.0
		var src := Rect2(0, COUNTER_Y * k, _bg.get_size().x, _bg.get_size().y - COUNTER_Y * k)
		var area := _bg_rect()
		_front.draw_texture_rect_region(_bg, Rect2(area.position.x, COUNTER_Y, area.size.x, 1080 - COUNTER_Y), src)

	# Kalıplar: hamurun bırakılacağı soluk şekiller
	var hint := Color(INK, 0.22)
	_front.draw_arc(MOLDS[0]["pos"], 55.0, 0.0, TAU, 48, hint, 8.0, true)
	_front.draw_arc(MOLDS[0]["pos"], 100.0, 0.0, TAU, 48, hint, 8.0, true)
	_front.draw_set_transform(MOLDS[1]["pos"], 0.0, Vector2(1.35, 0.62))
	_front.draw_arc(Vector2.ZERO, 100.0, 0.0, TAU, 48, hint, 9.0, true)
	_front.draw_set_transform(Vector2.ZERO)

	# Fırın
	if _oven != null:
		_front.draw_texture_rect(_oven, Rect2(OVEN - OVEN_SIZE / 2.0, OVEN_SIZE), false)
		_front.draw_circle(OVEN + Vector2(0, 20), 105.0, Color(1.0, 0.85, 0.45, oven_glow * 0.45))
		return
	_front.draw_circle(OVEN + Vector2(0, -80), 236.0, INK)
	_front.draw_circle(OVEN + Vector2(0, -80), 230.0, Color("E3CDAE"))
	var body := Rect2(OVEN.x - 230, OVEN.y - 80, 460, 240)
	_front.draw_rect(body, Color("E3CDAE"))
	_front.draw_rect(body, INK, false, 6.0)
	_front.draw_rect(Rect2(OVEN.x - 224, OVEN.y - 90, 448, 20), Color("E3CDAE"))
	var mouth := Color("5A3A2A").lerp(Color("F4A340"), oven_glow)
	_front.draw_circle(OVEN, 136.0, INK)
	_front.draw_circle(OVEN, 130.0, mouth)
	_front.draw_rect(Rect2(OVEN.x - 136, OVEN.y, 272, 130), INK)
	_front.draw_rect(Rect2(OVEN.x - 130, OVEN.y, 260, 124), mouth)
