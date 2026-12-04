# Elle Son Dokunuş Listesi

Mahallo'nun görselleri yapay zekâ ile üretildi ve henüz hiçbiri elle düzeltilmedi.
Bu liste, her görselde yapılması gereken düzeltmeleri toplar. Stil kuralları için
`art/STYLE.md` dosyasına bakın.

## Nasıl çalışılır

1. Kaynak dosyayı `art/approved/<ad>.png` altından açın (macenta arka planlı özgün hâl).
2. Düzeltmeyi yapın ve aynı adla kaydedin. Nesnelerde arka plan düz macenta (#FF00FF)
   kalmalı; arka plan sahnelerinde kenardan kenara dolu olmalı.
3. Bitince haber verin; arka plan silme ve oyuna aktarma betiklerle yapılır
   (bkz. kökteki `README.md`).

Görsel boyutunu ve nesnenin kadrajdaki yerini değiştirmeyin; oyundaki yerleşim buna göre ayarlı.

## Hepsi için geçerli

- Renkleri paletteki sekiz renge ve tonlarına çekin; palet dışı tonlar özellikle
  gölgelendirmelerde ve geçişlerde var.
- Kontur kalınlığını eşitleyin (koyu kahve #3D2E2A, yaklaşık 3 px). Görseller arasında
  kalınlık değişiyor.
- Parlama, degrade ve hacim veren gölgeleri kaldırın; stil düz renk alanı istiyor.
- Her görsele en az birkaç özgün ayrıntı ekleyin (telif açısından önemli).

## Karakterler

| Görsel | Düzeltme |
|---|---|
| `baker` | Burundaki kırmızı leke temizlendi (`clean_noses.py`). |
| `customer_1` (nine) | Burundaki kırmızı leke temizlendi (`clean_noses.py`). Başörtüsünün üstündeki beyaz yuvarlak belirsiz; saç topuzu mu kep mi, netleştirin. |
| `customer_2` (kız) | Burundaki kırmızı leke temizlendi (`clean_noses.py`). |
| `customer_3` (adam) | Burundaki kırmızı leke temizlendi (`clean_noses.py`). |
| Hepsi | Kafa-gövde oranı kılavuzdakinden (1:1.2) büyük; karakterler arasında eşitleyin. Animasyon için kol ve kafa ileride ayrı parça olarak gerekecek. |
| Hepsi (göz kırpma) | Oyunda göz kırpma, gözün üstü ten rengiyle kapatılıp kapalı göz çizgisi çizilerek yapılıyor; gözlerin yerini `tools/art/eyes.py` görselden buluyor. Gözler yüzde tek başına duran, aynı boyda iki koyu yuvarlak nokta olarak kalmalı (başka bir çizgiye değen göz bulunamaz) ve çevresi düz ten rengi olmalı. Bir karakter görselini düzeltince betiği yeniden çalıştırın; gözü bulamadığı karakteri adıyla yazar (o karakter oyunda göz kırpmaz), `--preview` ile kapalı göz önizlemesi alınır. |

## Fırın

| Görsel | Düzeltme |
|---|---|
| `simit` | Kenar boşluğu dar; sorun değil ama susamlar çok düzenli, biraz dağıtılabilir. |
| `pide` | Sorun yok; peynirdeki sarı çizgiler sadeleştirilebilir. |
| `dough` | Hafif hacim gölgesi var; düzleştirin. |
| `oven` | Ağızdaki turuncu ışıltı degrade; düz iki tona indirin. Oyunda parlama ayrıca bindiriliyor. |
| `bakery_bg` | Sol kenardaki ekmekler kadraj dışına taşıp kesiliyor. Tezgâhın altında üç yatay çizgi var; sadeleştirilebilir. |

## Pazar

| Görsel | Düzeltme |
|---|---|
| `tomato` | Belirgin parlama ve hacim gölgesi; diğer meyvelerden daha "parlak" duruyor. Altında koyu macenta gölge var, silin. |
| `orange` | Model turuncu üretemedi (palette yok). Oyundaki sürümün rengi kodla kaydırıldı; kaynakta rengi elle turuncuya çevirin ve alttaki gölgeyi silin. Palete bir turuncu eklemek de düşünülebilir. |
| `apple`, `pepper`, `eggplant` | Sorun yok; biberde hafif doku lekesi var. |
| `banana` | Hafif parlama şeridi; düzleştirin. Altında gölge var, silin. |
| `basket` | Örgü aralarında renkli (yeşil, sarı, mavi) kareler var; bilinçli değilse kahve tonuna çevirin. |
| `crate` | Arka kenarı görünüyor (hafif perspektif); düz önden görünüme çevirin. |
| `scale_beam` | Kol kalın çizilmiş; oyunda dikeyde sıkıştırılarak inceltiliyor ve ortadaki topuz basık görünüyor. İnce bir kol olarak yeniden çizin. |
| `scale_base`, `scale_pan` | Sorun yok. |
| `market_bg` | Çevresinde krem çerçeve var (oyunda kırpılıyor). Tezgâhın üst yüzeyi perspektifli; düz önden görünüme çevirin. Tezgâh altındaki gölge silinebilir. |

## Çiçekçi

| Görsel | Düzeltme |
|---|---|
| `florist` | Diğer karakterlerdeki gibi burun kırmızı üçgen; kılavuz "nokta ya da hiç" diyor. Kafa-gövde oranını diğerleriyle eşitleyin. |
| `flower_red`, `flower_yellow`, `flower_plum` | Üç çiçeğin sap uzunluğu ve yaprak yeri aynı olmalı; saksıda ve vazoda yan yana duruyorlar. |
| `sprout` | Model çevresine beyaz çerçeve çizdi; oyundaki sürüm ortası kırpılarak alındı. Kaynakta çerçeveyi silip macenta zemine oturtun. |
| `bud_red`, `bud_yellow`, `bud_plum` | Sorun yok; üçü de aynı şekilde, yalnızca tomurcuk rengi farklı. Tomurcuktaki hafif ton geçişi düzleştirilebilir. `bud` (soluk yeşil) artık yalnızca yedek. |
| `pot`, `watering_can`, `vase` | Saksıda hafif hacim gölgesi var; düzleştirin. Diğerlerinde sorun yok. |
| `florist_bg` | Tezgâhın altında gri bir gölge şeridi ve krem zemin bandı var; gölgeyi silin. Sağ yarı etkileşim için boş kalmalı. |

## Müzik Dükkânı

| Görsel | Düzeltme |
|---|---|
| `musician` | Diğer karakterlerdeki gibi burun kırmızı üçgen. Çocuk gibi duruyor; yetişkin olması isteniyorsa yeniden çizin. Kafa-gövde oranını diğerleriyle eşitleyin. |
| `bar` | Altında gölge var (oyundaki sürümde kodla kırpıldı); kaynakta silin. Çubuk hafif eğik, dikleştirin. Oyunda renklendirilip farklı boylara uzatıldığı için düz krem kalmalı. |
| `drum` | Üst yüzey elips (hafif perspektif); düz önden görünüme çevrilebilir. |
| `bell` | Gövde fazla yuvarlak, çandan çok zil gibi; alt kenarı biraz açılabilir. |
| `music_bg` | Sol kenardaki çalgılar kadraj dışına taşıp kesiliyor. Tezgâhın altındaki koyu gölge şeridini silin. |

## Terzi

| Görsel | Düzeltme |
|---|---|
| `tailor` | Diğer karakterlerdeki gibi burun kırmızı üçgen. Çocuk gibi duruyor; kafa-gövde oranını diğerleriyle eşitleyin. |
| `customer_plain`, `customer_top_yellow`, `customer_top_blue`, `customer_top_plum` | Dördü birebir aynı kadrajda olmalı (oyunda üst üste değiştiriliyor); birini düzeltirseniz hepsini aynı şekilde düzeltin. Burun kırmızı üçgen. |
| `hat_red` | Sorun yok; örgü dokusu sadeleştirilebilir. |
| `hat_yellow` | Tepesi ve kenarı hacim gölgeli, hafif perspektifli; düzleştirin. Altında mor gölge kalıntısı olabilir. |
| `hat_plum` | Sorun yok. |
| `scarf`, `top` | Düz krem kalmalı; oyunda renklendiriliyor. Konturları renklendirmede koyulaşıyor, sorun değil. |
| `tailor_bg` | Rafların ve zeminin üstünde gölge lekeleri var, silin. Raf uçları perspektifli kesilmiş; düz dikdörtgene çevirin. Rafların yeri değişirse `tailor.gd` içindeki raf konumları güncellenmeli. |

## Akvaryum

| Görsel | Düzeltme |
|---|---|
| `keeper` | Diğer karakterlerdeki gibi burun kırmızı üçgen; gözlükle çakışıyor. Kafa-gövde oranını diğerleriyle eşitleyin. |
| `fish_red`, `fish_yellow`, `fish_plum` | Üçü de sağa bakmalı (oyunda sola yüzerken çevriliyor). Kırmızı balıkta hafif doku lekesi, mor balıkta ton geçişi var; düzleştirin. Kaynakta sarı ve mor balığın altındaki gölgeyi silin. |
| `food` | Kapağın üstü elips (hafif perspektif); düz önden görünüme çevrilebilir. |
| `seaweed` | Sorun yok. Oyunda üç yerde aynı görsel kullanılıyor; ikinci bir bitki çeşidi eklenebilir. |
| `aquarium_bg` | Sol kenardaki kavanozlar kadraj dışına taşıp kesiliyor. Tezgâh alçak çizilmiş (diğer dükkânlardan farklı); değişirse `aquarium.gd` içindeki tezgâh yüksekliği güncellenmeli. |
| `tank` | Camın içinde solda ve sağda yarım kalmış, farklı boyda iki iç çizgi var; ya tamamlayın ya silin. Su yüzeyinin üstündeki krem boşluk geniş, daraltılabilir. Su yüzeyi ya da kum çizgisi yer değiştirirse `aquarium.gd` içindeki `SURFACE` ve `SAND_H` güncellenmeli. İçi boş kalmalı; balıklar ve yosunlar oyunda üstüne çiziliyor. |

## Sokak

| Görsel | Düzeltme |
|---|---|
| `shop_bakery` | Açık kapı kanadı perspektifli çizilmiş. Tabeladaki simit soluk, daha okunur yapın. |
| `shop_market` | Kapının içi mavi; iç mekân gibi durmuyor. Kapı kanadı perspektifli. |
| `shop_music` | Çatının solunda perspektifli bir çıkıntı var ve kapı kapalı çizilmiş; diğer dükkânlar gibi düz cephe ve açık kapı olmalı. Tabeladaki çan iyi. |
| `shop_aquarium` | Altında mor gölge kalıntısı olabilir, silin. Çatı çift çizgili; sadeleştirilebilir. |
| `shop_tailor` | Altında mor gölge kalıntısı var, silin. Çatı çift çizgili ve hafif derinlikli; sadeleştirilebilir. |
| `shop_florist` | Sorun yok; tabeladaki çiçek küçük, biraz büyütülebilir. |
| `house_1`, `house_3`, `house_4` | Sorun yok. |
| `house_2` | Altında gölge var, silin. |
| `street_bg` | Çevresinde çerçeve ve kaldırımda bir gölge lekesi var (oyunda kodla kapatılıyor); kaynakta temizleyin. Sokak kaydırılırken görsel yan yana aynalı döşeniyor; sol ve sağ kenarın birbirine uyması iyi olur. |
| Tüm evler | Gece pencere ışıkları `tools/art/window_lights.py` ile ev görselinden renge göre çıkarılıyor. Bir evin penceresi ya da kadrajı değişirse betikteki kutuları güncelleyip yeniden çalıştırın. Pazar ve çiçekçide kapı boşluğu koyu çizildiği için ışık düz bir dikdörtgen gibi duruyor; kapı içi açık renge çevrilirse daha doğal olur. |

## Simge

| Görsel | Düzeltme |
|---|---|
| `icon_house` | Sorun yok. Mağaza için 1024 px sürümü bu kaynaktan üretilecek. |
| `icon_simit` | Kullanılmıyor (yedek konsept). |
