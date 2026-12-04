extends Node
## Satın alma arayüzü. Android sürümünde resmi Google Play Billing eklentisiyle
## (addons/GodotGooglePlayBilling, sürüm 3.x, BillingClient sınıfı), iOS'ta StoreKit 2 ile
## (scripts/store_apple.gd, aynı arayüzü sunan köprü) çalışır. İkisi de yoksa (masaüstü,
## editör, testler, gradle'sız hata ayıklama APK'sı) satın alma yalnızca hata ayıklama
## derlemesinde taklit edilir.
##
## Ürün: "full_box" — iki mağazada da tek seferlik (tüketilmeyen) uygulama içi ürün.
## Sahiplik Save.data içinde önbellektir; asıl kaynak mağazadır. Mağazanın TAM listesi
## (query_purchases yanıtı, response_code OK) geldiğinde sahiplik ona göre düzeltilir:
## iade edilen satın alma kilitlenir. Kısmi güncellemeler (on_purchase_updated) ve hatalı
## yanıtlar sahipliği asla kaldırmaz; internetsiz açılışta Tam Kutu kaybolmaz.

signal changed

## Kalıcı ve süresiz ücretsiz oyuncaklar. Diğerleri "Tam Kutu" ile açılır.
const FREE_TOYS := ["bakery", "market", "florist"]
const FULL_BOX := "full_box"  # Play Console'daki tek seferlik ürün kimliği

## Tam Kutu ile açılan oyuncaklar ve satın alma sayfasında gösterilecek resimleri.
const PAID_TOYS := {
	"music": "res://assets/street/shop_music.png",
	"tailor": "res://assets/street/shop_tailor.png",
	"aquarium": "res://assets/street/shop_aquarium.png",
}

const StoreApple := preload("res://scripts/store_apple.gd")
const PLUGIN := "GodotGooglePlayBilling"
const CLIENT_SCRIPT := "res://addons/GodotGooglePlayBilling/BillingClient.gd"
## BillingClient sabitleri (eklenti yokken de derlensin diye burada sayı olarak).
const RESPONSE_OK := 0  # BillingResponseCode.OK
const RESPONSE_USER_CANCELED := 1
const RESPONSE_ITEM_ALREADY_OWNED := 7
const STATE_PURCHASED := 1  # PurchaseState.PURCHASED
const STATE_PENDING := 2  # PurchaseState.PENDING
const TYPE_INAPP := 0  # ProductType.INAPP

## Kilitlerin denenmesi (yalnızca mağaza yokken anlamlı): ebeveyn panelinden açılır,
## kaydedilmez. Mağaza bağlıyken kilitler her zaman etkindir.
var preview_locks := false
## Yetişkin kapısı geçilince hangi sayfanın açılacağı: "" ayarlar, FULL_BOX satın alma.
var gate_intent := ""
## Mağazadan gelen yerel fiyat metni (örn. "₺149,99"). Fiyat koda yazılmaz.
var price_text := ""
## Ödemesi henüz tamamlanmamış (PENDING) bir Tam Kutu satın alımı var mı?
var pending := false

var _billing: Node = null  # BillingClient (ya da testlerde aynı arayüzlü sahte düğüm)
var _is_connected := false
var _product_ready := false  # ürün ayrıntıları geldi mi (satın almadan önce şart)


func _ready() -> void:
	if Engine.has_singleton(PLUGIN) and ResourceLoader.exists(CLIENT_SCRIPT):
		attach_billing(load(CLIENT_SCRIPT).new())
	elif StoreApple.is_available():
		attach_billing(StoreApple.new())  # iOS: StoreKit 2, aynı arayüz


## Mağaza istemcisini bağlar. Testler aynı sinyal ve yöntemlere sahip sahte bir düğüm verir.
func attach_billing(client: Node) -> void:
	_billing = client
	add_child(client)
	client.connected.connect(_on_connected)
	client.disconnected.connect(_on_disconnected)
	client.connect_error.connect(_on_connect_error)
	client.query_product_details_response.connect(_on_product_details)
	client.query_purchases_response.connect(_on_query_purchases)
	client.on_purchase_updated.connect(_on_purchase_updated)
	client.acknowledge_purchase_response.connect(_on_acknowledged)
	client.start_connection()
	changed.emit()


## Gerçek mağaza bağlı mı? Değilse satın alma yalnızca hata ayıklamada taklit edilir.
func has_store() -> bool:
	return _billing != null


## Bağlantı koptuysa yeniden dener; bağlıysa satın alımları tazeler. Satın alma
## sayfası her açıldığında çağrılır.
func refresh() -> void:
	if _billing == null:
		return
	if _is_connected:
		_billing.query_purchases(TYPE_INAPP)
		if not _product_ready:
			_billing.query_product_details(PackedStringArray([FULL_BOX]), TYPE_INAPP)
	else:
		_billing.start_connection()


