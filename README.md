<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/branding/logo_horizontal_white.png">
    <img src="assets/branding/logo_horizontal_dark.png" alt="EpicStream" width="360">
  </picture>
</p>

# EpicStream

EpicStream is a Flutter app for discovering films and TV series on Android and iOS.

[![Flutter 3.50.0](https://img.shields.io/badge/Flutter-3.50.0-02569B)](.fvmrc)
[![Minimum line coverage 90%](https://img.shields.io/badge/line_coverage_minimum-90%25-236642)](tool/check_coverage.dart)

## Overview

The current build lets you navigate between screens and try different build configurations. Search, Watchlist and Account show their screen names. Live catalogue search, saving titles and signing in are still to come.

## Implemented features

- Navigate from Home to Search, Watchlist and Account.
- Disable Watchlist with a local flag to hide its button and redirect direct links to Home.
- Identify integration and staging builds by their banners and launcher names.
- Display English navigation labels with an English fallback for unsupported languages.
- Configure the HTTP client for The Movie Database (TMDB) with authentication, timeouts and optional redacted logging.

## Technology stack

Flutter and Dart power the app. Riverpod supplies dependencies, GoRouter handles navigation and Dio handles HTTP requests. See [project dependencies](pubspec.yaml).

## Getting started

With Git, Flutter Version Management (FVM) and a device or emulator ready, run these commands. The [setup guide](docs/getting-started.md) covers prerequisites and iOS simulators.

```sh
git clone https://github.com/itumelengseema/digital_streaming_explorer.git
cd digital_streaming_explorer
git switch integration
fvm install
fvm flutter pub get --enforce-lockfile
fvm flutter gen-l10n
fvm flutter run --flavor integration --dart-define=APP_ENV=integration
```

You should see Home with a green **INT** banner. You can explore the screens and run the tests without a TMDB token.

## Developer documentation

| Guide | What you can do |
| --- | --- |
| [Getting started](docs/getting-started.md) | Set up Flutter, a device and IntelliJ IDEA |
| [Architecture](docs/architecture.md) | Trace app startup and find where code belongs |
| [Environments](docs/environments.md) | Match branches, flavours and configuration files |
| [Feature flags](docs/feature-flags.md) | Switch Watchlist on or off and test redirects |
| [Localisation](docs/localisation.md) | Add a message or language |
| [Networking](docs/networking.md) | Configure TMDB and handle request failures |
| [Testing](docs/testing.md) | Run checks and interpret line coverage |
| [GitHub Actions](docs/ci-cd.md) | Review pull requests and reproduce builds |
| [Branding](docs/branding.md) | Find official logos, launcher icons and splash screens |

## Acknowledgements

The [design reference](design/tmdb/TMDB-DATA-MAPPING.md) credits TMDB for catalogue data and imagery, and JustWatch for streaming availability where shown.

This product uses the TMDB API but is not endorsed or certified by TMDB.
