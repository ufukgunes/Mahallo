extends "base.gd"
## Sokak ve altı oyuncağın temel akışı (fare olaylarıyla, tek parmak gibi).


func _run() -> void:
	await _street_and_bakery()
	await _market()
	await _florist()
	await _music()
	await _tailor()
	await _aquarium()


func _street_and_bakery() -> void:
	var s := await _scene("res://scenes/street.tscn")
	var x0: float = s._cam.position.x
	await _shot("street")
	await _drag(Vector2(1500, 300), Vector2(700, 300))
	_check("street scrolls with the finger", absf(s._cam.position.x - x0 - 800.0) < 5.0, s._cam.position.x - x0)
	await _click(Vector2(1000, 700))  # Fırın
	await _wait(1.5)
	_check("tap opens the bakery", _on_scene("bakery.tscn"))

	var b := current_scene
	var d := _piece(b, "dough")
	await _drag(d.position, Vector2(660, 860))  # şekil kalıbı
	_check("dough is shaped", d.get_meta("stage") == "shaped", d.get_meta("stage"))
	_check("a new dough appears", _piece(b, "dough") != null)
	await _drag(d.position, Vector2(1340, 600))  # fırın
	await _wait(1.5)
	await _shot("bakery_baking")
	await _wait(4.5)
	_check("bread is baked", d.get_meta("stage") == "baked", d.get_meta("stage"))
	await _drag(d.position, Vector2(1730, 560))  # müşteri
	_check("bread is given", d.get_meta("stage") == "given", d.get_meta("stage"))
	await _wait(2.5)
	_check("served count saved", int(save.get_toy("bakery", "served", 0)) == 1, save.get_toy("bakery", "served"))


func _market() -> void:
	var m := await _scene("res://scenes/toys/market.tscn")
	await _drag(Vector2(340, 440), Vector2(210, 830))  # domates -> kasa
	await _drag(Vector2(1090, 440), Vector2(1440, 840))  # muz -> sağ kefe
	await _drag(Vector2(1340, 440), Vector2(1060, 840))  # biber -> sol kefe
	await _wait(1.0)
	_check("one piece on each pan", m._pans[-1].size() == 1 and m._pans[1].size() == 1, [m._pans[-1].size(), m._pans[1].size()])
	await _shot("market")
	await _drag(Vector2(590, 440), Vector2(1740, 850))  # elma -> sepet
	await _wait(2.5)
	_check("basket count saved", int(save.get_toy("market", "collected", 0)) == 1, save.get_toy("market", "collected"))
	await _click(m._home.position)
	await _wait(1.0)
	_check("home button returns to the street", _on_scene("street.tscn"))


func _florist() -> void:
	var f := await _scene("res://scenes/toys/florist.tscn")
	var can_home: Vector2 = f._can.position
	for n in 3:
		await _drag(f._can.position, Vector2(860, 500))
		await _wait(4.2)
		_check("watering %d grows the flower" % (n + 1), f._stages[0] == n + 1, f._stages[0])
	_check("watering can goes back", f._can.position.distance_to(can_home) < 5.0, f._can.position)
	await _shot("florist_bloom")
	await _drag(f._blooms[0].position, Vector2(300, 300))
	await _wait(1.0)
	_check("flower dropped elsewhere returns to its pot", f._blooms[0].position.distance_to(f._bloom_home(0)) < 5.0)
	await _drag(f._blooms[0].position, Vector2(1700, 560))
	await _wait(1.0)
	_check("flower goes into the vase", f._in_vase.size() == 1 and f._stages[0] == 0, [f._in_vase.size(), f._stages[0]])


func _music() -> void:
	var m := await _scene("res://scenes/toys/music.tscn")
	var c0: int = m._count
	await _click(m._bar_rect(2).get_center())
	_check("bar plays one note", m._count - c0 == 1 and m._bar_hit[2] > 0.0, m._count - c0)
	await _click(m.DRUM - Vector2(0.0, m.DRUM_SIZE.y / 2.0))
	_check("drum plays", m._count - c0 == 2 and m._drum_hit > 0.0, m._count - c0)
	await _click(Vector2(m.BELL_XS[1], m.BELL_Y))
	_check("bell plays", m._count - c0 == 3 and m._bell_hit[1] > 0.0, m._count - c0)
	c0 = m._count
	await _drag(m._bar_rect(0).get_center(), m._bar_rect(7).get_center())
	_check("gliding over the bars plays each one", m._count - c0 == 8, m._count - c0)
	await _shot("music")
	_check("notes saved", int(save.get_toy("music", "notes", 0)) >= m.CHEER_EVERY, save.get_toy("music", "notes"))


func _tailor() -> void:
	var t := await _scene("res://scenes/toys/tailor.tscn")
	for combo: Array in [[0, 0, 0], [1, 1, 1], [2, 2, 2]]:
		for r in 3:
			await _drag(Vector2(t.SHELF_X[combo[r]], t.ITEMS[r]["y"]), t.CUSTOMER)
			await _wait(0.4)
		_check("three pieces worn", t._worn.size() == 3, t._worn.keys())
		await _wait(1.9)
		await _shot("tailor_dressed_%d" % combo[0])
		await _wait(4.5)
	_check("three outfits finished, customer reset", t._outfits == 3 and t._worn.size() == 0, [t._outfits, t._worn.size()])
	_check("outfits saved", int(save.get_toy("tailor", "outfits", 0)) == 3, save.get_toy("tailor", "outfits"))


func _aquarium() -> void:
	var a := await _scene("res://scenes/toys/aquarium.tscn", 1.5)
	await _shot("aquarium")
	await _drag(a._shaker.position, Vector2(1200, 300))
	await _wait(1.0)
	# Yem taneleri teker teker dokulur; yakindaki balik ilkini hemen yiyebilir.
	_check("shaker pours food", a._pouring and a._flakes.size() + a._fed > 0, [a._flakes.size(), a._fed])
	var b0: int = a._bubbles.size()
	_btn(Vector2(900, 600), true)
	_btn(Vector2(900, 600), false)
	await _wait(0.3)
	_check("tapping the water makes bubbles", a._bubbles.size() > b0, a._bubbles.size() - b0)
	var fish: Dictionary = a._fish[2]
	_btn(fish["pos"], true)
	_btn(fish["pos"], false)
	await _wait(0.1)
	_check("tapped fish darts away", fish["rush"] > 0.0)
	await _wait(16.0)
	_check("fish eat all the food", a._fed > 0 and a._flakes.size() == 0, [a._fed, a._flakes.size()])
	_check("shaker goes back", a._shaker.position.distance_to(a.SHAKER_HOME) < 5.0)
	var inside := true
	for f: Dictionary in a._fish:
		inside = inside and a.TANK.has_point(f["pos"])
	_check("all fish stay inside the tank", inside)
	_check("feeding saved", int(save.get_toy("aquarium", "fed", 0)) > 0, save.get_toy("aquarium", "fed"))
