import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_credit_card/src/utils/helpers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const String _verve = '5061 2300 1234 5678 901';
const String _verveDigits = '5061230012345678901';

void main() {
  group('detectCCType', () {
    test('detects verve at the bounds of its prefix ranges', () {
      for (final String prefix in <String>[
        '506099',
        '506198',
        '507865',
        '507964',
        '650002',
        '650027',
      ]) {
        expect(detectCCType(prefix), CardType.verve, reason: prefix);
      }
      expect(detectCCType(_verve), CardType.verve);
    });

    test('does not change neighbouring prefixes', () {
      expect(detectCCType('506098'), CardType.otherBrand);
      expect(detectCCType('506199'), CardType.otherBrand);
      expect(detectCCType('506699'), CardType.elo);
      expect(detectCCType('650001'), CardType.discover);
      expect(detectCCType('650028'), CardType.discover);
      expect(detectCCType('650031'), CardType.elo);
    });
  });

  group('card number field', () {
    final GlobalKey<FormFieldState<String>> numberKey =
        GlobalKey<FormFieldState<String>>();
    late String modelNumber;

    Future<void> pumpForm(WidgetTester tester, {String cardNumber = ''}) {
      modelNumber = cardNumber;
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CreditCardForm(
              formKey: GlobalKey<FormState>(),
              cardNumberKey: numberKey,
              cardNumber: cardNumber,
              expiryDate: '',
              cardHolderName: '',
              cvvCode: '',
              onCreditCardModelChange: (CreditCardModel model) =>
                  modelNumber = model.cardNumber,
            ),
          ),
        ),
      );
    }

    String fieldText(WidgetTester tester) => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(numberKey),
            matching: find.byType(EditableText),
          ),
        )
        .controller
        .text;

    Future<void> enter(WidgetTester tester, String text) =>
        tester.enterText(find.byKey(numberKey), text);

    testWidgets('accepts a typed 19-digit verve number and no more', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester);
      for (final String digit in '${_verveDigits}2'.split('')) {
        await enter(tester, fieldText(tester) + digit);
      }
      expect(fieldText(tester), _verve);
      expect(modelNumber, _verve);
    });

    testWidgets('accepts a pasted 19-digit verve number', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester);
      await enter(tester, _verveDigits);
      expect(fieldText(tester), _verve);
      expect(modelNumber, _verve);
    });

    testWidgets('truncates a pasted number that is too long to parse', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester);
      await enter(tester, '$_verveDigits$_verveDigits');
      expect(fieldText(tester), _verve);
    });

    testWidgets('keeps an initial 19-digit verve number', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester, cardNumber: _verveDigits);
      expect(fieldText(tester), _verve);
    });

    testWidgets('limits other cards to 16 digits, also after a verve number', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester);
      await enter(tester, '4111111111111111234');
      expect(fieldText(tester), '4111 1111 1111 1111');

      await enter(tester, _verveDigits);
      await enter(tester, '');
      await enter(tester, '4111111111111111234');
      expect(fieldText(tester), '4111 1111 1111 1111');
    });

    testWidgets('accepts a 19-digit verve number as valid', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester);
      await enter(tester, _verveDigits);
      expect(numberKey.currentState!.validate(), isTrue);
    });

    testWidgets('rejects a number left too long by deleting a leading digit', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester);
      await enter(tester, _verveDigits);
      await enter(tester, _verve.substring(1));
      expect(fieldText(tester), '0612 3001 2345 6789 01');
      expect(numberKey.currentState!.validate(), isFalse);
    });

    testWidgets('rejects a too long number that replaces a verve number', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester);
      await enter(tester, _verveDigits);
      await enter(tester, '411111111111111123');
      expect(numberKey.currentState!.validate(), isFalse);

      await enter(tester, '4111111111111111');
      expect(numberKey.currentState!.validate(), isTrue);
    });

    testWidgets('accepts a 16-digit number that is followed by a space', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester);
      await enter(tester, _verveDigits);
      await enter(tester, '41111111111111111');
      expect(fieldText(tester), '4111 1111 1111 1111 1');
      expect(numberKey.currentState!.validate(), isFalse);

      // Deleting the extra digit leaves the space before it.
      await enter(tester, '4111 1111 1111 1111 ');
      expect(fieldText(tester), '4111 1111 1111 1111 ');
      expect(numberKey.currentState!.validate(), isTrue);
    });

    testWidgets('keeps the last digits when a leading digit is corrected', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester);
      await enter(tester, _verveDigits);
      // Delete the second digit, move the cursor, then type it again.
      await enter(tester, '561 2300 1234 5678 901');
      expect(fieldText(tester), '5612 3001 2345 6789 01');
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: fieldText(tester),
          selection: const TextSelection.collapsed(offset: 1),
        ),
      );
      await tester.pump();
      await enter(tester, '50612 3001 2345 6789 01');
      expect(fieldText(tester), _verve);
    });

    // Each entry is the text of the field after an edit, before it is
    // formatted, and the formatted text that is expected.
    const Map<String, List<(String, String)>> corrections =
        <String, List<(String, String)>>{
          'replacing a digit and changing it back': <(String, String)>[
            ('5071 2300 1234 5678 901', '5071 2300 1234 5678 901'),
            ('5061 2300 1234 5678 901', _verve),
          ],
          'mistyping a deleted digit': <(String, String)>[
            ('501 2300 1234 5678 901', '5012 3001 2345 6789 01'),
            ('50712 3001 2345 6789 01', '5071 2300 1234 5678 901'),
            ('501 2300 1234 5678 901', '5012 3001 2345 6789 01'),
            ('50612 3001 2345 6789 01', _verve),
          ],
          'deleting two digits and retyping them': <(String, String)>[
            ('501 2300 1234 5678 901', '5012 3001 2345 6789 01'),
            ('512 3001 2345 6789 01', '5123 0012 3456 7890 1'),
            ('50123 0012 3456 7890 1', '5012 3001 2345 6789 01'),
            ('50612 3001 2345 6789 01', _verve),
          ],
        };

    corrections.forEach((String name, List<(String, String)> edits) {
      testWidgets('keeps the last digits when $name', (
        WidgetTester tester,
      ) async {
        await pumpForm(tester);
        await enter(tester, _verveDigits);
        for (final (String edited, String expected) in edits) {
          await enter(tester, edited);
          expect(fieldText(tester), expected);
          expect(modelNumber, expected);
          // The numbers in between are too long for their card type.
          expect(numberKey.currentState!.validate(), expected == _verve);
        }
      });
    });
  });

  group('card number on the card', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await (FontLoader(
        'packages/flutter_credit_card/halter',
      )..addFont(rootBundle.load('font/halter.ttf'))).load();
    });

    for (final double width in <double>[320, 360]) {
      testWidgets('shows all 19 digits on one line at $width px', (
        WidgetTester tester,
      ) async {
        tester.view
          ..physicalSize = Size(width, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        late CardType? brand;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CreditCardWidget(
                cardNumber: _verve,
                expiryDate: '',
                cardHolderName: '',
                cvvCode: '',
                showBackView: false,
                obscureCardNumber: false,
                onCreditCardWidgetChange: (CreditCardBrand value) =>
                    brand = value.brandName,
              ),
            ),
          ),
        );

        expect(brand, CardType.verve);
        expect(tester.takeException(), isNull);
        final RenderParagraph text = tester.renderObject<RenderParagraph>(
          find.text(_verve),
        );
        expect(text.didExceedMaxLines, isFalse);
        expect(
          text.size.width,
          greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)),
        );
        // The painted (scaled) number stays inside the card.
        final Rect card = tester.getRect(find.byType(CreditCardWidget));
        final Rect number = tester.getRect(find.text(_verve));
        expect(number.left, greaterThanOrEqualTo(card.left + 32));
        expect(number.right, lessThanOrEqualTo(card.right - 32));
      });
    }
  });
}
