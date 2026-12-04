extends Node
## iOS satın alma köprüsü: OpenIAP godot-iap paketinin StoreKit 2 yerel sınıfını ("GodotIap",
## addons/godot-iap/bin) Google Play eklentisinin BillingClient arayüzüne çevirir. Böylece
## store.gd sahiplik, bekleyen ödeme ve iade mantığını iki mağazada aynı kodla yürütür.
##
## Yerel sınıfın eşzamansız çağrıları hemen {"requestId": ...} döndürür; sonuç sonradan
## products_fetched sinyaliyle {"method", "requestId", "success", ...} olarak gelir.
## Satın alma sonucu purchase_updated / purchase_error sinyalleriyle gelir.
## Yalnızca bu dosyanın kullandığı beş çağrı var: initConnection, fetchProducts,
## getAvailablePurchases, requestPurchaseWithPayload, finishTransaction.

signal connected
signal disconnected
signal connect_error(response_code: int, debug_message: String)
signal query_product_details_response(response: Dictionary)
signal query_purchases_response(response: Dictionary)
signal on_purchase_updated(response: Dictionary)
signal acknowledge_purchase_response(response: Dictionary)

const NATIVE_CLASS := "GodotIap"
## BillingClient yanıt kodları (store.gd ile aynı anlam).
const OK := 0
const USER_CANCELED := 1
const ERROR := 6
const ITEM_ALREADY_OWNED := 7
## BillingClient satın alma durumları.
const STATE_UNSPECIFIED := 0
const STATE_PURCHASED := 1
const STATE_PENDING := 2
## Eşzamansız bir çağrının en uzun bekleme süresi (ms).
const TIMEOUT_MS := 30000

var _native: Object = null
var _results := {}  # "method:requestId" -> sonuç sözlüğü
## Mağazanın ham satın alma kayıtları, işlem kimliğine göre: finishTransaction bunları ister.
var _raw := {}
## Bu açılışta bitirilmiş işlemler: her yenilemede yeniden bitirmeye çalışılmaz.
var _finished := {}


## iOS'ta yerel sınıf yüklüyse true. Masaüstünde, editörde ve testlerde false.
static func is_available() -> bool:
	return OS.get_name() == "iOS" and ClassDB.class_exists(NATIVE_CLASS) and ClassDB.can_instantiate(NATIVE_CLASS)


## Testler aynı sinyal ve yöntemlere sahip sahte bir nesne verir.
func _init(native: Object = null) -> void:
	_native = native if native != null else ClassDB.instantiate(NATIVE_CLASS)
	_native.connect("products_fetched", _on_native_result)
	_native.connect("purchase_updated", _on_native_purchase)
	_native.connect("purchase_error", _on_native_purchase_error)
	if _native.has_signal("disconnected"):
		_native.connect("disconnected", func(_code: int = 0) -> void: disconnected.emit())


# --- BillingClient arayüzü ---------------------------------------------------------

func start_connection() -> void:
	var res := await _call("initConnection")
	if res.get("success", false):
		connected.emit()
	else:
		connect_error.emit(ERROR, String(res.get("error", "initConnection failed")))


func query_product_details(product_ids: PackedStringArray, _type: int) -> void:
	var request := {"skus": Array(product_ids), "type": "in-app"}
	var res := await _call("fetchProducts", [JSON.stringify(request)])
	if not res.get("success", false):
		query_product_details_response.emit({"response_code": ERROR, "product_details": []})
		return
	var details: Array = []
	var products = _parse(String(res.get("productsJson", "[]")))
	if products is Array:
		for p in products:
			if p is Dictionary:
				details.append({
					"product_id": String(p.get("id", "")),
					"one_time_purchase_offer_details_list": [
						{"formatted_price": String(p.get("displayPrice", ""))}],
				})
	query_product_details_response.emit({"response_code": OK, "product_details": details})


## Mağazadaki bütün geçerli satın alımlar (StoreKit "current entitlements").
func query_purchases(_type: int, _subs := false) -> void:
	var res := await _call("getAvailablePurchases", ["{}"])
	var list = _parse(String(res.get("purchasesJson", ""))) if res.get("success", false) else null
	if not list is Array:
		# Hata ya da bozuk yanıt: store.gd önbellekteki sahipliği korur.
		query_purchases_response.emit({"response_code": ERROR, "purchases": []})
		return
	var purchases: Array = []
	for p in list:
		if p is Dictionary:
			purchases.append(_to_billing(p))
	query_purchases_response.emit({"response_code": OK, "purchases": purchases})


