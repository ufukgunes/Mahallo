extends Node
## Satın alma arayüzü — SADECE TASLAK. Prototipte her oyuncak açıktır.
## Gerçek mağaza eklentileri (Google Play Billing, StoreKit) sonra bağlanacak.

const FREE_TOYS := ["bakery", "market", "florist"]


func is_unlocked(_toy_id: String) -> bool:
	return true
