# Getting started

[Back to EpicStream](../README.md)

Flutter Version Management (FVM) keeps everyone on the same Flutter software development kit (SDK). The repository and Dart package both use the name `digital_streaming_explorer`.

## Prepare your computer

1. Install Git and Dart. Install [FVM](https://fvm.app/) with `dart pub global activate fvm`.
2. Add the Pub executable directory to your PATH so the terminal can find FVM. Reopen the terminal.
   - Windows uses `%LOCALAPPDATA%\Pub\Cache\bin` by default. Enable Developer Mode if Windows blocks symbolic links to the SDK.
   - macOS uses `$HOME/.pub-cache/bin`.
3. For Android, install Android Studio, the Android SDK and Java Development Kit (JDK) 17. For iOS, use macOS with Xcode and its command line tools.

## Prepare the project

1. Clone the repository and select the development branch. Run subsequent commands from the repository root.

   ```sh
   git clone https://github.com/itumelengseema/digital_streaming_explorer.git
   cd digital_streaming_explorer
   git switch integration
   ```

2. Install the SDK pinned in [`.fvmrc`](../.fvmrc), check the version and inspect the platform setup.

   ```sh
   fvm install
   fvm flutter --version
   fvm flutter doctor
   ```

3. Resolve any issues for your target platform. For Android, accept the SDK licences with `fvm flutter doctor --android-licenses`.
4. Install the dependency versions recorded in [pubspec.lock](../pubspec.lock) and generate the Dart classes for translated text.

   ```sh
   fvm flutter pub get --enforce-lockfile
   fvm flutter gen-l10n
   ```

## Run the app

1. Start an Android emulator or iOS simulator, or connect a device.
2. List devices and launch the integration build.

   ```sh
   fvm flutter devices
   fvm flutter run --flavor integration --dart-define=APP_ENV=integration
   ```

3. If several devices are available, append `-d <device-id>` using the ID from `fvm flutter devices`. Check for Home and a green **INT** banner. For requests to TMDB, follow the [networking guide](networking.md).

## IntelliJ IDEA

1. Install the Flutter and Dart plugins.
2. Open the repository root and select `.fvm/flutter_sdk` as the Flutter SDK. Use its bundled Dart SDK.
3. Choose a launch configuration. The shared configurations in [.run](../.run/) use project-relative paths.

**EpicStream INT**, **EpicStream STG** and **EpicStream PROD** launch the corresponding flavour with a matching define.

**EpicStream Checks** runs the quality checks without a device.

The shared launch configurations supply only `APP_ENV`. Use the [file-based launch command](environments.md#local-configuration) for additional settings.
