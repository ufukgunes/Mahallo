extends Node
## Uyku vakti. Oyun süresi ayarlanan dakikayı geçince ekran yumuşakça kararır,
## sokağa dönülür ve akşam olur. Ebeveyn kapısından sıfırlanır. 0 dakika = kapalı.
## Gece durumu kaydedilmez: uygulama yeniden açılınca yeni gün başlar. Uygulama arka
## planda uzun süre beklediyse de (kapatılmadan ertesi gün açılırsa) yeni gün başlar.
## Sayaç yalnızca oyun açıkken ilerler.

const STREET := "res://scenes/street.tscn"
const GATE := "res://scenes/parent_gate.tscn"
const FADE := 1.2
const NEW_DAY_AFTER := 2 * 60 * 60  # sn: arka planda bu kadar kalındıysa yeni gün

var is_night := false
var _elapsed := 0.0
var _paused_at := 0.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_paused_at = Time.get_unix_time_from_system()
	elif what == NOTIFICATION_APPLICATION_RESUMED and _paused_at > 0.0:
		var away := Time.get_unix_time_from_system() - _paused_at
		_paused_at = 0.0
		if away >= NEW_DAY_AFTER:
			_new_day()


func _new_day() -> void:
	var was_night := is_night
	reset()
	var scene := get_tree().current_scene
	if was_night and scene != null and scene.scene_file_path == STREET:
		# Uyuyan sokak gündüz hâliyle yeniden açılır (bildirim sırasında değil, hemen sonra).
		get_tree().reload_current_scene.call_deferred()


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
