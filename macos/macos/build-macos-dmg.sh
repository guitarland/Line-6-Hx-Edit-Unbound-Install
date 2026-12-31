#!/usr/bin/env bash
set -euo pipefail

# Build a native macOS .pkg and .dmg installer (HX-Edit-Unbound-Setup-<ver>-macOS.pkg / .dmg).
# Must be run on macOS (uses pkgbuild, productbuild, hdiutil, sips, iconutil).

if [ "$(uname -s)" != "Darwin" ]; then
  echo "build-macos-dmg.sh must run on macOS (Darwin)." >&2
  exit 1
fi

VERSION="${1:-1.2.0}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd -P)"
if [ -d "$SCRIPT_DIR/../src" ]; then
  REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"
else
  REPO_ROOT="$SCRIPT_DIR"
fi

OUT_DIR="$REPO_ROOT/dist"
mkdir -p "$OUT_DIR"

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

PKG_PAYLOAD="$WORK_DIR/pkg-root"
PKG_SCRIPTS="$WORK_DIR/pkg-scripts"
DMG_STAGE="$WORK_DIR/dmg-stage"
mkdir -p "$PKG_PAYLOAD" "$PKG_SCRIPTS" "$DMG_STAGE"

copy_tree_filtered() {
  local src="$1"
  local dst="$2"
  mkdir -p "$dst"
  (cd "$src" && tar --exclude='.git' --exclude='.venv' --exclude='build' --exclude='__pycache__' \
    --exclude='*.exe' --exclude='*.dll' --exclude='*.pdb' -cf - .) | (cd "$dst" && tar -xf -)
}

# Stage core files into pkg payload
for f in README.md README-MACOS.md HX-Edit-Unbound.png HX-Edit-Unbound.ico requirements-dev.txt requirements-train.txt; do
  [ -f "$REPO_ROOT/$f" ] && cp -f "$REPO_ROOT/$f" "$PKG_PAYLOAD/$f"
done
copy_tree_filtered "$REPO_ROOT/src" "$PKG_PAYLOAD/src"
copy_tree_filtered "$REPO_ROOT/macos" "$PKG_PAYLOAD/macos"
chmod +x "$PKG_PAYLOAD/macos/"*.sh "$PKG_PAYLOAD/macos/"*.command 2>/dev/null || true

mkdir -p "$PKG_PAYLOAD/docs"
for doc in HX-Edit-Unbound-Manual-macOS-EN.pdf HX-Edit-Unbound-Manual-macOS-FR.pdf HX-Edit-Unbound-Manual-EN.pdf HX-Edit-Unbound-Manual-FR.pdf FLOOR-SETUP.md; do
  if [ -f "$REPO_ROOT/docs/$doc" ]; then
    cp -f "$REPO_ROOT/docs/$doc" "$PKG_PAYLOAD/docs/$doc"
  elif [ -f "$REPO_ROOT/docs/guide/$doc" ]; then
    cp -f "$REPO_ROOT/docs/guide/$doc" "$PKG_PAYLOAD/docs/$doc"
  fi
done

PARENT_DIR="$(dirname "$REPO_ROOT")"
for repo in helix-lt-nam hx-unbound-floor; do
  if [ -d "$REPO_ROOT/$repo" ]; then
    copy_tree_filtered "$REPO_ROOT/$repo" "$PKG_PAYLOAD/$repo"
  elif [ -d "$PARENT_DIR/$repo" ]; then
    copy_tree_filtered "$PARENT_DIR/$repo" "$PKG_PAYLOAD/$repo"
  fi
done

# Postinstall script executed by macOS Installer.app inside .pkg
cat > "$PKG_SCRIPTS/postinstall" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

DEST="${2:-/Applications/HX Edit Unbound}"
if [ -f "$DEST/macos/setup-macos.sh" ]; then
  INSTALL_DIR="$DEST"
elif [ -f "$DEST/HX Edit Unbound/macos/setup-macos.sh" ]; then
  INSTALL_DIR="$DEST/HX Edit Unbound"
