#!/bin/zsh
# Compila Matiz.app para Apple Silicon e Intel. Uso: ./construir.sh [dmg]
set -euo pipefail
cd "${0:A:h}"
SAL=construido; APP=$SAL/Matiz.app; TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
for a in arm64 x86_64; do swiftc -O -target $a-apple-macos14.4 Fuentes/main.swift -o "$TMP/$a" & done
wait
lipo -create "$TMP/arm64" "$TMP/x86_64" -o "$APP/Contents/MacOS/matiz"
cp Recursos/Info.plist "$APP/Contents/Info.plist"
cp -R Recursos/es.lproj Recursos/en.lproj "$APP/Contents/Resources/"
cp Recursos/icono.icns "$APP/Contents/Resources/icono.icns"
codesign --force --sign "${FIRMA:--}" "$APP"
echo "Listo: $APP"
if [[ "${1:-}" == dmg ]]; then
  mkdir "$TMP/dmg"; cp -R "$APP" "$TMP/dmg/"; ln -s /Applications "$TMP/dmg/Applications"
  hdiutil create -quiet -ov -volname Matiz -srcfolder "$TMP/dmg" -format UDZO "$SAL/Matiz.dmg"
  echo "Listo: $SAL/Matiz.dmg"
fi
