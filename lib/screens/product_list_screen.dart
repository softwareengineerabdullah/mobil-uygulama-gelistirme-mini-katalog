import 'package:flutter/material.dart';

import '../models/product.dart';
import '../models/route_args.dart';
import '../routes.dart';
import '../state/cart.dart';
import '../state/catalog_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/cart_button.dart';
import '../widgets/film_frame_card.dart';
import '../widgets/format.dart';

/// ÜRÜN LİSTESİ: "Kontakt baskı" — GridView + arama + kategori filtresi
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key, required this.args});

  final ProductListArgs args;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

enum _Sort { featured, priceAsc, priceDesc, name }

class _ProductListScreenState extends State<ProductListScreen> {
  late final TextEditingController _search = TextEditingController(text: widget.args.query);
  late ProductCategory? _category = widget.args.category;
  _Sort _sort = _Sort.featured;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Türkçe harf duyarlı küçültme: "KÜVET" → "küvet", "I" → "ı"
  String _norm(String s) => s
      .replaceAll('I', 'ı')
      .replaceAll('İ', 'i')
      .toLowerCase();

  List<Product> _filter(List<Product> all) {
    final q = _norm(_search.text.trim());
    final result = all.where((p) {
      if (_category != null && p.category != _category) return false;
      if (q.isEmpty) return true;
      final haystack = _norm('${p.name} ${p.tagline} ${p.category.label} ${p.specs.values.join(' ')}');
      return q.split(RegExp(r'\s+')).every(haystack.contains);
    }).toList();

    switch (_sort) {
      case _Sort.featured:
        break; // JSON sırası
      case _Sort.priceAsc:
        result.sort((a, b) => a.price.compareTo(b.price));
      case _Sort.priceDesc:
        result.sort((a, b) => b.price.compareTo(a.price));
      case _Sort.name:
        result.sort((a, b) => a.name.compareTo(b.name));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final catalog = CatalogScope.of(context);
    final cart = CartScope.of(context);
    final items = _filter(catalog.products);
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 900 ? 4 : width >= 600 ? 3 : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kontakt baskı'),
        actions: [
          PopupMenuButton<_Sort>(
            tooltip: 'Sırala',
            icon: const Icon(Icons.swap_vert),
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => const [
              PopupMenuItem(value: _Sort.featured, child: Text('Önerilen sıra')),
              PopupMenuItem(value: _Sort.priceAsc, child: Text('Fiyat: artan')),
              PopupMenuItem(value: _Sort.priceDesc, child: Text('Fiyat: azalan')),
              PopupMenuItem(value: _Sort.name, child: Text('Ada göre')),
            ],
          ),
          const CartButton(),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Ara: ISO 400, 85 mm, banyo…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Temizle',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterChip(label: 'Tümü', count: catalog.products.length, selected: _category == null, onTap: () => setState(() => _category = null)),
                for (final c in ProductCategory.values)
                  _FilterChip(
                    label: c.label,
                    count: catalog.byCategory(c).length,
                    selected: _category == c,
                    onTap: () => setState(() => _category = _category == c ? null : c),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(
              children: [
                Text('${items.length.toString().padLeft(2, '0')} KARE', style: GrenText.label),
                const Spacer(),
                Text(_category == null ? 'TÜM ARŞİV' : _category!.label.toUpperCase(), style: GrenText.label),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? _EmptyResult(onReset: () => setState(() {
                      _search.clear();
                      _category = null;
                    }))
                : GridView.builder(
                    padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.of(context).padding.bottom),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 12,
                      // kare görsel + film kenarı/delikler + ad/slogan/fiyat (yazı ölçeğine göre)
                      mainAxisExtent: (width - 32 - 12 * (columns - 1)) / columns + 40 + MediaQuery.textScalerOf(context).scale(84),
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final p = items[i];
                      final tag = p.heroTag('grid');
                      return FilmFrameCard(
                        product: p,
                        index: i,
                        heroTag: tag,
                        inCart: cart.quantityOf(p),
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.detail,
                          arguments: ProductDetailArgs(product: p, heroTag: tag, frameLabel: frameLabel(i)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.count, required this.selected, required this.onTap});

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? GrenColors.safelight.withValues(alpha: 0.16) : GrenColors.surface,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: selected ? GrenColors.safelight : GrenColors.line),
            ),
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: label, style: TextStyle(fontWeight: FontWeight.w600, color: selected ? GrenColors.paper : GrenColors.mute)),
                TextSpan(text: '  $count', style: TextStyle(fontFamily: GrenText.mono, fontSize: 11, color: selected ? GrenColors.safelight : GrenColors.faint)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.filter_none, size: 40, color: GrenColors.faint),
            const SizedBox(height: 14),
            const Text('Bu pozda kare yok', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            const Text('Aramayı ya da filtreyi değiştirmeyi deneyin.', textAlign: TextAlign.center, style: TextStyle(color: GrenColors.mute)),
            const SizedBox(height: 18),
            OutlinedButton(onPressed: onReset, child: const Text('Filtreleri temizle')),
          ],
        ),
      ),
    );
  }
}
