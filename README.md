# Osound

Application de streaming musical **open source, gratuite, sans publicité et sans collecte de données**, pensée pour économiser la batterie. Flutter (Android + iOS).

> État : MVP. Le code passe `flutter analyze` sans aucun avertissement et les tests unitaires passent (Flutter 3.50.1 / Dart 3.14). La compilation Android/iOS et la lecture réelle n'ont **pas encore été testées sur appareil** : voir « Ce qui a été vérifié ».

---

## ⚠️ À lire avant tout : la source audio

La source actuelle passe par **InnerTube**, l'API interne de YouTube / YouTube Music.

- **Ça casse régulièrement.** YouTube change ses clients, impose des jetons (PoToken) ou des signatures. Le lecteur essaie 5 stratégies (InnerTube direct et youtube_explode, plusieurs clients) et vérifie chaque URL avant de la lire ; en cas d'échec, le message d'erreur affiché indique ce qui a échoué. Les versions de clients se trouvent dans `lib/data/sources/innertube/innertube_client.dart` : c'est le premier endroit à mettre à jour si la lecture échoue. Le repli `youtube_explode_dart` (bibliothèque maintenue) prend le relais, et sa mise à jour suffit souvent.
- **C'est contraire aux conditions d'utilisation de YouTube.** Pas de souci pour un projet personnel, mais les stores (Google Play, App Store) refusent ce type d'app. La distribution se fait généralement via GitHub Releases ou F-Droid (dépôt tiers).

C'est pourquoi **toute l'app ne dépend que de l'interface `MusicSource`** (`lib/data/sources/music_source.dart`). Pour brancher une autre source (Jamendo, Funkwhale, Navidrome/Subsonic, fichiers locaux…), il suffit d'écrire une classe qui implémente `search`, `resolveStream`, `related`, puis de changer **une ligne** dans `lib/main.dart`.

---

## Démarrage

```bash
flutter pub get
flutter run                      # appareil branché ou émulateur
flutter test                     # tests unitaires des parseurs
flutter analyze
```

### APK Android

```bash
# APK installable directement (signé avec la clé de debug)
flutter build apk --release
# -> build/app/outputs/flutter-apk/app-release.apk

# APK réellement NON SIGNÉ (à signer soi-même avec apksigner, ou pour F-Droid)
cd android && ./gradlew assembleRelease -Punsigned=true
# -> build/app/outputs/apk/release/app-release-unsigned.apk

# APK plus légers, un par architecture
flutter build apk --release --split-per-abi
```

### iOS

```bash
cd ios && pod install && cd ..
flutter build ios --release      # nécessite un Mac + Xcode + un compte de développement pour installer
```

---

## Versions

La version suit le format `MAJEUR.RÉGULIER.MINEUR` et vit dans `pubspec.yaml`.

| Type | Exemple | Quand |
|---|---|---|
| Majeure | `1.4.2` → `2.0.0` | grosse refonte, changement qui casse l'existant |
| Régulière | `1.4.2` → `1.5.0` | nouvelles fonctionnalités |
| Mineure | `1.4.2` → `1.4.3` | correctifs, petits ajustements |

```bash
./tool/version.sh mineure     # ou reguliere, majeure ; sans argument : affiche la version
# décrire les changements dans CHANGELOG.md, puis
git commit -am "v0.1.1" && git push
```

À chaque push sur `main`, GitHub Actions construit l'APK. Une release `vX.Y.Z` (avec `osound-vX.Y.Z.apk` et les notes du CHANGELOG) n'est publiée que si cette version n'a pas encore de release : sans changement de version, l'APK reste disponible comme artefact du build, sans créer de nouvelle release. Le numéro de build Android (`versionCode`) est le numéro du run GitHub Actions, donc toujours croissant.

## Architecture

