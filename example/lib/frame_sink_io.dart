import 'dart:io';
import 'dart:ui' as ui;

/// Uses [requested] when the process can write there.
///
/// The macOS debug runner is sandboxed, so a path outside the container falls
/// back to the sandbox temporary directory. The capture log prints the result.
String captureOutputDirectory(String requested) {
  final preferred = Directory(requested);
  try {
    preferred.createSync(recursive: true);
    final probe = File('${preferred.path}/.write-probe');
    probe.writeAsStringSync('ok');
    probe.deleteSync();
    return preferred.path;
  } on FileSystemException {
    final fallback = Directory(
      '${Directory.systemTemp.path}/liquid-dock-review',
    );
    fallback.createSync(recursive: true);
    return fallback.path;
  }
}

/// Writes one captured frame from the running macOS example.
Future<void> writePng(ui.Image image, String path) async {
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (bytes == null) {
    throw StateError('Could not encode $path');
  }
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
}

/// Ends the capture process after the frames are on disk.
Future<void> finishCapture(int code) async {
  exit(code);
}
