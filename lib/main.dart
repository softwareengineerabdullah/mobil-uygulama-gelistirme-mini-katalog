import 'package:flutter/material.dart';

import 'data/product_repository.dart';
import 'demo.dart';
import 'models/catalog.dart';
import 'routes.dart';
import 'state/cart.dart';
import 'state/catalog_scope.dart';
import 'theme/app_theme.dart';

void main() => runApp(const GrenApp());

class GrenApp extends StatefulWidget {
  const GrenApp({super.key, this.repository = const ProductRepository()});

  final ProductRepository repository;

  @override
  State<GrenApp> createState() => _GrenAppState();
}

class _GrenAppState extends State<GrenApp> {
  final _cart = CartController();
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CartScope(
      controller: _cart,
      child: MaterialApp(
        title: 'Gren · Mini Katalog',
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigator,
        theme: buildGrenTheme(),
        // Katalog bir kez yüklenir, sonra tüm rotalara CatalogScope ile sağlanır.
        builder: (context, child) => _CatalogLoader(repository: widget.repository, navigator: _navigator, child: child!),
        initialRoute: AppRoutes.home,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}

class _CatalogLoader extends StatefulWidget {
  const _CatalogLoader({required this.repository, required this.navigator, required this.child});

  final ProductRepository repository;
  final GlobalKey<NavigatorState> navigator;
  final Widget child;

  @override
  State<_CatalogLoader> createState() => _CatalogLoaderState();
}

class _CatalogLoaderState extends State<_CatalogLoader> {
  Future<Catalog>? _future;
  bool _demoDone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= widget.repository.load(context);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Catalog>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _Splash(message: 'Katalog yüklenemedi', detail: '${snapshot.error}');
        }
        if (!snapshot.hasData) return const _Splash(message: 'Banyo ediliyor…');
        return CatalogScope(
          catalog: snapshot.data!,
          child: Builder(builder: (context) {
            if (!_demoDone && demoScreen.isNotEmpty) {
              _demoDone = true;
              WidgetsBinding.instance.addPostFrameCallback((_) => runDemo(context, widget.navigator));
            }
            return widget.child;
          }),
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({required this.message, this.detail});

  final String message;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GrenColors.ink,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('GREN', style: TextStyle(fontFamily: GrenText.mono, fontSize: 28, letterSpacing: 10, color: GrenColors.paper, fontWeight: FontWeight.w600)),
            const SizedBox(height: 18),
            const SizedBox(width: 120, child: LinearProgressIndicator(minHeight: 2, color: GrenColors.safelight, backgroundColor: GrenColors.line)),
            const SizedBox(height: 14),
            Text(message, style: GrenText.label),
            if (detail != null) Padding(padding: const EdgeInsets.all(16), child: Text(detail!, style: const TextStyle(color: GrenColors.mute, fontSize: 12))),
          ],
        ),
      ),
    );
  }
}
