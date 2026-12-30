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
    this.disableCardNumberAutoFillHints = false,
    this.isCardHolderNameUpperCase = false,
    super.key,
  });

  /// A string indicating card number in the text field.
  final String cardNumber;

  /// A string indicating expiry date in the text field.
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

class _CreditCardFormState extends State<CreditCardForm> {
  late String cardNumber;
  late String expiryDate;
  late String cardHolderName;
  late String cvvCode;
  bool isCvvFocused = false;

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
    cvvFocusNode.addListener(textFieldFocusDidChange);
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
    // The focus node does not notify its listeners when its field is removed.
    // The callback can rebuild the parent, so wait until this build is done.
    if (oldWidget.enableCvv && !widget.enableCvv && isCvvFocused) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          textFieldFocusDidChange();
        }
      });
    }
  }

  @override
  void dispose() {
    cardHolderNode.dispose();
    cvvFocusNode.dispose();
    expiryDateNode.dispose();
    super.dispose();
  }

  void textFieldFocusDidChange() {
    isCvvFocused = creditCardModel.isCvvFocused = cvvFocusNode.hasFocus;
    onCreditCardModelChange(creditCardModel);
  }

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
      isCvvFocused,
    );
  }

  void _onCardNumberChange(String value) {
    setState(() {
      creditCardModel.cardNumber = cardNumber = _cardNumberController.text;
      onCreditCardModelChange(creditCardModel);
    });
  }

  void _onExpiryDateChange(String value) {
    setState(() {
      creditCardModel.expiryDate = expiryDate = _expiryDateController.text;
      onCreditCardModelChange(creditCardModel);
    });
  }

  void _onCvvChange(String text) {
    setState(() {
      creditCardModel.cvvCode = cvvCode = text;
      onCreditCardModelChange(creditCardModel);
    });
  }

  void _onCardHolderNameChange(String value) {
    setState(() {
      creditCardModel.cardHolderName = cardHolderName =
          _cardHolderNameController.text;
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
