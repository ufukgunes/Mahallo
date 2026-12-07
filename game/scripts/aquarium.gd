extends "res://scripts/toy_base.gd"
## Akvaryum: balıklar ağır ağır yüzer. Yem kutusunu akvaryumun üstüne sürükle -> yem
## dökülür, balıklar gelip yer. Suya dokun -> kabarcıklar yükselir. Balığa dokun ->
## balık kıpırdayıp kaçar. Kazanma ya da bitiş yok.
## Görseller assets/aquarium/ altından yüklenir; eksik olan yer tutucu şekille çizilir.

const Piece := preload("res://scripts/piece.gd")
const Character := preload("res://scripts/character.gd")

const ASSETS := "res://assets/aquarium/"
const INK := Color("3D2E2A")
const WATER := Color("8CC7E0")
const COUNTER_Y := 785.0
## Akvaryum görselinin (tank.png) çizildiği kutu; tabanı tezgâha oturur. Su yüzeyi ve
## kum yüksekliği görseldeki çizgilere göre ayarlı; görsel değişirse bunlar da değişir.
const TANK := Rect2(640, 180, 1160, 612)
const SAND_H := 76.0
const SURFACE := 87.0  # su yüzeyi camın üstünden bu kadar aşağıda
const SHAKER_HOME := Vector2(480, 900)
const FISH := [
	{"asset": "fish_red", "color": "E5624B", "size": 170.0, "speed": 70.0},
	{"asset": "fish_yellow", "color": "F4C95D", "size": 130.0, "speed": 95.0},
	{"asset": "fish_plum", "color": "7A5C8E", "size": 200.0, "speed": 55.0},
	{"asset": "fish_yellow", "color": "F4C95D", "size": 110.0, "speed": 105.0},
	{"asset": "fish_red", "color": "E5624B", "size": 140.0, "speed": 80.0},
]
const WEEDS := [0.12, 0.72, 0.9]  # yosunların akvaryum genişliğine oranlı yeri
const FLAKES_PER_POUR := 5
const CHEER_EVERY := 5

var _bg: Texture2D
var _weed: Texture2D
var _tank: Texture2D
var _keeper: Node2D
var _shaker: Piece
var _front: Node2D
var _fish: Array = []  # {pos, target, dir, pulse, phase, rush, tex, ...FISH}
var _flakes: Array = []  # {pos, age}
var _bubbles: Array = []  # {pos, r, wobble}
var _time := 0.0
var _next_bubble := 2.0
var _pouring := false
var _fed := 0


func _ready() -> void:
	_bg = Piece.tex(ASSETS + "aquarium_bg.png")
	_weed = Piece.tex(ASSETS + "seaweed.png")
	_tank = Piece.tex(ASSETS + "tank.png")
	_add_camera()

	_keeper = Character.new()
	_keeper.body_color = Color("8CC7E0")
	_keeper.texture = Piece.tex(ASSETS + "keeper.png")
	_keeper.position = Vector2(250, 612)
	add_child(_keeper)

	_front = Node2D.new()
	_front.draw.connect(_draw_front)
	add_child(_front)

	var area := _swim_area()
	for i in FISH.size():
		var f: Dictionary = FISH[i].duplicate()
		f["tex"] = Piece.tex(ASSETS + String(f["asset"]) + ".png")
		f["pos"] = Vector2(area.position.x + area.size.x * (i + 0.5) / FISH.size(), area.position.y + area.size.y * fmod(0.3 + i * 0.37, 1.0))
		f["target"] = f["pos"]
		f["dir"] = 1.0 if i % 2 == 0 else -1.0
		f["pulse"] = 0.0
		f["rush"] = 0.0
		f["phase"] = i * 1.3
		_fish.append(f)

	_shaker = Piece.new()
	_shaker.shape = "tall"
	_shaker.color = Color("F4C95D")
	_shaker.radius = 95.0
	_shaker.texture = Piece.tex(ASSETS + "food.png")
	_shaker.position = SHAKER_HOME
	_shaker.z_index = 6
	_shaker.dropped.connect(_on_shaker_dropped)
	add_child(_shaker)

	_add_home_button()
	_home.z_index = 10
	_fed = int(Save.get_toy("aquarium", "fed", 0))


func _view_changed() -> void:
	_front.queue_redraw()


## Balıkların yüzebildiği alan: suyun içi, kumun üstü, camdan biraz içeride.
func _swim_area() -> Rect2:
	return Rect2(TANK.position.x + 110.0, TANK.position.y + SURFACE + 70.0, TANK.size.x - 220.0, TANK.size.y - SURFACE - SAND_H - 150.0)


func _random_spot() -> Vector2:
	var area := _swim_area()
	return area.position + Vector2(randf() * area.size.x, randf() * area.size.y)


