import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/glass_container.dart';

import '../automation/automation_settings_screen.dart';

import 'backup_screen.dart';
import 'app_info_provider.dart';
import 'theme_selector.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    final appInfo = ref.watch(appInfoProvider);

    final version = appInfo.when(
      data: (info) => '${info.version} (${info.buildNumber})',
      loading: () => 'Loading...',
      error: (_, _) => 'Unavailable',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),

      body: Stack(
        children: [
          Positioned(
            top: -160,
            right: -120,
            child: IgnorePointer(
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accent.withValues(alpha: 0.10),
                      accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                const Text('Make Worth yours.', style: AppTypography.heading),

                const SizedBox(height: 8),

                Text(
                  'Your money. Your preferences.',
                  style: AppTypography.body.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 28),

                _brandCard(context, accent, version),

                const SizedBox(height: 28),

                // APPEARANCE
                _sectionLabel(context, 'APPEARANCE'),

                const SizedBox(height: 12),

                const ThemeSelector(),

                const SizedBox(height: 28),

                // PREFERENCES
                _sectionLabel(context, 'PREFERENCES'),

                const SizedBox(height: 12),

                GlassContainer(
                  radius: 24,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _settingTile(
                        context,
                        icon: Icons.currency_rupee_rounded,
                        title: 'Currency',
                        subtitle: 'Indian Rupee (INR)',
                        accent: accent,
                        trailing: const Text('INR'),
                      ),

                      const Divider(),

                      _settingTile(
                        context,
                        icon: Icons.calendar_month_outlined,
                        title: 'Budget cycle',
                        subtitle: 'First to last day of each month',
                        accent: accent,
                      ),

                      const Divider(),

                      _settingTile(
                        context,
                        icon: Icons.language_rounded,
                        title: 'Language',
                        subtitle: 'English',
                        accent: accent,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // AUTOMATION
                _sectionLabel(context, 'AUTOMATION'),

                const SizedBox(height: 12),

                GlassContainer(
                  radius: 24,
                  padding: const EdgeInsets.all(16),
                  child: _settingTile(
                    context,
                    icon: Icons.bolt_rounded,
                    title: 'Automatic detection',
                    subtitle: 'Payment detection and permissions',
                    accent: accent,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AutomationSettingsScreen(),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 28),

                // DATA & PRIVACY
                _sectionLabel(context, 'DATA & PRIVACY'),

                const SizedBox(height: 12),

                GlassContainer(
                  radius: 24,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _settingTile(
                        context,
                        icon: Icons.storage_rounded,
                        title: 'Local storage',
                        subtitle: 'Financial data stored on-device',
                        accent: accent,
                        onTap: () => _showInformation(
                          context,
                          title: 'Local storage',
                          description:
                              'Worth stores your accounts, '
                              'transactions, budgets and '
                              'savings goals in a local '
                              'SQLite database.\n\n'
                              'You do not need an account '
                              'or internet connection to '
                              'use the core application.\n\n'
                              'Uninstalling the app or '
                              'clearing its data may '
                              'permanently remove your '
                              'financial records.',
                        ),
                      ),

                      const Divider(),

                      _settingTile(
                        context,
                        icon: Icons.shield_outlined,
                        title: 'Privacy',
                        subtitle: 'Understand how your data is used',
                        accent: accent,
                        onTap: () => _showInformation(
                          context,
                          title: 'Privacy',
                          description:
                              'Worth is designed to be '
                              'local-first.\n\n'
                              'Core financial calculations, '
                              'insights and natural-language '
                              'transaction parsing happen '
                              'on your device.\n\n'
                              'No mandatory account, '
                              'cloud sync or AI API key '
                              'is required.\n\n'
                              'Automatic payment detection '
                              'is optional and requires '
                              'explicit Android notification '
                              'access. Worth filters for '
                              'eligible payment applications '
                              'on your device.\n\n'
                              'You can disable automatic '
                              'detection or revoke notification '
                              'access at any time.\n\n'
                              'Local storage does not mean '
                              'the database is separately '
                              'encrypted. Keep your device '
                              'protected with a screen lock.',
                        ),
                      ),

                      const Divider(),

                      _settingTile(
                        context,
                        icon: Icons.backup_outlined,
                        title: 'Backup & restore',
                        subtitle: 'Export and recover your financial data',
                        accent: accent,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const BackupScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // ABOUT
                _sectionLabel(context, 'ABOUT'),

                const SizedBox(height: 12),

                GlassContainer(
                  radius: 24,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _settingTile(
                        context,
                        icon: Icons.info_outline_rounded,
                        title: 'About Worth',
                        subtitle: 'A more intentional financial life',
                        accent: accent,
                        onTap: () => _showInformation(
                          context,
                          title: 'About Worth',
                          description:
                              'Worth is a personal finance '
                              'companion designed to help '
                              'you understand your money '
                              'and spend intentionally.\n\n'
                              'Track expenses, plan budgets, '
                              'build savings goals and '
                              'understand the impact of '
                              'your financial decisions.\n\n'
                              'Worth provides estimates '
                              'based on recorded data. '
                              'It does not provide '
                              'professional financial advice.\n\n'
                              'Version $version',
                        ),
                      ),

                      const Divider(),

                      _settingTile(
                        context,
                        icon: Icons.code_rounded,
                        title: 'Open-source licenses',
                        subtitle: 'Libraries that make Worth possible',
                        accent: accent,
                        onTap: () {
                          showLicensePage(
                            context: context,
                            applicationName: 'Worth',
                            applicationVersion: version,
                          );
                        },
                      ),

                      const Divider(),

                      _settingTile(
                        context,
                        icon: Icons.new_releases_outlined,
                        title: 'App version',
                        subtitle: version,
                        accent: accent,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // FOOTER
                Center(
                  child: Column(
                    children: [
                      Text(
                        'worth.',
                        style: AppTypography.heading.copyWith(
                          color: colors.onSurface.withValues(alpha: 0.2),
                          letterSpacing: -2,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Built for a more intentional life.',
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        'Designed to be yours.',
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _brandCard(BuildContext context, Color accent, String version) {
    final colors = Theme.of(context).colorScheme;

    return GlassContainer(
      radius: 32,
      glowColor: accent,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'w.',
              style: AppTypography.heading.copyWith(
                color: accent,
                fontSize: 36,
                letterSpacing: -3,
              ),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'worth.',
            style: AppTypography.balance.copyWith(color: accent, fontSize: 40),
          ),

          const SizedBox(height: 8),

          Text(
            'Make every rupee count.',
            style: AppTypography.body.copyWith(color: colors.onSurfaceVariant),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Version $version',
              style: AppTypography.caption.copyWith(color: accent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: AppTypography.label.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _settingTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accent,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),

      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: accent, size: 21),
      ),

      title: Text(
        title,
        style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
      ),

      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          subtitle,
          style: AppTypography.caption.copyWith(color: colors.onSurfaceVariant),
        ),
      ),

      trailing:
          trailing ??
          (onTap != null
              ? Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                )
              : null),

      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap();
            },
    );
  }

  Future<void> _showInformation(
    BuildContext context, {
    required String title,
    required String description,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),

        content: SingleChildScrollView(
          child: Text(description, style: AppTypography.body),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
