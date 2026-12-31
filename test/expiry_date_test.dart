import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final GlobalKey<FormFieldState<String>> expiryKey =
      GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> holderKey =
      GlobalKey<FormFieldState<String>>();
  late String modelExpiry;

  Future<void> pumpForm(
    WidgetTester tester, {
    String expiryDate = '',
    bool isExpiryDateVisible = true,
  }) {
    modelExpiry = '';
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CreditCardForm(
            formKey: GlobalKey<FormState>(),
            expiryDateKey: expiryKey,
            cardHolderKey: holderKey,
            cardNumber: '',
            expiryDate: expiryDate,
            isExpiryDateVisible: isExpiryDateVisible,
            cardHolderName: '',
            cvvCode: '',
            onCreditCardModelChange: (CreditCardModel model) =>
                modelExpiry = model.expiryDate,
          ),
        ),
      ),
    );
  }

  String fieldText(WidgetTester tester) => tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(expiryKey),
          matching: find.byType(EditableText),
        ),
      )
      .controller
      .text;

  // The entered text and the date expected in both the field and the model.
  const Map<String, String> dates = <String, String>{
    '5/30': '05/30',
    '1/30': '01/30',
    '1/': '01/',
    ' 5/30': '05/30',
    '1 / 30': '01/30',
    '05 / 30': '05/30',
    ' 12/30': '12/30',
    // Four-digit years.
    '05/2030': '05/30',
    '5/2030': '05/30',
    '1/2030': '01/30',
    '12/2030': '12/30',
    '052030': '05/30',
    '05 / 2030 ': '05/30',
    '05/2020': '05/20',
    // Not shortened to 05/99, which would mean 2099.
    '05/1999': '05/19',
    '530': '05/30',
    '05/30': '05/30',
    '0530': '05/30',
    '12/30': '12/30',
    '5': '05',
    '1': '1',
    '': '',
  };

  dates.forEach((String entered, String expected) {
    testWidgets('reports the date shown in the field for "$entered"', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester);
      // Entering an empty text needs a previous value to be a change.
      await tester.enterText(find.byKey(expiryKey), '11/29');
      await tester.enterText(find.byKey(expiryKey), entered);
      expect(fieldText(tester), expected);
      expect(modelExpiry, expected);
    });
  });

  const Map<String, String> initialDates = <String, String>{
    '5/30': '05/30',
    '1/30': '01/30',
    '05/30': '05/30',
    '05/2030': '05/30',
    '12/30': '12/30',
    '530': '05/30',
    '0530': '05/30',
    '': '',
  };

  initialDates.forEach((String initial, String expected) {
    testWidgets('shows and reports the initial date "$initial"', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester, expiryDate: initial);
      expect(fieldText(tester), expected);
      // Editing another field reports the initial date.
      await tester.enterText(find.byKey(holderKey), 'A');
      expect(modelExpiry, expected);
    });
  });

  /// Edits the text of the field, leaving the cursor at [cursor].
  Future<void> edit(WidgetTester tester, String text, int cursor) async {
    await tester.showKeyboard(find.byKey(expiryKey));
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: cursor),
      ),
    );
    await tester.pump();
  }

  Future<void> type(WidgetTester tester, String digits) async {
    for (final String digit in digits.split('')) {
      final String text = fieldText(tester) + digit;
      await edit(tester, text, text.length);
    }
  }

  testWidgets('changes 12/30 to 11/30 when its month is edited', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiryDate: '12/30');
    // Delete the 2, with the cursor right after it.
    await edit(tester, '1/30', 1);
    expect(fieldText(tester), '1');
    await type(tester, '130');
    expect(fieldText(tester), '11/30');
    expect(modelExpiry, '11/30');
  });

  testWidgets('changes 10/30 to 05/30 when its month is edited', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiryDate: '10/30');
    // Delete the 1, with the cursor right after it.
    await edit(tester, '0/30', 0);
    expect(fieldText(tester), '0');
    await type(tester, '530');
    expect(fieldText(tester), '05/30');
  });

  testWidgets('changes 12/29 to 11/29 when its month is deleted at once', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiryDate: '12/29');
    await edit(tester, '/29', 0);
    expect(fieldText(tester), '');
    await type(tester, '1129');
    expect(fieldText(tester), '11/29');
    expect(modelExpiry, '11/29');
  });

  int cursor(WidgetTester tester) => tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(expiryKey),
          matching: find.byType(EditableText),
        ),
      )
      .controller
      .selection
      .end;

  /// Places the cursor in the field without changing its text.
  Future<void> moveCursor(WidgetTester tester, int offset) =>
      edit(tester, fieldText(tester), offset);

  testWidgets('changes 12/30 to 02/30 and back to 12/30', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiryDate: '12/30');
    await moveCursor(tester, 1);
    // Delete the 1, with the cursor right after it.
    await edit(tester, '2/30', 0);
    expect(fieldText(tester), '02/30');
    expect(cursor(tester), 0);
    expect(modelExpiry, '02/30');
    // The next digit replaces the added zero, instead of moving the month into
    // the year.
    await edit(tester, '102/30', 1);
    expect(fieldText(tester), '12/30');
    expect(cursor(tester), 1);
    expect(modelExpiry, '12/30');
  });

  testWidgets('keeps the year when the month is replaced with forward delete', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiryDate: '12/30');
    await moveCursor(tester, 0);
    await edit(tester, '2/30', 0);
    expect(fieldText(tester), '02/30');
    expect(cursor(tester), 0);
    // The zero is added again, so the cursor stays before it.
    await edit(tester, '2/30', 0);
    expect(fieldText(tester), '02/30');
    expect(cursor(tester), 0);
    // Both digits of the month can still be typed.
    await edit(tester, '002/30', 1);
    await edit(tester, '052/30', 2);
    expect(fieldText(tester), '05/30');
    expect(cursor(tester), 2);
    expect(modelExpiry, '05/30');
  });

  // iOS selects the zero before it removes it, for both keys.
  for (final (String key, int before) in <(String, int)>[
    ('backspace', 1),
    ('forward delete', 0),
  ]) {
    testWidgets('keeps the zero of the month with $key on iOS', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester, expiryDate: '02/30');
      await moveCursor(tester, before);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '02/30',
          selection: TextSelection(baseOffset: 0, extentOffset: 1),
        ),
      );
      await edit(tester, '2/30', 0);
      expect(fieldText(tester), '02/30');
      expect(cursor(tester), 0);
    });
  }

  testWidgets('keeps the zero of the month with backspace', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiryDate: '02/30');
    await moveCursor(tester, 1);
    await edit(tester, '2/30', 0);
    expect(fieldText(tester), '02/30');
    expect(cursor(tester), 0);
  });

  for (final String character in <String>['/', ' ']) {
    testWidgets('ignores "$character" inside a complete month', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester, expiryDate: '12/30');
      await moveCursor(tester, 1);
      await edit(tester, '1${character}2/30', 2);
      expect(fieldText(tester), '12/30');
      expect(cursor(tester), 1);
    });
  }

  testWidgets('keeps the cursor after a selected month that is replaced', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiryDate: '12/30');
    await edit(tester, '5/30', 1);
    expect(fieldText(tester), '05/30');
    expect(cursor(tester), 2);
    expect(modelExpiry, '05/30');
  });

  testWidgets('replaces the month with one pasted before it', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiryDate: '12/30');
    await edit(tester, '0512/30', 2);
    expect(fieldText(tester), '05/30');
    expect(cursor(tester), 2);
    expect(modelExpiry, '05/30');
  });

  testWidgets('replaces the second digit of a complete month', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiryDate: '12/30');
    await moveCursor(tester, 1);
    await edit(tester, '112/30', 2);
    expect(fieldText(tester), '11/30');
    expect(cursor(tester), 2);
    expect(modelExpiry, '11/30');
  });

  testWidgets('keeps the initial date of a hidden field', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiryDate: '2030-05', isExpiryDateVisible: false);
    await tester.enterText(find.byKey(holderKey), 'Jane');
    expect(modelExpiry, '2030-05');
  });

  for (final String typed in <String>['13/30', '1330', '00/30', '19/30']) {
    testWidgets('shows an error after typing $typed', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester);
      await type(tester, typed);
      final String date = '${typed.substring(0, 2)}/30';
      expect(fieldText(tester), date);
      expect(modelExpiry, date);
      expect(expiryKey.currentState!.validate(), isFalse);
    });
  }

  testWidgets('accepts every month', (WidgetTester tester) async {
    await pumpForm(tester);
    for (int month = 1; month <= 12; month++) {
      final String date = '${month.toString().padLeft(2, '0')}/30';
      await tester.enterText(find.byKey(expiryKey), '');
      await type(tester, date.replaceAll('/', ''));
      expect(fieldText(tester), date);
    }
  });

  const Map<String, String> invalidDates = <String, String>{
    '13/30': '13/30',
    '1330': '13/30',
    '14/2030': '14/30',
    '00/30': '00/30',
    // The month has to come first.
    '28/12': '28/12',
    '2812': '28/12',
    '28/2030': '28/30',
    '2030-05': '20/30',
  };

  invalidDates.forEach((String date, String expected) {
    testWidgets('shows an error after pasting $date', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester, expiryDate: '12/28');
      await tester.enterText(find.byKey(expiryKey), date);
      expect(fieldText(tester), expected);
      expect(modelExpiry, expected);
      expect(expiryKey.currentState!.validate(), isFalse);
    });

    testWidgets('shows an error for the initial date $date', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester, expiryDate: date);
      expect(fieldText(tester), expected);
      expect(expiryKey.currentState!.validate(), isFalse);
    });
  });

  testWidgets('does not add a zero to a complete month', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiryDate: '28');
    await type(tester, '12');
    expect(fieldText(tester), '28/12');
  });

  testWidgets('can delete an invalid initial date', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiryDate: '13/30');
    expect(expiryKey.currentState!.validate(), isFalse);
    for (final String text in <String>['13/3', '13/', '13', '1', '']) {
      await edit(tester, text, text.length);
      expect(fieldText(tester), text);
    }
  });

  testWidgets('reports the date shown in the field while typing', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester);
    // The last digits are ignored, as the field is already full.
    for (final String digit in '53020'.split('')) {
      await tester.enterText(find.byKey(expiryKey), fieldText(tester) + digit);
      expect(modelExpiry, fieldText(tester));
    }
    expect(modelExpiry, '05/30');
  });
}
