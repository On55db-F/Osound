// =============================================================================
// Small building blocks shared by the Settings screens.
// =============================================================================

import 'package:material_ui/material_ui.dart';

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
          color: small ? Colors.white54 : Colors.white70,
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
}) {
  return showDialog<T>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: [
        for (final value in values)
          ChoiceTile(
            title: label(value),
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
          child: const Text('Annuler'),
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

/// "12,3 Mo", "850 Ko", "1,2 Go" (French decimal comma).
String formatBytes(int bytes) {
  const kb = 1024, mb = kb * 1024, gb = mb * 1024;
  String one(double v) => v.toStringAsFixed(v >= 100 ? 0 : 1).replaceAll('.', ',');
  if (bytes >= gb) return '${one(bytes / gb)} Go';
  if (bytes >= mb) return '${one(bytes / mb)} Mo';
  if (bytes >= kb) return '${(bytes / kb).round()} Ko';
  return '$bytes o';
}

/// "512 Mo", "1 Go", "2 Go".
String formatMegabytes(int mb) => mb >= 1024 && mb % 1024 == 0 ? '${mb ~/ 1024} Go' : '$mb Mo';
