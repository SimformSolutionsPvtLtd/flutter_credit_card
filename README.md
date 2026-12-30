![Flutter Credit Card](https://github.com/simformsolutions/flutter_credit_card/blob/master/readme_assets/banner.png?raw=true)

# Flutter Credit Card

![build](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/actions/workflows/flutter.yml/badge.svg?branch=master)
[![flutter_credit_card](https://img.shields.io/pub/v/flutter_credit_card?label=flutter_credit_card)](https://pub.dev/packages/flutter_credit_card)

A Flutter package that lets you easily implement a credit card UI with card type detection.

_Check out other amazing open-source [Flutter libraries](https://simform-flutter-packages.web.app) and [Mobile libraries](https://github.com/SimformSolutionsPvtLtd/Awesome-Mobile-Libraries) developed by Simform Solutions!_

## Preview

|                                                                            Glassmorphism and Card Background                                                                            |                                                                                                 Floating Card on Mobile                                                                                                  |                                                                                                     Floating Card on Web                                                                                                     |
|:---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|:------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|:----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|
| <img src="https://raw.githubusercontent.com/SimformSolutionsPvtLtd/flutter_credit_card/master/readme_assets/preview.gif" alt="The example app showing credit card widget" width="200"/> | <img src="https://raw.githubusercontent.com/SimformSolutionsPvtLtd/flutter_credit_card/master/readme_assets/credit_card_float_preview.gif" alt="The example app showing card floating animation in mobile" width="200"/> | <img src="https://raw.githubusercontent.com/SimformSolutionsPvtLtd/flutter_credit_card/master/readme_assets/credit_card_float_cursor_preview.gif" alt="The example app showing card floating animation in web" width="200"/> |

## Features

- Beautiful credit card UI with customizable designs
- Glassmorphism effect for modern card appearance
- Floating card animation effect for both mobile and web
- Card flip animation to show front and back views
- Support for different card types (Visa, Mastercard, etc.)
- Form validation for card details
- Customizable input fields and decoration

## Requirements

| Requirement | Minimum |
|-------------|---------|
| Flutter     | 3.47.0  |
| Dart        | 3.13.0  |
| iOS         | 15.0    |
| Android     | API 24  |

Swift Package Manager is supported on iOS. CocoaPods continues to work.

## Migration guide for Version 5.x.x
- Upgrade to Flutter 3.47.0 or newer (Dart 3.13.0).
- **Migrate your app to `material_ui`.** This is required to use `CreditCardForm`, which throws errors in apps whose `MaterialApp` and `Scaffold` still come from `package:flutter/material.dart`.
  - Add `material_ui` to your app's `pubspec.yaml`.
  - Import `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart`, including where you create your `MaterialApp`, `Scaffold` and `Theme`, and the `InputDecoration`s you pass to `InputConfiguration`.
  - If your app is localized, also switch to the localization delegates of `material_ui`. With the ones from `flutter_localizations`, `CreditCardForm` throws a "No MaterialLocalizations found" error in languages other than English. See [Localized apps](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/blob/master/doc/documentation.md#localized-apps).
  - `CreditCardWidget` on its own still works without this, but it won't pick up your app's theme.
- Raise your iOS deployment target to 15.0 (`platform :ios, '15.0'` in `ios/Podfile`).
- Set your Android `minSdk` to 24 or higher.
- Handle the new `CardType.verve` in every exhaustive `switch` over `CardType`. Card numbers starting with 650002–650027 are now detected as `CardType.verve` instead of `CardType.discover`, and those starting with 506099–506198 or 507865–507964 instead of `CardType.otherBrand`.
- No other Dart API changes. Apps using the generated plugin registrant need no native changes.

## Documentation

Visit our [documentation](https://simform-flutter-packages.web.app/creditCard) site for all implementation details, usage instructions, code examples, and advanced features.

## Installation

```yaml
dependencies:
  flutter_credit_card: <latest_version>
```

## AI Agent Skills

This package includes [skills](https://pub.dev/packages/skills) that teach AI coding agents (Claude, Cursor, Copilot, etc.) how to use it. To install or update them, run this in your project:

```sh
dart run skills@ get
```

This opens a picker. In scripts, or when an AI agent runs it, use:

```sh
dart run skills@ get --package flutter_credit_card --all
```

If no agent is detected, add `--agent <name>`, such as `--agent claude`.

## Credit

- This package's flip animation is inspired from this [Dribbble](https://dribbble.com/shots/2187649-Credit-card-Checkout-flow-AMEX) art.
- This package's float animation is inspired from the [Motion](https://pub.dev/packages/motion) flutter package.

## Support

For questions, issues, or feature requests, [create an issue](https://github.com/SimformSolutionsPvtLtd/flutter_credit_card/issues) on GitHub or reach out via the GitHub Discussions tab. We're happy to help and encourage community contributions.
To contribute documentation updates specifically, please make changes to the doc/documentation.md file and submit a pull request.

## License

This project is licensed under the MIT License - see the [LICENSE](https://simform-flutter-packages.web.app/creditCard/license) file for details.
