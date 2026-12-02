# Gren · Analog Film Kataloğu

**Mini Katalog Uygulaması** · Software Persona Mesleki Gelişim Programı · Mobil Uygulama Geliştirme Eğitimi · Abdullah Tolak

Gren, analog fotoğraf için hayali bir laboratuvar mağazasının ürün kataloğu. Film ruloları, objektifler, film makineleri ve banyo kimyasalları listelenir, aranır, filtrelenir, incelenir ve sepete eklenir. Tasarım bir **karanlık odadan** esinlenir: antrasit zemin, kâğıt beyazı yazı ve yalnızca aktif durumlarda yanan **safelight kırmızısı**. Ürün listesi bir fotoğrafçının **kontakt baskısı** gibi dizilir. Her ürün kenarında delikleri ve kare numarası (01A, 02A…) olan bir negatif karesidir.

| Ana sayfa | Ürün listesi | Ürün detayı | Sepet |
|---|---|---|---|
| ![Ana sayfa](screenshots/01-ana-sayfa.png) | ![Ürün listesi](screenshots/02-urun-listesi.png) | ![Ürün detayı](screenshots/03-urun-detayi.png) | ![Sepet](screenshots/04-sepet.png) |

## Ekranlar

| Ekran | İçerik |
|---|---|
| **Ana sayfa** ("Laboratuvar vitrini") | Safelight göstergesi, adet rozetli sepet ikonu, arama kutusu, "Haftanın filmi" kartı, 4 kategori kartı (dokununca o kategoriyle listeye gider), yatay "Karanlık oda seçkisi" |
| **Ürün listesi** ("Kontakt baskı") | `GridView.builder` ile negatif karesi kartlar, anlık arama, kategori çipleri, sıralama (fiyat, ad), sepetteki adet işareti, sonuç yoksa boş durum |
| **Ürün detayı** ("Agrandisör") | Karttan `Hero` ile büyüyen görsel, iki parmakla yakınlaştırma (`InteractiveViewer`), "Pozlama kartı" adlı teknik özellik tablosu, açıklama, aynı kategoriden ürünler, adet seçici ve "Sepete ekle" |
| **Sepet** | Adet artırma ve azaltma, kaydırarak silme ve **Geri al**, ara toplam, kargo (1.500 ₺ üzeri ücretsiz), toplam, sipariş onayı (simülasyon), boş sepet ekranı |

## Yönergedeki konular nerede?

| Konu | Uygulamadaki karşılığı |
|---|---|
| Sadece `material.dart` | `pubspec.yaml` içinde Flutter SDK dışında bağımlılık yok |
| Navigator push/pop, route kavramı | `lib/routes.dart`: named routes (`/`, `/urunler`, `/urun`, `/sepet`) + `onGenerateRoute` → `MaterialPageRoute` |
| Sayfalar arası veri taşıma | `lib/models/route_args.dart`: `ProductListArgs` (kategori, arama metni), `ProductDetailArgs` (ürün, Hero etiketi, kare no) |
| Model sınıfı, `fromJson` / `toJson` | `lib/models/product.dart`, `lib/models/catalog.dart` |
| JSON'dan veri okuma | `assets/data/products.json` → `lib/data/product_repository.dart` (`DefaultAssetBundle` + kısa gecikmeyle API simülasyonu) |
| `ListView.builder` / `GridView` | Liste ekranında `GridView.builder`; ana sayfada `SliverGrid` ve yatay `ListView.separated`; sepette `ListView.separated` |
| `Image.asset` | `lib/widgets/product_image.dart` (görsel bulunamazsa yer tutucu gösterir) |
| Arama ve filtreleme | Türkçe harf duyarlı arama (ad, slogan, özellikler), kategori çipleri, sıralama |
| Sepet ile state güncelleme | `lib/state/cart.dart`: `ChangeNotifier` + `InheritedNotifier`; rozet, liste kartı ve detay aynı anda güncellenir |
| Tema | `lib/theme/app_theme.dart`: Material 3 koyu tema, karanlık oda paleti, IBM Plex Mono (teknik yazılar) |

**Veri şeması** hocanın verdiği referans API'ye (wantapi) yakın tutuldu, `category`, `featured` ve sayısal `price` alanlarıyla genişletildi:

```json
{
  "status": "success",
  "meta": { "brand": "Gren", "weeklyPickId": 3, "count": 15, "currency": "TRY" },
  "data": [
    {
      "id": 1, "name": "Gren Pan 400", "tagline": "Her ışıkta güvenilir siyah-beyaz.",
      "description": "…", "price": 489.9, "currency": "TRY",
      "image": "assets/images/film-pan-400.jpg", "category": "film", "featured": true,
      "specs": { "ISO": "400", "Format": "35 mm", "Poz": "36", "Gren": "Orta" }
    }
  ]
}
```

## Kurulum ve çalıştırma

**Flutter sürümü:** 3.41.6 (stable) · Dart 3.11.4

```bash
git clone https://github.com/softwareengineerabdullah/mobil-uygulama-gelistirme-mini-katalog.git
cd mobil-uygulama-gelistirme-mini-katalog
flutter pub get
flutter run          # açık bir iOS simülatörü / Android emülatörü ya da bağlı cihaz
```

| Komut | Ne yapar? |
|---|---|
| `flutter run` | Uygulamayı çalıştırır |
| `flutter test` | Model, JSON okuma, sepet hesabı ve para biçimi testleri (4 test) |
| `flutter analyze` | Kod denetimi (sorun yok) |
| `flutter run --dart-define=DEMO=detail` | Ekran görüntüsü modu: doğrudan `list`, `detail` ya da `cart` ekranıyla açılır |

## Proje yapısı

```
lib/
├── main.dart                 # uygulama, katalog yükleme, sepet ve tema
├── routes.dart               # named routes + onGenerateRoute
├── demo.dart                 # yalnızca ekran görüntüsü modu (DEMO boşsa çalışmaz)
├── models/                   # Product, Catalog, ProductCategory, route argümanları
├── data/product_repository.dart
├── state/                    # CartController (sepet), CatalogScope
├── theme/app_theme.dart
├── screens/                  # home, product_list, product_detail, cart
└── widgets/                  # FilmFrameCard (negatif karesi), CartButton, SafelightIndicator…
assets/
├── data/products.json        # 15 ürün: 4 film, 4 lens, 4 kamera, 3 kimya
├── images/                   # ürün görselleri
└── fonts/                    # IBM Plex Mono (SIL Open Font License)
```

## Notlar

- **Marka ve görseller:** Gren kurgusal bir markadır, gerçek marka adı kullanılmadı. Ürün görselleri bu proje için yapay zekâ (Google Gemini) ile, aynı stüdyo ışığında ve etiketsiz olarak üretildi. Fiyatlar örnek amaçlıdır.
- **Film karesi kartı** `CustomPaint` olmadan çizildi: delikler `Row` içinde küçük `Container`'lardan oluşuyor. Kaç delik sığacağını `LayoutBuilder` hesaplıyor. Kartın yüksekliği de sistemin yazı büyüklüğüne göre ayarlanıyor, bu yüzden metin büyütülse de taşma olmuyor.
- **Erişilebilirlik:** butonlarda ekran okuyucu etiketleri var. Safelight animasyonu "hareketi azalt" ayarında durur.

Bu uygulama, aynı geliştiricinin [TaskFlow API](https://github.com/softwareengineerabdullah/backend-gelistirme-taskflow) ve [NovaStore İş Listesi](https://github.com/softwareengineerabdullah/web-gelistirme-javascript-novastore-is-listesi) projeleriyle birlikte portfolyo serisinin parçasıdır.