```
lib/
├── main.dart                         Initialisation (Hive, session audio, cache, source, AudioService)
├── app.dart                          MaterialApp + thème
├── core/
│   ├── constants.dart                Interrupteurs (cache disque, offload audio, debounce…)
│   ├── errors.dart                   Erreurs typées + messages utilisateur en français
│   └── theme.dart                    Thème sombre (OLED)
├── data/
│   ├── models/track.dart             Modèle Track (+ conversion MediaItem / Map Hive)
│   ├── sources/
│   │   ├── music_source.dart         ★ Interface de la source audio (point de découplage)
│   │   └── innertube/
│   │       ├── innertube_client.dart     HTTP (Dio) : timeouts, retries, parsing en isolate
│   │       ├── innertube_parser.dart     Parseurs JSON robustes (recherche récursive)
│   │       └── innertube_music_source.dart  Recherche, radio, résolution du flux + replis
│   ├── repositories/library_repository.dart  Favoris, récents, playlists (Hive CE)
│   └── cache/audio_cache.dart        Cache disque des pistes écoutées (LRU 512 Mo)
├── audio/osound_audio_handler.dart   ★ BaseAudioHandler : file, shuffle/repeat, OS, erreurs
├── providers/                        Riverpod (état lecteur, bibliothèque, cycle de vie)
└── ui/
    ├── shell/app_shell.dart          Onglets + Navigators imbriqués + mini-lecteur persistant
    ├── home/home_screen.dart         Accueil : récents, recommandations
    ├── search/search_screen.dart     Recherche (debounce)
    ├── library/library_screen.dart   Favoris, playlists
    ├── player/                       Now Playing, mini-lecteur, contrôles, file d'attente
    └── widgets/                      Pochette (cache), ligne de piste, états async
```

**Flux de lecture** : l'UI appelle `PlayerController` (provider) → `OsoundAudioHandler` → (fichier en cache disque ? sinon `MusicSource.resolveStream`) → `just_audio`. L'état remonte vers l'OS (écran de verrouillage, Bluetooth) et vers l'UI via les streams `playbackState` / `mediaItem` / `queue` d'audio_service, exposés par des providers Riverpod.

---

## Choix batterie et performance

| Choix | Effet |
|---|---|
| Cache disque des pistes écoutées (désactivé pour l'instant, voir `kEnableAudioDiskCache`) | Réécoute sans réseau : la radio reste éteinte |
| Résolution d'URL à la demande + préchargement de la seule piste suivante | Pas de rafale de requêtes au lancement d'une playlist |
| Tampon ExoPlayer 60 à 180 s | Le réseau travaille par rafales puis se rendort |
| Audio offload Android (DSP) | Décodage hors CPU écran éteint (désactivable dans `constants.dart`) |
| AAC/MP4 préféré | Décodage matériel quasi universel, compatible iOS |
| `androidStopForegroundOnPause` | En pause, plus de service de premier plan ni de wake-lock |
| Position de lecture en `autoDispose` + coupée en arrière-plan | Aucun timer Dart quand l'UI n'est pas visible |
| `select` Riverpod + petits `ConsumerWidget` | Seule la barre de progression se reconstruit pendant la lecture |
| Parsing JSON dans un isolate | Pas d'à-coups dans l'UI pendant la recherche |
| Images décodées à la taille d'affichage (`memCacheWidth`) | Moins de RAM et de GPU |
| Pas de flou plein écran (`BackdropFilter`) | Dégradé animé à la place, bien moins coûteux |
| Thème sombre quasi noir | Pixels éteints sur écran OLED |
| Retry automatique Riverpod désactivé | Pas de requêtes en boucle hors ligne |

---

## Vie privée

- Aucun SDK d'analytics, de crash reporting ou de publicité.
- Permission `AD_ID` explicitement retirée du manifeste.
- Favoris, historique et playlists restent sur l'appareil (Hive), `allowBackup=false`.
- Seules requêtes réseau : la source musicale et les pochettes.

---

## Ce qui a été vérifié

- `flutter analyze` : aucun problème.
- `flutter test` : 6 tests des parseurs InnerTube et du modèle passent (sur des réponses JSON synthétiques reproduisant la structure réelle).
- Versions des dépendances résolues avec `flutter pub get`.

Pas encore vérifié : build APK/iOS, appels InnerTube réels, lecture sur appareil. À faire en priorité avec `flutter run` sur un vrai téléphone.

## Pistes pour la suite

- Paroles synchronisées via [LRCLIB](https://lrclib.net) (API libre et gratuite, format LRC).
- Réactiver le cache audio avec un téléchargement par morceaux (Range) en arrière-plan.
- Écran de réglages : taille du cache, offload audio, qualité.
- Téléchargement hors ligne explicite (playlist entière).
- Une 2e implémentation de `MusicSource` pour ne plus dépendre de YouTube.
- Licence : à choisir (GPL-3.0 conseillée pour une app de ce type).
