extends RefCounted
## Yetişkin ekranlarındaki yazılar (yetişkin kapısı, ebeveyn paneli, Tam Kutu sayfası).
## Oyuncaklarda yazı yoktur. Dil cihazın diline göre seçilir: Türkçe cihazda Türkçe,
## diğer bütün dillerde İngilizce. Yeni yazı eklerken iki tabloya da ekleyin.

const TR := {
	"gate_prompt": "Yetişkinler için: sonucu yazın",
	"panel_title": "Ebeveyn Paneli",
	"bedtime_off": "Uyku vakti: kapalı",
	"bedtime_in": "Uyku vakti: %d dk sonra",
	"new_day": "Yeni güne başla",
	"sound_on": "Ses: açık",
	"sound_off": "Ses: kapalı",
	"full_box": "Tam Kutu",
	"box_owned": "Tam Kutu açık: bütün oyuncaklar sizin.",
	"box_pitch": "Bütün oyuncaklar tek seferlik satın almayla açılır.\nAbonelik yok, reklam yok. Fırın, Pazar ve Çiçekçi her zaman ücretsiz.",
	"buy_bought": "Satın alındı",
	"buy_soon": "Yakında",
	"buy_pending": "Ödeme bekleniyor",
	"buy_offline": "Mağazaya bağlanılamadı",
	"buy": "Satın al",
	"restore": "Satın alımı geri yükle",
	"settings": "Ayarlar",
	# Yalnızca hata ayıklama derlemesinde görünenler:
	"debug_buy": "Satın al (deneme)",
	"debug_revoke": "Deneme: geri al",
	"debug_locks_on": "Deneme: kilitler açık",
	"debug_locks_off": "Deneme: kilitler kapalı",
}
const EN := {
	"gate_prompt": "For grown-ups: type the answer",
	"panel_title": "Parent Panel",
	"bedtime_off": "Bedtime: off",
	"bedtime_in": "Bedtime: in %d min",
	"new_day": "Start a new day",
	"sound_on": "Sound: on",
	"sound_off": "Sound: off",
	"full_box": "Full Box",
	"box_owned": "Full Box unlocked: all the toys are yours.",
	"box_pitch": "A single one-time purchase unlocks all the toys.\nNo subscription, no ads. The Bakery, Market Stall and Florist are always free.",
	"buy_bought": "Purchased",
	"buy_soon": "Coming soon",
	"buy_pending": "Payment pending",
	"buy_offline": "Store unavailable",
	"buy": "Buy",
	"restore": "Restore purchase",
	"settings": "Settings",
	"debug_buy": "Buy (test)",
	"debug_revoke": "Test: revoke",
	"debug_locks_on": "Test: locks on",
	"debug_locks_off": "Test: locks off",
}

## Boşsa cihazın dili kullanılır. Testler "tr" ya da "en" yazarak dili sabitler.
static var lang := ""


static func t(key: String) -> String:
	var code := lang if lang != "" else OS.get_locale_language()
	var table: Dictionary = TR if code == "tr" else EN
	return table[key]
