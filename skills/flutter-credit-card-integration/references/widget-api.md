# CreditCardWidget — full parameter reference

All parameters for `CreditCardWidget` (v5.x).

| Parameter | Type | Required | Default | Description |
|---|---|---|---|---|
| `cardNumber` | `String` | yes | — | Card number. Spaces, hyphens and masked numbers such as `**** 4242` are accepted. The type is detected from the digits before the mask, so set `cardType` if there are none |
| `expiryDate` | `String` | yes | — | Expiry date in `MM/YY` format |
| `cardHolderName` | `String` | yes | — | Holder name, shown on the front face only if `isHolderNameVisible` is `true` |
| `cvvCode` | `String` | yes | — | CVV shown on the back face |
| `showBackView` | `bool` | yes | — | `true` = flip to back (CVV face) |
| `onCreditCardWidgetChange` | `void Function(CreditCardBrand)` | yes | — | Called for the first brand and when the brand changes. Runs after the frame, so it can call `setState` |
| `bankName` | `String?` | no | `null` | Optional bank name on front |
| `animationDuration` | `Duration` | no | 500ms | Flip animation duration |
| `height` | `double?` | no | `null` | Card height; if null, based on the width in portrait and half the screen height in landscape |
| `width` | `double?` | no | `null` | Card width; fills parent if null |
| `textStyle` | `TextStyle?` | no | `null` | Replaces the default style of all text on the card except the bank name |
| `cardBgColor` | `Color` | no | `#1B447B` | Background color when no image or glassmorphism is set. Its alpha is ignored, use `glassmorphismConfig` for a see-through card |
| `obscureCardNumber` | `bool` | no | `true` | Mask all but the first 4 and last 4 digits |
| `obscureCardCvv` | `bool` | no | `true` | Mask CVV on back face |
| `obscureInitialCardNumber` | `bool` | no | `false` | Also mask the first 4 digits; needs `obscureCardNumber: true` |
| `labelCardHolder` | `String` | no | `'CARD HOLDER'` | Shown while the holder name is empty |
| `labelExpiredDate` | `String` | no | `'MM/YY'` | Shown while the expiry date is empty |
| `labelValidThru` | `String` | no | `'VALID\nTHRU'` | Label next to the expiry date |
| `cardType` | `CardType?` | no | `null` | Override the card type detected from the number |
| `isHolderNameVisible` | `bool` | no | `false` | Show holder name on card |
| `backgroundImage` | `String?` | no | `null` | Asset image path for card background; cannot be combined with `backgroundNetworkImage` |
| `backgroundNetworkImage` | `String?` | no | `null` | Image URL for card background; cannot be combined with `backgroundImage` |
| `glassmorphismConfig` | `Glassmorphism?` | no | `null` | Glassmorphism blur/gradient config |
| `isChipVisible` | `bool` | no | `true` | Show chip on front face |
| `isSwipeGestureEnabled` | `bool` | no | `true` | Flip the card on swipe or tap |
| `customCardTypeIcons` | `List<CustomCardTypeIcon>` | no | `[]` | Override icons for specific card types |
| `padding` | `double` | no | `16` | Space around the card on all sides |
| `chipColor` | `Color?` | no | `null` | Chip widget color |
| `frontCardBorder` | `BoxBorder?` | no | `null` | Border on front face |
| `backCardBorder` | `BoxBorder?` | no | `null` | Border on back face |
| `enableFloatingCard` | `bool` | no | `false` | Enable gyroscope/pointer float effect |
| `floatingConfig` | `FloatingConfig` | no | default | Float behavior configuration |

## CardType enum values

```dart
CardType.otherBrand
CardType.mastercard
CardType.visa
CardType.rupay
CardType.americanExpress
CardType.unionpay
CardType.discover
CardType.elo
CardType.hipercard
CardType.mir
CardType.verve // no built-in icon, provide one through customCardTypeIcons
```

## FloatingConfig fields

| Field | Type | Default | Description |
|---|---|---|---|
| `isGlareEnabled` | `bool` | `true` | Add a glare over the card |
| `isShadowEnabled` | `bool` | `true` | Add a shadow beneath the card |
| `shadowConfig` | `FloatingShadowConfig` | default | Shadow appearance |

## FloatingShadowConfig fields

| Field | Type | Default | Description |
|---|---|---|---|
| `offset` | `Offset` | `Offset(0, 8)` | Offset of the shadow from the card |
| `color` | `Color` | `Color(0x4D000000)` | Shadow color |
| `blurRadius` | `double` | `10` | Shadow blur radius |

## Glassmorphism fields

| Field | Type | Description |
|---|---|---|
| `blurX` | `double` | Horizontal blur radius |
| `blurY` | `double` | Vertical blur radius |
| `gradient` | `Gradient` | Card gradient, replaces `cardBgColor`; use semi-transparent colors. Hidden by an opaque background image |

`Glassmorphism.defaultConfig()` returns a preset. Place a colored or image background behind the card, as its default text is white.
