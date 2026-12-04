extends "base.gd"
## Yetişkin kapısı, ebeveyn paneli, Tam Kutu sayfası ve yazıların iki dili.


func _run() -> void:
	await _texts()
	await _gate()
	await _sound()
	await _locked_shop()


func _labels(node: Node) -> Array:
	var list := []
	for c: Node in node.find_children("*", "", true, false):
		if c is Label or c is Button:
			list.append(c.text.strip_edges())
	return list


func _texts() -> void:
	var tr_keys: Array = Texts.TR.keys()
	var en_keys: Array = Texts.EN.keys()
	tr_keys.sort()
	en_keys.sort()
	_check("both languages have the same keys", tr_keys == en_keys)
	var same_format := true
	for key: String in Texts.TR:
		if Texts.EN.has(key) and Texts.TR[key].count("%d") != Texts.EN[key].count("%d"):
			same_format = false
	_check("both languages take the same numbers", same_format)

	for code: String in ["en", "tr"]:  # "tr" sonda: sonraki adımlar Türkçe sürer
		Texts.lang = code
		var table: Dictionary = Texts.EN if code == "en" else Texts.TR
		var g := await _scene("res://scenes/parent_gate.tscn", 0.4)
		_check(code + ": gate prompt", _labels(g).has(table["gate_prompt"]))
		g._unlock()
		await _wait(0.3)
		var seen := _labels(g)
		var missing := []
		for key: String in ["panel_title", "new_day", "sound_on", "full_box", "box_pitch", "restore", "settings"]:
			if not seen.has(table[key]):
				missing.append(key)
		_check(code + ": panel and box texts", missing.is_empty(), missing)
		save.data["settings"]["bedtime_minutes"] = 20
		g._change_minutes(0)
		_check(code + ": bedtime minutes", g._minutes_label.text == table["bedtime_in"] % 20, g._minutes_label.text)
		g._change_minutes(-60)
		_check(code + ": bedtime off", g._minutes_label.text == table["bedtime_off"], g._minutes_label.text)
		await _shot("parent_settings_" + code)
		g._show_box(true)
		await _wait(0.1)
		await _shot("parent_box_" + code)
		# Yazılar ekrana sığıyor mu? (1920 genişlikte kenarlardan taşma olmamalı)
		var widest := 0.0
		for page: Control in [g._settings, g._box]:
			widest = maxf(widest, page.get_combined_minimum_size().x)
		_check(code + ": pages fit the screen", widest <= 1800.0, widest)
	save.data["settings"]["bedtime_minutes"] = 20


func _gate() -> void:
	var g := await _scene("res://scenes/parent_gate.tscn", 0.5)
	g._press("1")
	g._press("←")
	_check("backspace clears typed digit", g._typed == "")
	for ch in str(g._answer + 1):
		g._press(ch)
	_check("wrong answer keeps gate closed", not g._unlocked and g._typed == "")
	for ch in str(g._answer):
		g._press(ch)
	await _wait(0.4)
	_check("right answer opens the panel", g._unlocked and g._settings.visible and not g._gate.visible)
	_check("box page hidden by default", not g._box.visible)

	# Sayı tuşları dokunuşla çalışır (motorun dokunuştan türettiği fare olayıyla).
	g = await _scene("res://scenes/parent_gate.tscn", 0.5)
	g._answer = 42
	g._typed = ""
	var four: Button = null
	for b: Node in g.find_children("*", "Button", true, false):
		if b.text == "4":
			four = b
	_touch_at(0, _win_screen(four.get_global_rect().get_center()), true)
	await _wait(0.05)
	_touch_at(0, _win_screen(four.get_global_rect().get_center()), false)
	await _wait(0.1)
	_check("gate key by touch", g._typed == "4", g._typed)
	g._press("2")
	await _wait(0.2)
	_check("gate unlocked by touch", g._unlocked)


func _sound() -> void:
	var g := current_scene
	g._toggle_sound()
	_check("sound off mutes", AudioServer.is_bus_mute(0) and save.data["settings"]["sound"] == false and g._sound_button.text == Texts.TR["sound_off"], g._sound_button.text)
	g._toggle_sound()
	_check("sound on unmutes", not AudioServer.is_bus_mute(0) and save.data["settings"]["sound"] == true and g._sound_button.text == Texts.TR["sound_on"], g._sound_button.text)


## Kilitli dükkâna dokunmak yetişkin kapısına, oradan Tam Kutu sayfasına götürür.
func _locked_shop() -> void:
	store.preview_locks = true
	save.data["street_x"] = 3700.0
	await _scene("res://scenes/street.tscn")
	_check("music shop is locked", not store.is_unlocked("music"))
	await _shot("street_locked")
	await _click(Vector2(4060, 600))  # Müzik Dükkânı
	await _wait(1.2)
	_check("locked shop opens the gate", _on_scene("parent_gate.tscn") and store.gate_intent == store.FULL_BOX, store.gate_intent)
	var g := current_scene
	g._unlock()
	await _wait(0.4)
	_check("gate leads to the box page", g._box.visible and not g._settings.visible)
	_check("buy button offered", not g._buy_button.disabled, g._buy_button.text)
	g._buy()
	await _wait(0.3)
	_check("purchase unlocks paid toys", store.is_unlocked("music") and store.is_unlocked("tailor") and store.is_unlocked("aquarium"))
	_check("buy button shows owned", g._buy_button.disabled and g._buy_button.text.strip_edges() == Texts.TR["buy_bought"], g._buy_button.text)
	await _shot("parent_box_owned")
	await _scene("res://scenes/street.tscn")
	await _click(Vector2(4060, 600))
	await _wait(1.2)
	_check("owned shop opens the toy", _on_scene("music.tscn"))
	store.debug_revoke()
	_check("revoke locks again", not store.is_unlocked("music"))
	store.preview_locks = false
	_check("locks are off by default", store.is_unlocked("music"))
