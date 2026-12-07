extends Node2D
## Oyuncak sahnelerinin ortak tabanı: kamera, ev düğmesi, boşta ipucu ve ekran oranına uyum.
## Sahne içeriği 1920x1080'lik alana göre yerleştirilir; kamera bu alanı ortalar.

const RoundButton := preload("res://scripts/round_button.gd")
const IdleHint := preload("res://scripts/idle_hint.gd")
const Pointer := preload("res://scripts/pointer.gd")
const DragPiece := preload("res://scripts/piece.gd")  # alt sınıflar Piece adıyla yükler
const STREET := "res://scenes/street.tscn"

var _home: Node2D


## _ready başında çağrılır.
func _add_camera() -> void:
	var cam := Camera2D.new()
	cam.position = Vector2(960, 540)
	add_child(cam)
	get_viewport().size_changed.connect(_on_view_changed)
	var idle := IdleHint.new()
	idle.hint.connect(_hint)
	add_child(idle)


## Boşta ipucu: sürüklenebilir bir nesne yerinde sallanır. Alt sınıflar ezebilir.
func _hint() -> void:
	var pieces: Array = []
	for child in get_children():
		if child is DragPiece and child.draggable and child.visible:
			pieces.append(child)
	if not pieces.is_empty():
		pieces.pick_random().nudge()


## Diğer düğümlerden sonra çağrılır ki düğme en üstte çizilsin.
func _add_home_button() -> void:
	_home = RoundButton.new()
	_home.pressed.connect(func() -> void: get_tree().change_scene_to_file(STREET))
	add_child(_home)
	_place_home()


## Ev düğmesi her ekran oranında sol üst köşede durur.
func _place_home() -> void:
	var view := get_viewport_rect().size
	_home.position = Vector2(960.0 - maxf(1920.0, view.x) / 2.0 + 110.0, 540.0 - maxf(1080.0, view.y) / 2.0 + 110.0)


## Arka planın çizileceği alan: 16:9'dan geniş ekranlarda yatayda yayılır.
func _bg_rect() -> Rect2:
	var w := maxf(1920.0, get_viewport_rect().size.x)
	return Rect2(960.0 - w / 2.0, 0.0, w, 1080.0)


## 16:9'dan uzun ekranlarda (iPad) 1080'lik alanın üstünde ve altında boşluk kalır. Bu boşluk,
## arka plan görselinin en üst ya da en alt şeridi uzatılarak doldurulur; böylece duvar ve
## tezgâh ekranın kenarına kadar sürer.
func _draw_bg_edge(canvas: CanvasItem, tex: Texture2D, top: bool) -> void:
	var extra := (get_viewport_rect().size.y - 1080.0) / 2.0
	if extra <= 0.0:
		return
	var area := _bg_rect()
	var h := tex.get_size().y
	var src := Rect2(0, 0, tex.get_size().x, 2) if top else Rect2(0, h - 2, tex.get_size().x, 2)
	var y := -extra - 2.0 if top else 1078.0
	canvas.draw_texture_rect_region(tex, Rect2(area.position.x, y, area.size.x, extra + 4.0), src)

func _on_view_changed() -> void:
	if _home != null:
		_place_home()
	queue_redraw()
	_view_changed()


## Ek katmanları yeniden çizmek için alt sınıflar ezer.
func _view_changed() -> void:
	pass
