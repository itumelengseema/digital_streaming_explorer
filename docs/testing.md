# Testing and coverage

[Back to EpicStream](../README.md)

The local checks reproduce the quality checks on GitHub. They need the [project SDK](getting-started.md) but no device or live TMDB token. [Network test helpers](../test/helpers/network.dart) use fake credentials and an in-memory adapter that substitutes for a network connection.

## Check a change

Run [the check script](../tool/check.dart) with `fvm dart tool/check.dart` before pushing. It stops with a non-zero exit code on the first failure. To reproduce individual steps, run these commands in order.

```sh
fvm flutter pub get --enforce-lockfile
fvm flutter gen-l10n
fvm dart format --output=none --set-exit-if-changed lib test tool
fvm flutter analyze --no-pub --fatal-infos --fatal-warnings
fvm flutter test --no-pub --coverage
fvm dart tool/check_coverage.dart
```

Run `fvm flutter test --no-pub test/app/epic_stream_app_test.dart` for a focused test. Regenerate coverage with the full suite before checking the threshold.

## Read the report

The [coverage checker](../tool/check_coverage.dart) divides covered lines by executable lines across the files in `coverage/lcov.info`. The minimum is **90%**. A missing report or a report with zero executable lines also fails the check. If coverage falls short, use the LCOV report to identify missing test cases.

If formatting fails, run `fvm dart format lib test tool` and review the changes. For a routing change, also run the [feature flag tests](feature-flags.md#test-feature-flags).
