extends "res://scripts/toy_base.gd"
## Çiçekçi: su kabını saksıya sürükle -> tohum filizlenir, tomurcuklanır, çiçek açar
## -> açan çiçeği vazoya taşı -> vazo dolunca çiçekçi sevinir ve vazo boşalır.
## Başarısızlık yok; boşa bırakılan çiçek saksısına, su kabı yerine döner.
## Görseller assets/florist/ altından yüklenir; eksik olan yer tutucu şekille çizilir.

const Piece := preload("res://scripts/piece.gd")
const Character := preload("res://scripts/character.gd")

const ASSETS := "res://assets/florist/"
const INK := Color("3D2E2A")
const LEAF := Color("8DB36B")
const WATER := Color("8CC7E0")
const COUNTER_Y := 757.0
const CAN_HOME := Vector2(560, 850)
const POT_Y := 815.0  # saksı tabanı; saksılar tezgâhın üstünde durur
const POT_SIZE := Vector2(210, 180)
const POTS := [
	{"x": 860.0, "color": "E5624B", "asset": "flower_red", "bud": "bud_red"},
	{"x": 1130.0, "color": "F4C95D", "asset": "flower_yellow", "bud": "bud_yellow"},
	{"x": 1400.0, "color": "7A5C8E", "asset": "flower_plum", "bud": "bud_plum"},
]
const BLOOM := 3  # çiçeğin açtığı aşama (0 toprak, 1 filiz, 2 tomurcuk)
const BLOOM_RADIUS := 175.0
const VASE := Vector2(1700, 880)  # vazo tabanı
const VASE_SIZE := Vector2(230, 270)
const VASE_FULL := 5

## Su damlalarının ilerleyişi; dökme sırasında 0'dan yukarı sayar.
var drops := 0.0:
	set(v):
		drops = v
		_front.queue_redraw()

var _bg: Texture2D
var _pot: Texture2D
var _vase: Texture2D
var _sprout: Texture2D
var _buds: Array[Texture2D] = []  # saksı sırasına göre; çiçeğin rengini önceden gösterir
var _florist: Node2D
var _can: Piece
var _front: Node2D  # tezgâh, filizler, damlalar: nesnelerin arkasında
var _top: Node2D  # saksılar ve vazo: sapları örtmek için nesnelerin önünde
var _stages: Array[int] = [0, 0, 0]
var _blooms: Array = [null, null, null]
var _in_vase: Array = []
var _pouring := -1  # su dökülen saksının sırası; yoksa -1
var _bouquets := 0


func _ready() -> void:
	_bg = Piece.tex(ASSETS + "florist_bg.png")
	_pot = Piece.tex(ASSETS + "pot.png")
	_vase = Piece.tex(ASSETS + "vase.png")
	_sprout = Piece.tex(ASSETS + "sprout.png")
	for d: Dictionary in POTS:
		var bud := Piece.tex(ASSETS + String(d["bud"]) + ".png")
		_buds.append(bud if bud != null else Piece.tex(ASSETS + "bud.png"))
	_add_camera()

	_florist = Character.new()
	_florist.body_color = Color("8DB36B")
	_florist.texture = Piece.tex(ASSETS + "florist.png")
	_florist.position = Vector2(250, 585)
	add_child(_florist)

	_front = Node2D.new()
	_front.draw.connect(_draw_front)
	add_child(_front)
	_top = Node2D.new()
	_top.z_index = 5
	_top.draw.connect(_draw_top)
	add_child(_top)

	_can = Piece.new()
	_can.shape = "boat"
	_can.color = WATER
	_can.radius = 140.0
	_can.texture = Piece.tex(ASSETS + "watering_can.png")
	_can.position = CAN_HOME
	_can.z_index = 6
	_can.dropped.connect(_on_can_dropped)
	add_child(_can)

	_add_home_button()
	_home.z_index = 10
	_bouquets = int(Save.get_toy("florist", "bouquets", 0))


func _view_changed() -> void:
	_front.queue_redraw()


func _pot_top(index: int) -> Vector2:
	return Vector2(POTS[index]["x"], POT_Y - POT_SIZE.y)


func _bloom_home(index: int) -> Vector2:
	return _pot_top(index) + Vector2(0.0, -BLOOM_RADIUS + 70.0)


