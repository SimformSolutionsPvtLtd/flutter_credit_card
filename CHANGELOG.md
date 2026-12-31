# [5.0.0](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/tree/5.0.0)

**Upgrading from 4.x?** Follow the [5.0.0 migration guide](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/blob/master/doc/documentation.md#migration-guide-for-version-5xx).

## Breaking changes

* Needs Flutter 3.47 and Dart 3.13, which means Android 7.0 (API 24) and iOS 15 or newer. ([205](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/205), [206](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/206))
* `CreditCardForm` now uses `material_ui`. Use its `MaterialApp`, `Scaffold` and `InputDecoration` with the form instead of the `flutter/material.dart` ones, or the form throws errors. Localized apps also need its localization delegates. ([205](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/205), [219](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/219))
* `isCvvFocused` is removed from `CreditCardModel`. Flip the card with the new `onCvvFocusChange` of `CreditCardForm`. ([230](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/230))
* `CardType.verve` is new. If you have a `switch` over `CardType` without a default case, add a case for it. ([210](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/210))

## Behaviour changes to check

* **Values you pass to the form:** `CreditCardForm` now shows new values of `cardNumber`, `expiryDate`, `cardHolderName` and `cvvCode` after its first build. Pass them back exactly as the form reports them. A masked or reformatted value replaces what the user typed. ([222](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/222))
* **CVV focus:** `onCreditCardModelChange` is no longer called when only the focus changes. ([230](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/230))
* **Card brand:** `onCreditCardWidgetChange` is called for the first brand and when the brand changes, instead of on every rebuild. ([229](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/229))
* **Expiry month:** when a user types `5`, `onCreditCardModelChange` receives `05` instead of `5`. ([213](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/213))
* **Verve cards:** numbers starting with 650002–650027 are no longer detected as Discover. There is no built-in Verve icon, so add one to `customCardTypeIcons`. ([210](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/210))
* **Card number length:** after a Verve number is entered, the field accepts up to 19 digits until it is cleared. If you use your own `cardNumberValidator`, check the length there. ([210](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/210))
* **JCB and Diners Club:** numbers starting with 35 or 36 are detected as `CardType.otherBrand` instead of American Express. ([214](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/214))
* **Long card numbers:** a number that is too long for one line of `CreditCardWidget` shrinks to fit instead of wrapping. ([210](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/210))
* **Widget tests:** card numbers with digits other than `0-9` now have an invisible character at each end (U+202D and U+202C). Use `find.textContaining` to find them. ([225](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/225))

## Added

* Verve cards with up to 19 digits. ([210](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/210), [#186](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/186))
* Swift Package Manager (SPM) support on iOS. CocoaPods still works. ([197](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/197))
* Wasm builds. ([208](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/208))

## Fixed

* **Android build:** it no longer fails because of an outdated `compileSdk`, which is now 36. ([206](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/206), [#193](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/193), [#200](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/200))
* **Floating card:** it follows the device's tilt on iOS, and removing or disabling one card no longer stops the others. ([203](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/203))
* **Expiry date:** dates like `5/30` and `05/2030` are read correctly when they are pasted, autofilled or passed as the initial `expiryDate`. ([213](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/213))
* **Editing the expiry month:** deleting, typing or pasting digits in the month no longer mixes them up with the year. Deleting its second digit, or the whole month, clears the year. ([213](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/213), [226](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/226))
* **Cursor:** it no longer jumps to the end when you edit the middle of the card number or the expiry month. ([224](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/224), [226](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/226))
* **Clearing the form:** the old card data no longer comes back when you clear it in `onFormComplete`, or right after you remove the focus from the CVV field. ([230](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/230))
* **Hidden fields:** the keyboard's Next action skips them, and the card flips back when the CVV field is hidden while it has focus. ([216](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/216), [221](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/221))
* **Callbacks:** the form always calls the latest `onCreditCardModelChange`, and calling `setState` in `onCreditCardWidgetChange` no longer throws an error. ([217](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/217), [229](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/229))
* **Masked and hyphenated card numbers:** `**** 4242` and `4111-1111-1111-1111` no longer throw an error in `CreditCardWidget`. ([215](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/215), [#135](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/135))
* **Obscured card numbers:** no star is missing in numbers without spaces, and digits of other scripts, like Arabic, are obscured too. ([218](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/218), [225](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/225))
* **Right-to-left apps:** the groups of the card number are shown in the correct order. ([225](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/225))
* The text controllers of `CreditCardForm` are disposed. ([223](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/223))

## Dependencies

* `material_ui` 1.x is new. ([205](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/205))
* The Android plugin uses built-in Kotlin. ([206](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/pull/206), [#199](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues/199))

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
