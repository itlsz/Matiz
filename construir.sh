#!/bin/zsh
# Compila Matiz.app para Apple Silicon e Intel. Uso: ./construir.sh [dmg]
# FIRMA="Developer ID Application: …" firma para distribuir. NOTARIA=perfil también notariza el instalador
# (el perfil se crea una vez con: xcrun notarytool store-credentials perfil).
set -euo pipefail
cd "${0:A:h}"
SAL=construido; APP=$SAL/Matiz.app; TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
partes=(); for a in arm64 x86_64; do swiftc -O -whole-module-optimization -module-name matiz -target $a-apple-macos14.4 Fuentes/*.swift -o "$TMP/$a" & partes+=($!); done
for p in $partes; do wait $p; done   # los dos a la vez; si uno falla, se detiene
lipo -create "$TMP/arm64" "$TMP/x86_64" -o "$APP/Contents/MacOS/matiz"
cp Recursos/Info.plist "$APP/Contents/Info.plist"
cp -R Recursos/es.lproj Recursos/en.lproj "$APP/Contents/Resources/"
cp Recursos/icono.icns "$APP/Contents/Resources/icono.icns"
if [[ -n "${FIRMA:-}" ]]; then codesign --force --options runtime --timestamp --entitlements Recursos/Matiz.entitlements --sign "$FIRMA" "$APP"
else codesign --force --sign - "$APP"; fi
echo "Listo: $APP"
if [[ "${1:-}" == dmg ]]; then
  mkdir "$TMP/dmg"; cp -R "$APP" "$TMP/dmg/"; ln -s /Applications "$TMP/dmg/Applications"
  hdiutil create -quiet -ov -volname Matiz -srcfolder "$TMP/dmg" -format UDZO "$SAL/Matiz.dmg"
  if [[ -n "${FIRMA:-}" ]]; then codesign --force --timestamp --sign "$FIRMA" "$SAL/Matiz.dmg"; fi
  if [[ -n "${NOTARIA:-}" ]]; then xcrun notarytool submit "$SAL/Matiz.dmg" --keychain-profile "$NOTARIA" --wait; xcrun stapler staple "$SAL/Matiz.dmg"; fi
  echo "Listo: $SAL/Matiz.dmg"
fi
