extends Node
## Satın alma arayüzü — SADECE TASLAK. Gerçek mağaza eklentileri (Google Play Billing,
## StoreKit) henüz bağlı değil; satın alma yalnızca hata ayıklama derlemesinde
## taklit edilir. Prototipte kilitler kapalıdır, yani her oyuncak açıktır.
##
## Gerçek eklenti bağlanınca değişecek yerler: purchase_full_box() ve restore().
## Sahiplik bilgisi kayıt dosyasında yalnızca önbellektir; asıl kaynak mağazadır ve
## her açılışta restore() ile doğrulanmalıdır.

signal changed

## Kalıcı ve süresiz ücretsiz oyuncaklar. Diğerleri "Tam Kutu" ile açılır.
const FREE_TOYS := ["bakery", "market", "florist"]
const FULL_BOX := "full_box"  # mağazadaki tek seferlik ürünün kimliği
## Tam Kutu ile açılan oyuncaklar ve satın alma sayfasında gösterilecek resimleri.
const PAID_TOYS := {
	"music": "res://assets/street/shop_music.png",
	"tailor": "res://assets/street/shop_tailor.png",
	"aquarium": "res://assets/street/shop_aquarium.png",
}

## Kilitler açıkken ücretsiz olmayan oyuncaklar Tam Kutu olmadan kilitli görünür.
## Mağaza bağlanana kadar kapalıdır; ebeveyn panelinden denemek için açılır, kaydedilmez.
var preview_locks := false
## Yetişkin kapısı geçilince hangi sayfanın açılacağı: "" ayarlar, FULL_BOX satın alma.
var gate_intent := ""


func has_full_box() -> bool:
	return bool(Save.data.get("purchases", {}).get(FULL_BOX, false))


func is_unlocked(toy_id: String) -> bool:
	return not preview_locks or toy_id in FREE_TOYS or has_full_box()


## Satın alma şu an yapılabilir mi? Mağaza bağlanana kadar yalnızca hata ayıklama derlemesinde.
func can_purchase() -> bool:
	return OS.is_debug_build()


## TASLAK: gerçek satın alma akışı burada başlatılacak. Şimdilik yalnızca hata
## ayıklama derlemesinde satın almayı taklit eder; sürüm derlemesinde hiçbir şey yapmaz.
func purchase_full_box() -> bool:
	if not can_purchase():
		return false
	_set_full_box(true)
	return true


## TASLAK: mağazadan önceki satın alımlar sorulacak (yeni cihaz, yeniden kurulum).
func restore() -> bool:
	return has_full_box()


## Yalnızca denemeler için: taklit satın alımı geri alır.
func debug_revoke() -> void:
	if OS.is_debug_build():
		_set_full_box(false)


func _set_full_box(owned: bool) -> void:
	if not Save.data.has("purchases"):
		Save.data["purchases"] = {}
	Save.data["purchases"][FULL_BOX] = owned
	Save.save_game()
	changed.emit()
