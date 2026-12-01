import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/glass_container.dart';

import 'settings_provider.dart';

class ThemeSelector extends ConsumerWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(themeModeProvider);

    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    return GlassContainer(
      radius: 28,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.palette_outlined),

              SizedBox(width: 12),

              Text('App theme', style: AppTypography.subtitle),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            'Choose how Worth looks on your device.',
            style: AppTypography.caption.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              for (final mode in ThemeMode.values)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _themeOption(
                      context,
                      mode: mode,
                      selected: selected == mode,
                      accent: accent,
                      onTap: () async {
                        HapticFeedback.selectionClick();

                        try {
                          await ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(mode);
                        } catch (_) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Could not save preference.'),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _themeOption(
    BuildContext context, {
    required ThemeMode mode,
    required bool selected,
    required Color accent,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    final label = switch (mode) {
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
      ThemeMode.system => 'System',
    };

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? accent
                    : colors.outline.withValues(alpha: 0.2),
                width: selected ? 2 : 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AspectRatio(
                aspectRatio: 0.72,
                child: mode == ThemeMode.system
                    ? Row(
                        children: [
                          Expanded(child: _preview(false)),
                          Expanded(child: _preview(true)),
                        ],
                      )
                    : _preview(mode == ThemeMode.dark),
              ),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: selected ? accent : colors.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),

          const SizedBox(height: 8),

          Icon(
            selected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 18,
            color: selected
                ? accent
                : colors.onSurfaceVariant.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }

  Widget _preview(bool dark) {
    final background = dark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    final surface = dark ? AppColors.darkSurface : AppColors.lightSurface;

    final accent = dark ? AppColors.mint : AppColors.forest;

    return Container(
      color: background,
      padding: const EdgeInsets.all(5),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              height: 5,
              width: 20,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),

          const SizedBox(height: 6),

          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Align(
                alignment: Alignment.topLeft,
                child: Container(
                  height: 7,
                  width: 24,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 4),

          Expanded(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),

          const SizedBox(height: 4),

          Container(
            height: 10,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ],
      ),
    );
  }
}
