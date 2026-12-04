extends "base.gd"
## Uyku vakti: süre dolunca sokağa dönüş, evlerin uyuması, kapanış ve yeni gün.


func _run() -> void:
	# Oyuncaktayken süre dolar: ekran kararır ve sokağa dönülür.
	await _scene("res://scenes/toys/florist.tscn")
	_check("day at start", not bedtime.is_night)
	bedtime._elapsed = 99999.0
	await _wait(0.7)
	await _shot("night_fade")
	await _wait(2.2)
	_check("bedtime returns to the street", _on_scene("street.tscn") and bedtime.is_night)
	var s := current_scene
	await _wait(3.5)
	_check("street is falling asleep", s.night > 0.0, s.night)
	await _shot("night_dusk")

	# Kısa bir ara geceyi bozmaz.
	root.propagate_notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	root.propagate_notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await _wait(0.3)
	_check("short break keeps night", bedtime.is_night and current_scene == s)

	await _wait(14.0)
	await _shot("night_closing")
	_check("closing screen shown", s._closed)
	var before: float = s._cam.position.x
	await _drag(Vector2(1500, 300), Vector2(700, 300))
	_check("street does not scroll while asleep", s._cam.position.x == before)
	await _click(Vector2(s._cam.position.x, 700))
	await _wait(1.0)
	_check("shops do not open while asleep", _on_scene("street.tscn"))

	# Gece yeni açılan oyuncak yok: uygulama arka planda iki saatten uzun kalırsa yeni gün.
	root.propagate_notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	bedtime._paused_at -= bedtime.NEW_DAY_AFTER + 60
	root.propagate_notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	await _wait(0.6)
	_check("long break starts a new day", not bedtime.is_night and current_scene != s and current_scene.night == 0.0, [bedtime.is_night, current_scene.night])

	# Ebeveyn panelinden yeni gün.
	bedtime.is_night = true
	var g := await _scene("res://scenes/parent_gate.tscn", 0.5)
	g._unlock()
	await _wait(0.3)
	g._restart_day()
	await _wait(0.8)
	_check("parent panel starts a new day", not bedtime.is_night and _on_scene("street.tscn"))
