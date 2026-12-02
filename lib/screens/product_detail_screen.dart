import 'package:flutter/material.dart';

import '../models/route_args.dart';
import '../routes.dart';
import '../state/cart.dart';
import '../state/catalog_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/cart_button.dart';
import '../widgets/format.dart';
import '../widgets/product_image.dart';

/// ÜRÜN DETAYI: "Agrandisör + pozlama kartı"
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.args});

  final ProductDetailArgs args;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;
  bool _justAdded = false;

  void _addToCart() {
    final product = widget.args.product;
    CartScope.of(context).add(product, quantity: _quantity);
    setState(() => _justAdded = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${product.name} × $_quantity sepete eklendi'),
        action: SnackBarAction(label: 'SEPETE GİT', onPressed: () => Navigator.pushNamed(context, AppRoutes.cart)),
      ));
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _justAdded = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.args.product;
    final inCart = CartScope.of(context).quantityOf(product);
    final related = CatalogScope.of(context)
        .byCategory(product.category)
        .where((p) => p != product)
        .take(3)
        .toList();
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: MediaQuery.sizeOf(context).width,
            backgroundColor: GrenColors.ink,
            actions: const [CartButton()],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // İki parmakla yakınlaştır: agrandisörde negatife bakar gibi
                  InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    child: Hero(tag: widget.args.heroTag, child: ProductImage(product.image)),
                  ),
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x99000000), Color(0x00000000), Color(0x00000000), Color(0xFF121212)],
                          stops: [0, 0.22, 0.75, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    bottom: 14,
                    child: IgnorePointer(
                      child: Text(
                        '${widget.args.frameLabel ?? 'KARE'} · ${product.category.label.toUpperCase()} · YAKINLAŞTIRMAK İÇİN İKİ PARMAK',
                        style: GrenText.label.copyWith(color: GrenColors.edgePrint, fontSize: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            sliver: SliverList.list(children: [
              Text(product.name, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(product.tagline, style: const TextStyle(fontSize: 16, color: GrenColors.mute)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(formatPrice(product.price), style: const TextStyle(fontFamily: GrenText.mono, fontSize: 22, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  if (inCart > 0)
                    Text('SEPETTE ×$inCart', style: GrenText.label.copyWith(color: GrenColors.safelight)),
                ],
              ),
              const SizedBox(height: 24),
              _ExposureCard(specs: product.specs),
              const SizedBox(height: 24),
              const Text('NOTLAR', style: GrenText.label),
              const SizedBox(height: 8),
              Text(product.description, style: const TextStyle(fontSize: 15, height: 1.55, color: Color(0xDDF4F1EA))),
              if (related.isNotEmpty) ...[
                const SizedBox(height: 28),
                const Text('AYNI RAFTAN', style: GrenText.label),
                const SizedBox(height: 10),
                for (final p in related)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 52, height: 52, child: ProductImage(p.image))),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(formatPrice(p.price), style: const TextStyle(fontFamily: GrenText.mono, fontSize: 12, color: GrenColors.mute)),
                    trailing: const Icon(Icons.chevron_right, color: GrenColors.faint),
                    onTap: () => Navigator.pushReplacementNamed(
                      context,
                      AppRoutes.detail,
                      arguments: ProductDetailArgs(product: p, heroTag: p.heroTag('related')),
                    ),
                  ),
              ],
              SizedBox(height: 120 + bottomInset),
            ]),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
        decoration: const BoxDecoration(
          color: GrenColors.ink,
          border: Border(top: BorderSide(color: GrenColors.line)),
        ),
        child: Row(
          children: [
            _QuantityStepper(
              value: _quantity,
              onChanged: (v) => setState(() => _quantity = v),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _addToCart,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _justAdded
                      ? const Row(key: ValueKey('ok'), mainAxisSize: MainAxisSize.min, children: [Icon(Icons.check, size: 20), SizedBox(width: 8), Text('Eklendi')])
                      : FittedBox(
                          key: const ValueKey('add'),
                          fit: BoxFit.scaleDown,
                          child: Text('Sepete ekle · ${formatPrice(product.price * _quantity)}', maxLines: 1, softWrap: false),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Teknik özellikler: karanlık odadaki pozlama kartı gibi ızgara
class _ExposureCard extends StatelessWidget {
  const _ExposureCard({required this.specs});

  final Map<String, String> specs;

  @override
  Widget build(BuildContext context) {
    final entries = specs.entries.toList();
    return Container(
      decoration: BoxDecoration(
        color: GrenColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GrenColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Row(children: [
              Text('POZLAMA KARTI', style: GrenText.label.copyWith(color: GrenColors.paper)),
              const Spacer(),
              Text('${entries.length} DEĞER', style: GrenText.label),
            ]),
          ),
          const Divider(),
          LayoutBuilder(builder: (context, c) {
            final w = (c.maxWidth - 1) / 2;
            return Wrap(
              children: [
                for (var i = 0; i < entries.length; i++)
                  Container(
                    width: w,
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    decoration: BoxDecoration(
                      border: Border(
                        right: i.isEven ? const BorderSide(color: GrenColors.line) : BorderSide.none,
                        bottom: i < entries.length - (entries.length.isEven ? 2 : 1) ? const BorderSide(color: GrenColors.line) : BorderSide.none,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entries[i].key.toUpperCase(), style: GrenText.label.copyWith(fontSize: 10)),
                        const SizedBox(height: 4),
                        Text(entries[i].value, style: const TextStyle(fontFamily: GrenText.mono, fontSize: 14, fontWeight: FontWeight.w500, color: GrenColors.paper)),
                      ],
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(border: Border.all(color: GrenColors.line), borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        IconButton(tooltip: 'Azalt', onPressed: value > 1 ? () => onChanged(value - 1) : null, icon: const Icon(Icons.remove, size: 18)),
        SizedBox(width: 22, child: Text('$value', textAlign: TextAlign.center, style: const TextStyle(fontFamily: GrenText.mono, fontWeight: FontWeight.w600))),
        IconButton(tooltip: 'Artır', onPressed: value < 9 ? () => onChanged(value + 1) : null, icon: const Icon(Icons.add, size: 18)),
      ]),
    );
  }
}
