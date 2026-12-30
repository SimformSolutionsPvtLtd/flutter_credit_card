import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  /// Shows a form that gets the reported values passed back, with the cursor
  /// of the [field] at [cursor].
  Future<TextEditingController> pumpForm(
    WidgetTester tester, {
    required int cursor,
    String cardNumber = '',
    String expiryDate = '',
    int field = 0,
  }) async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                CreditCardForm(
                  formKey: formKey,
                  cardNumber: cardNumber,
                  expiryDate: expiryDate,
                  cardHolderName: '',
                  cvvCode: '',
                  onCreditCardModelChange: (CreditCardModel model) =>
                      setState(() {
                        cardNumber = model.cardNumber;
                        expiryDate = model.expiryDate;
                      }),
                ),
          ),
        ),
      ),
    );
    final Finder finder = find.byType(EditableText).at(field);
    await tester.showKeyboard(finder);
    final TextEditingController controller = tester
        .widget<EditableText>(finder)
        .controller;
    controller.selection = TextSelection.collapsed(offset: cursor);
    await tester.pump();
    return controller;
  }

  /// Presses each of the [keys] at the cursor, where `<` is backspace and `>`
  /// is forward delete.
  Future<void> press(
    WidgetTester tester,
    TextEditingController controller,
    String keys,
  ) async {
    for (final String key in keys.split('')) {
      final int cursor = controller.selection.end;
      final bool isBackspace = key == '<';
      final bool isDelete = key == '>';
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: controller.text.replaceRange(
            isBackspace ? cursor - 1 : cursor,
            isDelete ? cursor + 1 : cursor,
            isBackspace || isDelete ? '' : key,
          ),
          selection: TextSelection.collapsed(
            offset: switch (key) {
              '<' => cursor - 1,
              '>' => cursor,
              _ => cursor + 1,
            },
          ),
        ),
      );
      await tester.pump();
    }
  }

  testWidgets('replaces digits in the middle of the card number', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = await pumpForm(
      tester,
      cardNumber: '4111 2222 3333 4444',
      cursor: 7,
    );
    await press(tester, controller, '<<98');
    expect(controller.text, '4111 9822 3333 4444');
    expect(controller.selection, const TextSelection.collapsed(offset: 7));
  });

  testWidgets('deletes the digit before a space', (WidgetTester tester) async {
    final TextEditingController controller = await pumpForm(
      tester,
      cardNumber: '4111 2222 3333',
      cursor: 5,
    );
    // The first backspace only moves the cursor over the space.
    await press(tester, controller, '<');
    expect(controller.text, '4111 2222 3333');
    expect(controller.selection.end, 4);
    await press(tester, controller, '<');
    expect(controller.text, '4112 2223 333');
    expect(controller.selection.end, 3);
  });

  testWidgets('moves the cursor over a space when a digit is inserted', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = await pumpForm(
      tester,
      cardNumber: '4111 2222',
      cursor: 4,
    );
    await press(tester, controller, '98');
    expect(controller.text, '4111 9822 22');
    expect(controller.selection.end, 7);
  });

  testWidgets('keeps the cursor at the end while typing', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = await pumpForm(tester, cursor: 0);
    await press(tester, controller, '4111222233334444');
    expect(controller.text, '4111 2222 3333 4444');
    expect(controller.selection.end, 19);
  });

  testWidgets('keeps the cursor when a letter is ignored', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = await pumpForm(
      tester,
      cardNumber: '4111 2222',
      cursor: 2,
    );
    await press(tester, controller, 'a');
    expect(controller.text, '4111 2222');
    expect(controller.selection.end, 2);
  });

  testWidgets('moves the cursor over the slash of the expiry date', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = await pumpForm(
      tester,
      field: 1,
      expiryDate: '05/30',
      cursor: 3,
    );
    await press(tester, controller, '<');
    expect(controller.text, '05/30');
    expect(controller.selection.end, 2);
  });

  testWidgets('deletes the digit after a space with forward delete', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = await pumpForm(
      tester,
      cardNumber: '4111 2222',
      cursor: 4,
    );
    // The first delete only moves the cursor over the space.
    await press(tester, controller, '>');
    expect(controller.text, '4111 2222');
    expect(controller.selection, const TextSelection.collapsed(offset: 5));
    await press(tester, controller, '>');
    expect(controller.text, '4111 222');
    expect(controller.selection.end, 5);
  });

  // iOS selects the space before it removes it, for both keys.
  for (final (String key, int before, int after) in <(String, int, int)>[
    ('backspace', 5, 4),
    ('forward delete', 4, 5),
  ]) {
    testWidgets('moves over a space with $key on iOS', (
      WidgetTester tester,
    ) async {
      final TextEditingController controller = await pumpForm(
        tester,
        cardNumber: '4111 2222',
        cursor: before,
      );
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '4111 2222',
          selection: TextSelection(baseOffset: 4, extentOffset: 5),
        ),
      );
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '41112222',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );
      await tester.pump();
      expect(controller.text, '4111 2222');
      expect(controller.selection, TextSelection.collapsed(offset: after));
    });
  }

  testWidgets('moves over the slash of the expiry date with forward delete', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = await pumpForm(
      tester,
      field: 1,
      expiryDate: '05/30',
      cursor: 2,
    );
    await press(tester, controller, '>');
    expect(controller.text, '05/30');
    expect(controller.selection.end, 3);
    await press(tester, controller, '>');
    expect(controller.text, '05/0');
    expect(controller.selection.end, 3);
  });

  testWidgets('replaces a selected range', (WidgetTester tester) async {
    final TextEditingController controller = await pumpForm(
      tester,
      cardNumber: '4111 2222 3333 4444',
      cursor: 0,
    );
    controller.selection = const TextSelection(baseOffset: 3, extentOffset: 7);
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '411922 3333 4444',
        selection: TextSelection.collapsed(offset: 4),
      ),
    );
    await tester.pump();
    expect(controller.text, '4119 2233 3344 44');
    expect(controller.selection, const TextSelection.collapsed(offset: 4));
  });

  testWidgets('moves the cursor to the end after an edit without a selection', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = await pumpForm(tester, cursor: 0);
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(text: '41112222'),
    );
    await tester.pump();
    expect(controller.text, '4111 2222');
    expect(controller.selection, const TextSelection.collapsed(offset: 9));
  });
}