elif [ -f "/Applications/HX Edit Unbound/macos/setup-macos.sh" ]; then
  INSTALL_DIR="/Applications/HX Edit Unbound"
else
  exit 0
fi
APP_PARENT="$(dirname "$INSTALL_DIR")"

CONSOLE_USER="$(stat -f '%Su' /dev/console 2>/dev/null || echo '')"
if [ "$(id -u)" -eq 0 ] && [ -n "$CONSOLE_USER" ] && [ "$CONSOLE_USER" != "root" ] && [ "$CONSOLE_USER" != "loginwindow" ]; then
  chown -R "$CONSOLE_USER" "$INSTALL_DIR" 2>/dev/null || true
  su - "$CONSOLE_USER" -c "bash \"$INSTALL_DIR/macos/setup-macos.sh\" --silent --dir \"$INSTALL_DIR\" --app-dir \"$APP_PARENT\" --no-desktop --no-training --art no --key skip --no-launch" || true
else
  bash "$INSTALL_DIR/macos/setup-macos.sh" \
    --silent \
    --dir "$INSTALL_DIR" \
    --app-dir "$APP_PARENT" \
    --no-desktop \
    --no-training \
    --art no \
    --key skip \
    --no-launch || true
fi

exit 0
EOF
chmod +x "$PKG_SCRIPTS/postinstall"

COMPONENT_PKG="$WORK_DIR/component.pkg"
PKG_OUT="$OUT_DIR/HX-Edit-Unbound-Setup-${VERSION}-macOS.pkg"
DMG_OUT="$OUT_DIR/HX-Edit-Unbound-Setup-${VERSION}-macOS.dmg"

pkgbuild \
  --root "$WORK_DIR/pkg-root" \
  --scripts "$PKG_SCRIPTS" \
  --identifier "com.hxeditunbound.installer" \
  --version "$VERSION" \
  --install-location "/Applications/HX Edit Unbound" \
  "$COMPONENT_PKG"

cat > "$WORK_DIR/Distribution.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<installer-gui-script minSpecVersion="2">
  <title>HX Edit Unbound $VERSION</title>
  <options customize="never" allow-external-scripts="no"/>
  <domains enable_anywhere="false" enable_currentUserHome="true" enable_localSystem="true"/>
  <pkg-ref id="com.hxeditunbound.installer"/>
  <choices-outline>
    <line choice="default">
      <line choice="com.hxeditunbound.installer"/>
    </line>
  </choices-outline>
  <choice id="default"/>
  <choice id="com.hxeditunbound.installer" visible="false">
    <pkg-ref id="com.hxeditunbound.installer"/>
  </choice>
  <pkg-ref id="com.hxeditunbound.installer" version="$VERSION" onConclusion="none">component.pkg</pkg-ref>
</installer-gui-script>
EOF

productbuild \
  --distribution "$WORK_DIR/Distribution.xml" \
  --package-path "$WORK_DIR" \
  "$PKG_OUT"

# Populate DMG volume with GUI .pkg, interactive .command installer, uninstaller, and sources/manuals
cp -f "$PKG_OUT" "$DMG_STAGE/"
cp -f "$PKG_PAYLOAD/macos/Installer HX Edit Unbound.command" "$DMG_STAGE/"
cp -f "$PKG_PAYLOAD/macos/Desinstaller HX Edit Unbound.command" "$DMG_STAGE/"
copy_tree_filtered "$PKG_PAYLOAD" "$DMG_STAGE/HX Edit Unbound Files"
chmod +x "$DMG_STAGE/"*.command

rm -f "$DMG_OUT"
hdiutil create \
  -volname "HX Edit Unbound $VERSION" \
  -srcfolder "$DMG_STAGE" \
  -ov \
  -format UDZO \
  "$DMG_OUT"

echo "Built macOS PKG: $PKG_OUT"
echo "Built macOS DMG: $DMG_OUT"
