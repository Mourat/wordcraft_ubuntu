#!/usr/bin/env bash
# Packages the fork as its own program, beside the official WordCraft:
#
#   $DIST/wordcraft-fork-<version>-linux-<arch>.deb
#   $DIST/wordcraft-fork-<version>-linux-<arch>.tar.gz
#
# Run from the root of an upstream WordCraft checkout with the fork's patches applied. Upstream's
# packaging/linux/package.sh builds and stages the files; this script renames everything the
# official package also installs (package, commands, desktop entry, icons, MIME file), so dpkg
# installs both side by side and ArtCraft Launcher doesn't take the fork for WordCraft.
#
# Needs what upstream's package.sh needs, plus nfpm.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. packaging/env.sh

UP_ID=ai.storyteller.wordcraft
ID=ai.storyteller.wordcraft-fork
NAME=wordcraft-fork
ARCH="$(uname -m)"
case "$ARCH" in
  x86_64) DEB_ARCH=amd64 ;;
  aarch64 | arm64) ARCH=aarch64; DEB_ARCH=arm64 ;;
  *) echo "unsupported architecture $ARCH" >&2; exit 2 ;;
esac
BASENAME="$NAME-$VERSION-linux-$ARCH"

# Build and stage with upstream's script, without its packages ("none" matches no format).
packaging/linux/package.sh --formats none

STAGE="$CARGO_TARGET_DIR/linux-package/root"
WORK="$CARGO_TARGET_DIR/fork-package"
FORK="$WORK/root"
rm -rf "$WORK"
mkdir -p "$WORK"
cp -R "$STAGE" "$FORK"
U="$FORK/usr"

# Commands.
mv "$U/bin/wordcraft" "$U/bin/$NAME"
mv "$U/bin/wordcraft-cli" "$U/bin/$NAME-cli"

# Menu entry: its own name, command, icon and window class (the app's window id, patch 0004).
sed -e "s|^Name=WordCraft$|Name=WordCraft (fork)\nName[ru]=WordCraft (форк)|" \
    -e "s#^Exec=wordcraft\([[:space:]]\|$\)#Exec=$NAME\1#" \
    -e "s|^TryExec=wordcraft$|TryExec=$NAME|" \
    -e "s|^Icon=$UP_ID$|Icon=$ID|" \
    -e "s|^StartupWMClass=.*|StartupWMClass=$ID|" \
    "$U/share/applications/$UP_ID.desktop" >"$U/share/applications/$ID.desktop"
rm "$U/share/applications/$UP_ID.desktop"
grep -q "^Exec=$NAME " "$U/share/applications/$ID.desktop" || { echo "error: desktop entry Exec was not renamed" >&2; exit 1; }
grep -q "^StartupWMClass=$ID$" "$U/share/applications/$ID.desktop" || { echo "error: desktop entry WM class was not renamed" >&2; exit 1; }

# Icons, MIME file and docs under the fork's names. The software-centre metadata is left out, so
# software centres don't list the fork as WordCraft.
find "$U/share/icons" -name "$UP_ID.*" | while read -r f; do mv "$f" "${f/$UP_ID./$ID.}"; done
[[ -f "$U/share/mime/packages/$UP_ID.xml" ]] && mv "$U/share/mime/packages/$UP_ID.xml" "$U/share/mime/packages/$ID.xml"
rm -rf "$U/share/metainfo"
mv "$U/share/doc/wordcraft" "$U/share/doc/$NAME"
cp "$HERE/../README.md" "$U/share/doc/$NAME/FORK-README.md"

# Nothing may keep an official file name, or dpkg would refuse to install beside the official package.
if find "$FORK" -name "*$UP_ID.*" -o -path "*/bin/wordcraft" -o -path "*/bin/wordcraft-cli" -o -path "*/doc/wordcraft" | grep .; then
  echo "error: files above would clash with the official WordCraft package" >&2
  exit 1
fi

# ---- .tar.gz: the usr/ tree ----------------------------------------------------------------------
mkdir -p "$WORK/tar"
cp -R "$U" "$WORK/tar/$BASENAME"
tar -C "$WORK/tar" -czf "$DIST/$BASENAME.tar.gz" "$BASENAME"
echo "wrote $DIST/$BASENAME.tar.gz"

# ---- .deb ---------------------------------------------------------------------------------------
command -v nfpm >/dev/null || { echo "error: nfpm not found" >&2; exit 1; }
# nfpm doesn't expand environment variables in `contents[].src`. It runs from the upstream root, where
# the postinst script (packaging/linux/postinst.sh) is.
sed -e "s|@STAGE@|$FORK|g" "$HERE/nfpm.yaml" >"$WORK/nfpm.yaml"
VERSION="$VERSION" NFPM_ARCH="$DEB_ARCH" WORDCRAFT_MAINTAINER="${WORDCRAFT_MAINTAINER:-WordCraft fork <noreply@github.com>}" \
  nfpm package -f "$WORK/nfpm.yaml" -p deb -t "$DIST/$BASENAME.deb"
echo "wrote $DIST/$BASENAME.deb"

"$U/bin/$NAME-cli" --version
ls -lh "$DIST"
