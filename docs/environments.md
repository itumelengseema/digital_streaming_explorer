# Environments and branches

[Back to EpicStream](../README.md)

A flavour selects a native Android or iOS build. The Dart setting `APP_ENV` selects the app configuration. Matching them keeps the installed app and its behaviour consistent.

## Choose a build

Create a feature or fix branch from `integration` and open a pull request back into `integration`. Promote tested changes from `integration` to `staging`, then from `staging` to `main`. Build Validation uses the pull request's target branch or the branch receiving a push.

| Target branch | Flutter flavour and `APP_ENV` | Android launcher | iOS launcher | Banner |
| --- | --- | --- | --- | --- |
| `integration` | `integration` | DSE INT | EpicStream INT | Green INT |
| `staging` | `staging` | DSE STG | EpicStream STG | Orange STG |
| `main` | `production` | DSE | EpicStream | None |

Set both `--flavor` and `APP_ENV` to the same value from the table. For example, to test the staging configuration, run the following command.

```sh
fvm flutter run --flavor staging --dart-define=APP_ENV=staging
```

The Android application ID is `com.digitalstreaming.digital_streaming_explorer`. The iOS bundle ID is `com.digitalstreaming.digitalStreamingExplorer`. Both append `.integration` or `.staging` outside production.

The default iOS Runner scheme uses integration for all actions, including archives. Select the production scheme for production archives.

[Startup](../lib/main.dart) uses the flavour when `APP_ENV` is absent and defaults to integration when both are absent. [AppConfig](../lib/app/config/app_config.dart) rejects unknown or conflicting values before the first screen appears.

## Local configuration

Flutter reads these values when compiling the app. Use a file to supply several values together.

1. Copy the [template](../config/example.json) once. Keep any existing local settings.

   **Windows (PowerShell)**

   ```powershell
   Copy-Item config/example.json config/integration.json
   ```

   **macOS / Linux**

   ```bash
   cp config/example.json config/integration.json
   ```

2. For staging or production, use `config/staging.json` or `config/production.json` and change `APP_ENV` to match. Follow the [TMDB setup](networking.md) before making live requests.
3. Stop the app and launch it again after changing the file. For integration, run the following command.

   ```bash
   fvm flutter run --flavor integration --dart-define-from-file=config/integration.json
   ```

## Configuration reference

| Variable | Description | Template value or purpose |
|---|---|---|
| `APP_ENV` | Application environment | `integration` |
| `TMDB_BASE_URL` | TMDB API base URL | `https://api.themoviedb.org/3` |
| `TMDB_IMAGE_BASE_URL` | TMDB image base URL | `https://image.tmdb.org/t/p` |
| `TMDB_ACCESS_TOKEN` | TMDB API Read Access Token | Required for API requests |
| `ENABLE_LOGGING` | Enable redacted network logging | `true` |
| `CONNECT_TIMEOUT_MS` | Connection timeout in milliseconds | `15000` |
| `RECEIVE_TIMEOUT_MS` | Receive timeout in milliseconds | `30000` |

The template enables logging. Omitting `ENABLE_LOGGING` disables it. Local JSON files are ignored by Git. Keep credentials out of the tracked template.
