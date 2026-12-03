extends Node
## Satın alma arayüzü — SADECE TASLAK. Prototipte her oyuncak açıktır.
## Gerçek mağaza eklentileri (Google Play Billing, StoreKit) sonra bağlanacak.

## Kalıcı ve süresiz ücretsiz oyuncaklar. Diğerleri "Tam Kutu" ile açılacak.
const FREE_TOYS := ["bakery", "market", "florist"]

## Kilit önizlemesi: açılırsa ücretsiz olmayan oyuncaklar sokakta kilitli görünür.
## Yalnızca tasarımı denemek içindir; ebeveyn panelinden açılır ve kaydedilmez.
var preview_locks := false


func is_unlocked(toy_id: String) -> bool:
	return not preview_locks or toy_id in FREE_TOYS
