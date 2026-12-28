import 'masked_text_controller.dart';
import 'utils/constants.dart';
import 'utils/helpers.dart';

/// A [MaskedTextController] that adjusts its mask, and so the maximum length
/// of the card number, to the card type detected from the entered digits.
class CardNumberController extends MaskedTextController {
  CardNumberController({String text = ''})
    : super(mask: getCardNumberMask(_digitsOf(text)), text: text) {
    // Runs before the mask is applied, so that a pasted or auto filled number
    // is not truncated by the mask of the previous card type.
    beforeChange = (String previous, String next) {
      final String nextDigits = _digitsOf(next);
      final String nextMask = getCardNumberMask(nextDigits);

      // Only widen the mask until the field is cleared. Otherwise, correcting
      // one of the leading digits of a 19-digit number would drop its last
      // digits. The validator rejects numbers too long for their card type.
      if (nextDigits.isEmpty || nextMask.length > mask.length) {
        mask = nextMask;
      }
      return true;
    };
  }

  static String _digitsOf(String text) =>
      text.replaceAll(AppConstants.nonDigitRegex, '');
}
