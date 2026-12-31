import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('calls the latest callbacks', (WidgetTester tester) async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final GlobalKey<FormFieldState<String>> holderKey =
        GlobalKey<FormFieldState<String>>();
    final GlobalKey<FormFieldState<String>> cvvKey =
        GlobalKey<FormFieldState<String>>();
    final List<String> calls = <String>[];

    Future<void> pumpForm(String name) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CreditCardForm(
            formKey: formKey,
            cardHolderKey: holderKey,
            cvvCodeKey: cvvKey,
            cardNumber: '',
            expiryDate: '',
            cardHolderName: '',
            cvvCode: '',
            onCreditCardModelChange: (CreditCardModel model) =>
                calls.add('$name: ${model.cardHolderName}'),
            onCvvFocusChange: (bool hasFocus) => calls.add('$name: $hasFocus'),
          ),
        ),
      ),
    );

    await pumpForm('first');
    await tester.enterText(find.byKey(holderKey), 'A');
    expect(calls, <String>['first: A']);

    calls.clear();
    await pumpForm('second');
    await tester.enterText(find.byKey(holderKey), 'AB');
    expect(calls, <String>['second: AB']);

    // The change of focus is reported by a listener added only once.
    calls.clear();
    await tester.showKeyboard(find.byKey(cvvKey));
    await tester.pump();
    expect(calls, <String>['second: true']);
  });
}
