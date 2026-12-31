import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget app(
    String number,
    ValueChanged<CreditCardBrand> onChange, {
    CardType? cardType,
  }) => MaterialApp(
    home: Scaffold(
      body: CreditCardWidget(
        cardNumber: number,
        cardType: cardType,
        expiryDate: '',
        cardHolderName: '',
        cvvCode: '',
        showBackView: false,
        onCreditCardWidgetChange: onChange,
      ),
    ),
  );

  testWidgets('calls onCreditCardWidgetChange only when the brand changes', (
    WidgetTester tester,
  ) async {
    final List<CardType?> brands = <CardType?>[];
    void onChange(CreditCardBrand brand) => brands.add(brand.brandName);

    await tester.pumpWidget(app('', onChange));
    expect(brands, <CardType>[CardType.otherBrand]);

    await tester.pumpWidget(app('4', onChange));
    await tester.pumpWidget(app('42', onChange));
    await tester.pumpWidget(app('42', onChange));
    await tester.pumpAndSettle();
    expect(brands, <CardType>[CardType.otherBrand, CardType.visa]);

    await tester.pumpWidget(app('', onChange));
    expect(brands.last, CardType.otherBrand);
    expect(brands, hasLength(3));
  });

  testWidgets('calls onCreditCardWidgetChange when cardType changes', (
    WidgetTester tester,
  ) async {
    final List<CardType?> brands = <CardType?>[];
    void onChange(CreditCardBrand brand) => brands.add(brand.brandName);

    await tester.pumpWidget(app('4242', onChange));
    await tester.pumpWidget(
      app('4242', onChange, cardType: CardType.mastercard),
    );
    expect(brands, <CardType>[CardType.visa, CardType.mastercard]);
  });

  testWidgets('onCreditCardWidgetChange can call setState', (
    WidgetTester tester,
  ) async {
    CardType? brand;
    String number = '';
    late StateSetter rebuild;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (_, StateSetter setState) {
          rebuild = setState;
          return Column(
            textDirection: TextDirection.ltr,
            children: <Widget>[
              Text('$brand', textDirection: TextDirection.ltr),
              Expanded(
                child: app(
                  number,
                  (CreditCardBrand value) =>
                      setState(() => brand = value.brandName),
                ),
              ),
            ],
          );
        },
      ),
    );
    await tester.pumpAndSettle();
    rebuild(() => number = '4242');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('${CardType.visa}'), findsOneWidget);
  });
}
