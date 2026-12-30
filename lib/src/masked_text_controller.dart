import 'package:flutter/widgets.dart';

class MaskedTextController extends TextEditingController {
  MaskedTextController({
    required this.mask,
    super.text,
    Map<String, RegExp>? translator,
  }) {
    this.translator = translator ?? MaskedTextController.getDefaultTranslator();

    addListener(() {
      final String previous = _lastUpdatedText;
      if (beforeChange(previous, text)) {
        updateText(text);
        afterChange(previous, text);
      } else {
        updateText(_lastUpdatedText);
      }
      if (selection.isCollapsed) {
        lastCursor = selection.end;
      }
    });

    updateText(text);
  }

  String mask;

  late Map<String, RegExp> translator;

  Function afterChange = (String previous, String next) {};
  Function beforeChange = (String previous, String next) {
    return true;
  };

  String _lastUpdatedText = '';

  /// The position of the cursor before the latest change, or before the text
  /// was selected.
  ///
  /// On iOS, backspace and forward delete can both select the character before
  /// they remove it. Then only this position tells them apart.
  int lastCursor = -1;

  void updateText(String text) {
    final String maskedText = _applyMask(mask, text);

    if (text == this.text && text != maskedText && selection.isValid) {
      // Keep the cursor after the same character. The mask can add or remove
      // characters before it, so apply it to that part of the text as well.
      final String textBeforeCursor = text.substring(0, selection.end);
      int cursor = _applyMask(mask, textBeforeCursor).length;

      // The mask added back a space or slash that forward delete removed. Only
      // backspace moves the cursor itself, so move it over the character here.
      final bool isForwardDelete =
          maskedText == _lastUpdatedText &&
          text.length < maskedText.length &&
          lastCursor == selection.end;
      if (isForwardDelete) {
        while (cursor < maskedText.length &&
            !translator.containsKey(mask[cursor])) {
          cursor++;
        }
      }

      value = TextEditingValue(
        text: maskedText,
        selection: TextSelection.collapsed(offset: cursor),
      );
    } else {
      this.text = maskedText;
    }

    _lastUpdatedText = this.text;
  }

  void updateMask(String mask, {bool moveCursorToEnd = true}) {
    this.mask = mask;
    updateText(text);

    if (moveCursorToEnd) {
      this.moveCursorToEnd();
    }
  }

  void moveCursorToEnd() {
    final String text = _lastUpdatedText;
    selection = TextSelection.fromPosition(TextPosition(offset: text.length));
  }

  @override
  set text(String newText) {
    if (super.text != newText) {
      super.text = newText;
      moveCursorToEnd();
    }
  }

  static Map<String, RegExp> getDefaultTranslator() {
    return <String, RegExp>{
      'A': RegExp(r'[A-Za-z]'),
      '0': RegExp(r'[0-9]'),
      '@': RegExp(r'[A-Za-z0-9]'),
      '*': RegExp(r'.*'),
    };
  }

  String _applyMask(String? mask, String value) {
    String result = '';

    int maskCharIndex = 0;
    int valueCharIndex = 0;

    while (true) {
      // if mask is ended, break.
      if (maskCharIndex == mask!.length) {
        break;
      }

      // if value is ended, break.
      if (valueCharIndex == value.length) {
        break;
      }

      final String maskChar = mask[maskCharIndex];
      final String valueChar = value[valueCharIndex];

      // value equals mask, just set
      if (maskChar == valueChar) {
        result += maskChar;
        valueCharIndex += 1;
        maskCharIndex += 1;
        continue;
      }

      // apply translator if match
      if (translator.containsKey(maskChar)) {
        if (translator[maskChar]!.hasMatch(valueChar)) {
          result += valueChar;
          maskCharIndex += 1;
        }

        valueCharIndex += 1;
        continue;
      }

      // not masked value, fixed char on mask
      result += maskChar;
      maskCharIndex += 1;
      continue;
    }

    return result;
  }
}
