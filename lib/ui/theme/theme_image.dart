// =============================================================================
// Theme pictures, ready to draw: rendered (or, for the user's photo,
// decoded) once at the screen's size, blurred if asked, then kept as a PNG
// file in the app's own storage. The next launches only decode that file.
// On screen, the picture sits in its own layer (RepaintBoundary): it is not
// redrawn when the lists above it scroll. A theme picture costs no extra
// battery once it is shown.
//
// The app's colors are taken from the picture itself ([paletteFromImage]):
// its average color decides a dark or light look, and its most vivid color
// becomes the accent, checked for contrast.
// =============================================================================

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/theme.dart';
import '../../core/theme_config.dart';
import 'theme_pictures.dart';

/// A picture ready for the background, with the colors taken from it.
class ThemeImage {
  const ThemeImage(this.image, this.palette);

  final ui.Image image;
  final ThemePalette palette;

  /// Veil between the picture and the pages, so text always reads well.
  Color get scrim => palette.brightness == Brightness.dark
      ? const Color(0x8C000000)
      : const Color(0x99FFFFFF);
}

/// Where the user's own photo is kept (copied there when picked).
Future<File> customThemePhoto() async {
  final dir = await _themeDir();
  return File('${dir.path}/custom_photo');
}

Future<Directory> _themeDir() async {
  final base = await getApplicationSupportDirectory();
  final dir = Directory('${base.path}/theme');
  if (!dir.existsSync()) dir.createSync(recursive: true);
  return dir;
}

/// Pixel size of the pictures: the screen's, reduced a little (the picture
/// is veiled and often blurred, full resolution would only cost memory).
ui.Size _targetSize() {
  final views = ui.PlatformDispatcher.instance.views;
  var size = views.isEmpty ? const ui.Size(1080, 2340) : views.first.physicalSize;
  if (size.isEmpty) size = const ui.Size(1080, 2340);
  final scale = math.min(0.6, 1440 / math.max(size.width, size.height));
  return ui.Size((size.width * scale).roundToDouble(), (size.height * scale).roundToDouble());
}

/// Loads the picture [id] (a built-in one or [ThemeConfig.customImage]),
/// from the disk copy when there is one. Returns null if the user's photo
/// is missing or unreadable.
Future<ThemeImage?> loadThemeImage(String id, {required bool blur}) async {
  final size = _targetSize();
  final dir = await _themeDir();
  final w = size.width.toInt(), h = size.height.toInt();
  File? source;
  var stamp = 'v1';
  if (id == ThemeConfig.customImage) {
    source = await customThemePhoto();
    if (!source.existsSync()) return null;
    stamp = '${source.lastModifiedSync().millisecondsSinceEpoch}';
  }
  final cached = File('${dir.path}/${id}_${w}x${h}_${blur ? 'b' : 'n'}_$stamp.png');

  ui.Image? image;
  if (cached.existsSync()) {
    try {
      image = await _decode(await cached.readAsBytes());
    } catch (_) {
      cached.deleteSync();
    }
  }
  if (image == null) {
    final drawn = source != null
        ? await _coverPhoto(source, size)
        : await _render(size, (canvas) => paintThemePicture(id, canvas, size));
    if (drawn == null) return null;
    image = blur ? await _blurred(drawn, size) : drawn;
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    if (png != null) {
      // Older copies of this picture (other size, other photo) go away.
      for (final old in dir.listSync().whereType<File>()) {
        if (old.path.contains('/${id}_') && old.path.endsWith('.png')) {
          try {
            old.deleteSync();
          } catch (_) {}
        }
      }
      await cached.writeAsBytes(png.buffer.asUint8List(), flush: true);
    }
  }
  return ThemeImage(image, await paletteFromImage(image));
}

Future<ui.Image> _decode(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  codec.dispose();
  return frame.image;
}

Future<ui.Image> _render(ui.Size size, void Function(Canvas) paint) {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder));
  final picture = recorder.endRecording();
  return picture.toImage(size.width.toInt(), size.height.toInt());
}

