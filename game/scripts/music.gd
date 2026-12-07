extends "res://scripts/toy_base.gd"
## Müzik Dükkânı: ksilofon çubuklarına, davula ve çanlara dokun; her biri yumuşak bir
## ses verir. Parmağı çubukların üstünde kaydırınca sesler sırayla çalar. Birkaç
## parmakla (iki elle) aynı anda çalınabilir; her parmak ayrı izlenir.
## Doğru ya da yanlış nota yok; çubuklar pentatonik dizilidir, her sıra hoş duyulur.
## Görseller assets/music/ altından yüklenir; eksik olan yer tutucu şekille çizilir.

const Piece := preload("res://scripts/piece.gd")
const Character := preload("res://scripts/character.gd")

const ASSETS := "res://assets/music/"
const INK := Color("3D2E2A")
const WOOD := Color("C98A4B")
const COUNTER_Y := 757.0
const BAR_COLORS := ["E5624B", "F4C95D", "8DB36B", "8CC7E0", "7A5C8E", "EE8F7E", "F8DC92", "B3D09A"]
const BAR_X0 := 600.0
const BAR_STEP := 110.0
const BAR_W := 92.0
const BAR_BOTTOM := 700.0
const BAR_TALL := 440.0  # en kalın sesin çubuğu; her çubuk BAR_SHRINK kadar kısalır
const BAR_SHRINK := 26.0
const DRUM := Vector2(1640, 790)  # davulun tabanı
const DRUM_SIZE := Vector2(300, 230)
const BELL_Y := 250.0
const BELL_XS := [1500.0, 1650.0, 1800.0]
const BELL_R := 78.0
const CHEER_EVERY := 8

var _bg: Texture2D
var _bar: Texture2D
var _drum: Texture2D
var _bell: Texture2D
var _musician: Node2D
var _front: Node2D
var _last: Dictionary = {}  # parmak -> altındaki son çalgı; kaydırırken aynısı yeniden çalmaz
var _bar_hit: Array[float] = [0, 0, 0, 0, 0, 0, 0, 0]  # 1'den 0'a söner
var _bell_hit: Array[float] = [0, 0, 0]
var _drum_hit := 0.0
var _dots: Array = []  # yükselen renkli noktalar: {pos, color, age}
var _count := 0


func _ready() -> void:
	_bg = Piece.tex(ASSETS + "music_bg.png")
	_bar = Piece.tex(ASSETS + "bar.png")
	_drum = Piece.tex(ASSETS + "drum.png")
	_bell = Piece.tex(ASSETS + "bell.png")
	_add_camera()

	_musician = Character.new()
	_musician.body_color = Color("F4C95D")
	_musician.texture = Piece.tex(ASSETS + "musician.png")
	_musician.position = Vector2(250, 585)
	add_child(_musician)

	_front = Node2D.new()
	_front.draw.connect(_draw_front)
	add_child(_front)

	_add_home_button()
	_count = int(Save.get_toy("music", "notes", 0))


func _view_changed() -> void:
	_front.queue_redraw()


func _process(delta: float) -> void:
	var busy := _drum_hit > 0.0 or not _dots.is_empty()
	for i in _bar_hit.size():
		busy = busy or _bar_hit[i] > 0.0
		_bar_hit[i] = maxf(0.0, _bar_hit[i] - delta * 2.2)
	for i in _bell_hit.size():
		busy = busy or _bell_hit[i] > 0.0
		_bell_hit[i] = maxf(0.0, _bell_hit[i] - delta * 0.7)
	_drum_hit = maxf(0.0, _drum_hit - delta * 3.0)
	for d: Dictionary in _dots:
		d["age"] += delta
		d["pos"] += Vector2(0.0, -110.0 * delta)
	_dots = _dots.filter(func(d: Dictionary) -> bool: return d["age"] < 1.4)
	if busy:
		_front.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var finger := Pointer.finger(event)
	match Pointer.kind(event):
		Pointer.DOWN:
			_last[finger] = ""
			_touch(finger, make_input_local(event).position)
		Pointer.UP:
			_last.erase(finger)
		Pointer.MOVE:
			if _last.has(finger):
				_touch(finger, make_input_local(event).position)


func _bar_rect(i: int) -> Rect2:
	var h := BAR_TALL - i * BAR_SHRINK
	return Rect2(BAR_X0 + i * BAR_STEP - BAR_W / 2.0, BAR_BOTTOM - h, BAR_W, h)


## Noktanın altındaki çalgı: "n0".."n7" çubuk, "drum", "b0".."b2" çan; yoksa "".
func _at(point: Vector2) -> String:
	for i in BAR_COLORS.size():
		# Dokunma alanı çubuktan geniştir: aradaki boşluklar da sayılır.
		if _bar_rect(i).grow_individual(9.0, 30.0, 9.0, 30.0).has_point(point):
			return "n%d" % i
	if Rect2(DRUM.x - DRUM_SIZE.x / 2.0, DRUM.y - DRUM_SIZE.y, DRUM_SIZE.x, DRUM_SIZE.y).grow(20.0).has_point(point):
		return "drum"
	for i in BELL_XS.size():
		if point.distance_to(Vector2(BELL_XS[i], BELL_Y)) < BELL_R + 20.0:
			return "b%d" % i
	return ""


