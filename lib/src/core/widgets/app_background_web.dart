import 'package:flutter/material.dart';

import '../theme/season_palette.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.palette,
    required this.backgroundImagePath,
    required this.child,
  });

  final SeasonPalette palette;
  final String? backgroundImagePath;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(gradient: palette.backgroundGradient),
      child: child,
    );
  }
}

