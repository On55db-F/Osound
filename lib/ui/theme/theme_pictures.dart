// =============================================================================
// The theme pictures that come with Osound, drawn in code: no image files to
// ship, no licenses to worry about, sharp at any screen size. Each one is
// drawn once into an image and kept on disk (theme_image.dart), so drawing
// costs nothing after the first time.
//
// The random parts (stars, petals) use a fixed seed: a picture looks the
// same every time and on every phone.
// =============================================================================

import 'dart:math' as math;
import 'dart:ui';

/// Draws the built-in picture [id] on [canvas], filling [size].
void paintThemePicture(String id, Canvas canvas, Size size) {
  switch (id) {
    case 'sakura':
      _sakura(canvas, size);
    case 'stars':
      _stars(canvas, size);
    case 'aurora':
      _aurora(canvas, size);
    case 'sunset':
      _sunset(canvas, size);
    case 'ocean':
      _ocean(canvas, size);
    case 'mountains':
      _mountains(canvas, size);
    default:
      canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0B0B0D));
  }
}

void _gradient(Canvas canvas, Size size, List<Color> colors, [List<double>? stops]) {
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = Gradient.linear(
          Offset.zero, Offset(0, size.height), colors, stops),
  );
}

/// A soft round glow.
void _glow(Canvas canvas, Offset center, double radius, Color color) {
  canvas.drawCircle(
    center,
    radius,
    Paint()
      ..shader = Gradient.radial(
          center, radius, [color, color.withValues(alpha: 0)]),
  );
}

/// A mountain ridge from left to right, filled down to the bottom.
void _ridge(Canvas canvas, Size size, math.Random rng,
    {required double base, required double height, required Color color, int peaks = 6}) {
  final w = size.width, h = size.height;
  final path = Path()..moveTo(0, h);
  path.lineTo(0, base * h);
  final step = w / peaks;
  for (var i = 0; i < peaks; i++) {
    final x0 = i * step;
    final top = base * h - height * h * (0.4 + rng.nextDouble() * 0.6);
    final valley = base * h - height * h * rng.nextDouble() * 0.3;
    path
      ..lineTo(x0 + step * (0.35 + rng.nextDouble() * 0.3), top)
      ..lineTo(x0 + step, valley);
  }
  path
    ..lineTo(w, h)
    ..close();
  canvas.drawPath(path, Paint()..color = color);
}

void _starField(Canvas canvas, Size size, math.Random rng,
    {int count = 260, double maxY = 0.75}) {
  final paint = Paint();
  for (var i = 0; i < count; i++) {
    final p = Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height * maxY);
    final r = size.shortestSide * (0.0012 + rng.nextDouble() * rng.nextDouble() * 0.004);
    paint.color = Color.fromRGBO(255, 255, 255, 0.35 + rng.nextDouble() * 0.65);
    canvas.drawCircle(p, r, paint);
    if (rng.nextDouble() < 0.04) {
      _glow(canvas, p, r * 7, const Color(0x55CFE3FF));
    }
  }
}

// --- Cherry blossoms ---------------------------------------------------------

