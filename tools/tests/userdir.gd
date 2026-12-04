extends SceneTree
## run.py için: oyunun kayıt klasörünü yazar (testlerden önce kayıt kenara alınır).


func _init() -> void:
	print("USERDIR=" + OS.get_user_data_dir())
	quit()
