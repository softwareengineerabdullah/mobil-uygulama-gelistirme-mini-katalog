import 'package:flutter/material.dart';

import 'models/route_args.dart';
import 'screens/cart_screen.dart';
import 'screens/home_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/product_list_screen.dart';

/// Named routes. Argüman taşıyan rotalar onGenerateRoute içinde
/// MaterialPageRoute ile oluşturulur (Route Arguments).
abstract final class AppRoutes {
  static const home = '/';
  static const products = '/urunler';
  static const detail = '/urun';
  static const cart = '/sepet';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(settings: settings, builder: (_) => const HomeScreen());
      case products:
        final args = settings.arguments as ProductListArgs? ?? const ProductListArgs();
        return MaterialPageRoute(settings: settings, builder: (_) => ProductListScreen(args: args));
      case detail:
        final args = settings.arguments as ProductDetailArgs;
        return MaterialPageRoute(settings: settings, builder: (_) => ProductDetailScreen(args: args));
      case cart:
        return MaterialPageRoute(settings: settings, builder: (_) => const CartScreen());
      default:
        return MaterialPageRoute(settings: settings, builder: (_) => const HomeScreen());
    }
  }
}
