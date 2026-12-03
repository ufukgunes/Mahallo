extends Node2D
## Ana mahalle sokağı. Yatay kaydırılır; her dükkân büyük bir dokunma alanıdır.
## Uyku vakti geldiyse akşam olur ve dükkânlar kapanır.

const Shop := preload("res://scripts/shop.gd")
const RoundButton := preload("res://scripts/round_button.gd")

const WORLD_W := 4460.0
const GROUND_Y := 890.0
const ASSETS := "res://assets/street/"
const Piece := preload("res://scripts/piece.gd")
const TAP_SLOP := 24.0
const NIGHT_TINT := Color("5A5E8C")
const SHOPS := [
	{"id": "", "x": 380.0, "color": "8CC7E0", "asset": "house_1"},
	{"id": "bakery", "x": 1000.0, "color": "F4C95D", "icon": "ring", "asset": "shop_bakery", "scene": "res://scenes/toys/bakery.tscn"},
	{"id": "", "x": 1620.0, "color": "B9A3C7", "asset": "house_2"},
	{"id": "market", "x": 2240.0, "color": "8DB36B", "icon": "circle", "asset": "shop_market", "scene": "res://scenes/toys/market.tscn"},
	{"id": "florist", "x": 2860.0, "color": "B9A3C7", "icon": "flower", "asset": "shop_florist", "scene": "res://scenes/toys/florist.tscn"},
	{"id": "", "x": 3460.0, "color": "F2A999", "asset": "house_3"},
	{"id": "", "x": 4060.0, "color": "F2A999", "asset": "house_4"},
]

var night := 0.0:  # 0 gündüz, 1 gece
	set(v):
		night = v
		_tint.color = Color.WHITE.lerp(NIGHT_TINT, v)
		queue_redraw()

var _bg: Texture2D
var _cam: Camera2D
var _tint: CanvasModulate
var _shops: Array = []
var _scenes: Dictionary = {}
var _pressed := false
var _moved := 0.0
var _leaving := false


func _ready() -> void:
	_bg = Piece.tex(ASSETS + "street_bg.png")
	_tint = CanvasModulate.new()
	add_child(_tint)
	_cam = Camera2D.new()
	_cam.position = Vector2(float(Save.data.get("street_x", 960.0)), 540.0)
	add_child(_cam)

	for d: Dictionary in SHOPS:
		var shop := Shop.new()
		shop.toy_id = d["id"]
		shop.wall = Color(String(d["color"]))
		shop.icon = d.get("icon", "")
		shop.texture = Piece.tex(ASSETS + String(d.get("asset", "")) + ".png")
		shop.position = Vector2(d["x"], GROUND_Y)
		add_child(shop)
		_shops.append(shop)
		if d.has("scene"):
			_scenes[d["id"]] = d["scene"]

	var layer := CanvasLayer.new()
	add_child(layer)
	var gear := RoundButton.new()
	gear.icon = "gear"
	gear.radius = 50.0
	gear.position = Vector2(90, 90)
	gear.modulate.a = 0.6
	gear.pressed.connect(_open_gate)
	layer.add_child(gear)

	if Bedtime.is_night:
		_fall_asleep()


func _fall_asleep() -> void:
	Sfx.play("sleep")
	var t := create_tween()
	t.tween_property(self, "night", 1.0, 4.0).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void:
		for shop: Node2D in _shops:
			shop.lights_on = false)


func _unhandled_input(event: InputEvent) -> void:
	if _leaving:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_pressed = true
			_moved = 0.0
		elif _pressed:
			_pressed = false
			if _moved < TAP_SLOP:
				_tap(make_input_local(event).position)
	elif event is InputEventMouseMotion and _pressed:
		_moved += absf(event.relative.x)
		var half := get_viewport_rect().size.x / 2.0
		_cam.position.x = clampf(_cam.position.x - event.relative.x, half, maxf(half, WORLD_W - half))
		queue_redraw()


func _tap(point: Vector2) -> void:
	for shop: Node2D in _shops:
		if not shop.hit(point):
			continue
		shop.wobble()
		if Bedtime.is_night:
			Sfx.play("sleep")
		elif _scenes.has(shop.toy_id) and Store.is_unlocked(shop.toy_id):
			Sfx.play("ding")
			_leave(_scenes[shop.toy_id])
		else:
			Sfx.play("tap")
		return


func _open_gate() -> void:
	_leave("res://scenes/parent_gate.tscn")


func _leave(scene: String) -> void:
	if _leaving:
		return
	_leaving = true
	Save.data["street_x"] = _cam.position.x
	Save.save_game()
	await get_tree().create_timer(0.5).timeout
	get_tree().change_scene_to_file(scene)


func _draw() -> void:
	var left := -8000.0
	var wide := WORLD_W + 16000.0
	if _bg != null:
		# Gökyüzü ve yol renkleri görselin dışına taşan alanları doldurur; görsel
		# yan yana, biri aynalı döşenir ki ek yeri görünmesin.
		draw_rect(Rect2(left, -4000.0, wide, 4500.0), Color("93CBE2"))
		draw_rect(Rect2(left, 500.0, wide, 4500.0), Color("E5BC7E"))
		for i in range(-2, 4):
			var x := i * 1920.0
			if i % 2 == 0:
				draw_texture_rect(_bg, Rect2(x, 0.0, 1920.0, 1080.0), false)
			else:
				draw_set_transform(Vector2(x + 1920.0, 0.0), 0.0, Vector2(-1.0, 1.0))
				draw_texture_rect(_bg, Rect2(0.0, 0.0, 1920.0, 1080.0), false)
				draw_set_transform(Vector2.ZERO)
	else:
		draw_rect(Rect2(left, -4000.0, wide, 4000.0 + GROUND_Y), Color("BFE0EC"))
		draw_rect(Rect2(left, GROUND_Y, wide, 110.0), Color("EADBC2"))
		draw_rect(Rect2(left, GROUND_Y + 110.0, wide, 4000.0), Color("C9B79C"))
	if night > 0.0:
		var moon := _cam.position + Vector2(560.0, -360.0)
		draw_circle(moon, 90.0, Color(2.7, 2.5, 1.5, night))  # parlak: CanvasModulate karartmasını dengeler