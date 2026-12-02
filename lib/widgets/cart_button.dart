import 'package:flutter/material.dart';

import '../routes.dart';
import '../state/cart.dart';
import '../theme/app_theme.dart';

/// Sepet ikonu + adet rozeti. Rozet yalnızca sepette ürün varken görünür.
class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = CartScope.of(context).itemCount;
    return IconButton(
      tooltip: count == 0 ? 'Sepet' : 'Sepet, $count ürün',
      onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: GrenColors.safelight,
        label: Text('$count', style: const TextStyle(fontWeight: FontWeight.w700)),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}
