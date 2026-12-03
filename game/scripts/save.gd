extends Node
## Kayıt sistemi. Atomik yazar: önce geçici dosya, sonra yeniden adlandırma.
## Bir önceki kaydın yedeğini tutar.

const PATH := "user://save.json"
const TMP := "user://save.json.tmp"
const BAK := "user://save.json.bak"
const VERSION := 1

var data: Dictionary = {}


func _ready() -> void:
	load_game()


func _defaults() -> Dictionary:
	return {
		"version": VERSION,
		"toys": {},
		"settings": {"bedtime_minutes": 20},
		"street_x": 960.0,
	}


func load_game() -> void:
	var loaded := _read(PATH)
	if loaded.is_empty():
		loaded = _read(BAK)
	data = _defaults()
	data.merge(loaded, true)
	data["version"] = VERSION


func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary and parsed.has("version"):
		return parsed
	return {}


func save_game() -> void:
	var f := FileAccess.open(TMP, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()
	if FileAccess.file_exists(PATH):
		DirAccess.copy_absolute(PATH, BAK)
	if DirAccess.rename_absolute(TMP, PATH) != OK:
		DirAccess.remove_absolute(PATH)
		DirAccess.rename_absolute(TMP, PATH)


func get_toy(toy_id: String, key: String, default: Variant = null) -> Variant:
	return data["toys"].get(toy_id, {}).get(key, default)


func set_toy(toy_id: String, key: String, value: Variant) -> void:
	if not data["toys"].has(toy_id):
		data["toys"][toy_id] = {}
	data["toys"][toy_id][key] = value
	save_game()