/// The photo, decoded at about the screen's size and cropped to fill it.
Future<ui.Image?> _coverPhoto(File file, ui.Size size) async {
  try {
    final bytes = await file.readAsBytes();
    // Decode at a reduced size straight away (a 12 MP photo would take
    // ~48 MB of memory at full size).
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final scale = math.max(size.width / descriptor.width, size.height / descriptor.height);
    final codec = await descriptor.instantiateCodec(
      targetWidth: (descriptor.width * scale).ceil(),
      targetHeight: (descriptor.height * scale).ceil(),
    );
    final photo = (await codec.getNextFrame()).image;
    codec.dispose();
    descriptor.dispose();
    buffer.dispose();
    return await _render(size, (canvas) {
      final dx = (size.width - photo.width) / 2, dy = (size.height - photo.height) / 2;
      canvas.drawImage(photo, Offset(dx, dy), Paint()..filterQuality = FilterQuality.medium);
    });
  } catch (_) {
    return null;
  }
}

Future<ui.Image> _blurred(ui.Image image, ui.Size size) => _render(size, (canvas) {
      final sigma = size.shortestSide / 60;
      canvas.drawImage(
        image,
        Offset.zero,
        Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.clamp),
      );
    });

/// The app's colors, taken from [image]: a dark or light look from its
/// average brightness, and its most vivid color as the accent.
Future<ThemePalette> paletteFromImage(ui.Image image) async {
  // Read a 32 x 32 copy: enough for colors, nearly free.
  const side = 32;
  final small = await _render(const ui.Size(32, 32), (canvas) {
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      const Rect.fromLTWH(0, 0, 32, 32),
      Paint()..filterQuality = FilterQuality.medium,
    );
  });
  final data = await small.toByteData(format: ui.ImageByteFormat.rawRgba);
  small.dispose();
  if (data == null) return const ThemePalette.classic();
  return paletteFromPixels(data.buffer.asUint8List(), side * side);
}

/// [paletteFromImage] on raw RGBA bytes (testable without a GPU).
ThemePalette paletteFromPixels(Uint8List rgba, int count) {
  var r = 0.0, g = 0.0, b = 0.0;
  // Hue buckets (15° each), weighted by how vivid each pixel is.
  final score = List<double>.filled(24, 0);
  final weight = List<double>.filled(24, 0);
  final sums = List.generate(24, (_) => [0.0, 0.0, 0.0]);
  for (var i = 0; i < count; i++) {
    final pr = rgba[i * 4], pg = rgba[i * 4 + 1], pb = rgba[i * 4 + 2];
    r += pr;
    g += pg;
    b += pb;
    final hsv = HSVColor.fromColor(Color.fromARGB(255, pr, pg, pb));
    final vivid = hsv.saturation * hsv.value;
    if (vivid < 0.15) continue;
    final bucket = (hsv.hue / 15).floor() % 24;
    score[bucket] += vivid * vivid;
    weight[bucket] += vivid;
    sums[bucket][0] += pr * vivid;
    sums[bucket][1] += pg * vivid;
    sums[bucket][2] += pb * vivid;
  }
  final average =
      Color.fromARGB(255, (r / count).round(), (g / count).round(), (b / count).round());
  var best = -1;
  for (var i = 0; i < 24; i++) {
    if (score[i] > 0 && (best < 0 || score[i] > score[best])) best = i;
  }
  var accent = OsoundTheme.accent;
  if (best >= 0) {
    final w = weight[best];
    final mean = Color.fromARGB(
      255,
      (sums[best][0] / w).round().clamp(0, 255),
      (sums[best][1] / w).round().clamp(0, 255),
      (sums[best][2] / w).round().clamp(0, 255),
    );
    // A vivid accent: well saturated, mid lightness.
    final hsl = HSLColor.fromColor(mean);
    accent = hsl.withSaturation(math.max(hsl.saturation, 0.65)).withLightness(0.6).toColor();
  }
  // What the pages actually sit on: the average color under the veil
  // ([ThemeImage.scrim]).
  final dark = average.computeLuminance() <= 0.45;
  final veiled = dark
      ? Color.lerp(average, Colors.black, 0.55)!
      : Color.lerp(average, Colors.white, 0.6)!;
  return ThemePalette(accent: accent, background: veiled, transparent: true);
}

/// The page backdrop of an image theme: the picture in its own layer, and a
/// veil that keeps text readable.
class ThemeBackdrop extends StatelessWidget {
  const ThemeBackdrop({super.key, required this.theme, required this.child});

  final ThemeImage theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: RawImage(image: theme.image, fit: BoxFit.cover),
        ),
        ColoredBox(color: theme.scrim),
        child,
      ],
    );
  }
}
