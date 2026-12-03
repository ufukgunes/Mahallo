extends Node
## Uyku vakti taslağı. Oyun süresi ayarlanan dakikayı geçince sokağa dönülür
## ve akşam olur. Ebeveyn kapısından sıfırlanır. 0 dakika = kapalı.

const STREET := "res://scenes/street.tscn"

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
		get_tree().change_scene_to_file(STREET)


func reset() -> void:
	is_night = false
	_elapsed = 0.0
