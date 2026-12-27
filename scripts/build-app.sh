#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

MODE="debug"
VERSION="1.0.0"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --release)
      MODE="release"
      shift
      ;;
    --universal)
      MODE="universal"
      shift
      ;;
    --version)
      VERSION="${2:?Missing version value}"
      shift 2
      ;;
    *)
      echo "Unknown option: $1" >&2
      echo "Usage: $0 [--release | --universal] [--version X.Y.Z]" >&2
      exit 1
      ;;
  esac
done

APP_DIR="$ROOT_DIR/build/CleanupMac.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

if [[ "$MODE" == "universal" ]]; then
  echo "==> Building CleanupMac (Universal Release: arm64 + x86_64)..."
  STAGE_ARM="$ROOT_DIR/build/CleanupMac-arm64"
  STAGE_X86="$ROOT_DIR/build/CleanupMac-x86_64"
  rm -f "$STAGE_ARM" "$STAGE_X86"

  swift build -c release --arch arm64
  ARM_BIN="$(swift build -c release --arch arm64 --show-bin-path)/CleanupMac"
  cp "$ARM_BIN" "$STAGE_ARM"

  swift build -c release --arch x86_64
  X86_BIN="$(swift build -c release --arch x86_64 --show-bin-path)/CleanupMac"
  cp "$X86_BIN" "$STAGE_X86"

  echo "==> Combining arm64 + x86_64 into Universal Binary via lipo..."
  lipo -create "$STAGE_ARM" "$STAGE_X86" -output "$MACOS_DIR/CleanupMac"
  rm -f "$STAGE_ARM" "$STAGE_X86"
  lipo -info "$MACOS_DIR/CleanupMac"
else
  echo "==> Building CleanupMac ($MODE)..."
  swift build -c "$MODE"
  BIN_PATH="$(swift build -c "$MODE" --show-bin-path)/CleanupMac"
  cp "$BIN_PATH" "$MACOS_DIR/CleanupMac"
fi

chmod +x "$MACOS_DIR/CleanupMac"

if [[ -f "$ROOT_DIR/assets/AppIcon.icns" ]]; then
  cp "$ROOT_DIR/assets/AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"
fi
if [[ -f "$ROOT_DIR/assets/AppLogo.png" ]]; then
  cp "$ROOT_DIR/assets/AppLogo.png" "$RESOURCES_DIR/AppLogo.png"
fi

cat > "$CONTENTS_DIR/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleExecutable</key>
  <string>CleanupMac</string>
  <key>CFBundleIdentifier</key>
  <string>com.cleanupmac.app</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>CleanupMac</string>
  <key>CFBundleDisplayName</key>
  <string>CleanupMac</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>${VERSION}</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>LSMinimumSystemVersion</key>
  <string>13.0</string>
  <key>LSUIElement</key>
  <false/>
  <key>NSHighResolutionCapable</key>
  <true/>
  <key>NSSupportsAutomaticGraphicsSwitching</key>
  <true/>
  <key>NSPrincipalClass</key>
  <string>NSApplication</string>
</dict>
</plist>
PLIST

echo "==> Ad-hoc signing $APP_DIR..."
codesign --force --deep --sign - "$APP_DIR"
codesign --verify --deep --strict "$APP_DIR"

echo "==> Built successfully: $APP_DIR"

if [[ "$MODE" == "universal" ]]; then
  DIST_DIR="$ROOT_DIR/dist"
  mkdir -p "$DIST_DIR"

  ZIP_PATH="$DIST_DIR/CleanupMac-v${VERSION}-universal.zip"
  DMG_PATH="$DIST_DIR/CleanupMac-v${VERSION}-universal.dmg"
  DMG_STAGE="$ROOT_DIR/build/dmg-stage"

  echo "==> Creating ZIP archive: $ZIP_PATH"
  rm -f "$ZIP_PATH"
  ditto -c -k --sequesterRsrc --keepParent "$APP_DIR" "$ZIP_PATH"

  echo "==> Creating DMG installer: $DMG_PATH"
  rm -rf "$DMG_STAGE" "$DMG_PATH"
  mkdir -p "$DMG_STAGE"
  cp -R "$APP_DIR" "$DMG_STAGE/CleanupMac.app"
  ln -s /Applications "$DMG_STAGE/Applications"

  if [[ -f "$ROOT_DIR/assets/AppIcon.icns" ]]; then
    cp "$ROOT_DIR/assets/AppIcon.icns" "$DMG_STAGE/.VolumeIcon.icns"
  fi

  DMG_RW="$ROOT_DIR/build/CleanupMac-rw.dmg"
  rm -f "$DMG_RW"
  hdiutil create \
    -volname "CleanupMac ${VERSION}" \
    -srcfolder "$DMG_STAGE" \
    -ov \
    -format UDRW \
    "$DMG_RW"

  if [[ -f "$ROOT_DIR/assets/AppIcon.icns" ]] && command -v SetFile >/dev/null 2>&1; then
    MOUNT_DIR="$(mktemp -d /tmp/cleanupmac-dmg-XXXXXX)"
    hdiutil attach -readwrite -noverify -noautoopen -mountpoint "$MOUNT_DIR" "$DMG_RW" >/dev/null
    SetFile -c icnC "$MOUNT_DIR/.VolumeIcon.icns" || true
    SetFile -a C "$MOUNT_DIR" || true
    hdiutil detach "$MOUNT_DIR" >/dev/null || hdiutil detach -force "$MOUNT_DIR" >/dev/null
    rmdir "$MOUNT_DIR" || true
  fi

  hdiutil convert "$DMG_RW" -format UDZO -o "$DMG_PATH" >/dev/null
  rm -f "$DMG_RW" "$DMG_STAGE/.VolumeIcon.icns"
  rm -rf "$DMG_STAGE"

  echo "==> Generating SHA256SUMS.txt..."
  (
    cd "$DIST_DIR"
    shasum -a 256 "CleanupMac-v${VERSION}-universal.dmg" "CleanupMac-v${VERSION}-universal.zip" > SHA256SUMS.txt
  )

  echo "==> Release artifacts ready in $DIST_DIR:"
  ls -lh "$DIST_DIR"
fi
