import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('reports that the cvv lost the focus when it is hidden', (
    WidgetTester tester,
  ) async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final GlobalKey<FormFieldState<String>> cvvKey =
        GlobalKey<FormFieldState<String>>();
    bool isCvvFocused = false;
    bool enableCvv = true;
    late StateSetter rebuild;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              rebuild = setState;
              return CreditCardForm(
                formKey: formKey,
                cvvCodeKey: cvvKey,
                cardNumber: '',
                expiryDate: '',
                cardHolderName: '',
                cvvCode: '',
                enableCvv: enableCvv,
                onCreditCardModelChange: (_) {},
                // Rebuilds the parent, like an app does to flip the card.
                onCvvFocusChange: (bool hasFocus) =>
                    setState(() => isCvvFocused = hasFocus),
              );
            },
          ),
        ),
      ),
    );
    await tester.showKeyboard(find.byKey(cvvKey));
    await tester.pump();
    expect(isCvvFocused, isTrue);

    rebuild(() => enableCvv = false);
    await tester.pump();
    expect(isCvvFocused, isFalse);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // The focus is still reported when the field is shown again.
    rebuild(() => enableCvv = true);
    await tester.pump();
    await tester.showKeyboard(find.byKey(cvvKey));
    await tester.pump();
    expect(isCvvFocused, isTrue);
  });
}
