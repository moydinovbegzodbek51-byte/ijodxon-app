import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../providers/app_providers.dart';

/// Mavzuni tanlash (Yorug' / Sepia / Tungi) bottom sheet.
Future<void> showThemeSelectorSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _ThemeSelectorSheet(),
  );
}

class _ThemeSelectorSheet extends ConsumerWidget {
  const _ThemeSelectorSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(readerSettingsProvider).themeMode;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Mutolaa mavzusini tanlang",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              "Ko'zingiz uchun eng qulay yoritish rejimini belgilang",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: ReadingThemeMode.values.map((mode) {
                final selected = mode == current;
                final previewBg = switch (mode) {
                  ReadingThemeMode.light => AppTheme.lightBg,
                  ReadingThemeMode.sepia => AppTheme.sepiaBg,
                  ReadingThemeMode.dark => AppTheme.darkBg,
                };
                final previewFg = switch (mode) {
                  ReadingThemeMode.light => AppTheme.lightText,
                  ReadingThemeMode.sepia => AppTheme.sepiaText,
                  ReadingThemeMode.dark => AppTheme.darkText,
                };

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: InkWell(
                      onTap: () {
                        ref
                            .read(readerSettingsProvider.notifier)
                            .setThemeMode(mode);
                        Navigator.of(context).pop();
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: previewBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected
                                ? colors.primary
                                : colors.outlineVariant,
                            width: selected ? 2.2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(mode.icon, color: previewFg, size: 24),
                            const SizedBox(height: 8),
                            Text(
                              mode.label,
                              style: TextStyle(
                                color: previewFg,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
