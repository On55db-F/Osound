// =============================================================================
// Settings > General > Theme.
//
//  - Classic: the Osound dark theme.
//  - Colors: an accent (any hue) and a background (dark or light).
//  - Follows the song: the accent comes from the playing song's artwork.
//  - Picture: a built-in picture or the user's own photo (copied into the
//    app's storage, never sent anywhere), the colors taken from it.
// The whole app follows each change right away.
// =============================================================================

import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/diagnostics.dart';
import '../../core/theme.dart';
import '../../core/theme_config.dart';
import '../../l10n/l10n.dart';
import '../../providers/theme_providers.dart';
import '../theme/theme_image.dart';
import '../theme/theme_pictures.dart';
import 'settings_widgets.dart';

class ThemeScreen extends ConsumerWidget {
  const ThemeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final config = ref.watch(themeConfigProvider);
    final choice = ref.read(themeConfigProvider.notifier);
    void set(ThemeConfig value) => choice.set(value);

    return Scaffold(
      appBar: AppBar(title: Text(l.theme)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          SettingsSection(l.themeStyle),
          for (final kind in ThemeKind.values)
            ChoiceTile(
              title: themeKindLabel(kind, l),
              subtitle: _kindDescription(kind, l),
              selected: config.kind == kind,
              onTap: () => set(config.copyWith(kind: kind)),
            ),
          if (config.kind == ThemeKind.colors) ...[
            SettingsSection(l.themeAccent),
            _Swatches(
              colors: ThemeConfig.accentChoices,
              selected: config.accent,
              onPick: (c) => set(config.copyWith(accent: c)),
            ),
            _HueSlider(
              color: Color(config.accent),
              label: l.themeOtherColor,
              onChanged: (c) => set(config.copyWith(accent: c.toARGB32())),
            ),
            SettingsSection(l.themeBackground),
            _Swatches(
              colors: ThemeConfig.backgroundChoices,
              selected: config.background,
              onPick: (c) => set(config.copyWith(background: c)),
            ),
            SettingsNote(l.themeContrastNote, small: true),
          ],
          if (config.kind == ThemeKind.image) ...[
            SettingsSection(l.themePicture),
            _PictureGrid(config: config, onPick: (id) => set(config.copyWith(image: id))),
            SwitchListTile(
              value: config.blur,
              onChanged: (v) => set(config.copyWith(blur: v)),
              secondary: const Icon(Icons.blur_on_rounded),
              title: Text(l.themeBlur),
              subtitle: Text(l.themeBlurDesc),
            ),
            SettingsNote(l.themePictureNote, small: true),
          ],
        ],
      ),
    );
  }

  static String _kindDescription(ThemeKind kind, AppLocalizations l) => switch (kind) {
        ThemeKind.classic => l.themeClassicDesc,
        ThemeKind.colors => l.themeColorsDesc,
        ThemeKind.artwork => l.themeArtworkDesc,
        ThemeKind.image => l.themeImageDesc,
      };
}

String themeKindLabel(ThemeKind kind, AppLocalizations l) => switch (kind) {
      ThemeKind.classic => l.themeClassic,
      ThemeKind.colors => l.themeColors,
      ThemeKind.artwork => l.themeArtwork,
      ThemeKind.image => l.themeImage,
    };

String themePictureLabel(String id, AppLocalizations l) => switch (id) {
      'sakura' => l.pictureSakura,
      'stars' => l.pictureStars,
      'aurora' => l.pictureAurora,
      'sunset' => l.pictureSunset,
      'ocean' => l.pictureOcean,
      'mountains' => l.pictureMountains,
      _ => l.pictureYourPhoto,
    };

/// Round color swatches; the selected one has a ring and a check mark.
class _Swatches extends StatelessWidget {
  const _Swatches({required this.colors, required this.selected, required this.onPick});

