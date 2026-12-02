import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Image.asset + görsel bulunamazsa sade bir yer tutucu.
class ProductImage extends StatelessWidget {
  const ProductImage(this.path, {super.key, this.fit = BoxFit.cover});

  final String path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      fit: fit,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => Container(
        color: GrenColors.surface,
        alignment: Alignment.center,
        child: const Icon(Icons.camera_roll_outlined, color: GrenColors.faint, size: 32),
      ),
    );
  }
}
