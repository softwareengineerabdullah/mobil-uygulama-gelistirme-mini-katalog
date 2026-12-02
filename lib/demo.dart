import 'package:flutter/material.dart';

import 'models/route_args.dart';
import 'routes.dart';
import 'state/cart.dart';
import 'state/catalog_scope.dart';

/// Yalnızca README ekran görüntüleri için: `flutter run --dart-define=DEMO=detail`
/// Değerler: list, detail, cart. Normal çalıştırmada (DEMO boş) hiçbir şey yapmaz.
const demoScreen = String.fromEnvironment('DEMO');

void runDemo(BuildContext context, GlobalKey<NavigatorState> navigator) {
  if (demoScreen.isEmpty) return;
  final catalog = CatalogScope.of(context);
  final cart = CartScope.of(context);
  final nav = navigator.currentState;
  if (nav == null) return;

  switch (demoScreen) {
    case 'list':
      cart.add(catalog.byId(1)!, quantity: 2);
      nav.pushNamed(AppRoutes.products);
    case 'detail':
      final p = catalog.byId(9)!;
      nav.pushNamed(AppRoutes.products);
      nav.pushNamed(AppRoutes.detail, arguments: ProductDetailArgs(product: p, heroTag: p.heroTag('grid'), frameLabel: '09A'));
    case 'cart':
      cart
        ..add(catalog.byId(9)!)
        ..add(catalog.byId(1)!, quantity: 3)
        ..add(catalog.byId(13)!);
      nav.pushNamed(AppRoutes.cart);
  }
}
