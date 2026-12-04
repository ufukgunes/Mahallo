# Google Play'e çıkış rehberi

Bu dosya, Mahallo'yu Google Play'de yayımlamak için Play Console'da yapılacakları ve
formlara verilecek yanıtları toplar. Yanıtlar uygulamanın bugünkü hâline göre yazıldı
(4 Aralık 2026). Google'ın soruları ve koşulları değişir; her bölümü Play Console'daki
güncel formla karşılaştırın.

## Önce bilmeniz gerekenler

- **Kapalı test zorunluluğu:** kişisel geliştirici hesaplarında uygulama, yayına
  alınmadan önce en az 12 test kullanıcısıyla kesintisiz 14 gün kapalı testte kalmak
  zorunda. Bu, ilk yayını en az iki üç hafta geciktirir; test kullanıcılarını erkenden
  bulmak gerekir. Kuruluş hesaplarında bu koşul yok.
  ([Google'ın sayfası](https://support.google.com/googleplay/android-developer/answer/14151465))
- **Paket adı kalıcıdır:** `com.mahallo.app` ilk yüklemeden sonra değiştirilemez.
- **Ürün kimliği kalıcıdır:** uygulama içi ürünün kimliği oluşturulduktan sonra
  değiştirilemez ve yeniden kullanılamaz. Kodda beklenen kimlik `full_box`.
- **Gizlilik politikası adresi zorunlu:** çocuklara yönelik uygulamalarda herkese açık
  bir adres gerekir. `store/privacy.html` bunun için hazır; bir yerde yayımlanması
  gerekiyor (aşağıda).

## Sizin karar vereceğiniz ya da dolduracağınız şeyler

| Konu | Not |
|---|---|
| Geliştirici adı | Mağazada görünür. `store/privacy.html` içindeki yer tutucuya da yazılacak. |
| İletişim e-postası | Mağaza sayfasında ve gizlilik politikasında herkese açık görünür; ayrı bir adres açmak iyi olur. |
| Gizlilik politikasının adresi | `store/privacy.html` dosyasını yayımlayın (örneğin GitHub Pages) ve adresini Play Console'a yazın. Yürürlük tarihini de doldurun. |
| Tam Kutu fiyatı | Fiyat koda yazılmaz, mağazadan gelir. |
| Hesap türü | Kişisel (12 kişi, 14 gün test koşulu var) ya da kuruluş (D-U-N-S numarası ister). Para kazanan hesaplarda Google bazı kimlik ve adres bilgilerini mağazada gösterebiliyor; hesap açarken hangi bilgilerin herkese açık olacağına bakın. |
| Uygulama mı, oyun mu | Önerim: **Uygulama, kategori Eğitim.** Mahallo kazanma ve puan içermeyen bir oyuncak kutusu; benzer sakin çocuk uygulamaları da orada. Diğer seçenek: Oyun, kategori Eğitici. |

## Mağaza sayfası

| Alan | Kaynak |
|---|---|
| Uygulama adı, kısa ve tam açıklama | `store/listing_tr.md` (Türkçe), `store/listing_en.md` (İngilizce) |
| Simge (512×512) | `store/graphics/icon_512.png` |
| Öne çıkan görsel (1024×500) | `store/graphics/feature_1024x500.png` |
| Telefon ekran görüntüleri (en çok 8) | `store/graphics/phone/01…08` (1920×1080) |
| Tablet ekran görüntüleri | Henüz yok; zorunlu değil. Tablette çekilmeleri gerekir. |

Görsellerde yazı yok, bu yüzden iki dilde de aynı görseller kullanılabilir. Görselleri
yeniden üretmek için: `python tools/store/graphics.py <ham ekran görüntüleri klasörü>`.

Ölçü koşulları: [önizleme öğeleri](https://support.google.com/googleplay/android-developer/answer/9866151),
[simge](https://developer.android.com/distribute/google-play/resources/icon-design-specifications).

## Uygulama içeriği beyanları

| Form | Yanıt |
|---|---|
| Gizlilik politikası | Yayımladığınız adres. |
| Reklamlar | Hayır, uygulama reklam içermiyor. |
| Uygulama erişimi | Bütün işlevler özel erişim olmadan kullanılabiliyor (hesap ya da giriş yok). |
| Hedef kitle ve içerik | Yaş grubu: **5 yaş ve altı.** Uygulama çocuklara yönelik; Aileler Politikası'na uyum beyanı gerekir. |
| İçerik derecelendirmesi anketi | Şiddet, korku, cinsellik, kaba dil, madde kullanımı, kumar: yok. Kullanıcılar arası iletişim, içerik paylaşımı, konum paylaşımı: yok. Dijital satın alma: var (tek seferlik). Beklenen sonuç: en düşük yaş derecesi. |
| Veri güvenliği | Uygulama kullanıcı verisi toplamıyor ve paylaşmıyor. İlerleme ve ayarlar yalnızca cihazda duruyor, cihazdan çıkmıyor. |
| Reklam kimliği | Kullanılmıyor. |
| Devlet, finans, sağlık, haber uygulaması | Hiçbiri değil. |

Aileler Politikası'nın tamamı: [Google'ın sayfası](https://support.google.com/googleplay/android-developer/answer/9893335).
Uygulama içi satın alma, reklam ve ticari içerik koşullarına uymak geliştiricinin
sorumluluğunda; Mahallo'da satın alma ekranı yetişkin kapısının arkasında.

## Teknik durum

| Koşul | Durum |
|---|---|
| Hedef API düzeyi | 36 (Android 16). Yeni uygulamalar için istenen düzey bu. ([koşul](https://support.google.com/googleplay/android-developer/answer/11926878)) |
| İzinler | Uygulama hiçbir izin istemiyor (4 Aralık 2026 tarihli hata ayıklama APK'sında doğrulandı; yüklenecek AAB'de de bakılmalı). |
| Üçüncü taraf SDK | Yok. |
| Sürüm | `version/code` 1, `version/name` 0.1.0. Her yüklemeden önce artırılır (bkz. kökteki `README.md`). |
| Paket biçimi | AAB: `build/mahallo-release.aab`. Yükleme anahtarını siz oluşturacaksınız (bkz. `README.md`). |

## Sıra

1. Geliştirici hesabını açın (tek seferlik 25 $) ve kimlik doğrulamasını tamamlayın.
2. Uygulamayı oluşturun: ad Mahallo, varsayılan dil Türkçe, ücretsiz.
3. Yükleme anahtarını oluşturun, imzalı AAB'yi üretin ve **dahili test** kanalına yükleyin.
4. Uygulama içi ürünü oluşturun: kimlik `full_box`, tek seferlik (tüketilmeyen) ürün,
   fiyatı belirleyin. Kendi hesabınızı lisans test kullanıcısı olarak ekleyin.
5. Bu noktada haber verin: gerçek satın alma kodunu bağlayıp test kanalında denerim.
6. Mağaza sayfasını ve yukarıdaki beyanları doldurun.
7. Kapalı testi başlatın: 12 test kullanıcısı, 14 gün.
8. Yayın erişimi için başvurun ve uygulamayı yayına alın.

## Satın alma bağlandıktan sonra yeniden bakılacaklar

Google Play Billing eklentisi uygulamaya eklenince şunlar değişebilir; yayından önce
yeniden doğrulanmalı:

- **İzinler:** eklenti kendi izinlerini getirir (en az faturalandırma izni). Yeni AAB'nin
  izin listesine bakılacak; internet izni gelirse gizlilik politikasındaki "uygulama
  internete bağlanmaz" cümlesi gözden geçirilecek.
- **Veri güvenliği formu:** satın almayı Google yürüttüğü için yanıtın değişmemesi
  beklenir, yine de formdaki güncel açıklamalarla karşılaştırılacak.
- **İlk açılış ekranı:** ebeveyne fiyat modelini anlatan ekran, mağaza bağlanınca
  eklenecek.
