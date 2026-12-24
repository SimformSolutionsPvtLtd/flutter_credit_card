import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('floating card does not call the gyroscope plugin in tests', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CreditCardWidget(
            cardNumber: '',
            expiryDate: '',
            cardHolderName: '',
            cvvCode: '',
            showBackView: false,
            enableFloatingCard: true,
            onCreditCardWidgetChange: (_) {},
          ),
        ),
      ),
    );
    // Real time, so an error from the plugin channel would reach the test.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CreditCardWidget), findsOneWidget);
  });
}
