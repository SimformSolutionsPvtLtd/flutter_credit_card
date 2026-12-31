import 'package:flutter/rendering.dart';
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

  for (final TextDirection direction in TextDirection.values) {
    for (final (String number, String middle, String initial) in numbers) {
      for (final bool obscureInitial in <bool>[false, true]) {
        testWidgets('obscures "$number", obscureInitial: $obscureInitial, '
            '${direction.name}', (WidgetTester tester) async {
          await _pumpCard(
            tester,
            number,
            direction,
            obscureInitial: obscureInitial,
          );
          expect(_numberOnScreen(tester), obscureInitial ? initial : middle);
        });
      }
    }

    for (final String number in <String>[
      '4111 2222 3333 5678',
      '**** 4242',
      '٤١١١ ٢٢٢٢ ٣٣٣٣ ٥٦٧٨',
    ]) {
      testWidgets('shows "$number" in order, ${direction.name}', (
        WidgetTester tester,
      ) async {
        await _pumpCard(tester, number, direction, obscure: false);
        expect(_numberOnScreen(tester), number);
      });
    }

    testWidgets('adds no invisible characters to 0-9, ${direction.name}', (
      WidgetTester tester,
    ) async {
      await _pumpCard(tester, '4111 2222 3333 5678', direction);
      expect(find.text('4111 **** **** 5678'), findsOneWidget);

      await _pumpCard(tester, '**** 4242', direction);
      expect(find.text('**** 4242'), findsOneWidget);
    });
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

Future<void> _pumpCard(
  WidgetTester tester,
  String number,
  TextDirection direction, {
  bool obscure = true,
  bool obscureInitial = false,
}) => tester.pumpWidget(
  MaterialApp(
    home: Directionality(
      textDirection: direction,
      child: Scaffold(
        body: CreditCardWidget(
          cardNumber: number,
          // Not needed for this test, so it is not detected.
          cardType: CardType.otherBrand,
          expiryDate: '',
          cardHolderName: '',
          cvvCode: '',
          showBackView: false,
          obscureCardNumber: obscure,
          obscureInitialCardNumber: obscureInitial,
          onCreditCardWidgetChange: (_) {},
        ),
      ),
    ),
  ),
);

/// The card number as it is read on the screen from left to right, which can
/// differ from the order of its characters in the string.
String _numberOnScreen(WidgetTester tester) {
  final RenderParagraph paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(
      of: find.byType(FittedBox),
      matching: find.byType(RichText),
    ),
  );
  final List<(double, String)> characters = <(double, String)>[];
  int offset = 0;
  for (final int rune in paragraph.text.toPlainText().runes) {
    final String character = String.fromCharCode(rune);
    final List<TextBox> boxes = paragraph.getBoxesForSelection(
      TextSelection(
        baseOffset: offset,
        extentOffset: offset + character.length,
      ),
    );
    offset += character.length;
    // Characters that only control the direction take no space.
    if (boxes.isNotEmpty && boxes.first.right > boxes.first.left) {
      characters.add((boxes.first.left, character));
    }
  }
  characters.sort(
    ((double, String) a, (double, String) b) => a.$1.compareTo(b.$1),
  );
  return characters.map(((double, String) entry) => entry.$2).join();
}
