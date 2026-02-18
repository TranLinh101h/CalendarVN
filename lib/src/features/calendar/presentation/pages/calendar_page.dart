import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:calendar_vn/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/season.dart';
import '../../../../core/theme/season_palette.dart';
import '../../../../core/utils/date_only.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../di/providers.dart';
import '../../domain/entities/day_entry.dart';
import '../../domain/entities/holiday.dart';
import '../../domain/services/holiday_service.dart';
import '../../domain/services/vn_lunar_converter.dart';
import '../controllers/calendar_controller.dart';
import '../widgets/add_note_sheet.dart';
import '../../../settings/presentation/widgets/settings_sheet.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsControllerProvider);
    final calendar = ref.watch(calendarControllerProvider);
    final calendarController = ref.read(calendarControllerProvider.notifier);
    final entries = ref.watch(dayEntryControllerProvider);
    final entryController = ref.read(dayEntryControllerProvider.notifier);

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

    final hasBackground =
        settings.backgroundImagePath != null && settings.backgroundImagePath!.trim().isNotEmpty;

    final selectedLunar = VnLunarConverter.solarToLunar(
      calendar.selectedDate,
      timeZone: timeZoneHours,
    );
    final selectedHolidays = holidaysByDate[dateOnly(calendar.selectedDate)] ?? const <Holiday>[];
    final selectedEntry = entries[dateKey(calendar.selectedDate)];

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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final minHeight = constraints.maxHeight;
              final gridHeight = (constraints.maxHeight * 0.62)
                  .clamp(260.h, 520.h)
                  .toDouble();

              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                    child: Column(
                      children: [
                _MonthHeader(
                  focusedMonth: calendar.focusedMonth,
                  onPrev: calendarController.goToPreviousMonth,
                  onNext: calendarController.goToNextMonth,
                  translucent: hasBackground,
                  onPickMonthYear: () async {
                    final pickedYear = await _pickYear(context, calendar.focusedMonth);
                    if (!context.mounted) return;
                    if (pickedYear == null) return;
                    final pickedMonth = await _pickMonth(context, pickedYear);
                    if (!context.mounted) return;
                    if (pickedMonth == null) return;
                    calendarController.setMonth(pickedYear, pickedMonth);
                  },
                ),
                        SizedBox(height: 12.h),
                        _WeekdayRow(),
                        SizedBox(height: 8.h),
                        SizedBox(
                          height: gridHeight,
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
                              color: hasBackground
                                  ? Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHigh
                                      .withAlpha(200)
                                  : Theme.of(context).colorScheme.surfaceContainerHigh,
                              child: Padding(
                                padding: EdgeInsets.all(12.w),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 240),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  layoutBuilder: (currentChild, previousChildren) {
                                    return Stack(
                                      alignment: Alignment.center,
                                      children: <Widget>[
                                        ...previousChildren,
                                        currentChild ?? const SizedBox.shrink(),
                                      ],
                                    );
                                  },
                                  transitionBuilder: (child, anim) {
                                    final isForward =
                                        calendar.direction == MonthNavDirection.forward;
                                    final offset =
                                        isForward ? const Offset(0.04, 0) : const Offset(-0.04, 0);
                                    final curved = CurvedAnimation(
                                      parent: anim,
                                      curve: Curves.easeOutCubic,
                                      reverseCurve: Curves.easeInCubic,
                                    );
                                    return FadeTransition(
                                      opacity: curved,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: offset,
                                          end: Offset.zero,
                                        ).animate(curved),
                                        child: ScaleTransition(
                                          scale: Tween<double>(
                                            begin: 0.98,
                                            end: 1.0,
                                          ).animate(curved),
                                          child: child,
                                        ),
                                      ),
                                    );
                                  },
                                  child: _MonthGrid(
                                    key: ValueKey(
                                      '${calendar.focusedMonth.year}-${calendar.focusedMonth.month}',
                                    ),
                                    focusedMonth: calendar.focusedMonth,
                                    selectedDate: calendar.selectedDate,
                                    showLunar: settings.showLunar,
                                    showHolidays: settings.showHolidays,
                                    holidayColor: palette.holidayColor,
                                    holidaysByDate: holidaysByDate,
                                    entries: entries,
                                    timeZone: timeZoneHours,
                                    onSelectDate: calendarController.selectDate,
                                    translucent: hasBackground,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        _SelectedInfoCard(
                          solarText: ddMMyyyy(calendar.selectedDate),
                          lunarText: '${selectedLunar.day}/${selectedLunar.month}',
                          showLunar: settings.showLunar,
                          holidays: selectedHolidays,
                          entry: selectedEntry,
                          translucent: hasBackground,
                          onToggleImportant:
                              () => entryController.toggleImportant(calendar.selectedDate),
                          onAddNote: () async {
                            final result = await showModalBottomSheet<AddNoteResult>(
                              context: context,
                              showDragHandle: true,
                              isScrollControlled: true,
                              builder: (_) => const AddNoteSheet(),
                            );
                            if (result == null) return;
                            await entryController.addNote(
                              calendar.selectedDate,
                              result.text,
                              markImportant: result.markImportant,
                            );
                          },
                          onDeleteNote: (noteId) =>
                              entryController.removeNote(calendar.selectedDate, noteId),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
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
    required this.translucent,
    required this.onPickMonthYear,
  });

  final DateTime focusedMonth;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final bool translucent;
  final VoidCallback onPickMonthYear;

  @override
  Widget build(BuildContext context) {
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final monthText = DateFormat.yMMMM(localeName).format(focusedMonth);

    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: onPrev,
          style: IconButton.styleFrom(
            backgroundColor: translucent
                ? Theme.of(context).colorScheme.surface.withAlpha(190)
                : null,
          ),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: InkWell(
            onTap: onPickMonthYear,
            borderRadius: BorderRadius.circular(14.r),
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
                        ?.copyWith(fontWeight: FontWeight.w800, fontSize: 18.sp),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    AppLocalizations.of(context)!.tapToChoose,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                          fontSize: 10.sp,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        IconButton.filledTonal(
          onPressed: onNext,
          style: IconButton.styleFrom(
            backgroundColor: translucent
                ? Theme.of(context).colorScheme.surface.withAlpha(190)
                : null,
          ),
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
                fontSize: 11.sp,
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
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.showLunar,
    required this.showHolidays,
    required this.holidayColor,
    required this.holidaysByDate,
    required this.entries,
    required this.timeZone,
    required this.onSelectDate,
    required this.translucent,
  });

  final DateTime focusedMonth;
  final DateTime selectedDate;
  final bool showLunar;
  final bool showHolidays;
  final Color holidayColor;
  final Map<DateTime, List<Holiday>> holidaysByDate;
  final Map<String, DayEntry> entries;
  final double timeZone;
  final ValueChanged<DateTime> onSelectDate;
  final bool translucent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = 6.w;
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
            final entry = entries[dateKey(date)];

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
              hasNotes: entry?.notes.isNotEmpty ?? false,
              isImportant: entry?.isImportant ?? false,
              holidayColor: holidayColor,
              translucent: translucent,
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
    required this.hasNotes,
    required this.isImportant,
    required this.holidayColor,
    required this.translucent,
    required this.onTap,
  });

  final DateTime date;
  final bool isInMonth;
  final bool isSelected;
  final bool isToday;
  final int? lunarDay;
  final bool hasHoliday;
  final bool hasNotes;
  final bool isImportant;
  final Color holidayColor;
  final bool translucent;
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

    final baseSurface = translucent
        ? scheme.surface.withAlpha(200)
        : scheme.surface;
    final baseSurfaceMuted = translucent
        ? scheme.surfaceContainerLowest.withAlpha(180)
        : scheme.surfaceContainerLowest;
    final basePrimaryContainer = translucent
        ? scheme.primaryContainer.withAlpha(210)
        : scheme.primaryContainer;

    final bg = isSelected
        ? scheme.primary
        : isToday
            ? basePrimaryContainer
            : isInMonth
                ? baseSurface
                : baseSurfaceMuted;

    final radius = 16.r;
    final selectedGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        scheme.primary,
        scheme.primaryContainer,
      ],
    );

    final shadows = <BoxShadow>[
      BoxShadow(
        color: scheme.shadow.withAlpha(isSelected ? 70 : 24),
        blurRadius: isSelected ? 14.r : (translucent ? 6.r : 8.r),
        offset: Offset(0, isSelected ? 6.h : (translucent ? 3.h : 4.h)),
      ),
    ];

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: isSelected ? null : bg,
          gradient: isSelected ? selectedGradient : null,
          borderRadius: BorderRadius.circular(radius),
          border: isToday && !isSelected
              ? Border.all(color: scheme.primary.withAlpha(150), width: 1.2)
              : null,
          boxShadow: isInMonth ? shadows : null,
        ),
        child: Stack(
          children: [
            Positioned(
              top: 8.r,
              left: 8.r,
              child: Text(
                '${date.day}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 16.sp,
                  color: fg,
                ),
              ),
            ),
            if (lunarDay != null)
              Positioned(
                right: 8.r,
                bottom: 8.r,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? scheme.onPrimary.withAlpha(38)
                        : scheme.primaryContainer.withAlpha(120),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$lunarDay',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isSelected ? scheme.onPrimary : scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                      fontSize: 9.sp,
                    ),
                  ),
                ),
              ),
            if (hasHoliday)
              Positioned(
                top: 8.r,
                right: 8.r,
                child: Container(
                  width: 8.r,
                  height: 8.r,
                  decoration: BoxDecoration(
                    color: isSelected ? scheme.onPrimary : holidayColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            if (isImportant || hasNotes)
              Positioned(
                left: 6.r,
                bottom: 6.r,
                child: Row(
                  children: [
                    if (isImportant)
                      Icon(
                        Icons.star_rounded,
                        size: 12.sp,
                        color: isSelected ? scheme.onPrimary : scheme.tertiary,
                      ),
                    if (hasNotes && !isImportant)
                      Container(
                        width: 8.r,
                        height: 8.r,
                        margin: EdgeInsets.only(left: 2.w),
                        decoration: BoxDecoration(
                          color: isSelected ? scheme.onPrimary : scheme.secondary,
                          shape: BoxShape.circle,
                        ),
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

class _SelectedInfoCard extends StatelessWidget {
  const _SelectedInfoCard({
    required this.solarText,
    required this.lunarText,
    required this.showLunar,
    required this.holidays,
    required this.entry,
    required this.translucent,
    required this.onToggleImportant,
    required this.onAddNote,
    required this.onDeleteNote,
  });

  final String solarText;
  final String lunarText;
  final bool showLunar;
  final List<Holiday> holidays;
  final DayEntry? entry;
  final bool translucent;
  final VoidCallback onToggleImportant;
  final VoidCallback onAddNote;
  final ValueChanged<int> onDeleteNote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final isImportant = entry?.isImportant ?? false;
    final notes = entry?.notes ?? const [];

    final holidayText = holidays.isEmpty
        ? l10n.noHolidays
        : holidays.map((h) => h.nameForLanguageCode(languageCode)).join(' • ');

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary.withAlpha(translucent ? 28 : 18),
            scheme.surfaceContainerHighest.withAlpha(translucent ? 210 : 240),
          ],
        ),
        border: Border.all(
          color: scheme.outlineVariant.withAlpha(translucent ? 80 : 120),
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withAlpha(translucent ? 16 : 24),
            blurRadius: translucent ? 12.r : 18.r,
            offset: Offset(0, translucent ? 6.h : 8.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                          ?.copyWith(fontWeight: FontWeight.w800, fontSize: 16.sp),
                    ),
                    if (showLunar) ...[
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(Icons.nights_stay_rounded, size: 14.sp, color: scheme.outline),
                          SizedBox(width: 4.w),
                          Text(
                            'Âm: $lunarText',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: scheme.outline,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.sp,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              FilterChip(
                selected: isImportant,
                onSelected: (_) => onToggleImportant(),
                label: Text(l10n.importantDay),
                avatar: Icon(
                  Icons.star_rounded,
                  size: 14.sp,
                  color: isImportant ? scheme.onPrimary : scheme.tertiary,
                ),
                selectedColor: scheme.tertiary,
                backgroundColor:
                    translucent ? scheme.surface.withAlpha(200) : scheme.surface,
                labelStyle: TextStyle(
                  color: isImportant ? scheme.onPrimary : scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: onAddNote,
                  icon: const Icon(Icons.note_add_rounded),
                  label: Text(l10n.addNote),
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        translucent ? scheme.surface.withAlpha(210) : null,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Icon(Icons.celebration_rounded, size: 16.sp, color: scheme.outline),
              SizedBox(width: 6.w),
              Text(
                l10n.holidays,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.sp,
                    ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          if (holidays.isEmpty)
            Text(
              holidayText,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.outline,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.sp,
                  ),
            )
          else
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final h in holidays)
                  Chip(
                    label: Text(h.nameForLanguageCode(languageCode)),
                    backgroundColor: scheme.surface,
                    side: BorderSide(color: scheme.outlineVariant),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          SizedBox(height: 12.h),
          Text(
            l10n.notes,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w700, fontSize: 13.sp),
          ),
          SizedBox(height: 6.h),
          if (notes.isEmpty)
            Text(
              l10n.noNotes,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.outline,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.sp,
                  ),
            )
          else
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final note in notes)
                  InputChip(
                    label: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 220.w),
                      child: Text(
                        note.text,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    onDeleted: () => onDeleteNote(note.id),
                    deleteIcon: const Icon(Icons.close_rounded),
                    backgroundColor:
                        translucent ? scheme.surface.withAlpha(205) : scheme.surface,
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

Future<int?> _pickYear(BuildContext context, DateTime focusedMonth) async {
  return showDialog<int>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      return AlertDialog(
        title: Text(l10n.pickYear),
        content: SizedBox(
          width: 320.w,
          height: 320.h,
          child: YearPicker(
            firstDate: DateTime(1970),
            lastDate: DateTime(2100),
            selectedDate: focusedMonth,
            onChanged: (date) => Navigator.of(context).pop(date.year),
          ),
        ),
      );
    },
  );
}

Future<int?> _pickMonth(BuildContext context, int year) async {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final months = List.generate(
    12,
    (index) => DateFormat.MMMM(locale).format(DateTime(year, index + 1, 1)),
  );

  return showDialog<int>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      return AlertDialog(
        title: Text(l10n.pickMonth),
        content: SizedBox(
          width: 320.w,
          child: GridView.builder(
            shrinkWrap: true,
            itemCount: 12,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.1,
            ),
            itemBuilder: (context, index) {
              return FilledButton.tonal(
                onPressed: () => Navigator.of(context).pop(index + 1),
                child: Text(
                  months[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.sp),
                ),
              );
            },
          ),
        ),
      );
    },
  );
}
