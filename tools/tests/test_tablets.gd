extends "base.gd"
## Tablet ve farklı ekran oranları denetimi (4:3 iPad, 16:10 Android tablet, 20:9 geniş telefon).
## Her oranda ev düğmesinin görünür alanda kaldığını ve sahnelerin taştığı zeminleri denetler.

const RESOLUTIONS := [
	{"name": "16:9 Standard", "size": Vector2i(1920, 1080)},
	{"name": "4:3 iPad", "size": Vector2i(1440, 1080)},
	{"name": "16:10 Android Tablet", "size": Vector2i(1920, 1200)},
	{"name": "20:9 Wide Phone", "size": Vector2i(2400, 1080)},
]


func _run() -> void:
	for res: Dictionary in RESOLUTIONS:
		await _test_resolution(res["name"], res["size"])


func _test_resolution(res_name: String, target_size: Vector2i) -> void:
	root.size = target_size
	await _wait(0.2)
	
	# 1. Fırın sahnesi denetimi
	var b := await _scene("res://scenes/toys/bakery.tscn", 0.3)
	var view: Vector2 = b.get_viewport_rect().size
	var cam_pos: Vector2 = Vector2(960.0, 540.0)
	var screen_origin: Vector2 = cam_pos - view / 2.0
	var home_screen_pos: Vector2 = b._home.position - screen_origin
	
	# Ev düğmesi ekranın sol-üst köşesinde güvenli mesafede (ekran köşesinden 110 px mesafede) olmalı
	var top_left_visible: bool = absf(home_screen_pos.x - 110.0) < 2.0 and absf(home_screen_pos.y - 110.0) < 2.0
	_check(res_name + ": bakery home button in view", top_left_visible, home_screen_pos)
	
	# Arka plan çizim alanı ekranı yatayda tamamen örtmeli
	var bg_rect: Rect2 = b._bg_rect()
	var covers_width: bool = bg_rect.size.x >= maxf(1920.0, view.x)
	_check(res_name + ": bakery bg covers viewport width", covers_width, bg_rect)
	
	# 2. Pazar sahnesi denetimi (tente uzaması)
	var m := await _scene("res://scenes/toys/market.tscn", 0.3)
	var m_view: Vector2 = m.get_viewport_rect().size
	var m_screen_pos: Vector2 = m._home.position - (cam_pos - m_view / 2.0)
	_check(res_name + ": market home button in view", absf(m_screen_pos.x - 110.0) < 2.0 and absf(m_screen_pos.y - 110.0) < 2.0, m_screen_pos)
	
	# 3. Sokak sahnesi denetimi
	var s := await _scene("res://scenes/street.tscn", 0.3)
	var half: float = view.x / 2.0
	var min_cam: float = half
	var max_cam: float = maxf(half, s.WORLD_W - half)
	var cam_valid: bool = s._cam.position.x >= min_cam - 5.0 and s._cam.position.x <= max_cam + 5.0
	_check(res_name + ": street camera clamp valid", cam_valid, s._cam.position.x)

	# Standart 16:9'a geri dön
	root.size = Vector2i(1920, 1080)
	await _wait(0.1)
