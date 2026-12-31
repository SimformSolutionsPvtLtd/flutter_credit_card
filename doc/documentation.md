# Overview

Flutter Credit Card is a Flutter package that allows you to easily implement credit card UI with
card detection functionality. The package provides elegant and customizable credit card widgets for
your Flutter applications.


## Preview

| ![The example app showing credit card widget](https://raw.githubusercontent.com/SimformSolutionsPvtLtd/flutter_credit_card/master/readme_assets/preview.gif) | ![The example app showing card floating animation in mobile](https://raw.githubusercontent.com/SimformSolutionsPvtLtd/flutter_credit_card/master/readme_assets/credit_card_float_preview.gif) | ![The example app showing card floating animation in web](https://raw.githubusercontent.com/SimformSolutionsPvtLtd/flutter_credit_card/master/readme_assets/credit_card_float_cursor_preview.gif) |
|--------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Glass morphism and Card Background                                                                                                                           | Floating Card on Mobile                                                                                                                                                                       | Floating Card on Web                                                                                                                                                                              |


## Key Features

- Realistic credit card UI with front and back views
- Card number, expiry date, cardholder name, and CVV input
- Card brand detection (Visa, Mastercard, etc.)
- Glassmorphism effect support
- Floating card animation
- Custom card background options
- Form validation
- Highly customizable appearance

# Requirements

| Requirement | Minimum |
|-------------|---------|
| Flutter     | 3.47.0  |
| Dart        | 3.13.0  |
| iOS         | 15.0    |
| Android     | API 24  |

Swift Package Manager is supported on iOS. CocoaPods continues to work.

# Installation

Follow these steps to add the Flutter Credit Card package to your project:

## 1. Add dependencies to `pubspec.yaml`

Get the latest version from the 'Installing' tab on [pub.dev](https://pub.dev/packages/flutter_credit_card/install)

```yaml
dependencies:
  flutter_credit_card: <latest_version>
  material_ui: ^1.0.0
```

`CreditCardForm` requires your app to use [material_ui](https://pub.dev/packages/material_ui) instead of
`package:flutter/material.dart`. See the [Version 5.x.x migration guide](#migration-guide-for-version-5xx).

## 2. Run flutter pub get

```bash
flutter pub get
```

## 3. Import the packages

```dart
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:material_ui/material_ui.dart';
```

Now you're ready to use the Flutter Credit Card package in your project!

# Migration Guides

## Migration guide for Version 5.x.x

This guide will help you migrate your app from version 4.x.x to version 5.x.x.

### Minimum Flutter and Dart versions

Version 5.x.x needs Flutter 3.47.0 or newer and Dart 3.13.0 or newer. Upgrade Flutter before updating
the package:

```bash
flutter upgrade
```

### Minimum iOS and Android versions

Raise your iOS deployment target to 15.0:

```ruby
# ios/Podfile
platform :ios, '15.0'
```

Set your Android `minSdk` to 24 or higher.

You do not need to change native code, unless your app registers the plugin itself instead of using
the generated plugin registrant.

### Moving to `material_ui`

`CreditCardForm` now uses the `material_ui` package. It throws errors in apps whose `MaterialApp` and
`Scaffold` still come from `package:flutter/material.dart`.

Add the package and let `dart fix` update your imports:

```bash
flutter pub add material_ui
dart fix --apply --code=migrate_design_widgets
```

**Before (4.x.x):**
```dart
import 'package:flutter/material.dart';
```

**After (5.x.x):**
```dart
import 'package:material_ui/material_ui.dart';
```

This also covers the Material types you pass to the form, such as the `InputDecoration`s of
`InputConfiguration`.

`CreditCardWidget` on its own still works without this, but it won't pick up your app's theme.

#### Keeping the old `MaterialApp` for now

If you can't move the whole app yet, add the `material_ui` localizations to the ones your
`MaterialApp` already has, and use the `material_ui` `Theme` and `Scaffold` on the screen with the
form. Set the form's theme on that `Theme`. The `InputDecoration`s you pass to `InputConfiguration`
must also come from `material_ui`, or your app won't compile:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:material_ui/material_ui.dart' as mui;

MaterialApp(
  localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
    // The delegates your app already has.
    // ...
    ...mui.GlobalMaterialLocalizations.delegates,
  ],
  home: mui.Theme(
    data: mui.ThemeData(),
    child: mui.Scaffold(
      body: CreditCardForm(
        // ...
        inputConfiguration: const InputConfiguration(
          cardNumberDecoration: mui.InputDecoration(labelText: 'Number'),
        ),
      ),
    ),
  ),
)
```

#### Widgets that still use `package:flutter/material.dart`

After you move to `material_ui`, some widgets, like the ones from other packages, may still use
`package:flutter/material.dart`. Wrap them in `MaterialUiCompatibilityBridge`, which gives them a
theme and localizations.

Widgets like `TextField` and `InkWell` also need a `Material` from `package:flutter/material.dart`
around them, or they throw a "No Material widget found" error. You can skip it if they are already
inside a `Scaffold` or `Material` from that library:

```dart
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';

MaterialUiCompatibilityBridge(
  child: legacy.Material(
    child: legacy.TextField(),
  ),
)
```

### Localized apps

If your app is localized, also switch to the localization delegates of `material_ui`. With the ones
from `flutter_localizations`, `CreditCardForm` throws a "No MaterialLocalizations found" error in
languages other than English.

`material_ui` has its own `GlobalMaterialLocalizations`. Use it instead of the one from
`package:flutter_localizations`. Its `delegates` also cover `cupertino_ui` and the widgets library,
but not `package:flutter/cupertino.dart`. For widgets that still use the `package:flutter` versions,
see [the section above](#widgets-that-still-use-packagefluttermaterialdart).

Remove the `flutter_localizations` import from the file with your `MaterialApp`, as importing both
gives an `ambiguous_import` error:

**Before (4.x.x):**
```dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

MaterialApp(
  localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: const <Locale>[Locale('en'), Locale('de')],
  // ...
)
```

**After (5.x.x):**
```dart
import 'package:material_ui/material_ui.dart';

MaterialApp(
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  supportedLocales: const <Locale>[Locale('en'), Locale('de')],
  // ...
)
```

If you use Flutter's `gen-l10n`, it depends on your Flutter version:

- **Flutter 3.50.2 or newer:** keep passing `AppLocalizations.localizationsDelegates`. Run
  `flutter gen-l10n` again after adding `material_ui` to your app's `dependencies`, so that the
  generated code uses its delegates.
- **Older versions:** the generated list contains the delegates from `flutter_localizations`. List
  the delegates yourself:

```dart
localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
],
```

### Flipping the card with `onCvvFocusChange`

`isCvvFocused` was removed from `CreditCardModel`. Use the new `onCvvFocusChange` callback of
`CreditCardForm` instead:

**Before (4.x.x):**
```dart
CreditCardForm(
  // ...
  onCreditCardModelChange: (CreditCardModel data) {
    setState(() {
      cardNumber = data.cardNumber;
      expiryDate = data.expiryDate;
      cardHolderName = data.cardHolderName;
      cvvCode = data.cvvCode;
      isCvvFocused = data.isCvvFocused;
    });
  },
)
```

**After (5.x.x):**
```dart
CreditCardForm(
  // ...
  onCreditCardModelChange: (CreditCardModel data) {
    setState(() {
      cardNumber = data.cardNumber;
      expiryDate = data.expiryDate;
      cardHolderName = data.cardHolderName;
      cvvCode = data.cvvCode;
    });
  },
  onCvvFocusChange: (bool hasFocus) => setState(() => isCvvFocused = hasFocus),
)
```

`onCreditCardModelChange` is no longer called when only the focus of the CVV field changes.

If you create a `CreditCardModel` yourself, remove its last argument, `isCvvFocused`.

### Values passed back to `CreditCardForm`

Pass `cardNumber`, `expiryDate`, `cardHolderName` and `cvvCode` back exactly as
`onCreditCardModelChange` gives them to you. Do not mask or reformat them.

Before, the form ignored changes to these values. Now it shows them in its fields, so a reformatted
value replaces what the user typed:

| The user types | You pass back | The field shows |
|---|---|---|
| `05/30` | `2030-05` | `20/30` |
| `4242 4242 4242 4242` | `**** 4242` | `4242` |

If you need another format, convert the values when you save or send them.

### Card brand callback

`onCreditCardWidgetChange` used to be called on every rebuild. It is now called once for the first
brand, and again only when the brand changes.

It is also called after the frame, so you can call `setState` in it. Before, this threw an error. If
you delayed your `setState` with `addPostFrameCallback`, you can remove that.

### Expiry month with a leading zero

When a user types `5` as the month, `onCreditCardModelChange` now gives you `05` instead of `5`, the
same as the field shows. If you add the zero yourself, remove that.

The `expiryDate` you pass to the form must start with the month. For December 2028, pass `12/28`.

### New card type `CardType.verve`

- If you have a `switch` over `CardType` without a default case, add a case for `CardType.verve`.
- Verve card numbers can have up to 19 digits, instead of 16. After a Verve number is entered, the
  field accepts up to 19 digits for any card type until it is cleared. If you use your own
  `cardNumberValidator`, check the length there.
- The package has no Verve icon, so the card shows none. To show one, add it to
  [`customCardTypeIcons`](#custom-card-type-icons).

### Card numbers detected as another type

| Card number starts with | 4.x.x | 5.x.x |
|---|---|---|
| `650002`–`650027` | `CardType.discover` | `CardType.verve` |
| `506099`–`506198`, `507865`–`507964` | `CardType.otherBrand` | `CardType.verve` |
| `35` (JCB), `36` (Diners Club) | `CardType.americanExpress` | `CardType.otherBrand` |

To show a type of your choice, set [`cardType`](#card-type) on `CreditCardWidget`.

### Card numbers on `CreditCardWidget`

A card number that is too long for one line now shrinks to fit, instead of wrapping to a second line.

If you show card numbers with digits other than `0-9`, like Arabic digits, the text now has an
invisible character at each end, which keeps the groups in order. In widget tests, find it with
`find.textContaining` instead of `find.text`.

## Migration guide for Version 4.x.x

If you're updating from an earlier version to version 4.x.x, please note the following changes:

### Removed Properties

The following properties have been removed from `CreditCardForm` due to changes in how the package detects and applies application themes:
- `themeColor`
- `textColor`
- `cursorColor`

These properties are now managed through the Flutter application's theme. Please check the example app to learn how to apply these styles using the `Theme` widget.

### Relocated Properties

The following properties have been moved to the newly added `InputConfiguration` class:
- `cardNumberDecoration`
- `expiryDateDecoration`
- `cvvCodeDecoration`
- `cardHolderDecoration`

Additionally, the `InputConfiguration` class now includes `textStyle` properties for all the textFields of the `CreditCardForm`.

### Example Migration

Before (version 3.x.x):
```dart
CreditCardForm(
  formKey: formKey,
  cardNumber: cardNumber,
  expiryDate: expiryDate,
  cardHolderName: cardHolderName,
  cvvCode: cvvCode,
  onCreditCardModelChange: (CreditCardModel data) {},
  themeColor: Colors.blue,
  textColor: Colors.black,
  cursorColor: Colors.red,
  cardNumberDecoration: InputDecoration(
    border: OutlineInputBorder(),
    labelText: 'Number',
    hintText: 'XXXX XXXX XXXX XXXX',
  ),
  expiryDateDecoration: InputDecoration(
    border: OutlineInputBorder(),
    labelText: 'Expired Date',
    hintText: 'XX/XX',
  ),
  cvvCodeDecoration: InputDecoration(
    border: OutlineInputBorder(),
    labelText: 'CVV',
    hintText: 'XXX',
  ),
  cardHolderDecoration: InputDecoration(
    border: OutlineInputBorder(),
    labelText: 'Card Holder',
  ),
),
```

After (version 4.x.x):
```dart
Theme(
  data: ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      primary: Colors.blue,
    ),
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: Colors.black),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Colors.red,
    ),
  ),
  child: CreditCardForm(
    formKey: formKey,
    cardNumber: cardNumber,
    expiryDate: expiryDate,
    cardHolderName: cardHolderName,
    cvvCode: cvvCode,
    onCreditCardModelChange: (CreditCardModel data) {},
    inputConfiguration: InputConfiguration(
      cardNumberDecoration: InputDecoration(
        border: OutlineInputBorder(),
        labelText: 'Number',
        hintText: 'XXXX XXXX XXXX XXXX',
      ),
      expiryDateDecoration: InputDecoration(
        border: OutlineInputBorder(),
        labelText: 'Expired Date',
        hintText: 'XX/XX',
      ),
      cvvCodeDecoration: InputDecoration(
        border: OutlineInputBorder(),
        labelText: 'CVV',
        hintText: 'XXX',
      ),
      cardHolderDecoration: InputDecoration(
        border: OutlineInputBorder(),
        labelText: 'Card Holder',
      ),
      // New text style properties
      cardNumberTextStyle: TextStyle(
        fontSize: 16,
        color: Colors.black,
      ),
      cardHolderTextStyle: TextStyle(
        fontSize: 16,
        color: Colors.black,
      ),
      expiryDateTextStyle: TextStyle(
        fontSize: 16,
        color: Colors.black,
      ),
      cvvCodeTextStyle: TextStyle(
        fontSize: 16,
        color: Colors.black,
      ),
    ),
  ),
)
```

### Handling Theme and Cursor Color

From version 4.x.x onwards, you should use Flutter's theming system to handle colors:

```dart
Theme(
  data: ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      primary: Colors.blue,           // Used for focus and active states
    ),
    inputDecorationTheme: InputDecorationTheme(
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.blue),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Colors.red,        // Cursor color
    ),
  ),
  child: CreditCardForm(
    // Your form configuration
  ),
)
```

For more details, please check the example app in the repository.

# Basic Usage

This guide covers the basic implementation of the Flutter Credit Card package in your Flutter application.

## CreditCardWidget

The `CreditCardWidget` is used to display a credit card with the provided information.

### Basic Implementation

```dart
CreditCardWidget(
  cardNumber: cardNumber,         // Required: Card number string
  expiryDate: expiryDate,         // Required: Expiry date string (MM/YY format)
  cardHolderName: cardHolderName, // Required: Cardholder name string
  cvvCode: cvvCode,               // Required: CVV code string
  showBackView: isCvvFocused,     // Required: Show back view when CVV is in focus
  onCreditCardWidgetChange: (CreditCardBrand brand) {
    // Called for the first brand and when the brand changes. You can call
    // setState here.
  },
),
```

## CreditCardForm

The `CreditCardForm` is used to collect credit card information from the user.

### Basic Implementation

```dart
CreditCardForm(
  formKey: formKey,               // Required: Form key for validation
  cardNumber: cardNumber,         // Required: Card number string
  expiryDate: expiryDate,         // Required: Expiry date string
  cardHolderName: cardHolderName, // Required: Cardholder name string
  cvvCode: cvvCode,               // Required: CVV code string
  onCreditCardModelChange: (CreditCardModel data) {
    // Required: Callback to handle form changes
    setState(() {
      cardNumber = data.cardNumber;
      expiryDate = data.expiryDate;
      cardHolderName = data.cardHolderName;
      cvvCode = data.cvvCode;
    });
  },
  // Flips the card when the CVV field gains or loses the focus
  onCvvFocusChange: (bool hasFocus) => setState(() => isCvvFocused = hasFocus),
),
```

To change or clear a field from your code, rebuild the form with a new value, for example
`cardNumber: ''`. The form shows the new value without calling `onCreditCardModelChange`.

Pass the `expiryDate` as `MM/YY` while its field is visible. If your app stores it in another format,
for example `2030-05`, convert it before passing it back to the form.

If your app passes a reported value back late, for example after saving it, the form keeps what the
user has typed since then. This works for up to 2 seconds. During that time, a value that the user
entered before, including an empty one, can be ignored.

## Complete Example

For a complete basic example, combine both widgets:

```dart
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(MaterialApp(home: CreditCardPage()));

