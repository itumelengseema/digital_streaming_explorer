# EpicStream branding

[Back to EpicStream](../README.md)

Use the original files in [assets/branding](../assets/branding/) so documentation and app artwork share one source. Link to the files directly to avoid maintaining copies.

## GitHub logo

The README centres a `<picture>` element. Its `<source>` selects light lettering on a dark background. The fallback `<img>` provides dark lettering and the alternative text “EpicStream”.

| Use | Original asset |
| --- | --- |
| Light background | [Dark horizontal logo](../assets/branding/logo_horizontal_dark.png) |
| Dark background | [White horizontal logo](../assets/branding/logo_horizontal_white.png) |
| Stacked layouts | [Stacked logo](../assets/branding/logo_stacked.svg) and [dark variant](../assets/branding/logo_stacked_dark.svg) |

## Native artwork

Launcher icons identify the installed app. The [launcher assets](../assets/launcher/) include an app icon and separate foreground and background layers for Android adaptive icons. Check the configuration for [integration](../flutter_launcher_icons-integration.yaml), [staging](../flutter_launcher_icons-staging.yaml) or [production](../flutter_launcher_icons-production.yaml).

The splash screen appears while the app starts. [Native splash settings](../flutter_native_splash.yaml) use a `#080F26` background with the [shared logo](../assets/splash/splash_logo.png) and a [dedicated Android 12 image](../assets/splash/splash_logo_android12.png).
