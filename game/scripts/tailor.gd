extends "res://scripts/toy_base.gd"
## Terzi: raftaki şapkayı, atkıyı ya da kazağı müşteriye sürükle -> müşteri onu giyer.
## Aynı türden yenisi gelince eskisi rafa döner; giyilen şapka ve atkı geri çekilebilir.
## Üçü de giyilince terzi sevinir, müşteri bir tur döner; bir süre sonra kıyafetler
## rafa döner ve yeniden giydirilir. Yanlış seçim yok.
## Görseller assets/tailor/ altından yüklenir; eksik olan yer tutucu şekille çizilir.

const Piece := preload("res://scripts/piece.gd")
const Character := preload("res://scripts/character.gd")

const ASSETS := "res://assets/tailor/"
const INK := Color("3D2E2A")
const FLOOR_Y := 757.0
const CUSTOMER := Vector2(1330, 597)
const CUSTOMER_SCALE := 1.15
const REACH := 330.0  # müşteriye bu kadar yakına bırakılan giyilir
const ITEM_R := 72.0  # raftaki boy
## Giyilen parçanın müşteriye göre yeri (ölçeklenmemiş karakter koordinatı; karakter
## 440 birim boyunda, ortası sıfır) ve boyu. Her şapkanın biçimi farklı olduğu için ayrı.
const WEAR := {
	"hat_red": {"at": Vector2(0, -262), "radius": 150.0},
	"hat_yellow": {"at": Vector2(0, -222), "radius": 205.0},
	"hat_plum": {"at": Vector2(0, -236), "radius": 165.0},
	"scarf": {"at": Vector2(0, 70), "radius": 78.0},
}
const SHELF_X := [370.0, 600.0, 830.0]
const ITEMS := [
	{"slot": "hat", "y": 191.0, "shape": "boat", "names": ["hat_red", "hat_yellow", "hat_plum"], "colors": ["E5624B", "F4C95D", "7A5C8E"]},
	{"slot": "scarf", "y": 343.0, "shape": "ring", "shared": "scarf", "names": ["scarf_blue", "scarf_green", "scarf_red"], "colors": ["8CC7E0", "8DB36B", "E5624B"]},
	{"slot": "top", "y": 506.0, "shape": "tall", "shared": "top", "names": ["top_yellow", "top_blue", "top_plum"], "colors": ["F4C95D", "8CC7E0", "7A5C8E"]},
]
const PLAIN := Color("FFF6E9")  # giydirilmemiş gövde
const RESET_AFTER := 4.0

var _bg: Texture2D
var _tailor: Node2D
var _customer: Node2D
var _plain_tex: Texture2D
var _worn: Dictionary = {}  # slot -> Piece
var _outfits := 0
var _resetting := false


func _ready() -> void:
	_bg = Piece.tex(ASSETS + "tailor_bg.png")
	_add_camera()

	_tailor = Character.new()
	_tailor.body_color = Color("7A5C8E")
	_tailor.texture = Piece.tex(ASSETS + "tailor.png")
	_tailor.position = Vector2(1740, 630)
	add_child(_tailor)

	_plain_tex = Piece.tex(ASSETS + "customer_plain.png")
	_customer = Character.new()
	_customer.body_color = PLAIN
	_customer.texture = _plain_tex
	_customer.breathe = false  # şapka ve atkı ayrı parça; kafa oynarsa yerlerinden kayar
	_customer.position = CUSTOMER
	_customer.scale = Vector2.ONE * CUSTOMER_SCALE
	add_child(_customer)

	for row: Dictionary in ITEMS:
		for i in 3:
			var p := Piece.new()
			p.shape = row["shape"]
			p.color = Color(String(row["colors"][i]))
			p.radius = ITEM_R
			if row.has("shared"):
				# Tek krem görsel, parçanın rengine boyanır.
				p.texture = Piece.tex(ASSETS + String(row["shared"]) + ".png")
				if p.texture != null:
					p.modulate = p.color
			else:
				p.texture = Piece.tex(ASSETS + String(row["names"][i]) + ".png")
			p.position = Vector2(SHELF_X[i], row["y"])
			p.z_index = 2
			p.set_meta("slot", row["slot"])
			p.set_meta("home", p.position)
			p.set_meta("name", row["names"][i])
			p.dropped.connect(_on_dropped)
			add_child(p)

	_add_home_button()
	_home.z_index = 10
	_outfits = int(Save.get_toy("tailor", "outfits", 0))


