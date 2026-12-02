import 'package:flutter/material.dart';

import '../routes.dart';
import '../state/cart.dart';
import '../theme/app_theme.dart';
import '../widgets/format.dart';
import '../widgets/product_image.dart';

/// SEPET (simülasyon): adet +/−, kaydırarak silme + geri al, toplam, sipariş
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _checkout(BuildContext context, CartController cart) async {
    final total = cart.total;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: GrenColors.surface,
        title: const Text('Siparişi onayla'),
        content: Text('${cart.itemCount} ürün · ${formatPrice(total)}\n\nBu bir eğitim projesidir; gerçek ödeme alınmaz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Onayla'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    cart.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sipariş alındı · ${formatPrice(total)}. Teşekkürler!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      appBar: AppBar(title: Text(cart.isEmpty ? 'Sepet' : 'Sepet · ${cart.itemCount}')),
      body: cart.isEmpty
          ? const _EmptyCart()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              itemCount: cart.lines.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final line = cart.lines[i];
                final p = line.product;
                return Dismissible(
                  key: ValueKey(p.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 22),
                    decoration: BoxDecoration(color: GrenColors.safelight.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.delete_outline, color: GrenColors.safelight),
                  ),
                  onDismissed: (_) {
                    final index = cart.remove(p);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(
                        content: Text('${p.name} çıkarıldı'),
                        action: SnackBarAction(label: 'GERİ AL', onPressed: () => cart.restore(line, index)),
                      ));
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: GrenColors.surface, borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        ClipRRect(borderRadius: BorderRadius.circular(10), child: SizedBox(width: 76, height: 76, child: ProductImage(p.image))),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.category.label.toUpperCase(), style: GrenText.label.copyWith(fontSize: 10)),
                              const SizedBox(height: 2),
                              Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                              const SizedBox(height: 6),
                              Text(formatPrice(line.total), style: const TextStyle(fontFamily: GrenText.mono, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            _MiniButton(icon: Icons.add, tooltip: 'Artır', onTap: () => cart.add(p)),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text('${line.quantity}', style: const TextStyle(fontFamily: GrenText.mono, fontWeight: FontWeight.w600)),
                            ),
                            _MiniButton(
                              icon: line.quantity == 1 ? Icons.delete_outline : Icons.remove,
                              tooltip: line.quantity == 1 ? 'Kaldır' : 'Azalt',
                              onTap: () => cart.decrement(p),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : Container(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + bottomInset),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: GrenColors.line))),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Row('Ara toplam', formatPrice(cart.subtotal)),
                  const SizedBox(height: 6),
                  _Row('Kargo', cart.shipping == 0 ? 'Ücretsiz' : formatPrice(cart.shipping)),
                  if (cart.shipping > 0) ...[
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${formatPrice(CartController.freeShippingThreshold - cart.subtotal)} daha ekleyin, kargo ücretsiz olsun.',
                        style: const TextStyle(fontSize: 12, color: GrenColors.mute),
                      ),
                    ),
                  ],
                  const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
                  _Row('Toplam', formatPrice(cart.total), strong: true),
                  const SizedBox(height: 14),
                  FilledButton(onPressed: () => _checkout(context, cart), child: const Text('Siparişi tamamla')),
                ],
              ),
            ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(label, style: TextStyle(color: strong ? GrenColors.paper : GrenColors.mute, fontWeight: strong ? FontWeight.w600 : FontWeight.w400, fontSize: strong ? 17 : 14)),
      const Spacer(),
      Text(value, style: TextStyle(fontFamily: GrenText.mono, fontWeight: FontWeight.w600, fontSize: strong ? 18 : 14)),
    ]);
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      style: IconButton.styleFrom(backgroundColor: GrenColors.raised, minimumSize: const Size(36, 36), fixedSize: const Size(36, 36)),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: GrenColors.line)),
              child: const Icon(Icons.camera_roll_outlined, size: 36, color: GrenColors.faint),
            ),
            const SizedBox(height: 18),
            const Text('Sepetiniz boş', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            const Text('Henüz pozlanmamış bir rulo gibi.\nKontakt baskıdan bir kare seçin.', textAlign: TextAlign.center, style: TextStyle(color: GrenColors.mute, height: 1.4)),
            const SizedBox(height: 22),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(220, 50)),
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.products, (r) => r.isFirst),
              child: const Text('Kataloğa göz at'),
            ),
          ],
        ),
      ),
    );
  }
}
