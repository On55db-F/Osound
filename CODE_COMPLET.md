# Osound : code complet, fichier par fichier

Ordre de lecture conseillé : configuration, données, source, audio, état, UI.

## `pubspec.yaml`

```yaml
# =============================================================================
# Osound — lecteur de musique en streaming, open source, gratuit, sans pub,
# sans collecte de données, économe en batterie.
#
# Versions ÉPINGLÉES (sans ^) : builds reproductibles, aucune mise à jour
# silencieuse d'une dépendance. Résolues et vérifiées avec Flutter 3.50.1
# (Dart 3.14.0) le 2 décembre 2026. Pour mettre à jour : `flutter pub outdated`.
# =============================================================================

name: osound
description: "Osound : streaming musical open source, gratuit, sans publicité et sans pistage."
publish_to: 'none'
version: 0.1.0+1

environment:
  sdk: ^3.14.0
  flutter: ">=3.50.0"

dependencies:
  flutter:
    sdk: flutter

  # Widgets Material (sortis du SDK Flutter depuis la 3.47).
  material_ui: 1.12.0

  # --- Audio -----------------------------------------------------------------
  # Lecteur (ExoPlayer sur Android, AVPlayer sur iOS).
  just_audio: 0.10.6
  # Lecture en arrière-plan + MediaSession (écran de verrouillage,
  # centre de contrôle iOS, Bluetooth, Android Auto/Wear).
  audio_service: 0.18.19
  # Focus audio, appels entrants, casque débranché.
  audio_session: 0.2.4

  # --- État ------------------------------------------------------------------
  flutter_riverpod: 3.5.0

  # --- Réseau / source -------------------------------------------------------
  dio: 5.11.1
  # Repli pour la résolution des flux YouTube quand l'appel InnerTube direct
  # échoue (bibliothèque maintenue, mise à jour quand YouTube change).
  youtube_explode_dart: 3.1.0

  # --- Stockage & cache ------------------------------------------------------
  # Fork maintenu de Hive (Isar n'est plus maintenu).
  hive_ce: 2.24.0
  hive_ce_flutter: 2.6.0
  path_provider: 2.1.6
  # Cache disque des pochettes (s'appuie sur flutter_cache_manager).
  cached_network_image: 4.1.1
  flutter_cache_manager: 3.5.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: 6.0.0

flutter:
  uses-material-design: true
```

## `android/app/src/main/AndroidManifest.xml`

```xml
<!--
  Osound — configuration Android.

  Permissions demandées : le strict minimum pour une app de streaming.
  AUCUNE permission de localisation, contacts, publicité (AD_ID), etc.
-->
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools">

    <!-- Réseau : streaming et recherche. -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

    <!-- Lecture en arrière-plan via un service de premier plan (audio_service).
         WAKE_LOCK : utilisé par le lecteur UNIQUEMENT pendant la lecture ;
         il est relâché en pause (androidStopForegroundOnPause). -->
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />

    <!-- Android 13+ : afficher la notification de lecture. -->
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

    <!-- Garantie "zéro pistage" : on retire explicitement l'identifiant
         publicitaire au cas où une dépendance tenterait de l'ajouter. -->
    <uses-permission android:name="com.google.android.gms.permission.AD_ID"
        tools:node="remove" />

    <application
        android:label="Osound"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:networkSecurityConfig="@xml/network_security_config"
        android:allowBackup="false"
        android:enableOnBackInvokedCallback="true">

        <!-- AudioServiceActivity (voir MainActivity.kt) : nécessaire pour
             qu'audio_service relie l'activité au service de lecture. -->
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme"
              />
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>

        <!-- Rendu Impeller (Vulkan, repli OpenGL) : activé par défaut dans
             Flutter récent, déclaré ici explicitement. -->
        <meta-data
            android:name="io.flutter.embedding.android.EnableImpeller"
            android:value="true" />

        <!-- Service de lecture en arrière-plan (audio_service). -->
        <service
            android:name="com.ryanheise.audioservice.AudioService"
            android:foregroundServiceType="mediaPlayback"
            android:exported="true"
            tools:ignore="Instantiatable">
            <intent-filter>
                <action android:name="android.media.browse.MediaBrowserService" />
            </intent-filter>
        </service>

        <!-- Boutons média (casque filaire, Bluetooth, montre). -->
        <receiver
            android:name="com.ryanheise.audioservice.MediaButtonReceiver"
            android:exported="true"
            tools:ignore="Instantiatable">
            <intent-filter>
                <action android:name="android.intent.action.MEDIA_BUTTON" />
            </intent-filter>
        </receiver>

        <!-- Don't delete the meta-data below.
             This is used by the Flutter tool to generate GeneratedPluginRegistrant.java -->
        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>

    <queries>
        <intent>
            <action android:name="android.intent.action.PROCESS_TEXT"/>
            <data android:mimeType="text/plain"/>
        </intent>
    </queries>
</manifest>
```

## `android/app/src/main/res/xml/network_security_config.xml`

```xml
<?xml version="1.0" encoding="utf-8"?>
<!--
  Tout le trafic Internet reste en HTTPS obligatoire.
  Seule exception : le petit proxy HTTP LOCAL de just_audio (127.0.0.1),
  utilisé pour ajouter des en-têtes aux requêtes audio et pour le cache
  disque (LockCachingAudioSource). Ce trafic ne quitte jamais l'appareil.
-->
<network-security-config>
    <base-config cleartextTrafficPermitted="false" />
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="false">127.0.0.1</domain>
        <domain includeSubdomains="false">localhost</domain>
    </domain-config>
</network-security-config>
```

## `android/app/src/main/kotlin/org/osound/osound/MainActivity.kt`

```kotlin
package org.osound.osound

import com.ryanheise.audioservice.AudioServiceActivity

// audio_service exige que l'activité principale hérite d'AudioServiceActivity
// (et non FlutterActivity) : le moteur Flutter est ainsi partagé avec le
// service de lecture en arrière-plan.
class MainActivity : AudioServiceActivity()
```

## `android/app/build.gradle.kts`

```kotlin
plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "org.osound.osound"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "org.osound.osound"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // audio_service/just_audio : Android 7.0+ conseillé (offload audio dès 10).
        minSdk = maxOf(flutter.minSdkVersion, 24)
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Pas de clé de publication dans le dépôt (projet open source).
            //  - Par défaut : signé avec la clé de DEBUG => l'APK produit par
            //    `flutter build apk --release` s'installe directement.
            //  - APK réellement NON SIGNÉ (à signer soi-même avec apksigner,
            //    ou pour F-Droid) :
            //      cd android && ./gradlew assembleRelease -Punsigned=true
            //    -> build/app/outputs/apk/release/app-release-unsigned.apk
            signingConfig = if (project.hasProperty("unsigned")) null
                            else signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
```

## `ios/Runner/Info.plist`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<!--
  Osound — configuration iOS.
  Ajouts par rapport au modèle Flutter :
   - UIBackgroundModes/audio : lecture continue écran verrouillé / app en
     arrière-plan, contrôles dans le centre de contrôle et sur l'écran de
     verrouillage (audio_service + just_audio).
   - NSAppTransportSecurity/NSAllowsLocalNetworking : autorise UNIQUEMENT le
     proxy HTTP local de just_audio (127.0.0.1) utilisé pour les en-têtes et
     le cache audio. Tout le trafic Internet reste en HTTPS (ATS actif).
   - FLTEnableImpeller : moteur de rendu Impeller (Metal), déjà le défaut.
   - Aucune clé de suivi (NSUserTrackingUsageDescription) : pas de pistage.
-->
<dict>
	<key>UIBackgroundModes</key>
	<array>
		<string>audio</string>
	</array>
	<key>NSAppTransportSecurity</key>
	<dict>
		<key>NSAllowsLocalNetworking</key>
		<true/>
	</dict>
	<key>FLTEnableImpeller</key>
	<true/>
	<key>ITSAppUsesNonExemptEncryption</key>
	<false/>
	<key>CADisableMinimumFrameDurationOnPhone</key>
	<true/>
	<key>CFBundleDevelopmentRegion</key>
	<string>$(DEVELOPMENT_LANGUAGE)</string>
	<key>CFBundleDisplayName</key>
	<string>Osound</string>
	<key>CFBundleExecutable</key>
	<string>$(EXECUTABLE_NAME)</string>
	<key>CFBundleIdentifier</key>
	<string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>Osound</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>$(FLUTTER_BUILD_NAME)</string>
	<key>CFBundleSignature</key>
	<string>????</string>
	<key>CFBundleVersion</key>
	<string>$(FLUTTER_BUILD_NUMBER)</string>
	<key>LSRequiresIPhoneOS</key>
	<true/>
	<key>UIApplicationSceneManifest</key>
	<dict>
		<key>UIApplicationSupportsMultipleScenes</key>
		<false/>
		<key>UISceneConfigurations</key>
		<dict>
			<key>UIWindowSceneSessionRoleApplication</key>
			<array>
				<dict>
					<key>UISceneClassName</key>
					<string>UIWindowScene</string>
					<key>UISceneConfigurationName</key>
					<string>flutter</string>
					<key>UISceneDelegateClassName</key>
					<string>$(PRODUCT_MODULE_NAME).SceneDelegate</string>
					<key>UISceneStoryboardFile</key>
					<string>Main</string>
				</dict>
			</array>
		</dict>
	</dict>
	<key>UIApplicationSupportsIndirectInputEvents</key>
	<true/>
	<key>UILaunchStoryboardName</key>
	<string>LaunchScreen</string>
	<key>UIMainStoryboardFile</key>
	<string>Main</string>
	<key>UISupportedInterfaceOrientations</key>
	<array>
		<string>UIInterfaceOrientationPortrait</string>
	</array>
	<key>UISupportedInterfaceOrientations~ipad</key>
	<array>
		<string>UIInterfaceOrientationPortrait</string>
		<string>UIInterfaceOrientationPortraitUpsideDown</string>
		<string>UIInterfaceOrientationLandscapeLeft</string>
		<string>UIInterfaceOrientationLandscapeRight</string>
	</array>
</dict>
</plist>
```

## `lib/main.dart`

```dart
// =============================================================================
// Point d'entrée d'Osound.
//
// Ordre d'initialisation :
//  1. Hive (stockage local) + ouverture des boxes ;
//  2. session audio (catégorie "musique" : gère appels entrants, autres
//     apps, Siri/Assistant…) ;
//  3. cache audio disque ;
//  4. source musicale (derrière l'interface MusicSource) ;
//  5. AudioService.init : crée LE handler unique, relié à la MediaSession
//     Android / au centre de contrôle iOS ;
//  6. ProviderScope avec les singletons injectés.
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'audio/osound_audio_handler.dart';
import 'data/cache/audio_cache.dart';
import 'data/repositories/library_repository.dart';
import 'data/sources/innertube/innertube_music_source.dart';
import 'data/sources/music_source.dart';
import 'providers/core_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait uniquement (mise en page du lecteur pensée pour le portrait).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // 1. Stockage local.
  await Hive.initFlutter('osound');
  final library = await LibraryRepository.open();

  // 2. Session audio.
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());

  // 3. Cache audio.
  final cache = await AudioCache.create();

  // 4. Source musicale. ← Remplacer ici pour changer de fournisseur.
  final MusicSource source = InnerTubeMusicSource();

  // 5. Handler audio (service de premier plan Android / audio iOS).
  final handler = await AudioService.init<OsoundAudioHandler>(
    builder: () => OsoundAudioHandler(source: source, cache: cache, library: library),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'org.osound.osound.channel.audio',
      androidNotificationChannelName: 'Lecture audio',
      androidNotificationChannelDescription: 'Contrôles de lecture Osound',
      androidNotificationIcon: 'drawable/ic_stat_osound',
      // Notification non balayable pendant la lecture…
      androidNotificationOngoing: true,
      // …mais en PAUSE, le service quitte le premier plan : Android peut
      // alors mettre l'app en veille => pas de consommation inutile.
      androidStopForegroundOnPause: true,
      // Pas de bitmap de pochette géant en mémoire pour la notification.
      artDownscaleWidth: 256,
      artDownscaleHeight: 256,
      preloadArtwork: false,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        musicSourceProvider.overrideWithValue(source),
        audioHandlerProvider.overrideWithValue(handler),
        libraryRepositoryProvider.overrideWithValue(library),
        audioCacheProvider.overrideWithValue(cache),
      ],
      // Riverpod 3 réessaie automatiquement les providers en erreur. On le
      // désactive : hors ligne, cela ferait des requêtes en boucle (radio
      // allumée pour rien). L'utilisateur réessaie via le bouton dédié.
      retry: (_, _) => null,
      child: const OsoundApp(),
    ),
  );
}
```

## `lib/app.dart`

```dart
// =============================================================================
// Widget racine de l'application.
// =============================================================================

import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'core/theme.dart';
import 'ui/shell/app_shell.dart';

class OsoundApp extends StatelessWidget {
  const OsoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      theme: OsoundTheme.dark(),
      darkTheme: OsoundTheme.dark(),
      themeMode: ThemeMode.dark,
      home: const AppShell(),
    );
  }
}
```

## `lib/core/constants.dart`

```dart
// =============================================================================
// Constantes globales et interrupteurs de fonctionnalités.
// =============================================================================

/// Nom affiché de l'application.
const kAppName = 'Osound';

/// Met en cache sur disque les pistes écoutées (relecture sans réseau).
///
/// DÉSACTIVÉ pour l'instant : le cache passe par LockCachingAudioSource, qui
/// télécharge le fichier entier d'un coup via un proxy local. Les serveurs de
/// YouTube refusent ou brident souvent ce type de requête, ce qui laissait la
/// lecture bloquée en chargement. Les pistes déjà en cache restent lues.
/// À réactiver avec un téléchargement par morceaux (Range) en arrière-plan.
const kEnableAudioDiskCache = false;

/// Décodage audio déchargé sur le DSP (Android). Gros gain de batterie écran
/// éteint, mais certains appareils annoncent à tort le supporter (coupures,
/// position figée). Mettre à false si des utilisateurs signalent ces bugs.
const kEnableAndroidAudioOffload = true;

/// Délai de "debounce" de la recherche : on n'interroge le réseau que quand
/// l'utilisateur a fini de taper (moins de requêtes = moins de radio).
const kSearchDebounce = Duration(milliseconds: 450);

/// Requête de repli pour la section "Recommandations" quand l'historique est
/// vide (HYPOTHÈSE : choix éditorial à adapter).
const kDefaultDiscoveryQuery = 'top hits';
```

## `lib/core/errors.dart`

```dart
// =============================================================================
// Erreurs métier typées. L'UI affiche un message lisible selon le type, sans
// jamais dépendre d'une exception réseau brute (Dio, Socket, etc.).
// =============================================================================

sealed class SourceException implements Exception {
  const SourceException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  /// Message destiné à l'utilisateur (en français).
  String get userMessage;

  @override
  String toString() => '$runtimeType: $message${cause != null ? ' ($cause)' : ''}';
}

/// Pas de réseau, timeout, DNS… : l'utilisateur peut réessayer.
class NetworkException extends SourceException {
  const NetworkException(super.message, [super.cause]);

  @override
  String get userMessage => 'Connexion impossible. Vérifie ton réseau et réessaie.';
}

/// La source a répondu mais avec une erreur (4xx/5xx, quota, blocage).
class ServerException extends SourceException {
  const ServerException(String message, {this.statusCode, Object? cause})
      : super(message, cause);

  final int? statusCode;

  @override
  String get userMessage => 'Le service musical ne répond pas correctement '
      '${statusCode != null ? '($statusCode) ' : ''}. Réessaie plus tard.';
}

/// La réponse n'a pas pu être lue : le format InnerTube a probablement changé.
class ParseException extends SourceException {
  const ParseException(super.message, [super.cause]);

  @override
  String get userMessage =>
      'Réponse inattendue du service. Une mise à jour de l\'app est peut-être nécessaire.';
}

/// Aucun flux audio jouable n'a été trouvé (vidéo privée, région, etc.).
class StreamUnavailableException extends SourceException {
  const StreamUnavailableException(super.message, [super.cause]);

  @override
  String get userMessage {
    // On ajoute un court détail technique : utile pour diagnostiquer quand la
    // source casse (à copier dans un rapport de bug).
    final detail = message.length > 140 ? '${message.substring(0, 140)}…' : message;
    return 'Ce titre n\'est pas disponible à la lecture ($detail).';
  }
}

