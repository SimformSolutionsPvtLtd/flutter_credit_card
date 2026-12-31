import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../models/custom_card_type_icon.dart';
import 'constants.dart';
import 'enumerations.dart';

/// Uses the predefined prefixes from [AppConstants.cardNumPatterns] to match
/// with the prefix of the [cardNumber] in order to detect the [CardType].
/// Defaults to [CardType.otherBrand] if unable to detect a type.
///
/// Spaces and hyphens in the [cardNumber] are ignored. If it is masked, only
/// the digits before the mask are used, so `4111 **** **** 1111` is detected
/// but `**** 4242` is not.
CardType detectCCType(String cardNumber) {
  // Only the prefix is needed. The whole number can be too long to parse.
  cardNumber = AppConstants.cardPrefixRegex.stringMatch(
    cardNumber.replaceAll(AppConstants.cardSeparatorRegex, ''),
  )!;

  if (cardNumber.isEmpty) {
    return CardType.otherBrand;
  }

  final int firstDigit = int.parse(cardNumber.substring(0, 1));

  if (!AppConstants.cardNumPatterns.containsKey(firstDigit)) {
    return CardType.otherBrand;
  }

  final Map<List<int?>, CardType> cardNumPatternSubMap =
      AppConstants.cardNumPatterns[firstDigit]!;

  final int ccPatternNum = int.parse(cardNumber);

  for (final List<int?> range in cardNumPatternSubMap.keys) {
    int subPatternNum = ccPatternNum;

    if (range.length != 2 || range.first == null) {
      continue;
    }

    final int start = range.first!;
    final int? end = range.last;

    // Adjust the cardNumber prefix as per the length of start prefix range.
    final int startLen = start.toString().length;
    if (startLen < cardNumber.length) {
      subPatternNum = int.parse(cardNumber.substring(0, startLen));
    }

    if ((end == null && subPatternNum == start) ||
        ((subPatternNum <= (end ?? -double.maxFinite)) &&
            subPatternNum >= start)) {
      return cardNumPatternSubMap[range]!;
    }
  }

  return CardType.otherBrand;
}

/// Returns the input mask for the [cardNumber] based on its detected
/// [CardType]. Verve cards can have up to 19 digits, others up to 16.
///
/// The [cardNumber] must only contain digits.
String getCardNumberMask(String cardNumber) {
  return detectCCType(cardNumber) == CardType.verve
      ? AppConstants.verveCardNumberMask
      : AppConstants.cardNumberMask;
}

/// Returns the icon for the card type if detected else will return a
/// [SizedBox].
Widget getCardTypeImage({
  required List<CustomCardTypeIcon> customIcons,
  CardType? cardType,
}) {
  const Widget blankSpace = SizedBox.square(
    dimension: AppConstants.creditCardIconSize,
  );

  if (cardType == null) {
    return blankSpace;
  }

  return customIcons
      .firstWhere(
        (CustomCardTypeIcon element) => element.cardType == cardType,
        orElse: () {
          final bool isKnownCardType = AppConstants.cardTypeIconAsset
              .containsKey(cardType);

          return CustomCardTypeIcon(
            cardType: isKnownCardType ? cardType : CardType.otherBrand,
            cardImage: isKnownCardType
                ? Image.asset(
                    AppConstants.cardTypeIconAsset[cardType]!,
                    height: AppConstants.creditCardIconSize,
                    width: AppConstants.creditCardIconSize,
                    package: AppConstants.packageName,
                  )
                : blankSpace,
          );
        },
      )
      .cardImage;
}

class UpperCaseTextFormatter extends TextInputFormatter {
  const UpperCaseTextFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

/// Matches the start of an expiry date whose month has only one digit, like
/// `5/30`, `5`, `530` and `52030`, up to that digit.
final RegExp _oneDigitMonthRegex = RegExp(
  r'^[^0-9]*(?=[1-9][^0-9]|[2-9](?:(?:20)?[0-9]{2})?[^0-9]*$)',
);

/// Prepares an [expiryDate] for the `MM/YY` mask of the field, which only keeps
/// the first four digits.
///
/// Adds the leading zero to the month, so `5/30` does not become `53/0`, and
/// shortens a four-digit year, so `05/2030` does not become `05/20`. The month
/// has to come first. Other dates, like `28/12`, are not changed, so that the
/// validator can reject them.
String normalizeExpiryDate(String expiryDate) => _shortenYear(
  // Characters before the month, like spaces, are replaced by the zero.
  expiryDate.replaceFirst(_oneDigitMonthRegex, '0'),
);

String _shortenYear(String expiryDate) => expiryDate.replaceFirstMapped(
  RegExp(r'^([^0-9]*[0-9]{2}[^0-9]*)20(?=[0-9]{2}[^0-9]*$)'),
  (Match match) => match[1]!,
);

/// Applies [normalizeExpiryDate] before the mask of the field is applied.
///
/// An invalid month is not changed, so that the validator can report it.
class ExpiryDateFormatter extends TextInputFormatter {
  const ExpiryDateFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String oldText = oldValue.text;
    final String newText = newValue.text;

    // The whole month was deleted, like when changing 12/29 to 11/29. The mask
    // would move the year into the month, so clear the field.
    if (oldText.length - newText.length >= 2 &&
        newValue.selection.end == 0 &&
        oldText.endsWith(newText)) {
      return _valueOf('');
    }

    // A digit of the month was deleted, like when changing 12/30 to 11/30. The
    // mask would move the year into the month, so only keep the other digit.
    if (newText.length < oldText.length &&
        (newText.startsWith(RegExp('0[^0-9]')) ||
            (newText.startsWith(RegExp('[01]')) &&
                newValue.selection.end == 1))) {
      return _valueOf(newText[0]);
    }

    // Something was typed or pasted inside a complete month. The mask would move
    // the month into the year, so digits replace the ones after the cursor, and
    // another character, like a slash, is ignored.
    final int cursor = newValue.selection.end;
    final int added = newText.length - oldText.length;
    if (added >= 1 &&
        cursor >= added &&
        cursor <= 2 &&
        oldText.startsWith(RegExp('[0-9]{2}'))) {
      if (newText.startsWith(RegExp('[0-9]{${2 + added}}'))) {
        return _valueOf(
          newText.replaceRange(cursor, cursor + added, ''),
          cursor,
        );
      }
      if (added == 1 && !newText[cursor - 1].contains(RegExp('[0-9]'))) {
        return _valueOf(oldText, cursor - 1);
      }
    }

    // A month with two digits is complete, so typing the 1 of 28/12 after it
    // does not make it 02/81.
    final bool isMonthComplete =
        oldText.startsWith(RegExp('[0-9]{2}')) && newText.startsWith(oldText);
    final String text = isMonthComplete
        ? _shortenYear(newText)
        : normalizeExpiryDate(newText);

    if (text == newText) {
      return newValue;
    }

    // Without a cursor, or with the first digit of the month deleted and
    // replaced by a zero, where the cursor stays before that zero.
    if (cursor <= 0) {
      return _valueOf(text, cursor == 0 ? 0 : null);
    }

    // Only the text before the cursor was changed, so keep the same number of
    // characters after it.
    final int cursorFromEnd = newText.length - cursor;
    return _valueOf(text, max(0, text.length - cursorFromEnd));
  }

  /// A value with the cursor at [cursor], or at the end of the [text].
  TextEditingValue _valueOf(String text, [int? cursor]) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: cursor ?? text.length),
  );
}
