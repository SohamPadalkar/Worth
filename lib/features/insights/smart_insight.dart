enum SmartInsightSeverity { critical, warning, positive, neutral }

enum SmartInsightCategory { budget, spending, savings, cashFlow, onboarding }

enum SmartInsightAction { openPlan, openActivity, openGoals, openWallet, none }

class SmartInsight {
  const SmartInsight({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.category,
    this.action = SmartInsightAction.none,
    this.actionLabel,
  });

  final String id;
  final String title;
  final String description;

  final SmartInsightSeverity severity;
  final SmartInsightCategory category;

  final SmartInsightAction action;
  final String? actionLabel;

  bool get needsAttention =>
      severity == SmartInsightSeverity.critical ||
      severity == SmartInsightSeverity.warning;

  bool get isPositive => severity == SmartInsightSeverity.positive;
}