  final List<int> colors;
  final int selected;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final value in colors)
            Semantics(
              button: true,
              selected: value == selected,
              label: '#${(value & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
              child: GestureDetector(
                onTap: () => onPick(value),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Color(value),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: value == selected ? context.accent : context.muted(0.24),
                      width: value == selected ? 3 : 1,
                    ),
                  ),
                  child: value == selected
                      ? Icon(Icons.check_rounded,
                          size: 20,
                          color: Color(value).computeLuminance() > 0.4
                              ? Colors.black
                              : Colors.white)
                      : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Any hue of the color wheel, at the lightness and saturation of a good
/// accent.
class _HueSlider extends StatefulWidget {
  const _HueSlider({required this.color, required this.label, required this.onChanged});

  final Color color;
  final String label;
  final ValueChanged<Color> onChanged;

  @override
  State<_HueSlider> createState() => _HueSliderState();
}

class _HueSliderState extends State<_HueSlider> {
  late double _hue = HSVColor.fromColor(widget.color).hue;

  static Color _colorAt(double hue) => HSLColor.fromAHSL(1, hue, 0.8, 0.6).toColor();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label, style: TextStyle(color: context.muted(0.7))),
          Container(
            height: 10,
            margin: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              gradient: LinearGradient(colors: [
                for (var h = 0; h <= 360; h += 30) _colorAt(h.toDouble()),
              ]),
            ),
          ),
          Slider(
            value: _hue,
            max: 360,
            activeColor: _colorAt(_hue),
            inactiveColor: Colors.transparent,
            thumbColor: _colorAt(_hue),
            onChanged: (v) => setState(() => _hue = v),
            // Saved once the finger is lifted: one theme change, not one
            // per pixel of movement.
            onChangeEnd: (v) => widget.onChanged(_colorAt(v)),
          ),
        ],
      ),
    );
  }
}

/// Built-in pictures and the user's photo.
class _PictureGrid extends ConsumerWidget {
  const _PictureGrid({required this.config, required this.onPick});

  final ThemeConfig config;
  final ValueChanged<String> onPick;

  Future<void> _pickPhoto(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    try {
      final file = await FilePicker.pickFile(type: FileType.image, dialogTitle: l.pictureYourPhoto);
      if (file == null) return;
      final length = file.lengthSync() ?? await file.length();
      // Photos only (a phone photo is a few MB); a huge file is refused.
      if (length == null || length > 40 * 1024 * 1024) {
        if (context.mounted) showSettingsSnack(context, l.themePhotoError);
        return;
      }
      final target = await customThemePhoto();
      await target.writeAsBytes(await file.readAsBytes(), flush: true);
      unawaited(FilePicker.clearTemporaryFiles().catchError((_) {}));
      ref.read(themeConfigProvider.notifier).photoChanged();
      onPick(ThemeConfig.customImage);
    } catch (e) {
      diag.error('Choix de la photo du thème impossible : $e');
      if (context.mounted) showSettingsSnack(context, l.themePhotoError);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final loading = ref.watch(themeImageProvider).isLoading;
    Widget tile(String id, Widget picture, VoidCallback onTap) {
      final selected = config.image == id;
      return GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 9 / 16,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? context.accent : context.muted(0.15),
                    width: selected ? 3 : 1,
                  ),
                ),
                child: Stack(fit: StackFit.expand, children: [
                  picture,
                  if (selected && loading)
                    const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ]),
              ),
            ),
            const SizedBox(height: 6),
            Text(themePictureLabel(id, l),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: context.muted(0.8))),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 9 / 19,
        children: [
          for (final id in ThemeConfig.builtInImages)
            tile(
              id,
              RepaintBoundary(child: CustomPaint(painter: _PicturePainter(id))),
              () => onPick(id),
            ),
          tile(
            ThemeConfig.customImage,
            ColoredBox(
              color: context.colors.surfaceContainerHighest,
              child: Icon(Icons.add_photo_alternate_outlined, size: 32, color: context.muted(0.7)),
            ),
            () => _pickPhoto(context, ref),
          ),
        ],
      ),
    );
  }
}

class _PicturePainter extends CustomPainter {
  const _PicturePainter(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) => paintThemePicture(id, canvas, size);

  @override
  bool shouldRepaint(_PicturePainter oldDelegate) => oldDelegate.id != id;
}
