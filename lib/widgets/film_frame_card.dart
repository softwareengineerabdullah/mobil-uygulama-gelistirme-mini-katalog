import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';
import 'format.dart';
import 'product_image.dart';

/// Kontakt baskıdaki tek kare: film negatifi şeridi gibi üstte ve altta
/// delikler, kenarda turuncu kenar yazısı ve kare numarası.
/// CustomPaint kullanılmadan yalnızca Container/Row ile çizilir.
class FilmFrameCard extends StatelessWidget {
  const FilmFrameCard({
    super.key,
    required this.product,
    required this.index,
    required this.heroTag,
    required this.onTap,
    this.inCart = 0,
  });

  final Product product;
  final int index;
  final String heroTag;
  final VoidCallback onTap;
  final int inCart;

  @override
  Widget build(BuildContext context) {
    final label = frameLabel(index);
    return Semantics(
      button: true,
      label: '${product.name}, ${formatPrice(product.price)}',
      child: Material(
        color: GrenColors.filmBase,
        borderRadius: BorderRadius.circular(6),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _EdgeRow(left: 'GREN ${product.specs['ISO'] ?? product.category.label.toUpperCase()}', right: '▸ $label'),
              const _Sprockets(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: Hero(tag: heroTag, child: ProductImage(product.image)),
                  ),
                ),
              ),
              const _Sprockets(),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 2, 10, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: GrenColors.paper),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: GrenColors.mute),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            formatPrice(product.price),
                            style: const TextStyle(fontFamily: GrenText.mono, fontSize: 13, fontWeight: FontWeight.w600, color: GrenColors.paper),
                          ),
                        ),
                        if (inCart > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: GrenColors.safelight.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('×$inCart', style: const TextStyle(fontFamily: GrenText.mono, fontSize: 11, color: GrenColors.safelight, fontWeight: FontWeight.w600)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Film kenarındaki üretici yazısı (ör. "GREN 400 ▸ 03A")
class _EdgeRow extends StatelessWidget {
  const _EdgeRow({required this.left, required this.right});

  final String left;
  final String right;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontFamily: GrenText.mono, fontSize: 9.5, letterSpacing: 1.2, color: GrenColors.edgePrint, fontWeight: FontWeight.w500);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
      child: Row(
        children: [
          Expanded(child: Text(left, style: style, maxLines: 1, overflow: TextOverflow.clip)),
          Text(right, style: style),
        ],
      ),
    );
  }
}

/// Negatif şeridindeki delik sırası
class _Sprockets extends StatelessWidget {
  const _Sprockets();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 14,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const holeWidth = 7.0;
          const gap = 6.0;
          final count = ((constraints.maxWidth - 8) / (holeWidth + gap)).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              count,
              (_) => Container(
                width: holeWidth,
                height: 6,
                decoration: BoxDecoration(color: const Color(0xFF2A2724), borderRadius: BorderRadius.circular(1.5)),
              ),
            ),
          );
        },
      ),
    );
  }
}
