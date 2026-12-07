extends Control
## Yetişkin kapısı: basit bir çarpma sorusu, sonucu sayı tuşlarıyla yazılır.
## Arkasında ebeveyn paneli (uyku vakti ayarı) ve Tam Kutu sayfası var.
## Bu ekranlar yetişkinler içindir ve yazı içerir; yazılar cihazın diline göre Türkçe ya
## da İngilizce gösterilir (scripts/texts.gd).

const RoundButton := preload("res://scripts/round_button.gd")
const Texts := preload("res://scripts/texts.gd")
const Piece := preload("res://scripts/piece.gd")

const INK := Color("3D2E2A")
const STREET := "res://scenes/street.tscn"

var _unlocked := false
var _answer := 0
var _typed := ""
var _question: Label
var _gate: VBoxContainer
var _minutes_label: Label
var _locks_button: Button
var _sound_button: Button
var _buy_button: Button
var _revoke_button: Button
var _box_label: Label
var _settings: VBoxContainer
var _box: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var home := RoundButton.new()
	home.position = Vector2(110, 110)
	home.pressed.connect(func() -> void: get_tree().change_scene_to_file(STREET))
	add_child(home)
	_build_gate()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().change_scene_to_file(STREET)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("FFF6E9"))


func _build_gate() -> void:
	_gate = _page()
	_gate.add_theme_constant_override("separation", 28)
	_gate.add_child(_label(Texts.t("gate_prompt"), 40))
	_question = _label("", 96)
	_gate.add_child(_question)
	var pad := GridContainer.new()
	pad.columns = 3
	pad.add_theme_constant_override("h_separation", 20)
	pad.add_theme_constant_override("v_separation", 20)
	pad.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_gate.add_child(pad)
	for key: String in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "←", "0"]:
		var button := _button(key, _press.bind(key))
		button.custom_minimum_size = Vector2(150, 110)
		pad.add_child(button)
	_ask()


func _ask() -> void:
	var a := randi_range(3, 9)
	var b := randi_range(3, 9)
	_answer = a * b
	_typed = ""
	_question.set_meta("text", "%d × %d = " % [a, b])
	_show_typed()


func _show_typed() -> void:
	_question.text = String(_question.get_meta("text")) + (_typed if _typed != "" else "?")


func _press(key: String) -> void:
	if _unlocked:
		return
	if key == "←":
		_typed = _typed.left(-1)
	else:
		_typed += key
	_show_typed()
	if _typed.length() < str(_answer).length():
		return
	if int(_typed) == _answer:
		_unlock()
	else:
		Sfx.play("drop")
		_ask()  # yanlışta yeni soru: deneme yanılmayla geçilmez


func _unlock() -> void:
	_unlocked = true
	Sfx.play("ding")
	_gate.visible = false
	_build_settings()
	_build_box()
	_change_minutes(0)
	_refresh_store()
	# Tam Kutu sayfası artık var: mağazadan gelen değişiklikler ona yansır.
	Store.changed.connect(_refresh_store)
	Store.refresh()
	# Kilitli bir dükkândan gelindiyse doğrudan Tam Kutu sayfası açılır.
	_show_box(Store.gate_intent == Store.FULL_BOX)
	Store.gate_intent = ""


func _page() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 44)
	add_child(box)
	return box


func _row(parent: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 32)
	parent.add_child(row)
	return row


func _build_settings() -> void:
	_settings = _page()
	_settings.add_child(_label(Texts.t("panel_title"), 72))
	var row := _row(_settings)
	row.add_child(_button("  −  ", _change_minutes.bind(-5)))
	_minutes_label = _label("", 48)
	_minutes_label.custom_minimum_size.x = 620.0
	row.add_child(_minutes_label)
	row.add_child(_button("  +  ", _change_minutes.bind(5)))
	_settings.add_child(_button(Texts.t("new_day"), _restart_day))
	_sound_button = _button("", _toggle_sound)
	_settings.add_child(_sound_button)
	_show_sound()
	_settings.add_child(_button(Texts.t("full_box"), _show_box.bind(true)))
	if OS.is_debug_build() and not Store.has_store():
		_locks_button = _button("", _toggle_locks)
		_settings.add_child(_locks_button)


