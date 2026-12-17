# Example

An interactive Material shell for the dock. It scrolls colored panels behind the dock and exposes style, minimization, theme, accessory, and timing controls. Scroll notifications from the list call `handleScroll`. The example is not a second production application.

The colored panels are painted edge to edge so the glass keeps sampling the page. Readable labels live in a list whose bottom inset is `metrics.contentClearance` from `onMetrics`. That keeps the labels above the dock without teaching the library about this app's layout.

```sh
cd example
flutter pub get
flutter run
```

This example is not a second production application and it is not published.
