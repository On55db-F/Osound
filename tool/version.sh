#!/usr/bin/env bash
# =============================================================================
# Versionnage d'Osound (MAJEUR.RÉGULIER.MINEUR, style « semver »).
#
#   ./tool/version.sh               affiche la version actuelle
#   ./tool/version.sh majeure       1.4.2 -> 2.0.0  (grosse refonte, rupture)
#   ./tool/version.sh reguliere     1.4.2 -> 1.5.0  (nouvelles fonctionnalités)
#   ./tool/version.sh mineure       1.4.2 -> 1.4.3  (correctifs, petits ajustements)
#
# La version vit dans pubspec.yaml (ligne `version:`). Le script la met à jour
# et ajoute une section vide en tête de CHANGELOG.md, à remplir avant de pousser.
# À chaque push sur main, GitHub Actions construit l'APK ; une release vX.Y.Z
# n'est publiée que si cette version n'a pas encore de release.
# =============================================================================
set -euo pipefail
cd "$(dirname "$0")/.."

current=$(sed -n 's/^version:[[:space:]]*\([0-9]*\.[0-9]*\.[0-9]*\).*/\1/p' pubspec.yaml)
if [[ -z "$current" ]]; then
  echo "Impossible de lire la version dans pubspec.yaml" >&2
  exit 1
fi

if [[ $# -eq 0 ]]; then
  echo "$current"
  exit 0
fi

IFS=. read -r major minor patch <<<"$current"
case "$1" in
  majeure|major)               major=$((major + 1)); minor=0; patch=0 ;;
  reguliere|régulière|minor)   minor=$((minor + 1)); patch=0 ;;
  mineure|mineur|patch)        patch=$((patch + 1)) ;;
  *)
    echo "Usage : $0 [majeure|reguliere|mineure]" >&2
    exit 1
    ;;
esac
next="$major.$minor.$patch"

# Le numéro après « + » (build) est fourni par GitHub Actions au moment du build.
sed -i.bak "s/^version:.*/version: $next+1/" pubspec.yaml && rm -f pubspec.yaml.bak

today=$(date +%Y-%m-%d)
if [[ -f CHANGELOG.md ]]; then
  awk -v entry="## [$next] - $today\n\n- \n" '
    !done && /^## \[/ { print entry; done = 1 }
    { print }
    END { if (!done) print "\n" entry }
  ' CHANGELOG.md > CHANGELOG.md.tmp && mv CHANGELOG.md.tmp CHANGELOG.md
fi

echo "$current -> $next"
echo "Pense à décrire les changements dans CHANGELOG.md, puis : git commit -am \"v$next\" && git push"
