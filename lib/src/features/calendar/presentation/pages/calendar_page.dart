import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:calendar_vn/l10n/app_localizations.dart';

import '../../../../core/theme/season.dart';
import '../../../../core/theme/season_palette.dart';
import '../../../../core/utils/date_only.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../di/providers.dart';
import '../../domain/entities/holiday.dart';
import '../../domain/services/holiday_service.dart';
import '../../domain/services/vn_lunar_converter.dart';
import '../../../settings/presentation/widgets/settings_sheet.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsControllerProvider);
    final calendar = ref.watch(calendarControllerProvider);
    final calendarController = ref.read(calendarControllerProvider.notifier);

    final brightness = Theme.of(context).brightness;
    final season = Season.fromMonth(ref.watch(seedDateProvider).month);
    final palette = SeasonPalette.fromSeason(season, brightness: brightness);

    // Vietnamese lunar calendar is typically computed using Vietnam's time zone (UTC+7),
    // regardless of the device location.
    const timeZoneHours = 7.0;
    final holidaysByDate = _buildHolidayMap(
      ref.read(holidayServiceProvider),
      calendar.focusedMonth,
      timeZone: timeZoneHours,
    );

    final selectedLunar = VnLunarConverter.solarToLunar(
      calendar.selectedDate,
      timeZone: timeZoneHours,
    );
    final selectedHolidays = holidaysByDate[dateOnly(calendar.selectedDate)] ?? const <Holiday>[];

    return AppBackground(
      palette: palette,
      backgroundImagePath: settings.backgroundImagePath,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text(l10n.appTitle),
          actions: [
            IconButton(
              onPressed: calendarController.jumpToToday,
              tooltip: l10n.today,
              icon: const Icon(Icons.today_rounded),
            ),
            IconButton(
              onPressed: () {
                showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  isScrollControlled: true,
                  builder: (_) => const SettingsSheet(),
                );
              },
              tooltip: l10n.settings,
              icon: const Icon(Icons.tune_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                _MonthHeader(
                  focusedMonth: calendar.focusedMonth,
                  onPrev: calendarController.goToPreviousMonth,
                  onNext: calendarController.goToNextMonth,
                ),
                const SizedBox(height: 12),
                _WeekdayRow(),
                const SizedBox(height: 8),
                Expanded(
                  child: GestureDetector(
                    onHorizontalDragEnd: (details) {
                      final vx = details.primaryVelocity ?? 0;
                      if (vx.abs() < 200) return;
                      if (vx < 0) {
                        calendarController.goToNextMonth();
                      } else {
                        calendarController.goToPreviousMonth();
                      }
                    },
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      color: Theme.of(context).colorScheme.surfaceContainerHigh,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: _MonthGrid(
                          focusedMonth: calendar.focusedMonth,
                          selectedDate: calendar.selectedDate,
                          showLunar: settings.showLunar,
                          showHolidays: settings.showHolidays,
                          holidayColor: palette.holidayColor,
                          holidaysByDate: holidaysByDate,
                          timeZone: timeZoneHours,
                          onSelectDate: calendarController.selectDate,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _SelectedInfoCard(
                  solarText: ddMMyyyy(calendar.selectedDate),
                  lunarText: '${selectedLunar.day}/${selectedLunar.month}',
                  showLunar: settings.showLunar,
                  holidays: selectedHolidays,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Map<DateTime, List<Holiday>> _buildHolidayMap(
    HolidayService service,
    DateTime focusedMonth, {
    required double timeZone,
  }) {
    // Calendar view often includes leading/trailing days from adjacent years.
    final years = <int>{
      focusedMonth.year - 1,
      focusedMonth.year,
      focusedMonth.year + 1,
    };

    final all = <Holiday>[];
    for (final y in years) {
      all.addAll(service.holidaysForYear(y, timeZone: timeZone));
    }

    final map = <DateTime, List<Holiday>>{};
    for (final h in all) {
      final key = dateOnly(h.date);
      (map[key] ??= <Holiday>[]).add(h);
    }
    return map;
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.focusedMonth,
    required this.onPrev,
    required this.onNext,
  });

  final DateTime focusedMonth;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final monthText = DateFormat.yMMMM(localeName).format(focusedMonth);

    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: onPrev,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, anim) {
              return FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.08),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              );
            },
            child: Column(
              key: ValueKey(monthText),
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  monthText,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        IconButton.filledTonal(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final narrow = MaterialLocalizations.of(context).narrowWeekdays;
    // MaterialLocalizations starts with Sunday. We want Monday first.
    final labels = <String>[...narrow.sublist(1), narrow.first];

    return Row(
      children: List.generate(labels.length, (index) {
        final isSunday = index == 6;
        return Expanded(
          child: Center(
            child: Text(
              labels[index],
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: isSunday
                    ? theme.colorScheme.error
                    : theme.colorScheme.outline,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.focusedMonth,
    required this.selectedDate,
    required this.showLunar,
    required this.showHolidays,
    required this.holidayColor,
    required this.holidaysByDate,
    required this.timeZone,
    required this.onSelectDate,
  });

  final DateTime focusedMonth;
  final DateTime selectedDate;
  final bool showLunar;
  final bool showHolidays;
  final Color holidayColor;
  final Map<DateTime, List<Holiday>> holidaysByDate;
  final double timeZone;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 6.0;
        final now = dateOnly(DateTime.now());
        final firstDayOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
        final startWeekdayIndex = (firstDayOfMonth.weekday + 6) % 7; // Monday=0
        final startDate = firstDayOfMonth.subtract(Duration(days: startWeekdayIndex));

        // Fit a 7x6 grid into the available height to avoid clipped/\"broken\" cells
        // on smaller screens.
        final cellWidth = (constraints.maxWidth - spacing * 6) / 7;
        final cellHeight = (constraints.maxHeight - spacing * 5) / 6;
        final childAspectRatio = (cellHeight <= 0) ? 1.0 : (cellWidth / cellHeight);

        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: 42,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) {
            final date = dateOnly(startDate.add(Duration(days: index)));
            final isInMonth =
                date.month == focusedMonth.month && date.year == focusedMonth.year;
            final isSelected = isSameDay(date, selectedDate);
            final isToday = isSameDay(date, now);

            final lunar = showLunar
                ? VnLunarConverter.solarToLunar(date, timeZone: timeZone)
                : null;
            final holidays = showHolidays
                ? (holidaysByDate[date] ?? const <Holiday>[])
                : const <Holiday>[];

            return _DayCell(
              date: date,
              isInMonth: isInMonth,
              isSelected: isSelected,
              isToday: isToday,
              lunarDay: lunar?.day,
              hasHoliday: holidays.isNotEmpty,
              holidayColor: holidayColor,
              onTap: () => onSelectDate(date),
            );
          },
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.isInMonth,
    required this.isSelected,
    required this.isToday,
    required this.lunarDay,
    required this.hasHoliday,
    required this.holidayColor,
    required this.onTap,
  });

  final DateTime date;
  final bool isInMonth;
  final bool isSelected;
  final bool isToday;
  final int? lunarDay;
  final bool hasHoliday;
  final Color holidayColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final fg = isSelected
        ? scheme.onPrimary
        : isInMonth
            ? scheme.onSurface
            : scheme.outline;

    final bg = isSelected
        ? scheme.primary
        : isToday
            ? scheme.primaryContainer
            : isInMonth
                ? scheme.surface
                : scheme.surfaceContainerLowest;

    final Border? border;
    if (isSelected) {
      border = null;
    } else if (isToday) {
      border = Border.all(color: scheme.primary.withAlpha(140), width: 1.2);
    } else {
      border = null;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: border,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: scheme.primary.withAlpha(42),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Center(
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 160),
                  scale: isSelected ? 1.06 : 1.0,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${date.day}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: fg,
                          height: 1.05,
                        ),
                      ),
                      if (lunarDay != null) ...[
                        const SizedBox(height: 1),
                        Text(
                          '$lunarDay',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: fg.withAlpha(isSelected ? 235 : 184),
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (hasHoliday)
              Positioned(
                right: 8,
                bottom: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isSelected ? scheme.onPrimary : holidayColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SelectedInfoCard extends StatelessWidget {
  const _SelectedInfoCard({
    required this.solarText,
    required this.lunarText,
    required this.showLunar,
    required this.holidays,
  });

  final String solarText;
  final String lunarText;
  final bool showLunar;
  final List<Holiday> holidays;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;

    final holidayText = holidays.isEmpty
        ? l10n.noHolidays
        : holidays.map((h) => h.nameForLanguageCode(languageCode)).join(' • ');

    return Card(
      color: scheme.surface.withAlpha(219),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.selected}: $solarText',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (showLunar) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Âm: $lunarText',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.outline,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    '${l10n.holidays}: $holidayText',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.outline,
                          fontWeight: FontWeight.w600,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
