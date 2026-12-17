import 'dart:ui' as ui;

/// Web builds keep the requested path. They do not write files.
String captureOutputDirectory(String requested) => requested;

/// Web builds compile this stub. Capture runs on the macOS debug build.
Future<void> writePng(ui.Image image, String path) async {
  image.dispose();
}

/// Web builds have nowhere to end a desktop capture process.
Future<void> finishCapture(int code) async {}
