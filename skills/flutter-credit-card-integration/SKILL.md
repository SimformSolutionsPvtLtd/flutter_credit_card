---
name: flutter-credit-card-integration
description: >
  Use when adding, styling, fixing or upgrading a credit card UI in a Flutter
  app with the flutter_credit_card package. Covers CreditCardWidget and
  CreditCardForm: validation, clearing or prefilling, card type detection and
  icons, glassmorphism, flip and float animations. Use for requests like "add a
  payment form", "card number input", "show a saved card", "checkout card
  screen", "credit card widget" or "flip the card on CVV", for errors like
  "No MaterialLocalizations found" from the form, and for migrating to version
  5.x (material_ui) or 4.x.
---

# flutter_credit_card

## 1. Installation

Requires Flutter 3.47.0+, Dart 3.13.0+, iOS 15.0+ and Android API 24+.

Add to `pubspec.yaml`:

```yaml
dependencies:
  flutter_credit_card: ^5.0.0
  material_ui: ^1.0.0
```

Import:

```dart
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:material_ui/material_ui.dart';
```

**Use `material_ui`, not `package:flutter/material.dart`.** `CreditCardForm` throws errors in apps whose `MaterialApp` and `Scaffold` come from `package:flutter/material.dart`. Import `material_ui` wherever the app creates its `MaterialApp`, `Scaffold`, `Theme`, and any `InputDecoration` passed to `InputConfiguration`. `CreditCardWidget` on its own works without this, but does not pick up the app's theme.

**Localized apps:** also take the localization delegates from `material_ui`. With the `GlobalMaterialLocalizations` of `flutter_localizations`, the form throws `No MaterialLocalizations found` in every locale except English:

```dart
MaterialApp(
  // Keep the app's own delegates, such as AppLocalizations.delegate, in the list.
  localizationsDelegates: const [...GlobalMaterialLocalizations.delegates],
  supportedLocales: const [Locale('en'), Locale('de')], // the app's own locales
),
```

- Remove the `flutter_localizations` import from that file. Importing both packages gives an `ambiguous_import` error.
- With `gen-l10n` on Flutter 3.50.2 or newer, keep `AppLocalizations.localizationsDelegates` and run `flutter gen-l10n` again with `material_ui` in `dependencies`.
- With `gen-l10n` on older versions, list `AppLocalizations.delegate` and the delegates above yourself.
- Wrap widgets that still use `package:flutter/material.dart` in `MaterialUiCompatibilityBridge`. It is a temporary migration tool that `material_ui` marks as deprecated, so a `deprecated_member_use` warning is expected.

## 2. Minimal working example

The form reports changes through `CreditCardModel`. Keep the values in a `StatefulWidget` and pass them to the card:

