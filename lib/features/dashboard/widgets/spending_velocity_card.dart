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

enum CashFlowMode { expenses, income, compare }

class SpendingVelocityCard extends StatefulWidget {
  const SpendingVelocityCard({super.key, required this.analytics});

  final MonthlyAnalytics analytics;

  @override
  State<SpendingVelocityCard> createState() => _SpendingVelocityCardState();
}

class _SpendingVelocityCardState extends State<SpendingVelocityCard> {
  CashFlowMode _mode = CashFlowMode.expenses;

  MonthlyAnalytics get analytics => widget.analytics;

  bool get _showExpenses => _mode != CashFlowMode.income;

  bool get _showIncome => _mode != CashFlowMode.expenses;

  Color get _expenseColor => AppColors.expense;

  Color get _incomeColor => Theme.of(context).brightness == Brightness.dark
      ? AppColors.income
      : AppColors.forest;

  Color get _netColor =>
      analytics.netCashFlowPaise >= 0 ? _incomeColor : _expenseColor;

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
          // Header
          Row(
            children: [
              Expanded(child: Text('Cash flow', style: AppTypography.subtitle)),
              Text(
                DateFormat('MMM yyyy').format(analytics.month),
                style: AppTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Segmented control
          _buildModeSelector(),

          const SizedBox(height: 24),

          // Dynamic amount
          _buildOverview(),

          const SizedBox(height: 28),

          // Cash flow graph
          SizedBox(height: 190, child: _buildChart()),

          const SizedBox(height: 12),

          // Chart legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_showExpenses) _legendItem('Expenses', _expenseColor),

              if (_showExpenses && _showIncome) const SizedBox(width: 24),

              if (_showIncome) _legendItem('Income', _incomeColor),
            ],
          ),

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 16),

