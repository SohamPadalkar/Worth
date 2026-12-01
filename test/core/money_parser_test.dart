import 'package:flutter_test/flutter_test.dart';

import 'package:worth/core/utils/money_parser.dart';

void main() {
  group('MoneyParser', () {
    test('Parses whole rupees', () {
      expect(MoneyParser.parsePaise('100'), 10000);
    });

    test('Parses decimal rupees', () {
      expect(MoneyParser.parsePaise('99.99'), 9999);
    });

    test('Parses one decimal digit', () {
      expect(MoneyParser.parsePaise('12.5'), 1250);
    });

    test('Preserves one paise', () {
      expect(MoneyParser.parsePaise('0.01'), 1);
    });

    test('Handles surrounding whitespace', () {
      expect(MoneyParser.parsePaise(' 100 '), 10000);
    });

    test('Rejects excessive decimal precision', () {
      expect(MoneyParser.parsePaise('10.999'), isNull);
    });

    test('Rejects invalid text', () {
      expect(MoneyParser.parsePaise('hello'), isNull);
    });

    test('Rejects empty input', () {
      expect(MoneyParser.parsePaise(''), isNull);
    });

    test('Rejects negative amounts by default', () {
      expect(MoneyParser.parsePaise('-100'), isNull);
    });

    test('Allows negative opening balances', () {
      expect(MoneyParser.parsePaise('-100.50', allowNegative: true), -10050);
    });

    test('Preserves zero', () {
      expect(MoneyParser.parsePaise('0'), 0);
    });

    test('Handles large amounts precisely', () {
      expect(MoneyParser.parsePaise('9999999999.99'), 999999999999);
    });
  });
}
