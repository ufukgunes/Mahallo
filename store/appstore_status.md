# App Store (iOS) — durum takibi

> **Nasıl kullanılır:** Bir adımı bitirdiğinizde ya da bir şey değiştiğinde bana yazın
> ("Team ID şu", "API anahtarını GitHub'a ekledim" gibi). Bu dosyayı ben güncellerim ve
> sıradaki adımdan devam ederim.
>
> **Sırlar buraya yazılmaz:** sertifika, `.p8` API anahtarı, parola bu dosyaya ve git'e
> girmez; yalnızca GitHub Secrets'a konur.

Durum işaretleri: ✅ bitti · 🟡 sürüyor · ⬜ başlanmadı · ⛔ bir şeyi bekliyor · ❔ bilinmiyor, sorulacak

## Şu an

- **Son güncelleme:** 10 Aralık 2026
- **Aşama:** İnceleme bilgi istedi (2.1 / 1.3, Çocuklar kategorisinin otomatik soruları: analiz, reklam, veri paylaşımı, diğer veri). 10 Aralık'ta App Store Connect mesajıyla yanıtlandı; durum "Unresolved Issues", Apple'ın dönüşü bekleniyor. "Resubmit" düğmesi kapalı, yanıt yeterli.
- **Sıradaki adım:** Apple yanıtı kabul edince inceleme sürer. Onaylanırsa yayın "elle": kullanıcı "yayınla" deyince yayına alınır.
- **Sizden beklenen:** Yayın onayı (Apple onayladıktan sonra). DSA beyanı sonraya bırakıldı: tamamlanana kadar uygulama AB ülkelerinde görünmez.

## 1. Bilgiler (sır olmayanlar)

