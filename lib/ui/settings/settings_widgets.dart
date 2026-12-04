// =============================================================================
// Small building blocks shared by the Settings screens.
// =============================================================================

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../l10n/l10n.dart';

/// Title of a group of settings.
class SettingsSection extends StatelessWidget {
  const SettingsSection(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Text(
        title,
        style: theme.textTheme.labelLarge
            ?.copyWith(color: theme.colorScheme.primary, letterSpacing: 0.2),
      ),
    );
  }
}

/// Grey explanatory paragraph.
class SettingsNote extends StatelessWidget {
  const SettingsNote(this.text, {super.key, this.small = false});

  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Text(
        text,
        style: TextStyle(
          color: small ? context.muted(0.54) : context.muted(0.70),
          fontSize: small ? 12 : 14,
          height: 1.35,
        ),
      ),
    );
  }
}

/// One option of a single choice list (radio style).
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      selected: selected,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
    );
  }
}

/// Lets the user pick one value in a dialog. Returns null if dismissed.
Future<T?> pickChoice<T>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required T current,
  required String Function(T) label,
  String Function(T)? description,
}) {
  return showDialog<T>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: [
        for (final value in values)
          ChoiceTile(
            title: label(value),
            subtitle: description?.call(value),
            selected: value == current,
            onTap: () => Navigator.pop(context, value),
          ),
      ],
    ),
  );
}

/// Asks for confirmation before a destructive action.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Short confirmation at the bottom of the screen.
void showSettingsSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// "12.3 MB" in English, "12,3 Mo" in French… (units and decimal separator
/// of the language of [l]).
String formatBytes(int bytes, AppLocalizations l) {
  const kb = 1024, mb = kb * 1024, gb = mb * 1024;
  String one(double v) =>
      v.toStringAsFixed(v >= 100 ? 0 : 1).replaceAll('.', l.decimalSeparator);
  if (bytes >= gb) return l.sizeGB(one(bytes / gb));
  if (bytes >= mb) return l.sizeMB(one(bytes / mb));
  if (bytes >= kb) return l.sizeKB('${(bytes / kb).round()}');
  return l.sizeBytes('$bytes');
}

/// "512 MB", "1 GB", "2 GB" ("512 Mo"… in French).
String formatMegabytes(int mb, AppLocalizations l) =>
    mb >= 1024 && mb % 1024 == 0 ? l.sizeGB('${mb ~/ 1024}') : l.sizeMB('$mb');
