import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gren_mini_katalog/models/catalog.dart';
import 'package:gren_mini_katalog/models/product.dart';
import 'package:gren_mini_katalog/state/cart.dart';
import 'package:gren_mini_katalog/widgets/format.dart';

void main() {
  final json = jsonDecode(File('assets/data/products.json').readAsStringSync()) as Map<String, dynamic>;

  test('products.json okunur ve 15 ürün 4 kategoriye dağılır', () {
    final catalog = Catalog.fromJson(json);
    expect(catalog.products.length, 15);
    expect(catalog.byCategory(ProductCategory.film).length, 4);
    expect(catalog.byCategory(ProductCategory.kimya).length, 3);
    expect(catalog.weeklyPick.name, 'Gren Gece 800');
    for (final p in catalog.products) {
      expect(File(p.image).existsSync(), isTrue, reason: '${p.image} yok');
    }
  });

  test('fromJson → toJson → fromJson aynı ürünü verir', () {
    final p = Product.fromJson((json['data'] as List).first as Map<String, dynamic>);
    final again = Product.fromJson(jsonDecode(jsonEncode(p.toJson())) as Map<String, dynamic>);
    expect(again.toJson(), p.toJson());
  });

  test('sepet: ekle, azalt, kargo eşiği', () {
    final catalog = Catalog.fromJson(json);
    final film = catalog.byId(1)!; // 489,90
    final cart = CartController()..add(film, quantity: 2);
    expect(cart.itemCount, 2);
    expect(cart.shipping, CartController.shippingFee);
    cart.add(film); // 3 × 489,90 = 1.469,70 → eşiğin altında
    expect(cart.shipping, CartController.shippingFee);
    cart.add(film); // 1.959,60 → kargo ücretsiz
    expect(cart.shipping, 0);
    cart.decrement(film);
    expect(cart.itemCount, 3);
    cart.remove(film);
    expect(cart.isEmpty, isTrue);
    expect(cart.total, 0);
  });

  test('para biçimi', () {
    expect(formatPrice(8900), '8.900,00 ₺');
    expect(formatPrice(489.9), '489,90 ₺');
    expect(frameLabel(2), '03A');
  });
}
