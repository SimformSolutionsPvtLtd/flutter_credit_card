# [5.0.0](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/tree/5.0.0)

- **Breaking:** Minimum supported Flutter version is now 3.47.0, required by `material_ui`.
- **Breaking:** Minimum supported Dart version is now 3.13.0.
- **Breaking:** Use the `material_ui` package instead of the `flutter/material.dart` import deprecated in Flutter 3.47. Apps that use `CreditCardForm` must migrate to `material_ui`, including their `MaterialApp`, `Scaffold` and any `InputDecoration` passed to `InputConfiguration`. Otherwise the form throws errors. Localized apps must also use the localization delegates of `material_ui`.
- **Breaking:** Minimum supported iOS version is now 15.0, required by Flutter 3.47.
- **Breaking:** Minimum supported Android version is now 7.0 (API 24), Flutter's own default minimum.
- Fixed `CreditCardForm` showing or reporting a wrong expiry date when a date without a leading zero or with a four-digit year, like `5/30` or `05/2030`, is pasted, autofilled or passed as the initial `expiryDate`.
- The `expiryDate` of `CreditCardForm` must start with the month. For December 2028, pass `12/28`. Other formats, like `28/12`, are rejected by the default validator.
- When a user types an expiry month from 2 to 9, `onCreditCardModelChange` now receives it with the leading zero that the field shows. For example, typing `5` reports `05` instead of `5`.
- Deleting the second digit of the expiry month, or the whole month, now clears the year instead of moving it into the month.
- Fixed the cursor of the expiry date jumping to the end when the first digit of the month is deleted or the whole month is replaced. Deleting the `1` of `10/30` still clears the year.
- Digits typed or pasted inside a complete expiry month now replace the next ones, instead of moving the month into the year. Other characters, like a slash, are ignored there.
- Fixed Android build failure caused by an outdated `compileSdk`, now raised to 36 [#193](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/193), [#200](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/200).
- Fixed JCB (35) and Diners Club (36) card numbers being detected as American Express. They are now detected as `CardType.otherBrand`.
- Migrated the Android plugin to built-in Kotlin [#199](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/199).
- Fixed `CreditCardForm` calling the first `onCreditCardModelChange` it was given, even after a rebuild passes a new one.
- Added support for web builds compiled to WebAssembly (WASM).
- Added Swift Package Manager (SPM) support for iOS [#197](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/197). CocoaPods remains supported.
- Fixed the floating card not following the device's tilt on iOS [#203](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/203).
- Fixed the keyboard's Next action in `CreditCardForm` when the next field is hidden. It now moves to the next visible field, or completes the form and calls `onFormComplete` if there is none.
- Fixed removing or disabling a card stopping the tilt effect of the other floating cards [#203](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/203).
- Fixed `CreditCardWidget` throwing a `FormatException` for masked or hyphenated card numbers, like `**** 4242` or `4111-1111-1111-1111`, when `cardType` is not set [#135](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/135).
- Fixed a missing star when `CreditCardWidget` obscures a card number without spaces.
- Fixed `CreditCardWidget` not obscuring card numbers and CVVs with digits of other scripts, like Arabic or full-width digits.
- Fixed `CreditCardWidget` showing the groups of the card number in reverse order for Arabic digits, and for all digits in right-to-left apps. For card numbers with digits other than `0-9`, the shown text now starts with U+202D and ends with U+202C, so widget tests that look for the exact number with `find.text` must include them or use `find.textContaining`.
- Fixed the card staying flipped to the back when the CVV field of `CreditCardForm` is hidden while it has focus.
- Fixed `CreditCardForm` ignoring new values of `cardNumber`, `expiryDate`, `cardHolderName` and `cvvCode` after its first build, like when they are cleared.
- **Breaking:** Removed `isCvvFocused` from `CreditCardModel`. Flip the card with the new `onCvvFocusChange` of `CreditCardForm` instead: `onCvvFocusChange: (hasFocus) => setState(() => isCvvFocused = hasFocus)`. `onCreditCardModelChange` is no longer called when only the focus changes. Code that creates a `CreditCardModel` must also remove the fifth argument of its constructor.
- Fixed `CreditCardForm` bringing back the old card data when the app clears it in `onFormComplete`, or right after it removes the focus from the CVV field.
- Fixed `CreditCardForm` not disposing its text controllers.
- Fixed `CreditCardWidget` calling `onCreditCardWidgetChange` on every rebuild. It is now called for the first brand and when the brand changes.
- Fixed calling `setState` in `onCreditCardWidgetChange` throwing an error. The callback is now called after the frame instead of during the build.
- Fixed the cursor of `CreditCardForm` jumping to the end when the middle of the card number is edited, which made the next key change the wrong digits.
- **Breaking:** Added `CardType.verve`. Apps with an exhaustive `switch` over `CardType` must handle the new value. Card numbers starting with 650002–650027 are now detected as `CardType.verve` instead of `CardType.discover`, so they no longer show the Discover icon.
- Added support for 'verve' cards with up to 19 digits. There is no built-in Verve icon, provide one through `customCardTypeIcons` [#186](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/186).
- After a Verve number is entered, the card number field accepts up to 19 digits until it is cleared, even if the number is changed to another card type. The default validator rejects numbers that are too long for their card type. Apps with their own `cardNumberValidator`, or none, should check the length themselves.
- Added AI coding-agent skills for integrating the package. Install them with `dart run skills@ get`.

# [4.1.0](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/tree/4.1.0)

- Fixed floating event stream bad state exception [#157](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/157).
- Fixed Gyroscope initialization issue [#173](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/173).
- Fixed Namespace Not Found issue [#176](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/176).
- Fixed Gradle issues [#181](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/181).
- Added `isCardHolderNameUpperCase` to make card holder text field always accept uppercase [#174](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/174).
- Added support for 'mir' cards [#159](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/159).

# [4.0.1](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/tree/4.0.1)

- Fixed glare effect issue [#154](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/154).
- Added desktop support for example app [#155](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/155).

# [4.0.0+1](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/tree/4.0.0+1)

- Added web support for example app [#148](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/148).
- Added card float animation [#144](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/144).
- Fixed credit card padding in RTL [#139](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/139).
- Fixed [#138](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/138) 
  AutoValidateMode only applied to Card Number text field.
- Added dart 3 support [#146](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/146).
- Fixed package structure and improved code overall [#150](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/150).
- Fixed and improved card type detection logic [#151](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/151).
- [BREAKING] Fixed [#136](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/136)
  Application theme not applied to `CreditCardForm`. 
  - Removed `themeColor`, `textColor`, `cursorColor` from `CreditCardForm`. You can check example app
  to know how to apply those using `Theme`. 
- [BREAKING] Added `InputDecoration` class [#153](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/153).
  - The `cardNumberDecoration`, `expiryDateDecoration`, `cvvCodeDecoration`, and `cardHolderDecoration`
     properties are moved to the newly added `InputDecoration` class that also has `textStyle` properties
     for all the textFields of the `CreditCardForm`.

# [3.0.7](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/tree/3.0.7)

- Enhancement [#133](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/133) Add valid thru label customization.
- Enhancement [#142](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/142) Adding RuPay as card-type for users centric to India

# [3.0.6](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/tree/3.0.6)

- Add documentation for public apis.
- Fixed [#126](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/126) Add a flag to disable autofill hints for credit card number as workaround to fix incorrect keyboard.
- Enhancement [#129](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/129) Obscure initial character in credit card widget
- Enhancement [#131](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/131) Add a flag to enable/disable cvv in credit card form

# [3.0.5](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/tree/3.0.5)

- New card brands (Elo/Hipercard) was added [#109](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/109) 
- Enhancement [#111](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/111) Added Support for controlling the internal padding.
- Fixed [#112](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/112) Update bg color gradient.
- Added cardBorder parameter on CreditCardWidget widget.
- CreditCardWidget UI updated.

# [3.0.4](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/tree/3.0.4)

- Dependencies Upgraded [#97](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/97) 
- Fixed [#66](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/66) The expiry date on the cards should be based on the last day of that month.
- Fixed [#86](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/86) Added a custom validator to each TextField.
- Enhancement [#55](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/55) Added Support for optional function to execute onEditingComplete callback.
- Enhancement [#72](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/72) Automatically add leading 0 to expiry date when it starts with 2-9.
- Enhancement [#94](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/94) Allowing separate form field keys gives control to developer validating separate fields.

# [3.0.3](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/tree/3.0.3)

- Fixed [#47](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/47) - Added Bank name above card number
- Fixed [#6](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/6) - Initialize values

# [3.0.2](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/tree/3.0.2)

- Fixed [#73](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/73) - Pass AutovalidateMode to CreditCardForm
- Fixed [#82](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/82) - Added support to add network image as card background
- Fixed [#46](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/46) - Card number Regex issue for safari and web

# [3.0.1](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/tree/3.0.1)

- Fixed [#40](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/40) - Absence of focus node in credit_card_form.dart
- Fixed [#57](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/57) - Can we specify a custom card type logos
- License update from BSD 2-Clause "Simplified" to MIT

# 3.0.0

- Glassmorphism UI.
- Image background for card.
- Chip option for card.
- Card rotation on swipe gesture.
- Example with new changes

# 2.0.0

- Migrated to null safety.
- Fixed [#17](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/17) - Added translations for captions.
- Fixed [#16](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/16) - Validate Input card details.
- Fixed [15](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/15) - Change hint Color and enabled border color
- Fixed [#9](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/9) - change labelText and hintText
- Fixed [#2](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/2) - textfield validation

# 0.1.4
*   Feature : Added number and CVV obfuscation
*   Feature : Added input decorations
*   Feature : Added simple card input validations

# 0.1.3
*   Feature : Applied Default ThemeData.

# 0.1.2
*   Added CreditCard with Form Widget `CreditCardForm`.
*   Bug and Lint check fixes

# 0.1.1
*   Code Improvements

# 0.1.0
*   First Release
