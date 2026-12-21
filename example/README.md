# Example

An interactive Material shell for the dock. Lab scrolls a library list behind the dock and exposes style, minimization, theme, accessory, and timing controls. Scroll notifications from the list call `handleScroll`. The example is not a second production application.

The list's bottom inset is `metrics.contentClearance` from `onMetrics`. That keeps the last card above the dock without teaching the library about this app's layout.

```sh
cd example
flutter pub get
flutter run
```

Copy-and-paste integration examples live in `lib/guides/`. Each file is a complete `main()`. `test/guides_test.dart` pumps those apps. The matching prose is in `doc/guides/`.

This example is not a second production application and it is not published.

## Android playground APK

The Android project is a sideloadable playground. Its display name is Liquid Dock and its application id is `dev.srhughes.liquid_dock.playground`. Media, Game, Mission, and Lab are included. Build info is the screen that identifies the version and the commit under test. It needs no account, backend, or network permission.

From the repository root, with Flutter 3.50 or newer and an Android SDK available to Flutter:

```sh
cd example
flutter build apk --release \
  --dart-define=LD_COMMIT="$(git rev-parse HEAD)" \
  --dart-define=LD_VERSION=0.0.10+10
```

Omit `--split-per-abi`. The universal package is `example/build/app/outputs/flutter-apk/app-release.apk`. Release builds are signed with the machine debug keystore. Do not add a production keystore or `key.properties`.

`example/android/local.properties` is generated and records the local SDK path. It is gitignored, as are `*.apk`, `*.aab`, `*.keystore`, `*.jks`, and `key.properties`. The accepted operator APK already in that output path should be left in place until a new build is requested. A new build replaces that file.