/// Convertit n'importe quelle erreur en message utilisateur.
String userMessageFor(Object error) =>
    error is SourceException ? error.userMessage : 'Une erreur inattendue est survenue.';
```

## `lib/core/theme.dart`

```dart
// =============================================================================
// Thème sombre (fond quasi noir : sur écrans OLED, les pixels noirs sont
// éteints => économie de batterie réelle, en plus du confort visuel).
// =============================================================================

import 'package:material_ui/material_ui.dart';

class OsoundTheme {
  OsoundTheme._();

  static const accent = Color(0xFF2BD9A0);
  static const background = Color(0xFF0B0B0D);
  static const surface = Color(0xFF16161A);

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.dark,
    ).copyWith(primary: accent, surface: surface);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        indicatorColor: accent.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
        height: 64,
      ),
      sliderTheme: const SliderThemeData(
        trackHeight: 3,
        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
        activeTrackColor: Colors.white,
        inactiveTrackColor: Colors.white24,
        thumbColor: Colors.white,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// "3:07" / "1:02:03"
String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}
```

## `lib/data/models/track.dart`

```dart
// =============================================================================
// Modèle Track : la représentation interne (indépendante de la source) d'une
// piste. Toute l'app manipule des Track ; seule la couche "source" sait d'où
// elles viennent (InnerTube aujourd'hui, autre chose demain).
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';

@immutable
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.thumbnailUrl,
    this.duration,
  });

  /// Identifiant propre à la source (ex. videoId YouTube).
  final String id;
  final String title;
  final String artist;
  final String? album;
  final String? thumbnailUrl;
  final Duration? duration;

  // ---------------------------------------------------------------------------
  // Conversion <-> MediaItem (audio_service).
  // Le MediaItem est ce que voit l'OS (écran de verrouillage, Bluetooth, etc.).
  // ---------------------------------------------------------------------------

  MediaItem toMediaItem() => MediaItem(
        id: id,
        title: title,
        artist: artist,
        album: album,
        duration: duration,
        artUri: thumbnailUrl != null ? Uri.tryParse(thumbnailUrl!) : null,
      );

  factory Track.fromMediaItem(MediaItem item) => Track(
        id: item.id,
        title: item.title,
        artist: item.artist ?? '',
        album: item.album,
        thumbnailUrl: item.artUri?.toString(),
        duration: item.duration,
      );

  // ---------------------------------------------------------------------------
  // Sérialisation en Map pour Hive (pas de génération de code nécessaire :
  // on stocke des Map simples, ce qui évite build_runner et les adapters).
  // ---------------------------------------------------------------------------

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'thumbnailUrl': thumbnailUrl,
        'durationMs': duration?.inMilliseconds,
      };

  /// Hive renvoie des `Map<dynamic, dynamic>` : on accepte donc `Map` brut.
  factory Track.fromMap(Map<dynamic, dynamic> map) => Track(
        id: map['id'] as String,
        title: (map['title'] as String?) ?? '',
        artist: (map['artist'] as String?) ?? '',
        album: map['album'] as String?,
        thumbnailUrl: map['thumbnailUrl'] as String?,
        duration: map['durationMs'] is int
            ? Duration(milliseconds: map['durationMs'] as int)
            : null,
      );

  /// Version haute résolution de la pochette (les miniatures Google acceptent
  /// un suffixe de taille "=wNNN-hNNN"). Utilisée uniquement sur l'écran
  /// Now Playing pour ne pas télécharger de grosses images partout.
  String? artworkUrl({int size = 544}) {
    final url = thumbnailUrl;
    if (url == null) return null;
    final googleSized = RegExp(r'=w\d+-h\d+[^/]*$');
    if (googleSized.hasMatch(url)) {
      return url.replaceFirst(googleSized, '=w$size-h$size-l90-rj');
    }
    return url;
  }

  @override
  bool operator ==(Object other) => other is Track && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Track($id, $title — $artist)';
}
```

## `lib/data/sources/music_source.dart`

```dart
// =============================================================================
// Interface MusicSource : LE point de découplage avec le fournisseur audio.
//
// Pourquoi ? L'extraction YouTube/InnerTube casse régulièrement (changements
// de clients, signatures, PoToken…) et va à l'encontre des conditions
// d'utilisation de YouTube. Toute l'app (handler audio, providers, UI) ne
// dépend QUE de cette interface : on peut brancher demain une autre source
// (Jamendo, Funkwhale, Navidrome/Subsonic, fichiers locaux…) en écrivant une
// nouvelle implémentation et en changeant une seule ligne dans
// `lib/providers/core_providers.dart`.
// =============================================================================

import '../models/track.dart';

/// Flux audio résolu, prêt à être passé à just_audio.
class ResolvedStream {
  const ResolvedStream({
    required this.url,
    this.headers = const {},
    this.mimeType,
    this.bitrate,
    this.expiresAt,
  });

  final Uri url;

  /// En-têtes HTTP à envoyer avec la requête audio (User-Agent, etc.).
  final Map<String, String> headers;

  final String? mimeType;
  final int? bitrate;

  /// Les URLs signées expirent (≈ 6 h pour YouTube). null = pas d'expiration.
  final DateTime? expiresAt;

  /// On considère l'URL périmée 5 min avant l'expiration réelle (marge).
  bool get isExpired =>
      expiresAt != null &&
      DateTime.now().isAfter(expiresAt!.subtract(const Duration(minutes: 5)));
}

abstract interface class MusicSource {
  /// Nom affichable de la source (paramètres, à propos…).
  String get name;

  /// Recherche de pistes par texte.
  Future<List<Track>> search(String query);

  /// Récupère l'URL directe du flux audio pour un identifiant de piste.
  Future<ResolvedStream> resolveStream(String trackId);

  /// Recommandations "radio" à partir d'une piste de départ.
  Future<List<Track>> related(String trackId);

  /// Oublie une URL mise en cache (ex. le lecteur a reçu un 403 : l'URL a
  /// expiré ou a été refusée ; la prochaine résolution refera une requête).
  void invalidate(String trackId);

  /// Libère les ressources (clients HTTP…).
  void dispose();
}
```

## `lib/data/sources/innertube/innertube_client.dart`

```dart
// =============================================================================
// Client HTTP bas niveau pour l'API InnerTube (l'API interne de YouTube).
//
// Responsabilités :
//  - construire le "context" client attendu par InnerTube ;
//  - envoyer les requêtes POST JSON avec timeouts courts ;
//  - réessayer automatiquement les erreurs transitoires (réseau, 429, 5xx)
//    avec un backoff exponentiel court ;
//  - convertir toute erreur Dio en SourceException typée ;
//  - parser le JSON DANS UN ISOLATE (les réponses font 300 Ko à 1 Mo) pour
//    ne jamais faire sauter d'image dans l'UI.
//
// ⚠️ Les versions de clients ci-dessous sont des valeurs connues pour
// fonctionner fin 2025 / 2026. YouTube les invalide régulièrement : ce sont
// les premières choses à mettre à jour si la lecture casse.
// =============================================================================

import 'dart:async';
import 'dart:isolate';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/errors.dart';

/// Description d'un client InnerTube (identité présentée à YouTube).
class InnerTubeClientProfile {
  const InnerTubeClientProfile({
    required this.baseUrl,
    required this.context,
    required this.userAgent,
    this.apiKey,
  });

  final String baseUrl;
  final Map<String, dynamic> context;
  final String userAgent;
  final String? apiKey;

  String get clientName => (context['client'] as Map)['clientName'] as String;

  /// YouTube Music web : utilisé pour la recherche et les radios
  /// (résultats propres : titres musicaux, artistes, albums).
  /// HYPOTHÈSE : clientVersion à rafraîchir de temps en temps.
  static const webRemix = InnerTubeClientProfile(
    baseUrl: 'https://music.youtube.com/youtubei/v1',
    userAgent:
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
    context: {
      'client': {
        'clientName': 'WEB_REMIX',
        'clientVersion': '1.20251119.03.00',
        'hl': 'fr',
        'gl': 'FR',
      },
    },
  );

  /// Client "Android VR" (Quest) : renvoie des URLs audio directes, sans
  /// signature à déchiffrer. Même valeurs que youtube_explode_dart 3.1.0.
  static const androidVr = InnerTubeClientProfile(
    baseUrl: 'https://www.youtube.com/youtubei/v1',
    userAgent:
        'com.google.android.apps.youtube.vr.oculus/1.56.21 (Linux; U; Android 12; en_US; Quest 3; Build/SQ3A.220605.009.A1; Cronet/132.0.6808.3)',
    context: {
      'client': {
        'clientName': 'ANDROID_VR',
        'clientVersion': '1.56.21',
        'deviceModel': 'Quest 3',
        'osName': 'Android',
        'osVersion': '12',
        'androidSdkVersion': 32,
        'hl': 'en',
        'gl': 'US',
        'timeZone': 'UTC',
        'utcOffsetMinutes': 0,
      },
    },
  );

  /// Client iOS : second essai si Android VR est refusé.
  static const ios = InnerTubeClientProfile(
    baseUrl: 'https://www.youtube.com/youtubei/v1',
    userAgent:
        'com.google.ios.youtube/20.10.4 (iPhone16,2; U; CPU iOS 18_3_2 like Mac OS X;)',
    context: {
      'client': {
        'clientName': 'IOS',
        'clientVersion': '20.10.4',
        'deviceMake': 'Apple',
        'deviceModel': 'iPhone16,2',
        'osName': 'IOS',
        'osVersion': '18.3.2.22D82',
        'hl': 'en',
        'gl': 'US',
        'timeZone': 'UTC',
        'utcOffsetMinutes': 0,
      },
    },
  );
}

class InnerTubeClient {
  InnerTubeClient({Dio? dio}) : _dio = dio ?? _createDio();

  final Dio _dio;

  /// "visitorData" renvoyé par YouTube : le renvoyer dans les requêtes
  /// suivantes réduit fortement les blocages anti-bot. Gardé en mémoire
  /// uniquement (jamais persisté, jamais envoyé ailleurs).
  String? visitorData;

  static const _maxRetries = 2;

  static Dio _createDio() => Dio(
        BaseOptions(
          // Timeouts courts : mieux vaut échouer vite et réessayer que
          // laisser la radio du téléphone allumée sur une requête bloquée.
          connectTimeout: const Duration(seconds: 8),
          sendTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 12),
          // On récupère le texte brut : le décodage JSON se fait dans un
          // isolate avec le parsing (voir [post]).
          responseType: ResponseType.plain,
          contentType: Headers.jsonContentType,
          headers: {'Accept-Encoding': 'gzip'},
        ),
      );

  /// Envoie `POST {baseUrl}/{endpoint}` et parse la réponse avec [parser]
  /// dans un isolate. [parser] DOIT être une fonction top-level ou statique.
  Future<T> post<T>({
    required InnerTubeClientProfile client,
    required String endpoint,
    required Map<String, dynamic> body,
    required T Function(String body) parser,
    CancelToken? cancelToken,
    int maxRetries = _maxRetries,
    Duration? receiveTimeout,
  }) async {
    final url = StringBuffer('${client.baseUrl}/$endpoint?prettyPrint=false');
    if (client.apiKey != null) url.write('&key=${client.apiKey}');

    final context = {
      ...client.context,
      'client': {
        ...(client.context['client'] as Map<String, dynamic>),
        if (visitorData != null) 'visitorData': visitorData,
      },
    };

    final raw = await _withRetry(maxRetries, () => _dio.post<String>(
          url.toString(),
          data: {'context': context, ...body},
          cancelToken: cancelToken,
          options: Options(receiveTimeout: receiveTimeout, headers: {
            'User-Agent': client.userAgent,
            'X-Goog-Visitor-Id': ?visitorData,
            if (client.baseUrl.contains('music.youtube.com')) ...{
              'Origin': 'https://music.youtube.com',
              'Referer': 'https://music.youtube.com/',
            },
          }),
        ));

    final text = raw.data;
    if (text == null || text.isEmpty) {
      throw const ParseException('Réponse vide');
    }

    // Parsing hors du thread UI. Isolate.run copie seulement le résultat
    // (une petite liste de Track) vers l'isolate principal.
    try {
      return await _parseInIsolate(text, parser);
    } on SourceException {
      rethrow;
    } catch (e) {
      throw ParseException('Échec du parsing $endpoint', e);
    }
  }

  /// Méthode statique volontaire : une closure créée dans [post] capturerait
  /// tout le contexte de la méthode (Dio, CancelToken…), non transférable
  /// entre isolates. Ici, seuls [text] et [parser] sont capturés.
  static Future<T> _parseInIsolate<T>(String text, T Function(String) parser) =>
      Isolate.run(() => parser(text));

  /// Réessaie les erreurs transitoires : 2 nouvelles tentatives, backoff
  /// 400 ms puis 800 ms (+ un peu d'aléatoire pour éviter les rafales).
  Future<Response<String>> _withRetry(
      int maxRetries, Future<Response<String>> Function() request) async {
    var attempt = 0;
    while (true) {
      try {
        return await request();
      } on DioException catch (e) {
        final mapped = _mapDioError(e);
        final retryable = mapped is NetworkException ||
            (mapped is ServerException &&
                (mapped.statusCode == 429 || (mapped.statusCode ?? 0) >= 500));
        if (!retryable ||
            attempt >= maxRetries ||
            e.type == DioExceptionType.cancel) {
          throw mapped;
        }
        attempt++;
        final delay = 400 * pow(2, attempt - 1).toInt() + Random().nextInt(150);
        debugPrint('[InnerTube] tentative $attempt après erreur : $mapped');
        await Future<void>.delayed(Duration(milliseconds: delay));
      }
    }
  }

  static SourceException _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return NetworkException(e.message ?? e.type.name, e);
      case DioExceptionType.badResponse:
        return ServerException('HTTP ${e.response?.statusCode}',
            statusCode: e.response?.statusCode, cause: e);
      case DioExceptionType.cancel:
        return NetworkException('Requête annulée', e);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        // "unknown" couvre SocketException / HandshakeException.
        return NetworkException(e.message ?? 'Erreur réseau', e);
      default:
        // Types ajoutés par les futures versions de Dio (transformTimeout…).
        return NetworkException(e.message ?? e.type.name, e);
    }
  }

  /// Vérifie qu'une URL de flux est réellement lisible en téléchargeant
  /// seulement 2 octets (en-tête Range). YouTube renvoie souvent une URL
  /// "valide" dans /player qui répond ensuite 403 au lecteur (jeton PoToken
  /// manquant, client refusé…) : sans ce test, le lecteur reste bloqué en
  /// chargement. Renvoie le code HTTP, ou null si le réseau a échoué.
  Future<int?> probe(Uri url, {Map<String, String> headers = const {}}) async {
    try {
      final response = await _dio.getUri<ResponseBody>(
        url,
        options: Options(
          headers: {...headers, 'Range': 'bytes=0-1'},
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 6),
          followRedirects: true,
          // On veut lire le code nous-mêmes, sans exception Dio sur 4xx.
          validateStatus: (_) => true,
        ),
      );
      // On n'a besoin que du code : on ferme le flux tout de suite.
      await response.data?.stream.listen((_) {}).cancel();
      return response.statusCode;
    } on DioException catch (e) {
      debugPrint('[InnerTube] probe échoué : ${e.type} ${e.message}');
      return null;
    }
  }

  void close() => _dio.close(force: true);
}
```

## `lib/data/sources/innertube/innertube_parser.dart`

```dart
// =============================================================================
// Parseurs des réponses JSON InnerTube.
//
// Stratégie de robustesse : plutôt que de suivre un chemin JSON exact
// (contents.tabbedSearchResultsRenderer.tabs[0]...), qui change souvent, on
// parcourt l'arbre récursivement à la recherche des "renderers" qui nous
// intéressent (musicResponsiveListItemRenderer, playlistPanelVideoRenderer).
// Si YouTube réorganise les conteneurs, le parsing continue de fonctionner.
//
// Toutes ces fonctions sont top-level et pures : elles sont exécutées dans un
// isolate séparé (Isolate.run) pour ne jamais bloquer le thread UI.
// =============================================================================

import 'dart:convert';

import '../../../core/errors.dart';
import '../../models/track.dart';

/// Résultat de parsing transportable entre isolates (types simples).
typedef TrackList = List<Track>;

// -----------------------------------------------------------------------------
// Utilitaires génériques
// -----------------------------------------------------------------------------

