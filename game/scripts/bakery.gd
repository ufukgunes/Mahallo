extends Node2D
## Mahalle Fırını: hamuru sürükle -> kalıpta şekil ver (simit/pide) -> fırına koy
## -> pişince müşteriye uzat. Başarısızlık yok; her bırakış bir tepki alır.

const Piece := preload("res://scripts/piece.gd")
const Character := preload("res://scripts/character.gd")
const RoundButton := preload("res://scripts/round_button.gd")

const INK := Color("3D2E2A")
const RAW := Color("F6E7C8")
const BAKED := Color("C98A4B")
const DOUGH_HOME := Vector2(300, 860)
const MOLDS := [
	{"shape": "ring", "pos": Vector2(660, 860)},
	{"shape": "boat", "pos": Vector2(960, 860)},
]
const OVEN := Vector2(1340, 600)
const CUSTOMER := Vector2(1730, 560)
const BAKE_SECONDS := 3.0
const MAX_PIECES := 6
const CUSTOMER_COLORS := ["8CC7E0", "8DB36B", "7A5C8E", "E5624B", "F4C95D"]

var oven_glow := 0.0:
	set(v):
		oven_glow = v
		queue_redraw()

var _baker: Node2D
var _customer: Node2D
var _oven_busy := false
var _served := 0


func _ready() -> void:
	var cam := Camera2D.new()
	cam.position = Vector2(960, 540)
	add_child(cam)

	_baker = Character.new()
	_baker.hat = true
	_baker.body_color = Color("E5624B")
	_baker.position = Vector2(300, 480)
	add_child(_baker)
	_customer = Character.new()
	_customer.position = CUSTOMER
	add_child(_customer)

	var home := RoundButton.new()
	home.position = Vector2(110, 110)
	home.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/street.tscn"))
	add_child(home)

	_served = int(Save.get_toy("bakery", "served", 0))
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
	p.radius = 85.0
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
	t.tween_property(p, "position", OVEN + Vector2(0, 40), 0.5).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(self, "oven_glow", 1.0, 0.8)
	t.tween_property(p, "color", BAKED, BAKE_SECONDS)
	t.tween_property(p, "position", OVEN + Vector2(0, 260), 0.7).set_trans(Tween.TRANS_SINE)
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
		p.free()
		_next_customer()
		_spawn_dough())


func _next_customer() -> void:
	_customer.body_color = Color(String(CUSTOMER_COLORS[_served % CUSTOMER_COLORS.size()]))
	create_tween().tween_property(_customer, "modulate:a", 1.0, 0.6)


func _draw() -> void:
	# Duvar, raflar, tezgâh
	draw_rect(Rect2(-4000, -4000, 9920, 4700), Color("FBE8CC"))
	for y: float in [250.0, 400.0]:
		draw_rect(Rect2(520, y, 520, 18), Color("C98A4B"))
	draw_rect(Rect2(-4000, 700, 9920, 4000), Color("D9A871"))
	draw_rect(Rect2(-4000, 700, 9920, 28), Color("C98A4B"))

	# Kalıplar: hamurun bırakılacağı soluk şekiller
	var hint := Color(INK, 0.25)
	draw_arc(MOLDS[0]["pos"], 62.0, 0.0, TAU, 48, hint, 8.0, true)
	draw_arc(MOLDS[0]["pos"], 110.0, 0.0, TAU, 48, hint, 8.0, true)
	draw_set_transform(MOLDS[1]["pos"], 0.0, Vector2(1.45, 0.65))
	draw_arc(Vector2.ZERO, 100.0, 0.0, TAU, 48, hint, 9.0, true)
	draw_set_transform(Vector2.ZERO)

	# Fırın
	draw_circle(OVEN + Vector2(0, -80), 236.0, INK)
	draw_circle(OVEN + Vector2(0, -80), 230.0, Color("E3CDAE"))
	var body := Rect2(OVEN.x - 230, OVEN.y - 80, 460, 240)
	draw_rect(body, Color("E3CDAE"))
	draw_rect(body, INK, false, 6.0)
	draw_rect(Rect2(OVEN.x - 224, OVEN.y - 90, 448, 20), Color("E3CDAE"))
	var mouth := Color("5A3A2A").lerp(Color("F4A340"), oven_glow)
	draw_circle(OVEN + Vector2(0, 0), 136.0, INK)
	draw_circle(OVEN + Vector2(0, 0), 130.0, mouth)
	draw_rect(Rect2(OVEN.x - 136, OVEN.y, 272, 130), INK)
	draw_rect(Rect2(OVEN.x - 130, OVEN.y, 260, 124), mouth)