class CreditCardPage extends StatefulWidget {
  @override
  _CreditCardPageState createState() => _CreditCardPageState();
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
      appBar: AppBar(title: Text('Flutter Credit Card')),
      body: Column(
        children: [
          CreditCardWidget(
            cardNumber: cardNumber,
            expiryDate: expiryDate,
            cardHolderName: cardHolderName,
            cvvCode: cvvCode,
            showBackView: isCvvFocused,
            onCreditCardWidgetChange: (CreditCardBrand brand) {},
          ),
          Expanded(
            child: SingleChildScrollView(
              child: CreditCardForm(
                formKey: formKey,
                cardNumber: cardNumber,
                expiryDate: expiryDate,
                cardHolderName: cardHolderName,
                cvvCode: cvvCode,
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
            ),
          ),
        ],
      ),
    );
  }
}
```

# Advanced Usage

This guide covers advanced customization options for the Flutter Credit Card package.

## CreditCardWidget - Advanced Customization

### Custom Card Appearance

```dart
CreditCardWidget(
  // Required parameters
  cardNumber: cardNumber,
  expiryDate: expiryDate,
  cardHolderName: cardHolderName,
  cvvCode: cvvCode,
  showBackView: isCvvFocused,
  onCreditCardWidgetChange: (CreditCardBrand brand) {},
  
  // Optional parameters for customization
  bankName: 'Name of the Bank',
  cardBgColor: Colors.black87,
  height: 175,
  width: MediaQuery.of(context).size.width,
  textStyle: TextStyle(color: Colors.yellowAccent),
  padding: 16,
  isHolderNameVisible: false,
  obscureCardNumber: true,
  obscureInitialCardNumber: false,
  obscureCardCvv: true,
  isChipVisible: true,
  isSwipeGestureEnabled: true,
  animationDuration: Duration(milliseconds: 1000),
  frontCardBorder: Border.all(color: Colors.grey),
  backCardBorder: Border.all(color: Colors.grey),
  chipColor: Colors.red,
),
```

### Custom Card Background

```dart
CreditCardWidget(
  // Required parameters
  // ...
  
  // Background options
  cardBgColor: Colors.transparent, // When using background image
  backgroundImage: 'assets/card_bg.png',
  // OR
  backgroundNetworkImage: 'https://www.xyz.com/card_bg.png',
),
```

### Custom Labels

```dart
CreditCardWidget(
  // Required parameters
  // ...
  
  // Custom labels
  labelCardHolder: 'CARD OWNER',
  labelValidThru: 'VALID\nUNTIL',
  labelExpiredDate: 'MM/YY',
),
```

### Card Type

The card type is detected from the card number. Set `cardType` to override it:

```dart
CreditCardWidget(
  // Required parameters
  // ...

  cardType: CardType.mastercard,
),
```

### Custom Card Type Icons

```dart
CreditCardWidget(
  // Required parameters
  // ...
  
  customCardTypeIcons: <CustomCardTypeIcon>[
    CustomCardTypeIcon(
      cardType: CardType.mastercard,
      cardImage: Image.asset(
        'assets/mastercard.png',
        height: 48,
        width: 48,
      ),
    ),
    CustomCardTypeIcon(
      cardType: CardType.visa,
      cardImage: Image.asset(
        'assets/visa.png',
        height: 48,
        width: 48,
      ),
    ),
  ],
),
```

## Glassmorphism Effect

### Default Glassmorphism Configuration

```dart
CreditCardWidget(
  // Required parameters
  // ...
  
  glassmorphismConfig: Glassmorphism.defaultConfig(),
),
```

### Custom Glassmorphism Configuration

```dart
CreditCardWidget(
  // Required parameters
  // ...
  
  glassmorphismConfig: Glassmorphism(
    blurX: 10.0,
    blurY: 10.0,
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Colors.grey.withAlpha(20),
        Colors.white.withAlpha(20),
      ],
      stops: const <double>[
        0.3,
        0,
      ],
    ),
  ),
),
```

## Floating Card Effect

> Note: The floating card animation is currently not supported in mobile browsers.

### Default Floating Configuration

```dart
CreditCardWidget(
  // Required parameters
  // ...
  
  enableFloatingCard: true,
),
```

### Custom Floating Configuration

```dart
CreditCardWidget(
  // Required parameters
  // ...
  
  enableFloatingCard: true,
  floatingConfig: FloatingConfig(
    isGlareEnabled: true,
    isShadowEnabled: true,
    shadowConfig: FloatingShadowConfig(
      offset: Offset(10, 10),
      color: Colors.black.withValues(alpha: 0.5),
      blurRadius: 15,
    ),
  ),
),
```

## CreditCardForm - Advanced Customization

### Custom Validation

```dart
CreditCardForm(
  // Required parameters
  // ...
  
  // Custom validators
  cardNumberValidator: (String? cardNumber) {
    if (cardNumber == null || cardNumber.isEmpty) {
      return 'Please enter card number';
    }
    // Add more validation logic, including a length check. After a Verve number
    // is entered, the field accepts up to 19 digits until it is cleared, even
    // if the number is changed to another card type.
    return null; // Return null for valid input
  },
  expiryDateValidator: (String? expiryDate) {
    if (expiryDate == null || expiryDate.isEmpty) {
      return 'Please enter expiry date';
    }
    // Add more validation logic
    return null;
  },
  cvvValidator: (String? cvv) {
    if (cvv == null || cvv.isEmpty) {
      return 'Please enter CVV';
    }
    // Add more validation logic
    return null;
  },
  cardHolderValidator: (String? cardHolderName) {
    if (cardHolderName == null || cardHolderName.isEmpty) {
      return 'Please enter card holder name';
    }
    // Add more validation logic
    return null;
  },
),
```

### Validation Messages

To keep the built-in validation and change only the error text:

```dart
CreditCardForm(
  // Required parameters
  // ...

  cvvValidationMessage: 'Please input a valid CVV',
  dateValidationMessage: 'Please input a valid date',
  numberValidationMessage: 'Please input a valid number',
),
```

These messages are not used for a field that has a custom validator.

### Hiding the Form

If a button of your app hides the form but keeps the card, remove the focus before hiding the form.
Otherwise the form can not report that the CVV field lost the focus, and the card stays on its back.

```dart
ElevatedButton(
  onPressed: () {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => isFormVisible = false);
  },
  child: const Text('Pay'),
),
```

### Form Field Keys

Pass a `GlobalKey<FormFieldState<String>>` to access the state of an individual field:

```dart
CreditCardForm(
  // Required parameters
  // ...

  cardNumberKey: cardNumberKey,
  expiryDateKey: expiryDateKey,
  cvvCodeKey: cvvCodeKey,
  cardHolderKey: cardHolderKey,
),
```

### Custom Input Decoration

```dart
CreditCardForm(
  // Required parameters
  // ...
  
  inputConfiguration: const InputConfiguration(
    cardNumberDecoration: InputDecoration(
      border: OutlineInputBorder(),
      labelText: 'Number',
      hintText: 'XXXX XXXX XXXX XXXX',
    ),
    expiryDateDecoration: InputDecoration(
      border: OutlineInputBorder(),
      labelText: 'Expired Date',
      hintText: 'XX/XX',
    ),
    cvvCodeDecoration: InputDecoration(
      border: OutlineInputBorder(),
      labelText: 'CVV',
      hintText: 'XXX',
    ),
    cardHolderDecoration: InputDecoration(
      border: OutlineInputBorder(),
      labelText: 'Card Holder',
    ),
    cardNumberTextStyle: TextStyle(
      fontSize: 16,
      color: Colors.black,
    ),
    cardHolderTextStyle: TextStyle(
      fontSize: 16,
      color: Colors.black,
    ),
    expiryDateTextStyle: TextStyle(
      fontSize: 16,
      color: Colors.black,
    ),
    cvvCodeTextStyle: TextStyle(
      fontSize: 16,
      color: Colors.black,
    ),
  ),
),
```

### Field Visibility Control

```dart
CreditCardForm(
  // Required parameters
  // ...
  
  // Control field visibility
  isHolderNameVisible: true,
  isCardNumberVisible: true,
  isExpiryDateVisible: true,
  enableCvv: true,
),
```

### Other Customizations

```dart
CreditCardForm(
  // Required parameters
  // ...
  
  // Additional configurations
  obscureCvv: true,
  obscureNumber: true,
  isCardHolderNameUpperCase: true,
  disableCardNumberAutoFillHints: false,
  autovalidateMode: AutovalidateMode.always,
  
  // Form completion callback
  onFormComplete: () {
    // Called when the user submits the last field. The form is not
    // validated automatically, so validate it here if needed.
    if (formKey.currentState?.validate() ?? false) {
      print('Form is valid');
    }
  },
),
```

> Note: Not all customizations need to be applied at once. Choose the ones that fit your requirements.


# Contributors

## Main Contributors

| ![Vatsal Tanna](https://avatars.githubusercontent.com/u/25323183?s=200) | ![Sanket Kachchela](https://avatars.githubusercontent.com/u/20923896?s=200) | ![Shweta Chauhan](https://avatars.githubusercontent.com/u/63042002?s=200) | ![Kavan Trivedi](https://avatars.githubusercontent.com/u/97207242?s=200) | ![Ujas Majithiya](https://avatars.githubusercontent.com/u/56400956?s=200) | ![Aditya Chavda](https://avatars.githubusercontent.com/u/41247722?s=200) | ![Sahil Totala](https://avatars.githubusercontent.com/u/81063988?s=200) | ![Japan Shah](https://avatars.githubusercontent.com/u/64722088?s=200) | ![Yash Dhrangdhariya](https://avatars.githubusercontent.com/u/72062416?s=200) |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| [Vatsal Tanna](https://github.com/vatsaltanna) | [Sanket Kachchela](https://github.com/SanketKachhela) | [Shweta Chauhan](https://github.com/shwetachauhan-simform) | [Kavan Trivedi](https://github.com/kavantrivedi) | [Ujas Majithiya](https://github.com/Ujas-Majithiya) | [Aditya Chavda](https://github.com/aditya-chavda) | [Sahil Totala](https://github.com/Flamingloon) | [Japan Shah](https://github.com/japanshah17) | [Yash Dhrangdhariya](https://github.com/Yash-Dhrangdhariya) |

## How to Contribute

We welcome contributions from the community! Here's how you can help:

1. **Fork the repository**: Fork the [flutter_credit_card repository](https://github.com/simformsolutions/flutter_credit_card) on GitHub.

2. **Clone your fork**: Clone your fork to your local machine.

3. **Create a branch**: Create a new branch for your contribution.

4. **Make changes**: Make your changes or additions to the code.

5. **Test**: Make sure to test your changes thoroughly.

6. **Commit changes**: Commit your changes with a clear commit message.

7. **Push to your fork**: Push your changes to your fork.

8. **Create a pull request**: Create a pull request from your fork to the original repository.

## Code of Conduct

Please be respectful and considerate of others when contributing to this project.

## Credit

- This package's flip animation is inspired from this [Dribbble](https://dribbble.com/shots/2187649-Credit-card-Checkout-flow-AMEX) art.
- This package's float animation is inspired from the [Motion](https://pub.dev/packages/motion) flutter package.

## More Resources from Simform

- Check out our other available [awesome mobile libraries](https://github.com/SimformSolutionsPvtLtd/Awesome-Mobile-Libraries)

# License

```
MIT License

Copyright (c) 2021 Simform Solutions

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## License Change Notice

Please note that the license for Flutter Credit Card has been updated from BSD 2-Clause "Simplified" to MIT License on 28/09/2021.
