import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/backup_service.dart';
import '../../core/services/file_export_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/glass_container.dart';

import 'backup_providers.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  String _status = '';

  Future<void> _run(String status, Future<void> Function() action) async {
    if (_busy) return;

    setState(() {
      _busy = true;
      _status = status;
    });

    try {
      await action();
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        error is FormatException
            ? error.message
            : 'Operation failed. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _status = '';
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _createBackup() async {
    await _run('Preparing your backup...', () async {
      final content = await ref.read(backupServiceProvider).createBackup();

      if (!mounted) return;

      await FileExportService.shareBackup(content);
    });
  }

  Future<void> _exportCsv() async {
    await _run('Preparing transaction export...', () async {
      final content = await ref
          .read(csvExportServiceProvider)
          .exportTransactions();

      if (!mounted) return;

      await FileExportService.shareCsv(content);
    });
  }

  Future<void> _restoreBackup() async {
    await _run('Reading backup...', () async {
      final content = await FileExportService.pickBackup();

      if (content == null || !mounted) return;

      final service = ref.read(backupServiceProvider);

      final preview = service.inspectBackup(content);

      final confirmed = await _confirmRestore(preview);

      if (confirmed != true || !mounted) return;

      setState(() {
        _status = 'Restoring financial records...';
      });

      await service.restoreBackup(content);

      if (!mounted) return;

      HapticFeedback.mediumImpact();

      _showMessage('Backup restored successfully.');
    });
  }

  Future<bool?> _confirmRestore(BackupPreview preview) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore backup?'),

        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Backup created on '
                '${DateFormat('dd MMM yyyy, hh:mm a').format(preview.createdAt)}',
              ),

              const SizedBox(height: 20),

              _previewRow('Accounts', preview.accountCount),

              _previewRow('Transactions', preview.transactionCount),

              _previewRow('Budgets', preview.budgetCount),

              _previewRow('Savings goals', preview.goalCount),

              const SizedBox(height: 20),

              Text(
                'Restoring will replace all existing '
                'financial records on this device. '
                'This cannot be undone.\n\n'
                'Create a backup of your current data '
                'before proceeding.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),

          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Replace and restore'),
          ),
        ],
      ),
    );
  }

  Widget _previewRow(String label, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text('$count', style: AppTypography.subtitle),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Data & backup')),

        body: SafeArea(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Your data belongs to you.',
                style: AppTypography.heading,
              ),

              const SizedBox(height: 10),

              Text(
                'Keep your financial history safe '
                'and accessible.',
                style: AppTypography.body.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 28),

              GlassContainer(
                radius: 28,
                glowColor: accent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.shield_outlined, size: 42, color: accent),

                    const SizedBox(height: 16),

                    const Text(
                      'Complete ownership.',
                      style: AppTypography.title,
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Your financial records stay on '
                      'your device. Export them whenever '
                      'you want, without an account or '
                      'subscription.',
                      style: AppTypography.body.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              if (_busy) ...[
                GlassContainer(
                  child: Column(
                    children: [
                      const LinearProgressIndicator(),

                      const SizedBox(height: 16),

                      Text(_status),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],

              _actionCard(
                context,
                icon: Icons.backup_outlined,
                title: 'Create backup',
                description:
                    'Export accounts, transactions, '
                    'categories, budgets and savings goals.',
                format: 'JSON',
                accent: accent,
                onTap: _createBackup,
              ),

              const SizedBox(height: 16),

              _actionCard(
                context,
                icon: Icons.restore_rounded,
                title: 'Restore backup',
                description:
                    'Recover your financial records '
                    'from a previous Worth backup.',
                format: 'JSON',
                accent: AppColors.warning,
                onTap: _restoreBackup,
              ),

              const SizedBox(height: 16),

              _actionCard(
                context,
                icon: Icons.table_chart_outlined,
                title: 'Export transactions',
                description:
                    'Open your transaction history '
                    'in Excel or Google Sheets.',
                format: 'CSV',
                accent: accent,
                onTap: _exportCsv,
              ),

              const SizedBox(height: 28),

              GlassContainer(
                radius: 20,
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.warning,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        'Backup and CSV files are not '
                        'encrypted. They contain private '
                        'financial information. Store them '
                        'securely and only share them '
                        'with trusted recipients.',
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required String format,
    required Color accent,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: _busy
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap();
            },

      child: GlassContainer(
        radius: 24,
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
                    color: accent.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: accent),
                ),

                const SizedBox(width: 14),

                Expanded(child: Text(title, style: AppTypography.subtitle)),

                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),

            const SizedBox(height: 14),

            Text(
              description,
              style: AppTypography.body.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '.$format',
                style: AppTypography.label.copyWith(color: accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
