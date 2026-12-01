import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/omnibox/omnibox.dart';
import '../shared/widgets/glass_navigation.dart';
import '../features/transactions/add_transaction_sheet.dart';
import '../features/omnibox/smart_capture_sheet.dart';
import '../features/omnibox/transaction_draft.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  Future<void> _openSmartCapture(BuildContext context) async {
    final draft = await showModalBottomSheet<TransactionDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => const SmartCaptureSheet(),
    );

    if (draft == null || !context.mounted) {
      return;
    }

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => AddTransactionSheet(
        draft: draft.originalText.trim().isEmpty ? null : draft,
      ),
    );

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Transaction recorded.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Omnibox(onTap: () => _openSmartCapture(context)),

            const SizedBox(height: 10),
            GlassNavigation(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: (index) {
                navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
