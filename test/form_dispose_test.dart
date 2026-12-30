import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('disposes the text controllers', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CreditCardForm(
            formKey: GlobalKey<FormState>(),
            cardNumber: '',
            expiryDate: '',
            cardHolderName: '',
            cvvCode: '',
            onCreditCardModelChange: (_) {},
          ),
        ),
      ),
    );
    final List<TextEditingController> controllers = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .map((EditableText field) => field.controller)
        .toList();
    expect(controllers, hasLength(4));

    await tester.pumpWidget(const SizedBox());
    for (final TextEditingController controller in controllers) {
      // A disposed controller can no longer be used.
      expect(() => controller.addListener(() {}), throwsFlutterError);
    }
  });
}
