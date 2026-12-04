extends "base.gd"
## Karakterler: göz kırpma ve nefes. Her karakter görselinin göz verisi var mı, karakter
## kendi kendine göz kırpıyor mu? Ekran görüntüsü klasörü verilirse her karakteri açık
## göz, kapalı göz, nefes alma ve nefes verme hâlinde kırpıp kaydeder.

const Character := preload("res://scripts/character.gd")
const Eyes := preload("res://scripts/eyes_data.gd")


func _run() -> void:
	for path: String in Eyes.EYES:
		_check("image exists " + path.get_file(), ResourceLoader.exists(path))

	for toy: String in ["bakery", "florist", "music", "aquarium", "tailor"]:
		var scene := await _scene("res://scenes/toys/%s.tscn" % toy)
		var list := _characters(scene)
		_check(toy + " has a character", list.size() > 0, list.size())
		for i in list.size():
			var c: Node2D = list[i]
			_check("%s %d has eye data" % [toy, i], not c._eyes.is_empty(), c.texture.resource_path if c.texture != null else "no texture")
			c.set_process(false)
			var tag := "%s_%d" % [toy, i]
			c._time = 0.0
			c._closed = 0.0
			await _crop(c, tag + "_1open")
			c._closed = 100.0
			await _crop(c, tag + "_2closed")
			c._closed = 0.0
			c._time = Character.BREATH_SECONDS * 0.25
			await _crop(c, tag + "_3in")
			c._time = Character.BREATH_SECONDS * 0.75
			await _crop(c, tag + "_4out")

	# Fırının öteki müşterileri ve terzi müşterisinin giyinmiş hâlleri.
	var b := await _scene("res://scenes/toys/bakery.tscn")
	for n: int in [2, 3]:
		b._customer.texture = load("res://assets/bakery/customer_%d.png" % n)
		_check("bakery customer %d has eye data" % n, not b._customer._eyes.is_empty())
		b._customer.set_process(false)
		b._customer._time = 0.0
		b._customer._closed = 100.0
		await _crop(b._customer, "bakery_c%d_2closed" % n)
	var t := await _scene("res://scenes/toys/tailor.tscn")
	for top: String in ["yellow", "blue", "plum"]:
		t._customer.texture = load("res://assets/tailor/customer_top_%s.png" % top)
		_check("tailor customer %s has eye data" % top, not t._customer._eyes.is_empty())
		t._customer.set_process(false)
		t._customer._closed = 100.0
		await _crop(t._customer, "tailor_top_%s_2closed" % top)
	_check("dressed customer does not breathe", not t._customer.breathe)

	# Kendi hâline bırakılınca göz kırpıyor ve nefes alıyor mu?
	var c2: Node2D = t._tailor
	c2._blink_in = 0.2
	var blinks := 0
	var was := false
	var t0: float = c2._time
	for i in 60:
		await process_frame
		var now: bool = c2._closed > 0.0
		if now and not was:
			blinks += 1
		was = now
	_check("blinks on its own", blinks >= 1, blinks)
	_check("breath clock runs", c2._time > t0)
	_check("next blink is scheduled", c2._blink_in >= 2.0, c2._blink_in)


func _characters(scene: Node) -> Array:
	var list := []
	for c in scene.get_children():
		if c.get_script() == Character:
			list.append(c)
	return list


func _crop(c: Node2D, name: String) -> void:
	if not _can_shoot():
		return
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var xf := c.get_global_transform_with_canvas()
	var half := Vector2(190.0, 250.0) * absf(xf.get_scale().y)
	var rect := Rect2i(Vector2i(xf.origin - half), Vector2i(half * 2.0)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	img.get_region(rect).save_png(shots.path_join("character_" + name + ".png"))