void _sakura(Canvas canvas, Size size) {
  final rng = math.Random(7);
  final w = size.width, h = size.height, s = size.shortestSide;
  _gradient(canvas, size, const [
    Color(0xFFFFD9E4), Color(0xFFF7C1D3), Color(0xFFE6B8D9), Color(0xFFB9A7D9),
  ], const [0, 0.35, 0.7, 1]);
  _glow(canvas, Offset(w * 0.75, h * 0.2), s * 0.6, const Color(0x66FFFFFF));

  // Branches coming from the left and the right edges.
  final bark = Paint()
    ..color = const Color(0xFF4A2C33)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final blossoms = <Offset>[];
  void branch(Offset from, double angle, double length, double width, int depth) {
    if (depth == 0 || width < 0.6) return;
    final to = from + Offset(math.cos(angle), math.sin(angle)) * length;
    final bend = from + Offset(math.cos(angle + 0.3), math.sin(angle + 0.3)) * length * 0.5;
    bark.strokeWidth = width;
    canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..quadraticBezierTo(bend.dx, bend.dy, to.dx, to.dy),
        bark);
    blossoms.add(to);
    if (depth <= 3) blossoms.add(Offset.lerp(from, to, 0.6)!);
    for (var i = 0; i < 2; i++) {
      branch(to, angle + (rng.nextDouble() - 0.5) * 1.1, length * (0.6 + rng.nextDouble() * 0.2),
          width * 0.65, depth - 1);
    }
  }

  branch(Offset(-s * 0.05, h * 0.18), -0.15, s * 0.34, s * 0.04, 6);
  branch(Offset(w + s * 0.05, h * 0.42), math.pi + 0.25, s * 0.3, s * 0.035, 5);

  // Flowers: five round petals and a darker heart.
  final petal = Paint();
  for (final c in blossoms) {
    for (var k = 0; k < 4; k++) {
      final center = c + Offset((rng.nextDouble() - 0.5) * s * 0.09,
          (rng.nextDouble() - 0.5) * s * 0.09);
      final r = s * (0.009 + rng.nextDouble() * 0.01);
      petal.color = [
        const Color(0xFFFFFFFF),
        const Color(0xFFFFE4EC),
        const Color(0xFFFFB7CC),
        const Color(0xFFF79AB8),
      ][rng.nextInt(4)];
      final turn = rng.nextDouble() * math.pi;
      for (var p = 0; p < 5; p++) {
        final a = turn + p * 2 * math.pi / 5;
        canvas.drawCircle(center + Offset(math.cos(a), math.sin(a)) * r, r * 0.85, petal);
      }
      canvas.drawCircle(center, r * 0.45, Paint()..color = const Color(0xFFD6577D));
    }
  }

  // Falling petals.
  for (var i = 0; i < 70; i++) {
    final c = Offset(rng.nextDouble() * w, rng.nextDouble() * h);
    final r = s * (0.006 + rng.nextDouble() * 0.008);
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(rng.nextDouble() * math.pi);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: r * 2.2, height: r * 1.3),
        Paint()..color = Color.fromRGBO(255, 183, 204, 0.55 + rng.nextDouble() * 0.4));
    canvas.restore();
  }
}

// --- Starry night ------------------------------------------------------------

void _stars(Canvas canvas, Size size) {
  final rng = math.Random(11);
  final w = size.width, h = size.height, s = size.shortestSide;
  _gradient(canvas, size, const [
    Color(0xFF050816), Color(0xFF0B1433), Color(0xFF1B1747), Color(0xFF2A1B4F),
  ], const [0, 0.4, 0.75, 1]);
  // Milky way: a faint diagonal band of tiny stars.
  final band = Paint();
  for (var i = 0; i < 900; i++) {
    final t = rng.nextDouble();
    final spread = (rng.nextDouble() - 0.5) * s * 0.28 * (rng.nextDouble() + 0.3);
    final p = Offset(t * w, h * 0.65 - t * h * 0.5) + Offset(spread * 0.5, spread);
    band.color = Color.fromRGBO(210, 220, 255, 0.08 + rng.nextDouble() * 0.3);
    canvas.drawCircle(p, s * 0.0012, band);
  }
  _glow(canvas, Offset(w * 0.5, h * 0.4), s * 0.5, const Color(0x226A5ACD));
  _starField(canvas, size, rng, count: 320, maxY: 0.85);
  // Crescent moon.
  final moon = Offset(w * 0.78, h * 0.16);
  final r = s * 0.07;
  _glow(canvas, moon, r * 4, const Color(0x44FFF4D6));
  canvas.saveLayer(Rect.fromCircle(center: moon, radius: r * 2), Paint());
  canvas.drawCircle(moon, r, Paint()..color = const Color(0xFFFFF4D6));
  canvas.drawCircle(moon + Offset(r * 0.45, -r * 0.25), r * 0.9,
      Paint()..blendMode = BlendMode.clear);
  canvas.restore();
  // Hills.
  _ridge(canvas, size, rng, base: 0.9, height: 0.08, color: const Color(0xFF0A0B1E), peaks: 4);
  _ridge(canvas, size, rng, base: 0.96, height: 0.06, color: const Color(0xFF040510), peaks: 5);
}

