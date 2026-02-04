import 'package:flutter/material.dart';

import 'season.dart';

class SeasonPalette {
  const SeasonPalette({
    required this.season,
    required this.seedColor,
    required this.backgroundGradient,
    required this.holidayColor,
  });

  final Season season;
  final Color seedColor;
  final LinearGradient backgroundGradient;
  final Color holidayColor;

  factory SeasonPalette.fromSeason(Season season, {required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;

    switch (season) {
      case Season.spring:
        return SeasonPalette(
          season: season,
          seedColor: const Color(0xFF00BFA5),
          backgroundGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF0B2A24), Color(0xFF10223A)]
                : const [Color(0xFFE8FFF8), Color(0xFFEAF2FF)],
          ),
          holidayColor: const Color(0xFFE91E63),
        );
      case Season.summer:
        return SeasonPalette(
          season: season,
          seedColor: const Color(0xFFFF6D00),
          backgroundGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF2A1600), Color(0xFF10223A)]
                : const [Color(0xFFFFF2E6), Color(0xFFE6FAFF)],
          ),
          holidayColor: const Color(0xFFFF1744),
        );
      case Season.autumn:
        return SeasonPalette(
          season: season,
          seedColor: const Color(0xFFFFB300),
          backgroundGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF221800), Color(0xFF1A1233)]
                : const [Color(0xFFFFF8E1), Color(0xFFEDE7FF)],
          ),
          holidayColor: const Color(0xFF8E24AA),
        );
      case Season.winter:
        return SeasonPalette(
          season: season,
          seedColor: const Color(0xFF3D5AFE),
          backgroundGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF0B1020), Color(0xFF10223A)]
                : const [Color(0xFFEAF1FF), Color(0xFFE8FFF8)],
          ),
          holidayColor: const Color(0xFF00B0FF),
        );
    }
  }
}

