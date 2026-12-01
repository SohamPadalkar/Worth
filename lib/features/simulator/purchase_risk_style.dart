import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'purchase_simulation.dart';

extension PurchaseRiskStyle on PurchaseRisk {
  String get title {
    switch (this) {
      case PurchaseRisk.withinLimits:
        return 'Within your recorded limits';

      case PurchaseRisk.caution:
        return 'Consider the impact';

      case PurchaseRisk.budgetExceeded:
        return 'Exceeds monthly budget';

      case PurchaseRisk.savingsAtRisk:
        return 'Reserved savings at risk';

      case PurchaseRisk.insufficientFunds:
        return 'Insufficient liquid funds';
    }
  }

  IconData get icon {
    switch (this) {
      case PurchaseRisk.withinLimits:
        return Icons.check_circle_outline_rounded;

      case PurchaseRisk.caution:
        return Icons.info_outline_rounded;

      case PurchaseRisk.budgetExceeded:
        return Icons.trending_up_rounded;

      case PurchaseRisk.savingsAtRisk:
        return Icons.shield_outlined;

      case PurchaseRisk.insufficientFunds:
        return Icons.warning_amber_rounded;
    }
  }

  Color accent(BuildContext context) {
    switch (this) {
      case PurchaseRisk.withinLimits:
        return Theme.of(context).brightness == Brightness.dark
            ? AppColors.mint
            : AppColors.forest;

      case PurchaseRisk.caution:
        return Theme.of(context).brightness == Brightness.dark
            ? AppColors.warning
            : const Color(0xFF926200);

      case PurchaseRisk.budgetExceeded:
      case PurchaseRisk.savingsAtRisk:
      case PurchaseRisk.insufficientFunds:
        return Theme.of(context).brightness == Brightness.dark
            ? AppColors.expense
            : Theme.of(context).colorScheme.error;
    }
  }

  String description(PurchaseSimulation simulation) {
    switch (this) {
      case PurchaseRisk.withinLimits:
        return 'This purchase fits within your recorded '
            'budget and unreserved liquid funds.';

      case PurchaseRisk.caution:
        if (!simulation.hasBudget) {
          return 'You have not set a monthly budget. '
              'Worth cannot fully assess the impact '
              'on your spending plan.';
        }

        return 'This purchase uses a significant portion '
            'of your remaining spending allowance. '
            'Consider your upcoming expenses.';

      case PurchaseRisk.budgetExceeded:
        return 'This purchase would exceed your '
            'remaining monthly budget.';

      case PurchaseRisk.savingsAtRisk:
        return 'Your remaining liquid funds would not '
            'fully cover your reserved savings.';

      case PurchaseRisk.insufficientFunds:
        return 'The purchase costs more than your '
            'recorded liquid balance.';
    }
  }
}