## Satın alma ekranını açar. Sonuç purchase_updated / purchase_error ile gelir.
func purchase(product_id: String, _a := "", _b := "", _c := false) -> Dictionary:
	var payload := {"type": "in-app", "requestPurchase": {"apple": {"sku": product_id}}}
	var raw = _native.call("requestPurchaseWithPayload", JSON.stringify(payload))
	var res = _parse(str(raw)) if raw != null else null
	if res is Dictionary and (res.get("success", false) or res.get("status", "") == "pending" or res.get("pending", false)):
		return {"response_code": OK}
	var code := String(res.get("code", "")) if res is Dictionary else ""
	return {"response_code": _billing_code(code)}


## Tüketilmeyen ürünün işlemini bitirir. Apple'da "onay" karşılığı budur: bitirilmeyen
## işlem her açılışta yeniden gelir.
func acknowledge_purchase(token: String) -> void:
	if _finished.has(token) or not _raw.has(token):
		return
	_finished[token] = true
	var args := {"purchase": _raw[token], "isConsumable": false}
	var res := await _call("finishTransaction", [JSON.stringify(args)])
	if not res.get("success", false):
		_finished.erase(token)  # bir sonraki yenilemede yeniden denenir
	acknowledge_purchase_response.emit({"response_code": OK if res.get("success", false) else ERROR, "purchase_token": token})


# --- Yerel sinyaller ---------------------------------------------------------------

func _on_native_result(result: Dictionary) -> void:
	var method := String(result.get("method", ""))
	var request_id := String(result.get("requestId", ""))
	if not method.is_empty() and not request_id.is_empty():
		_results["%s:%s" % [method, request_id]] = result


func _on_native_purchase(purchase: Dictionary) -> void:
	# Paket ham kaydı purchaseJson içinde de gönderir; asıl biçim odur.
	var canonical = _parse(String(purchase.get("purchaseJson", ""))) if purchase.has("purchaseJson") else null
	var p: Dictionary = canonical if canonical is Dictionary else purchase
	on_purchase_updated.emit({"response_code": OK, "purchases": [_to_billing(p)]})


func _on_native_purchase_error(error: Dictionary) -> void:
	on_purchase_updated.emit({"response_code": _billing_code(String(error.get("code", ""))), "purchases": []})


# --- Yardımcılar -------------------------------------------------------------------

## Yerel eşzamansız çağrı: requestId döner, sonucu products_fetched ile bekler.
func _call(method: String, args: Array = []) -> Dictionary:
	var pending = _native.callv(method, args)
	var parsed = _parse(str(pending)) if pending is String else null
	if not parsed is Dictionary:
		return {"success": false, "code": "service-error", "error": "%s: geçersiz yanıt" % method}
	var request_id := String(parsed.get("requestId", ""))
	if request_id.is_empty():
		return parsed  # hemen sonuçlanan çağrı
	var key := "%s:%s" % [method, request_id]
	var deadline := Time.get_ticks_msec() + TIMEOUT_MS
	while not _results.has(key):
		if Time.get_ticks_msec() > deadline or not is_inside_tree():
			return {"success": false, "code": "service-timeout", "error": "%s zaman aşımı" % method}
		await get_tree().process_frame
	var result: Dictionary = _results[key]
	_results.erase(key)
	return result


## OpenIAP satın alma kaydını BillingClient biçimine çevirir. Bitirilmemiş işlemler
## is_acknowledged=false gelir; store.gd bunları acknowledge_purchase ile bitirtir.
func _to_billing(p: Dictionary) -> Dictionary:
	var token := String(p.get("transactionId", p.get("id", "")))
	if not token.is_empty():
		_raw[token] = p
	var state := STATE_UNSPECIFIED
	match String(p.get("purchaseState", "")).to_lower():
		"purchased":
			state = STATE_PURCHASED
		"pending":
			state = STATE_PENDING
	return {
		"product_ids": PackedStringArray([String(p.get("productId", ""))]),
		"purchase_state": state,
		"is_acknowledged": _finished.has(token),
		"purchase_token": token,
	}


func _billing_code(code: String) -> int:
	match code:
		"user-cancelled":
			return USER_CANCELED
		"already-owned":
			return ITEM_ALREADY_OWNED
	return ERROR


## JSON.parse_string bozuk girdide konsola hata yazar; bu sessizce null döner.
static func _parse(text: String) -> Variant:
	var json := JSON.new()
	return json.data if json.parse(text) == OK else null
