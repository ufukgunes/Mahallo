# Google Play — durum takibi

> **Nasıl kullanılır:** Bir adımı bitirdiğinizde ya da bir şey değiştiğinde bana yazın
> ("kimlik doğrulandı", "fiyat 149,99 TL" gibi). Bu dosyayı ben güncellerim ve sıradaki
> adımdan devam ederim. Formlara verilecek yanıtlar `store/play_console.md` dosyasında.
>
> **Sırlar buraya yazılmaz:** parola, keystore, API anahtarı bu dosyaya ve git'e girmez.

Durum işaretleri: ✅ bitti · 🟡 sürüyor · ⬜ başlanmadı · ⛔ bir şeyi bekliyor · ❔ bilinmiyor, sorulacak

## Şu an

- **Son güncelleme:** 4 Aralık 2026
- **Aşama:** Hesap hazır; uygulama henüz Play Console'a yüklenmedi.
- **Sıradaki adım:** Commit'leri GitHub'a göndermek ve GitHub Pages'i açmak (gizlilik adresi şu an 404 veriyor).
- **Sizden beklenen:** §1'deki ❔ satırları.

## 1. Bilgiler (sır olmayanlar)

| Konu | Değer |
|---|---|
| Paket adı | `com.mahallo.app` (ilk yüklemeden sonra değişmez) |
| Uygulama içi ürün kimliği | `full_box` (tek seferlik, değişmez) |
| Hesap türü | ❔ Kişisel mi, kuruluş mu? (Kişiselse 12 kişi × 14 gün kapalı test zorunlu) |
| Kimlik doğrulaması | ❔ Tamamlandı mı? |
| Ödeme profili (satıcı hesabı) | ❔ Ücretli ürün oluşturmak için gerekli |
| Tam Kutu fiyatı | ❔ |
| Kategori | Öneri: Uygulama → Eğitim |
| Gizlilik politikası | `https://ufukgunes.github.io/Mahallo/privacy.html` (henüz yayında değil) |
| Sürüm | `version/code` 1 · `version/name` 0.1.0 |
| Yükleme anahtarı | `$HOME\mahallo-keys\` altında olacak; 4 Aralık'ta orada değildi |

## 2. Adımlar

| # | Adım | Kim | Durum | Not |
|---|---|---|---|---|
| 1 | Play Console geliştirici hesabı | Siz | ✅ | 4 Aralık'ta hazır olduğu bildirildi |
| 2 | Kimlik ve iletişim doğrulaması | Siz | ❔ | |
| 3 | Yerel commit'leri GitHub'a göndermek | Claude | ⬜ | `main` 6 commit önde |
| 4 | GitHub Pages'i `main` / `docs` ile açmak | Claude | ⬜ | Repo herkese açık; Pages kapalı, adres 404 |
| 5 | Billing ağ izinleri kararı | Claude | 🟡 | `game/addons/mahallo_no_network/` iki izni kaldırıyor; henüz commit'lenmedi, dahili testte satın almanın çalıştığı doğrulanmalı |
| 6 | Yükleme anahtarını (keystore) üretmek | Siz | ⬜ | `tools/make_keystore.ps1`; parolayı yalnızca siz bilirsiniz |
| 7 | İmzalı AAB derlemek | Claude | ⬜ | `tools/build_release.ps1` → `build/mahallo-release.aab`; izin listesine bakılacak |
| 8 | Play Console'da uygulamayı oluşturmak | Siz | ⬜ | Ad Mahallo, varsayılan dil Türkçe, ücretsiz, Uygulama |
| 9 | AAB'yi dahili test kanalına yüklemek, Play App Signing'i kabul etmek | Siz | ⬜ | |
| 10 | Ödeme profilini bağlamak | Siz | ❔ | Ürün oluşturmadan önce gerekli |
| 11 | `full_box` ürününü oluşturmak, fiyat girmek | Siz | ⬜ | Tek seferlik ürün; Billing izni olan bir derleme yüklenmiş olmalı |
| 12 | Kendinizi lisans test kullanıcısı olarak eklemek | Siz | ⬜ | Ayarlar → Lisans testi |
| 13 | Gerçek satın almayı dahili testte denemek | Claude + siz | ⬜ | Satın al, geri yükle, kaldır-yükle; ağ izinleri kaldırılmışken |
| 14 | Mağaza sayfası (TR + EN metin, simge, öne çıkan görsel, ekran görüntüleri) | Siz (metinler hazır) | ⬜ | `store/listing_tr.md`, `store/listing_en.md`, `store/graphics/` |
| 15 | Uygulama içeriği beyanları (reklam, erişim, hedef kitle, derecelendirme, veri güvenliği) | Siz | ⬜ | Yanıtlar `store/play_console.md` dosyasında |
| 16 | Kapalı test: 12 test kullanıcısı, 14 gün kesintisiz | Siz | ⬜ | Yalnızca kişisel hesapta; kullanıcıları erkenden bulun |
| 17 | Yayın erişimi başvurusu | Siz | ⬜ | Kapalı test bitince açılır |
| 18 | Üretim sürümü, incelemeye gönderme | Siz | ⬜ | |

## 3. Günlük

En yeni üstte. Her satır: tarih, ne oldu, kim.

- **2026-12-04** — Takip dosyası açıldı. Durum denetlendi: repo herkese açık, Pages kapalı (404), `main` 6 commit önde, keystore varsayılan yerde yok, `build/` altında eski bir AAB var (hangi anahtarla imzalandığı belli değil, yeniden derlenecek). — Claude
