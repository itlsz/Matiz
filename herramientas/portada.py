#!/usr/bin/env python3
"""Dibuja las imágenes del README. Uso: python3 herramientas/portada.py"""
import math, pathlib, random
DOCS = pathlib.Path(__file__).resolve().parent.parent / "docs"
LETRA = "ui-rounded,'SF Pro Rounded',system-ui,-apple-system,'Segoe UI',Roboto,sans-serif"
TONOS = [(41, 224, 255), (92, 158, 255), (204, 107, 255), (255, 77, 184)]  # los colores del icono
FONDO = '<linearGradient id="f" x2="0" y2="1"><stop stop-color="#2a2468"/><stop offset="1" stop-color="#0d0d26"/></linearGradient>'

def tono(q):
    x = q * (len(TONOS) - 1); i = min(int(x), len(TONOS) - 2)
    return "#%02x%02x%02x" % tuple(round(a + (b - a) * (x - i)) for a, b in zip(TONOS[i], TONOS[i + 1]))

def portada(nombre, frase, detalle):
    N, W, H, w, paso = 44, 1200, 460, 15, 25.6
    barras = [(52 + i * paso, 16 + 330 * ((i + 1) / N) ** 2.1, tono(i / (N - 1))) for i in range(N)]
    def dibuja(color): return "".join(f'<rect x="{x:.1f}" y="{H-44-h:.1f}" width="{w}" height="{h:.1f}" rx="7.5" fill="{color or c}"/>' for x, h, c in barras)
    niveles = [100, 88, 95, 74, 90, 66, 82, 97, 78, 92, 70, 86, 100]   # hasta dónde llega el sonido, en %
    pasos = "".join(f"{100*k/(len(niveles)-1):.1f}%{{clip-path:inset(0 {100-n}% 0 0)}}" for k, n in enumerate(niveles))
    (DOCS / nombre).write_text(f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" role="img" aria-label="Matiz. {frase}">
<defs>{FONDO}</defs>
<style>text{{font-family:{LETRA};fill:#fff}}@media (prefers-reduced-motion:no-preference){{.s{{animation:s 5.2s ease-in-out infinite}}}}@keyframes s{{{pasos}}}</style>
<rect width="{W}" height="{H}" rx="36" fill="url(#f)"/>
<g opacity=".13">{dibuja("#fff")}</g>
<g class="s"><rect width="{W}" height="{H}" fill="none"/>{dibuja(None)}</g>
<text x="50" y="158" font-size="124" font-weight="800" letter-spacing="-4">Matiz</text>
<text x="56" y="216" font-size="38" font-weight="600">{frase}</text>
<text x="56" y="260" font-size="25" fill-opacity=".72" style="fill:#d5d3f5">{detalle}</text>
</svg>\n''')

def directo(nombre, tu, tu2, publico, publico2):
    random.seed(7); W, H = 1200, 340; N = 34; filas = []
    alto = [0.25 + 0.75 * abs(math.sin(i * 0.55) * math.cos(i * 0.21)) * random.uniform(.7, 1) for i in range(N)]
    for y, vivo in ((92, False), (248, True)):
        g = ""
        for i, a in enumerate(alto):
            h = 96 * a if vivo else 8; x = 540 + i * 18
            g += f'<rect class="{"v" if vivo else ""}" style="animation-delay:-{(i*37%23)/10}s" x="{x}" y="{y-h/2:.1f}" width="9" height="{h:.1f}" rx="4.5" fill="{tono(i/(N-1)) if vivo else "#fff"}" fill-opacity="{1 if vivo else .28}"/>'
        filas.append(g)
    (DOCS / nombre).write_text(f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" role="img" aria-label="{tu}: {tu2} {publico}: {publico2}">
<defs>{FONDO}</defs>
<style>text{{font-family:{LETRA};fill:#fff}}.v{{transform-box:fill-box;transform-origin:center}}@media (prefers-reduced-motion:no-preference){{.v{{animation:v 1.5s ease-in-out infinite alternate}}}}@keyframes v{{0%{{transform:scaleY(.35)}}45%{{transform:scaleY(1)}}70%{{transform:scaleY(.6)}}100%{{transform:scaleY(.92)}}}}</style>
<rect width="{W}" height="{H}" rx="36" fill="url(#f)"/><rect x="56" y="169" width="1088" height="2" fill="#fff" fill-opacity=".1"/>
<text x="56" y="88" font-size="40" font-weight="800">{tu}</text><text x="56" y="124" font-size="25" style="fill:#d5d3f5" fill-opacity=".75">{tu2}</text>
<text x="56" y="244" font-size="40" font-weight="800">{publico}</text><text x="56" y="280" font-size="25" style="fill:#d5d3f5" fill-opacity=".75">{publico2}</text>
{"".join(filas)}
</svg>\n''')

portada("portada.svg", "Cada app, a su volumen.", "Gratis y de código abierto para macOS")
portada("cover.svg", "Every app at its own volume.", "Free and open source for macOS")
directo("directo.svg", "Tú", "Spotify en silencio en tu Mac", "Tu público", "La música sigue en el directo")
directo("live.svg", "You", "Spotify muted on your Mac", "Your audience", "The music stays in the stream")
