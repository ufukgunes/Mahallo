@tool
extends EditorPlugin
## Yalnızca editörde ve dışa aktarırken çalışır; oyunun içinde hiçbir şey yapmaz.
##
## iOS satın alması OpenIAP'ın godot-iap paketindeki StoreKit 2 GDExtension'ıyla yürür
## (addons/godot-iap/bin, MIT). Paketin kendi GDScript sarmalayıcısı ve Android kütüphanesi
## bilerek alınmadı: Android'de resmi Google Play Billing eklentisi kullanılıyor, iOS'ta
## yerel sınıfı scripts/store_apple.gd doğrudan çağırıyor. Bu eklenti iki çerçeveyi iOS
## paketine gömer; dışa aktarılan Xcode projesi ayrıca tools/ios/fix_ios_embed.sh ile
## düzeltilir (çerçevelerin Info.plist dosyaları ve "Embed Frameworks" adımı).

const FRAMEWORKS: Array[String] = [
	"res://addons/godot-iap/bin/ios/GodotIap.framework",
	"res://addons/godot-iap/bin/ios/SwiftGodotRuntime.framework",
]

var _export_plugin: AppleExport


func _enter_tree() -> void:
	_export_plugin = AppleExport.new()
	add_export_plugin(_export_plugin)


func _exit_tree() -> void:
	remove_export_plugin(_export_plugin)
	_export_plugin = null


class AppleExport extends EditorExportPlugin:
	func _get_name() -> String:
		return "MahalloIOS"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformIOS

	func _export_begin(_features: PackedStringArray, _debug: bool, _path: String, _flags: int) -> void:
		for path in FRAMEWORKS:
			if not DirAccess.dir_exists_absolute(path):
				push_error("[MahalloIOS] Çerçeve yok: %s" % path)
				continue
			# Godot 4.5+ adı; eski sürümlerde iOS'a özel ad kullanılır.
			if has_method("add_apple_embedded_platform_embedded_framework"):
				call("add_apple_embedded_platform_embedded_framework", path)
			else:
				call("add_ios_embedded_framework", path)
