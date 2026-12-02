import 'package:flutter/material.dart';

import '../models/catalog.dart';

/// Yüklenen kataloğu tüm ekranlara sağlar (bir kez yüklenir).
class CatalogScope extends InheritedWidget {
  const CatalogScope({super.key, required this.catalog, required super.child});

  final Catalog catalog;

  static Catalog of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CatalogScope>()!.catalog;

  @override
  bool updateShouldNotify(CatalogScope oldWidget) => oldWidget.catalog != catalog;
}
