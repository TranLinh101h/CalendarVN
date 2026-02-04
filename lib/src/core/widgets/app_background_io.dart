import 'dart:io';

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
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: palette.backgroundGradient),
          ),
        ),
        if (backgroundImagePath != null && backgroundImagePath!.trim().isNotEmpty)
          Positioned.fill(
            child: Image.file(
              File(backgroundImagePath!),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
            ),
          ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withAlpha(26),
                  Colors.black.withAlpha(13),
                  Colors.black.withAlpha(26),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