func _process(delta: float) -> void:
	_time += delta
	var floor_y := TANK.end.y - SAND_H - 8.0

	for flake: Dictionary in _flakes:
		flake["age"] += delta
		if flake["pos"].y < floor_y:
			flake["pos"] += Vector2(sin(_time * 2.0 + flake["pos"].x) * 12.0, 46.0) * delta
	_flakes = _flakes.filter(func(d: Dictionary) -> bool: return d["age"] < 14.0)

	var taken: Array = []  # her yeme tek balık gider; diğerleri başka yem arar ya da gezinir
	for f: Dictionary in _fish:
		f["pulse"] = maxf(0.0, f["pulse"] - delta * 2.0)
		f["rush"] = maxf(0.0, f["rush"] - delta)
		var speed: float = f["speed"]
		var flake := {} if f["rush"] > 0.0 else _nearest_flake(f["pos"], taken)
		if not flake.is_empty():
			taken.append(flake)
			f["target"] = flake["pos"]
			speed *= 1.9
		elif f["pos"].distance_to(f["target"]) < 6.0 or not _swim_area().grow(40.0).has_point(f["target"]):
			f["target"] = _random_spot()
		if f["rush"] > 0.0:
			speed *= 3.0
		var to: Vector2 = f["target"]
		f["pos"] = (f["pos"] as Vector2).move_toward(to, speed * delta)
		if absf(to.x - f["pos"].x) > 8.0:
			f["dir"] = signf(to.x - f["pos"].x)
		if not flake.is_empty() and f["pos"].distance_to(flake["pos"]) < 34.0:
			_eat(f, flake)

	for b: Dictionary in _bubbles:
		b["pos"] += Vector2(sin(_time * 3.0 + b["wobble"]) * 18.0, -95.0) * delta
	_bubbles = _bubbles.filter(func(d: Dictionary) -> bool: return d["pos"].y > TANK.position.y + SURFACE)

	# Arada bir kumdan kendiliğinden bir kabarcık çıkar.
	_next_bubble -= delta
	if _next_bubble <= 0.0:
		_next_bubble = randf_range(2.5, 5.0)
		_bubble(Vector2(randf_range(TANK.position.x + 80.0, TANK.end.x - 80.0), floor_y), 9.0)
	_front.queue_redraw()


func _nearest_flake(from: Vector2, taken: Array) -> Dictionary:
	var best := {}
	var best_d := INF
	for flake: Dictionary in _flakes:
		if taken.has(flake):
			continue
		var d := from.distance_to(flake["pos"])
		if d < best_d:
			best_d = d
			best = flake
	return best


func _eat(f: Dictionary, flake: Dictionary) -> void:
	_flakes.erase(flake)
	f["pulse"] = 1.0
	f["target"] = _random_spot()
	Sfx.play("pop")
	_fed += 1
	if _fed % CHEER_EVERY == 0:
		_keeper.cheer()
		Sfx.play("ding")
		Save.set_toy("aquarium", "fed", _fed)


func _bubble(at: Vector2, r: float) -> void:
	_bubbles.append({"pos": at, "r": r, "wobble": randf() * TAU})


func _on_shaker_dropped(_p: Piece) -> void:
	var over_tank := _shaker.position.x > TANK.position.x - 60.0 and _shaker.position.x < TANK.end.x + 60.0 and _shaker.position.y < COUNTER_Y
	if over_tank and not _pouring:
		_pour(clampf(_shaker.position.x, TANK.position.x + 150.0, TANK.end.x - 150.0))
		return
	Sfx.play("drop")
	_shaker.glide_to(SHAKER_HOME, 0.6)


func _pour(x: float) -> void:
	_pouring = true
	_shaker.draggable = false
	Sfx.play("pick")
	var t := create_tween()
	t.tween_property(_shaker, "position", Vector2(x - 60.0, TANK.position.y - 70.0), 0.4).set_trans(Tween.TRANS_SINE)
	t.tween_property(_shaker, "rotation", 2.2, 0.35).set_trans(Tween.TRANS_SINE)
	for i in FLAKES_PER_POUR:
		t.tween_callback(func() -> void:
			_flakes.append({"pos": Vector2(x + randf_range(-110.0, 110.0), TANK.position.y + SURFACE + 6.0), "age": 0.0})
			Sfx.play("tap"))
		t.tween_interval(0.22)
	t.tween_property(_shaker, "rotation", 0.0, 0.35).set_trans(Tween.TRANS_SINE)
	t.tween_property(_shaker, "position", SHAKER_HOME, 0.7).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void:
		_shaker.draggable = true
		_pouring = false)


func _unhandled_input(event: InputEvent) -> void:
	if Pointer.kind(event) != Pointer.DOWN:
		return
	var point: Vector2 = make_input_local(event).position
	if not TANK.has_point(point):
		return
	var closest: Dictionary = {}
	var best_d := INF
	for f: Dictionary in _fish:
		var d := point.distance_to(f["pos"])
		if d < maxf(80.0, float(f["size"]) * 0.55) and d < best_d:
			best_d = d
			closest = f
	if not closest.is_empty():
		# Balık kıpırdar ve başka yere kaçar.
		closest["pulse"] = 1.0
		closest["rush"] = 1.2
		closest["target"] = _random_spot()
		_bubble(closest["pos"], 10.0)
		Sfx.play("pop")
		return
	for i in 3:
		_bubble(point + Vector2(randf_range(-26.0, 26.0), i * 30.0), 12.0 + i * 5.0)
	Sfx.play("bubble")