func _on_connected() -> void:
	_is_connected = true
	_billing.query_purchases(TYPE_INAPP)
	_billing.query_product_details(PackedStringArray([FULL_BOX]), TYPE_INAPP)
	changed.emit()


func _on_disconnected() -> void:
	_is_connected = false
	changed.emit()


func _on_connect_error(_code: int, _message: String) -> void:
	_is_connected = false
	changed.emit()


func _on_product_details(response: Dictionary) -> void:
	if int(response.get("response_code", -1)) != RESPONSE_OK:
		return
	for p: Dictionary in response.get("product_details", []):
		if p.get("product_id", "") != FULL_BOX:
			continue
		_product_ready = true
		var offers: Array = p.get("one_time_purchase_offer_details_list", [])
		if not offers.is_empty():
			price_text = String(offers[0].get("formatted_price", ""))
		changed.emit()
		return


## Mağazadaki bütün satın alımlar: sahipliğin asıl kaynağı.
func _on_query_purchases(response: Dictionary) -> void:
	if int(response.get("response_code", -1)) != RESPONSE_OK:
		return  # hata ya da internet yok: önbellekteki sahiplik korunur
	var state := _full_box_state(response.get("purchases", []))
	pending = state == STATE_PENDING
	if state == STATE_PURCHASED:
		_set_full_box(true)
	elif state != STATE_PENDING and has_full_box():
		_set_full_box(false)  # mağazada yok: iade edilmiş ya da iptal
	else:
		changed.emit()


## Satın alma akışının sonucu ya da bekleyen ödemenin değişmesi. Yalnızca ekler.
func _on_purchase_updated(response: Dictionary) -> void:
	var code := int(response.get("response_code", -1))
	if code == RESPONSE_ITEM_ALREADY_OWNED:
		_billing.query_purchases(TYPE_INAPP)
		return
	if code != RESPONSE_OK:
		changed.emit()  # vazgeçildi ya da hata: düğme eski hâline döner
		return
	var state := _full_box_state(response.get("purchases", []))
	pending = state == STATE_PENDING
	if state == STATE_PURCHASED:
		_set_full_box(true)
	else:
		changed.emit()


## Tam Kutu'nun durumunu döndürür (yoksa 0). Onaylanmamış satın alımı onaylar:
## tüketilmeyen ürün 3 gün içinde onaylanmazsa Google parayı iade eder.
func _full_box_state(purchases: Array) -> int:
	var best := 0
	for p: Dictionary in purchases:
		if not (FULL_BOX in Array(p.get("product_ids", []))):
			continue
		var state := int(p.get("purchase_state", 0))
		if state == STATE_PURCHASED:
			if not bool(p.get("is_acknowledged", false)) and String(p.get("purchase_token", "")) != "":
				_billing.acknowledge_purchase(String(p["purchase_token"]))
			return STATE_PURCHASED
		if state == STATE_PENDING:
			best = STATE_PENDING
	return best


func _on_acknowledged(_response: Dictionary) -> void:
	# Onay başarısızsa bir sonraki query_purchases yeniden dener; sahiplik zaten verildi.
	pass


func has_full_box() -> bool:
	return bool(Save.data.get("purchases", {}).get(FULL_BOX, false))


func is_unlocked(toy_id: String) -> bool:
	var locks := preview_locks or has_store()
	return not locks or toy_id in FREE_TOYS or has_full_box()


## Satın alma şu an yapılabilir mi?
func can_purchase() -> bool:
	if has_full_box():
		return false
	if _billing != null:
		return _is_connected and _product_ready and not pending
	return OS.is_debug_build()


## Satın alma akışını başlatır. Mağazada sonuç sonradan (changed sinyaliyle) gelir;
## dönen değer yalnızca akışın başlayıp başlamadığını söyler.
func purchase_full_box() -> bool:
	if not can_purchase():
		return false
	if _billing != null:
		var res: Dictionary = _billing.purchase(FULL_BOX)
		return int(res.get("response_code", -1)) == RESPONSE_OK
	_set_full_box(true)  # mağaza yok: hata ayıklama derlemesinde taklit
	return true


## Mağazadan önceki satın alımları yeniden sorar (yeni cihaz, yeniden kurulum).
## Sonuç changed sinyaliyle gelir; dönen değer şu anki sahipliktir.
func restore() -> bool:
	refresh()
	return has_full_box()


## Yalnızca denemeler için: taklit satın alımı geri alır. Mağaza bağlıyken çalışmaz.
func debug_revoke() -> void:
	if OS.is_debug_build() and _billing == null:
		_set_full_box(false)


func _set_full_box(owned: bool) -> void:
	if not Save.data.has("purchases"):
		Save.data["purchases"] = {}
	Save.data["purchases"][FULL_BOX] = owned
	Save.save_game()
	changed.emit()
