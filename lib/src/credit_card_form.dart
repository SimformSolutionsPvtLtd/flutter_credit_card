import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../flutter_credit_card.dart';
import 'card_number_controller.dart';
import 'masked_text_controller.dart';
import 'utils/constants.dart';
import 'utils/helpers.dart';
import 'utils/typedefs.dart';
import 'utils/validators.dart';

class CreditCardForm extends StatefulWidget {
  const CreditCardForm({
    required this.cardNumber,
    required this.expiryDate,
    required this.cardHolderName,
    required this.cvvCode,
    required this.onCreditCardModelChange,
    required this.formKey,
    this.obscureCvv = false,
    this.obscureNumber = false,
    this.inputConfiguration = const InputConfiguration(),
    this.cardNumberKey,
    this.cardHolderKey,
    this.expiryDateKey,
    this.cvvCodeKey,
    this.cvvValidationMessage = AppConstants.cvvValidationMessage,
    this.dateValidationMessage = AppConstants.dateValidationMessage,
    this.numberValidationMessage = AppConstants.numberValidationMessage,
    this.isHolderNameVisible = true,
    this.isCardNumberVisible = true,
    this.isExpiryDateVisible = true,
    this.enableCvv = true,
    this.autovalidateMode,
    this.cardNumberValidator,
    this.expiryDateValidator,
    this.cvvValidator,
    this.cardHolderValidator,
    this.onFormComplete,
    this.onCvvFocusChange,
    this.disableCardNumberAutoFillHints = false,
    this.isCardHolderNameUpperCase = false,
    super.key,
  });

  /// A string indicating card number in the text field.
  final String cardNumber;

  /// A string indicating expiry date in the text field.
  ///
  /// Pass it as `MM/YY` while the field is visible. In other formats, like
  /// `2030-05`, the field takes the first digits as the month.
  final String expiryDate;

  /// A string indicating card holder name in the text field.
  final String cardHolderName;

  /// A string indicating cvv code in the text field.
  final String cvvCode;

  /// Error message string when invalid cvv is entered.
  final String cvvValidationMessage;

  /// Error message string when invalid expiry date is entered.
  final String dateValidationMessage;

  /// Error message string when invalid credit card number is entered.
  final String numberValidationMessage;

  /// Provides callback when there is any change in [CreditCardModel].
  final CCModelChangeCallback onCreditCardModelChange;

  /// When enabled cvv gets hidden with obscuring characters. Defaults to
  /// false.
  final bool obscureCvv;

  /// When enabled credit card number get hidden with obscuring characters.
  /// Defaults to false.
  final bool obscureNumber;

  /// Allow editing the holder name by enabling this in the credit card form.
  /// Defaults to true.
  final bool isHolderNameVisible;

  /// Allow editing the credit card number by enabling this in the credit
  /// card form. Defaults to true.
  final bool isCardNumberVisible;

  /// Allow editing the cvv code by enabling this in the credit card form.
  /// Defaults to true.
  final bool enableCvv;

  /// Allows editing the expiry date by enabling this in the credit
  /// card form. Defaults to true.
  final bool isExpiryDateVisible;

  /// A form state key for this credit card form.
  final GlobalKey<FormState> formKey;

  /// Provides a callback when text field provides callback in
  /// [onEditingComplete].
  final Function? onFormComplete;

  /// Called when the cvv field gains or loses the focus, for example to flip
  /// the card with [CreditCardWidget.showBackView].
  ///
  /// Remove the focus before removing the whole form while the cvv field has it.
  /// Otherwise the lost focus is not reported.
  final ValueChanged<bool>? onCvvFocusChange;

  /// A FormFieldState key for card number text field.
  final GlobalKey<FormFieldState<String>>? cardNumberKey;

  /// A FormFieldState key for card holder text field.
  final GlobalKey<FormFieldState<String>>? cardHolderKey;

  /// A FormFieldState key for expiry date text field.
  final GlobalKey<FormFieldState<String>>? expiryDateKey;

