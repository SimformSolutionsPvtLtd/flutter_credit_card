# CreditCardForm — full parameter reference

All parameters for `CreditCardForm` (v5.x). The app must use `material_ui`.

| Parameter | Type | Required | Default | Description |
|---|---|---|---|---|
| `cardNumber` | `String` | yes | — | Card number in the field; a new value replaces the text |
| `expiryDate` | `String` | yes | — | Expiry date in the field, as `MM/YY`; a new value replaces the text |
| `cardHolderName` | `String` | yes | — | Holder name in the field; a new value replaces the text |
| `cvvCode` | `String` | yes | — | CVV in the field; a new value replaces the text |
| `onCreditCardModelChange` | `void Function(CreditCardModel)` | yes | — | Called when a value changes. Always passes the same mutable object, so copy its fields |
| `onCvvFocusChange` | `ValueChanged<bool>?` | no | `null` | Called when the CVV field gains or loses the focus, for example to flip the card. Remove the focus before removing the whole form, otherwise the lost focus is not reported |
| `formKey` | `GlobalKey<FormState>` | yes | — | Key of the form, for `validate()` |
| `inputConfiguration` | `InputConfiguration` | no | default | Decoration and text style of each field |
| `obscureNumber` | `bool` | no | `false` | Obscure the card number field |
| `obscureCvv` | `bool` | no | `false` | Obscure the CVV field |
| `isCardNumberVisible` | `bool` | no | `true` | Show the card number field |
| `isExpiryDateVisible` | `bool` | no | `true` | Show the expiry date field |
| `enableCvv` | `bool` | no | `true` | Show the CVV field |
| `isHolderNameVisible` | `bool` | no | `true` | Show the holder name field |
| `isCardHolderNameUpperCase` | `bool` | no | `false` | Convert the typed holder name to uppercase; a value passed by the app is not converted |
| `autovalidateMode` | `AutovalidateMode?` | no | `null` | Applied to every field |
| `cardNumberValidator` | `String? Function(String?)?` | no | built-in | Replaces the card number validation. The value contains spaces |
| `expiryDateValidator` | `String? Function(String?)?` | no | built-in | Replaces the expiry date validation |
| `cvvValidator` | `String? Function(String?)?` | no | built-in | Replaces the CVV validation |
| `cardHolderValidator` | `String? Function(String?)?` | no | none | Validates the holder name |
| `numberValidationMessage` | `String` | no | `'Please input a valid number'` | Error text of the built-in card number validation |
| `dateValidationMessage` | `String` | no | `'Please input a valid date'` | Error text of the built-in expiry date validation |
| `cvvValidationMessage` | `String` | no | `'Please input a valid CVV'` | Error text of the built-in CVV validation |
| `cardNumberKey` | `GlobalKey<FormFieldState<String>>?` | no | `null` | Key of the card number field |
| `expiryDateKey` | `GlobalKey<FormFieldState<String>>?` | no | `null` | Key of the expiry date field |
| `cvvCodeKey` | `GlobalKey<FormFieldState<String>>?` | no | `null` | Key of the CVV field |
| `cardHolderKey` | `GlobalKey<FormFieldState<String>>?` | no | `null` | Key of the holder name field |
| `onFormComplete` | `Function?` | no | `null` | Called when the last visible field is submitted. Takes no arguments and does not validate the form |
| `disableCardNumberAutoFillHints` | `bool` | no | `false` | Turn off autofill for the card number, for devices that show a text keyboard because of it |

## InputConfiguration fields

| Field | Type | Default |
|---|---|---|
| `cardNumberDecoration` | `InputDecoration` | label `Card Number`, hint `XXXX XXXX XXXX XXXX` |
| `expiryDateDecoration` | `InputDecoration` | label `Expiry Date`, hint `MM/YY` |
| `cvvCodeDecoration` | `InputDecoration` | label `CVV`, hint `XXX` |
| `cardHolderDecoration` | `InputDecoration` | label `Card Holder` |
| `cardNumberTextStyle` | `TextStyle?` | `null` |
| `expiryDateTextStyle` | `TextStyle?` | `null` |
| `cvvCodeTextStyle` | `TextStyle?` | `null` |
| `cardHolderTextStyle` | `TextStyle?` | `null` |
