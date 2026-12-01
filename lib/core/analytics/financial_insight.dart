import '../utils/currency_formatter.dart';
import 'monthly_analytics.dart';

enum InsightType { positive, warning, neutral }

class FinancialInsight {
  const FinancialInsight({
    required this.title,
    required this.description,
    required this.type,
  });

  final String title;
  final String description;
  final InsightType type;
}

class InsightEngine {
  InsightEngine._();

  static List<FinancialInsight> generate(MonthlyAnalytics analytics) {
    final insights = <FinancialInsight>[];

    if (analytics.transactionCount == 0) {
      return const [
        FinancialInsight(
          title: 'Your financial journey starts here',
          description:
              'Record your income and expenses to unlock '
              'personalized spending insights.',
          type: InsightType.neutral,
        ),
      ];
    }

    final top = analytics.topCategory;
    final net = analytics.netCashFlowPaise;
    final change = analytics.spendingChangePercentage;

    // Spending concentration.
    if (top != null &&
        top.percentage >= 40 &&
        analytics.expenseTransactionCount >= 5) {
      insights.add(
        FinancialInsight(
          title: 'Your biggest spending category',
          description:
              '${top.percentage.toStringAsFixed(0)}% of '
              'your expenses went towards ${top.name}. '
              "You've spent "
              '${CurrencyFormatter.format(top.amountPaise)} '
              'in this category this month.',
          type: InsightType.neutral,
        ),
      );
    }

    // Cash flow.
    if (analytics.incomePaise > 0) {
      if (net > 0) {
        insights.add(
          FinancialInsight(
            title: 'Positive cash flow',
            description:
                "You've received "
                '${CurrencyFormatter.format(net)} '
                'more than you have spent this month.',
            type: InsightType.positive,
          ),
        );
      } else if (net < 0) {
        insights.add(
          FinancialInsight(
            title: 'Expenses exceed recorded income',
            description:
                'Your spending is '
                '${CurrencyFormatter.format(net.abs())} '
                'higher than your recorded income this '
                'month. Review your upcoming expenses.',
            type: InsightType.warning,
          ),
        );
      }
    } else if (analytics.expensePaise > 0) {
      insights.add(
        const FinancialInsight(
          title: 'Complete your financial picture',
          description:
              "You've recorded expenses but no income "
              'this month. Add any income you have '
              'received to understand your cash flow.',
          type: InsightType.neutral,
        ),
      );
    }

    // Month-over-month spending trends.
    if (analytics.elapsedDays >= 7 && change != null && change.abs() >= 10) {
      insights.add(
        FinancialInsight(
          title: change > 0
              ? 'Spending is increasing'
              : 'Spending is slowing down',
          description:
              'Your recorded expenses are '
              '${change.abs().toStringAsFixed(1)}% '
              '${change > 0 ? "higher" : "lower"} than '
              'the comparable period last month.',
          type: change > 0 ? InsightType.warning : InsightType.positive,
        ),
      );
    }

    if (insights.isEmpty) {
      insights.add(
        const FinancialInsight(
          title: 'Every rupee tells a story',
          description:
              'Keep recording your transactions. Worth '
              'will help you understand your spending '
              'patterns as your history grows.',
          type: InsightType.neutral,
        ),
      );
    }

    // Prioritize warnings over positive and neutral insights.
    int priority(InsightType type) => switch (type) {
      InsightType.warning => 0,
      InsightType.positive => 1,
      InsightType.neutral => 2,
    };

    insights.sort((a, b) => priority(a.type).compareTo(priority(b.type)));

    return List.unmodifiable(insights);
  }
}