/// Parcourt récursivement [node] et appelle [onMatch] pour chaque objet
/// possédant la clé [key].
void _walk(Object? node, String key, void Function(Map<String, dynamic>) onMatch) {
  if (node is Map<String, dynamic>) {
    final match = node[key];
    if (match is Map<String, dynamic>) {
      onMatch(match);
      return; // pas besoin de descendre dans un renderer déjà trouvé
    }
    for (final value in node.values) {
      _walk(value, key, onMatch);
    }
  } else if (node is List) {
    for (final value in node) {
      _walk(value, key, onMatch);
    }
  }
}

/// Lit un chemin "a.b.0.c" dans une structure JSON, null si absent.
Object? _path(Object? node, String path) {
  Object? current = node;
  for (final segment in path.split('.')) {
    if (current is Map) {
      current = current[segment];
    } else if (current is List) {
      final i = int.tryParse(segment);
      if (i == null || i < 0 || i >= current.length) return null;
      current = current[i];
    } else {
      return null;
    }
  }
  return current;
}

/// Concatène les "runs" d'un objet texte InnerTube.
String _runsText(Object? textObject) {
  final runs = _path(textObject, 'runs');
  if (runs is List) {
    return runs.map((r) => (r is Map ? r['text'] : null) ?? '').join();
  }
  final simple = _path(textObject, 'simpleText');
  return simple is String ? simple : '';
}

/// Prend la plus grande miniature d'une liste "thumbnails".
String? _bestThumbnail(Object? node) {
  String? best;
  _walkThumbnails(node, (list) {
    if (list.isNotEmpty) {
      final last = list.last;
      if (last is Map && last['url'] is String) best ??= last['url'] as String;
    }
  });
  return best;
}

void _walkThumbnails(Object? node, void Function(List) onList) {
  if (node is Map) {
    final t = node['thumbnails'];
    if (t is List) {
      onList(t);
      return;
    }
    for (final v in node.values) {
      _walkThumbnails(v, onList);
    }
  } else if (node is List) {
    for (final v in node) {
      _walkThumbnails(v, onList);
    }
  }
}

final _durationRegex = RegExp(r'^(?:(\d+):)?(\d{1,2}):(\d{2})$');

/// "3:45" ou "1:02:03" -> Duration.
Duration? parseDurationText(String? text) {
  if (text == null) return null;
  final m = _durationRegex.firstMatch(text.trim());
  if (m == null) return null;
  final h = int.tryParse(m.group(1) ?? '0') ?? 0;
  final min = int.parse(m.group(2)!);
  final s = int.parse(m.group(3)!);
  return Duration(hours: h, minutes: min, seconds: s);
}

Map<String, dynamic> _decode(String body) {
  try {
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const ParseException('Réponse JSON non objet');
  } on FormatException catch (e) {
    throw ParseException('JSON invalide', e);
  }
}

// -----------------------------------------------------------------------------
// Recherche YouTube Music (client WEB_REMIX)
// -----------------------------------------------------------------------------

/// Parse la réponse de /youtubei/v1/search (filtre "Titres").
TrackList parseSearchResponse(String body) {
  final json = _decode(body);
  final tracks = <Track>[];
  final seen = <String>{};

  _walk(json, 'musicResponsiveListItemRenderer', (item) {
    final track = _parseResponsiveListItem(item);
    if (track != null && seen.add(track.id)) tracks.add(track);
  });

  return tracks;
}

Track? _parseResponsiveListItem(Map<String, dynamic> item) {
  // L'identifiant vidéo peut se trouver à plusieurs endroits selon la version.
  final videoId = (_path(item, 'playlistItemData.videoId') ??
      _path(item,
          'overlay.musicItemThumbnailOverlayRenderer.content.musicPlayButtonRenderer.playNavigationEndpoint.watchEndpoint.videoId')) as String?;
  if (videoId == null) return null; // artiste, album, playlist… : ignoré

  final columns = item['flexColumns'];
  if (columns is! List || columns.isEmpty) return null;

  String columnText(int i) => i < columns.length
      ? _runsText(_path(columns[i], 'musicResponsiveListItemFlexColumnRenderer.text'))
      : '';

  final title = columnText(0);

  // Colonne 2 : "Artiste • Album • 3:45" (les séparateurs " • " sont des runs).
  final secondRuns =
      _path(columns.length > 1 ? columns[1] : null, 'musicResponsiveListItemFlexColumnRenderer.text.runs');
  final parts = <String>[];
  if (secondRuns is List) {
    final buffer = StringBuffer();
    for (final run in secondRuns) {
      final text = (run is Map ? run['text'] as String? : null) ?? '';
      if (text.trim() == '•') {
        parts.add(buffer.toString().trim());
        buffer.clear();
      } else {
        buffer.write(text);
      }
    }
    if (buffer.isNotEmpty) parts.add(buffer.toString().trim());
  }

  Duration? duration;
  if (parts.isNotEmpty) {
    duration = parseDurationText(parts.last);
    if (duration != null) parts.removeLast();
  }
  // La durée est parfois dans fixedColumns.
  duration ??= parseDurationText(_runsText(
      _path(item, 'fixedColumns.0.musicResponsiveListItemFixedColumnRenderer.text')));

  // Le premier segment peut être le type ("Titre", "Song") : on le retire
  // s'il n'est pas un lien (heuristique, à ajuster selon la langue).
  if (parts.length >= 3) parts.removeAt(0);

  return Track(
    id: videoId,
    title: title.isEmpty ? 'Sans titre' : title,
    artist: parts.isNotEmpty ? parts.first : 'Artiste inconnu',
    album: parts.length > 1 ? parts[1] : null,
    thumbnailUrl: _bestThumbnail(item['thumbnail']),
    duration: duration,
  );
}

// -----------------------------------------------------------------------------
// Radio / pistes similaires (/youtubei/v1/next avec playlistId "RDAMVM<id>")
// -----------------------------------------------------------------------------

TrackList parseNextResponse(String body) {
  final json = _decode(body);
  final tracks = <Track>[];
  final seen = <String>{};

  _walk(json, 'playlistPanelVideoRenderer', (item) {
    final id = item['videoId'] as String?;
    if (id == null || !seen.add(id)) return;
    final byline = _runsText(item['longBylineText'] ?? item['shortBylineText']);
    final bylineParts = byline.split(' • ').map((s) => s.trim()).toList();
    tracks.add(Track(
      id: id,
      title: _runsText(item['title']),
      artist: bylineParts.isNotEmpty && bylineParts.first.isNotEmpty
          ? bylineParts.first
          : 'Artiste inconnu',
      album: bylineParts.length > 1 ? bylineParts[1] : null,
      thumbnailUrl: _bestThumbnail(item['thumbnail']),
      duration: parseDurationText(_runsText(item['lengthText'])),
    ));
  });

  return tracks;
}

// -----------------------------------------------------------------------------
// Player (/youtubei/v1/player) : extraction du meilleur flux audio
// -----------------------------------------------------------------------------

/// Données d'un format audio, transportables entre isolates.
class AudioFormatInfo {
  const AudioFormatInfo({
    required this.url,
    required this.mimeType,
    required this.bitrate,
    this.expiresAt,
  });

  final String url;
  final String mimeType;
  final int bitrate;
  final DateTime? expiresAt;
}

/// Résultat du parsing player : soit un format, soit une raison d'échec.
class PlayerParseResult {
  const PlayerParseResult({this.format, this.failureReason, this.visitorData});

  final AudioFormatInfo? format;
  final String? failureReason;
  final String? visitorData;
}

/// Sélectionne le meilleur flux audio.
///
/// [preferMp4] : on privilégie AAC/MP4 (itag 140…) car :
///  - iOS (AVPlayer) ne lit PAS le WebM/Opus ;
///  - l'AAC est décodé matériellement sur quasiment tous les téléphones
///    (moins de CPU = moins de batterie).
PlayerParseResult parsePlayerResponse(String body, {bool preferMp4 = true}) {
  final json = _decode(body);
  final visitorData = _path(json, 'responseContext.visitorData') as String?;

  final status = _path(json, 'playabilityStatus.status') as String?;
  if (status != 'OK') {
    final reason = _path(json, 'playabilityStatus.reason') as String? ?? status ?? 'inconnu';
    return PlayerParseResult(failureReason: reason, visitorData: visitorData);
  }

  final formats = _path(json, 'streamingData.adaptiveFormats');
  if (formats is! List) {
    return PlayerParseResult(failureReason: 'Aucun streamingData', visitorData: visitorData);
  }

  final candidates = <AudioFormatInfo>[];
  for (final f in formats) {
    if (f is! Map) continue;
    final mime = f['mimeType'] as String? ?? '';
    final url = f['url'] as String?;
    // Les formats "signatureCipher" exigent de déchiffrer le JS du lecteur :
    // on les ignore (le fallback youtube_explode s'en charge).
    if (!mime.startsWith('audio/') || url == null) continue;
    final uri = Uri.tryParse(url);
    final expire = int.tryParse(uri?.queryParameters['expire'] ?? '');
    candidates.add(AudioFormatInfo(
      url: url,
      mimeType: mime,
      bitrate: (f['bitrate'] as num?)?.toInt() ?? 0,
      expiresAt: expire != null
          ? DateTime.fromMillisecondsSinceEpoch(expire * 1000)
          : null,
    ));
  }

  if (candidates.isEmpty) {
    return PlayerParseResult(failureReason: 'Aucun format audio direct', visitorData: visitorData);
  }

  final mp4 = candidates.where((c) => c.mimeType.startsWith('audio/mp4')).toList();
  final pool = preferMp4 && mp4.isNotEmpty ? mp4 : candidates;
  // Meilleur débit dans le pool retenu (AAC 128 kb/s en général).
  pool.sort((a, b) => b.bitrate.compareTo(a.bitrate));
  return PlayerParseResult(format: pool.first, visitorData: visitorData);
}
```

## `lib/data/sources/innertube/innertube_music_source.dart`

```dart
// =============================================================================
// Implémentation de MusicSource basée sur InnerTube.
//
//  - search()        : YouTube Music (WEB_REMIX), filtre "Titres".
//  - related()       : radio YouTube Music (playlist "RDAMVM<videoId>").
//  - resolveStream() : chaîne de repli, du plus rapide au plus robuste :
//       1. cache mémoire des URLs encore valides (0 requête) ;
//       2. /player avec le client ANDROID_VR (1 requête, URL directe) ;
//       3. /player avec le client IOS ;
//       4. youtube_explode_dart (plus lent mais maintenu activement, gère
//          les cas où YouTube impose un déchiffrement de signature).
//
// ⚠️ Rappel : extraire les flux YouTube est contraire à leurs conditions
// d'utilisation et casse régulièrement. Cette classe est isolée derrière
// MusicSource pour pouvoir être remplacée sans toucher au reste de l'app.
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yte;

import '../../../core/errors.dart';
import '../../models/track.dart';
import '../music_source.dart';
import 'innertube_client.dart';
import 'innertube_parser.dart';

/// Paramètre "params" du endpoint search = filtre "Titres" de YouTube Music.
const _songsFilterParams = 'EgWKAQIIAWoKEAkQBRAKEAMQBA%3D%3D';

class InnerTubeMusicSource implements MusicSource {
  InnerTubeMusicSource({InnerTubeClient? client})
      : _client = client ?? InnerTubeClient();

  final InnerTubeClient _client;

  /// youtube_explode créé paresseusement : on ne paie son coût qu'en cas de
  /// repli.
  yte.YoutubeExplode? _explode;

  /// Cache LRU des URLs résolues (évite de refaire une requête quand on
  /// revient sur un titre, ou quand on précharge le suivant).
  // Un littéral de Map en Dart est un LinkedHashMap (ordre d'insertion).
  final _streamCache = <String, ResolvedStream>{};
  static const _streamCacheSize = 50;

  /// Résolutions en cours : si l'UI et le préchargement demandent la même
  /// piste en même temps, une seule requête part.
  final _inFlight = <String, Future<ResolvedStream>>{};

  @override
  String get name => 'YouTube Music (InnerTube)';

  // ---------------------------------------------------------------------------
  // Recherche
  // ---------------------------------------------------------------------------

  @override
  Future<List<Track>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final result = await _client.post(
      client: InnerTubeClientProfile.webRemix,
      endpoint: 'search',
      body: {'query': q, 'params': Uri.decodeComponent(_songsFilterParams)},
      parser: parseSearchResponse,
    );
    return result;
  }

  // ---------------------------------------------------------------------------
  // Radio / recommandations
  // ---------------------------------------------------------------------------

  @override
  Future<List<Track>> related(String trackId) async {
    final tracks = await _client.post(
      client: InnerTubeClientProfile.webRemix,
      endpoint: 'next',
      body: {
        'videoId': trackId,
        'playlistId': 'RDAMVM$trackId',
        'isAudioOnly': true,
        'enablePersistentPlaylistPanel': true,
        'tunerSettingValue': 'AUTOMIX_SETTING_NORMAL',
      },
      parser: parseNextResponse,
    );
    // La radio commence par la piste de départ : on la retire.
    return tracks.where((t) => t.id != trackId).toList(growable: false);
  }

  // ---------------------------------------------------------------------------
  // Résolution du flux audio
  // ---------------------------------------------------------------------------

  /// Délai maximal TOTAL pour trouver un flux lisible. Au-delà, on lève une
  /// erreur claire au lieu de laisser l'utilisateur devant un spinner.
  static const resolveTimeout = Duration(seconds: 25);

  @override
  Future<ResolvedStream> resolveStream(String trackId) {
    final cached = _streamCache[trackId];
    if (cached != null && !cached.isExpired) {
      // Ré-insertion = marquer comme "récemment utilisé" (LRU).
      _streamCache
        ..remove(trackId)
        ..[trackId] = cached;
      return SynchronousFuture(cached);
    }
    return _inFlight[trackId] ??= _resolveUncached(trackId)
        .timeout(resolveTimeout,
            onTimeout: () => throw const StreamUnavailableException(
                'délai dépassé pour trouver un flux'))
        .whenComplete(() => _inFlight.remove(trackId));
  }

  /// Essaie plusieurs stratégies dans l'ordre, et VÉRIFIE chaque URL obtenue
  /// (probe de 2 octets) avant de la donner au lecteur. La première URL qui
  /// répond 200/206 gagne.
  ///
  /// Ordre (du plus rapide au plus lent) :
  ///  1. /player direct, client ANDROID_VR (1 requête) ;
  ///  2. youtube_explode, client ANDROID_VR (gère visitorData, page watch…) ;
  ///  3. youtube_explode, client par défaut (androidSdkless) ;
  ///  4. youtube_explode, client IOS ;
  ///  5. /player direct, client IOS.
  /// Les clients IOS exigent de plus en plus un PoToken : ils sont en dernier.
  Future<ResolvedStream> _resolveUncached(String trackId) async {
    final failures = <String>[];

    final strategies = <(String, Future<ResolvedStream> Function())>[
      ('direct ANDROID_VR', () => _resolveDirect(trackId, InnerTubeClientProfile.androidVr)),
      ('explode ANDROID_VR', () => _resolveWithExplode(trackId, [yte.YoutubeApiClient.androidVr])),
      ('explode défaut', () => _resolveWithExplode(trackId, null)),
      ('explode IOS', () => _resolveWithExplode(trackId, [yte.YoutubeApiClient.ios])),
      ('direct IOS', () => _resolveDirect(trackId, InnerTubeClientProfile.ios)),
    ];

    for (final (label, run) in strategies) {
      try {
        final candidate = await run();
        final verified = await _verify(candidate);
        if (verified != null) {
          debugPrint('[InnerTube] $trackId résolu via $label');
          return _remember(trackId, verified);
        }
        failures.add('$label: URL refusée par le serveur');
      } on NetworkException {
        // Pas de réseau : inutile d'essayer les autres stratégies.
        rethrow;
      } catch (e) {
        failures.add('$label: $e');
      }
      debugPrint('[InnerTube] $trackId : échec ${failures.last}');
    }

    throw StreamUnavailableException(failures.join(' | '));
  }

  /// Teste l'URL sans en-têtes (=> pas de proxy local côté lecteur), puis
  /// avec le User-Agent du client si le serveur l'exige.
  Future<ResolvedStream?> _verify(ResolvedStream stream) async {
    bool ok(int? code) => code == 200 || code == 206;

    final bare = await _client.probe(stream.url);
    if (ok(bare)) {
      return ResolvedStream(
        url: stream.url,
        mimeType: stream.mimeType,
        bitrate: stream.bitrate,
        expiresAt: stream.expiresAt,
      );
    }
    if (bare == null) {
      // Le probe lui-même a échoué (réseau instable) : on laisse sa chance
      // au lecteur plutôt que de rejeter une URL peut-être valide.
      return stream;
    }
    if (stream.headers.isNotEmpty) {
      final withHeaders = await _client.probe(stream.url, headers: stream.headers);
      if (ok(withHeaders)) return stream;
    }
    debugPrint('[InnerTube] probe HTTP $bare pour ${stream.url.host}');
    return null;
  }

  Future<ResolvedStream> _resolveDirect(String trackId, InnerTubeClientProfile profile) async {
    final result = await _client.post(
      client: profile,
      endpoint: 'player',
      body: {
        'videoId': trackId,
        'contentCheckOk': true,
        'racyCheckOk': true,
      },
      parser: parsePlayerResponse,
      // Pas de nouvelle tentative ici : la stratégie suivante prend le relais.
      maxRetries: 0,
    );
    if (result.visitorData != null) {
      _client.visitorData ??= result.visitorData;
    }
    final format = result.format;
    if (format == null) {
      throw StreamUnavailableException(result.failureReason ?? 'aucun format');
    }
    return ResolvedStream(
      url: Uri.parse(format.url),
      headers: {'User-Agent': profile.userAgent},
      mimeType: format.mimeType,
      bitrate: format.bitrate,
      expiresAt: format.expiresAt,
    );
  }

  Future<ResolvedStream> _resolveWithExplode(
      String trackId, List<yte.YoutubeApiClient>? clients) async {
    final explode = _explode ??= yte.YoutubeExplode();
    final manifest = await explode.videos.streams
        .getManifest(trackId, ytClients: clients)
        .timeout(const Duration(seconds: 12));

    final audio = manifest.audioOnly;
    if (audio.isEmpty) {
      throw const StreamUnavailableException('aucun flux audio (explode)');
    }
    // Même logique que le chemin direct : AAC/MP4 en priorité (lu partout,
    // y compris sur iOS, et décodé matériellement).
    final mp4 = audio.where((s) => s.container == yte.StreamContainer.mp4);
    final best = (mp4.isNotEmpty ? mp4 : audio)
        .reduce((a, b) => a.bitrate.bitsPerSecond >= b.bitrate.bitsPerSecond ? a : b);
    final expire = int.tryParse(best.url.queryParameters['expire'] ?? '');
    return ResolvedStream(
      url: best.url,
      mimeType: best.codec.mimeType,
      bitrate: best.bitrate.bitsPerSecond,
      expiresAt: expire != null
          ? DateTime.fromMillisecondsSinceEpoch(expire * 1000)
          : DateTime.now().add(const Duration(hours: 5)),
    );
  }

  ResolvedStream _remember(String id, ResolvedStream stream) {
    _streamCache
      ..remove(id)
      ..[id] = stream;
    while (_streamCache.length > _streamCacheSize) {
      _streamCache.remove(_streamCache.keys.first);
    }
    return stream;
  }

  @override
  void invalidate(String trackId) => _streamCache.remove(trackId);

  @override
  void dispose() {
    _client.close();
    _explode?.close();
  }
}
```

## `lib/data/repositories/library_repository.dart`

```dart
// =============================================================================
// LibraryRepository : stockage local (Hive CE) des métadonnées utilisateur.
//
//  - favoris    : box "favorites"  -> clé = trackId, valeur = Track.toMap()
//  - récents    : box "recents"    -> clé = trackId, valeur = map + playedAt
//  - playlists  : box "playlists"  -> clé = playlistId, valeur = {name, tracks}
//
// Pourquoi Hive CE plutôt qu'Isar ? Isar n'est plus maintenu (dernière
// version 3.1.0 en 2023, problèmes de build avec les AGP récents). hive_ce est
// le fork maintenu de Hive, en Dart pur, très léger, et on stocke des Map
// simples : aucun build_runner, aucun adapter généré.
//
// Tout reste sur l'appareil. Rien n'est jamais envoyé nulle part.
// =============================================================================