## Arka: duvar (ve varsa arka plan görseli). Balıkçı bunun önünde durur.
func _draw() -> void:
	draw_rect(Rect2(-4000, -4000, 9920, 9000), Color("E9F3EC"))
	if _bg != null:
		draw_texture_rect(_bg, _bg_rect(), false)
		_draw_bg_edge(self, _bg, true)


## Tezgâh ve akvaryum.
func _draw_front() -> void:
	_front.draw_rect(Rect2(-4000, COUNTER_Y, 9920, 220), Color("D49A58"))
	_front.draw_rect(Rect2(-4000, COUNTER_Y + 190, 9920, 4000), Color("FBF3E2"))
	if _bg != null:
		var k := _bg.get_size().y / 1080.0
		var area := _bg_rect()
		var src := Rect2(0, COUNTER_Y * k, _bg.get_size().x, _bg.get_size().y - COUNTER_Y * k)
		_front.draw_texture_rect_region(_bg, Rect2(area.position.x, COUNTER_Y, area.size.x, 1080 - COUNTER_Y), src)
		_draw_bg_edge(_front, _bg, false)

	# Cam, su ve kum: görsel varsa o, yoksa düz dikdörtgenler.
	var water := Rect2(TANK.position.x, TANK.position.y + SURFACE, TANK.size.x, TANK.size.y - SURFACE)
	if _tank != null:
		_front.draw_texture_rect(_tank, TANK, false)
	else:
		_front.draw_rect(water, Color("BFE3F0"))
		_front.draw_rect(Rect2(TANK.position.x, TANK.end.y - SAND_H, TANK.size.x, SAND_H), Color("F1D9A0"))

	for at: float in WEEDS:
		var base := Vector2(TANK.position.x + TANK.size.x * at, TANK.end.y - SAND_H + 14.0)
		var sway := sin(_time * 0.8 + at * 9.0) * 0.05
		_front.draw_set_transform(base, sway)
		if _weed != null:
			var size := _weed.get_size() * (300.0 / _weed.get_size().y)
			_front.draw_texture_rect(_weed, Rect2(-size.x / 2.0, -size.y, size.x, size.y), false)
		else:
			_front.draw_line(Vector2.ZERO, Vector2(0, -260), Color("8DB36B"), 26.0, true)
		_front.draw_set_transform(Vector2.ZERO)

	for flake: Dictionary in _flakes:
		var fade := clampf(14.0 - float(flake["age"]), 0.0, 1.0)
		_front.draw_circle(flake["pos"], 9.0, Color(Color("C98A4B"), fade))

	for f: Dictionary in _fish:
		_draw_fish(f)

	for b: Dictionary in _bubbles:
		_front.draw_circle(b["pos"], b["r"], Color(1, 1, 1, 0.55))
		_front.draw_arc(b["pos"], b["r"], 0.0, TAU, 20, Color(1, 1, 1, 0.9), 3.0, true)

	if _tank == null:
		# Yer tutucu su yüzeyi ve cam: en önde.
		_front.draw_line(Vector2(TANK.position.x, water.position.y), Vector2(TANK.end.x, water.position.y), Color(1, 1, 1, 0.8), 6.0)
		_front.draw_rect(TANK, INK, false, 10.0)


func _draw_fish(f: Dictionary) -> void:
	var size: float = f["size"]
	var pulse := sin(float(f["pulse"]) * PI) * 0.18
	var bob := Vector2(0.0, sin(_time * 1.4 + float(f["phase"])) * 8.0)
	# Görseller sağa bakar; sola yüzerken yatayda çevrilir.
	_front.draw_set_transform(f["pos"] + bob, 0.0, Vector2(float(f["dir"]) * (1.0 + pulse), 1.0 + pulse))
	var tex: Texture2D = f["tex"]
	if tex != null:
		var s := tex.get_size() * (size / tex.get_size().x)
		_front.draw_texture_rect(tex, Rect2(-s / 2.0, s), false)
	else:
		var color := Color(String(f["color"]))
		var tail := PackedVector2Array([Vector2(-size * 0.3, 0), Vector2(-size * 0.55, -size * 0.22), Vector2(-size * 0.55, size * 0.22)])
		_front.draw_colored_polygon(tail, color)
		var body := PackedVector2Array()
		for i in 32:
			var a := TAU * i / 32.0
			body.append(Vector2(cos(a) * size * 0.38, sin(a) * size * 0.25))
		_front.draw_colored_polygon(body, color)
		body.append(body[0])
		_front.draw_polyline(body, INK, 5.0, true)
		_front.draw_circle(Vector2(size * 0.2, -size * 0.06), 7.0, INK)
	_front.draw_set_transform(Vector2.ZERO)
