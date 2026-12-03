// =============================================================================
// Settings > Library > Back up / Restore.
//
// The backup file is written and opened through the system's file picker
// (Android Storage Access Framework, iOS Files): no storage permission, no
// account, no server. See lib/data/backup/library_backup.dart for the
// format.
// =============================================================================

import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_version.dart';
import '../../core/diagnostics.dart';
import '../../data/backup/library_backup.dart';
import '../../l10n/l10n.dart';
import '../../providers/core_providers.dart';
import '../../providers/settings_apply.dart';
import 'settings_widgets.dart';

/// Saves the whole library and the settings to a file the user picks.
Future<void> backupLibrary(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final library = ref.read(libraryRepositoryProvider);
  final backup = LibraryBackup(
    favorites: library.favorites,
    playlists: library.playlists,
    history: library.recentsWithTime,
    settings: BackupSettings.capture(
      ref.read(appSettingsProvider),
      reduceMotion: ref.read(reduceMotionProvider),
    ),
  );
  final text = encodeBackup(backup, appVersion: kAppVersion);
  try {
    final saved = await FilePicker.saveFile(
      fileName: backupFileName(DateTime.now()),
      bytes: Uint8List.fromList(utf8.encode(text)),
      mimeType: 'application/json',
      dialogTitle: l.backupLibrary,
    );
    if (saved != null && context.mounted) showSettingsSnack(context, l.backupSaved);
  } catch (e) {
    diag.error('Sauvegarde de la bibliothèque impossible : $e');
    if (context.mounted) showSettingsSnack(context, l.backupFileError);
  }
}

/// Opens a backup file, shows what it holds, and restores it once
/// confirmed. Returns true when something was restored.
Future<bool> restoreLibrary(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final LibraryBackup? backup;
  try {
    final file = await FilePicker.pickFile(dialogTitle: l.restoreLibrary);
    if (file == null) return false;
    final length = file.lengthSync() ?? await file.length();
    backup = length == null || length > kMaxBackupBytes
        ? null
        : decodeBackup(await file.readAsBytes());
  } catch (e) {
    diag.error('Lecture de la sauvegarde impossible : $e');
    if (context.mounted) showSettingsSnack(context, l.backupFileError);
    return false;
  }
  if (!context.mounted) return false;
  if (backup == null) {
    showSettingsSnack(context, l.backupInvalid);
    return false;
  }

  final contents = [
    if (backup.favorites.isNotEmpty) l.backupFavorites(backup.favorites.length),
    if (backup.playlists.isNotEmpty) l.backupPlaylists(backup.playlists.length),
    if (backup.history.isNotEmpty) l.backupHistory(backup.history.length),
    if (backup.settings != null) l.backupSettings,
  ].join('\n• ');
  final date = backup.createdAt == null
      ? null
      : DateFormat.yMMMd(Localizations.localeOf(context).languageCode)
          .format(backup.createdAt!.toLocal());
  final ok = await confirmAction(
    context,
    title: l.restoreTitle,
    message: [
      if (date != null) l.restoreFrom(date),
      '• $contents',
      l.restoreMessage,
    ].join('\n\n'),
    action: l.restoreAction,
  );
  if (!ok) return false;

  final settings = ref.read(appSettingsProvider);
  try {
    // Settings first: the history rules from the file then apply.
    if (backup.settings != null) {
      await backup.settings!.applyTo(settings);
      await applyAllSettings(ref);
    }
    await ref.read(libraryRepositoryProvider).restore(
          favorites: backup.favorites,
          playlists: backup.playlists,
          history: backup.history,
        );
  } catch (e) {
    diag.error('Restauration de la sauvegarde impossible : $e');
    if (context.mounted) showSettingsSnack(context, l.backupFileError);
    return false;
  }
  final language = backup.settings?.language;
  if (language != null && language != ref.read(languageProvider)) {
    // The whole app switches language right away.
    await ref.read(languageProvider.notifier).set(language);
  }
  if (context.mounted) showSettingsSnack(context, context.l10n.restoreDone);
  return true;
}