func _on_can_dropped(_p: Piece) -> void:
	if _pouring < 0:
		for i in POTS.size():
			if _stages[i] < BLOOM and _can.position.distance_to(_pot_top(i) + Vector2(0, -80)) < 230.0:
				_water(i)
				return
	Sfx.play("drop")
	_can.glide_to(CAN_HOME, 0.6)


func _water(index: int) -> void:
	_pouring = index
	_can.draggable = false
	Sfx.play("pick")
	var t := create_tween()
	t.tween_property(_can, "position", _pot_top(index) + Vector2(-170, -230), 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_property(_can, "rotation", 0.5, 0.4).set_trans(Tween.TRANS_SINE)
	t.tween_property(self, "drops", 2.0, 1.4).from(0.0)
	t.tween_callback(_grow.bind(index))
	t.tween_property(_can, "rotation", 0.0, 0.4).set_trans(Tween.TRANS_SINE)
	t.tween_property(_can, "position", CAN_HOME, 0.7).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void: _can.draggable = true)


func _grow(index: int) -> void:
	_pouring = -1
	drops = 0.0
	_stages[index] += 1
	if _stages[index] < BLOOM:
		Sfx.play("pop")
		return
	var d: Dictionary = POTS[index]
	var p := Piece.new()
	p.color = Color(String(d["color"]))
	p.radius = BLOOM_RADIUS
	p.texture = Piece.tex(ASSETS + String(d["asset"]) + ".png")
	if p.texture == null:
		p.radius = 70.0
	p.position = _bloom_home(index)
	p.set_meta("pot", index)
	p.dropped.connect(_on_bloom_dropped)
	add_child(p)
	_blooms[index] = p
	p.appear()
	_florist.cheer()
	Sfx.play("ding")


func _on_bloom_dropped(p: Piece) -> void:
	var index := int(p.get_meta("pot"))
	if _in_vase.size() < VASE_FULL and p.position.distance_to(VASE + Vector2(0, -VASE_SIZE.y - 60.0)) < 280.0:
		_to_vase(p, index)
		return
	Sfx.play("drop")
	p.glide_to(_bloom_home(index), 0.6)


func _to_vase(p: Piece, index: int) -> void:
	p.draggable = false
	_blooms[index] = null
	_stages[index] = 0
	_front.queue_redraw()
	var slot := _in_vase.size() - (VASE_FULL - 1) / 2.0  # -2 .. 2
	_in_vase.append(p)
	var t := create_tween()
	t.tween_property(p, "position", VASE + Vector2(slot * 52.0, -VASE_SIZE.y - 80.0 + absf(slot) * 24.0), 0.5).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(p, "rotation", slot * 0.2, 0.5)
	Sfx.play("pop")
	if _in_vase.size() == VASE_FULL:
		_bouquet_done()


func _bouquet_done() -> void:
	_bouquets += 1
	Save.set_toy("florist", "bouquets", _bouquets)
	var flowers := _in_vase.duplicate()
	var t := create_tween()
	t.tween_interval(0.8)
	t.tween_callback(func() -> void:
		_florist.cheer()
		Sfx.play("ding"))
	t.tween_interval(2.2)
	for i in flowers.size():
		var fade := t if i == 0 else t.parallel()
		fade.tween_property(flowers[i], "modulate:a", 0.0, 0.8)
	t.tween_callback(func() -> void:
		for p: Piece in flowers:
			p.queue_free()
		_in_vase.clear())


## Arka: duvar (ve varsa arka plan görseli). Çiçekçi bunun önünde durur.
func _draw() -> void:
	draw_rect(Rect2(-4000, -4000, 9920, 9000), Color("DFF1F4"))
	if _bg != null:
		draw_texture_rect(_bg, _bg_rect(), false)
		_draw_bg_edge(self, _bg, true)