import 'dart:async';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../models/track.dart';

class Playlist {
  const Playlist({required this.id, required this.name, required this.tracks});

  final String id;
  final String name;
  final List<Track> tracks;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'tracks': tracks.map((t) => t.toMap()).toList(),
      };

  factory Playlist.fromMap(Map<dynamic, dynamic> map) => Playlist(
        id: map['id'] as String,
        name: map['name'] as String,
        tracks: ((map['tracks'] as List?) ?? const [])
            .whereType<Map<dynamic, dynamic>>()
            .map(Track.fromMap)
            .toList(),
      );
}

class LibraryRepository {
  LibraryRepository._(this._favorites, this._recents, this._playlists);

  final Box<Map> _favorites;
  final Box<Map> _recents;
  final Box<Map> _playlists;

  static const maxRecents = 50;

  /// À appeler une fois au démarrage (après Hive.initFlutter()).
  static Future<LibraryRepository> open() async {
    final boxes = await Future.wait([
      Hive.openBox<Map>('favorites'),
      Hive.openBox<Map>('recents'),
      Hive.openBox<Map>('playlists'),
    ]);
    return LibraryRepository._(boxes[0], boxes[1], boxes[2]);
  }

  /// Émet la valeur courante puis chaque modification de la box.
  /// Hive notifie en mémoire (pas de polling) : coût batterie nul au repos.
  Stream<T> _watch<T>(Box<Map> box, T Function() read) async* {
    yield read();
    await for (final _ in box.watch()) {
      yield read();
    }
  }

  // ---------------------------------------------------------------------------
  // Favoris
  // ---------------------------------------------------------------------------

  bool isFavorite(String trackId) => _favorites.containsKey(trackId);

  List<Track> get favorites =>
      _favorites.values.map(Track.fromMap).toList().reversed.toList();

  Stream<List<Track>> watchFavorites() => _watch(_favorites, () => favorites);

  Stream<Set<String>> watchFavoriteIds() =>
      _watch(_favorites, () => _favorites.keys.cast<String>().toSet());

  Future<void> toggleFavorite(Track track) => isFavorite(track.id)
      ? _favorites.delete(track.id)
      : _favorites.put(track.id, track.toMap());

  // ---------------------------------------------------------------------------
  // Récemment écoutés
  // ---------------------------------------------------------------------------

  List<Track> get recents {
    final entries = _recents.values.toList()
      ..sort((a, b) => ((b['playedAt'] as int?) ?? 0)
          .compareTo((a['playedAt'] as int?) ?? 0));
    return entries.map(Track.fromMap).toList();
  }

  Stream<List<Track>> watchRecents() => _watch(_recents, () => recents);

  Future<void> addRecent(Track track) async {
    await _recents.put(track.id, {
      ...track.toMap(),
      'playedAt': DateTime.now().millisecondsSinceEpoch,
    });
    // Purge des plus anciens au-delà de la limite.
    if (_recents.length > maxRecents) {
      final sorted = _recents.toMap().entries.toList()
        ..sort((a, b) => ((a.value['playedAt'] as int?) ?? 0)
            .compareTo((b.value['playedAt'] as int?) ?? 0));
      final toRemove =
          sorted.take(_recents.length - maxRecents).map((e) => e.key);
      await _recents.deleteAll(toRemove);
    }
  }

  // ---------------------------------------------------------------------------
  // Playlists
  // ---------------------------------------------------------------------------

  List<Playlist> get playlists =>
      _playlists.values.map(Playlist.fromMap).toList();

  Stream<List<Playlist>> watchPlaylists() => _watch(_playlists, () => playlists);

  Future<Playlist> createPlaylist(String name) async {
    final playlist = Playlist(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim().isEmpty ? 'Nouvelle playlist' : name.trim(),
      tracks: const [],
    );
    await _playlists.put(playlist.id, playlist.toMap());
    return playlist;
  }

  Future<void> deletePlaylist(String playlistId) => _playlists.delete(playlistId);

  Future<void> addToPlaylist(String playlistId, Track track) async {
    final raw = _playlists.get(playlistId);
    if (raw == null) return;
    final playlist = Playlist.fromMap(raw);
    if (playlist.tracks.any((t) => t.id == track.id)) return;
    await _playlists.put(
      playlistId,
      Playlist(id: playlist.id, name: playlist.name, tracks: [...playlist.tracks, track])
          .toMap(),
    );
  }

  Future<void> removeFromPlaylist(String playlistId, String trackId) async {
    final raw = _playlists.get(playlistId);
    if (raw == null) return;
    final playlist = Playlist.fromMap(raw);
    await _playlists.put(
      playlistId,
      Playlist(
        id: playlist.id,
        name: playlist.name,
        tracks: playlist.tracks.where((t) => t.id != trackId).toList(),
      ).toMap(),
    );
  }
}
```

## `lib/data/cache/audio_cache.dart`

```dart
// =============================================================================
// AudioCache : cache disque des pistes déjà écoutées.
//
// Principe : pendant la première écoute, just_audio (LockCachingAudioSource)
// écrit le flux dans `<cache>/audio/<id>.m4a.part`, renommé en `<id>.m4a` une
// fois complet. À la réécoute, on lit directement le fichier local :
// zéro réseau = zéro radio allumée = grosse économie de batterie et de data.
//
// Éviction LRU : quand le cache dépasse [maxBytes], on supprime les fichiers
// les moins récemment joués (on "touche" la date de modification à chaque
// lecture).
//
// Les miniatures/pochettes, elles, sont gérées par flutter_cache_manager via
// cached_network_image (cache séparé, voir lib/ui/widgets/artwork.dart).
// =============================================================================

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class AudioCache {
  AudioCache._(this._dir, this.maxBytes);

  final Directory _dir;

  /// Taille max du cache audio. 512 Mo ≈ 500 titres en AAC 128 kb/s.
  /// HYPOTHÈSE : valeur par défaut raisonnable, à exposer dans les réglages.
  final int maxBytes;

  static Future<AudioCache> create({int maxBytes = 512 * 1024 * 1024}) async {
    // Dossier "cache" : l'OS peut le purger si l'espace manque, c'est voulu.
    final base = await getApplicationCacheDirectory();
    final dir = Directory('${base.path}/audio');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final cache = AudioCache._(dir, maxBytes);
    // Nettoyage des téléchargements interrompus, sans bloquer le démarrage.
    cache._cleanupPartials();
    return cache;
  }

  /// Extension déduite du type MIME : iOS (AVPlayer) a besoin de la bonne
  /// extension pour lire un fichier local.
  static String extensionFor(String? mimeType) =>
      (mimeType ?? '').contains('webm') ? 'webm' : 'm4a';

  /// Fichier cible pour une piste (complet ou à créer).
  File fileFor(String trackId, {String? mimeType}) =>
      File('${_dir.path}/${_safe(trackId)}.${extensionFor(mimeType)}');

  /// Renvoie le fichier complet si la piste est en cache, sinon null.
  File? cachedFile(String trackId) {
    for (final ext in const ['m4a', 'webm']) {
      final f = File('${_dir.path}/${_safe(trackId)}.$ext');
      if (f.existsSync()) {
        // "Touch" pour l'éviction LRU (best effort).
        try {
          f.setLastModifiedSync(DateTime.now());
        } catch (_) {}
        return f;
      }
    }
    return null;
  }

  /// Supprime un fichier corrompu/illisible.
  Future<void> evict(String trackId) async {
    for (final ext in const ['m4a', 'webm']) {
      for (final suffix in const ['', '.part', '.mime']) {
        final f = File('${_dir.path}/${_safe(trackId)}.$ext$suffix');
        if (f.existsSync()) await f.delete();
      }
    }
  }

  /// Applique la limite de taille. Appelé après chaque nouvelle piste.
  /// Le travail disque est fait dans un isolate (compute) pour ne pas
  /// bloquer l'UI.
  Future<void> trim() => compute(_trimDirectory, (_dir.path, maxBytes));

  Future<int> sizeInBytes() => compute(_directorySize, _dir.path);

  Future<void> clear() async {
    if (_dir.existsSync()) {
      await _dir.delete(recursive: true);
      await _dir.create(recursive: true);
    }
  }

  void _cleanupPartials() {
    _dir.list().listen((entity) {
      // Un .part qui date de plus d'une heure = téléchargement abandonné.
      if (entity is File && entity.path.endsWith('.part')) {
        final age = DateTime.now().difference(entity.statSync().modified);
        if (age > const Duration(hours: 1)) entity.delete().ignore();
      }
    }, onError: (_) {});
  }

  static String _safe(String id) => id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
}

// Fonctions top-level exécutées via compute().

int _directorySize(String path) {
  final dir = Directory(path);
  if (!dir.existsSync()) return 0;
  return dir
      .listSync()
      .whereType<File>()
      .fold<int>(0, (sum, f) => sum + f.lengthSync());
}

void _trimDirectory((String, int) args) {
  final (path, maxBytes) = args;
  final dir = Directory(path);
  if (!dir.existsSync()) return;
  final files = dir
      .listSync()
      .whereType<File>()
      .where((f) => !f.path.endsWith('.part') && !f.path.endsWith('.mime'))
      .toList();
  var total = files.fold<int>(0, (sum, f) => sum + f.lengthSync());
  if (total <= maxBytes) return;

  // Les plus anciens (moins récemment lus) en premier.
  files.sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()));
  for (final f in files) {
    if (total <= maxBytes) break;
    total -= f.lengthSync();
    f.deleteSync();
    final mime = File('${f.path}.mime');
    if (mime.existsSync()) mime.deleteSync();
  }
}
```

## `lib/audio/osound_audio_handler.dart`

```dart
// =============================================================================
// OsoundAudioHandler : le cœur de la lecture.
//
// - Hérite de BaseAudioHandler (audio_service) : c'est l'objet que l'OS
//   pilote via la MediaSession Android / MPNowPlayingInfoCenter iOS
//   (écran de verrouillage, centre de contrôle, notifications, casques et
//   écouteurs Bluetooth, Android Auto/Wear…).
// - Utilise un unique AudioPlayer (just_audio) pour tout le cycle de vie.
// - Gère lui-même la file d'attente : les URLs YouTube expirent et coûtent
//   une requête, donc on NE résout PAS toute la playlist d'avance. On résout
//   la piste courante, et on précharge seulement l'URL de la suivante.
//
// Économie de batterie :
//  - une piste déjà écoutée est relue depuis le disque (AudioCache) ;
//  - "audio offload" Android activé : le décodage passe sur le DSP, le CPU
//    peut dormir écran éteint ;
//  - en pause, le service sort du premier plan (androidStopForegroundOnPause
//    dans main.dart) : Android peut alors suspendre l'app ;
//  - application retirée des récents en pause => tout est libéré.
// =============================================================================

import 'dart:async';
import 'dart:math';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../core/constants.dart';
import '../core/errors.dart';
import '../data/cache/audio_cache.dart';
import '../data/models/track.dart';
import '../data/repositories/library_repository.dart';
import '../data/sources/music_source.dart';

class OsoundAudioHandler extends BaseAudioHandler with SeekHandler {
  OsoundAudioHandler({
    required this._source,
    required this._cache,
    required this._library,
  }) {
    _init();
  }

  final MusicSource _source;
  final AudioCache _cache;
  final LibraryRepository _library;

  final AudioPlayer _player = AudioPlayer(
    // En-têtes HTTP envoyés NATIVEMENT (ExoPlayer / AVURLAsset) au lieu de
    // passer par le proxy HTTP local de just_audio : un intermédiaire de
    // moins entre le lecteur et les serveurs vidéo, donc moins de blocages.
    useProxyForRequestHeaders: false,
    // Décodage déchargé sur le DSP audio quand l'appareil le supporte.
    androidAudioOffloadPreferences: const AndroidAudioOffloadPreferences(
      audioOffloadMode: kEnableAndroidAudioOffload
          ? AndroidAudioOffloadMode.enabled
          : AndroidAudioOffloadMode.disabled,
    ),
    audioLoadConfiguration: const AudioLoadConfiguration(
      // Tampon plus long que par défaut (50 s) : la radio cellulaire/Wi-Fi
      // travaille par rafales puis se rendort, au lieu de rester active.
      androidLoadControl: AndroidLoadControl(
        minBufferDuration: Duration(seconds: 60),
        maxBufferDuration: Duration(seconds: 180),
      ),
    ),
  );

  // ---------------------------------------------------------------------------
  // État de la file d'attente
  // ---------------------------------------------------------------------------

  /// Index (dans queue.value) de la piste courante.
  int? _currentIndex;

  /// Ordre de lecture (permutation des index, mélangée si shuffle).
  List<int> _order = const [];

  /// Position courante dans [_order].
  int _orderPos = 0;

