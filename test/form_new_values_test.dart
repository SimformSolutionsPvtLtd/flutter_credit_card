import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final GlobalKey<FormFieldState<String>> numberKey =
      GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> expiryKey =
      GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> holderKey =
      GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> cvvKey =
      GlobalKey<FormFieldState<String>>();
  late List<String> values;
  late StateSetter rebuild;
  CreditCardModel? reported;

  /// Shows a form with [initial] values. [onChange] gives the values that the
  /// app passes to the form after a change. By default they stay the same.
  Future<void> pumpForm(
    WidgetTester tester,
    List<String> initial, {
    List<String> Function(CreditCardModel model)? onChange,
    bool onlyHolderVisible = false,
  }) {
    values = initial;
    reported = null;
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              rebuild = setState;
              return CreditCardForm(
                formKey: formKey,
                cardNumberKey: numberKey,
                expiryDateKey: expiryKey,
                cardHolderKey: holderKey,
                cvvCodeKey: cvvKey,
                cardNumber: values[0],
                expiryDate: values[1],
                cardHolderName: values[2],
                cvvCode: values[3],
                isCardNumberVisible: !onlyHolderVisible,
                isExpiryDateVisible: !onlyHolderVisible,
                enableCvv: !onlyHolderVisible,
                onCreditCardModelChange: (CreditCardModel model) =>
                    setState(() {
                      reported = model;
                      values = onChange?.call(model) ?? values;
                    }),
              );
            },
          ),
        ),
      ),
    );
  }

  TextEditingController controller(WidgetTester tester, Key key) => tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(key),
          matching: find.byType(EditableText),
        ),
      )
      .controller;

  List<String> texts(WidgetTester tester) => <String>[
    for (final Key key in <Key>[numberKey, expiryKey, holderKey, cvvKey])
      controller(tester, key).text,
  ];

  /// Edits the text of a field, leaving the cursor at [cursor].
  Future<void> edit(
    WidgetTester tester,
    Key key,
    String text,
    int cursor,
  ) async {
    await tester.showKeyboard(find.byKey(key));
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: cursor),
      ),
    );
    await tester.pump();
  }

  const List<String> card = <String>[
    '4111 1111 1111 1111',
    '05/30',
    'Jane',
    '123',
  ];
  const List<String> empty = <String>['', '', '', ''];

  testWidgets('clears the fields', (WidgetTester tester) async {
    await pumpForm(tester, card);
    expect(texts(tester), card);
    rebuild(() => values = empty);
    await tester.pump();
    expect(texts(tester), empty);
    expect(tester.takeException(), isNull);
    expect(reported, isNull);

    // The next change reports the cleared values.
    await tester.enterText(find.byKey(holderKey), 'A');
    expect(reported!.cardNumber, '');
    expect(reported!.expiryDate, '');
    expect(reported!.cvvCode, '');
  });

  testWidgets('formats new values', (WidgetTester tester) async {
    await pumpForm(tester, empty);
    rebuild(
      () => values = <String>['4111111111111111', '5/2030', 'Jane', '123'],
    );
    await tester.pump();
    expect(texts(tester), card);
  });

  testWidgets('reports new values of hidden fields unchanged', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, card, onlyHolderVisible: true);
    rebuild(() => values = <String>['**** 4242', '2030-05', 'Jane', '***']);
    await tester.pump();
    await tester.enterText(find.byKey(holderKey), 'John');
    expect(reported!.cardNumber, '**** 4242');
    expect(reported!.expiryDate, '2030-05');
    expect(reported!.cvvCode, '***');
  });

  testWidgets('clears values that were entered and passed back', (
    WidgetTester tester,
  ) async {
    await pumpForm(
      tester,
      empty,
      onChange: (CreditCardModel model) => <String>[
        model.cardNumber,
        model.expiryDate,
        model.cardHolderName,
        model.cvvCode,
      ],
    );
    await tester.enterText(find.byKey(numberKey), '4111111111111111');
    await tester.enterText(find.byKey(expiryKey), '5/30');
    await tester.enterText(find.byKey(holderKey), 'Jane');
    await tester.enterText(find.byKey(cvvKey), '123');
    await tester.pump();
    expect(texts(tester), card);
    rebuild(() => values = empty);
    await tester.pump();
    expect(texts(tester), empty);
  });

  testWidgets('keeps entered values if the app always passes the same ones', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, empty);
    await tester.enterText(find.byKey(numberKey), '4111111111111111');
    await tester.enterText(find.byKey(holderKey), 'Jane');
    rebuild(() {});
    await tester.pump();
    expect(texts(tester), <String>['4111 1111 1111 1111', '', 'Jane', '']);
  });

  testWidgets('keeps the field if the app passes the number without spaces', (
    WidgetTester tester,
  ) async {
    await pumpForm(
      tester,
      empty,
      onChange: (CreditCardModel model) => <String>[
        model.cardNumber.replaceAll(' ', ''),
        '',
        '',
        '',
      ],
    );
    await tester.enterText(find.byKey(numberKey), '41111');
    controller(tester, numberKey).selection = const TextSelection.collapsed(
      offset: 2,
    );
    rebuild(() {});
    await tester.pump();
    expect(controller(tester, numberKey).text, '4111 1');
    expect(controller(tester, numberKey).selection.end, 2);
  });

  testWidgets('keeps the cursor if the app changes the case of the name', (
    WidgetTester tester,
  ) async {
    await pumpForm(
      tester,
      empty,
      onChange: (CreditCardModel model) => <String>[
        '',
        '',
        model.cardHolderName.toUpperCase(),
        '',
      ],
    );
    await tester.enterText(find.byKey(holderKey), 'JNE');
    await edit(tester, holderKey, 'JaNE', 2);
    expect(controller(tester, holderKey).text, 'JANE');
    expect(controller(tester, holderKey).selection.end, 2);
  });

  testWidgets('puts the cursor after a name that the app fills in', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, empty);
    rebuild(() => values = <String>['', '', 'Jane', '']);
    await tester.pump();
    expect(controller(tester, holderKey).selection.end, 4);
  });

  testWidgets('keeps the cursor inside a shorter name', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, empty);
    await edit(tester, holderKey, 'Jane Doe', 6);
    rebuild(() => values = <String>['', '', 'Ann', '']);
    await tester.pump();
    expect(controller(tester, holderKey).text, 'Ann');
    expect(controller(tester, holderKey).selection.end, 3);
  });

  testWidgets('keeps the spaces of a name that the app trims', (
    WidgetTester tester,
  ) async {
    await pumpForm(
      tester,
      empty,
      onChange: (CreditCardModel model) => <String>[
        '',
        '',
        model.cardHolderName.trim(),
        '',
      ],
    );
    await tester.enterText(find.byKey(holderKey), 'John D');
    await tester.enterText(find.byKey(holderKey), 'John ');
    await tester.pump();
    expect(controller(tester, holderKey).text, 'John ');
  });

  testWidgets('keeps the space if the app trims and upper-cases the name', (
    WidgetTester tester,
  ) async {
    await pumpForm(
      tester,
      empty,
      onChange: (CreditCardModel model) => <String>[
        '',
        '',
        model.cardHolderName.trim().toUpperCase(),
        '',
      ],
    );
    // A keyboard suggestion adds the word and the space at once.
    await edit(tester, holderKey, 'John ', 5);
    expect(controller(tester, holderKey).text, 'JOHN ');
    expect(controller(tester, holderKey).selection.end, 5);
    await edit(tester, holderKey, 'JOHN Doe', 8);
    expect(controller(tester, holderKey).text, 'JOHN DOE');
    expect(reported!.cardHolderName, 'JOHN DOE');
  });

  testWidgets('clears a name that only has spaces', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, <String>['', '', 'Jane', '']);
    await tester.enterText(find.byKey(holderKey), '  ');
    rebuild(() => values = empty);
    await tester.pump();
    expect(controller(tester, holderKey).text, '');
  });

  testWidgets('clears a field that the user emptied before', (
    WidgetTester tester,
  ) async {
    // The app stores the reported values without rebuilding the form.
    await pumpForm(tester, <String>['', '', 'Jane', '']);
    await tester.enterText(find.byKey(holderKey), '');
    await tester.enterText(find.byKey(holderKey), 'Bob');
    await tester.pump(const Duration(seconds: 2));
    rebuild(() => values = empty);
    await tester.pump();
    expect(controller(tester, holderKey).text, '');
  });

  testWidgets('clears a value that was entered twice and passed back', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester, empty);
    await tester.enterText(find.byKey(cvvKey), '123');
    await tester.enterText(find.byKey(cvvKey), '');
    await tester.enterText(find.byKey(cvvKey), '123');
    rebuild(() => values = <String>['', '', '', '123']);
    await tester.pump(const Duration(seconds: 2));
    rebuild(() => values = empty);
    await tester.pump();
    expect(controller(tester, cvvKey).text, '');
  });

  group('when the app passes the values back late', () {
    /// Types [steps] into a field. The app passes each reported value back two
    /// steps later, changed by [transform].
    Future<void> typeWithDelay(
      WidgetTester tester,
      Key key,
      int index,
      List<String> steps, {
      String Function(String value)? transform,
    }) async {
      final List<String> late = <String>[];
      await pumpForm(
        tester,
        empty,
        onChange: (CreditCardModel model) {
          final String value = <String>[
            model.cardNumber,
            model.expiryDate,
            model.cardHolderName,
            model.cvvCode,
          ][index];
          late.add(transform?.call(value) ?? value);
          return values;
        },
      );
      Future<void> passBack() async {
        final String value = late.removeAt(0);
        rebuild(() => values = List<String>.of(empty)..[index] = value);
        await tester.pump();
      }

      for (final String step in steps) {
        await edit(tester, key, step, step.length);
        if (late.length > 2) {
          await passBack();
        }
        expect(controller(tester, key).text.toLowerCase(), step.toLowerCase());
      }
      while (late.isNotEmpty) {
        await passBack();
      }
    }

    List<String> prefixes(String text) => <String>[
      for (int i = 1; i <= text.length; i++) text.substring(0, i),
    ];

    testWidgets('keeps every typed character', (WidgetTester tester) async {
      await typeWithDelay(tester, holderKey, 2, prefixes('John Doe'));
      expect(controller(tester, holderKey).text, 'John Doe');
      await typeWithDelay(tester, cvvKey, 3, prefixes('1234'));
      expect(controller(tester, cvvKey).text, '1234');
      await typeWithDelay(tester, expiryKey, 1, <String>[
        '0',
        '05',
        '05/3',
        '05/30',
      ]);
      expect(controller(tester, expiryKey).text, '05/30');
      await typeWithDelay(
        tester,
        numberKey,
        0,
        prefixes('4111 2222 3333 4444')
          ..removeWhere((String text) => text.endsWith(' ')),
        transform: (String value) => value.replaceAll(' ', ''),
      );
      expect(controller(tester, numberKey).text, '4111 2222 3333 4444');
    });

    testWidgets('keeps a long name if its first value is passed back', (
      WidgetTester tester,
    ) async {
      await pumpForm(tester, empty);
      const String name = 'Christopher Montgomery';
      for (final String step in prefixes(name)) {
        await edit(tester, holderKey, step, step.length);
      }
      rebuild(() => values = <String>['', '', 'C', '']);
      await tester.pump();
      expect(controller(tester, holderKey).text, name);
    });

    testWidgets('keeps newer text if the app also trims the name', (
      WidgetTester tester,
    ) async {
      await typeWithDelay(
        tester,
        holderKey,
        2,
        prefixes('John Doe'),
        transform: (String value) => value.trim(),
      );
      expect(controller(tester, holderKey).text, 'John Doe');
    });

    testWidgets('keeps corrected text', (WidgetTester tester) async {
      await typeWithDelay(tester, holderKey, 2, <String>[
        'J',
        'Jo',
        'J',
        'Jo',
        '',
        'A',
        'An',
        'Ann',
      ]);
      expect(controller(tester, holderKey).text, 'Ann');
    });

    testWidgets('shows the case that the app gives the name', (
      WidgetTester tester,
    ) async {
      await typeWithDelay(
        tester,
        holderKey,
        2,
        prefixes('Jane'),
        transform: (String value) => value.toUpperCase(),
      );
      expect(controller(tester, holderKey).text, 'JANE');
    });

    testWidgets('can still clear the field', (WidgetTester tester) async {
      await typeWithDelay(tester, holderKey, 2, prefixes('Jane'));
      rebuild(() => values = empty);
      await tester.pump();
      expect(controller(tester, holderKey).text, '');
    });
  });
}