          // Dynamic financial metrics
          _buildMetrics(),
        ],
      ),
    );
  }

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
    final colors = Theme.of(context).colorScheme;
    final selected = _mode == mode;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _changeMode(mode),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected
                  ? colors.onSurface.withValues(alpha: 0.10)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected
                    ? colors.onSurface.withValues(alpha: 0.08)
                    : Colors.transparent,
              ),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? colors.onSurface : colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverview() {
    final colors = Theme.of(context).colorScheme;

    if (_mode == CashFlowMode.compare) {
      return Row(
        children: [
          Expanded(
            child: _metric(
              'Total income',
              CurrencyFormatter.format(analytics.incomePaise),
              color: _incomeColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _metric(
              'Total expenses',
              CurrencyFormatter.format(analytics.expensePaise),
              color: _expenseColor,
            ),
          ),
        ],
      );
    }

    final isIncome = _mode == CashFlowMode.income;

    final amount = isIncome ? analytics.incomePaise : analytics.expensePaise;

    final accent = isIncome ? _incomeColor : _expenseColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isIncome ? 'TOTAL RECEIVED' : 'TOTAL SPENT',
          style: AppTypography.label.copyWith(color: colors.onSurfaceVariant),
        ),

        const SizedBox(height: 8),

        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            CurrencyFormatter.format(amount),
            style: AppTypography.heading.copyWith(color: accent),
          ),
        ),

        const SizedBox(height: 6),

        Text(
          'This month',
          style: AppTypography.caption.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }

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

    // Scale according to the currently visible data.
    final visibleMaximum = switch (_mode) {
      CashFlowMode.expenses => analytics.expensePaise,
      CashFlowMode.income => analytics.incomePaise,
      CashFlowMode.compare => math.max(
        analytics.expensePaise,
        analytics.incomePaise,
      ),
    };

    final maxY = math.max(100.0, visibleMaximum / 100 * 1.25);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: analytics.daysInMonth.toDouble(),
        minY: 0,
        maxY: maxY,

        borderData: FlBorderData(show: false),

        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (_) => FlLine(
            color: colors.onSurfaceVariant.withValues(alpha: 0.15),
            strokeWidth: 1,
            dashArray: [4, 5],
          ),
        ),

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
              interval: maxY / 4,
              getTitlesWidget: (value, meta) {
                return Text(
                  '\u20B9${NumberFormat.compact(locale: 'en_IN').format(value)}',
                  style: TextStyle(
                    fontSize: 10,
                    color: colors.onSurfaceVariant,
                  ),
                );
              },
            ),
          ),

          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final day = value.toInt();

                if (day != 1 && day != 15 && day != analytics.daysInMonth) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    '$day',
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // Today's marker
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: analytics.elapsedDays.toDouble(),
              color: colors.onSurfaceVariant.withValues(alpha: 0.35),
              strokeWidth: 1,
              dashArray: [4, 5],
            ),
          ],
        ),

        // Visible graph series
        lineBarsData: [
          if (_showExpenses) _buildLine(expenseSpots, _expenseColor),

          if (_showIncome) _buildLine(incomeSpots, _incomeColor),
        ],

        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final isIncome =
                    _mode == CashFlowMode.income ||
                    (_mode == CashFlowMode.compare && spot.barIndex == 1);

                final color = isIncome ? _incomeColor : _expenseColor;

                final label = isIncome ? 'Income' : 'Expenses';

                return LineTooltipItem(
                  '$label\n'
                  '${CurrencyFormatter.format((spot.y * 100).round())}',
                  TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  LineChartBarData _buildLine(List<FlSpot> spots, Color color) {
    final colors = Theme.of(context).colorScheme;

    return LineChartBarData(
      spots: spots,
      isCurved: false,
      color: color,
      barWidth: 2.5,
      isStrokeCapRound: true,

      dotData: FlDotData(
        show: true,
        checkToShowDot: (spot, barData) {
          return spot.x == analytics.elapsedDays.toDouble();
        },
        getDotPainter: (spot, percent, barData, index) {
          return FlDotCirclePainter(
            radius: 4,
            color: color,
            strokeWidth: 2,
            strokeColor: colors.surface,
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

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildMetrics() {
    final colors = Theme.of(context).colorScheme;

    switch (_mode) {
      case CashFlowMode.expenses:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _metric(
                    'Daily average',
                    CurrencyFormatter.format(
                      analytics.averageDailyExpensePaise,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _metric(
                    'Projected month-end',
                    CurrencyFormatter.format(
                      analytics.projectedMonthlyExpensePaise,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              analytics.elapsedDays < 7
                  ? 'Early-month estimate. Your spending '
                        'pattern may change significantly.'
                  : 'Estimated from your current '
                        'daily spending average.',
              style: AppTypography.caption.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        );

      case CashFlowMode.income:
        return Row(
          children: [
            Expanded(
              child: _metric(
                'Income received',
                CurrencyFormatter.format(analytics.incomePaise),
                color: _incomeColor,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _metric(
                'Income transactions',
                '${analytics.incomeTransactionCount}',
              ),
            ),
          ],
        );

      case CashFlowMode.compare:
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _metric(
                    'Net cash flow',
                    '${analytics.netCashFlowPaise > 0 ? "+" : ""}'
                        '${CurrencyFormatter.format(analytics.netCashFlowPaise)}',
                    color: _netColor,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _metric(
                    'Savings rate',
                    analytics.savingsRate == null
                        ? 'N/A'
                        : '${analytics.savingsRate!.toStringAsFixed(1)}%',
                    color: _netColor,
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

  Widget _buildCashFlowInsight() {
    final net = analytics.netCashFlowPaise;

    final noActivity =
        analytics.incomePaise == 0 && analytics.expensePaise == 0;

    final color = noActivity
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : _netColor;

    final message = noActivity
        ? 'Record transactions to understand your cash flow.'
        : net > 0
        ? "You've received more than you've spent "
              'this month.'
        : net < 0
        ? 'Your expenses exceed your recorded '
              'income this month.'
        : 'Your income and expenses are equal '
              'this month.';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(
            noActivity
                ? Icons.insights_outlined
                : net > 0
                ? Icons.trending_up_rounded
                : net < 0
                ? Icons.trending_down_rounded
                : Icons.balance_rounded,
            color: color,
            size: 22,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              message,
              style: AppTypography.caption.copyWith(color: color, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 8),

        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: AppTypography.title.copyWith(color: color)),
        ),
      ],
    );
  }
}