## Tezgâh, büyüyen filizler ve su damlaları.
func _draw_front() -> void:
	_front.draw_rect(Rect2(-4000, COUNTER_Y, 9920, 220), Color("D49A58"))
	_front.draw_rect(Rect2(-4000, COUNTER_Y + 190, 9920, 4000), Color("FBF3E2"))
	if _bg != null:
		var k := _bg.get_size().y / 1080.0
		var area := _bg_rect()
		var src := Rect2(0, COUNTER_Y * k, _bg.get_size().x, _bg.get_size().y - COUNTER_Y * k)
		_front.draw_texture_rect_region(_bg, Rect2(area.position.x, COUNTER_Y, area.size.x, 1080 - COUNTER_Y), src)
		_draw_bg_edge(_front, _bg, false)

	for i in POTS.size():
		var base := _pot_top(i) + Vector2(0, 30)  # toprağın biraz içinden başlar
		var color := Color(String(POTS[i]["color"]))
		match _stages[i]:
			1:
				_plant(_sprout, base, 110.0, 70.0, color, false)
			2:
				_plant(_buds[i], base, 190.0, 150.0, color, true)
			BLOOM:
				# Yer tutucu çiçeğin sapı yoktur; saksıdayken sap burada çizilir.
				var bloom: Piece = _blooms[i]
				if bloom != null and bloom.texture == null:
					_front.draw_line(base, bloom.position, LEAF, 12.0, true)

	if _pouring >= 0:
		var from := _can.position + Vector2(150, 40)
		var to := _pot_top(_pouring) + Vector2(0, 10)
		for k in 3:
			var phase := fmod(drops + k / 3.0, 1.0)
			_front.draw_circle(from.lerp(to, phase), 10.0, WATER)


## Filiz ya da tomurcuk: görsel varsa onu, yoksa basit bir sap ve yaprak çizer.
func _plant(tex: Texture2D, base: Vector2, tex_height: float, stem: float, color: Color, bud: bool) -> void:
	if tex != null:
		var size := tex.get_size() * (tex_height / tex.get_size().y)
		_front.draw_texture_rect(tex, Rect2(base.x - size.x / 2.0, base.y - size.y, size.x, size.y), false)
		return
	var tip := base + Vector2(0, -stem)
	_front.draw_line(base, tip, LEAF, 12.0, true)
	_front.draw_circle(base + Vector2(-22, -stem * 0.55), 16.0, LEAF)
	_front.draw_circle(base + Vector2(22, -stem * 0.75), 16.0, LEAF)
	if bud:
		_front.draw_circle(tip, 26.0, INK)
		_front.draw_circle(tip, 22.0, color)


## Saksılar ve vazo: çiçek saplarını örtmek için nesnelerin önünde çizilir.
func _draw_top() -> void:
	for i in POTS.size():
		var x: float = POTS[i]["x"]
		if _pot != null:
			var size := _pot.get_size() * (POT_SIZE.x / _pot.get_size().x)
			_top.draw_texture_rect(_pot, Rect2(x - size.x / 2.0, POT_Y - size.y, size.x, size.y), false)
			continue
		var pot := PackedVector2Array([
			Vector2(x - POT_SIZE.x / 2.0, POT_Y - POT_SIZE.y), Vector2(x + POT_SIZE.x / 2.0, POT_Y - POT_SIZE.y),
			Vector2(x + POT_SIZE.x * 0.36, POT_Y), Vector2(x - POT_SIZE.x * 0.36, POT_Y),
		])
		_top.draw_colored_polygon(pot, Color("C98A4B"))
		pot.append(pot[0])
		_top.draw_polyline(pot, INK, 6.0, true)

	if _vase != null:
		var size := _vase.get_size() * (VASE_SIZE.y / _vase.get_size().y)
		_top.draw_texture_rect(_vase, Rect2(VASE.x - size.x / 2.0, VASE.y - size.y, size.x, size.y), false)
		return
	var vase := PackedVector2Array([
		VASE + Vector2(-70, -VASE_SIZE.y), VASE + Vector2(70, -VASE_SIZE.y),
		VASE + Vector2(VASE_SIZE.x / 2.0, -VASE_SIZE.y * 0.45), VASE + Vector2(80, 0),
		VASE + Vector2(-80, 0), VASE + Vector2(-VASE_SIZE.x / 2.0, -VASE_SIZE.y * 0.45),
	])
	_top.draw_colored_polygon(vase, WATER)
	vase.append(vase[0])
	_top.draw_polyline(vase, INK, 6.0, true)