// --- Northern lights ---------------------------------------------------------

void _aurora(Canvas canvas, Size size) {
  final rng = math.Random(23);
  final w = size.width, h = size.height, s = size.shortestSide;
  _gradient(canvas, size, const [
    Color(0xFF020B14), Color(0xFF06202B), Color(0xFF0A2A33), Color(0xFF071820),
  ], const [0, 0.4, 0.7, 1]);
  _starField(canvas, size, rng, count: 180, maxY: 0.6);
  // Curtains: vertical streaks along a wave, green fading to violet.
  void curtain(double y, double amplitude, Color top, Color bottom, double phase) {
    for (var x = -s * 0.1; x < w + s * 0.1; x += s * 0.006) {
      final wave = math.sin(x / w * math.pi * 2.2 + phase) * amplitude * h;
      final base = y * h + wave;
      final height = h * (0.18 + 0.12 * math.sin(x / w * 7 + phase * 2).abs());
      canvas.drawRect(
        Rect.fromLTWH(x, base - height, s * 0.008, height),
        Paint()
          ..shader = Gradient.linear(Offset(x, base - height), Offset(x, base),
              [top.withValues(alpha: 0), top.withValues(alpha: 0.18), bottom.withValues(alpha: 0.35)],
              [0, 0.6, 1]),
      );
    }
  }

  curtain(0.42, 0.05, const Color(0xFF8E5CFF), const Color(0xFF3CFFB0), 0.4);
  curtain(0.5, 0.07, const Color(0xFF4FD1FF), const Color(0xFF52FF9A), 2.1);
  _glow(canvas, Offset(w * 0.4, h * 0.45), s * 0.6, const Color(0x2238FFB0));
  _ridge(canvas, size, rng, base: 0.82, height: 0.14, color: const Color(0xFF0B1E26), peaks: 5);
  _ridge(canvas, size, rng, base: 0.92, height: 0.1, color: const Color(0xFF040D12), peaks: 7);
}

// --- Sunset ------------------------------------------------------------------

void _sunset(Canvas canvas, Size size) {
  final rng = math.Random(5);
  final w = size.width, h = size.height, s = size.shortestSide;
  _gradient(canvas, size, const [
    Color(0xFF2B1B4F), Color(0xFF7A2E6B), Color(0xFFE0566B), Color(0xFFFFA26B), Color(0xFFFFD39A),
  ], const [0, 0.3, 0.55, 0.72, 0.8]);
  final sun = Offset(w * 0.5, h * 0.68);
  _glow(canvas, sun, s * 0.7, const Color(0x66FFD39A));
  canvas.drawCircle(sun, s * 0.13, Paint()..color = const Color(0xFFFFE7B8));
  // Thin clouds.
  final cloud = Paint()..color = const Color(0x33FFE0D0);
  for (var i = 0; i < 7; i++) {
    final y = h * (0.35 + rng.nextDouble() * 0.25);
    final x = rng.nextDouble() * w;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: s * (0.3 + rng.nextDouble() * 0.5), height: s * 0.012),
            Radius.circular(s)),
        cloud);
  }
  _ridge(canvas, size, rng, base: 0.76, height: 0.1, color: const Color(0xFF8A3A64), peaks: 4);
  _ridge(canvas, size, rng, base: 0.84, height: 0.1, color: const Color(0xFF5A2350), peaks: 5);
  _ridge(canvas, size, rng, base: 0.93, height: 0.08, color: const Color(0xFF2E1233), peaks: 6);
}

// --- Ocean -------------------------------------------------------------------

