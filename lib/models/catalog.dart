import 'product.dart';

/// products.json dosyasının kökü: { status, meta, data: [...] }
class Catalog {
  const Catalog({required this.status, required this.weeklyPickId, required this.products});

  final String status;
  final int weeklyPickId;
  final List<Product> products;

  factory Catalog.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'] as Map<String, dynamic>? ?? {};
    return Catalog(
      status: json['status'] as String? ?? 'success',
      weeklyPickId: meta['weeklyPickId'] as int? ?? 1,
      products: (json['data'] as List<dynamic>)
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'meta': {'weeklyPickId': weeklyPickId, 'count': products.length},
        'data': products.map((p) => p.toJson()).toList(),
      };

  Product get weeklyPick =>
      products.firstWhere((p) => p.id == weeklyPickId, orElse: () => products.first);

  List<Product> get featured => products.where((p) => p.featured).toList();

  List<Product> byCategory(ProductCategory category) =>
      products.where((p) => p.category == category).toList();

  Product? byId(int id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }
}
