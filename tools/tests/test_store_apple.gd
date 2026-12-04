extends "base.gd"
## iOS satın alma köprüsü (store_apple.gd): sahte bir yerel "GodotIap" nesnesi OpenIAP'ın
## istek kimlikli eşzamansız protokolünü taklit eder. Köprü store.gd'ye bağlanır ve satın
## alma, bekleyen ödeme, işlemi bitirme, iade ve hata durumları uçtan uca denenir.

const StoreApple := preload("res://scripts/store_apple.gd")


## OpenIAP Apple yerel sınıfıyla aynı sinyaller; eşzamansız çağrılar {"requestId"} döner,
## sonuç bir kare sonra products_fetched ile gelir (gerçekte Swift Task'ı gibi).
class FakeNative extends Object:
	signal products_fetched(result: Dictionary)
	signal purchase_updated(purchase: Dictionary)
	signal purchase_error(error: Dictionary)
	signal connected(status: int)
	signal disconnected(status: int)

	var calls: Array = []
	var answers := {}  # method -> sonuç sözlüğü (requestId ve method eklenir)
	var purchase_answer := {"success": true}
	var _next := 0

	func _ask(method: String, arg := "") -> String:
		calls.append(method + ("" if arg == "" else ":" + arg))
		_next += 1
		var result: Dictionary = answers.get(method, {"success": true}).duplicate(true)
		result["method"] = method
		result["requestId"] = str(_next)
		(func() -> void: products_fetched.emit(result)).call_deferred()
		return JSON.stringify({"requestId": str(_next)})

	func initConnection() -> String:
		return _ask("initConnection")

	func fetchProducts(json: String) -> String:
		return _ask("fetchProducts", ",".join(JSON.parse_string(json)["skus"]))

	func getAvailablePurchases(_json: String) -> String:
		return _ask("getAvailablePurchases")

	func finishTransaction(json: String) -> String:
		return _ask("finishTransaction", String(JSON.parse_string(json)["purchase"]["transactionId"]))

	func requestPurchaseWithPayload(json: String) -> String:
		calls.append("buy:" + String(JSON.parse_string(json)["requestPurchase"]["apple"]["sku"]))
		return JSON.stringify(purchase_answer)


func _p(state: String, tx := "t1") -> Dictionary:
	return {"id": tx, "transactionId": tx, "productId": "full_box", "purchaseState": state, "store": "apple"}


func _list(purchases: Array) -> Dictionary:
	return {"success": true, "purchasesJson": JSON.stringify(purchases)}


func _run() -> void:
	_check("not available on desktop", not StoreApple.is_available())
	save.data["purchases"] = {}
	var g := await _scene("res://scenes/parent_gate.tscn", 0.4)
	var native := FakeNative.new()
	native.answers["fetchProducts"] = {"success": true, "productsJson": JSON.stringify([
		{"id": "full_box", "displayPrice": "₺149,99", "type": "in-app"}])}
	native.answers["getAvailablePurchases"] = _list([])
	var bridge := StoreApple.new(native)
	store.attach_billing(bridge)
	_check("store present: paid toys locked", not store.is_unlocked("music") and store.is_unlocked("bakery"))
	await _wait(0.3)
	_check("connect, then purchases and products asked",
		native.calls == ["initConnection", "getAvailablePurchases", "fetchProducts:full_box"], native.calls)
	_check("price from App Store", store.price_text == "₺149,99", store.price_text)
	_check("can buy when ready", store.can_purchase())
	g._unlock()
	await _wait(0.3)
	_check("buy button shows store price", g._buy_button.text.strip_edges() == "Satın al (₺149,99)", g._buy_button.text)

	native.calls.clear()
	_check("purchase opens the App Store sheet", store.purchase_full_box() and native.calls == ["buy:full_box"], native.calls)
	_check("not owned until the store says so", not store.has_full_box())

	native.purchase_error.emit({"code": "user-cancelled", "message": "x"})
	_check("cancel: still not owned, can buy again", not store.has_full_box() and store.can_purchase())

	native.purchase_updated.emit(_p("pending"))
	_check("pending (Ask to Buy): not owned, waiting", not store.has_full_box() and store.pending and not store.can_purchase())

	native.calls.clear()
	native.purchase_updated.emit({"purchaseJson": JSON.stringify(_p("purchased", "t9")), "productId": "full_box"})
	await _wait(0.2)
	_check("purchased: owned and unlocked", store.has_full_box() and store.is_unlocked("music") and not store.pending)
	_check("purchased: transaction finished once", native.calls == ["finishTransaction:t9"], native.calls)

	native.calls.clear()
	native.answers["getAvailablePurchases"] = _list([_p("purchased", "t9")])
	store.refresh()
	await _wait(0.2)
	_check("refresh: finished transaction is not finished again",
		native.calls == ["getAvailablePurchases"] and store.has_full_box(), native.calls)

	native.answers["getAvailablePurchases"] = {"success": false, "code": "network-error"}
	store.refresh()
	await _wait(0.2)
	_check("failed query never revokes", store.has_full_box())
	native.answers["getAvailablePurchases"] = {"success": true, "purchasesJson": "not json"}
	store.refresh()
	await _wait(0.2)
	_check("broken answer never revokes", store.has_full_box())

	native.answers["getAvailablePurchases"] = _list([])
	store.refresh()
	await _wait(0.2)
	_check("refund: full store list without it revokes", not store.has_full_box() and not store.is_unlocked("music"))

	native.calls.clear()
	native.answers["getAvailablePurchases"] = _list([_p("purchased", "t9")])
	native.purchase_error.emit({"code": "already-owned"})
	await _wait(0.2)
	_check("already owned: asks the store again and restores",
		native.calls.has("getAvailablePurchases") and store.has_full_box(), native.calls)

	native.purchase_answer = {"success": false, "code": "user-cancelled"}
	save.data["purchases"] = {}
	_check("refused sheet: purchase reports not started", not store.purchase_full_box())

	native.answers["initConnection"] = {"success": false, "error": "no storekit"}
	store._is_connected = false
	store.refresh()
	await _wait(0.2)
	_check("failed connection: cannot buy", not store.can_purchase())

	# Testten sonra mağazasız hâle dön ki sonraki testler etkilenmesin.
	store._billing = null
	bridge.queue_free()
	native.free()
	save.data["purchases"] = {}
	await _scene("res://scenes/street.tscn", 0.4)
