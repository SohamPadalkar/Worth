import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/analytics/monthly_analytics.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/glass_container.dart';
import '../../budgets/budget_pace.dart';
import '../../budgets/budget_pace_indicator.dart';

enum CashFlowMode { expenses, income, compare }

class SpendingVelocityCard extends StatefulWidget {
  const SpendingVelocityCard({
    super.key,
    required this.analytics,
    this.budgetPace,
  });

  final MonthlyAnalytics analytics;
  final BudgetPace? budgetPace;

  @override
  State<SpendingVelocityCard> createState() => _SpendingVelocityCardState();
}

class _SpendingVelocityCardState extends State<SpendingVelocityCard> {
  CashFlowMode _mode = CashFlowMode.expenses;

  MonthlyAnalytics get analytics => widget.analytics;

  BudgetPace? get budgetPace => widget.budgetPace;

  bool get _showExpenses =>
      _mode == CashFlowMode.expenses || _mode == CashFlowMode.compare;

  bool get _showIncome =>
      _mode == CashFlowMode.income || _mode == CashFlowMode.compare;

  bool get _showBudgetPace => _showExpenses && budgetPace != null;

  Color get _expenseColor => AppColors.expense;

  Color get _incomeColor => Theme.of(context).brightness == Brightness.dark
      ? AppColors.income
      : AppColors.forest;

  Color get _paceColor => Theme.of(context).brightness == Brightness.dark
      ? AppColors.mint
      : AppColors.forest;

  Color get _budgetLimitColor => Theme.of(context).brightness == Brightness.dark
      ? AppColors.lavender
      : const Color(0xFF6750A4);

  Color get _netColor =>
      analytics.netCashFlowPaise < 0 ? _expenseColor : _incomeColor;

