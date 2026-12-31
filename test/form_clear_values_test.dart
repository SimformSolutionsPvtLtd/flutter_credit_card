import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const List<String> filled = <String>[
    '4242 4242 4242 4242',
    '12/30',
    'Jane',
    '123',
  ];
  const List<String> cleared = <String>['', '', '', ''];

  final GlobalKey<FormFieldState<String>> cvvKey =
      GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> holderKey =
      GlobalKey<FormFieldState<String>>();

  // The state of the app, which saves everything that the form reports.
  late List<String> values;
  late bool isCvvFocused;
  late bool isFormShown;
  late int reports;
  late StateSetter rebuild;

  /// Shows a filled form with the focus on the cvv field.
  Future<void> pumpFilledForm(
    WidgetTester tester, {
    bool isHolderNameVisible = false,
    VoidCallback? onFormComplete,
  }) async {
    values = filled;
    isCvvFocused = false;
    isFormShown = true;
    reports = 0;
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              rebuild = setState;
              if (!isFormShown) {
                return const SizedBox();
              }
              return CreditCardForm(
                formKey: formKey,
                cvvCodeKey: cvvKey,
                cardHolderKey: holderKey,
                cardNumber: values[0],
                expiryDate: values[1],
                cardHolderName: values[2],
                cvvCode: values[3],
                isHolderNameVisible: isHolderNameVisible,
                onCreditCardModelChange: (CreditCardModel model) =>
                    setState(() {
                      reports++;
                      values = <String>[
                        model.cardNumber,
                        model.expiryDate,
                        model.cardHolderName,
                        model.cvvCode,
                      ];
                    }),
                onCvvFocusChange: (bool hasFocus) =>
                    setState(() => isCvvFocused = hasFocus),
                onFormComplete: onFormComplete,
              );
            },
          ),
        ),
      ),
    );
    await tester.showKeyboard(find.byKey(cvvKey));
    await tester.pumpAndSettle();
    expect(values, filled);
    expect(isCvvFocused, isTrue);
  }

  Future<void> submit(WidgetTester tester, TextInputAction action) async {
    await tester.testTextInput.receiveAction(action);
    await tester.pumpAndSettle();
  }

  void expectEmptyFields(WidgetTester tester) => expect(
    tester
        .widgetList<EditableText>(find.byType(EditableText))
        .map((EditableText field) => field.controller.text),
    allOf(isNotEmpty, everyElement(isEmpty)),
  );

  /// Hides the form like a button of the app does.
  Future<void> hideForm(WidgetTester tester, {bool clear = false}) async {
    FocusScope.of(cvvKey.currentContext!).unfocus();
    rebuild(() {
      isFormShown = false;
      if (clear) {
        values = cleared;
      }
    });
    await tester.pumpAndSettle();
    expect(find.byType(CreditCardForm), findsNothing);
  }

  testWidgets('stays empty when it is cleared after the cvv is submitted', (
    WidgetTester tester,
  ) async {
    await pumpFilledForm(
      tester,
      onFormComplete: () => rebuild(() => values = cleared),
    );
    await submit(tester, TextInputAction.done);
    expect(values, cleared);
    expectEmptyFields(tester);
    expect(isCvvFocused, isFalse);
  });

  testWidgets('stays empty when it is cleared after the name is submitted', (
    WidgetTester tester,
  ) async {
    await pumpFilledForm(
      tester,
      isHolderNameVisible: true,
      onFormComplete: () => rebuild(() => values = cleared),
    );
    await tester.showKeyboard(find.byKey(holderKey));
    await submit(tester, TextInputAction.done);
    expect(values, cleared);
    expectEmptyFields(tester);
    expect(isCvvFocused, isFalse);
  });

  testWidgets('stays empty when a button unfocuses the cvv and clears it', (
    WidgetTester tester,
  ) async {
    await pumpFilledForm(tester, isHolderNameVisible: true);
    FocusManager.instance.primaryFocus!.unfocus();
    rebuild(() => values = cleared);
    await tester.pumpAndSettle();
    expect(values, cleared);
    expectEmptyFields(tester);
    expect(isCvvFocused, isFalse);
  });

  testWidgets('does not report the card data when only the focus changes', (
    WidgetTester tester,
  ) async {
    await pumpFilledForm(tester);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(reports, 0);
    expect(values, filled);
    expect(isCvvFocused, isFalse);
  });

  testWidgets('reports the lost focus when submitting the cvv hides the form', (
    WidgetTester tester,
  ) async {
    await pumpFilledForm(
      tester,
      onFormComplete: () => rebuild(() => isFormShown = false),
    );
    await submit(tester, TextInputAction.done);
    expect(find.byType(CreditCardForm), findsNothing);
    expect(values, filled);
    expect(isCvvFocused, isFalse);
  });

  testWidgets('stays cleared when submitting the cvv also hides the form', (
    WidgetTester tester,
  ) async {
    await pumpFilledForm(
      tester,
      onFormComplete: () => rebuild(() {
        values = cleared;
        isFormShown = false;
      }),
    );
    await submit(tester, TextInputAction.done);
    expect(values, cleared);
    expect(isCvvFocused, isFalse);
  });

  testWidgets('reports the lost focus when a button hides the form', (
    WidgetTester tester,
  ) async {
    await pumpFilledForm(tester);
    await hideForm(tester);
    expect(values, filled);
    expect(isCvvFocused, isFalse);
  });

  testWidgets('stays cleared when a button also hides the form', (
    WidgetTester tester,
  ) async {
    await pumpFilledForm(tester);
    await hideForm(tester, clear: true);
    expect(values, cleared);
    expect(isCvvFocused, isFalse);
  });
}
