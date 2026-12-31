import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final GlobalKey<FormFieldState<String>> numberKey =
      GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> expiryKey =
      GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> cvvKey =
      GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> holderKey =
      GlobalKey<FormFieldState<String>>();
  late int completed;
  late bool wasCvvFocused;

  Future<void> pumpForm(
    WidgetTester tester, {
    bool expiry = true,
    bool cvv = true,
    bool holder = true,
  }) {
    completed = 0;
    wasCvvFocused = false;
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CreditCardForm(
            formKey: GlobalKey<FormState>(),
            cardNumberKey: numberKey,
            expiryDateKey: expiryKey,
            cvvCodeKey: cvvKey,
            cardHolderKey: holderKey,
            cardNumber: '',
            expiryDate: '',
            cardHolderName: '',
            cvvCode: '',
            isExpiryDateVisible: expiry,
            enableCvv: cvv,
            isHolderNameVisible: holder,
            onCreditCardModelChange: (_) {},
            onCvvFocusChange: (bool hasFocus) => wasCvvFocused |= hasFocus,
            onFormComplete: () => completed++,
          ),
        ),
      ),
    );
  }

  EditableText field(WidgetTester tester, Key key) => tester.widget(
    find.descendant(of: find.byKey(key), matching: find.byType(EditableText)),
  );

  /// Focuses the field [from] and presses its keyboard action.
  Future<void> submit(WidgetTester tester, Key from) async {
    await tester.showKeyboard(find.byKey(from));
    await tester.testTextInput.receiveAction(
      field(tester, from).textInputAction!,
    );
    await tester.pump();
  }

  void expectMovedTo(WidgetTester tester, Key key) {
    expect(field(tester, key).focusNode.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(completed, 0);
  }

  void expectCompleted(WidgetTester tester) {
    expect(tester.testTextInput.isVisible, isFalse);
    expect(completed, 1);
  }

  testWidgets('goes through all the fields', (WidgetTester tester) async {
    await pumpForm(tester);
    await submit(tester, numberKey);
    expectMovedTo(tester, expiryKey);
    await submit(tester, expiryKey);
    expectMovedTo(tester, cvvKey);
    expect(wasCvvFocused, isTrue);
    await submit(tester, cvvKey);
    expectMovedTo(tester, holderKey);
    await submit(tester, holderKey);
    expectCompleted(tester);
  });

  testWidgets('skips a hidden cvv field without flipping the card', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, cvv: false);
    await submit(tester, expiryKey);
    expectMovedTo(tester, holderKey);
    expect(wasCvvFocused, isFalse);
  });

  testWidgets('skips a hidden expiry date field', (WidgetTester tester) async {
    await pumpForm(tester, expiry: false);
    await submit(tester, numberKey);
    expectMovedTo(tester, cvvKey);
  });

  testWidgets('skips hidden expiry date and cvv fields', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiry: false, cvv: false);
    await submit(tester, numberKey);
    expectMovedTo(tester, holderKey);
    expect(wasCvvFocused, isFalse);
  });

  testWidgets('completes the form from the expiry date if it is the last', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, cvv: false, holder: false);
    expect(field(tester, numberKey).textInputAction, TextInputAction.next);
    expect(field(tester, expiryKey).textInputAction, TextInputAction.done);
    await submit(tester, expiryKey);
    expectCompleted(tester);
    expect(wasCvvFocused, isFalse);
  });

  testWidgets('completes the form from the card number if it is the last', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, expiry: false, cvv: false, holder: false);
    expect(field(tester, numberKey).textInputAction, TextInputAction.done);
    await submit(tester, numberKey);
    expectCompleted(tester);
    expect(wasCvvFocused, isFalse);
  });
}
