# EpicStream

EpicStream is a Flutter app for Android and iOS. The repository and Dart package use the name `digital_streaming_explorer`.

## Run the app

Install Git and Dart, then install [FVM](https://fvm.app/) with `dart pub global activate fvm`. Add the Pub executable directory to PATH and reopen the terminal.

- **Windows** uses `%LOCALAPPDATA%\Pub\Cache\bin` by default. Enable Developer Mode if Windows blocks SDK symlinks.
- **macOS** uses `$HOME/.pub-cache/bin`. Install Xcode and its command line tools for iOS.

For Android, install Android Studio, the Android SDK and JDK 17. Accept SDK licences with `fvm flutter doctor --android-licenses` after installing the pinned SDK.

Clone the repository and set up Flutter 3.50.0 from PowerShell or a macOS terminal.

```sh
git clone https://github.com/itumelengseema/digital_streaming_explorer.git
cd digital_streaming_explorer
git switch integration
fvm install
fvm flutter --version
fvm flutter pub get --enforce-lockfile
fvm flutter doctor
fvm flutter devices
```

The Flutter version should match [`.fvmrc`](.fvmrc). Start a simulator, emulator or connected device, then run the integration build.

```sh
fvm flutter run --flavor integration --dart-define=APP_ENV=integration
```

If several devices are available, append `-d <device-id>` using the ID from `fvm flutter devices`.

## Environments and branches

Create a feature or fix branch from `integration` and open a pull request back into `integration`. Promote tested changes from `integration` to `staging`, then from `staging` to `main`. Build Validation uses the pull request's target branch or the branch receiving a push.

| Target branch | Flutter flavour and `APP_ENV` | Android launcher | iOS launcher |
| --- | --- | --- | --- |
| `integration` | `integration` | DSE INT | EpicStream INT |
| `staging` | `staging` | DSE STG | EpicStream STG |
| `main` | `production` | DSE | EpicStream |

Set both `--flavor` and `APP_ENV` to the same value from the table. For example, to test the staging configuration, run the following command.

```sh
fvm flutter run --flavor staging --dart-define=APP_ENV=staging
```

The Android application ID is `com.digitalstreaming.digital_streaming_explorer`. The iOS bundle ID is `com.digitalstreaming.digitalStreamingExplorer`. Both append `.integration` or `.staging` outside production. The default iOS Runner scheme uses integration for all actions, including archives. Select the production scheme for production archives. Integration shows an INT banner, staging shows STG and production has no banner.

### Local configuration

EpicStream uses compile-time environment variables to configure
the application and TMDB API client.

#### 1. Create your local configuration

Copy the configuration template for your environment.

**Windows (PowerShell)**

```powershell
Copy-Item config/example.json config/integration.json
```

**macOS / Linux**

```bash
cp config/example.json config/integration.json
```

#### 2. Configure TMDB credentials

1. Create a [TMDB account](https://www.themoviedb.org/).
2. Navigate to [API settings](https://www.themoviedb.org/settings/api).
3. Obtain your API Read Access Token.
4. Set `TMDB_ACCESS_TOKEN` in your local configuration file.

Supply the raw token without the `Bearer` prefix.
The authentication interceptor adds it automatically.

#### Configuration reference

| Variable | Description | Example |
|---|---|---|
| `APP_ENV` | Application environment | `integration` |
| `TMDB_BASE_URL` | TMDB API base URL | `https://api.themoviedb.org/3` |
| `TMDB_IMAGE_BASE_URL` | TMDB image base URL | `https://image.tmdb.org/t/p` |
| `TMDB_ACCESS_TOKEN` | TMDB API Read Access Token | Required for API requests |
| `ENABLE_LOGGING` | Enable redacted network logging | `true` |
| `CONNECT_TIMEOUT_MS` | Connection timeout in milliseconds | `15000` |
| `RECEIVE_TIMEOUT_MS` | Receive timeout in milliseconds | `30000` |

#### 3. Run the application

```bash
fvm flutter run --flavor integration --dart-define-from-file=config/integration.json
```

Use the corresponding configuration file for staging and
production. The `APP_ENV` value must match the selected flavour.

#### Credential security

- Never commit real credentials to version control.
- Keep `config/example.json` free of credentials.
- Local environment JSON files are excluded through `.gitignore`.
- Network logging is restricted to non-production debug builds.
- Sensitive request and response information is excluded from logs.

Compile-time configuration does not guarantee credential secrecy.
Values embedded in a distributed mobile application can be
extracted. Privileged credentials must remain on a trusted server.

#### Testing

Automated networking tests use fake credentials and an in-memory
HTTP adapter. A real TMDB access token is unnecessary for running
the test suite.

### Feature flags

See [Local feature flags](docs/feature-flags.md) to enable or disable Watchlist, test route redirects and add a new flag.

### IntelliJ IDEA

Install the Flutter and Dart plugins. Open the repository root and select `.fvm/flutter_sdk` as the Flutter SDK. Use its bundled Dart SDK. The shared configurations in [.run](.run/) use project-relative paths. **EpicStream INT**, **EpicStream STG** and **EpicStream PROD** launch the corresponding flavour with a matching define. **EpicStream Checks** runs the quality checks without a device.

## Check a change locally

Run `fvm dart tool/check.dart` before pushing. It stops with a non-zero exit code on the first failure. To reproduce individual steps, run these commands in order.

```sh
fvm flutter pub get --enforce-lockfile
fvm dart format --output=none --set-exit-if-changed lib test tool
fvm flutter analyze --no-pub --fatal-infos --fatal-warnings
fvm flutter test --no-pub --coverage
fvm dart tool/check_coverage.dart
```

Run `fvm flutter test test/widget_test.dart` for a focused test. Regenerate coverage with the full suite before checking the threshold.

The [coverage checker](tool/check_coverage.dart) divides covered lines by executable lines across the files in `coverage/lcov.info`. The minimum is **90%**. A missing report or a report with zero executable lines also fails the check. If coverage falls short, use the LCOV report to identify missing test cases.

## Review a pull request

[Continuous Integration](.github/workflows/ci.yml) installs the locked dependencies using the pinned SDK, checks formatting and static analysis, then runs the tests. After the tests pass, open **Actions → Continuous Integration → the run → Summary** to see line coverage. GitHub retains the `coverage-report` artifact for 14 days when the report is available, including when coverage falls below the minimum.

[Build Validation](.github/workflows/build.yml) produces a debug APK for every supported target. Pull requests also build an unsigned iOS release. Staging and production builds include an Android App Bundle and an unsigned iOS release on pushes as well. A push to `integration` skips the iOS job. Signing for distribution is a separate step.

Reference the relevant issues in the PR description and check the results for the latest commit before merging.

## Build locally

After installing locked dependencies, run these Android commands on Windows or macOS.

```sh
fvm flutter build apk --debug --flavor integration --dart-define=APP_ENV=integration --no-pub
fvm flutter build appbundle --release --flavor staging --dart-define=APP_ENV=staging --no-pub
```

Find the APK under `build/app/outputs/flutter-apk/` and bundles under `build/app/outputs/bundle/`. Release builds currently use debug signing for validation only.

On macOS with Xcode, validate an unsigned iOS release with the following command. Replace both environment values together to validate another scheme.

```sh
fvm flutter build ios --release --flavor production --dart-define=APP_ENV=production --no-codesign --no-pub
```

The iOS workflow packages `build/ios/iphoneos/Runner.app` as a ZIP. Both workflows support manual runs from Actions. Select integration, staging or main for Build Validation. Neither workflow deploys to a store.

## Localisation

EpicStream uses Flutter's built-in localisation tooling (`gen-l10n`)
with Application Resource Bundle (ARB) files.

English (`en`) is the default and currently supported language.
Unsupported device languages fall back to English.

### Directory structure

| Path | Purpose |
| --- | --- |
| `l10n.yaml` | Localisation generator configuration. |
| `lib/l10n/app_en.arb` | English template and message definitions. |
| `lib/l10n/generated/` | Automatically generated Dart classes. |

Generated Dart files are excluded from version control and must
not be edited manually.

### Adding a message

Add a lowerCamelCase message identifier and its corresponding
metadata to `lib/l10n/app_en.arb`.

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

### Generating localisation files

Run the following command from the project root after modifying
any ARB file.

```sh
fvm flutter gen-l10n
```

Localisation generation is also included in the local quality
checks and Continuous Integration workflow.

### Accessing localised messages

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

### Adding a new language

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

### Verification

Run the complete quality checks before submitting changes.

```sh
fvm dart tool/check.dart
```
