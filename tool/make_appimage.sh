#!/usr/bin/env bash
# =============================================================================
# Packs the Linux build into an AppImage (one file, runs on most distros).
#
#   ./tool/make_appimage.sh 2.0.0 dist
#
# Needs: `flutter build linux --release` done first, libmpv installed on the
# build machine (libmpv-dev), and linuxdeploy + its AppImage plugin in PATH
# (the CI workflow downloads them).
#
# Layout inside the AppImage:
#   usr/lib/osound/   the Flutter bundle as built (osound, lib/, data/)
#   usr/lib/          libmpv and the libraries it needs (codecs…)
#   AppRun            linux/packaging/AppRun, starts usr/lib/osound/osound
#
# The bundled libraries find each other through their RPATH ($ORIGIN, set by
# linuxdeploy) and Osound opens libmpv by its full path: LD_LIBRARY_PATH is
# left alone. The desktop's own GTK, graphics and sound-server libraries,
# and the base system libraries they use, are not bundled: every Linux
# desktop has them, and the system's versions match its drivers and setup.
# =============================================================================
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=${1:?version}
OUT=${2:-dist}
BUNDLE=build/linux/x64/release/bundle
APPDIR=build/AppDir
ID=org.osound.osound

rm -rf "$APPDIR"
mkdir -p "$APPDIR/usr/lib/osound" "$OUT"
cp -r "$BUNDLE/." "$APPDIR/usr/lib/osound/"

# media_kit opens libmpv at run time (dlopen): linuxdeploy can't see it from
# the binaries, so it is named explicitly.
LIBMPV=$(ldconfig -p | awk '/libmpv\.so\.[0-9]/ { print $NF; exit }')
if [[ -z "$LIBMPV" ]]; then
  echo "libmpv not found (install libmpv-dev)" >&2
  exit 1
fi
echo "Bundling $LIBMPV"

exclude=()
for lib in 'libgtk-3*' 'libgdk-3*' 'libgdk_pixbuf*' 'libglib-2.0*' 'libgio-2.0*' \
  'libgobject-2.0*' 'libgmodule-2.0*' 'libgthread-2.0*' 'libpango*' 'libcairo*' \
  'libatk*' 'libatspi*' 'libepoxy*' 'libharfbuzz*' 'libfontconfig*' 'libfreetype*' \
  'libwayland*' 'libxkbcommon*' 'libX*' 'libxcb*' 'libGL*' 'libEGL*' 'libgbm*' \
  'libdrm*' 'libvulkan*' 'libva*' 'libvdpau*' 'libasound*' 'libpulse*' \
  'libpipewire*' 'libjack*' 'libdbus*' 'libsystemd*' 'libudev*' \
  'libmount*' 'libblkid*' 'libselinux*' 'libpcre*' 'libffi*' 'libuuid*' \
  'libapparmor*' 'libgcrypt*' 'libgpg-error*' 'libcap.*'; do
  exclude+=(--exclude-library "$lib")
done

export LINUXDEPLOY_OUTPUT_VERSION="$VERSION"
export APPIMAGE_EXTRACT_AND_RUN=1
linuxdeploy --appdir "$APPDIR" \
  --library "$LIBMPV" \
  --deploy-deps-only "$APPDIR/usr/lib/osound" \
  --deploy-deps-only "$APPDIR/usr/lib/osound/lib" \
  "${exclude[@]}" \
  --desktop-file "linux/packaging/$ID.desktop" \
  --icon-file "linux/packaging/$ID.png" \
  --custom-apprun linux/packaging/AppRun \
  --output appimage

mv Osound-"$VERSION"-x86_64.AppImage "$OUT/osound-v$VERSION-linux-x86_64.AppImage"
ls -l "$OUT"