  AudioServiceShuffleMode _shuffleMode = AudioServiceShuffleMode.none;
  AudioServiceRepeatMode _repeatMode = AudioServiceRepeatMode.none;

  /// Jeton anti-concurrence : chaque chargement incrémente le jeton ; un
  /// chargement plus ancien qui se termine après un plus récent est ignoré
  /// (cas des appuis rapides sur "suivant").
  int _loadToken = 0;

  /// Vrai pendant un chargement : les erreurs sont alors gérées par
  /// _loadCurrent (et non par _onPlaybackError, pour éviter un double
  /// traitement de la même erreur).
  bool _loading = false;

  int _consecutiveErrors = 0;
  static const _maxConsecutiveErrors = 3;

  /// Pistes pour lesquelles on a déjà retenté sans cache disque.
  final _retriedWithoutCache = <String>{};

  final _subscriptions = <StreamSubscription<dynamic>>[];
  final _errorController = StreamController<String>.broadcast();

  /// Messages d'erreur à afficher (SnackBar) par l'UI.
  Stream<String> get errorMessages => _errorController.stream;

  /// Position de lecture, à cadence adaptée : just_audio calcule l'intervalle
  /// selon la durée de la piste, borné ici entre 200 ms et 1 s. Le stream ne
  /// tourne QUE s'il est écouté (provider autoDispose côté UI).
  Stream<Duration> get positionStream => _player.createPositionStream(
        steps: 800,
        minPeriod: const Duration(milliseconds: 200),
        maxPeriod: const Duration(seconds: 1),
      );

  Stream<Duration> get bufferedPositionStream => _player.bufferedPositionStream;

  int? get currentIndex => _currentIndex;

  // ---------------------------------------------------------------------------
  // Initialisation
  // ---------------------------------------------------------------------------

  void _init() {
    queue.add(const []);

    // Événements du lecteur -> PlaybackState diffusé à l'OS et à l'UI.
    _subscriptions.add(_player.playbackEventStream.listen(
      (_) => _broadcastState(),
      onError: _onPlaybackError,
    ));
    _subscriptions.add(_player.playingStream.listen((_) => _broadcastState()));

    // Fin de piste -> enchaînement.
    _subscriptions.add(_player.processingStateStream
        .where((s) => s == ProcessingState.completed)
        .listen((_) => _onTrackCompleted()));

    // Durée réelle connue -> mise à jour du MediaItem (barre de progression
    // de l'écran de verrouillage).
    _subscriptions.add(_player.durationStream.listen(_onDurationChanged));

    // Casque débranché / Bluetooth déconnecté -> pause (comportement attendu
    // de toute app musicale).
    AudioSession.instance.then((session) {
      _subscriptions.add(session.becomingNoisyEventStream.listen((_) => pause()));
    });
  }

  // ---------------------------------------------------------------------------
  // API publique utilisée par l'app
  // ---------------------------------------------------------------------------

  /// Remplace la file par [tracks] et lance la lecture à [startIndex].
  Future<void> playTracks(List<Track> tracks, {int startIndex = 0}) async {
    if (tracks.isEmpty) return;
    final items = tracks.map((t) => t.toMediaItem()).toList(growable: false);
    queue.add(items);
    _currentIndex = startIndex.clamp(0, items.length - 1);
    _rebuildOrder();
    await _loadCurrent(autoplay: true);
  }

  /// Insère une piste juste après la piste courante ("Lire ensuite").
  Future<void> playNext(Track track) async {
    final items = [...queue.value];
    if (items.isEmpty || _currentIndex == null) {
      return playTracks([track]);
    }
    final insertAt = _currentIndex! + 1;
    items.insert(insertAt, track.toMediaItem());
    queue.add(items);
    // Les index >= insertAt sont décalés de 1 ; la nouvelle piste vient
    // juste après la courante dans l'ordre de lecture.
    _order = [
      for (final i in _order) i >= insertAt ? i + 1 : i,
    ]..insert(_orderPos + 1, insertAt);
  }

  // ---------------------------------------------------------------------------
  // Contrôles de base (appelés par l'UI ET par l'OS)
  // ---------------------------------------------------------------------------

  @override
  Future<void> play() async {
    if (_player.processingState == ProcessingState.idle &&
        _currentIndex != null) {
      // Après une erreur ou un stop : on recharge la piste courante.
      return _loadCurrent(autoplay: true);
    }
    // Ne pas attendre : le Future de play() ne se termine qu'à la pause.
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    _loadToken++;
    await _player.stop();
    await super.stop(); // diffuse "idle" : audio_service quitte le 1er plan
  }

  @override
  Future<void> skipToNext() async {
    final next = _peekNext(userInitiated: true);
    if (next == null) return;
    _orderPos = next.$1;
    _currentIndex = next.$2;
    await _loadCurrent(autoplay: true);
  }

  @override
  Future<void> skipToPrevious() async {
    // Comme Spotify : au-delà de 3 s, "précédent" revient au début du titre.
    if (_player.position > const Duration(seconds: 3) || _order.isEmpty) {
      return seek(Duration.zero);
    }
    if (_orderPos > 0) {
      _orderPos--;
    } else if (_repeatMode == AudioServiceRepeatMode.all && _order.length > 1) {
      _orderPos = _order.length - 1; // rebouclage vers la dernière piste
    } else {
      return seek(Duration.zero);
    }
    _currentIndex = _order[_orderPos];
    await _loadCurrent(autoplay: true);
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    _currentIndex = index;
    _orderPos = max(0, _order.indexOf(index));
    await _loadCurrent(autoplay: true);
  }

  @override
  Future<void> playMediaItem(MediaItem mediaItem) =>
      playTracks([Track.fromMediaItem(mediaItem)]);

  // ---------------------------------------------------------------------------
  // Édition de la file
  // ---------------------------------------------------------------------------

  @override
  Future<void> addQueueItem(MediaItem mediaItem) async {
    final items = [...queue.value, mediaItem];
    queue.add(items);
    _order = [..._order, items.length - 1];
    if (_currentIndex == null) {
      _currentIndex = 0;
      _rebuildOrder();
      await _loadCurrent(autoplay: true);
    }
  }

  @override
  Future<void> addQueueItems(List<MediaItem> mediaItems) async {
    for (final item in mediaItems) {
      await addQueueItem(item);
    }
  }

  @override
  Future<void> removeQueueItemAt(int index) async {
    final items = [...queue.value];
    if (index < 0 || index >= items.length) return;
    final removingCurrent = index == _currentIndex;
    items.removeAt(index);
    queue.add(items);

    if (items.isEmpty) {
      _currentIndex = null;
      _order = const [];
      mediaItem.add(null);
      return stop();
    }

    // Recalcule l'ordre en retirant l'index et en décalant les suivants.
    final removedOrderPos = _order.indexOf(index);
    _order = [
      for (final i in _order)
        if (i != index) i > index ? i - 1 : i,
    ];
    if (removedOrderPos >= 0 && removedOrderPos < _orderPos) _orderPos--;

    if (removingCurrent) {
      _orderPos = _orderPos.clamp(0, _order.length - 1);
      _currentIndex = _order[_orderPos];
      await _loadCurrent(autoplay: _player.playing);
    } else if (_currentIndex! > index) {
      _currentIndex = _currentIndex! - 1;
    }
  }

  @override
  Future<void> updateQueue(List<MediaItem> queue) =>
      playTracks(queue.map(Track.fromMediaItem).toList());

  // ---------------------------------------------------------------------------
  // Aléatoire / répétition
  // ---------------------------------------------------------------------------

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    _shuffleMode = shuffleMode == AudioServiceShuffleMode.none
        ? AudioServiceShuffleMode.none
        : AudioServiceShuffleMode.all;
    _rebuildOrder();
    _broadcastState();
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    // "group" n'a pas de sens ici : traité comme "all".
    _repeatMode = repeatMode == AudioServiceRepeatMode.group
        ? AudioServiceRepeatMode.all
        : repeatMode;
    _broadcastState();
  }

  /// Construit [_order] : identité, ou mélange avec la piste courante en tête
  /// (pour que le mélange ne coupe pas le titre en cours).
  void _rebuildOrder() {
    final n = queue.value.length;
    final current = _currentIndex ?? 0;
    if (n == 0) {
      _order = const [];
      _orderPos = 0;
      return;
    }
    if (_shuffleMode == AudioServiceShuffleMode.all) {
      final rest = [for (var i = 0; i < n; i++) if (i != current) i]..shuffle();
      _order = [current, ...rest];
      _orderPos = 0;
    } else {
      _order = List<int>.generate(n, (i) => i);
      _orderPos = current;
    }
  }

  /// (positionDansOrdre, indexDansQueue) de la piste suivante, ou null.
  (int, int)? _peekNext({bool userInitiated = false}) {
    if (_order.isEmpty) return null;
    if (_orderPos + 1 < _order.length) {
      return (_orderPos + 1, _order[_orderPos + 1]);
    }
    // Fin de file : on reboucle si "répéter tout", ou si l'utilisateur
    // appuie explicitement sur "suivant" (comportement Spotify).
    if (_repeatMode == AudioServiceRepeatMode.all || userInitiated) {
      return (0, _order[0]);
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Chargement d'une piste
  // ---------------------------------------------------------------------------

  Future<void> _loadCurrent({required bool autoplay, Duration? startAt}) async {
    final index = _currentIndex;
    final items = queue.value;
    if (index == null || index >= items.length) return;

    final token = ++_loadToken;
    final item = items[index];
    mediaItem.add(item);
    _loading = true;

    // Affiche immédiatement "chargement" (spinner UI + OS).
    playbackState.add(playbackState.value.copyWith(
      processingState: AudioProcessingState.loading,
      queueIndex: index,
      updatePosition: Duration.zero,
    ));

    try {
      final source = await _buildSource(item);
      if (token != _loadToken) return; // un chargement plus récent a gagné

      await _setSourceWithTimeout(source, initialPosition: startAt);
      if (token != _loadToken) return;

      if (autoplay) unawaited(_player.play());

      _consecutiveErrors = 0;
      unawaited(_library.addRecent(Track.fromMediaItem(item)));
      _prefetchNext();
    } on PlayerInterruptedException {
      // Chargement interrompu par un autre setAudioSource : normal.
    } catch (e, st) {
      if (token != _loadToken) return;
      debugPrint('[AudioHandler] échec de chargement ${item.id}: $e\n$st');
      await _handleLoadError(item, e, autoplay: autoplay);
    } finally {
      if (token == _loadToken) _loading = false;
    }
  }

  /// Délai max pour que le lecteur ouvre le flux. Sans ce garde-fou, un
  /// serveur qui ne répond pas laisse l'UI en chargement indéfiniment.
  static const _playerLoadTimeout = Duration(seconds: 20);

  Future<void> _setSourceWithTimeout(AudioSource source, {Duration? initialPosition}) async {
    try {
      await _player
          .setAudioSource(source, initialPosition: initialPosition)
          .timeout(_playerLoadTimeout);
    } on TimeoutException {
      // On libère le chargement bloqué côté natif avant de signaler l'erreur.
      await _player.stop();
      throw const StreamUnavailableException('le lecteur n\'a pas pu ouvrir le flux (délai dépassé)');
    }
  }

  /// Fichier local si disponible, sinon flux réseau (mis en cache au passage).
  Future<AudioSource> _buildSource(MediaItem item, {bool allowDiskCache = true}) async {
    final local = _cache.cachedFile(item.id);
    if (local != null) {
      return AudioSource.file(local.path, tag: item);
    }

    final stream = await _source.resolveStream(item.id);

    if (kEnableAudioDiskCache && allowDiskCache) {
      // Télécharge le fichier pendant la lecture et le garde sur disque.
      // NB : passe par un petit proxy HTTP local (127.0.0.1), d'où la config
      // "cleartext localhost" côté Android et iOS.
      // LockCachingAudioSource est marqué "expérimental" par just_audio mais
      // stable en pratique ; en cas d'échec on retombe sur AudioSource.uri
      // (voir _handleLoadError).
      // ignore: experimental_member_use
      final source = LockCachingAudioSource(
        stream.url,
        headers: stream.headers,
        cacheFile: _cache.fileFor(item.id, mimeType: stream.mimeType),
        tag: item,
      );
      // Quand le fichier est complet, on applique la limite de taille.
      late final StreamSubscription<double> sub;
      sub = source.downloadProgressStream.listen((p) {
        if (p >= 1.0) {
          sub.cancel();
          unawaited(_cache.trim());
        }
      }, onError: (_) => sub.cancel());
      return source;
    }

    return AudioSource.uri(stream.url, headers: stream.headers, tag: item);
  }

  /// Résout en avance l'URL de la piste suivante (1 petite requête) pour que
  /// "suivant" démarre instantanément. On ne télécharge PAS l'audio.
  void _prefetchNext() {
    final next = _peekNext();
    if (next == null) return;
    final id = queue.value[next.$2].id;
    if (_cache.cachedFile(id) != null) return;
    _source.resolveStream(id).then((_) {}, onError: (_) {});
  }

  Future<void> _handleLoadError(MediaItem item, Object error,
      {required bool autoplay}) async {
    // 1er essai raté : URL peut-être expirée, ou cache disque corrompu, ou
    // le serveur refuse le téléchargement complet. On repart de zéro, sans
    // cache disque, une seule fois par piste.
    // (Inutile si la résolution elle-même a échoué : toutes les stratégies
    // ont déjà été essayées, on ne fait pas attendre l'utilisateur 2 fois.)
    if (error is! SourceException && _retriedWithoutCache.add(item.id)) {
      _source.invalidate(item.id);
      await _cache.evict(item.id);
      final token = ++_loadToken;
      try {
        final source = await _buildSource(item, allowDiskCache: false);
        if (token != _loadToken) return;
        await _setSourceWithTimeout(source);
        if (token != _loadToken) return;
        if (autoplay) unawaited(_player.play());
        _consecutiveErrors = 0;
        return;
      } on PlayerInterruptedException {
        return;
      } catch (e) {
        if (token != _loadToken) return;
        error = e;
      } finally {
        if (token == _loadToken) _loading = false;
      }
    }

    _consecutiveErrors++;
    _errorController.add('« ${item.title} » : ${userMessageFor(error)}');

    // Plusieurs échecs d'affilée (réseau coupé, source cassée) : on arrête
    // au lieu de boucler et vider la batterie.
    final next = _peekNext();
    if (_consecutiveErrors >= _maxConsecutiveErrors || next == null) {
      _loading = false;
      playbackState.add(playbackState.value.copyWith(
        processingState: AudioProcessingState.error,
        playing: false,
        errorMessage: userMessageFor(error),
      ));
      return;
    }
    _orderPos = next.$1;
    _currentIndex = next.$2;
    await _loadCurrent(autoplay: autoplay);
  }

  /// Erreur pendant la lecture (ex. 403 quand une URL expire en cours de
  /// route après une longue pause) : on recharge à la même position.
  void _onPlaybackError(Object error, StackTrace st) {
    debugPrint('[AudioHandler] erreur de lecture : $error');
    if (_loading) return; // déjà pris en charge par _loadCurrent
    final item = mediaItem.value;
    if (item == null) return;
    final position = _player.position;
    _source.invalidate(item.id);
    _consecutiveErrors++;
    if (_consecutiveErrors >= _maxConsecutiveErrors) {
      _errorController.add(userMessageFor(error));
      return;
    }
    unawaited(_loadCurrent(autoplay: true, startAt: position));
  }

  void _onTrackCompleted() {
    if (_repeatMode == AudioServiceRepeatMode.one) {
      _player.seek(Duration.zero);
      unawaited(_player.play());
      return;
    }
    final next = _peekNext();
    if (next == null) {
      // Fin de la file : pause et retour au début, le service peut quitter
      // le premier plan.
      _player.pause();
      _player.seek(Duration.zero);
      return;
    }
    _orderPos = next.$1;
    _currentIndex = next.$2;
    unawaited(_loadCurrent(autoplay: true));
  }

  void _onDurationChanged(Duration? duration) {
    final item = mediaItem.value;
    final index = _currentIndex;
    if (duration == null || item == null || index == null) return;
    if (item.duration == duration) return;
    final updated = item.copyWith(duration: duration);
    mediaItem.add(updated);
    final items = [...queue.value];
    if (index < items.length && items[index].id == updated.id) {
      items[index] = updated;
      queue.add(items);
    }
  }

  // ---------------------------------------------------------------------------
  // Diffusion de l'état vers l'OS et l'UI
  // ---------------------------------------------------------------------------

  void _broadcastState() {
    final playing = _player.playing;
    final current = playbackState.value;
    // Pendant notre propre phase "loading" (résolution d'URL), le lecteur
    // est encore idle : on ne veut pas écraser l'état "loading".
    final keepLoading = current.processingState == AudioProcessingState.loading &&
        _player.processingState == ProcessingState.idle;

    playbackState.add(current.copyWith(
      controls: [
        MediaControl.skipToPrevious,
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
        MediaAction.setShuffleMode,
        MediaAction.setRepeatMode,
        MediaAction.skipToQueueItem,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: keepLoading
          ? AudioProcessingState.loading
          : switch (_player.processingState) {
              ProcessingState.idle => AudioProcessingState.idle,
              ProcessingState.loading => AudioProcessingState.loading,
              ProcessingState.buffering => AudioProcessingState.buffering,
              ProcessingState.ready => AudioProcessingState.ready,
              ProcessingState.completed => AudioProcessingState.completed,
            },
      playing: playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: _currentIndex,
      shuffleMode: _shuffleMode,
      repeatMode: _repeatMode,
    ));
  }

  // ---------------------------------------------------------------------------
  // Cycle de vie
  // ---------------------------------------------------------------------------

  /// App retirée des récents (Android) : si rien ne joue, on libère tout.
  /// Si la musique joue, on continue (le service de premier plan la garde
  /// en vie et les contrôles restent disponibles sur l'écran de verrouillage).
  @override
  Future<void> onTaskRemoved() async {
    if (!_player.playing) await stop();
  }

  /// Notification balayée (Android, en pause) : arrêt complet.
  @override
  Future<void> onNotificationDeleted() => stop();

  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await _errorController.close();
    await _player.dispose();
    _source.dispose();
  }
}
```

## `lib/providers/core_providers.dart`

```dart
// =============================================================================
// Providers "infrastructure" : les singletons créés dans main.dart et
// injectés dans l'arbre via ProviderScope(overrides: [...]).
//
// Ils lèvent une erreur s'ils ne sont pas surchargés : cela garantit qu'on
// n'en crée jamais une 2e instance par erreur (un seul AudioPlayer !).
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/osound_audio_handler.dart';
import '../data/cache/audio_cache.dart';
import '../data/repositories/library_repository.dart';
import '../data/sources/music_source.dart';

/// La source musicale active. Pour changer de fournisseur (Jamendo,
/// Subsonic, fichiers locaux…), il suffit de passer une autre
/// implémentation de [MusicSource] dans main.dart.
final musicSourceProvider = Provider<MusicSource>(
  (ref) => throw UnimplementedError('musicSourceProvider doit être surchargé'),
);

final audioHandlerProvider = Provider<OsoundAudioHandler>(
  (ref) => throw UnimplementedError('audioHandlerProvider doit être surchargé'),
);

final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => throw UnimplementedError('libraryRepositoryProvider doit être surchargé'),
);

