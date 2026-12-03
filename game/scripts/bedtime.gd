extends Node
## Uyku vakti. Oyun süresi ayarlanan dakikayı geçince ekran yumuşakça kararır,
## sokağa dönülür ve akşam olur. Ebeveyn kapısından sıfırlanır. 0 dakika = kapalı.
## Gece durumu kaydedilmez: uygulama yeniden açılınca yeni gün başlar.

const STREET := "res://scenes/street.tscn"
const GATE := "res://scenes/parent_gate.tscn"
const FADE := 1.2

var is_night := false
var _elapsed := 0.0


func _process(delta: float) -> void:
	if is_night:
		return
	var minutes := float(Save.data["settings"].get("bedtime_minutes", 20))
	if minutes <= 0.0:
		return
	_elapsed += delta
	if _elapsed >= minutes * 60.0:
		is_night = true
		_go_to_street()


func reset() -> void:
	is_night = false
	_elapsed = 0.0


func _go_to_street() -> void:
	var scene := get_tree().current_scene
	if scene == null or scene.scene_file_path == GATE:
		return  # yetişkin paneldeyken bölünmez; sokağa dönünce akşam olur
	if scene.has_method("fall_asleep"):
		scene.fall_asleep()
		return
	# Oyuncağın içinden: perde iner, sahne değişir, perde kalkar.
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	var veil := ColorRect.new()
	veil.color = Color("2B2D4F")
	veil.modulate.a = 0.0
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP  # geçiş sırasında dokunuşlar yutulur
	layer.add_child(veil)
	Sfx.play("sleep")
	var t := create_tween()
	t.tween_property(veil, "modulate:a", 1.0, FADE).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void: get_tree().change_scene_to_file(STREET))
	t.tween_property(veil, "modulate:a", 0.0, FADE).set_trans(Tween.TRANS_SINE)
	t.tween_callback(layer.queue_free)