void _ocean(Canvas canvas, Size size) {
  final rng = math.Random(17);
  final w = size.width, h = size.height, s = size.shortestSide;
  _gradient(canvas, size, const [
    Color(0xFF7FD3E8), Color(0xFF2B8DB8), Color(0xFF0D4D7A), Color(0xFF062A4A), Color(0xFF031827),
  ], const [0, 0.25, 0.5, 0.75, 1]);
  // Light rays from the surface.
  for (var i = 0; i < 6; i++) {
    final x = w * (0.1 + rng.nextDouble() * 0.8);
    final spread = s * (0.05 + rng.nextDouble() * 0.12);
    canvas.drawPath(
      Path()
        ..moveTo(x - spread * 0.3, 0)
        ..lineTo(x + spread * 0.3, 0)
        ..lineTo(x + spread * 2, h * 0.8)
        ..lineTo(x - spread, h * 0.8)
        ..close(),
      Paint()
        ..shader = Gradient.linear(Offset(x, 0), Offset(x, h * 0.8),
            [const Color(0x33FFFFFF), const Color(0x00FFFFFF)]),
    );
  }
  // Bubbles.
  final bubble = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = s * 0.002;
  for (var i = 0; i < 40; i++) {
    bubble.color = Color.fromRGBO(220, 245, 255, 0.2 + rng.nextDouble() * 0.4);
    canvas.drawCircle(Offset(rng.nextDouble() * w, h * (0.3 + rng.nextDouble() * 0.6)),
        s * (0.004 + rng.nextDouble() * 0.012), bubble);
  }
  // Waves seen from below, then the sea floor.
  for (var layer = 0; layer < 3; layer++) {
    final y = h * (0.86 + layer * 0.05);
    final path = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w; x += w / 40) {
      path.lineTo(x, y + math.sin(x / w * math.pi * (3 + layer) + layer) * s * 0.02);
    }
    path
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(path, Paint()..color = Color.lerp(const Color(0xFF0B3B5C), const Color(0xFF02101C), layer / 2)!);
  }
}

// --- Misty mountains ---------------------------------------------------------

void _mountains(Canvas canvas, Size size) {
  final rng = math.Random(31);
  final w = size.width, h = size.height, s = size.shortestSide;
  _gradient(canvas, size, const [
    Color(0xFFDDE8E3), Color(0xFFB9D3CB), Color(0xFF8FB5AA), Color(0xFF4F7D72),
  ], const [0, 0.35, 0.6, 1]);
  _glow(canvas, Offset(w * 0.3, h * 0.25), s * 0.5, const Color(0x55FFFBEA));
  const layers = [
    Color(0xFF9DBFB5), Color(0xFF7FA79B), Color(0xFF5E8A7E), Color(0xFF3F6B60), Color(0xFF23453D),
  ];
  for (var i = 0; i < layers.length; i++) {
    _ridge(canvas, size, rng,
        base: 0.5 + i * 0.1, height: 0.16 - i * 0.015, color: layers[i], peaks: 4 + i);
    // Mist between the layers.
    canvas.drawRect(
      Rect.fromLTWH(0, h * (0.45 + i * 0.1), w, h * 0.12),
      Paint()
        ..shader = Gradient.linear(Offset(0, h * (0.45 + i * 0.1)), Offset(0, h * (0.57 + i * 0.1)),
            [const Color(0x00FFFFFF), const Color(0x33FFFFFF), const Color(0x00FFFFFF)], [0, 0.5, 1]),
    );
  }
  // Pine trees on the front ridge.
  final pine = Paint()..color = const Color(0xFF14302A);
  for (var i = 0; i < 26; i++) {
    final x = rng.nextDouble() * w;
    final base = h * (0.95 + rng.nextDouble() * 0.05);
    final th = s * (0.08 + rng.nextDouble() * 0.1);
    canvas.drawPath(
        Path()
          ..moveTo(x, base - th)
          ..lineTo(x + th * 0.22, base)
          ..lineTo(x - th * 0.22, base)
          ..close(),
        pine);
  }
}