final audioCacheProvider = Provider<AudioCache>(
  (ref) => throw UnimplementedError('audioCacheProvider doit être surchargé'),
);
```

## `lib/providers/player_providers.dart`

```dart
// =============================================================================
// Providers de l'état du lecteur.
//
// Règle de performance : chaque widget ne regarde QUE ce dont il a besoin.
//  - le bouton play/pause regarde [isPlayingProvider] (bool) ;
//  - la barre de progression regarde [positionProvider] (seul widget
//    reconstruit plusieurs fois par seconde) ;
//  - le titre/la pochette regardent [currentTrackProvider].
// Les providers dérivés utilisent `select` : un changement de position ne
// reconstruit jamais le bouton play, etc.
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/track.dart';
import 'app_lifecycle_provider.dart';
import 'core_providers.dart';

// -----------------------------------------------------------------------------
// Flux bruts issus du handler
// -----------------------------------------------------------------------------

final playbackStateProvider = StreamProvider<PlaybackState>((ref) {
  return ref.watch(audioHandlerProvider).playbackState;
});

final currentMediaItemProvider = StreamProvider<MediaItem?>((ref) {
  return ref.watch(audioHandlerProvider).mediaItem;
});

final queueProvider = StreamProvider<List<MediaItem>>((ref) {
  return ref.watch(audioHandlerProvider).queue;
});

/// Position : autoDispose => le timer interne de just_audio s'arrête dès
/// qu'aucun widget n'affiche la progression (mini-lecteur masqué, app en
/// arrière-plan…). C'est la principale source de réveils CPU évitée.
/// De plus, quand l'app passe en arrière-plan, on coupe le flux (la
/// musique continue, seule la mise à jour de l'UI s'arrête).
final positionProvider = StreamProvider.autoDispose<Duration>((ref) {
  if (!ref.watch(appInForegroundProvider)) return const Stream.empty();
  return ref.watch(audioHandlerProvider).positionStream;
});

final bufferedPositionProvider = StreamProvider.autoDispose<Duration>((ref) {
  if (!ref.watch(appInForegroundProvider)) return const Stream.empty();
  return ref.watch(audioHandlerProvider).bufferedPositionStream;
});

/// Messages d'erreur ponctuels (SnackBar).
final playerErrorProvider = StreamProvider<String>((ref) {
  return ref.watch(audioHandlerProvider).errorMessages;
});

// -----------------------------------------------------------------------------
// Valeurs dérivées (fines, pour limiter les reconstructions)
// -----------------------------------------------------------------------------

final isPlayingProvider = Provider<bool>((ref) {
  return ref.watch(playbackStateProvider.select((s) => s.value?.playing ?? false));
});

/// Vrai pendant la résolution d'URL ou la mise en mémoire tampon.
final isLoadingProvider = Provider<bool>((ref) {
  return ref.watch(playbackStateProvider.select((s) {
    final state = s.value?.processingState;
    return state == AudioProcessingState.loading ||
        state == AudioProcessingState.buffering;
  }));
});

final shuffleModeProvider = Provider<AudioServiceShuffleMode>((ref) {
  return ref.watch(playbackStateProvider
      .select((s) => s.value?.shuffleMode ?? AudioServiceShuffleMode.none));
});

final repeatModeProvider = Provider<AudioServiceRepeatMode>((ref) {
  return ref.watch(playbackStateProvider
      .select((s) => s.value?.repeatMode ?? AudioServiceRepeatMode.none));
});

final currentTrackProvider = Provider<Track?>((ref) {
  final item = ref.watch(currentMediaItemProvider.select((s) => s.value));
  return item == null ? null : Track.fromMediaItem(item);
});

final durationProvider = Provider<Duration>((ref) {
  return ref.watch(currentMediaItemProvider
          .select((s) => s.value?.duration)) ??
      Duration.zero;
});

final currentQueueIndexProvider = Provider<int?>((ref) {
  return ref.watch(playbackStateProvider.select((s) => s.value?.queueIndex));
});

// -----------------------------------------------------------------------------
// Actions (pour que l'UI n'appelle jamais directement le handler)
// -----------------------------------------------------------------------------

final playerControllerProvider = Provider<PlayerController>(
  (ref) => PlayerController(ref),
);

class PlayerController {
  PlayerController(this._ref);

  final Ref _ref;

  Future<void> playTracks(List<Track> tracks, {int startIndex = 0}) =>
      _ref.read(audioHandlerProvider).playTracks(tracks, startIndex: startIndex);

  Future<void> playNext(Track track) =>
      _ref.read(audioHandlerProvider).playNext(track);

  Future<void> addToQueue(Track track) =>
      _ref.read(audioHandlerProvider).addQueueItem(track.toMediaItem());

  Future<void> togglePlay() {
    final handler = _ref.read(audioHandlerProvider);
    return _ref.read(isPlayingProvider) ? handler.pause() : handler.play();
  }

  Future<void> next() => _ref.read(audioHandlerProvider).skipToNext();

  Future<void> previous() => _ref.read(audioHandlerProvider).skipToPrevious();

  Future<void> seek(Duration position) =>
      _ref.read(audioHandlerProvider).seek(position);

  Future<void> skipToQueueItem(int index) =>
      _ref.read(audioHandlerProvider).skipToQueueItem(index);

  Future<void> removeFromQueue(int index) =>
      _ref.read(audioHandlerProvider).removeQueueItemAt(index);

  Future<void> toggleShuffle() {
    final current = _ref.read(shuffleModeProvider);
    return _ref.read(audioHandlerProvider).setShuffleMode(
          current == AudioServiceShuffleMode.none
              ? AudioServiceShuffleMode.all
              : AudioServiceShuffleMode.none,
        );
  }

  /// none -> all -> one -> none (comme Spotify).
  Future<void> cycleRepeat() {
    final next = switch (_ref.read(repeatModeProvider)) {
      AudioServiceRepeatMode.none => AudioServiceRepeatMode.all,
      AudioServiceRepeatMode.all ||
      AudioServiceRepeatMode.group =>
        AudioServiceRepeatMode.one,
      AudioServiceRepeatMode.one => AudioServiceRepeatMode.none,
    };
    return _ref.read(audioHandlerProvider).setRepeatMode(next);
  }
}
```

## `lib/providers/library_providers.dart`

```dart
// =============================================================================
// Providers de la bibliothèque locale (favoris, récents, playlists) et des
// contenus distants (recherche, recommandations).
// =============================================================================

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../data/models/track.dart';
import '../data/repositories/library_repository.dart';
import 'core_providers.dart';

// -----------------------------------------------------------------------------
// Local (Hive) : streams réactifs, aucun polling
// -----------------------------------------------------------------------------

final recentsProvider = StreamProvider<List<Track>>((ref) {
  return ref.watch(libraryRepositoryProvider).watchRecents();
});

final favoritesProvider = StreamProvider<List<Track>>((ref) {
  return ref.watch(libraryRepositoryProvider).watchFavorites();
});

final favoriteIdsProvider = StreamProvider<Set<String>>((ref) {
  return ref.watch(libraryRepositoryProvider).watchFavoriteIds();
});

/// Un widget "cœur" ne se reconstruit que si SA piste change de statut.
final isFavoriteProvider = Provider.family<bool, String>((ref, trackId) {
  return ref.watch(
      favoriteIdsProvider.select((ids) => ids.value?.contains(trackId) ?? false));
});

final playlistsProvider = StreamProvider<List<Playlist>>((ref) {
  return ref.watch(libraryRepositoryProvider).watchPlaylists();
});

final playlistProvider = Provider.family<Playlist?, String>((ref, id) {
  final lists = ref.watch(playlistsProvider).value ?? const <Playlist>[];
  for (final p in lists) {
    if (p.id == id) return p;
  }
  return null;
});

// -----------------------------------------------------------------------------
// Distant (MusicSource)
// -----------------------------------------------------------------------------

/// Résultats de recherche pour une requête. autoDispose : libérés quand on
/// quitte l'écran ; keepAlive court pour revenir en arrière sans recharger.
final searchResultsProvider =
    FutureProvider.autoDispose.family<List<Track>, String>((ref, query) async {
  if (query.trim().isEmpty) return const [];
  // Garde le résultat 2 minutes après le départ du dernier abonné, puis
  // libère la mémoire.
  final link = ref.keepAlive();
  Timer? timer;
  ref.onCancel(() => timer = Timer(const Duration(minutes: 2), link.close));
  ref.onResume(() => timer?.cancel());
  ref.onDispose(() => timer?.cancel());
  return ref.watch(musicSourceProvider).search(query);
});

/// Recommandations de l'accueil : radio basée sur la dernière piste écoutée.
///
/// Choix batterie : on lit l'historique avec `read` (pas `watch`), donc la
/// requête n'est PAS relancée à chaque nouvelle piste jouée ; elle l'est au
/// démarrage et quand l'utilisateur tire pour rafraîchir (ref.invalidate).
final recommendationsProvider = FutureProvider<List<Track>>((ref) async {
  final source = ref.watch(musicSourceProvider);
  final recents = ref.read(libraryRepositoryProvider).recents;
  final tracks = recents.isNotEmpty
      ? await source.related(recents.first.id)
      : await source.search(kDefaultDiscoveryQuery);
  return tracks.take(20).toList();
});
```

## `lib/providers/app_lifecycle_provider.dart`

```dart
// =============================================================================
// Suivi du premier plan / arrière-plan de l'app.
//
// Sert à couper les flux "décoratifs" (position de lecture pour la barre de
// progression) quand l'UI n'est pas visible : la musique continue, mais plus
// aucun timer Dart ne réveille le CPU pour rien.
// =============================================================================

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appInForegroundProvider =
    NotifierProvider<AppForegroundNotifier, bool>(AppForegroundNotifier.new);

