extends Node2D
## Pazar Tezgâhı: meyve-sebzeleri kasalara diz, teraziye koy, sepete at.
## Yanlış yer yok; her bırakış bir tepki alır. Rengi tutan kasa ekstra çınlar.

const Piece := preload("res://scripts/piece.gd")
const Balance := preload("res://scripts/balance.gd")
const RoundButton := preload("res://scripts/round_button.gd")

const INK := Color("3D2E2A")
## group: eşleşen kasanın sırası
const PRODUCE := [
	{"id": "tomato", "color": "E5624B", "shape": "circle", "group": 0},
	{"id": "apple", "color": "EE8A77", "shape": "circle", "group": 0},
	{"id": "orange", "color": "F2A65A", "shape": "circle", "group": 1},
	{"id": "banana", "color": "F4C95D", "shape": "boat", "group": 1},
	{"id": "pepper", "color": "8DB36B", "shape": "tall", "group": 2},
	{"id": "eggplant", "color": "7A5C8E", "shape": "tall", "group": 3},
]
const CRATE_COLORS := ["E5624B", "F4C95D", "8DB36B", "7A5C8E"]
const CRATE_SIZE := Vector2(200, 190)
const CRATE_Y := 830.0
const SHELF_Y := 440.0
const BALANCE_POS := Vector2(1250, 1020)
const BASKET := Vector2(1740, 850)
const ASSETS := "res://assets/market/"
## Arka plan görselinde tentenin kapladığı yükseklik (1080 üzerinden)
const AWNING_H := 240.0

var _balance: Node2D
var _home: Node2D
var _crate: Texture2D
var _bg: Texture2D
var _basket: Texture2D
var _pans := {-1: [], 1: []}
var _collected := 0


func _ready() -> void:
	_bg = Piece.tex(ASSETS + "market_bg.png")
	_basket = Piece.tex(ASSETS + "basket.png")
	_crate = Piece.tex(ASSETS + "crate.png")
	var cam := Camera2D.new()
	cam.position = Vector2(960, 540)
	add_child(cam)

	_balance = Balance.new()
	_balance.position = BALANCE_POS
	add_child(_balance)

	for i in PRODUCE.size():
		var d: Dictionary = PRODUCE[i]
		var p := Piece.new()
		p.shape = d["shape"]
		p.color = Color(String(d["color"]))
		p.radius = 80.0
		p.texture = Piece.tex(ASSETS + String(d["id"]) + ".png")
		p.stem = p.texture == null
		p.position = Vector2(340.0 + i * 250.0, SHELF_Y)
		p.set_meta("home", p.position)
		p.set_meta("group", d["group"])
		p.picked.connect(_on_picked)
		p.dropped.connect(_on_dropped)
		add_child(p)

	_home = RoundButton.new()
	_home.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/street.tscn"))
	add_child(_home)
	_place_home()

	_collected = int(Save.get_toy("market", "collected", 0))
	get_viewport().size_changed.connect(func() -> void:
		_place_home()
		queue_redraw())


func _crate_rect(index: int) -> Rect2:
	return Rect2(Vector2(110.0 + index * 220.0, CRATE_Y - CRATE_SIZE.y / 2.0), CRATE_SIZE)


func _process(_delta: float) -> void:
	# Kefedeki nesneler kefeyle birlikte hareket eder.
	for side: int in _pans:
		var items: Array = _pans[side]
		for i in items.size():
			var offset := Vector2((i - (items.size() - 1) / 2.0) * 105.0, -75.0)
			items[i].position = _balance.position + _balance.pan_pos(side) + offset


func _on_picked(p: Piece) -> void:
	for side: int in _pans:
		_pans[side].erase(p)
	_retilt()


func _on_dropped(p: Piece) -> void:
	var pos := p.position
	if pos.distance_to(BASKET) < 180.0:
		_to_basket(p)
		return
	for side: int in _pans:
		if pos.distance_to(_balance.position + _balance.pan_pos(side)) < 160.0 and _pans[side].size() < 2:
			_pans[side].append(p)
			_retilt()
			Sfx.play("pop")
			return
	for i in CRATE_COLORS.size():
		if _crate_rect(i).grow(30.0).has_point(pos):
			p.glide_to(Vector2(clampf(pos.x, _crate_rect(i).position.x + 60.0, _crate_rect(i).end.x - 60.0), CRATE_Y - 20.0), 0.3)
			p.pop()
			Sfx.play("ding" if int(p.get_meta("group")) == i else "pop")
			return
	Sfx.play("drop")


