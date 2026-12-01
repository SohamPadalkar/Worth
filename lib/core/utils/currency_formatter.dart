import 'package:intl/intl.dart';

abstract final class CurrencyFormatter {
  static final _formatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '\u20B9',
    decimalDigits: 2,
  );

  static final _compactFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '\u20B9',
    decimalDigits: 0,
  );

  static String format(int paise) {
    return _formatter.format(paise / 100);
  }

  static String wholeRupees(int paise) {
    return _compactFormatter.format(paise / 100);
  }
}