class AppForegroundNotifier extends Notifier<bool> {
  @override
  bool build() {
    final listener = AppLifecycleListener(
      onStateChange: (s) => state = s == AppLifecycleState.resumed,
    );
    ref.onDispose(listener.dispose);
    return true;
  }
}
```

## `lib/providers/artwork_color_provider.dart`

```dart
// =============================================================================
// Couleur dominante d'une pochette, pour le fond dynamique du lecteur.
//
// Perf : l'image est décodée en 64×64 seulement (ResizeImage) avant
// l'extraction des couleurs, et on part de la miniature déjà en cache disque.
// Coût : quelques millisecondes, une fois par piste.
// =============================================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final artworkColorProvider =
    FutureProvider.autoDispose.family<Color, String>((ref, url) async {
  final scheme = await ColorScheme.fromImageProvider(
    provider: ResizeImage(CachedNetworkImageProvider(url), width: 64, height: 64),
    brightness: Brightness.dark,
  );
  return scheme.primaryContainer;
});
```

## `lib/ui/shell/app_shell.dart`

```dart
// =============================================================================
// Coquille de l'app : 3 onglets (Accueil, Recherche, Bibliothèque), chacun
// avec son propre Navigator imbriqué, + mini-lecteur persistant + barre de
// navigation.
//
// Les Navigators imbriqués permettent d'ouvrir une playlist SANS masquer le
// mini-lecteur (comme Spotify). Le lecteur plein écran, lui, s'ouvre sur le
// Navigator racine et recouvre tout.
//
// IndexedStack garde l'état de chaque onglet (position de défilement,
// recherche en cours) ; seuls les onglets déjà visités sont construits.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/player_providers.dart';
import '../home/home_screen.dart';
import '../library/library_screen.dart';
import '../player/mini_player.dart';
import '../search/search_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  /// Onglets déjà ouverts au moins une fois (construction paresseuse).
  final _visited = <int>{0};

  final _navigatorKeys = List.generate(3, (_) => GlobalKey<NavigatorState>());

  static const _roots = <Widget>[HomeScreen(), SearchScreen(), LibraryScreen()];

  void _select(int i) {
    if (i == _index) {
      // Re-tap sur l'onglet actif : retour à la racine de l'onglet.
      _navigatorKeys[i].currentState?.popUntil((r) => r.isFirst);
      return;
    }
    setState(() {
      _index = i;
      _visited.add(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Erreurs de lecture -> SnackBar (listen : aucune reconstruction).
    ref.listen(playerErrorProvider, (_, next) {
      final message = next.value;
      if (message == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });

    // Le bouton retour Android dépile d'abord le Navigator de l'onglet.
    return NavigatorPopHandler(
      onPopWithResult: (_) => _navigatorKeys[_index].currentState?.maybePop(),
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < _roots.length; i++)
              _visited.contains(i)
                  ? Navigator(
                      key: _navigatorKeys[i],
                      onGenerateRoute: (_) => MaterialPageRoute<void>(
                        builder: (_) => _roots[i],
                      ),
                    )
                  : const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayer(),
            NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Accueil',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search_rounded),
                  label: 'Rechercher',
                ),
                NavigationDestination(
                  icon: Icon(Icons.library_music_outlined),
                  selectedIcon: Icon(Icons.library_music_rounded),
                  label: 'Bibliothèque',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

## `lib/ui/home/home_screen.dart`

```dart
// =============================================================================
// Écran d'accueil : salutation, "Écoutés récemment" (carrousel horizontal),
// "Recommandations" (radio basée sur la dernière écoute), "Vos favoris".
// Tirer vers le bas pour rafraîchir les recommandations.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/track.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
import '../widgets/artwork.dart';
import '../widgets/async_view.dart';
import '../widgets/track_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 5) return 'Bonne nuit';
    if (h < 18) return 'Bonjour';
    return 'Bonsoir';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () => ref.refresh(recommendationsProvider.future),
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            title: Text(_greeting(), style: Theme.of(context).textTheme.headlineSmall),
          ),
          const SliverToBoxAdapter(child: _RecentsSection()),
          const _SectionTitle('Recommandations'),
          const _RecommendationsList(),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Text(text, style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Récents : carrousel horizontal de pochettes
// -----------------------------------------------------------------------------

class _RecentsSection extends ConsumerWidget {
  const _RecentsSection();

  static const _cardSize = 136.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recents = ref.watch(recentsProvider).value ?? const <Track>[];
    if (recents.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Text(
          'Lance une recherche pour commencer : tes écoutes apparaîtront ici.',
          style: TextStyle(color: Colors.white60),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text('Écoutés récemment', style: Theme.of(context).textTheme.titleLarge),
        ),
        SizedBox(
          height: _cardSize + 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: recents.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => _TrackCard(
              track: recents[i],
              size: _cardSize,
              onTap: () => ref
                  .read(playerControllerProvider)
                  .playTracks(recents, startIndex: i),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({required this.track, required this.size, required this.onTap});

  final Track track;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Artwork(url: track.thumbnailUrl, size: size, radius: 6),
            const SizedBox(height: 6),
            Text(track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            Text(track.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Recommandations : liste de pistes
// -----------------------------------------------------------------------------

class _RecommendationsList extends ConsumerWidget {
  const _RecommendationsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(recommendationsProvider);
    return value.when(
      skipLoadingOnRefresh: true,
      data: (tracks) => SliverList.builder(
        itemCount: tracks.length,
        itemBuilder: (context, i) => TrackTile(
          track: tracks[i],
          onTap: () => ref.read(playerControllerProvider).playTracks(tracks, startIndex: i),
        ),
      ),
      loading: () => const SliverToBoxAdapter(
        child: SizedBox(height: 160, child: Center(child: CircularProgressIndicator(strokeWidth: 2))),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: AsyncView<void>(
          value: AsyncError(e, StackTrace.empty),
          data: (_) => const SizedBox.shrink(),
          onRetry: () => ref.invalidate(recommendationsProvider),
        ),
      ),
    );
  }
}
```

## `lib/ui/search/search_screen.dart`

```dart
// =============================================================================
// Recherche avec "debounce" : la requête réseau ne part qu'après une courte
// pause de frappe (kSearchDebounce). Les résultats sont gardés 2 min en
// mémoire (voir searchResultsProvider) pour un retour arrière instantané.
// =============================================================================

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
import '../widgets/async_view.dart';
import '../widgets/track_tile.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(kSearchDebounce, () {
      if (mounted) setState(() => _query = text.trim());
    });
  }

  void _submit(String text) {
    _debounce?.cancel();
    setState(() => _query = text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              onSubmitted: _submit,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Titres, artistes…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: ValueListenableBuilder(
                  valueListenable: _controller,
                  builder: (_, value, _) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _controller.clear();
                            _submit('');
                          },
                        ),
                ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _query.isEmpty
                ? const Center(
                    child: Text('Cherche un titre ou un artiste',
                        style: TextStyle(color: Colors.white60)),
                  )
                : _SearchResults(query: _query),
          ),
        ],
      ),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider(query));
    return AsyncView(
      value: results,
      onRetry: () => ref.invalidate(searchResultsProvider(query)),
      data: (tracks) {
        if (tracks.isEmpty) {
          return const Center(child: Text('Aucun résultat'));
        }
        return ListView.builder(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemCount: tracks.length,
          itemBuilder: (context, i) => TrackTile(
            track: tracks[i],
            // Lancer un résultat : on joue ce titre puis la suite des
            // résultats (comportement "radio de recherche").
            onTap: () => ref
                .read(playerControllerProvider)
                .playTracks(tracks, startIndex: i),
          ),
        );
      },
    );
  }
}
```

## `lib/ui/library/library_screen.dart`

```dart
// =============================================================================
// Bibliothèque : favoris et playlists locales (100 % sur l'appareil).
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/models/track.dart';
import '../../providers/core_providers.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
import '../widgets/track_tile.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesCount =
        ref.watch(favoritesProvider.select((f) => f.value?.length ?? 0));
    final playlists = ref.watch(playlistsProvider).value ?? const [];

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Text('Bibliothèque', style: Theme.of(context).textTheme.headlineSmall),
          actions: [
            IconButton(
              tooltip: 'Nouvelle playlist',
              icon: const Icon(Icons.add_rounded),
              onPressed: () async {
                final name = await promptPlaylistName(context);
                if (name != null) {
                  await ref.read(libraryRepositoryProvider).createPlaylist(name);
                }
              },
            ),
          ],
        ),
        SliverList.list(children: [
          ListTile(
            leading: const _CoverIcon(icon: Icons.favorite_rounded, gradient: true),
            title: const Text('Titres likés', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('$favoritesCount titres'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const _FavoritesScreen(),
            )),
          ),
          for (final p in playlists)
            ListTile(
              leading: const _CoverIcon(icon: Icons.queue_music_rounded),
              title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('Playlist • ${p.tracks.length} titres'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => _PlaylistScreen(playlistId: p.id),
              )),
              onLongPress: () => _confirmDelete(context, ref, p.id, p.name),
            ),
        ]),
      ],
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Supprimer la playlist ?'),
        content: Text('« $name » sera supprimée de cet appareil.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok ?? false) await ref.read(libraryRepositoryProvider).deletePlaylist(id);
  }
}

class _CoverIcon extends StatelessWidget {
  const _CoverIcon({required this.icon, this.gradient = false});

  final IconData icon;
  final bool gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: gradient ? null : const Color(0xFF26262C),
        gradient: gradient
            ? const LinearGradient(colors: [Color(0xFF4B2BD9), OsoundTheme.accent])
            : null,
      ),
      child: Icon(icon, color: Colors.white),
    );
  }
}

/// Liste de pistes générique avec bouton "Tout lire" et "Aléatoire".
class _TrackListScaffold extends ConsumerWidget {
  const _TrackListScaffold({required this.title, required this.tracks, this.playlistId});

  final String title;
  final List<Track> tracks;
  final String? playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.read(playerControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: tracks.isEmpty
          ? const Center(child: Text('Aucun titre pour l\'instant', style: TextStyle(color: Colors.white60)))
          : ListView.builder(
              itemCount: tracks.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Row(children: [
                      FilledButton.icon(
                        onPressed: () => player.playTracks(tracks),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Tout lire'),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final shuffled = [...tracks]..shuffle();
                          await player.playTracks(shuffled);
                        },
                        icon: const Icon(Icons.shuffle_rounded),
                        label: const Text('Aléatoire'),
                      ),
                    ]),
                  );
                }
                return TrackTile(
                  track: tracks[i - 1],
                  playlistId: playlistId,
                  onTap: () => player.playTracks(tracks, startIndex: i - 1),
                );
              },
            ),
    );
  }
}

class _FavoritesScreen extends ConsumerWidget {
  const _FavoritesScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider).value ?? const [];
    return _TrackListScaffold(title: 'Titres likés', tracks: favorites);
  }
}

class _PlaylistScreen extends ConsumerWidget {
  const _PlaylistScreen({required this.playlistId});

  final String playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlist = ref.watch(playlistProvider(playlistId));
    if (playlist == null) {
      return const Scaffold(body: Center(child: Text('Playlist introuvable')));
    }
    return _TrackListScaffold(
      title: playlist.name,
      tracks: playlist.tracks,
      playlistId: playlist.id,
    );
  }
}
```

## `lib/ui/player/now_playing_screen.dart`

```dart
// =============================================================================
// Lecteur plein écran ("Now Playing").
//
//  - fond en dégradé animé à partir de la couleur dominante de la pochette ;
//  - pochette en Hero depuis le mini-lecteur, qui "respire" (se réduit
//    légèrement) en pause ;
//  - barre de progression interactive, contrôles, favori, file d'attente ;
//  - glisser vers le bas pour fermer.
//
// Choix batterie/GPU : pas de BackdropFilter (flou plein écran coûteux à
// chaque image) ; un simple dégradé animé donne un rendu proche pour une
// fraction du coût.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/models/track.dart';
import '../../providers/artwork_color_provider.dart';
import '../../providers/core_providers.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
import '../widgets/artwork.dart';
import 'player_controls.dart';
import 'queue_sheet.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  static const artworkHeroTag = 'now-playing-artwork';

  /// Transition "glisse depuis le bas", comme les lecteurs de streaming.
  static Route<void> route() => PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, _, _) => const NowPlayingScreen(),
        transitionsBuilder: (_, animation, _, child) => SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
          ),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(currentTrackProvider);

    if (track == null) {
      // La file a été vidée pendant que l'écran était ouvert.
      return const Scaffold(body: Center(child: Text('Aucune lecture en cours')));
    }

    return Scaffold(
      body: GestureDetector(
        onVerticalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0) > 300) Navigator.of(context).maybePop();
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            _DynamicBackground(artUrl: track.thumbnailUrl),
            SafeArea(
              child: LayoutBuilder(builder: (context, constraints) {
                final artSize = (constraints.maxWidth - 48)
                    .clamp(120.0, constraints.maxHeight * 0.45);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      const _Header(),
                      const Spacer(),
                      _AnimatedArtwork(track: track, size: artSize),
                      const Spacer(),
                      _TitleRow(track: track),
                      const SizedBox(height: 8),
                      const SeekBar(),
                      const SizedBox(height: 4),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: PlayerControlsRow(),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _DynamicBackground extends ConsumerWidget {
  const _DynamicBackground({required this.artUrl});

  final String? artUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = artUrl == null
        ? OsoundTheme.surface
        : ref.watch(artworkColorProvider(artUrl!)).value ?? OsoundTheme.surface;

    // Transition douce entre deux couleurs de pochette.
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: target),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      builder: (context, color, _) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color ?? OsoundTheme.surface, OsoundTheme.background],
            stops: const [0.0, 0.85],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Fermer',
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        const Expanded(
          child: Text(
            'EN LECTURE',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          tooltip: 'File d\'attente',
          icon: const Icon(Icons.queue_music_rounded),
          onPressed: () => showQueueSheet(context),
        ),
      ],
    );
  }
}

class _AnimatedArtwork extends ConsumerWidget {
  const _AnimatedArtwork({required this.track, required this.size});

  final Track track;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playing = ref.watch(isPlayingProvider);
    return AnimatedScale(
      scale: playing ? 1.0 : 0.88,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      child: Hero(
        tag: NowPlayingScreen.artworkHeroTag,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(color: Colors.black54, blurRadius: 24, offset: Offset(0, 12)),
            ],
          ),
          // AnimatedSwitcher : fondu entre deux pochettes au changement de piste.
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Artwork(
              key: ValueKey(track.id),
              url: track.artworkUrl(),
              size: size,
              radius: 8,
            ),
          ),
        ),
      ),
    );
  }
}

class _TitleRow extends ConsumerWidget {
  const _TitleRow({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(isFavoriteProvider(track.id));
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge?.copyWith(color: Colors.white70)),
              ],
            ),
          ),
          IconButton(
            tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
            onPressed: () => ref.read(libraryRepositoryProvider).toggleFavorite(track),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: Icon(
                isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                key: ValueKey(isFavorite),
                color: isFavorite ? OsoundTheme.accent : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

## `lib/ui/player/mini_player.dart`

```dart
// =============================================================================
// Mini-lecteur persistant, ancré au-dessus de la barre de navigation.
//
//  - tap ou glissement vers le haut : ouvre le lecteur plein écran ;
//  - glissement horizontal : piste suivante / précédente ;
//  - fine barre de progression en bas (seul sous-widget qui suit la
//    position).
// Invisible (taille zéro) tant qu'aucune piste n'est chargée.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../providers/artwork_color_provider.dart';
import '../../providers/player_providers.dart';
import '../widgets/artwork.dart';
import 'now_playing_screen.dart';
import 'player_controls.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  static const height = 60.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(currentTrackProvider);

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: track == null
          ? const SizedBox(width: double.infinity)
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context, rootNavigator: true).push(NowPlayingScreen.route()),
              onVerticalDragEnd: (d) {
                if ((d.primaryVelocity ?? 0) < -250) {
                  Navigator.of(context, rootNavigator: true).push(NowPlayingScreen.route());
                }
              },
              onHorizontalDragEnd: (d) {
                final v = d.primaryVelocity ?? 0;
                final controller = ref.read(playerControllerProvider);
                if (v < -300) controller.next();
                if (v > 300) controller.previous();
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                child: _MiniPlayerCard(
                  artUrl: track.thumbnailUrl,
                  title: track.title,
                  artist: track.artist,
                ),
              ),
            ),
    );
  }
}

class _MiniPlayerCard extends ConsumerWidget {
  const _MiniPlayerCard({
    required this.artUrl,
    required this.title,
    required this.artist,
  });

  final String? artUrl;
  final String title;
  final String artist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = artUrl == null
        ? OsoundTheme.surface
        : ref.watch(artworkColorProvider(artUrl!)).value ?? OsoundTheme.surface;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      height: MiniPlayer.height,
      decoration: BoxDecoration(
        // Couleur assombrie pour garder un bon contraste avec le texte.
        color: Color.lerp(color, Colors.black, 0.45),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Hero(
                  tag: NowPlayingScreen.artworkHeroTag,
                  child: Artwork(url: artUrl, size: 44, radius: 4),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
                const PlayPauseButton(size: 44, filled: false),
              ],
            ),
          ),
          const Positioned(left: 8, right: 8, bottom: 0, child: _MiniProgress()),
        ],
      ),
    );
  }
}

class _MiniProgress extends ConsumerWidget {
  const _MiniProgress();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duration = ref.watch(durationProvider).inMilliseconds;
    final position = ref.watch(positionProvider).value?.inMilliseconds ?? 0;
    final value = duration > 0 ? (position / duration).clamp(0.0, 1.0) : 0.0;
    return LinearProgressIndicator(
      value: value,
      minHeight: 2,
      backgroundColor: Colors.white12,
      valueColor: const AlwaysStoppedAnimation(Colors.white),
    );
  }
}
```

## `lib/ui/player/player_controls.dart`

```dart
// =============================================================================
// Contrôles de lecture et barre de progression.
//
// Chaque bouton est un petit ConsumerWidget qui ne regarde QUE sa propre
// donnée (select) : appuyer sur "aléatoire" ne reconstruit pas le bouton
// play, et la position (10 fois/s max) ne reconstruit que la SeekBar.
// =============================================================================

import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../providers/player_providers.dart';

// -----------------------------------------------------------------------------
// Barre de progression interactive
// -----------------------------------------------------------------------------

class SeekBar extends ConsumerStatefulWidget {
  const SeekBar({super.key});

  @override
  ConsumerState<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends ConsumerState<SeekBar> {
  /// Valeur pendant le glissement : on n'envoie le seek qu'au relâchement
  /// (un seul seek réseau au lieu de dizaines).
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final duration = ref.watch(durationProvider);
    final position = ref.watch(positionProvider).value ?? Duration.zero;
    final buffered = ref.watch(bufferedPositionProvider).value ?? Duration.zero;

    final maxMs = duration.inMilliseconds.toDouble();
    final hasDuration = maxMs > 0;
    final value = (_dragValue ?? position.inMilliseconds.toDouble())
        .clamp(0.0, hasDuration ? maxMs : 1.0);
    final bufferedValue = hasDuration
        ? (buffered.inMilliseconds / maxMs).clamp(0.0, 1.0)
        : 0.0;

    final labelStyle = Theme.of(context)
        .textTheme
        .labelSmall
        ?.copyWith(color: Colors.white60, fontFeatures: const [FontFeature.tabularFigures()]);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Tampon (pré-chargé) en arrière-plan de la piste.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: bufferedValue,
                  minHeight: 3,
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation(Colors.white24),
                ),
              ),
            ),
            Slider(
              value: value,
              max: hasDuration ? maxMs : 1.0,
              inactiveColor: Colors.transparent,
              onChanged: hasDuration ? (v) => setState(() => _dragValue = v) : null,
              onChangeEnd: hasDuration
                  ? (v) {
                      ref.read(playerControllerProvider).seek(Duration(milliseconds: v.round()));
                      setState(() => _dragValue = null);
                    }
                  : null,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatDuration(Duration(milliseconds: value.round())), style: labelStyle),
              Text(hasDuration ? formatDuration(duration) : '--:--', style: labelStyle),
            ],
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Boutons
// -----------------------------------------------------------------------------

class PlayPauseButton extends ConsumerWidget {
  const PlayPauseButton({super.key, this.size = 72, this.filled = true});

  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playing = ref.watch(isPlayingProvider);
    final loading = ref.watch(isLoadingProvider);
    final controller = ref.read(playerControllerProvider);

