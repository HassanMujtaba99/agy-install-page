#!/usr/bin/env bash
# Installs the Antigravity 2.0 desktop app on Linux for the current user (no sudo).
# Downloads Google's official tarball from storage.googleapis.com.
# Unofficial helper script made for an event; not affiliated with Google.
set -euo pipefail

VERSION="2.37.0-6712985268387840"
DEST="$HOME/.local/share/antigravity-app"
BIN="$HOME/.local/bin/antigravity-app"

[ "$(uname -s)" = "Linux" ] || { echo "This script is for Linux only. Use the download page instead."; exit 1; }

case "$(uname -m)" in
  x86_64|amd64) PLAT="linux-x64" ;;
  aarch64|arm64) PLAT="linux-arm" ;;
  *) echo "Sorry, this CPU type ($(uname -m)) isn't supported. Ask a helper."; exit 1 ;;
esac

# Antigravity needs glibc 2.28 or newer.
if command -v ldd >/dev/null 2>&1; then
  if ldd --version 2>&1 | head -1 | grep -qi musl; then
    echo "Your system uses musl libc (e.g. Alpine). Antigravity needs glibc 2.28+. Ask a helper."; exit 1
  fi
  GLIBC="$(ldd --version 2>&1 | head -1 | grep -oE '[0-9]+\.[0-9]+' | tail -1 || true)"
  if [ -n "$GLIBC" ]; then
    MAJ="${GLIBC%%.*}"; MIN="${GLIBC#*.}"
    if [ "$MAJ" -lt 2 ] || { [ "$MAJ" -eq 2 ] && [ "$MIN" -lt 28 ]; }; then
      echo "Your system has glibc $GLIBC; Antigravity needs 2.28 or newer (Ubuntu 20+, Debian 10+, Fedora 36+, RHEL 8+)."; exit 1
    fi
  fi
fi

URL="${AG_URL:-https://storage.googleapis.com/antigravity-public/antigravity-hub/$VERSION/$PLAT/Antigravity.tar.gz}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading Antigravity ($PLAT, about 200 MB)..."
curl -fL --progress-bar --retry 3 "$URL" -o "$TMP/antigravity.tar.gz"

echo "Installing to $DEST ..."
mkdir -p "$TMP/app"
tar -xzf "$TMP/antigravity.tar.gz" -C "$TMP/app" --strip-components=1
[ -x "$TMP/app/antigravity" ] || { echo "The download didn't contain the expected program. Ask a helper."; exit 1; }
mkdir -p "$(dirname "$DEST")" "$(dirname "$BIN")"
rm -rf "$DEST"
mv "$TMP/app" "$DEST"
ln -sf "$DEST/antigravity" "$BIN"

# App menu entry
ICON="$(find "$DEST" -maxdepth 4 -iname '*.png' \( -iname '*antigravity*' -o -iname '*icon*' -o -iname 'code.png' \) 2>/dev/null | head -1 || true)"
mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/antigravity-app.desktop" <<EOF
[Desktop Entry]
Name=Antigravity
Comment=Antigravity 2.0
Exec="$DEST/antigravity" %U
Icon=${ICON:-utilities-terminal}
Terminal=false
Type=Application
Categories=Development;
EOF
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true

echo ""
echo "Done! Open \"Antigravity\" from your app menu, or run: $BIN"
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "(Tip: $HOME/.local/bin isn't on your PATH, so use the full path above or the app menu.)" ;; esac
echo "Then sign in with your personal Google account."