  /// A FormFieldState key for cvv code text field.
  final GlobalKey<FormFieldState<String>>? cvvCodeKey;

  /// Provides [InputDecoration] and [TextStyle] to [CreditCardForm]'s [TextField].
  final InputConfiguration inputConfiguration;

  /// Used to configure the auto validation of [FormField] and [Form] widgets.
  final AutovalidateMode? autovalidateMode;

  /// A validator for card number text field.
  final ValidationCallback? cardNumberValidator;

  /// A validator for expiry date text field.
  final ValidationCallback? expiryDateValidator;

  /// A validator for cvv code text field.
  final ValidationCallback? cvvValidator;

  /// A validator for card holder text field.
  final ValidationCallback? cardHolderValidator;

  /// Setting this flag to true will disable autofill hints for Credit card
  /// number text field. Flutter has a bug when auto fill hints are enabled for
  /// credit card numbers it shows keyboard with characters. But, disabling
  /// auto fill hints will show correct keyboard.
  ///
  /// Defaults to false.
  ///
  /// You can follow the issue here
  /// [https://github.com/flutter/flutter/issues/104604](https://github.com/flutter/flutter/issues/104604).
  final bool disableCardNumberAutoFillHints;

  /// When true card holder field will make all the input value to uppercase
  final bool isCardHolderNameUpperCase;

  @override
  State<CreditCardForm> createState() => _CreditCardFormState();
}

/// A value that was reported to the app, with the timer that forgets it.
typedef _ReportedValue = ({String value, Timer timer});

class _CreditCardFormState extends State<CreditCardForm> {
  late String cardNumber;
  late String expiryDate;
  late String cardHolderName;
  late String cvvCode;

  late final CreditCardModel creditCardModel;
  CCModelChangeCallback get onCreditCardModelChange =>
      widget.onCreditCardModelChange;

  late final CardNumberController _cardNumberController = CardNumberController(
    text: widget.cardNumber,
  );

  late final TextEditingController _expiryDateController = MaskedTextController(
    mask: AppConstants.expiryDateMask,
    text: normalizeExpiryDate(widget.expiryDate),
  );

  late final TextEditingController _cardHolderNameController =
      TextEditingController(text: widget.cardHolderName);

  late final TextEditingController _cvvCodeController = MaskedTextController(
    mask: AppConstants.cvvMask,
    text: widget.cvvCode,
  );

  /// How long a reported value is recognized when the app passes it back late.
  ///
  /// Long enough for apps that save the values asynchronously. After it, the
  /// same value is a change by the app, for example to clear the field.
  static const Duration _reportedValueLifetime = Duration(seconds: 2);

  /// The latest values of each field that were reported to the app but not
  /// passed back yet, from the oldest to the newest.
  final Map<TextEditingController, List<_ReportedValue>> _reportedValues =
      <TextEditingController, List<_ReportedValue>>{};

  final FocusNode cvvFocusNode = FocusNode();
  final FocusNode expiryDateNode = FocusNode();
  final FocusNode cardHolderNode = FocusNode();

  /// Whether no other field is visible after the cvv, expiry date or card
  /// number field.
  bool get _isCvvLast => !widget.isHolderNameVisible;
  bool get _isExpiryDateLast => !widget.enableCvv && _isCvvLast;
  bool get _isCardNumberLast =>
      !widget.isExpiryDateVisible && _isExpiryDateLast;

