extends SceneTree
## Testlerin ortak tabanı. Her test bu dosyayı genişletir ve _run() işlevini yazar.
## Testler oyunu gerçekten çalıştırır: sahneleri açar, dokunma ve fare olayları gönderir,
## sonucu _check ile denetler. Çalıştırmak için: python tools/tests/run.py
##
## Testlerde ağ çağrısı yoktur ve bu klasör oyuna (game/) dahil değildir.

const Texts := preload("res://scripts/texts.gd")

var shots := ""  # ekran görüntüsü klasörü; boşsa görüntü alınmaz
var fails := 0
var save: Node
var store: Node
var bedtime: Node
## piece.gd. Sfx gibi otomatik yüklenen düğümleri kullandığı için derleme sırasında
## (preload ile) değil, oyun açıldıktan sonra yüklenir.
var piece_script: Script


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		shots = args[0]
	_start()


func _start() -> void:
	await _wait(0.3)  # otomatik yüklenen düğümler (Save, Store, Bedtime) hazır olsun
	save = root.get_node("Save")
	store = root.get_node("Store")
	bedtime = root.get_node("Bedtime")
	piece_script = load("res://scripts/piece.gd")
	Texts.lang = "tr"  # yazılar testin çalıştığı bilgisayarın diline bağlı olmasın
	await _run()
	print("fails: ", fails)
	quit(1 if fails > 0 else 0)


## Her test bunu yazar.
func _run() -> void:
	pass


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _check(name: String, ok: bool, detail: Variant = "") -> void:
	if not ok:
		fails += 1
	var extra := str(detail)
	print(("ok   " if ok else "FAIL ") + name + ("  [" + extra + "]" if extra != "" else ""))


func _scene(path: String, settle := 1.0) -> Node:
	change_scene_to_file(path)
	await _wait(settle)
	return current_scene


func _on_scene(file_name: String) -> bool:
	return current_scene != null and current_scene.scene_file_path.ends_with(file_name)


## Yalnızca pencereli çalıştırmada ve klasör verildiyse ekran görüntüsü kaydeder.
func _shot(name: String) -> void:
	if not _can_shoot():
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))


func _can_shoot() -> bool:
	return shots != "" and DisplayServer.get_name() != "headless"


func _piece(scene: Node, stage: String) -> Node2D:
	for c in scene.get_children():
		if c.has_meta("stage") and c.get_meta("stage") == stage:
			return c
	return null


# --- Fare (dünya koordinatı verilir) ---

func _btn(pos: Vector2, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = root.get_canvas_transform() * pos
	e.global_position = e.position
	root.push_input(e, true)


func _click(pos: Vector2) -> void:
	_btn(pos, true)
	await _wait(0.05)
	_btn(pos, false)
	await _wait(0.05)


func _drag(from: Vector2, to: Vector2) -> void:
	_btn(from, true)
	await _wait(0.1)
	for i in 10:
		var m := InputEventMouseMotion.new()
		m.position = root.get_canvas_transform() * from.lerp(to, (i + 1) / 10.0)
		m.global_position = m.position
		m.relative = (to - from) / 10.0
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(m, true)
		await _wait(0.02)
	_btn(to, false)
	await _wait(0.6)


# --- Dokunma. Olaylar Input üzerinden verilir; böylece motorun dokunuştan türettiği fare
# --- olayları da oluşur (gerçek cihazdaki gibi).

## Dünya noktası -> pencere pikseli.
func _win(pos: Vector2) -> Vector2:
	return root.get_final_transform() * (root.get_canvas_transform() * pos)


## Ekran (görünüm) noktası -> pencere pikseli.
func _win_screen(pos: Vector2) -> Vector2:
	return root.get_final_transform() * pos


func _touch_at(index: int, win_pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.pressed = pressed
	e.position = win_pos
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _touch(index: int, pos: Vector2, pressed: bool) -> void:
	_touch_at(index, _win(pos), pressed)


func _slide(index: int, from: Vector2, to: Vector2) -> void:
	var a := _win(from)
	var b := _win(to)
	for i in 10:
		var e := InputEventScreenDrag.new()
		e.index = index
		e.position = a.lerp(b, (i + 1) / 10.0)
		e.relative = (b - a) / 10.0
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await _wait(0.02)


func _tap(index: int, pos: Vector2) -> void:
	_touch(index, pos, true)
	await _wait(0.05)
	_touch(index, pos, false)
	await _wait(0.05)
