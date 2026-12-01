import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/glass_container.dart';

class Omnibox extends StatelessWidget {
  const Omnibox({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primary = isDark ? AppColors.mint : AppColors.forest;

    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Semantics(
      button: true,
      label: 'Add a transaction',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: GlassContainer(
          radius: 999,
          opacity: 0.85,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: primary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'What did you spend today?',
                  style: AppTypography.body.copyWith(color: secondary),
                ),
              ),
              Icon(Icons.add_rounded, color: primary, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}
