import 'package:flutter/material.dart';

import '../models/catalog.dart';
import '../models/product.dart';
import '../models/route_args.dart';
import '../routes.dart';
import '../state/catalog_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/cart_button.dart';
import '../widgets/format.dart';
import '../widgets/product_image.dart';
import '../widgets/safelight_indicator.dart';
import '../widgets/section_header.dart';

/// ANA SAYFA: "Laboratuvar vitrini"
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openDetail(BuildContext context, Product product, String screen) {
    Navigator.pushNamed(
      context,
      AppRoutes.detail,
      arguments: ProductDetailArgs(product: product, heroTag: product.heroTag(screen)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = CatalogScope.of(context);
    final pick = catalog.weeklyPick;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _Header()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: TextField(
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Film, lens, kamera ara…',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (q) => Navigator.pushNamed(
                    context,
                    AppRoutes.products,
                    arguments: ProductListArgs(query: q.trim()),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _WeeklyPickCard(product: pick, onTap: () => _openDetail(context, pick, 'weekly')),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            const SliverToBoxAdapter(child: SectionHeader(kicker: 'Arşiv', title: 'Kategoriler')),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  for (final c in ProductCategory.values) _CategoryTile(category: c, catalog: catalog),
                ],
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            SliverToBoxAdapter(
              child: SectionHeader(
                kicker: 'Editörden',
                title: 'Karanlık oda seçkisi',
                action: 'Tümü',
                onAction: () => Navigator.pushNamed(context, AppRoutes.products),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 236,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: catalog.featured.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, i) {
                    final p = catalog.featured[i];
                    return _FeaturedCard(product: p, onTap: () => _openDetail(context, p, 'featured'));
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 28, 20, 28 + MediaQuery.of(context).padding.bottom),
                child: OutlinedButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.products),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: GrenColors.paper,
                    side: const BorderSide(color: GrenColors.line),
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text('Kontakt baskıyı aç · ${catalog.products.length} kare'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 8, 16),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GREN', style: TextStyle(fontFamily: GrenText.mono, fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.w600, color: GrenColors.paper)),
                SizedBox(height: 2),
                Text('Analog film kataloğu', style: TextStyle(color: GrenColors.mute, fontSize: 13)),
              ],
            ),
          ),
          const SafelightIndicator(),
          const SizedBox(width: 4),
          const CartButton(),
        ],
      ),
    );
  }
}

class _WeeklyPickCard extends StatelessWidget {
  const _WeeklyPickCard({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: GrenColors.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 232,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ProductImage('assets/images/banner-karanlik-oda.jpg'),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0x66000000), Color(0xF0000000)],
                      stops: [0.0, 0.4, 0.85],
                    ),
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 18,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(children: [
                              Container(width: 6, height: 6, decoration: const BoxDecoration(color: GrenColors.safelight, shape: BoxShape.circle)),
                              const SizedBox(width: 6),
                              Text('HAFTANIN FİLMİ', style: GrenText.label.copyWith(color: GrenColors.paper)),
                            ]),
                            const SizedBox(height: 6),
                            Text(product.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: GrenColors.paper)),
                            const SizedBox(height: 2),
                            Text(product.tagline, style: const TextStyle(color: Color(0xCCF4F1EA), fontSize: 13.5)),
                            const SizedBox(height: 10),
                            Text(formatPrice(product.price), style: const TextStyle(fontFamily: GrenText.mono, fontWeight: FontWeight.w600, color: GrenColors.paper)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0x33F4F1EA)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Hero(tag: product.heroTag('weekly'), child: ProductImage(product.image)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.catalog});

  final ProductCategory category;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final items = catalog.byCategory(category);
    return Material(
      color: GrenColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, AppRoutes.products, arguments: ProductListArgs(category: category)),
        child: Stack(
          children: [
            if (items.isNotEmpty)
              Positioned(
                right: -18,
                bottom: -18,
                width: 112,
                height: 112,
                // Görselin sert kenarlarını kart zeminine eritir
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const RadialGradient(
                    center: Alignment(0.15, 0.15),
                    radius: 0.62,
                    colors: [Colors.white, Colors.transparent],
                    stops: [0.55, 1.0],
                  ).createShader(rect),
                  child: ProductImage(items.first.image),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${items.length.toString().padLeft(2, '0')} ÜRÜN', style: GrenText.label),
                  const SizedBox(height: 6),
                  Text(category.label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: GrenColors.paper)),
                  const Spacer(),
                  SizedBox(
                    width: 80,
                    child: Text(category.description, style: const TextStyle(fontSize: 11.5, height: 1.3, color: GrenColors.mute)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 158,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Hero(tag: product.heroTag('featured'), child: ProductImage(product.image)),
                ),
              ),
              const SizedBox(height: 10),
              Text(product.category.label.toUpperCase(), style: GrenText.label.copyWith(fontSize: 10)),
              const SizedBox(height: 3),
              Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, color: GrenColors.paper)),
              const SizedBox(height: 3),
              Text(formatPrice(product.price), style: const TextStyle(fontFamily: GrenText.mono, fontSize: 12.5, color: GrenColors.mute)),
            ],
          ),
        ),
      ),
    );
  }
}
