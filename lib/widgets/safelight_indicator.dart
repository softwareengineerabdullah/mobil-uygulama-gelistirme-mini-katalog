import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Karanlık odadaki "güvenli ışık" göstergesi: yavaşça nefes alan kırmızı nokta.
class SafelightIndicator extends StatefulWidget {
  const SafelightIndicator({super.key});

  @override
  State<SafelightIndicator> createState() => _SafelightIndicatorState();
}

class _SafelightIndicatorState extends State<SafelightIndicator> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      label: 'Safelight açık',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: GrenColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = reduceMotion ? 1.0 : 0.55 + 0.45 * _controller.value;
                return Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: GrenColors.safelight.withValues(alpha: t),
                    boxShadow: [BoxShadow(color: GrenColors.safelight.withValues(alpha: 0.6 * t), blurRadius: 8 * t)],
                  ),
                );
              },
            ),
            const SizedBox(width: 7),
            const Text('SAFELIGHT', style: GrenText.label),
          ],
        ),
      ),
    );
  }
}