## Tam Kutu sayfası. Satın alma Google Play ya da App Store üzerinden yapılır; mağaza yoksa yalnızca hata
## ayıklama derlemesinde taklit edilir. Fiyat mağazadan gelir; koda yazılmaz.
func _build_box() -> void:
	_box = _page()
	_box.add_child(_label(Texts.t("full_box"), 72))
	var toys := _row(_box)
	for path: String in Store.PAID_TOYS.values():
		var tex := Piece.tex(path)
		if tex == null:
			continue
		var pic := TextureRect.new()
		pic.texture = tex
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(260, 260)
		toys.add_child(pic)
	_box_label = _label("", 40)
	_box.add_child(_box_label)
	var row := _row(_box)
	_buy_button = _button("", _buy)
	row.add_child(_buy_button)
	row.add_child(_button(_padded("restore"), _restore))
	var back := _row(_box)
	back.add_child(_button(_padded("settings"), _show_box.bind(false)))
	if OS.is_debug_build() and not Store.has_store():
		_revoke_button = _button(_padded("debug_revoke"), _revoke)
		back.add_child(_revoke_button)


func _show_box(show_box: bool) -> void:
	_box.visible = show_box
	_settings.visible = not show_box


func _change_minutes(step: int) -> void:
	var minutes := clampi(int(Save.data["settings"].get("bedtime_minutes", 20)) + step, 0, 60)
	Save.data["settings"]["bedtime_minutes"] = minutes
	Save.save_game()
	_minutes_label.text = Texts.t("bedtime_off") if minutes == 0 else Texts.t("bedtime_in") % minutes


func _toggle_sound() -> void:
	Save.data["settings"]["sound"] = not bool(Save.data["settings"].get("sound", true))
	Save.save_game()
	Sfx.apply_setting()
	Sfx.play("ding")
	_show_sound()


func _show_sound() -> void:
	_sound_button.text = Texts.t("sound_on" if bool(Save.data["settings"].get("sound", true)) else "sound_off")


## Yalnızca hata ayıklama derlemesinde: kilitli dükkân görünümünü dener.
func _toggle_locks() -> void:
	Store.preview_locks = not Store.preview_locks
	_refresh_store()


func _buy() -> void:
	if Store.purchase_full_box():
		Sfx.play("ding")
	_refresh_store()


func _restore() -> void:
	Sfx.play("ding" if Store.restore() else "tap")
	_refresh_store()


func _revoke() -> void:
	Store.debug_revoke()
	_refresh_store()


func _refresh_store() -> void:
	var owned := Store.has_full_box()
	_box_label.text = Texts.t("box_owned" if owned else "box_pitch")
	_buy_button.disabled = owned or not Store.can_purchase()
	if owned:
		_buy_button.text = _padded("buy_bought")
	elif Store.pending:
		_buy_button.text = _padded("buy_pending")
	elif not Store.can_purchase():
		_buy_button.text = _padded("buy_offline" if Store.has_store() else "buy_soon")
	elif not Store.has_store():
		_buy_button.text = _padded("debug_buy")
	elif Store.price_text != "":
		_buy_button.text = "  " + Texts.t("buy") + " (" + Store.price_text + ")  "
	else:
		_buy_button.text = _padded("buy")
	if _revoke_button != null:
		_revoke_button.visible = owned
	if _locks_button != null:
		_locks_button.text = _padded("debug_locks_on" if Store.preview_locks else "debug_locks_off")


func _restart_day() -> void:
	Bedtime.reset()
	get_tree().change_scene_to_file(STREET)


## Yan yana duran düğmelerde yazının iki yanına boşluk bırakır.
func _padded(key: String) -> String:
	return "  " + Texts.t(key) + "  "


func _label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", INK)
	return label


func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 120.0
	button.add_theme_font_size_override("font_size", 48)
	button.pressed.connect(action)
	return button
