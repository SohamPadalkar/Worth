import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/glass_container.dart';

import 'purchase_simulator_screen.dart';

class PurchaseSimulatorCard extends StatelessWidget {
  const PurchaseSimulatorCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.lavender : const Color(0xFF6750A4);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();

        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const PurchaseSimulatorScreen(),
          ),
        );
      },

      child: GlassContainer(
        radius: 28,
        glowColor: accent,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.calculate_outlined,
                    color: accent,
                    size: 26,
                  ),
                ),

                const SizedBox(width: 14),

                const Expanded(
                  child: Text(
                    'Purchase simulator',
                    style: AppTypography.subtitle,
                  ),
                ),

                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text(
              'What if you bought it?',
              style: AppTypography.title.copyWith(color: accent),
            ),

            const SizedBox(height: 10),

            Text(
              'See how a purchase would affect your '
              'budget, savings and daily spending '
              'before you commit.',
              style: AppTypography.body.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Text(
                  'Simulate a purchase',
                  style: AppTypography.body.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(width: 8),

                Icon(Icons.arrow_forward_rounded, color: accent, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
