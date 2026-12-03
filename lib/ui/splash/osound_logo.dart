// =============================================================================
// The Osound logo mark: an accent ring (the "O") around three equalizer bars.
//
// Drawn in code (no image asset to decode at startup). Same geometry as the
// native launch screens (android/app/src/main/res/drawable/ic_osound_mark.xml
// and the iOS LaunchImage written by tool/make_logo.py), so the switch from
// the native splash to the Flutter one is invisible.
// =============================================================================

import 'package:flutter/widgets.dart';

import '../../core/theme.dart';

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

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    canvas.drawCircle(
      const Offset(50, 50),
      _ringRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _ringStroke
        ..color = OsoundTheme.accent,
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
