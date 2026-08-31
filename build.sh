#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

APP_NAME="Grid Overlay"
BIN_NAME="GridOverlay"
BUNDLE="build/${APP_NAME}.app"
MACOS_MIN="11.0"

rm -rf build
mkdir -p "${BUNDLE}/Contents/MacOS"
mkdir -p "${BUNDLE}/Contents/Resources"

echo "Kompiliere ..."

build_slice() {
    local arch="$1" out="$2"
    swiftc -O \
        -target "${arch}-apple-macosx${MACOS_MIN}" \
        -o "${out}" \
        Sources/main.swift \
        -framework Cocoa
}

OUT="${BUNDLE}/Contents/MacOS/${BIN_NAME}"

# Universelles Binary (arm64 + x86_64) versuchen, sonst nur die Host-Architektur
if build_slice arm64 build/gridoverlay-arm64 2>/dev/null \
   && build_slice x86_64 build/gridoverlay-x86_64 2>/dev/null; then
    lipo -create build/gridoverlay-arm64 build/gridoverlay-x86_64 -output "${OUT}"
    rm -f build/gridoverlay-arm64 build/gridoverlay-x86_64
    echo "  -> universal (arm64 + x86_64)"
else
    build_slice "$(uname -m)" "${OUT}"
    echo "  -> nur $(uname -m)"
fi

cp Info.plist "${BUNDLE}/Contents/Info.plist"

# Erweiterte Attribute entfernen (z. B. von iCloud-/Drive-Sync im Documents-Ordner),
# sonst schlägt codesign mit "resource fork ... not allowed" fehl.
xattr -cr "${BUNDLE}" 2>/dev/null || true

# Ad-hoc-Signatur, damit die App auf anderen Macs nicht als "beschädigt" gilt
codesign --force --sign - --identifier de.poenisch.gridoverlay "${BUNDLE}" || true

echo "Fertig: ${BUNDLE}"
echo "Starten mit:  open \"${BUNDLE}\""
