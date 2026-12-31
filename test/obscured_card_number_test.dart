import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // The card number, and how it is shown without and with
  // obscureInitialCardNumber.
  const List<(String, String, String)> numbers = <(String, String, String)>[
    ('4111111111111111', '4111 ******** 1111', '************ 1111'),
    ('4111 1111 1111 1111', '4111 **** **** 1111', '**** **** **** 1111'),
    ('4111-1111-1111-1111', '4111 ****-**** 1111', '****-****-**** 1111'),
    ('4111.1111.1111.1111', '4111 ****.**** 1111', '****.****.**** 1111'),
    ('4111 1111 1111 1111 ', '4111 **** **** 1111', '**** **** **** 1111'),
    // American Express, unspaced, as formatted by the form, and as printed.
    ('378282246310005', '3782 ******* 0005', '*********** 0005'),
    ('3782 8224 6310 005', '3782 **** *** 0005', '**** **** *** 0005'),
    ('3782 822463 10005', '3782 ****** * 0005', '**** ****** * 0005'),
    // 19 digits.
    (
      '5061 2300 1234 5678 901',
      '5061 **** **** *** 8901',
      '**** **** **** *** 8901',
    ),
    ('5061230012345678901', '5061 *********** 8901', '*************** 8901'),
    // While the number is being entered.
    ('411111111', '4111 * 1111', '***** 1111'),
    ('41111111', '41111111', '**** 1111'),
    ('4111', '4111', '4111'),
    // Arabic-Indic, Persian, Devanagari and full-width digits.
    ('٤١١١ ٢٢٢٢ ٣٣٣٣ ٤٤٤٤', '٤١١١ **** **** ٤٤٤٤', '**** **** **** ٤٤٤٤'),
    ('۴۱۱۱۲۲۲۲۳۳۳۳۴۴۴۴', '۴۱۱۱ ******** ۴۴۴۴', '************ ۴۴۴۴'),
    ('४१११ २२२२ ३३३३ ४४४४', '४१११ **** **** ४४४४', '**** **** **** ४४४४'),
    ('４１１１-２２２２-３３３３-４４４４', '４１１１ ****-**** ４４４４', '****-****-**** ４４４４'),
    // Adlam digits, which take two UTF-16 code units each.
    ('𞥔𞥑𞥑𞥑𞥒𞥒𞥒𞥒𞥓𞥓𞥓𞥓', '𞥔𞥑𞥑𞥑 **** 𞥓𞥓𞥓𞥓', '******** 𞥓𞥓𞥓𞥓'),
  ];

  for (final (String number, String middle, String initial) in numbers) {
    for (final bool obscureInitial in <bool>[false, true]) {
      testWidgets('obscures "$number", obscureInitial: $obscureInitial', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CreditCardWidget(
                cardNumber: number,
                // Not needed for this test, so it is not detected.
                cardType: CardType.otherBrand,
                expiryDate: '',
                cardHolderName: '',
                cvvCode: '',
                showBackView: false,
                obscureInitialCardNumber: obscureInitial,
                onCreditCardWidgetChange: (_) {},
              ),
            ),
          ),
        );
        expect(find.text(obscureInitial ? initial : middle), findsOneWidget);
      });
    }
  }

  for (final String cvv in <String>['123', '١٢٣', '１２３']) {
    testWidgets('obscures the CVV "$cvv"', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CreditCardWidget(
              cardNumber: '',
              expiryDate: '',
              cardHolderName: '',
              cvvCode: cvv,
              showBackView: true,
              onCreditCardWidgetChange: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('***'), findsOneWidget);
      expect(find.text(cvv), findsNothing);
    });
  }
}
