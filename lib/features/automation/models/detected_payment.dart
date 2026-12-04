enum DetectedPaymentDirection { expense, income, refund }

class DetectedPayment {
  const DetectedPayment({
    required this.id,
    required this.amountPaise,
    required this.direction,
    required this.sourcePackage,
    required this.occurredAt,
    required this.detectedAt,
  });

  final String id;
  final int amountPaise;
  final DetectedPaymentDirection direction;
  final String sourcePackage;
  final DateTime occurredAt;
  final DateTime detectedAt;

  bool get isExpense => direction == DetectedPaymentDirection.expense;

  bool get isIncome => direction == DetectedPaymentDirection.income;

  bool get isRefund => direction == DetectedPaymentDirection.refund;

  double get amount => amountPaise / 100;

  String get title => switch (direction) {
    DetectedPaymentDirection.expense => 'Detected payment',
    DetectedPaymentDirection.income => 'Money received',
    DetectedPaymentDirection.refund => 'Refund received',
  };

  factory DetectedPayment.fromMap(Map<String, dynamic> map) {
    final direction = switch (map['direction']) {
      'EXPENSE' => DetectedPaymentDirection.expense,
      'INCOME' => DetectedPaymentDirection.income,
      'REFUND' => DetectedPaymentDirection.refund,
      _ => throw const FormatException('Unknown payment direction'),
    };

    final amountPaise = map['amountPaise'] as int;

    if (amountPaise <= 0) {
      throw const FormatException('Invalid payment amount');
    }

    return DetectedPayment(
      id: map['id'] as String,
      amountPaise: amountPaise,
      direction: direction,
      sourcePackage: map['sourcePackage'] as String,
      occurredAt: DateTime.fromMillisecondsSinceEpoch(map['occurredAt'] as int),
      detectedAt: DateTime.fromMillisecondsSinceEpoch(map['detectedAt'] as int),
    );
  }
}
