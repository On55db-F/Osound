// =============================================================================
// Journal de diagnostic de la lecture.
//
// Chaque étape du chargement d'un titre (stratégie essayée, code HTTP,
// octets reçus, état du lecteur, délais dépassés…) y est notée. L'écran
// "En lecture" affiche la dernière étape pendant un chargement qui traîne,
// et le bouton "Diagnostic" montre tout le journal, copiable pour un
// rapport de bug.
//
// Vie privée : le journal reste en MÉMOIRE (jamais écrit sur disque, jamais
// envoyé). Les URLs sont réduites à leur hôte : pas de jeton ni d'IP dedans.
// =============================================================================

import 'package:flutter/foundation.dart';

class DiagnosticEntry {
  const DiagnosticEntry(this.time, this.message, {this.isError = false});

  final DateTime time;
  final String message;
  final bool isError;

  String get timeLabel {
    String two(int v) => v.toString().padLeft(2, '0');
    final ms = (time.millisecond ~/ 100).toString();
    return '${two(time.hour)}:${two(time.minute)}:${two(time.second)}.$ms';
  }

  @override
  String toString() => '$timeLabel ${isError ? '✗' : '·'} $message';
}

class PlaybackDiagnostics {
  PlaybackDiagnostics._();

  static final instance = PlaybackDiagnostics._();

  static const _maxEntries = 200;

  /// Les entrées, de la plus ancienne à la plus récente.
  final entries = ValueNotifier<List<DiagnosticEntry>>(const []);

  void log(String message, {bool error = false}) {
    debugPrint('[Diagnostic] $message');
    final next = [...entries.value, DiagnosticEntry(DateTime.now(), message, isError: error)];
    if (next.length > _maxEntries) next.removeRange(0, next.length - _maxEntries);
    entries.value = List.unmodifiable(next);
  }

  void error(String message) => log(message, error: true);

  /// Marque le début du chargement d'un nouveau titre (séparateur lisible).
  void startTrack(String id, String title) => log('━━ $title ($id)');

  void clear() => entries.value = const [];

  /// Texte complet, à coller dans un rapport de bug.
  String export() => entries.value.map((e) => e.toString()).join('\n');
}

/// Raccourci global.
final diag = PlaybackDiagnostics.instance;

/// Hôte seul d'une URL (les URLs de flux contiennent des jetons et l'IP).
String hostOf(Uri url) => url.host.isEmpty ? url.toString() : url.host;