| Konu | Değer |
|---|---|
| Bundle ID | `com.mahallo.app` (Android ile aynı; dışa aktarma ayarına yazıldı). Apple'da kayıtlı |
| Uygulama içi ürün kimliği | `full_box` (tüketilmeyen ürün; kod bunu bekliyor). Apple'da kimlik silinse bile yeniden kullanılamaz. |
| Apple Team ID | `ND5K8R44TW` |
| Hesap türü | Bireysel |
| Ücretli Uygulamalar Sözleşmesi, banka ve vergi | Aktif |
| Tam Kutu fiyatı | 149,99 TL (temel bölge Türkiye; diğer ülkeler Apple'ın eşdeğer fiyatı). Ürün kimliği Apple'da `6843935680` |
| Kategori | Eğitim; Çocuklar, 5 ve altı |
| Gizlilik politikası adresi | `https://ufukgunes.github.io/Mahallo/privacy.html` (yayında; App Store'u da kapsıyor) |
| Destek adresi (zorunlu) | `https://ufukgunes.github.io/Mahallo/` (yayında) |
| Desteklenen cihazlar | iPhone + iPad, yatay ekran, en düşük iOS 17.0 (StoreKit çerçevesinin koşulu) |
| Derleme yeri | GitHub Actions macOS çalıştırıcısı (repo herkese açık, dakikalar ücretsiz). Actions → "iOS (TestFlight)" → Run workflow |
| GitHub Secrets | `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` — girildi |
| AB "trader" (DSA) beyanı | ⬜ Sonraya bırakıldı (kullanıcı kararı, 9 Aralık). "Trader" seçilecek; herkese açık adres, telefon, e-posta ve doğrulama kodları gerekir. Yapılana kadar AB'de görünmez |
| Satış bölgeleri | 174 ülke; Çin anakarası çıkarıldı (ICP lisansı ve güvenlik değerlendirmesi ister) |
| Sürüm | Mağaza sürümü 1.0 = derlemedeki `short_version`. Yeni sürümde ikisi birlikte artırılır |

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
| 9 | İlk TestFlight derlemesi, sizin cihazınızda deneme | Claude + siz | 🟡 | Derleme 61 (1.0) işlendi. "Ekip" iç test grubuna eklendiniz: iPhone/iPad'de TestFlight uygulamasından kurup deneyin |
| 10 | `full_box` ürününü oluşturmak, fiyat, inceleme ekran görüntüsü | Claude | ✅ | API ile: tüketilmeyen, 149,99 TL, Türkçe+İngilizce ad, inceleme notu ve satın alma sayfası görüntüsü. Durum: Ready to Submit |
| 11 | Sandbox hesabıyla satın alma ve geri yükleme denemesi | Claude + siz | ⬜ | |
| 12 | Uygulama Gizliliği formu: "Veri toplanmıyor" | Claude | ✅ | 7 Aralık'ta yayınlandı |
| 13 | Yaş derecelendirmesi anketi ve Çocuklar kategorisi (5 ve altı) | Claude | ✅ | Hepsi "yok", ebeveyn denetimi var; Çocuklar 5 ve altı; kategori Eğitim |
| 14 | iPhone ve iPad ekran görüntüleri | Claude | ✅ | Godot'da Apple boyutlarında üretildi (`tools/store/capture.gd`): iPhone 2868×1320 ve iPad 2752×2064, 7'şer, TR+EN. Dosyalar `store/graphics/iphone_6.9`, `ipad_13` |
| 15 | Mağaza metinleri: alt başlık (30), anahtar kelimeler (100), tanıtım metni (170) | Claude | ✅ | TR+EN; açıklama `store/listing_*.md` dosyalarından |
| 16 | İnceleme notu: yetişkin kapısı nasıl geçilir | Claude | ✅ | Not ve iletişim bilgisi girildi (telefon yalnızca Apple'da) |
| 17 | İncelemeye göndermek | Claude (sizin onayınızla) | 🟡 | 9 Aralık'ta gönderildi; Çocuklar kategorisi soruları geldi, 10 Aralık'ta yanıtlandı |
| 18 | Yayın | Siz | ⬜ | |

## 3. Günlük

En yeni üstte. Her satır: tarih, ne oldu, kim.

- **2026-12-10** — Apple 9 Aralık akşamı sürümü "Rejected" yaptı: 2.1 App Completeness, Çocuklar kategorisi için 1.3 soruları (otomatik mesaj; hata değil). Yanıt gönderildi: analiz yok, reklam yok, veri paylaşımı yok, ağ çağrısı yok; yalnızca cihazdaki kayıt dosyası; tek üçüncü taraf kod StoreKit köprüsü (OpenIAP, MIT). `full_box` "Ready for Review" olarak bekliyor. — Claude

- **2026-12-09** — Kullanıcı onayıyla sürüm 1.0 (derleme 61) ve `full_box` incelemeye gönderildi. TestFlight denemesi beklenmedi (kullanıcı kararı; davet e-postası ulaşmadı). DSA beyanı sonraya bırakıldı. — Claude

- **2026-12-07** — Fiyat 149,99 TL olarak belirlendi (kullanıcı). `full_box` ürünü, TR+EN metinler, Eğitim kategorisi, yaş anketi (Çocuklar 5 ve altı), ücretsiz fiyat, 174 ülke (Çin anakarası hariç), gizlilik "Veri toplanmıyor" (yayında), 28 ekran görüntüsü yüklendi. iPad'de (4:3) dükkân arka planının üstünde ve altında kalan şerit düzeltildi. Sürüm 1.0'a çekildi; derleme 61 sürüme bağlandı, kullanıcı TestFlight iç test grubuna eklendi. DSA formu açıldı: "trader" seçilecek, iletişim bilgisi bekleniyor. — Claude

- **2026-12-07** — Apple'dan gelen "build issue" e-postası incelendi. Derleme 41 geçerli (VALID, "Ready to Submit"). Tek uyarı 90725: iOS 26.2 SDK ile derlendi; Nisan 2027'den itibaren iOS 27 SDK gerekecek. O tarihten önce iş akışı Xcode 27 ile derlemeli ("En yeni Xcode'u seç" adımı, çalıştırıcıya gelince kendiliğinden seçer). — Claude

- **2026-12-04** — İlk iOS derlemesi TestFlight'a yüklendi (derleme 41). Üç düzeltme gerekti: Release imza kimliği çakışması, cihaz kaydı olmadığı için imzasız arşiv, Godot 4.7.2 şablonu için en yeni Xcode (26.3). — Claude
- **2026-12-04** — Playwright ile: API anahtarı "Mahallo CI" (Admin) oluşturuldu, `.p8` depo dışına indirildi, dört GitHub Secret girildi; bundle ID API ile kaydedildi; App Store Connect'te uygulama kaydı açıldı (Apple ID `6843134836`); ilk iOS derlemesi başlatıldı. — Claude
- **2026-12-04** — iOS kod tarafı kuruldu: dışa aktarma ayarı, StoreKit 2 köprüsü (OpenIAP godot-iap 4.6.2'nin yalnızca yerel kısmı; Android'e dokunmaz), opak 1024 simge, `.github/workflows/ios.yml`. Gizlilik metnine App Store eklendi. Bütün testler geçiyor. — Claude
- **2026-12-04** — Takip dosyası açıldı. Projede iOS dışa aktarma ayarı, StoreKit eklentisi ve `.github/workflows` yok. Repo herkese açık olduğu için macOS çalıştırıcı dakikaları ücretsiz. — Claude