## Parçanın giyilme ayarı: şapkalarda ada göre, atkıda ortak.
func _wear_of(p: Piece) -> Dictionary:
	return WEAR.get(String(p.get_meta("name")), WEAR["scarf"])


func _on_dropped(p: Piece) -> void:
	var slot := String(p.get_meta("slot"))
	if not _resetting and p.position.distance_to(CUSTOMER) < REACH:
		_wear(p, slot)
		return
	# Müşteriden uzağa bırakıldı: rafa döner (giyiliyorsa çıkarılmış olur).
	if _worn.get(slot) == p:
		_worn.erase(slot)
	Sfx.play("drop")
	_to_shelf(p)


func _to_shelf(p: Piece) -> void:
	p.radius = ITEM_R
	p.visible = true
	p.draggable = true
	p.glide_to(p.get_meta("home"), 0.5)


func _wear(p: Piece, slot: String) -> void:
	var old: Piece = _worn.get(slot)
	if old != null and old != p:
		if slot == "top":
			old.position = CUSTOMER
		_to_shelf(old)
	_worn[slot] = p
	Sfx.play("pop")
	_bounce()
	if slot == "top":
		# Kazak parça olarak durmaz: müşterinin gövdesi o renge (ya da görsele) döner.
		p.draggable = false
		var t := create_tween()
		t.tween_property(p, "position", CUSTOMER + Vector2(0, 110), 0.25)
		t.tween_callback(func() -> void:
			p.visible = false
			_dress(p))
	else:
		var w := _wear_of(p)
		p.radius = float(w["radius"]) * CUSTOMER_SCALE
		p.glide_to(CUSTOMER + (w["at"] as Vector2) * CUSTOMER_SCALE, 0.3)
	if _worn.size() == ITEMS.size():
		_outfit_done()


func _dress(top: Piece) -> void:
	if top == null:
		_customer.body_color = PLAIN
		_customer.texture = _plain_tex
		return
	_customer.body_color = top.color
	var dressed := Piece.tex(ASSETS + "customer_" + String(top.get_meta("name")) + ".png")
	_customer.texture = dressed if dressed != null else _plain_tex


func _bounce() -> void:
	var s := Vector2.ONE * CUSTOMER_SCALE
	var t := create_tween()
	t.tween_property(_customer, "scale", s * Vector2(1.06, 0.94), 0.12)
	t.tween_property(_customer, "scale", s, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _outfit_done() -> void:
	_outfits += 1
	Save.set_toy("tailor", "outfits", _outfits)
	_resetting = true
	var s := Vector2.ONE * CUSTOMER_SCALE
	var t := create_tween()
	t.tween_interval(0.7)
	t.tween_callback(func() -> void:
		_tailor.cheer()
		Sfx.play("ding"))
	# Bir tur dönüş: yatayda daralıp açılır.
	t.tween_property(_customer, "scale:x", -s.x, 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_property(_customer, "scale:x", s.x, 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_interval(RESET_AFTER)
	t.tween_callback(_undress)


func _undress() -> void:
	var top: Piece = _worn.get("top")
	if top != null:
		top.position = CUSTOMER
	for p: Piece in _worn.values():
		_to_shelf(p)
	_worn.clear()
	_dress(null)
	Sfx.play("drop")
	_resetting = false


func _draw() -> void:
	draw_rect(Rect2(-4000, -4000, 9920, 9000), Color("F3E6F0"))
	if _bg != null:
		draw_texture_rect(_bg, _bg_rect(), false)
		_draw_bg_edge(self, _bg, true)
		_draw_bg_edge(self, _bg, false)
		return
	draw_rect(Rect2(-4000, FLOOR_Y, 9920, 4000), Color("D49A58"))
	# Yer tutucu raflar.
	for row: Dictionary in ITEMS:
		var y: float = row["y"] + ITEM_R + 8.0
		draw_line(Vector2(230, y), Vector2(980, y), INK, 26.0)
		draw_line(Vector2(230, y), Vector2(980, y), Color("C98A4B"), 18.0)
