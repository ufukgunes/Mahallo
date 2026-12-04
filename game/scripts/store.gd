extends Node
## Satın alma arayüzü: Android'de Google Play Billing (resmi eklenti) ile çalışır,
## diğer platformlarda ve masaüstünde hata ayıklama (mock) davranışına döner.
##
## Eklenti: Engine.has_singleton("GodotGooglePlayBilling")
## Ürün: "full_box" (tek seferlik uygulama içi satın alma / non-consumable).
## Sahiplik bilgisi Save.data içinde yerel önbellek olarak tutulur; asıl kaynak
## mağazadır ve bağlantı kurulduğunda otomatik doğrulanır.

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

## Kilitler açıkken ücretsiz olmayan oyuncaklar Tam Kutu olmadan kilitli görünür.
## Ebeveyn panelinden denemek için açılır, kaydedilmez.
var preview_locks := false
## Yetişkin kapısı geçilince hangi sayfanın açılacağı: "" ayarlar, FULL_BOX satın alma.
var gate_intent := ""
## Mağazadan çekilen yerel fiyat metni (örn. "₺149,99" ya da "$4.99").
var price_text := ""

var _billing: Object = null
var _is_connected := false


func _ready() -> void:
	if Engine.has_singleton("GodotGooglePlayBilling"):
		_billing = Engine.get_singleton("GodotGooglePlayBilling")
		_connect_billing_signals()
		_billing.start_connection()


func _connect_billing_signals() -> void:
	if _billing == null:
		return
	if _billing.has_signal("connected"):
		_billing.connected.connect(_on_connected)
	if _billing.has_signal("disconnected"):
		_billing.disconnected.connect(_on_disconnected)
	if _billing.has_signal("connect_error"):
		_billing.connect_error.connect(_on_connect_error)
	if _billing.has_signal("purchases_updated"):
		_billing.purchases_updated.connect(_on_purchases_updated)
	if _billing.has_signal("purchase_error"):
		_billing.purchase_error.connect(_on_purchase_error)
	if _billing.has_signal("product_details_query_completed"):
		_billing.product_details_query_completed.connect(_on_product_details_query_completed)
	elif _billing.has_signal("sku_details_query_completed"):
		_billing.sku_details_query_completed.connect(_on_product_details_query_completed)
	if _billing.has_signal("purchase_acknowledged"):
		_billing.purchase_acknowledged.connect(_on_purchase_acknowledged)
	if _billing.has_signal("query_purchases_response"):
		_billing.query_purchases_response.connect(_on_query_purchases_response)


func _on_connected() -> void:
	_is_connected = true
	# Önceki satın alımları sorgula (restore)
	_billing.query_purchases("inapp")
	# Ürün detaylarını ve fiyatını çek
	if _billing.has_method("query_product_details"):
		_billing.query_product_details([FULL_BOX], "inapp")
	elif _billing.has_method("query_sku_details"):
		_billing.query_sku_details([FULL_BOX], "inapp")
	changed.emit()


func _on_disconnected() -> void:
	_is_connected = false
	changed.emit()


func _on_connect_error(_code: int, _message: String) -> void:
	_is_connected = false
	changed.emit()


func _on_product_details_query_completed(products: Array) -> void:
	for p: Dictionary in products:
		var id: String = p.get("product_id", p.get("sku", ""))
		if id == FULL_BOX:
			if p.has("one_time_purchase_offer_details"):
				var offer: Dictionary = p["one_time_purchase_offer_details"]
				price_text = String(offer.get("formatted_price", ""))
			elif p.has("price"):
				price_text = String(p.get("price", ""))
			changed.emit()
			break


func _on_purchases_updated(purchases: Array) -> void:
	_process_purchases(purchases)


func _on_query_purchases_response(result: Dictionary) -> void:
	var purchases: Array = result.get("purchases", [])
	_process_purchases(purchases)


func _process_purchases(purchases: Array) -> void:
	var found_full_box := false
	for p: Dictionary in purchases:
		var state := int(p.get("purchase_state", 1))
		# 1 = PURCHASED (BillingClient.PurchaseState.PURCHASED)
		if state == 1:
			var products: Array = p.get("products", [p.get("sku", "")])
			if FULL_BOX in products:
				found_full_box = true
				_set_full_box(true)
				var is_ack := bool(p.get("is_acknowledged", false))
				var token := String(p.get("purchase_token", ""))
				if not is_ack and token != "" and _billing != null:
					_billing.acknowledge_purchase(token)
	if not found_full_box and _billing != null and not OS.is_debug_build():
		# Mağazada kayıt yoksa ve sürüm derlemesiyse yetkiyi kaldır
		if has_full_box():
			_set_full_box(false)


func _on_purchase_acknowledged(_token: String) -> void:
	_set_full_box(true)


func _on_purchase_error(_code: int, _message: String) -> void:
	changed.emit()


func has_full_box() -> bool:
	return bool(Save.data.get("purchases", {}).get(FULL_BOX, false))


func is_unlocked(toy_id: String) -> bool:
	return not preview_locks or toy_id in FREE_TOYS or has_full_box()


## Satın alma şu an yapılabilir mi?
func can_purchase() -> bool:
	if _billing != null:
		return _is_connected and not has_full_box()
	return OS.is_debug_build()


## Satın alma akışını başlatır.
func purchase_full_box() -> bool:
	if _billing != null and _is_connected:
		if has_full_box():
			return false
		var res: Variant
		if _billing.has_method("purchase"):
			res = _billing.purchase(FULL_BOX)
		elif _billing.has_method("purchase_product"):
			res = _billing.purchase_product(FULL_BOX)
		return res == OK if res is int else true
	elif can_purchase():
		_set_full_box(true)
		return true
	return false


## Mağazadan önceki satın alımları sorgular.
func restore() -> bool:
	if _billing != null and _is_connected:
		_billing.query_purchases("inapp")
		return has_full_box()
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
