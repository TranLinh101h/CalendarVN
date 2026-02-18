import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:calendar_vn/l10n/app_localizations.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/season_palette.dart';
import '../di/providers.dart';
import '../features/calendar/presentation/pages/calendar_page.dart';
import '../features/settings/presentation/mappers/flutter_mappers.dart';

class CalendarApp extends ConsumerWidget {
  const CalendarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final season = ref.watch(seasonProvider);

    final paletteLight = SeasonPalette.fromSeason(season, brightness: Brightness.light);
    final paletteDark = SeasonPalette.fromSeason(season, brightness: Brightness.dark);

    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
          theme: AppTheme.light(paletteLight),
          darkTheme: AppTheme.dark(paletteDark),
          themeMode: settings.themeMode.toThemeMode(),
          locale: settings.locale.toLocale(),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const CalendarPage(),
        );
      },
    );
  }
}
