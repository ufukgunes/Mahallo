extends "base.gd"
## Küçük eller: çok parmak, geri tuşu, arka plana gitme ve boşta ipucu.
## Dokunuşlar gerçek cihazdaki gibi parmak numarasıyla gönderilir.


func _run() -> void:
	save.data["settings"]["bedtime_minutes"] = 0  # testte kendiliğinden gece olmasın
	_check("back button does not quit", not quit_on_go_back)

	# --- Terzi: ekranda duran bir parmak varken başka parmakla sürükleme.
	var a := await _scene("res://scenes/toys/tailor.tscn")
	_touch(0, Vector2(1000, 950), true)  # ekranda duran parmak
	await _wait(0.1)
	_touch(1, Vector2(370, 191), true)
	await _wait(0.1)
	await _slide(1, Vector2(370, 191), a.CUSTOMER)
	_touch(1, a.CUSTOMER, false)
	await _wait(0.6)
	_check("resting finger + drag: hat worn", a._worn.has("hat"), a._worn.keys())

	# Sürüklerken başka parmak oynarsa nesne zıplamaz.
	_touch(1, Vector2(600, 343), true)
	await _wait(0.1)
	await _slide(1, Vector2(600, 343), Vector2(900, 400))
	var scarf: Node2D = null
	for c in a.get_children():
		if c.has_meta("name") and c.get_meta("name") == "scarf_green":
			scarf = c
	var held := scarf.position
	_touch(2, Vector2(1500, 900), true)
	await _slide(2, Vector2(1500, 900), Vector2(300, 300))
	_touch(2, Vector2(300, 300), false)
	await _wait(0.05)
	_check("other finger does not move held piece", scarf.position.distance_to(held) < 1.0, [held, scarf.position])
	_check("held piece follows its finger", held.distance_to(Vector2(900, 400)) < 5.0, held)
	_touch(0, Vector2(1000, 950), false)  # duran parmak kalkar: tutulan nesne düşmez
	await _wait(0.05)
	_check("lifting resting finger keeps drag", piece_script.dragging())
	_touch(1, Vector2(900, 400), false)
	await _wait(0.8)
	_check("released piece goes back to shelf", scarf.position.distance_to(scarf.get_meta("home")) < 2.0 and not piece_script.dragging(), scarf.position)

	# Uygulama arka plana gidince tutulan nesne bırakılır.
	_touch(0, Vector2(830, 191), true)
	await _wait(0.1)
	_check("piece grabbed", piece_script.dragging())
	root.propagate_notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await _wait(0.1)
	_check("pause releases piece", not piece_script.dragging())
	root.propagate_notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	_touch(0, Vector2(830, 191), false)
	await _wait(0.6)

	# --- Müzik: iki parmak iki çubuk; tek dokunuş tek nota.
	var m := await _scene("res://scenes/toys/music.tscn")
	var c0: int = m._count
	await _tap(0, m._bar_rect(2).get_center())
	_check("single touch plays once", m._count - c0 == 1, m._count - c0)
	c0 = m._count
	_touch(0, m._bar_rect(0).get_center(), true)
	_touch(1, m._bar_rect(3).get_center(), true)
	await _wait(0.05)
	_check("two fingers play two bars", m._count - c0 == 2 and m._bar_hit[0] > 0.0 and m._bar_hit[3] > 0.0, m._count - c0)
	c0 = m._count
	await _slide(1, m._bar_rect(3).get_center(), m._bar_rect(6).get_center())
	_check("glide with second finger plays", m._count - c0 == 3, m._count - c0)
	_touch(0, m._bar_rect(0).get_center(), false)
	_touch(1, m._bar_rect(6).get_center(), false)
	await _wait(0.1)

	# --- Akvaryum: tek dokunuş tek tepki (dokunuştan türetilen fare olayı sayılmaz).
	var q := await _scene("res://scenes/toys/aquarium.tscn")
	var b0: int = q._bubbles.size()
	var water := Vector2(q.TANK.position.x + 60.0, q.TANK.end.y - 200.0)
	_touch(0, water, true)
	var made: int = q._bubbles.size() - b0
	_touch(0, water, false)
	_check("aquarium tap handled once", made == 3 or made == 1, made)
	await _tap(0, q._home.position)
	await _wait(1.0)
	_check("home button by touch", _on_scene("street.tscn"))

	# --- Sokak: duran parmak varken kaydırma ve dükkâna girme.
	var s := current_scene
	var x0: float = s._cam.position.x
	_touch_at(0, _win_screen(Vector2(200, 1000)), true)  # yolda duran parmak
	await _wait(0.1)
	var from := Vector2(x0 + 500.0, 980.0)
	_touch(1, from, true)
	await _slide(1, from, from - Vector2(600, 0))
	_touch(1, from - Vector2(600, 0), false)
	await _wait(0.1)
	_check("resting finger + swipe scrolls street", absf(s._cam.position.x - x0 - 600.0) < 5.0, s._cam.position.x - x0)
	await _tap(1, Vector2(1000, 700))  # Fırın
	await _wait(1.2)
	_check("resting finger + tap opens bakery", _on_scene("bakery.tscn"))
	_touch_at(0, _win_screen(Vector2(200, 1000)), false)

	# --- Fırın: boşta ipucu. Dokunuş sayacı sıfırlar; sessizlikte hamur sallanır.
	var k := current_scene
	var hints := [0]
	for c in k.get_children():
		if c.has_signal("hint"):
			c.hint.connect(func() -> void: hints[0] += 1)
	var dough := _piece(k, "dough")
	await _wait(5.5)
	await _tap(0, Vector2(960, 300))  # boş duvar
	await _wait(4.0)
	_check("touch resets idle timer", hints[0] == 0, hints[0])
	await _wait(4.3)
	_check("hint after idle", hints[0] == 1, hints[0])
	await _wait(0.1)
	_check("dough wiggles", dough != null and absf(dough.rotation) > 0.01, dough.rotation if dough != null else "none")
	await _shot("bakery_hint")
	await _wait(1.0)
	_check("dough back upright", absf(dough.rotation) < 0.001, dough.rotation)
