import 'package:flutter/material.dart';

import '../models/product.dart';

class CartLine {
  CartLine(this.product, this.quantity);

  final Product product;
  int quantity;

  double get total => product.price * quantity;
}

/// Sepet durumu (simülasyon). Ek paket kullanmamak için ChangeNotifier +
/// InheritedNotifier ile tüm ekranlara dağıtılır.
class CartController extends ChangeNotifier {
  final List<CartLine> _lines = [];

  List<CartLine> get lines => List.unmodifiable(_lines);
  bool get isEmpty => _lines.isEmpty;
  int get itemCount => _lines.fold(0, (sum, l) => sum + l.quantity);
  double get subtotal => _lines.fold(0, (sum, l) => sum + l.total);

  // 1.500 ₺ ve üzeri siparişlerde kargo ücretsiz
  static const freeShippingThreshold = 1500.0;
  static const shippingFee = 89.90;
  double get shipping => isEmpty || subtotal >= freeShippingThreshold ? 0 : shippingFee;
  double get total => subtotal + shipping;

  int quantityOf(Product product) {
    for (final l in _lines) {
      if (l.product == product) return l.quantity;
    }
    return 0;
  }

  void add(Product product, {int quantity = 1}) {
    final index = _lines.indexWhere((l) => l.product == product);
    if (index == -1) {
      _lines.add(CartLine(product, quantity));
    } else {
      _lines[index].quantity += quantity;
    }
    notifyListeners();
  }

  void decrement(Product product) {
    final index = _lines.indexWhere((l) => l.product == product);
    if (index == -1) return;
    if (_lines[index].quantity > 1) {
      _lines[index].quantity--;
    } else {
      _lines.removeAt(index);
    }
    notifyListeners();
  }

  /// Satırı kaldırır; geri almak için konumunu döndürür.
  int remove(Product product) {
    final index = _lines.indexWhere((l) => l.product == product);
    if (index != -1) {
      _lines.removeAt(index);
      notifyListeners();
    }
    return index;
  }

  void restore(CartLine line, int index) {
    _lines.insert(index.clamp(0, _lines.length), line);
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}

/// Sepeti widget ağacına yayar: CartScope.of(context)
class CartScope extends InheritedNotifier<CartController> {
  const CartScope({super.key, required CartController controller, required super.child})
      : super(notifier: controller);

  static CartController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CartScope>();
    assert(scope != null, 'CartScope bulunamadı');
    return scope!.notifier!;
  }
}