  @override
  void initState() {
    super.initState();
    createCreditCardModel();
    cvvFocusNode.addListener(_onCvvFocusChange);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        children: <Widget>[
          Visibility(
            visible: widget.isCardNumberVisible,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              margin: const EdgeInsets.only(left: 16, top: 16, right: 16),
              child: TextFormField(
                key: widget.cardNumberKey,
                obscureText: widget.obscureNumber,
                controller: _cardNumberController,
                onChanged: _onCardNumberChange,
                onEditingComplete: _onCardNumberEditComplete,
                decoration: widget.inputConfiguration.cardNumberDecoration,
                style: widget.inputConfiguration.cardNumberTextStyle,
                keyboardType: TextInputType.number,
                textInputAction: _isCardNumberLast
                    ? TextInputAction.done
                    : TextInputAction.next,
                autofillHints: widget.disableCardNumberAutoFillHints
                    ? null
                    : const <String>[AutofillHints.creditCardNumber],
                autovalidateMode: widget.autovalidateMode,
                validator:
                    widget.cardNumberValidator ??
                    (String? value) => Validators.cardNumberValidator(
                      value,
                      widget.numberValidationMessage,
                    ),
              ),
            ),
          ),
          Row(
            children: <Widget>[
              Visibility(
                visible: widget.isExpiryDateVisible,
                child: Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    margin: const EdgeInsets.only(left: 16, top: 8, right: 16),
                    child: TextFormField(
                      key: widget.expiryDateKey,
                      controller: _expiryDateController,
                      onChanged: _onExpiryDateChange,
                      focusNode: expiryDateNode,
                      inputFormatters: const <TextInputFormatter>[
                        ExpiryDateFormatter(),
                      ],
                      onEditingComplete: _onExpiryDateEditComplete,
                      decoration:
                          widget.inputConfiguration.expiryDateDecoration,
                      style: widget.inputConfiguration.expiryDateTextStyle,
                      autovalidateMode: widget.autovalidateMode,
                      keyboardType: TextInputType.number,
                      textInputAction: _isExpiryDateLast
                          ? TextInputAction.done
                          : TextInputAction.next,
                      autofillHints: const <String>[
                        AutofillHints.creditCardExpirationDate,
                      ],
                      validator:
                          widget.expiryDateValidator ??
                          (String? value) => Validators.expiryDateValidator(
                            value,
                            widget.dateValidationMessage,
                          ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Visibility(
                  visible: widget.enableCvv,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    margin: const EdgeInsets.only(left: 16, top: 8, right: 16),
                    child: TextFormField(
                      key: widget.cvvCodeKey,
                      obscureText: widget.obscureCvv,
                      focusNode: cvvFocusNode,
                      controller: _cvvCodeController,
                      onEditingComplete: _onCvvEditComplete,
                      decoration: widget.inputConfiguration.cvvCodeDecoration,
                      style: widget.inputConfiguration.cvvCodeTextStyle,
                      keyboardType: TextInputType.number,
                      autovalidateMode: widget.autovalidateMode,
                      textInputAction: _isCvvLast
                          ? TextInputAction.done
                          : TextInputAction.next,
                      autofillHints: const <String>[
                        AutofillHints.creditCardSecurityCode,
                      ],
                      onChanged: _onCvvChange,
                      validator:
                          widget.cvvValidator ??
                          (String? value) => Validators.cvvValidator(
                            value,
                            widget.cvvValidationMessage,
                          ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Visibility(
            visible: widget.isHolderNameVisible,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              margin: const EdgeInsets.only(left: 16, top: 8, right: 16),
              child: TextFormField(
                key: widget.cardHolderKey,
                controller: _cardHolderNameController,
                onChanged: _onCardHolderNameChange,
                focusNode: cardHolderNode,
                decoration: widget.inputConfiguration.cardHolderDecoration,
                style: widget.inputConfiguration.cardHolderTextStyle,
                keyboardType: TextInputType.text,
                autovalidateMode: widget.autovalidateMode,
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.creditCardName],
                onEditingComplete: _completeForm,
                textCapitalization: widget.isCardHolderNameUpperCase
                    ? TextCapitalization.characters
                    : TextCapitalization.none,
                inputFormatters: widget.isCardHolderNameUpperCase
                    ? const <TextInputFormatter>[UpperCaseTextFormatter()]
                    : null,
                validator: widget.cardHolderValidator,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void didUpdateWidget(covariant CreditCardForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateTexts(oldWidget);

    // The focus node does not notify its listeners when its field is removed.
    // The callback can rebuild the parent, so wait until this build is done.
    if (oldWidget.enableCvv && !widget.enableCvv && cvvFocusNode.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _onCvvFocusChange();
        }
      });
    }
  }

  @override
  void dispose() {
    _reportedValues.values.forEach(_forgetAll);
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cardHolderNameController.dispose();
    _cvvCodeController.dispose();
    cardHolderNode.dispose();
    cvvFocusNode.dispose();
    expiryDateNode.dispose();
    super.dispose();
  }

  /// Reports only the focus. Reporting the card data here would bring back
  /// values that the app just cleared, as the form gets them in the next build.
  void _onCvvFocusChange() =>
      widget.onCvvFocusChange?.call(cvvFocusNode.hasFocus);

  /// Shows the values that the app changed, like a cleared card number.
  ///
  /// Apps usually pass back what the form reported. Such a value is already in
  /// the field, so it is skipped to keep the position of the cursor. It is also
  /// skipped if the user has typed more since it was reported.
  void _updateTexts(CreditCardForm oldWidget) {
    if (widget.cardNumber != oldWidget.cardNumber) {
      creditCardModel.cardNumber = cardNumber = _updateDigits(
        _cardNumberController,
        value: widget.cardNumber,
        reported: cardNumber,
        isVisible: widget.isCardNumberVisible,
      );
    }

    if (widget.expiryDate != oldWidget.expiryDate) {
      creditCardModel.expiryDate = expiryDate = _updateDigits(
        _expiryDateController,
        value: widget.expiryDate,
        text: normalizeExpiryDate(widget.expiryDate),
        reported: expiryDate,
        isVisible: widget.isExpiryDateVisible,
      );
    }

    if (widget.cvvCode != oldWidget.cvvCode) {
      creditCardModel.cvvCode = cvvCode = _updateDigits(
        _cvvCodeController,
        value: widget.cvvCode,
        reported: cvvCode,
        isVisible: widget.enableCvv,
      );
    }

    if (widget.cardHolderName != oldWidget.cardHolderName) {
      _updateName(widget.cardHolderName);
    }
  }

  void _updateName(String name) {
    final TextEditingValue old = _cardHolderNameController.value;
    final bool isOutdated = _isOutdated(
      _cardHolderNameController,
      _nameKeyOf(name),
    );
    // Apps can trim the name while it is typed. Removing the space would join
    // it with the next word, so only take over the new case.
    final bool isSameName =
        name.isNotEmpty && _nameKeyOf(name) == _nameKeyOf(old.text);
    final String newName = isSameName
        ? old.text.replaceFirst(old.text.trim(), name.trim())
        : name;
    if (isOutdated || newName == old.text) {
      return;
    }

    // Apps can also change the name while it is typed, for example its case, so
    // only move the cursor if it was at the end or the field never had one.
    final int cursor = old.selection.end;
    final bool isCursorAtEnd =
        !old.selection.isValid || cursor == old.text.length;
    _cardHolderNameController.value = TextEditingValue(
      text: newName,
      selection: TextSelection.collapsed(
        offset: isCursorAtEnd
            ? newName.length
            : cursor.clamp(0, newName.length),
      ),
    );
    creditCardModel.cardHolderName = cardHolderName = newName;
  }

  /// Shows the new [value] of the app as [text], unless the field already has
  /// it or newer text. Returns the value to report from now on, which stays
  /// [reported] if nothing changed.
  ///
  /// A hidden field can not be edited, so it keeps the format that the app uses.
  String _updateDigits(
    TextEditingController controller, {
    required String value,
    required String reported,
    required bool isVisible,
    String? text,
  }) {
    final String newText = text ?? value;
    if (_isOutdated(controller, _digitsOf(newText)) ||
        (isVisible && _hasSameDigits(newText, controller))) {
      return reported;
    }

    controller.text = newText;
    return isVisible ? controller.text : value;
  }

  /// Remembers a [value] that is reported to the app, so that [_isOutdated]
  /// recognizes it when the app passes it back.
  void _addReported(TextEditingController controller, String value) {
    final List<_ReportedValue> values = _reportedValues[controller] ??=
        <_ReportedValue>[];
    late final _ReportedValue reported;
    reported = (
      value: value,
      timer: Timer(_reportedValueLifetime, () => values.remove(reported)),
    );
    values.add(reported);
  }

  /// Whether the app passed back a reported [value] after newer ones were
  /// reported, for example because it saves the values asynchronously.
  bool _isOutdated(TextEditingController controller, String value) {
    final List<_ReportedValue>? values = _reportedValues[controller];
    if (values == null) {
      return false;
    }

    final int index = values.indexWhere(
      (_ReportedValue reported) => reported.value == value,
    );
    if (index == -1) {
      // The app set a value of its own.
      _forgetAll(values);
      return false;
    }

    _forgetAll(values, end: index + 1);
    return values.isNotEmpty;
  }

  /// Removes the [values] before [end], or all of them.
  void _forgetAll(List<_ReportedValue> values, {int? end}) {
    final int count = end ?? values.length;
    for (final _ReportedValue reported in values.take(count)) {
      reported.timer.cancel();
    }
    values.removeRange(0, count);
  }

  /// The name as it is compared with reported ones. Apps can change its case or
  /// trim it before they pass it back.
  String _nameKeyOf(String name) => name.trim().toLowerCase();

  String _digitsOf(String text) =>
      text.replaceAll(AppConstants.nonDigitRegex, '');

  bool _hasSameDigits(String text, TextEditingController controller) =>
      _digitsOf(text) == _digitsOf(controller.text);

  void createCreditCardModel() {
    cardNumber = widget.cardNumber;
    // A hidden field can not be edited, so keep the format that the app uses.
    expiryDate = widget.isExpiryDateVisible
        ? _expiryDateController.text
        : widget.expiryDate;
    cardHolderName = widget.cardHolderName;
    cvvCode = widget.cvvCode;

    creditCardModel = CreditCardModel(
      cardNumber,
      expiryDate,
      cardHolderName,
      cvvCode,
    );
  }

  void _onCardNumberChange(String value) {
    setState(() {
      creditCardModel.cardNumber = cardNumber = _cardNumberController.text;
      _addReported(_cardNumberController, _digitsOf(cardNumber));
      onCreditCardModelChange(creditCardModel);
    });
  }

  void _onExpiryDateChange(String value) {
    setState(() {
      creditCardModel.expiryDate = expiryDate = _expiryDateController.text;
      _addReported(_expiryDateController, _digitsOf(expiryDate));
      onCreditCardModelChange(creditCardModel);
    });
  }

  void _onCvvChange(String text) {
    setState(() {
      creditCardModel.cvvCode = cvvCode = text;
      _addReported(_cvvCodeController, _digitsOf(cvvCode));
      onCreditCardModelChange(creditCardModel);
    });
  }

  void _onCardHolderNameChange(String value) {
    setState(() {
      creditCardModel.cardHolderName = cardHolderName =
          _cardHolderNameController.text;
      _addReported(_cardHolderNameController, _nameKeyOf(cardHolderName));
      onCreditCardModelChange(creditCardModel);
    });
  }

  // Each of these moves the focus to the next field, or continues with the
  // field after it if that one is hidden.

  void _onCardNumberEditComplete() {
    if (widget.isExpiryDateVisible) {
      FocusScope.of(context).requestFocus(expiryDateNode);
    } else {
      _onExpiryDateEditComplete();
    }
  }

  void _onExpiryDateEditComplete() {
    if (widget.enableCvv) {
      FocusScope.of(context).requestFocus(cvvFocusNode);
    } else {
      _onCvvEditComplete();
    }
  }

  void _onCvvEditComplete() {
    if (widget.isHolderNameVisible) {
      FocusScope.of(context).requestFocus(cardHolderNode);
    } else {
      _completeForm();
    }
  }

  void _completeForm() {
    FocusScope.of(context).unfocus();
    onCreditCardModelChange(creditCardModel);
    widget.onFormComplete?.call();
  }
}
