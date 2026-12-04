// =============================================================================
// The Osound logo mark: an accent ring (the "O") around three equalizer bars.
//
// Drawn in code (no image asset to decode at startup). Same geometry as the
// native launch screens (android/app/src/main/res/drawable/ic_osound_mark.xml
// and the iOS LaunchImage written by tool/make_logo.py), so the switch from
// the native splash to the Flutter one is invisible.
// =============================================================================

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';


class OsoundLogo extends StatelessWidget {
  const OsoundLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: Size.square(size), painter: const _LogoPainter()),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  // Geometry on a 100 x 100 canvas (keep in sync with tool/make_logo.py).
  static const _ringRadius = 34.0;
  static const _ringStroke = 10.0;
  static const _bars = [(38.0, 18.0), (50.0, 30.0), (62.0, 22.0)];
  static const _barWidth = 7.0;

  /// The brand green, whatever theme the app uses (the logo never changes
  /// color).
  static const brandAccent = Color(0xFF2BD9A0);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    canvas.drawCircle(
      const Offset(50, 50),
      _ringRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _ringStroke
        ..color = brandAccent,
    );
    final bar = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _barWidth
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFFFFF);
    for (final (x, h) in _bars) {
      canvas.drawLine(Offset(x, 50 - h / 2), Offset(x, 50 + h / 2), bar);
    }
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}

/// The logo on the app's near-black background, as a PNG of [px] pixels:
/// the media notification shows it for songs that have no artwork, instead
/// of the system's generic music note. Drawn once, then kept as a file.
Future<List<int>> renderLogoPng({int px = 256}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final size = px.toDouble();
  canvas.drawRect(Rect.fromLTWH(0, 0, size, size),
      Paint()..color = const Color(0xFF0B0B0D));
  // The mark takes 70 % of the square, centered.
  const scale = 0.7;
  canvas.translate(size * (1 - scale) / 2, size * (1 - scale) / 2);
  const _LogoPainter().paint(canvas, Size.square(size * scale));
  final image = await recorder.endRecording().toImage(px, px);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
