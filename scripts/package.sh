#!/usr/bin/env bash
# Copies the files of the Typst package into TARGET/<name>/<version>.
#
#   scripts/package.sh @local      install as @local/<name>:<version>
#   scripts/package.sh @preview    install as @preview/<name>:<version> (for testing
#                                  the template before it is published)
#   scripts/package.sh PATH        copy to PATH, e.g. ../packages/packages/preview
#                                  (your fork of typst/packages)
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

read_toml() { sed -n "s/^$1 *= *\"\(.*\)\"/\1/p" typst.toml | head -n 1; }
NAME="$(read_toml name)"
VERSION="$(read_toml version)"

# Files that belong to the published package
FILES=(src template typst.toml LICENSE README.md thumbnail.png)

if [[ "${OSTYPE:-}" == darwin* ]]; then
  DATA_DIR="$HOME/Library/Application Support"
elif [[ "${OSTYPE:-}" == msys* || "${OSTYPE:-}" == cygwin* ]]; then
  DATA_DIR="$APPDATA"
else
  DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
fi

TARGET="${1:?usage: scripts/package.sh @local|@preview|PATH}"
case "$TARGET" in
  @local)   TARGET="$DATA_DIR/typst/packages/local" ;;
  @preview) TARGET="$DATA_DIR/typst/packages/preview" ;;
esac

DEST="$TARGET/$NAME/$VERSION"
rm -rf "$DEST"
mkdir -p "$DEST"
cp -r "${FILES[@]}" "$DEST/"
echo "Packaged $NAME $VERSION into $DEST"
