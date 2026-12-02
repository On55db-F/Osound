# Journal des versions

Format : `MAJEUR.RÉGULIER.MINEUR`
- **Majeure** (`1.0.0`) : grosse refonte ou changement qui casse l'existant.
- **Régulière** (`0.1.0`) : nouvelles fonctionnalités.
- **Mineure** (`0.0.1`) : correctifs et petits ajustements.

Pour changer de version : `./tool/version.sh majeure|reguliere|mineure`.
Chaque version poussée sur `main` donne une release `vX.Y.Z` avec l'APK.

## [0.1.1] - 2026-12-02

- Lecture : Osound télécharge maintenant l'audio lui-même, par morceaux de 512 Ko, au lieu de laisser le lecteur natif ouvrir une seule longue requête que YouTube bride ou coupe (cause probable du chargement infini).
- Lecture : si un titre reste bloqué 15 s sans recevoir de données, Osound passe à une autre méthode (jusqu'à 3 essais par titre, le dernier en lecture directe) puis affiche une erreur au lieu de charger à l'infini.
- Diagnostic : l'écran « En lecture » affiche l'étape en cours pendant le chargement ; le bouton 🐞 et le bouton « Détails » des erreurs ouvrent le journal complet, copiable. Il reste en mémoire sur le téléphone, rien n'est envoyé.
- Android : décodage audio sur le DSP (« audio offload ») désactivé pour écarter une autre cause possible de blocage.

## [0.1.0] - 2026-12-02

- Première version : accueil, recherche, bibliothèque, playlists, lecteur plein écran, mini-lecteur, lecture en arrière-plan.
- Source audio InnerTube avec 5 stratégies de résolution du flux et vérification de chaque URL avant lecture (correctif du chargement infini, encore à valider sur appareil).
