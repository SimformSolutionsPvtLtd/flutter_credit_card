# AGENTS.md — Maintainer guide for flutter_credit_card

## Package overview

`flutter_credit_card` is a single-package Flutter plugin providing:
- `CreditCardWidget` — visual card display (flip and float animations, glassmorphism, card brand detection)
- `CreditCardForm` — validated form for card number, expiry date, CVV, and holder name
- `CreditCardModel` — values the form reports to the app

UI code uses `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.

## Project conventions

- `lib/src/credit_card_widget.dart` — widget display logic
- `lib/src/credit_card_form.dart` — form logic and validation
- `lib/src/models/` — `CreditCardModel`, `CreditCardBrand`, `GlassmorphismConfig`, `CustomCardTypeIcon`, `InputConfiguration`
- `lib/src/utils/enumerations.dart` — `CardType` (public), `FloatingType` (internal)
- `lib/src/floating_animation/` — floating card effect implementation and `FloatingConfig`
- `lib/flutter_credit_card.dart` — public API; anything not exported here must not appear in a skill

Keep docs, CHANGELOG, and skills in sync with any API or parameter change.

## Skills

Skills live in `skills/`. The skill name must be the package name followed by a topic, e.g. `flutter-credit-card-integration`. `skills get` skips a skill named only `flutter-credit-card`.

### Naming rules
- Directory name = frontmatter `name` = package name with underscores → hyphens, plus a required `-topic` suffix
- Lowercase, digits and single hyphens only
- Frontmatter: `name` and `description` only (max 1024 chars)

### File structure
```
skills/
  flutter-credit-card-integration/
    SKILL.md                     ← main skill (≤500 lines)
    references/
      widget-api.md              ← CreditCardWidget parameters and config classes
      form-api.md                ← CreditCardForm parameters and InputConfiguration
      migration.md               ← upgrading from 4.x and 3.x
```

### Rules
- One skill per user task; extend rather than splitting into new skills
- Long tables go in `references/` and are linked relatively from the skill root
- Dart examples in SKILL.md must compile against `lib/` once the arguments elided with `// ...` are filled in
- Document only behaviour verified in `lib/`
- `skills/` must not be excluded by `.gitignore` or `.pubignore`

## Validating skills

```sh
dart run skills_lint@^0.5.5 -d skills --check-relative-paths
```

CI runs this too. It does not check the `-topic` suffix rule, so test the install as well.

## Testing a skill install

Create a throwaway app with a path dependency on this package, then:

```sh
dart run skills@ get --package flutter_credit_card --all --agent claude
```

Check that `.claude/skills/flutter-credit-card-integration/SKILL.md` was created.

## Changelog and versioning

- Add entries under `# [Unreleased]` at the top of `CHANGELOG.md`; create the section if it is missing
- If the version in `pubspec.yaml` is not published yet, add entries under that version instead
- Do not bump the version in `pubspec.yaml`; version bumps happen in a separate release PR

## Windows note

If you use symlinks in `references/` in future, clone with symlinks enabled:

```sh
git clone -c core.symlinks=true https://github.com/SimformSolutionsPvtLtd/flutter_credit_card.git
```
