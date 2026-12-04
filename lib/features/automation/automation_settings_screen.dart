import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/glass_container.dart';

import 'providers/automation_provider.dart';

class AutomationSettingsScreen extends ConsumerStatefulWidget {
  const AutomationSettingsScreen({super.key});

  @override
  ConsumerState<AutomationSettingsScreen> createState() =>
      _AutomationSettingsScreenState();
}

class _AutomationSettingsScreenState
    extends ConsumerState<AutomationSettingsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(automationProvider.notifier).refresh();
    }
  }

  Future<void> _openSettings() async {
    try {
      await ref.read(automationProvider.notifier).openPermissionSettings();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open notification settings.')),
      );
    }
  }

  Future<void> _toggleDetection(bool enabled, AutomationStatus status) async {
    if (enabled && !status.hasPermission) {
      await _openSettings();
      return;
    }

    if (enabled) {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Enable universal detection?'),
          content: const Text(
            'Worth will inspect incoming notification text '
            'from applications on your device to identify '
            'possible financial transactions.\n\n'
            'Processing happens entirely on your device. '
            'Unrelated notifications are discarded and raw '
            'notification text is not retained or uploaded.\n\n'
            'Detected payments will require your review '
            'before being added to your financial records.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Enable detection'),
            ),
          ],
        ),
      );

      if (accepted != true || !mounted) return;
    }

    await ref.read(automationProvider.notifier).setEnabled(enabled);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    final automation = ref.watch(automationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Automation'),
        actions: [
          IconButton(
            tooltip: 'Refresh status',
            onPressed: () {
              ref.read(automationProvider.notifier).refresh();
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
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
                      accent.withValues(alpha: 0.12),
                      accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: automation.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Unable to load automation status.'),
                    TextButton(
                      onPressed: () {
                        ref.read(automationProvider.notifier).refresh();
                      },
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
              data: (status) => ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  _heroCard(context, accent, status),

                  const SizedBox(height: 28),

                  _sectionLabel(context, 'PAYMENT DETECTION'),

                  const SizedBox(height: 12),

                  GlassContainer(
                    radius: 24,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: Icon(Icons.bolt_rounded, color: accent),
                          title: const Text('Automatic detection'),
                          subtitle: Text(
                            status.isSupported
                                ? 'Enable payment detection'
                                : 'Available on Android only',
                            style: AppTypography.caption,
                          ),
                          value: status.isEnabled && status.hasPermission,
                          onChanged: status.isSupported
                              ? (value) => _toggleDetection(value, status)
                              : null,
                        ),

                        const Divider(),

                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.shield_outlined, color: accent),
                          title: const Text('Notification access'),
                          subtitle: Text(
                            !status.isSupported
                                ? 'Not available'
                                : status.hasPermission
                                ? 'Permission granted'
                                : 'Permission required',
                            style: AppTypography.caption,
                          ),
                          trailing: Icon(
                            status.hasPermission
                                ? Icons.check_circle_rounded
                                : Icons.chevron_right_rounded,
                            color: status.hasPermission
                                ? accent
                                : colors.onSurfaceVariant,
                          ),
                          onTap: status.isSupported ? _openSettings : null,
                        ),

                        const Divider(),

                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.monitor_heart_outlined,
                            color: accent,
                          ),
                          title: const Text('Listener status'),
                          subtitle: Text(
                            status.isConnected
                                ? 'Connected to Android'
                                : 'Not connected',
                            style: AppTypography.caption,
                          ),
                          trailing: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: status.isConnected
                                  ? AppColors.income
                                  : AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  _sectionLabel(context, 'PAYMENT APP COMPATIBILITY'),

                  const SizedBox(height: 12),

                  _supportedApps(context, accent),

                  const SizedBox(height: 28),

                  _privacyCard(context, accent),

                  const SizedBox(height: 24),

                  Text(
                    'Payment extraction is under development. '
                    'Enabling detection currently activates '
                    'the listener only.',
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroCard(
    BuildContext context,
    Color accent,
    AutomationStatus status,
  ) {
    final colors = Theme.of(context).colorScheme;

    final String statusText;

    if (!status.isSupported) {
      statusText = 'Android only';
    } else if (!status.hasPermission) {
      statusText = 'Permission required';
    } else if (!status.isConnected) {
      statusText = 'Listener disconnected';
    } else if (status.isActive) {
      statusText = 'Listener enabled';
    } else {
      statusText = 'Ready to enable';
    }

    return GlassContainer(
      radius: 32,
      glowColor: accent,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(Icons.bolt_rounded, color: accent, size: 32),
          ),

          const SizedBox(height: 24),

          const Text(
            'Less effort.\nMore clarity.',
            style: AppTypography.heading,
          ),

          const SizedBox(height: 12),

          Text(
            'Spend naturally. Let Worth help you keep track.',
            style: AppTypography.body.copyWith(color: colors.onSurfaceVariant),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                ),

                const SizedBox(width: 8),

                Text(
                  statusText,
                  style: AppTypography.caption.copyWith(color: accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _supportedApps(BuildContext context, Color accent) {
    const apps = [
      'Google Pay',
      'PhonePe',
      'Paytm',
      'BHIM',
      'CRED',
      'Amazon Pay',
      'Banking applications',
      'Other payment applications',
      'Slice',
    ];

    return GlassContainer(
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Universal detection — example applications',
            style: AppTypography.caption.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 8),

          for (int i = 0; i < apps.length; i++) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: accent,
                  size: 20,
                ),
              ),
              title: Text(apps[i], style: AppTypography.body),
            ),

            if (i != apps.length - 1) const Divider(),
          ],
        ],
      ),
    );
  }

  Widget _privacyCard(BuildContext context, Color accent) {
    final colors = Theme.of(context).colorScheme;

    return GlassContainer(
      radius: 24,
      glowColor: accent,
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, color: accent),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Private by design.',
                  style: AppTypography.body.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Android notification access allows Worth '
                  'to receive notifications from other apps. '
                  'Worth uses on-device rules to identify '
                  'possible financial transactions across applications.\n\n'
                  'Unrelated notifications are discarded. '
                  'No raw notification content is retained or uploaded. '
                  'You can disable detection or revoke '
                  'notification access at any time.',
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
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
}
