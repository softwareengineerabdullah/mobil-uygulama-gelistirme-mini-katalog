import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/catalog.dart';

/// Ürün verisini assets/data/products.json dosyasından okur.
/// Gerçek bir API çağrısını taklit etmek için kısa bir gecikme eklenir (JSON simülasyonu).
class ProductRepository {
  const ProductRepository({this.delay = const Duration(milliseconds: 450)});

  static const path = 'assets/data/products.json';
  final Duration delay;

  Future<Catalog> load(BuildContext context) async {
    final bundle = DefaultAssetBundle.of(context);
    final raw = await bundle.loadString(path);
    await Future<void>.delayed(delay);
    return Catalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