    final icon = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
      child: loading && !playing
          ? SizedBox(
              key: const ValueKey('loading'),
              width: size * 0.4,
              height: size * 0.4,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: filled ? Colors.black : Colors.white,
              ),
            )
          : Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              key: ValueKey(playing),
              size: size * 0.55,
              color: filled ? Colors.black : Colors.white,
            ),
    );

    if (!filled) {
      return IconButton(
        onPressed: controller.togglePlay,
        icon: icon,
        tooltip: playing ? 'Pause' : 'Lecture',
      );
    }

    return Semantics(
      button: true,
      label: playing ? 'Pause' : 'Lecture',
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: controller.togglePlay,
          child: SizedBox.square(dimension: size, child: Center(child: icon)),
        ),
      ),
    );
  }
}

class ShuffleButton extends ConsumerWidget {
  const ShuffleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(shuffleModeProvider) != AudioServiceShuffleMode.none;
    return IconButton(
      tooltip: 'Aléatoire',
      onPressed: ref.read(playerControllerProvider).toggleShuffle,
      icon: Icon(Icons.shuffle_rounded, color: on ? OsoundTheme.accent : Colors.white70),
    );
  }
}

class RepeatButton extends ConsumerWidget {
  const RepeatButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(repeatModeProvider);
    final active = mode != AudioServiceRepeatMode.none;
    return IconButton(
      tooltip: 'Répéter',
      onPressed: ref.read(playerControllerProvider).cycleRepeat,
      icon: Icon(
        mode == AudioServiceRepeatMode.one ? Icons.repeat_one_rounded : Icons.repeat_rounded,
        color: active ? OsoundTheme.accent : Colors.white70,
      ),
    );
  }
}

/// Ligne complète : aléatoire, précédent, play/pause, suivant, répéter.
class PlayerControlsRow extends ConsumerWidget {
  const PlayerControlsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // read (pas watch) : ce widget n'a besoin d'aucune donnée réactive.
    final controller = ref.read(playerControllerProvider);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        const ShuffleButton(),
        IconButton(
          iconSize: 40,
          tooltip: 'Précédent',
          onPressed: controller.previous,
          icon: const Icon(Icons.skip_previous_rounded),
        ),
        const PlayPauseButton(),
        IconButton(
          iconSize: 40,
          tooltip: 'Suivant',
          onPressed: controller.next,
          icon: const Icon(Icons.skip_next_rounded),
        ),
        const RepeatButton(),
      ],
    );
  }
}
```

## `lib/ui/player/queue_sheet.dart`

```dart
// =============================================================================
// Feuille "File d'attente" : liste des pistes, tap pour sauter, glisser pour
// retirer.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../providers/player_providers.dart';
import '../widgets/artwork.dart';

Future<void> showQueueSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.95,
        builder: (context, scrollController) =>
            _QueueList(scrollController: scrollController),
      ),
    );

class _QueueList extends ConsumerWidget {
  const _QueueList({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(queueProvider).value ?? const [];
    final current = ref.watch(currentQueueIndexProvider);
    final controller = ref.read(playerControllerProvider);

    if (queue.isEmpty) {
      return const Center(child: Text('La file d\'attente est vide'));
    }

    return ListView.builder(
      controller: scrollController,
      itemCount: queue.length + 1,
      // Hauteur fixe connue => défilement sans calcul de layout coûteux.
      itemExtent: 64,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text('File d\'attente', style: Theme.of(context).textTheme.titleLarge),
          );
        }
        final index = i - 1;
        final item = queue[index];
        final isCurrent = index == current;
        return Dismissible(
          key: ValueKey('${item.id}-$index'),
          direction: isCurrent ? DismissDirection.none : DismissDirection.endToStart,
          background: Container(
            color: Colors.red.shade900,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Icon(Icons.delete_outline_rounded),
          ),
          onDismissed: (_) => controller.removeFromQueue(index),
          child: ListTile(
            onTap: () => controller.skipToQueueItem(index),
            leading: Artwork(url: item.artUri?.toString(), size: 44, radius: 4),
            title: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isCurrent ? OsoundTheme.accent : null,
              ),
            ),
            subtitle: Text(item.artist ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: isCurrent ? const Icon(Icons.graphic_eq_rounded, color: OsoundTheme.accent) : null,
          ),
        );
      },
    );
  }
}
```

## `lib/ui/widgets/artwork.dart`

```dart
// =============================================================================
// Pochette d'album avec cache disque (flutter_cache_manager via
// cached_network_image) et décodage à la taille d'affichage.
//
// `memCacheWidth` : l'image est décodée à la taille réellement affichée et
// non à sa taille d'origine => moins de RAM, moins de travail GPU/CPU.
// =============================================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class Artwork extends StatelessWidget {
  const Artwork({
    super.key,
    required this.url,
    required this.size,
    this.radius = 6,
  });

  final String? url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheSize = (size * dpr).round();
    final placeholder = _Placeholder(size: size);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.square(
        dimension: size,
        child: url == null
            ? placeholder
            : CachedNetworkImage(
                imageUrl: url!,
                memCacheWidth: cacheSize,
                memCacheHeight: cacheSize,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 150),
                placeholder: (_, _) => placeholder,
                errorWidget: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF26262C),
      child: Icon(Icons.music_note_rounded, size: size * 0.4, color: Colors.white24),
    );
  }
}
```

## `lib/ui/widgets/track_tile.dart`

```dart
// =============================================================================
// Ligne de piste réutilisable (recherche, favoris, playlists, accueil).
//
// Perf : seul le petit widget `_NowPlayingIndicator` regarde la piste en
// cours ; la ligne entière n'est pas reconstruite quand la lecture change.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/models/track.dart';
import '../../providers/core_providers.dart';
import '../../providers/library_providers.dart';
import '../../providers/player_providers.dart';
import 'artwork.dart';

class TrackTile extends ConsumerWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    this.playlistId,
  });

  final Track track;
  final VoidCallback onTap;

  /// Si fourni, le menu propose "Retirer de la playlist".
  final String? playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtitle = [
      track.artist,
      if (track.duration != null) formatDuration(track.duration!),
    ].join(' • ');

    return ListTile(
      onTap: onTap,
      leading: Artwork(url: track.thumbnailUrl, size: 48, radius: 4),
      title: _NowPlayingTitle(track: track),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white60),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.more_vert_rounded),
        tooltip: 'Options',
        onPressed: () => showTrackMenu(context, ref, track, playlistId: playlistId),
      ),
    );
  }
}

class _NowPlayingTitle extends ConsumerWidget {
  const _NowPlayingTitle({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCurrent =
        ref.watch(currentTrackProvider.select((t) => t?.id == track.id));
    return Text(
      track.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: isCurrent ? OsoundTheme.accent : null,
      ),
    );
  }
}

/// Menu d'actions d'une piste (bottom sheet).
Future<void> showTrackMenu(
  BuildContext context,
  WidgetRef ref,
  Track track, {
  String? playlistId,
}) {
  final player = ref.read(playerControllerProvider);
  final library = ref.read(libraryRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);

  void toast(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));

  return showModalBottomSheet<void>(
    context: context,
    // Au-dessus du mini-lecteur et de la barre de navigation.
    useRootNavigator: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Consumer(builder: (context, ref, _) {
        final isFavorite = ref.watch(isFavoriteProvider(track.id));
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Artwork(url: track.thumbnailUrl, size: 44, radius: 4),
              title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(track.artist, maxLines: 1),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded),
              title: Text(isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris'),
              onTap: () {
                library.toggleFavorite(track);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_play_rounded),
              title: const Text('Lire ensuite'),
              onTap: () {
                player.playNext(track);
                Navigator.pop(sheetContext);
                toast('Lecture ensuite : ${track.title}');
              },
            ),
            ListTile(
              leading: const Icon(Icons.queue_music_rounded),
              title: const Text('Ajouter à la file d\'attente'),
              onTap: () {
                player.addToQueue(track);
                Navigator.pop(sheetContext);
                toast('Ajouté à la file d\'attente');
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add_rounded),
              title: const Text('Ajouter à une playlist'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPlaylist(context, ref, track, toast);
              },
            ),
            if (playlistId != null)
              ListTile(
                leading: const Icon(Icons.remove_circle_outline_rounded),
                title: const Text('Retirer de cette playlist'),
                onTap: () {
                  library.removeFromPlaylist(playlistId, track.id);
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        );
      }),
    ),
  );
}

Future<void> _pickPlaylist(
  BuildContext context,
  WidgetRef ref,
  Track track,
  void Function(String) toast,
) async {
  final library = ref.read(libraryRepositoryProvider);
  final playlists = library.playlists;

  final chosenId = await showModalBottomSheet<String>(
    context: context,
    // Au-dessus du mini-lecteur et de la barre de navigation.
    useRootNavigator: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            leading: const Icon(Icons.add_rounded),
            title: const Text('Nouvelle playlist'),
            onTap: () async {
              final name = await promptPlaylistName(sheetContext);
              if (name == null) return;
              final created = await library.createPlaylist(name);
              if (sheetContext.mounted) Navigator.pop(sheetContext, created.id);
            },
          ),
          for (final p in playlists)
            ListTile(
              leading: const Icon(Icons.queue_music_rounded),
              title: Text(p.name),
              subtitle: Text('${p.tracks.length} titres'),
              onTap: () => Navigator.pop(sheetContext, p.id),
            ),
        ],
      ),
    ),
  );

  if (chosenId == null) return;
  await library.addToPlaylist(chosenId, track);
  toast('Ajouté à la playlist');
}

/// Petite boîte de dialogue pour nommer une playlist.
Future<String?> promptPlaylistName(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _PlaylistNameDialog());

/// StatefulWidget pour que le TextEditingController soit libéré au bon
/// moment (après l'animation de fermeture, pas avant).
class _PlaylistNameDialog extends StatefulWidget {
  const _PlaylistNameDialog();

  @override
  State<_PlaylistNameDialog> createState() => _PlaylistNameDialogState();
}

class _PlaylistNameDialogState extends State<_PlaylistNameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nouvelle playlist'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Nom de la playlist'),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Créer'),
        ),
      ],
    );
  }
}
```

## `lib/ui/widgets/async_view.dart`

```dart
// =============================================================================
// Affichage générique d'un AsyncValue : chargement, erreur (avec bouton
// "Réessayer"), données.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors.dart';

class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
    this.loadingHeight = 160,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;
  final double loadingHeight;

  @override
  Widget build(BuildContext context) {
    return value.when(
      // On garde l'ancienne donnée pendant un rafraîchissement.
      skipLoadingOnRefresh: true,
      data: data,
      loading: () => SizedBox(
        height: loadingHeight,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (error, _) => ErrorMessage(
        message: userMessageFor(error),
        onRetry: onRetry,
      ),
    );
  }
}

class ErrorMessage extends StatelessWidget {
  const ErrorMessage({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded, color: Colors.white38, size: 36),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ],
      ),
    );
  }
}
```

## `test/innertube_parser_test.dart`

```dart
// Tests des parseurs InnerTube sur des réponses JSON minimales reproduisant
// la structure réelle (simplifiée). Lancer : flutter test
//
// Pour tester sur de vraies réponses : enregistrer une réponse de
// /youtubei/v1/search dans test/fixtures/ et l'ajouter ici. Utile pour
// détecter rapidement un changement de format côté YouTube.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:osound/core/errors.dart';
import 'package:osound/data/models/track.dart';
import 'package:osound/data/sources/innertube/innertube_parser.dart';

Map<String, dynamic> _run(String text) => {'text': text};

Map<String, dynamic> _songItem({
  required String id,
  required String title,
  required List<String> secondColumn,
}) {
  final runs = <Map<String, dynamic>>[];
  for (var i = 0; i < secondColumn.length; i++) {
    if (i > 0) runs.add(_run(' • '));
    runs.add(_run(secondColumn[i]));
  }
  return {
    'musicResponsiveListItemRenderer': {
      'thumbnail': {
        'musicThumbnailRenderer': {
          'thumbnail': {
            'thumbnails': [
              {'url': 'https://lh3.googleusercontent.com/small=w60-h60-l90-rj'},
              {'url': 'https://lh3.googleusercontent.com/big=w120-h120-l90-rj'},
            ],
          },
        },
      },
      'flexColumns': [
        {
          'musicResponsiveListItemFlexColumnRenderer': {
            'text': {
              'runs': [_run(title)],
            },
          },
        },
        {
          'musicResponsiveListItemFlexColumnRenderer': {
            'text': {'runs': runs},
          },
        },
      ],
      'playlistItemData': {'videoId': id},
    },
  };
}

void main() {
  group('parseSearchResponse', () {
    test('extrait titre, artiste, album, durée et pochette', () {
      final body = jsonEncode({
        'contents': {
          'tabbedSearchResultsRenderer': {
            'tabs': [
              {
                'tabRenderer': {
                  'content': {
                    'sectionListRenderer': {
                      'contents': [
                        {
                          'musicShelfRenderer': {
                            'contents': [
                              _songItem(
                                id: 'abc123',
                                title: 'Get Lucky',
                                secondColumn: ['Daft Punk', 'Random Access Memories', '6:10'],
                              ),
                              _songItem(
                                id: 'def456',
                                title: 'Titre 2',
                                secondColumn: ['Titre', 'Artiste 2', 'Album 2', '3:05'],
                              ),
                              // Doublon : doit être ignoré.
                              _songItem(id: 'abc123', title: 'Get Lucky', secondColumn: ['Daft Punk']),
                            ],
                          },
                        },
                      ],
                    },
                  },
                },
              },
            ],
          },
        },
      });

      final tracks = parseSearchResponse(body);
      expect(tracks, hasLength(2));

      final first = tracks.first;
      expect(first.id, 'abc123');
      expect(first.title, 'Get Lucky');
      expect(first.artist, 'Daft Punk');
      expect(first.album, 'Random Access Memories');
      expect(first.duration, const Duration(minutes: 6, seconds: 10));
      expect(first.thumbnailUrl, contains('big'));
      expect(first.artworkUrl(size: 544), endsWith('=w544-h544-l90-rj'));

      // Le préfixe de type ("Titre") est retiré.
      expect(tracks[1].artist, 'Artiste 2');
      expect(tracks[1].album, 'Album 2');
    });

    test('JSON invalide -> ParseException', () {
      expect(() => parseSearchResponse('pas du json'), throwsA(isA<ParseException>()));
    });
  });

  group('parsePlayerResponse', () {
    String player(List<Map<String, dynamic>> formats, {String status = 'OK'}) => jsonEncode({
          'responseContext': {'visitorData': 'VD'},
          'playabilityStatus': {'status': status, 'reason': 'raison'},
          'streamingData': {'adaptiveFormats': formats},
        });

    test('préfère AAC/MP4 et ignore les formats chiffrés et vidéo', () {
      final result = parsePlayerResponse(player([
        {'mimeType': 'video/mp4; codecs="avc1"', 'url': 'https://v', 'bitrate': 900000},
        {'mimeType': 'audio/webm; codecs="opus"', 'url': 'https://opus?expire=2000000000', 'bitrate': 160000},
        {'mimeType': 'audio/mp4; codecs="mp4a.40.2"', 'url': 'https://aac?expire=2000000000', 'bitrate': 130000},
        {'mimeType': 'audio/mp4; codecs="mp4a.40.2"', 'signatureCipher': 's=xx', 'bitrate': 260000},
      ]));
      expect(result.format?.url, startsWith('https://aac'));
      expect(result.format?.expiresAt, DateTime.fromMillisecondsSinceEpoch(2000000000 * 1000));
      expect(result.visitorData, 'VD');
    });

    test('statut non OK -> raison renvoyée', () {
      final result = parsePlayerResponse(player(const [], status: 'LOGIN_REQUIRED'));
      expect(result.format, isNull);
      expect(result.failureReason, 'raison');
    });
  });

  test('parseDurationText', () {
    expect(parseDurationText('3:45'), const Duration(minutes: 3, seconds: 45));
    expect(parseDurationText('1:02:03'), const Duration(hours: 1, minutes: 2, seconds: 3));
    expect(parseDurationText('abc'), isNull);
  });

  test('Track <-> Map (Hive)', () {
    const t = Track(id: 'x', title: 'T', artist: 'A', duration: Duration(seconds: 90));
    final back = Track.fromMap(Map<dynamic, dynamic>.from(t.toMap()));
    expect(back.id, 'x');
    expect(back.duration, const Duration(seconds: 90));
  });
}
```
