# App Store (iOS) — durum takibi

> **Nasıl kullanılır:** Bir adımı bitirdiğinizde ya da bir şey değiştiğinde bana yazın
> ("Team ID şu", "API anahtarını GitHub'a ekledim" gibi). Bu dosyayı ben güncellerim ve
> sıradaki adımdan devam ederim.
>
> **Sırlar buraya yazılmaz:** sertifika, `.p8` API anahtarı, parola bu dosyaya ve git'e
> girmez; yalnızca GitHub Secrets'a konur.

Durum işaretleri: ✅ bitti · 🟡 sürüyor · ⬜ başlanmadı · ⛔ bir şeyi bekliyor · ❔ bilinmiyor, sorulacak

## Şu an

- **Son güncelleme:** 4 Aralık 2026
- **Aşama:** İlk derleme TestFlight'a yüklendi (derleme 41); Apple'ın işlemesi bekleniyor.
- **Sıradaki adım:** TestFlight'ta iç test, `full_box` ürününü oluşturmak, mağaza sayfası, gizlilik ve yaş formları, ekran görüntüleri (adım 9–16). Bunları Claude tarayıcıdan ve API'den yürütür.
- **Sizden beklenen:** Tam Kutu fiyatı; AB "trader" (DSA) beyanı (kimlik ve iletişim bilgisi, hesap düzeyinde).

## 1. Bilgiler (sır olmayanlar)

