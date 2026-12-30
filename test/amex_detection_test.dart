import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_credit_card/src/utils/helpers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('detects amex by its 34 and 37 prefixes', () {
    for (final String number in <String>[
      '34',
      '37',
      '3400 0000 0000 009',
      '3782 8224 6310 005',
    ]) {
      expect(detectCCType(number), CardType.americanExpress, reason: number);
    }
  });

  test('does not detect other cards starting with 3 as amex', () {
    for (final String number in <String>[
      '3',
      '3056 9309 0259 04', // Diners Club
      '33',
      '3530 1113 3330 0000', // JCB
      '3600 0000 0000 08', // Diners Club
      '38',
    ]) {
      expect(detectCCType(number), CardType.otherBrand, reason: number);
    }
  });
}
