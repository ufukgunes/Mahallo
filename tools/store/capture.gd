## Mağaza ekran görüntüleri: sahneleri istenen çözünürlükte açar ve PNG olarak kaydeder.
## Pencere ekran dışında ve odaksız açılmalı (geçici game/override.cfg; bkz. README).
## Kullanım: godot --path game -s ../tools/store/capture.gd -- <klasör> <genişlik> <yükseklik>
extends SceneTree
const SCENES := [["01_street", "res://scenes/street.tscn"], ["02_bakery", "res://scenes/toys/bakery.tscn"],
	["03_market", "res://scenes/toys/market.tscn"], ["04_florist", "res://scenes/toys/florist.tscn"],
	["05_music", "res://scenes/toys/music.tscn"], ["06_tailor", "res://scenes/toys/tailor.tscn"],
	["07_aquarium", "res://scenes/toys/aquarium.tscn"]]

func _initialize() -> void:
	_go()

func _go() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0]
	var sz := Vector2i(int(a[1]), int(a[2]))
	await create_timer(0.5).timeout
	root.size = sz
	await create_timer(0.5).timeout
	print("window ", DisplayServer.window_get_size(), " root ", root.size)
	for s in SCENES:
		change_scene_to_file(s[1])
		await create_timer(3.0).timeout
		var img := root.get_texture().get_image()
		img.save_png(out + "/" + s[0] + ".png")
		print(s[0], " ", img.get_size())
	quit()