func _touch(finger: int, point: Vector2) -> void:
	var id := _at(point)
	if id == "" or id == _last[finger]:
		_last[finger] = id
		return
	_last[finger] = id
	Sfx.strike(id)
	var color := Color("F4C95D")
	var from := point
	if id == "drum":
		_drum_hit = 1.0
		color = Color("E5624B")
		from = DRUM + Vector2(0.0, -DRUM_SIZE.y)
	elif id.begins_with("b"):
		var i := int(id.substr(1))
		_bell_hit[i] = 1.0
		from = Vector2(BELL_XS[i], BELL_Y - BELL_R)
	else:
		var i := int(id.substr(1))
		_bar_hit[i] = 1.0
		color = Color(String(BAR_COLORS[i]))
		from = Vector2(_bar_rect(i).get_center().x, _bar_rect(i).position.y)
	_dots.append({"pos": from, "color": color, "age": 0.0})

	_count += 1
	if _count % CHEER_EVERY == 0:
		_musician.cheer()
		Save.set_toy("music", "notes", _count)
	_front.queue_redraw()


## Boşta ipucu: bir çubuk sessizce yaylanır.
func _hint() -> void:
	_bar_hit[randi() % _bar_hit.size()] = 1.0
	_front.queue_redraw()


## Arka: duvar (ve varsa arka plan görseli). Müzisyen bunun önünde durur.
func _draw() -> void:
	draw_rect(Rect2(-4000, -4000, 9920, 9000), Color("FBEFCB"))
	if _bg != null:
		draw_texture_rect(_bg, _bg_rect(), false)
		_draw_bg_edge(self, _bg, true)


## Tezgâh ve çalgılar.
func _draw_front() -> void:
	_front.draw_rect(Rect2(-4000, COUNTER_Y, 9920, 220), Color("D49A58"))
	_front.draw_rect(Rect2(-4000, COUNTER_Y + 190, 9920, 4000), Color("FBF3E2"))
	if _bg != null:
		var k := _bg.get_size().y / 1080.0
		var area := _bg_rect()
		var src := Rect2(0, COUNTER_Y * k, _bg.get_size().x, _bg.get_size().y - COUNTER_Y * k)
		_front.draw_texture_rect_region(_bg, Rect2(area.position.x, COUNTER_Y, area.size.x, 1080 - COUNTER_Y), src)
		_draw_bg_edge(_front, _bg, false)

	# Ksilofonun iki ahşap rayı, çubukların arkasında.
	var last := BAR_COLORS.size() - 1
	for f: float in [0.2, 0.8]:
		var a := Vector2(_bar_rect(0).position.x - 40.0, BAR_BOTTOM - BAR_TALL * f)
		var b := Vector2(_bar_rect(last).end.x + 40.0, BAR_BOTTOM - (BAR_TALL - last * BAR_SHRINK) * f)
		_front.draw_line(a, b, INK, 34.0, true)
		_front.draw_line(a, b, WOOD, 26.0, true)

	for i in BAR_COLORS.size():
		var rect := _bar_rect(i)
		var bounce := sin(_bar_hit[i] * PI) * 14.0
		rect.position.y += bounce
		var color := Color(String(BAR_COLORS[i])).lightened(_bar_hit[i] * 0.35)
		if _bar != null:
			_front.draw_texture_rect(_bar, rect, false, color)
		else:
			_front.draw_rect(rect.grow(5.0), INK)
			_front.draw_rect(rect, color)
			_front.draw_circle(Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.2), 9.0, INK)
			_front.draw_circle(Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.8), 9.0, INK)

	# Çanlar bir ipte asılıdır; vurulunca sallanır.
	_front.draw_line(Vector2(BELL_XS[0] - 110.0, BELL_Y - 170.0), Vector2(BELL_XS[2] + 110.0, BELL_Y - 170.0), INK, 8.0, true)
	for i in BELL_XS.size():
		var hang := Vector2(BELL_XS[i], BELL_Y - 170.0)
		var swing := sin(_bell_hit[i] * 14.0) * _bell_hit[i] * 0.35
		_front.draw_set_transform(hang, swing)
		_front.draw_line(Vector2.ZERO, Vector2(0.0, 170.0 - BELL_R), INK, 6.0, true)
		var c := Vector2(0.0, 170.0)
		if _bell != null:
			var size := _bell.get_size() * (BELL_R * 2.0 / _bell.get_size().y)
			_front.draw_texture_rect(_bell, Rect2(c - size / 2.0, size), false)
		else:
			_front.draw_circle(c, BELL_R, INK)
			_front.draw_circle(c, BELL_R - 6.0, Color("F4C95D"))
			_front.draw_circle(c + Vector2(0.0, BELL_R - 4.0), 16.0, INK)
		_front.draw_set_transform(Vector2.ZERO)

	# Davul: vurulunca basılır.
	var squash := sin(_drum_hit * PI) * 0.1
	_front.draw_set_transform(DRUM, 0.0, Vector2(1.0 + squash, 1.0 - squash))
	var body := Rect2(-DRUM_SIZE.x / 2.0, -DRUM_SIZE.y, DRUM_SIZE.x, DRUM_SIZE.y)
	if _drum != null:
		var size := _drum.get_size() * (DRUM_SIZE.x / _drum.get_size().x)
		_front.draw_texture_rect(_drum, Rect2(-size.x / 2.0, -size.y, size.x, size.y), false)
	else:
		_front.draw_rect(body.grow(5.0), INK)
		_front.draw_rect(body, Color("E5624B"))
		_front.draw_rect(Rect2(body.position, Vector2(DRUM_SIZE.x, 40.0)), Color("FFF6E9"))
		_front.draw_rect(Rect2(body.position + Vector2(0.0, DRUM_SIZE.y - 30.0), Vector2(DRUM_SIZE.x, 30.0)), Color("8DB36B"))
	_front.draw_set_transform(Vector2.ZERO)

	for d: Dictionary in _dots:
		var age: float = d["age"]
		var color: Color = d["color"]
		_front.draw_circle(d["pos"], 16.0 + age * 10.0, Color(color, 1.0 - age / 1.4))
