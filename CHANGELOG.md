# Journal des versions

Format : `MAJEUR.RÉGULIER.MINEUR`
- **Majeure** (`1.0.0`) : grosse refonte ou changement qui casse l'existant.
- **Régulière** (`0.1.0`) : nouvelles fonctionnalités.
- **Mineure** (`0.0.1`) : correctifs et petits ajustements.

Pour changer de version : `./tool/version.sh majeure|reguliere|mineure`.
Chaque version poussée sur `main` donne une release `vX.Y.Z` avec l'APK.

## [0.1.0] - 2026-12-02

- Première version : accueil, recherche, bibliothèque, playlists, lecteur plein écran, mini-lecteur, lecture en arrière-plan.
- Source audio InnerTube avec 5 stratégies de résolution du flux et vérification de chaque URL avant lecture (correctif du chargement infini, encore à valider sur appareil).
