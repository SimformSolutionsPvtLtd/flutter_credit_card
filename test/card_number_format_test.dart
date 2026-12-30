import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_credit_card/src/utils/helpers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const Map<String, CardType> numbers = <String, CardType>{
    // The visible digits are the last ones, so the type is unknown.
    '**** 4242': CardType.otherBrand,
    '**** **** **** 4242': CardType.otherBrand,
    'XXXX XXXX XXXX 4242': CardType.otherBrand,
    '\u2022\u2022\u2022\u2022 4242': CardType.otherBrand,
    '4111 **** **** 1111': CardType.visa,
    '411111******1111': CardType.visa,
    '4111-1111-1111-1111': CardType.visa,
    '4111 1111 1111 1111': CardType.visa,
    ' 4111111111111111 ': CardType.visa,
    '6521-5000-0000-0000': CardType.rupay,
    // Too long to parse as an integer.
    '41111111111111111111111111': CardType.visa,
    'abc': CardType.otherBrand,
    '-': CardType.otherBrand,
    ' ': CardType.otherBrand,
    '': CardType.otherBrand,
  };

  numbers.forEach((String number, CardType expected) {
    test('detects $expected for "$number"', () {
      expect(detectCCType(number), expected);
    });

    testWidgets('CreditCardWidget does not throw for "$number"', (
      WidgetTester tester,
    ) async {
      CardType? brand;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CreditCardWidget(
              cardNumber: number,
              expiryDate: '',
              cardHolderName: '',
              cvvCode: '',
              showBackView: false,
              onCreditCardWidgetChange: (CreditCardBrand value) =>
                  brand = value.brandName,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(brand, expected);
    });
  });
}
