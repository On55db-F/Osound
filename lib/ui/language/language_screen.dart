// =============================================================================
// First-launch language screen, shown in place of the app until a language
// is picked. The phone's language is preselected when Osound has it, and the
// screen's own texts switch as soon as another language is tapped, so the
// user sees the result before confirming. Can be changed later in Settings.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import '../settings/settings_widgets.dart';
import '../splash/osound_logo.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  String _selected = deviceLanguage();
  bool _saving = false;

  Future<void> _confirm() async {
    setState(() => _saving = true);
    await ref.read(languageProvider.notifier).set(_selected);
  }

  @override
  Widget build(BuildContext context) {
    return Localizations.override(
      context: context,
      locale: Locale(_selected),
      child: Builder(builder: (context) {
        final l = context.l10n;
        final theme = Theme.of(context);
        return Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),
                const Center(child: OsoundLogo(size: 56)),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    l.languageScreenTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 8),
                SettingsNote(l.languageScreenNote, small: true),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      for (final entry in kLanguageNames.entries)
                        ChoiceTile(
                          title: entry.value,
                          selected: entry.key == _selected,
                          onTap: () => setState(() => _selected = entry.key),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: FilledButton(
                    onPressed: _saving ? null : _confirm,
                    child: Text(l.continueAction),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
