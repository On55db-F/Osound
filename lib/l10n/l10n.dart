// =============================================================================
// Languages: English, French, Spanish, German.
//
// The texts live in lib/l10n/app_<code>.arb (English is the template and the
// fallback); `flutter gen-l10n` turns them into AppLocalizations. Everything
// is compiled into the app: nothing is downloaded or read from disk, and
// switching language costs nothing at startup.
//
// The language is chosen on first launch (LanguageScreen) and can be changed
// in Settings. Until then, the phone's language is used when Osound has it,
// English otherwise.
// =============================================================================

import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/widgets.dart' show BuildContext;

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Supported languages, in the order they are offered, with their own name
/// (always written in that language).
const kLanguageNames = <String, String>{
  'en': 'English',
  'fr': 'Français',
  'es': 'Español',
  'de': 'Deutsch',
};

/// Fallback when the phone's language isn't one of [kLanguageNames].
const kDefaultLanguage = 'en';

/// True if [code] is one of the supported languages.
bool isSupportedLanguage(String? code) =>
    code != null && kLanguageNames.containsKey(code);

/// First of the phone's preferred languages that Osound has, else English.
String deviceLanguage([List<Locale>? preferred]) {
  for (final locale in preferred ?? PlatformDispatcher.instance.locales) {
    if (isSupportedLanguage(locale.languageCode)) return locale.languageCode;
  }
  return kDefaultLanguage;
}

/// Texts for [code] (any unsupported code falls back to English).
AppLocalizations l10nFor(String code) =>
    lookupAppLocalizations(Locale(isSupportedLanguage(code) ? code : kDefaultLanguage));

/// Texts in the current language for code that runs outside the widget tree
/// (player errors, the updater). Kept in sync by the app when the language
/// changes.
AppLocalizations currentL10n = l10nFor(deviceLanguage());

extension L10nContext on BuildContext {
  /// Texts in the language of this part of the screen.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
