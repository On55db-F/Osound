#!/usr/bin/env bash
# =============================================================================
# Osound versioning (MAJOR.MINOR.PATCH, semver style).
#
#   ./tool/version.sh            prints the current version
#   ./tool/version.sh major      1.4.2 -> 2.0.0  (big overhaul, breaking change)
#   ./tool/version.sh minor      1.4.2 -> 1.5.0  (new features)
#   ./tool/version.sh patch      1.4.2 -> 1.4.3  (fixes, small tweaks)
#
# French aliases also work: majeure, reguliere, mineure.
#
# The version lives in pubspec.yaml (the `version:` line). The script updates
# it (and lib/core/app_version.dart, shown in the app) and adds an empty section at the top of CHANGELOG.md, to fill in before
# pushing. On each push to main, GitHub Actions builds the APK; a vX.Y.Z
# release is only published if that version has no release yet.
# =============================================================================
set -euo pipefail
cd "$(dirname "$0")/.."

current=$(sed -n 's/^version:[[:space:]]*\([0-9]*\.[0-9]*\.[0-9]*\).*/\1/p' pubspec.yaml)
if [[ -z "$current" ]]; then
  echo "Could not read the version from pubspec.yaml" >&2
  exit 1
fi

if [[ $# -eq 0 ]]; then
  echo "$current"
  exit 0
fi

IFS=. read -r major minor patch <<<"$current"
case "$1" in
  major|majeure)                major=$((major + 1)); minor=0; patch=0 ;;
  minor|reguliere|régulière)    minor=$((minor + 1)); patch=0 ;;
  patch|mineure|mineur)         patch=$((patch + 1)) ;;
  *)
    echo "Usage: $0 [major|minor|patch]" >&2
    exit 1
    ;;
esac
next="$major.$minor.$patch"

# The build number (after "+") is supplied by GitHub Actions at build time.
sed -i.bak "s/^version:.*/version: $next+1/" pubspec.yaml && rm -f pubspec.yaml.bak
# Version shown in the app (Settings screen).
sed -i.bak "s/^const kAppVersion = .*/const kAppVersion = '$next';/" lib/core/app_version.dart \
  && rm -f lib/core/app_version.dart.bak

today=$(date +%Y-%m-%d)
if [[ -f CHANGELOG.md ]]; then
  awk -v entry="## [$next] - $today\n\n- \n" '
    !done && /^## \[/ { print entry; done = 1 }
    { print }
    END { if (!done) print "\n" entry }
  ' CHANGELOG.md > CHANGELOG.md.tmp && mv CHANGELOG.md.tmp CHANGELOG.md
fi

echo "$current -> $next"
echo "Describe the changes in CHANGELOG.md, then commit and push (on dev, then a PR dev -> test, then test -> main)."
