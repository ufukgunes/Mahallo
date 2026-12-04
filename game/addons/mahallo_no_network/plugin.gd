@tool
extends EditorPlugin
## Yalnızca editörde ve dışa aktarırken çalışır; oyunun içinde hiçbir şey yapmaz.
##
## Google Play Billing kütüphanesi (9.x), Google'ın tanılama kayıtları için
## com.google.android.datatransport üzerinden INTERNET ve ACCESS_NETWORK_STATE izni
## getiriyor. Mahallo internete bağlanmaz; satın alma Play Store uygulamasıyla cihaz
## içinde konuşarak yürür. Bu eklenti iki izni manifest birleştirmesinde kaldırır.
## Yalnızca gradle ile derlenen paketlere (Android Release) etki eder.

var _export_plugin: NoNetworkExport


func _enter_tree() -> void:
	_export_plugin = NoNetworkExport.new()
	add_export_plugin(_export_plugin)


func _exit_tree() -> void:
	remove_export_plugin(_export_plugin)
	_export_plugin = null


class NoNetworkExport extends EditorExportPlugin:
	func _get_name() -> String:
		return "MahalloNoNetwork"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_manifest_element_contents(_platform: EditorExportPlatform, _debug: bool) -> String:
		return """
    <uses-permission android:name="android.permission.INTERNET" tools:node="remove" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" tools:node="remove" />
"""