| Konu | Değer |
|---|---|
| Bundle ID | `com.mahallo.app` (Android ile aynı; dışa aktarma ayarına yazıldı). Apple'da henüz kayıtlı değil |
| Uygulama içi ürün kimliği | `full_box` (tüketilmeyen ürün; kod bunu bekliyor). Apple'da kimlik silinse bile yeniden kullanılamaz. |
| Apple Team ID | `ND5K8R44TW` |
| Hesap türü | ❔ Bireysel mi, kuruluş mu? (Mağazada satıcı adı buna göre görünür) |
| Ücretli Uygulamalar Sözleşmesi, banka ve vergi | Aktif |
| Tam Kutu fiyatı | Play ile aynı mı? ❔ |
| Kategori | Öneri: Eğitim; Çocuklar bölümü, yaş aralığı 5 ve altı |
| Gizlilik politikası adresi | `https://ufukgunes.github.io/Mahallo/privacy.html` (yayında; App Store'u da kapsıyor) |
| Destek adresi (zorunlu) | `https://ufukgunes.github.io/Mahallo/` (yayında) |
| Desteklenen cihazlar | iPhone + iPad, yatay ekran, en düşük iOS 17.0 (StoreKit çerçevesinin koşulu) |
| Derleme yeri | GitHub Actions macOS çalıştırıcısı (repo herkese açık, dakikalar ücretsiz). Actions → "iOS (TestFlight)" → Run workflow |
| GitHub Secrets | `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` — girildi |
| AB "trader" (DSA) beyanı | ❔ App Store Connect uyarı veriyor; AB'de yayın için gerekli. Hesap düzeyinde, diğer uygulamalarınızı da kapsar |

## 2. Adımlar

| # | Adım | Kim | Durum | Not |
|---|---|---|---|---|
| 1 | Apple Developer Program üyeliği | Siz | ✅ | 4 Aralık'ta hazır olduğu bildirildi |
| 2 | Ücretli Uygulamalar Sözleşmesi, banka ve vergi bilgileri | Siz | ✅ | Ücretli Uygulamalar Sözleşmesi, banka hesabı ve vergi formları aktif (4 Aralık'ta denetlendi) |
| 3 | Bundle ID'yi kaydetmek (In-App Purchase yeteneği açık) | Claude | ✅ | API ile kaydedildi (kimlik `6L4Y2LPD7X`); uygulama içi satın alma yeteneği açık |
| 4 | App Store Connect API anahtarı oluşturmak (**Admin** rolü) | Claude | ✅ | "Mahallo CI", Admin, Key ID `MA8F5322L2`. `.p8` dosyası `C:/Users/ugunes/mahallo-keys/` altında (yedekleyin; yeniden indirilemez) |
| 5 | App Store Connect'te uygulama kaydını açmak | Claude | ✅ | "Mahallo: Sakin Oyuncak Kutusu", Türkçe, SKU `mahallo-ios`, Apple ID `6843134836` |
| 6 | Godot iOS dışa aktarma ayarı | Claude | ✅ | `export_presets.cfg` → "iOS". Windows'ta Xcode projesi olarak denendi: şifreleme beyanı, gizlilik bildirimi, yatay ekran, iOS 17, 1024 simge doğru |
| 7 | StoreKit eklentisi ve `store.gd` iOS yolu | Claude | ✅ | OpenIAP godot-iap 4.6.2 (StoreKit 2, MIT), yalnızca yerel kısım; köprü `game/scripts/store_apple.gd`. Test: `test_store_apple.gd` 19/19. Ayrıntı `tools/ios/README.md` |
| 8 | GitHub Actions iş akışı: dışa aktar → Xcode ile derle → imzala → TestFlight'a yükle | Claude | ✅ | Çalışıyor: Xcode 26.3, imzasız arşiv + bulut imzası, derleme numarası = çalıştırma×10+deneme. İlk başarılı yükleme 4 Aralık (derleme 41) |
| 9 | İlk TestFlight derlemesi, sizin cihazınızda deneme | Claude + siz | 🟡 | Derleme 41 işlendi, durumu "Ready to Submit". Tek uyarı ITMS-90725: Nisan 2027'den sonra yüklemeler iOS 27 SDK (Xcode 27) ister; şimdilik engel değil. Sonra TestFlight'ta kendinizi iç test kullanıcısı olarak ekleyip iPhone/iPad'de deneyeceksiniz |
| 10 | `full_box` ürününü oluşturmak, fiyat, inceleme ekran görüntüsü | Siz | ⬜ | Tüketilmeyen ürün; ilk sürümle birlikte incelemeye gider |
| 11 | Sandbox hesabıyla satın alma ve geri yükleme denemesi | Claude + siz | ⬜ | |
| 12 | Uygulama Gizliliği formu: "Veri toplanmıyor" | Siz | ⬜ | Satın almayı Apple yürütür |
| 13 | Yaş derecelendirmesi anketi ve Çocuklar kategorisi (5 ve altı) | Siz | ⬜ | Çocuklar kategorisi: reklam ve üçüncü taraf analiz yok; satın alma yetişkin kapısının arkasında (var) |
| 14 | iPhone ve iPad ekran görüntüleri | Claude | ⬜ | Mevcut görüntüler 1920×1080; Apple'ın istediği boyutlar ayrı, yeniden üretilecek |
| 15 | Mağaza metinleri: alt başlık (30), anahtar kelimeler (100), tanıtım metni (170) | Claude | ⬜ | Açıklama `store/listing_*.md` dosyalarından gelir |
| 16 | İnceleme notu: yetişkin kapısı nasıl geçilir | Claude | ⬜ | İnceleyici satın alma ekranına ulaşabilmeli |
| 17 | İncelemeye göndermek | Siz | ⬜ | |
| 18 | Yayın | Siz | ⬜ | |

## 3. Günlük

En yeni üstte. Her satır: tarih, ne oldu, kim.

- **2026-12-07** — Apple'dan gelen "build issue" e-postası incelendi. Derleme 41 geçerli (VALID, "Ready to Submit"). Tek uyarı 90725: iOS 26.2 SDK ile derlendi; Nisan 2027'den itibaren iOS 27 SDK gerekecek. O tarihten önce iş akışı Xcode 27 ile derlemeli ("En yeni Xcode'u seç" adımı, çalıştırıcıya gelince kendiliğinden seçer). — Claude

- **2026-12-04** — İlk iOS derlemesi TestFlight'a yüklendi (derleme 41). Üç düzeltme gerekti: Release imza kimliği çakışması, cihaz kaydı olmadığı için imzasız arşiv, Godot 4.7.2 şablonu için en yeni Xcode (26.3). — Claude
- **2026-12-04** — Playwright ile: API anahtarı "Mahallo CI" (Admin) oluşturuldu, `.p8` depo dışına indirildi, dört GitHub Secret girildi; bundle ID API ile kaydedildi; App Store Connect'te uygulama kaydı açıldı (Apple ID `6843134836`); ilk iOS derlemesi başlatıldı. — Claude
- **2026-12-04** — iOS kod tarafı kuruldu: dışa aktarma ayarı, StoreKit 2 köprüsü (OpenIAP godot-iap 4.6.2'nin yalnızca yerel kısmı; Android'e dokunmaz), opak 1024 simge, `.github/workflows/ios.yml`. Gizlilik metnine App Store eklendi. Bütün testler geçiyor. — Claude
- **2026-12-04** — Takip dosyası açıldı. Projede iOS dışa aktarma ayarı, StoreKit eklentisi ve `.github/workflows` yok. Repo herkese açık olduğu için macOS çalıştırıcı dakikaları ücretsiz. — Claude