func _retilt() -> void:
	var target := clampf((_pans[1].size() - _pans[-1].size()) * 0.13, -0.3, 0.3)
	create_tween().tween_property(_balance, "tilt", target, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _to_basket(p: Piece) -> void:
	p.draggable = false
	Sfx.play("ding")
	_collected += 1
	Save.set_toy("market", "collected", _collected)
	var t := create_tween()
	t.tween_property(p, "position", BASKET + Vector2(0, -20), 0.4).set_trans(Tween.TRANS_SINE)
	t.tween_property(p, "modulate:a", 0.0, 0.5)
	t.tween_interval(1.0)
	t.tween_callback(func() -> void:
		p.position = p.get_meta("home")
		p.draggable = true
		p.appear())


## Ev düğmesi her ekran oranında sol üst köşede durur.
func _place_home() -> void:
	var view := get_viewport_rect().size
	_home.position = Vector2(960.0 - maxf(1920.0, view.x) / 2.0 + 110.0, 540.0 - maxf(1080.0, view.y) / 2.0 + 110.0)


## Arka planın çizileceği alan: 16:9'dan geniş ekranlarda yatayda yayılır.
func _bg_rect() -> Rect2:
	var w := maxf(1920.0, get_viewport_rect().size.x)
	return Rect2(960.0 - w / 2.0, 0.0, w, 1080.0)


func _draw() -> void:
	# Gökyüzü ve zemin (görselin dışına taşan alanlar için), sonra arka plan
	draw_rect(Rect2(-4000, -4000, 9920, 4000 + 567), Color("93CBE2"))
	draw_rect(Rect2(-4000, 567, 9920, 4000), Color("F9D9AA"))
	if _bg != null:
		var area := _bg_rect()
		draw_texture_rect(_bg, area, false)
		# 16:9'dan uzun ekranlarda (tablet) tente ekranın üst kenarına kadar uzatılır.
		var top := 540.0 - get_viewport_rect().size.y / 2.0
		if top < 0.0:
			var src := Rect2(0.0, 0.0, _bg.get_size().x, _bg.get_size().y * AWNING_H / 1080.0)
			draw_texture_rect_region(_bg, Rect2(area.position.x, top, area.size.x, AWNING_H - top), src)
	else:
		for i in 9:
			draw_rect(Rect2(150.0 + i * 180.0, 0, 180, 130), Color("E5624B") if i % 2 == 0 else Color("FFF6E9"))
		draw_rect(Rect2(150, 0, 1620, 130), INK, false, 6.0)
		draw_rect(Rect2(150, SHELF_Y + 80.0, 1620, 60), Color("C98A4B"))
		draw_rect(Rect2(150, SHELF_Y + 80.0, 1620, 60), INK, false, 6.0)

	# Kasalar: renkli şerit hangi renge ait olduğunu gösterir
	for i in CRATE_COLORS.size():
		var r := _crate_rect(i)
		if _crate != null:
			var size := Vector2(r.size.x + 24.0, (r.size.x + 24.0) * _crate.get_size().y / _crate.get_size().x)
			var dest := Rect2(r.get_center() - size / 2.0, size)
			draw_texture_rect(_crate, dest, false)
			var band := Rect2(dest.position + Vector2(size.x * 0.12, size.y * 0.235), Vector2(size.x * 0.76, size.y * 0.2))
			draw_rect(band, Color(String(CRATE_COLORS[i])))
			draw_rect(band, INK, false, 4.0)
			continue
		draw_rect(r, Color("D9A871"))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 44.0)), Color(String(CRATE_COLORS[i])))
		draw_rect(r, INK, false, 6.0)

	# Sepet
	if _basket != null:
		var size := _basket.get_size() * (340.0 / _basket.get_size().x)
		draw_texture_rect(_basket, Rect2(BASKET - size / 2.0, size), false)
		return
	draw_arc(BASKET + Vector2(0, -60), 120.0, PI, TAU, 24, INK, 12.0, true)
	var basket := PackedVector2Array([BASKET + Vector2(-160, -60), BASKET + Vector2(160, -60), BASKET + Vector2(120, 110), BASKET + Vector2(-120, 110)])
	draw_colored_polygon(basket, Color("C98A4B"))
	basket.append(basket[0])
	draw_polyline(basket, INK, 6.0, true)