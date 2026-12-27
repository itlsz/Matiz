#!/bin/zsh
# Comprueba las reglas de Matiz, sin tocar el audio. Uso: ./probar.sh
set -euo pipefail
cd "${0:A:h}"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
swiftc Fuentes/Reglas.swift Pruebas/main.swift -o "$TMP/pruebas"
"$TMP/pruebas"
