# Localisation

[Back to EpicStream](../README.md)

Localisation keeps the words on screen separate from navigation and application logic.

EpicStream uses Flutter's built-in localisation tooling (`gen-l10n`)
with Application Resource Bundle (ARB) files.

English (`en`) is the default and currently supported language.
Unsupported device languages fall back to English.

## Directory structure

| Path | Purpose |
| --- | --- |
| `l10n.yaml` | Localisation generator configuration. |
| `lib/l10n/app_en.arb` | English template and message definitions. |
| `lib/l10n/generated/` | Automatically generated Dart classes. |

Generated Dart files are excluded from version control and must
not be edited manually.

## Adding a message

Use a lowerCamelCase identifier (start with a lower-case word and capitalise each following word). Add the message and its description to the existing JSON object in `lib/l10n/app_en.arb`. Here is the existing Home example.

```json
{
  "navHome": "Home",
  "@navHome": {
    "description": "Navigation label for the home screen."
  }
}
```

Use descriptive identifiers and provide context for translators.
Reuse existing messages where their meaning is identical.

## Generating localisation files

Run the following command from the project root after modifying
any ARB file.

```sh
fvm flutter gen-l10n
```

Localisation generation is also included in the local quality
checks and Continuous Integration workflow.

## Accessing localised messages

Import the generated localisation class.

```dart
import 'package:digital_streaming_explorer/l10n/generated/app_localizations.dart';
```

Retrieve messages from a widget with access to the application's
localisation context.

```dart
final l10n = AppLocalizations.of(context);

Text(l10n.navHome);
```

Keep route names, navigation paths and application identifiers
independent of translated display text.

## Adding a new language

1. Create a new ARB file using the `app_<languageCode>.arb` convention.
2. Copy the message identifiers from the English template.
3. Update the `@@locale` value to the appropriate language code.
4. Translate message values while preserving identifiers and placeholders.
5. Regenerate the localisation files.
6. Update platform-specific language declarations where required.
7. Add widget tests covering the new locale and English fallback.
8. Run the complete project quality checks.

For example, Afrikaans would use `app_af.arb` and isiZulu would
use `app_zu.arb`.

The generated supported locales are registered in `EpicStreamApp`.
English remains the preferred fallback through `l10n.yaml`.

## Verification

Follow the [testing guide](testing.md) and run the complete checks before submitting changes.

```sh
fvm dart tool/check.dart
```
