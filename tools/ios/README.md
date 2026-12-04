# iOS derleme dosyaları

iOS paketi GitHub Actions'ta (`.github/workflows/ios.yml`) macOS çalıştırıcısında derlenir;
Mac gerekmez.

## `godot-iap/` — StoreKit 2 köprüsünün yerel kısmı

- Kaynak: OpenIAP, `godot-iap` 4.6.2 (2 Aralık 2026), MIT lisansı.
  <https://github.com/hyodotdev/openiap/releases/tag/godot-iap-4.6.2>
- İndirilen dosya: `godot-iap-4.6.2.zip`, SHA-256
  `bf977e6e6e1e4c0c668859f9078739da561638b88f9be1c33b0e149173a082df`
- Yalnızca `bin/` (GDExtension tanımı, `GodotIap.framework`, `SwiftGodotRuntime.framework`)
  ve lisans dosyaları alındı. Paketin GDScript sarmalayıcısı ve Android kütüphanesi bilerek
  alınmadı: Android'de resmi Google Play Billing eklentisi var; iOS'ta yerel sınıfı
  `game/scripts/store_apple.gd` doğrudan çağırıyor.
- Bu klasör `game/` içinde durmaz: Godot masaüstünde ve Android'de iOS'a özel GDExtension
  için her açılışta hata yazar. Derleme hattı onu dışa aktarmadan hemen önce
  `game/addons/godot-iap/` altına kopyalar (o yol `.gitignore`'da).
- En düşük iOS sürümü 17.0 (çerçevelerin kendi koşulu).

## `fix_ios_embed.sh`

Aynı paketten, değiştirilmeden alındı. Godot'nun dışa aktardığı Xcode projesinde iki
çerçevenin "Embed Frameworks" adımına doğru girmesini ve `Info.plist` dosyalarının
kopyalanmasını sağlar. Derleme hattı çalıştırır.

## Güncelleme

Yeni sürümde: zip'i indirip `bin/` ile lisans dosyalarını buraya koyun, `store_apple.gd`
içindeki beş yerel çağrının (initConnection, fetchProducts, getAvailablePurchases,
requestPurchaseWithPayload, finishTransaction) adlarını ve yanıt alanlarını paketin
`godot_iap.gd` dosyasıyla karşılaştırın, `tools/tests/test_store_apple.gd` çalıştırın.
