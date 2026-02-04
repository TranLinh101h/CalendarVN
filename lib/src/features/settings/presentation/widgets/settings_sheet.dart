import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:calendar_vn/l10n/app_localizations.dart';

import '../../../../di/providers.dart';
import '../../domain/entities/app_locale.dart';
import '../../domain/entities/app_theme_mode.dart';

class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  l10n.settings,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close_rounded),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SectionTitle(title: l10n.language),
            const SizedBox(height: 8),
            SegmentedButton<AppLocale>(
              segments: [
                ButtonSegment(
                  value: AppLocale.vi,
                  label: Text(l10n.vietnamese),
                ),
                ButtonSegment(
                  value: AppLocale.en,
                  label: Text(l10n.english),
                ),
              ],
              selected: {settings.locale},
              onSelectionChanged: (value) => controller.setLocale(value.first),
            ),
            const SizedBox(height: 16),
            _SectionTitle(title: l10n.theme),
            const SizedBox(height: 8),
            SegmentedButton<AppThemeMode>(
              segments: [
                ButtonSegment(
                  value: AppThemeMode.system,
                  label: Text(l10n.themeSystem),
                ),
                ButtonSegment(
                  value: AppThemeMode.light,
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: AppThemeMode.dark,
                  label: Text(l10n.themeDark),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (value) => controller.setThemeMode(value.first),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              value: settings.showLunar,
              onChanged: controller.setShowLunar,
              title: Text(l10n.showLunar),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              value: settings.showHolidays,
              onChanged: controller.setShowHolidays,
              title: Text(l10n.showHolidays),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            const SizedBox(height: 16),
            _SectionTitle(title: l10n.background),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final file = await picker.pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 2160,
                        imageQuality: 90,
                      );
                      if (file == null) return;
                      await controller.setBackgroundImageFromPath(file.path);
                    },
                    icon: const Icon(Icons.wallpaper_rounded),
                    label: Text(l10n.chooseBackground),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filledTonal(
                  onPressed: settings.backgroundImagePath == null
                      ? null
                      : controller.clearBackgroundImage,
                  icon: const Icon(Icons.delete_outline_rounded),
                  tooltip: l10n.removeBackground,
                ),
              ],
            ),
            if (settings.backgroundImagePath != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  settings.backgroundImagePath!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.outline),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
