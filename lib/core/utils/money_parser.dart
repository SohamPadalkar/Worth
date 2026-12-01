class MoneyParser {
  MoneyParser._();

  static int? parsePaise(String input, {bool allowNegative = false}) {
    final value = input.trim();

    if (value.isEmpty) return null;

    if (!RegExp(r'^-?\d{1,10}(\.\d{1,2})?$').hasMatch(value)) {
      return null;
    }

    final negative = value.startsWith('-');

    if (negative && !allowNegative) {
      return null;
    }

    final unsigned = negative ? value.substring(1) : value;

    final parts = unsigned.split('.');

    final rupees = int.parse(parts[0]);

    final paise = parts.length == 2 ? int.parse(parts[1].padRight(2, '0')) : 0;

    final amount = rupees * 100 + paise;

    return negative ? -amount : amount;
  }
}
