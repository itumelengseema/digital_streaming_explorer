# EpicStream

EpicStream is a Flutter app for Android and iOS. The repository and Dart package use the name `digital_streaming_explorer`.

## Run the app

Install [FVM](https://fvm.app/) and the toolchain for your target platform. iOS builds require a Mac with Xcode. From the repository root, run the following commands.

```sh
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

In IntelliJ IDEA, point the Flutter SDK to the project's `.fvm/flutter_sdk` directory. Under **Run → Edit Configurations**, create a Flutter configuration for each environment. Use `lib/main.dart` as the Dart entrypoint. For integration, set **Build flavor** to `integration` and **Additional run args** to `--dart-define=APP_ENV=integration`. Substitute the matching value for staging and production.

## Check a change locally

Run these checks from the repository root before pushing.

```sh
fvm dart format --output=none --set-exit-if-changed lib test
fvm flutter analyze --fatal-infos --fatal-warnings
fvm flutter test --coverage && fvm dart run tool/check_coverage.dart
```

The [coverage checker](tool/check_coverage.dart) divides covered lines by executable lines across the files in `coverage/lcov.info`. The minimum is **90%**. A missing report or a report with zero executable lines also fails the check. If coverage falls short, use the LCOV report to identify missing test cases.

## Review a pull request

[Continuous Integration](.github/workflows/ci.yml) installs the locked dependencies using the pinned SDK, checks formatting and static analysis, then runs the tests. After the tests pass, open **Actions → Continuous Integration → the run → Summary** to see line coverage. GitHub retains the `coverage-report` artifact for 14 days when the report is available, including when coverage falls below the minimum.

[Build Validation](.github/workflows/build.yml) produces a debug APK for every supported target. Pull requests also build an unsigned iOS release. Staging and production builds include an Android App Bundle and an unsigned iOS release on pushes as well. A push to `integration` skips the iOS job. Signing for distribution is a separate step.

Reference the relevant issues in the PR description and check the results for the latest commit before merging.