  void _changeMode(CashFlowMode mode) {
    if (_mode == mode) return;

    HapticFeedback.selectionClick();

    setState(() {
      _mode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GlassContainer(
      radius: 28,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header.
          Row(
            children: [
              const Expanded(
                child: Text('Cash flow', style: AppTypography.subtitle),
              ),
              Text(
                DateFormat('MMM yyyy').format(analytics.month),
                style: AppTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Expenses / Income / Compare.
          _buildModeSelector(),

          const SizedBox(height: 24),

          // Financial overview.
          _buildOverview(),

          const SizedBox(height: 28),

          // Cash flow chart.
          SizedBox(height: 210, child: _buildChart()),

          const SizedBox(height: 20),

          _buildLegend(),

          const SizedBox(height: 20),

          Divider(color: colors.onSurface.withValues(alpha: 0.08)),

          const SizedBox(height: 16),

          _buildMetrics(),

          // Budget pace status.
          if (_showBudgetPace) ...[
            const SizedBox(height: 20),
            BudgetPaceIndicator(pace: budgetPace!),
          ],
        ],
      ),
    );
  }

  // --------------------------------------------------
  // MODE SELECTOR
  // --------------------------------------------------

  Widget _buildModeSelector() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.onSurface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _modeButton(CashFlowMode.expenses, 'Expenses'),
          _modeButton(CashFlowMode.income, 'Income'),
          _modeButton(CashFlowMode.compare, 'Compare'),
        ],
      ),
    );
  }

  Widget _modeButton(CashFlowMode mode, String label) {
    final selected = _mode == mode;
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _changeMode(mode),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              color: selected
                  ? colors.primary.withValues(alpha: 0.13)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected
                    ? colors.primary.withValues(alpha: 0.15)
                    : Colors.transparent,
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: selected ? colors.primary : colors.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // FINANCIAL OVERVIEW
  // --------------------------------------------------

  Widget _buildOverview() {
    final colors = Theme.of(context).colorScheme;

    if (_mode == CashFlowMode.compare) {
      return Row(
        children: [
          Expanded(
            child: _overviewAmount(
              label: 'TOTAL INCOME',
              amount: analytics.incomePaise,
              color: _incomeColor,
              compact: true,
            ),
          ),
          Container(
            width: 1,
            height: 48,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            color: colors.onSurface.withValues(alpha: 0.08),
          ),
          Expanded(
            child: _overviewAmount(
              label: 'TOTAL EXPENSES',
              amount: analytics.expensePaise,
              color: _expenseColor,
              compact: true,
            ),
          ),
        ],
      );
    }

    return _overviewAmount(
      label: _mode == CashFlowMode.expenses ? 'TOTAL SPENT' : 'TOTAL RECEIVED',
      amount: _mode == CashFlowMode.expenses
          ? analytics.expensePaise
          : analytics.incomePaise,
      color: _mode == CashFlowMode.expenses ? _expenseColor : _incomeColor,
    );
  }

  Widget _overviewAmount({
    required String label,
    required int amount,
    required Color color,
    bool compact = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.label.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            CurrencyFormatter.format(amount),
            style: (compact ? AppTypography.heading : AppTypography.balance)
                .copyWith(color: color),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // CASH FLOW CHART
  // --------------------------------------------------

  Widget _buildChart() {
    final colors = Theme.of(context).colorScheme;

    final expenseSpots = <FlSpot>[
      const FlSpot(0, 0),
      for (final day in analytics.dailySpending)
        FlSpot(day.day.toDouble(), day.cumulativePaise / 100),
    ];

    final incomeSpots = <FlSpot>[
      const FlSpot(0, 0),
      for (final day in analytics.dailySpending)
        FlSpot(day.day.toDouble(), day.cumulativeIncomePaise / 100),
    ];

    final visibleMaximum = switch (_mode) {
      CashFlowMode.expenses => analytics.expensePaise,
      CashFlowMode.income => analytics.incomePaise,
      CashFlowMode.compare => math.max(
        analytics.expensePaise,
        analytics.incomePaise,
      ),
    };

    double maxY = math.max(100.0, visibleMaximum / 100 * 1.25);

    if (_showBudgetPace) {
      maxY = math.max(maxY, budgetPace!.budgetPaise / 100 * 1.15);
    }

    final gridInterval = maxY / 4;

    // Keep metadata in the same order as chart lines.
    // This prevents incorrect tooltip labels.
    final lines = <LineChartBarData>[];
    final lineLabels = <String>[];
    final lineColors = <Color>[];

    void addLine(LineChartBarData line, String label, Color color) {
      lines.add(line);
      lineLabels.add(label);
      lineColors.add(color);
    }

    if (_showExpenses) {
      addLine(
        _buildActualLine(spots: expenseSpots, color: _expenseColor),
        'Expenses',
        _expenseColor,
      );
    }

    if (_showIncome) {
      addLine(
        _buildActualLine(spots: incomeSpots, color: _incomeColor),
        'Income',
        _incomeColor,
      );
    }

    if (_showBudgetPace) {
      // Generate a target for every calendar day,
      // allowing meaningful daily chart tooltips.
      addLine(
        LineChartBarData(
          spots: [
            for (int day = 0; day <= analytics.daysInMonth; day++)
              FlSpot(day.toDouble(), budgetPace!.idealSpendingOnDay(day) / 100),
          ],
          isCurved: false,
          color: _paceColor,
          barWidth: 1.5,
          dashArray: [6, 5],
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(show: false),
        ),
        'Ideal pace',
        _paceColor,
      );
    }

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: analytics.daysInMonth.toDouble(),
        minY: 0,
        maxY: maxY,

        // Horizontal grid.
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: gridInterval,
          getDrawingHorizontalLine: (value) => FlLine(
            color: colors.onSurface.withValues(alpha: 0.07),
            strokeWidth: 1,
            dashArray: [3, 5],
          ),
        ),

        borderData: FlBorderData(show: false),

        // Axis labels.
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),

          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),

          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              interval: gridInterval,
              getTitlesWidget: (value, meta) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    _compactCurrency(value),
                    textAlign: TextAlign.right,
                    style: AppTypography.caption.copyWith(
                      fontSize: 9,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),

          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final day = value.round();

                if (day != 1 && day != 15 && day != analytics.daysInMonth) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    '$day',
                    style: AppTypography.caption.copyWith(
                      fontSize: 10,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // Today marker and monthly budget limit.
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: analytics.elapsedDays.toDouble(),
              color: colors.onSurfaceVariant.withValues(alpha: 0.45),
              strokeWidth: 1,
              dashArray: [4, 5],
            ),
          ],

          horizontalLines: [
            if (_showBudgetPace)
              HorizontalLine(
                y: budgetPace!.budgetPaise / 100,
                color: _budgetLimitColor.withValues(alpha: 0.65),
                strokeWidth: 1,
                dashArray: [3, 5],
              ),
          ],
        ),

        lineBarsData: lines,

        // Interactive chart tooltips.
        lineTouchData: LineTouchData(
          enabled: true,
          handleBuiltInTouches: true,

          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => colors.surface,
            tooltipPadding: const EdgeInsets.all(12),
            tooltipMargin: 12,
            fitInsideHorizontally: true,
            fitInsideVertically: true,

            getTooltipItems: (spots) {
              return spots.map((spot) {
                final index = spot.barIndex;

                final label = lineLabels[index];
                final color = lineColors[index];

                final day = spot.x.round();

                final dateLabel = day == 0
                    ? 'Month start'
                    : DateFormat('dd MMM').format(
                        DateTime(
                          analytics.month.year,
                          analytics.month.month,
                          day,
                        ),
                      );

                final amount = CurrencyFormatter.format((spot.y * 100).round());

                return LineTooltipItem(
                  '$label \u00B7 $dateLabel\n$amount',
                  AppTypography.caption.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  LineChartBarData _buildActualLine({
    required List<FlSpot> spots,
    required Color color,
  }) {
    return LineChartBarData(
      spots: spots,
      isCurved: false,
      color: color,
      barWidth: 2.5,
      isStrokeCapRound: true,

      // Highlight only the latest recorded day.
      dotData: FlDotData(
        show: true,
        checkToShowDot: (spot, barData) {
          return spot.x == analytics.elapsedDays.toDouble();
        },
        getDotPainter: (spot, percentage, barData, index) {
          return FlDotCirclePainter(
            radius: 4.5,
            color: color,
            strokeWidth: 2,
            strokeColor: Theme.of(context).colorScheme.surface,
          );
        },
      ),

      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.13),
            color.withValues(alpha: 0.01),
          ],
        ),
      ),
    );
  }

  String _compactCurrency(double value) {
    if (value == 0) {
      return '\u20B90';
    }

    return NumberFormat.compactCurrency(
      locale: 'en_IN',
      symbol: '\u20B9',
      decimalDigits: 1,
    ).format(value);
  }

  // --------------------------------------------------
  // CHART LEGEND
  // --------------------------------------------------

  Widget _buildLegend() {
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: [
        if (_showExpenses) _legendItem('Expenses', _expenseColor),

        if (_showIncome) _legendItem('Income', _incomeColor),

        if (_showBudgetPace) ...[
          _legendItem('Ideal pace', _paceColor, dashed: true),
          _legendItem('Budget limit', _budgetLimitColor, dashed: true),
        ],

        _legendItem(
          'Today',
          Theme.of(context).colorScheme.onSurfaceVariant,
          dashed: true,
        ),
      ],
    );
  }

  Widget _legendItem(String label, Color color, {bool dashed = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dashed)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < 3; i++)
                Container(
                  width: 4,
                  height: 2,
                  margin: const EdgeInsets.only(right: 2),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          )
        else
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),

        const SizedBox(width: 6),

        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // FINANCIAL METRICS
  // --------------------------------------------------

  Widget _buildMetrics() {
    switch (_mode) {
      case CashFlowMode.expenses:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _metric(
                    label: 'Daily average',
                    value: CurrencyFormatter.format(
                      analytics.averageDailyExpensePaise,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _metric(
                    label: 'Projected month-end',
                    value: CurrencyFormatter.format(
                      analytics.projectedMonthlyExpensePaise,
                    ),
                    color: _expenseColor,
                  ),
                ),
              ],
            ),

            if (analytics.elapsedDays < 7 && analytics.expensePaise > 0) ...[
              const SizedBox(height: 16),
              Text(
                'Early-month projections may change '
                'significantly as more transactions '
                'are recorded.',
                style: AppTypography.caption.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],

            if (_showBudgetPace) ...[
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: _metric(
                      label: 'Monthly budget',
                      value: CurrencyFormatter.format(budgetPace!.budgetPaise),
                      color: _paceColor,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: _metric(
                      label: 'Budget used',
                      value:
                          '${budgetPace!.actualUsagePercentage.toStringAsFixed(1)}%',
                      color: budgetPace!.isOverBudget
                          ? _expenseColor
                          : _paceColor,
                    ),
                  ),
                ],
              ),
            ],
          ],
        );

      case CashFlowMode.income:
        return Row(
          children: [
            Expanded(
              child: _metric(
                label: 'Income received',
                value: CurrencyFormatter.format(analytics.incomePaise),
                color: _incomeColor,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: _metric(
                label: 'Income transactions',
                value: '${analytics.incomeTransactionCount}',
              ),
            ),
          ],
        );

      case CashFlowMode.compare:
        final net = analytics.netCashFlowPaise;
        final savingsRate = analytics.savingsRate;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _metric(
                    label: 'Net cash flow',
                    value:
                        '${net > 0 ? "+" : ""}'
                        '${CurrencyFormatter.format(net)}',
                    color: _netColor,
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: _metric(
                    label: 'Savings rate',
                    value: savingsRate == null
                        ? 'N/A'
                        : '${savingsRate.toStringAsFixed(1)}%',
                    color: savingsRate == null ? null : _netColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            _buildCashFlowInsight(),
          ],
        );
    }
  }

  Widget _metric({required String label, required String value, Color? color}) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(color: colors.onSurfaceVariant),
        ),

        const SizedBox(height: 8),

        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTypography.title.copyWith(
              color: color ?? colors.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCashFlowInsight() {
    final colors = Theme.of(context).colorScheme;

    final net = analytics.netCashFlowPaise;

    final String message;
    final Color color;
    final IconData icon;

    if (analytics.transactionCount == 0) {
      message =
          'Record income and expenses to understand '
          'your monthly cash flow.';

      color = colors.onSurfaceVariant;
      icon = Icons.info_outline;
    } else if (analytics.incomePaise == 0) {
      message =
          'No income has been recorded this month. '
          'Add any income received for a more complete '
          'financial picture.';

      color = colors.onSurfaceVariant;
      icon = Icons.info_outline;
    } else if (net > 0) {
      message =
          'You have received '
          '${CurrencyFormatter.format(net)} '
          'more than you have spent this month.';

      color = _incomeColor;
      icon = Icons.trending_up_rounded;
    } else if (net < 0) {
      message =
          'Your expenses exceed your recorded income '
          'by ${CurrencyFormatter.format(net.abs())}.';

      color = _expenseColor;
      icon = Icons.trending_down_rounded;
    } else {
      message =
          'Your recorded income and expenses are equal '
          'this month.';

      color = colors.onSurfaceVariant;
      icon = Icons.balance_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: color),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              message,
              style: AppTypography.caption.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
