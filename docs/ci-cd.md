# GitHub Actions and local builds

[Back to EpicStream](../README.md)

Continuous integration (CI) checks each change for errors. Build Validation checks whether the app compiles. Neither workflow deploys to a store.

Both workflows run on pushes and pull requests targeting `integration`, `staging` or `main`. Both also support manual runs from Actions. For Build Validation, select one of those three branches. See the [flavour mapping](environments.md).

## Review a pull request

1. Reference the relevant issues in the pull request description.
2. Check the latest commit. [Continuous Integration](../.github/workflows/ci.yml) installs locked dependencies with the pinned SDK, generates localisations, checks formatting and static analysis, then runs the tests. After the tests pass, open **Actions → Continuous Integration → the run → Summary** to see line coverage. GitHub retains the `coverage-report` artifact for 14 days when the report is available, including when coverage falls below the minimum.
3. Compare [Build Validation](../.github/workflows/build.yml) with the table below before merging.

| Target | Debug Android package (APK) | Release Android App Bundle | Unsigned iOS release |
| --- | --- | --- | --- |
| Integration pull request | Yes | No | Yes |
| Integration push or manual run | Yes | No | No |
| Staging or main, any supported event | Yes | Yes | Yes |

GitHub keeps the APK for 7 days and the bundle and iOS archive for 14 days.

## Build locally

After [setting up the project](getting-started.md), run these Android commands on Windows or macOS.

```sh
fvm flutter build apk --debug --flavor integration --dart-define=APP_ENV=integration --no-pub
fvm flutter build appbundle --release --flavor staging --dart-define=APP_ENV=staging --no-pub
```

Find the APK under `build/app/outputs/flutter-apk/` and bundles under `build/app/outputs/bundle/`. Android release builds currently use debug signing for validation only.

On macOS with Xcode, validate an unsigned iOS release with the following command. Replace both environment values together to validate another scheme.

```sh
fvm flutter build ios --release --flavor production --dart-define=APP_ENV=production --no-codesign --no-pub
```

The iOS workflow packages `build/ios/iphoneos/Runner.app` as a ZIP.

Distribution signing is a separate step.
