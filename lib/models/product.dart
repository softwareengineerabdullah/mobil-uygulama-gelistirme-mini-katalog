/// Katalogdaki tek bir ürün.
/// JSON şeması hocanın referans verisine (wantapi) yakındır; `category`,
/// `featured` ve sayısal `price` alanlarıyla genişletilmiştir.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.price,
    required this.currency,
    required this.image,
    required this.category,
    required this.featured,
    required this.specs,
  });

  final int id;
  final String name;
  final String tagline;
  final String description;
  final double price;
  final String currency;
  final String image; // assets/images/... yolu
  final ProductCategory category;
  final bool featured;
  final Map<String, String> specs; // ör. {"ISO": "400", "Format": "35 mm"}

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      tagline: json['tagline'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'TRY',
      image: json['image'] as String,
      category: ProductCategory.fromId(json['category'] as String),
      featured: json['featured'] as bool? ?? false,
      specs: (json['specs'] as Map<String, dynamic>? ?? {})
          .map((key, value) => MapEntry(key, value.toString())),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'tagline': tagline,
        'description': description,
        'price': price,
        'currency': currency,
        'image': image,
        'category': category.id,
        'featured': featured,
        'specs': specs,
      };

  // Hero animasyonu için ekran başına benzersiz etiket
  String heroTag(String screen) => 'product-$id-$screen';

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Ürün kategorileri. JSON'daki `category` alanı [id] ile eşleşir.
enum ProductCategory {
  film('film', 'Film', 'Siyah-beyaz ve renkli rulolar'),
  lens('lens', 'Lens', 'Normal, geniş ve tele'),
  kamera('kamera', 'Kamera', 'Mekanik, TLR, kompakt'),
  kimya('kimya', 'Kimya', 'Banyo ve sabitleme');

  const ProductCategory(this.id, this.label, this.description);

  final String id;
  final String label;
  final String description;

  static ProductCategory fromId(String id) =>
      values.firstWhere((c) => c.id == id, orElse: () => film);
}
