extends Control
## Yetişkin kapısı: 3 parmakla 2 saniye basılı tut. Arkasında ebeveyn paneli var
## (uyku vakti ayarı; gelecekte satın almalar). Panel yetişkinler içindir, yazı içerir.
## Masaüstü hata ayıklama derlemesinde: sağ fare tuşunu basılı tut.

const RoundButton := preload("res://scripts/round_button.gd")

const INK := Color("3D2E2A")
const HOLD_SECONDS := 2.0
const FINGERS := 3
const STREET := "res://scenes/street.tscn"

var _touches: Dictionary = {}
var _held := 0.0
var _unlocked := false
var _minutes_label: Label
var _locks_button: Button
var _buy_button: Button
var _box_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var home := RoundButton.new()
	home.position = Vector2(110, 110)
	home.pressed.connect(func() -> void: get_tree().change_scene_to_file(STREET))
	add_child(home)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_touches[event.index] = true
		else:
			_touches.erase(event.index)


func _process(delta: float) -> void:
	if _unlocked:
		return
	var holding := _touches.size() >= FINGERS
	if OS.is_debug_build() and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		holding = true
	_held = _held + delta if holding else 0.0
	queue_redraw()
	if _held >= HOLD_SECONDS:
		_unlock()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("FFF6E9"))
	if _unlocked:
		return
	var c := size / 2.0
	for x: float in [-130.0, 0.0, 130.0]:
		draw_circle(c + Vector2(x, 0.0), 48.0, Color(INK, 0.25))
	draw_arc(c, 260.0, -PI / 2.0, -PI / 2.0 + TAU * _held / HOLD_SECONDS, 64, Color("8DB36B"), 18.0, true)


func _unlock() -> void:
	_unlocked = true
	Sfx.play("ding")
	queue_redraw()

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 48)
	add_child(box)

	box.add_child(_label("Ebeveyn Paneli", 72))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 32)
	box.add_child(row)
	row.add_child(_button("  −  ", _change_minutes.bind(-5)))
	_minutes_label = _label("", 48)
	_minutes_label.custom_minimum_size.x = 620.0
	_minutes_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(_minutes_label)
	row.add_child(_button("  +  ", _change_minutes.bind(5)))
	box.add_child(_button("Yeni güne başla", _restart_day))
	# Satın alma taslağı: gerçek mağaza bağlanana kadar yalnızca hata ayıklama
	# derlemesinde denenebilir. Fiyat mağazadan gelecek; burada yazılmaz.
	_box_label = _label("", 36)
	box.add_child(_box_label)
	if OS.is_debug_build():
		var row2 := HBoxContainer.new()
		row2.alignment = BoxContainer.ALIGNMENT_CENTER
		row2.add_theme_constant_override("separation", 32)
		box.add_child(row2)
		_locks_button = _button("", _toggle_locks)
		row2.add_child(_locks_button)
		_buy_button = _button("", _toggle_purchase)
		row2.add_child(_buy_button)
	_change_minutes(0)
	_refresh_store()


func _change_minutes(step: int) -> void:
	var minutes := clampi(int(Save.data["settings"].get("bedtime_minutes", 20)) + step, 0, 60)
	Save.data["settings"]["bedtime_minutes"] = minutes
	Save.save_game()
	_minutes_label.text = "Uyku vakti: " + ("kapalı" if minutes == 0 else "%d dk sonra" % minutes)


## Yalnızca hata ayıklama derlemesinde: kilitli dükkân görünümünü dener.
func _toggle_locks() -> void:
	Store.preview_locks = not Store.preview_locks
	_refresh_store()


## Yalnızca hata ayıklama derlemesinde: satın almayı taklit eder ya da geri alır.
func _toggle_purchase() -> void:
	if Store.has_full_box():
		Store.debug_revoke()
	else:
		Store.purchase_full_box()
	Sfx.play("ding")
	_refresh_store()


func _refresh_store() -> void:
	if Store.has_full_box():
		_box_label.text = "Tam Kutu açık: bütün oyuncaklar sizin."
	else:
		_box_label.text = "Tam Kutu: yakında. Fırın, Pazar ve Çiçekçi her zaman ücretsiz."
	if _locks_button != null:
		_locks_button.text = "  Kilitler: " + ("açık" if Store.preview_locks else "kapalı") + "  "
		_buy_button.text = "  Deneme: " + ("satın alımı geri al" if Store.has_full_box() else "Tam Kutu'yu satın al") + "  "


func _restart_day() -> void:
	Bedtime.reset()
	get_tree().change_scene_to_file(STREET)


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
