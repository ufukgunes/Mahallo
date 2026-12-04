extends "base.gd"
## Mağaza (store.gd) Google Play Billing eklentisinin arayüzüyle: sahte bir BillingClient
## verilir, yanıtlar elle gönderilir. Ayrıca oyuncakta Android geri hareketinin çocuğu
## sokağa atmadığı denetlenir.


## BillingClient (eklenti sürüm 3.x) ile aynı sinyal ve yöntemler; çağrıları kaydeder.
class FakeClient extends Node:
	signal connected
	signal disconnected
	signal connect_error(response_code: int, debug_message: String)
	signal query_product_details_response(response: Dictionary)
	signal query_purchases_response(response: Dictionary)
	signal on_purchase_updated(response: Dictionary)
	signal consume_purchase_response(response: Dictionary)
	signal acknowledge_purchase_response(response: Dictionary)

	var calls: Array = []
	var purchase_code := 0

	func start_connection() -> void:
		calls.append("start")

	func query_purchases(_type: int, _subs := false) -> void:
		calls.append("query_purchases")

	func query_product_details(list: PackedStringArray, _type: int) -> void:
		calls.append("details:" + ",".join(list))

	func purchase(product_id: String, _a := "", _b := "", _c := false) -> Dictionary:
		calls.append("purchase:" + product_id)
		return {"response_code": purchase_code}

	func acknowledge_purchase(token: String) -> void:
		calls.append("ack:" + token)


func _purchase(state: int, ack := false, token := "tok") -> Dictionary:
	return {"product_ids": PackedStringArray(["full_box"]), "purchase_state": state,
		"is_acknowledged": ack, "purchase_token": token}


func _run() -> void:
	await _back_gesture()
	await _billing()


func _back_gesture() -> void:
	var toy := await _scene("res://scenes/toys/bakery.tscn", 0.6)
	toy.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait(0.4)
	_check("back gesture keeps the child in the toy", current_scene == toy and is_instance_valid(toy))


func _billing() -> void:
	save.data["purchases"] = {}
	var g := await _scene("res://scenes/parent_gate.tscn", 0.4)
	var fake := FakeClient.new()
	store.attach_billing(fake)
	_check("connects on attach", fake.calls == ["start"], fake.calls)
	_check("store present: paid toys locked", not store.is_unlocked("music") and store.is_unlocked("bakery"))
	_check("cannot buy before connecting", not store.can_purchase())

	# Mağaza bildirimi kapı geçilmeden gelirse panel çökmemeli (eskiden null hatası).
	fake.connected.emit()
	_check("on connect: purchases and details asked", fake.calls.has("query_purchases") and fake.calls.has("details:full_box"), fake.calls)
	_check("cannot buy before product details", not store.can_purchase())
	fake.query_product_details_response.emit({"response_code": 0, "product_details": [
		{"product_id": "full_box", "one_time_purchase_offer_details_list": [{"formatted_price": "₺149,99"}]}]})
	_check("price from store", store.price_text == "₺149,99", store.price_text)
	_check("can buy when ready", store.can_purchase())

	g._unlock()
	await _wait(0.3)
	_check("buy button shows store price", g._buy_button.text.strip_edges() == "Satın al (₺149,99)", g._buy_button.text)
	_check("no fake purchase buttons with a real store", g._revoke_button == null and g._locks_button == null)

	fake.calls.clear()
	_check("purchase starts the flow", store.purchase_full_box() and fake.calls == ["purchase:full_box"], fake.calls)
	_check("not owned until the store says so", not store.has_full_box())

	fake.on_purchase_updated.emit({"response_code": 1, "purchases": []})  # vazgeçti
	_check("cancel: still not owned", not store.has_full_box())

	fake.on_purchase_updated.emit({"response_code": 0, "purchases": [_purchase(2)]})
	_check("pending: not owned, waiting", not store.has_full_box() and store.pending and not store.can_purchase())
	_check("pending text", g._buy_button.text.strip_edges() == Texts.TR["buy_pending"], g._buy_button.text)

	fake.calls.clear()
	fake.on_purchase_updated.emit({"response_code": 0, "purchases": [_purchase(1, false, "abc")]})
	_check("purchased: owned and unlocked", store.has_full_box() and store.is_unlocked("music") and not store.pending)
	_check("purchased: acknowledged", fake.calls == ["ack:abc"], fake.calls)
	_check("panel shows owned", g._buy_button.text.strip_edges() == Texts.TR["buy_bought"], g._buy_button.text)

	fake.calls.clear()
	fake.on_purchase_updated.emit({"response_code": 0, "purchases": []})
	_check("partial update never revokes", store.has_full_box())
	fake.query_purchases_response.emit({"response_code": 12, "purchases": []})  # internet yok
	_check("failed query never revokes", store.has_full_box())
	fake.query_purchases_response.emit({"response_code": 0, "purchases": [_purchase(1, true)]})
	_check("acknowledged purchase is not acknowledged again", store.has_full_box() and fake.calls.is_empty(), fake.calls)
	fake.query_purchases_response.emit({"response_code": 0, "purchases": []})
	_check("refund: full store list without it revokes", not store.has_full_box() and not store.is_unlocked("music"))

	fake.on_purchase_updated.emit({"response_code": 7, "purchases": []})
	_check("already owned: asks the store again", fake.calls.has("query_purchases"), fake.calls)
	fake.query_purchases_response.emit({"response_code": 0, "purchases": [_purchase(1, true)]})
	_check("restore from store list", store.has_full_box())

	fake.disconnected.emit()
	_check("disconnected: cannot buy", not store.can_purchase())
	fake.calls.clear()
	store.refresh()
	_check("refresh reconnects", fake.calls == ["start"], fake.calls)

	# Testten sonra mağazasız hâle dön ki sonraki testler etkilenmesin.
	store._billing = null
	fake.queue_free()
	save.data["purchases"] = {}
	await _scene("res://scenes/street.tscn", 0.4)
