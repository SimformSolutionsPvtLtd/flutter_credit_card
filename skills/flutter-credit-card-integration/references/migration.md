# Migration guides

## Version 5.x

- Upgrade to Flutter 3.47.0 or newer (Dart 3.13.0).
- Migrate the app to `material_ui`: add it to `pubspec.yaml` and replace `package:flutter/material.dart` imports with `package:material_ui/material_ui.dart`. Localized apps must also switch their localization delegates. See [Installation](../SKILL.md#1-installation).
- Raise the iOS deployment target to 15.0 and the Android `minSdk` to 24.
- Handle `CardType.verve` in every exhaustive `switch` over `CardType`. Numbers starting with 650002–650027 are now `CardType.verve` instead of `CardType.discover`. Numbers starting with 506099–506198 or 507865–507964 are now `CardType.verve` instead of `CardType.otherBrand`.
- Remove `isCvvFocused = data.isCvvFocused;` from `onCreditCardModelChange` and use `onCvvFocusChange: (bool hasFocus) => setState(() => isCvvFocused = hasFocus)` on `CreditCardForm` instead. Code that creates a `CreditCardModel` must also remove the fifth argument of its constructor.
- Pass the form's `expiryDate` as `MM/YY`, month first. Convert other formats such as `2030-05`.
- Check that the values passed to `CreditCardForm` are the current ones. Up to 4.x it only read them once, now it shows every change.
- Check the length in any custom `cardNumberValidator`. See [Validation](../SKILL.md#validation).

## Version 4.x

If upgrading from 3.x, also:

- Replace every `package:flutter_credit_card/<file>.dart` import, such as `credit_card_brand.dart`, with `package:flutter_credit_card/flutter_credit_card.dart`.
- Remove `themeColor`, `textColor`, `cursorColor` from `CreditCardForm` and use `Theme` instead.
- Move `cardNumberDecoration`, `expiryDateDecoration`, `cvvCodeDecoration` and `cardHolderDecoration` into `InputConfiguration`.
