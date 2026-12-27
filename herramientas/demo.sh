#!/bin/bash
# Crea docs/demo.gif y docs/ecualizador.png (español), y docs/demo-en.gif y docs/equalizer.png (inglés). Necesita ffmpeg y las apps de la muestra instaladas.
set -euo pipefail
cd "$(dirname "$0")/.."
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
cp herramientas/demo.swift "$t/main.swift"
swiftc -O -target "$(uname -m)-apple-macos14.4" -o "$t/demo" "$t/main.swift" $(ls Fuentes/*.swift | grep -v main.swift)
crea() {
  mkdir "$t/$1"; IDIOMA=$1 "$t/demo" "$t/$1"
  ffmpeg -v error -y -framerate 20 -i "$t/$1/%04d.png" -vf "split[a][b];[a]palettegen=max_colors=200[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" "$t/$2"
  # Solo el primer cuadro pinta las esquinas: basta con que su verde sea transparente. Así el archivo pesa poco.
  python3 - "$t/$2" "docs/$2" <<'FIN'
import sys
d = bytearray(open(sys.argv[1], "rb").read()); n = 2 << (d[10] & 7); p = [d[13+3*i:16+3*i] for i in range(n)]
verde = min(range(n), key=lambda i: p[i][0]**2 + (255-p[i][1])**2 + p[i][2]**2); g = d.index(b"\x21\xf9\x04", 13 + 3*n)
d[g+3] = d[g+3] & 0xe2 | 5; d[g+6] = verde; open(sys.argv[2], "wb").write(d)
FIN
}
foto() { IDIOMA=$1 TONO=1 FOTO="$PWD/docs/$2" "$t/matiz"; }
swiftc -target "$(uname -m)-apple-macos14.4" -module-name matiz -o "$t/matiz" Fuentes/*.swift & c=$!
crea es demo.gif & a=$!; crea en demo-en.gif & b=$!; wait $a; wait $b; wait $c
foto es ecualizador.png & a=$!; foto en equalizer.png & b=$!; wait $a; wait $b
