import 'product.dart';

/// Ürün listesi ekranına gönderilen argümanlar (route arguments).
class ProductListArgs {
  const ProductListArgs({this.category, this.query = ''});

  final ProductCategory? category; // null → tümü
  final String query; // ana sayfadaki aramadan gelir
}

/// Detay ekranına gönderilen argümanlar.
class ProductDetailArgs {
  const ProductDetailArgs({required this.product, required this.heroTag, this.frameLabel});

  final Product product;
  final String heroTag; // hangi karttan gelindiyse onun Hero etiketi
  final String? frameLabel; // kontakt baskıdaki kare numarası (ör. 03A)
}
