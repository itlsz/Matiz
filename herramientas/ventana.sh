#!/bin/bash
# Crea la portada animada y el ecualizador del README, para computadora y celular, en docs/es y docs/en.
# Necesita ffmpeg y las apps de la muestra instaladas.
set -euo pipefail
cd "$(dirname "$0")/.."
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
destino="$(uname -m)-apple-macos14.4"

anima() {  # une los cuadros de $1 en el GIF $2
  ffmpeg -v error -y -framerate 20 -i "$1/%04d.png" -vf "split[a][b];[a]palettegen=max_colors=200[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" "$1.gif"
  # Solo el primer cuadro pinta las esquinas: basta con que su verde sea transparente. Así el archivo pesa poco.
  python3 - "$1.gif" "$2" <<'FIN'
import sys
d = bytearray(open(sys.argv[1], "rb").read()); n = 2 << (d[10] & 7); p = [d[13+3*i:16+3*i] for i in range(n)]
verde = min(range(n), key=lambda i: p[i][0]**2 + (255-p[i][1])**2 + p[i][2]**2); g = d.index(b"\x21\xf9\x04", 13 + 3*n)
d[g+3] = d[g+3] & 0xe2 | 5; d[g+6] = verde; open(sys.argv[2], "wb").write(d)
FIN
}
crea() {  # todo lo de un idioma
  mkdir -p "$t/$1" "docs/$1"
  IDIOMA=$1 TONO=1 FOTO="$t/$1/abierta.png" "$t/matiz"
  IDIOMA=$1 "$t/ventana" "$t/$1"
  cp "$t/$1"/ecualizador*.png "docs/$1/"
  anima "$t/$1/portada" "docs/$1/portada.gif" & local a=$!
  anima "$t/$1/portada-celular" "docs/$1/portada-celular.gif" & local b=$!
  wait $a; wait $b
}

cp herramientas/ventana.swift "$t/main.swift"
swiftc -target "$destino" -module-name matiz -o "$t/matiz" Fuentes/*.swift & a=$!
swiftc -O -target "$destino" -o "$t/ventana" "$t/main.swift" $(ls Fuentes/*.swift | grep -v main.swift) & b=$!
wait $a; wait $b
crea es & a=$!; crea en & b=$!
wait $a; wait $b