```dart
class CreditCardPage extends StatefulWidget {
  const CreditCardPage({super.key});

  @override
  State<CreditCardPage> createState() => _CreditCardPageState();
}

class _CreditCardPageState extends State<CreditCardPage> {
  String cardNumber = '';
  String expiryDate = '';
  String cardHolderName = '';
  String cvvCode = '';
  bool isCvvFocused = false;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              CreditCardWidget(
                cardNumber: cardNumber,
                expiryDate: expiryDate,
                cardHolderName: cardHolderName,
                cvvCode: cvvCode,
                showBackView: isCvvFocused,
                isHolderNameVisible: true,
                onCreditCardWidgetChange: (CreditCardBrand brand) {},
              ),
              CreditCardForm(
                cardNumber: cardNumber,
                expiryDate: expiryDate,
                cardHolderName: cardHolderName,
                cvvCode: cvvCode,
                formKey: formKey,
                onCreditCardModelChange: (CreditCardModel data) {
                  setState(() {
                    cardNumber = data.cardNumber;
                    expiryDate = data.expiryDate;
                    cardHolderName = data.cardHolderName;
                    cvvCode = data.cvvCode;
                  });
                },
                onCvvFocusChange: (bool hasFocus) =>
                    setState(() => isCvvFocused = hasFocus),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    // submit
                  }
                },
                child: const Text('Pay'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

**Key rule:** Set `CreditCardWidget.showBackView` from the form's `onCvvFocusChange`, so the widget flips when the CVV field is focused. If a button of the app hides the form, remove the focus first, otherwise the card stays on its back.

**Holder name:** the form shows its field by default, but the card hides the name unless `isHolderNameVisible` is `true`.

**Keep the card and form in one scroll view.** In landscape the card takes half the screen height, so a card outside the scroll view leaves no room for the form when the keyboard is open.

**Copy the fields out of `CreditCardModel`,** as above. The form passes the same mutable object every time, so storing it directly (`notifier.value = data`, `emit(data)`) stops notifying listeners after the first change.

**Card numbers contain spaces:** `data.cardNumber` is `4111 1111 1111 1111`. Remove them with `replaceAll(' ', '')` before submitting.

**Handle card data safely:** never log or store the full card number or the CVV. Send them to the payment provider's SDK, and keep only its token.

**The form follows the values you pass.** To change or prefill a field from code, rebuild the form with a new value. It shows the value without calling `onCreditCardModelChange`.

### Clearing the form

Reset it through `formKey`:

```dart
void clearForm() {
  formKey.currentState!.reset();
  FocusManager.instance.primaryFocus?.unfocus();
  setState(() => cardNumber = expiryDate = cardHolderName = cvvCode = '');
}
```

- `reset()` removes the validation errors, but restores the text that each field started with, such as a prefilled card.
- Setting the values to `''` empties the fields, but keeps the validation errors on its own. Do both.

## 3. Parameters

Read these before using a parameter that is not shown here:

- [references/widget-api.md](references/widget-api.md): `CreditCardWidget`, such as size, borders, labels, obscuring and disabling the flip gesture, and its config classes.
- [references/form-api.md](references/form-api.md): `CreditCardForm`, such as hiding fields, validators, validation messages, field keys and autofill.

**Masked numbers:** for a number without digits before the mask, such as `**** 4242`, set `cardType` on `CreditCardWidget` to show the right icon.

### Validation

The default validators check that:

- the card number has at least 13 digits and is not too long for its card type. There is no Luhn check.
- the expiry date is a valid month that has not passed.
- the CVV has at least 3 digits.

The holder name has no default validator, pass `cardHolderValidator` to require it. `onFormComplete` does not validate the form, call `formKey.currentState!.validate()` inside it if needed. Always provide a submit button too: `onFormComplete` depends on a keyboard action, which number keyboards may not have.

**Custom `cardNumberValidator`:** it replaces the default checks, so check the length too. The value contains spaces, so count only the digits: `value.replaceAll(RegExp('[^0-9]'), '').length`. After a Verve number is entered, the field accepts up to 19 digits until it is cleared, even if the number is changed to another card type.

## 4. Styling the form with InputConfiguration

Use `InputConfiguration` to style all four text fields consistently:

```dart
CreditCardForm(
  // ...
  inputConfiguration: const InputConfiguration(
    cardNumberDecoration: InputDecoration(
      labelText: 'Card Number',
      hintText: 'XXXX XXXX XXXX XXXX',
      border: OutlineInputBorder(),
    ),
    expiryDateDecoration: InputDecoration(
      labelText: 'Expiry Date',
      hintText: 'MM/YY',
      border: OutlineInputBorder(),
    ),
    cvvCodeDecoration: InputDecoration(
      labelText: 'CVV',
      hintText: 'XXX',
      border: OutlineInputBorder(),
    ),
    cardHolderDecoration: InputDecoration(
      labelText: 'Card Holder',
      border: OutlineInputBorder(),
    ),
    cardNumberTextStyle: TextStyle(fontSize: 14), // one for each field
  ),
),
```

To style the form through the theme instead, wrap it with `Theme(data: Theme.of(context).copyWith(inputDecorationTheme: ...))`. Set the cursor color with `textSelectionTheme`. Both `Theme` and the theme data must come from `material_ui`.

## 5. Glassmorphism

```dart
CreditCardWidget(
  // ...
  glassmorphismConfig: Glassmorphism(
    blurX: 8.0,
    blurY: 8.0,
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: 0.25),
        Colors.white.withValues(alpha: 0.1),
      ],
    ),
  ),
),
```

Use `Glassmorphism.defaultConfig()` for the built-in preset. The gradient replaces `cardBgColor`.

**Place a colored or image background behind the card,** for example with a `Stack` or a decorated `Container`. On a plain light page the card is almost white, and so is its default text. Do not use `backgroundImage` or `backgroundNetworkImage` for this, an opaque image hides the gradient.

## 6. Floating card animation

Tilt the card with the device's gyroscope on mobile, or with the mouse pointer on web and desktop:

```dart
CreditCardWidget(
  // ...
  enableFloatingCard: true,
  floatingConfig: const FloatingConfig(
    isGlareEnabled: true,
    isShadowEnabled: true,
    shadowConfig: FloatingShadowConfig(
      offset: Offset(0, 8),
      color: Color(0x4D000000),
      blurRadius: 10,
    ),
  ),
),
```

The values above are the defaults, so `floatingConfig` can be omitted. The gyroscope or pointer is picked automatically and cannot be overridden. The effect is not supported in mobile browsers.

## 7. Custom card type icons

Override the icon for one or more card brands:

```dart
CreditCardWidget(
  // ...
  customCardTypeIcons: [
    CustomCardTypeIcon(
      cardType: CardType.visa,
      cardImage: Image.asset('assets/visa_custom.png', height: 48),
    ),
  ],
),
```

**Verve has no built-in icon.** The card shows an empty space for it unless you provide one here.

## 8. Card type detection

Card type is detected automatically from the number. Set `cardType` on `CreditCardWidget` to override it. Read the detected type in the `onCreditCardWidgetChange` callback:

```dart
onCreditCardWidgetChange: (CreditCardBrand brand) {
  // detectedType is a `CardType?` field of your State, e.g. CardType.visa
  setState(() => detectedType = brand.brandName);
},
```

The callback is called for the first brand and when the brand changes. It runs after the frame, so it can call `setState`.

Unrecognized numbers are reported as `CardType.otherBrand`, including JCB and Diners Club. Verve numbers can have up to 19 digits, all other types up to 16.

## 9. Migration

Read [references/migration.md](references/migration.md) when upgrading an app from version 4.x or 3.x.
