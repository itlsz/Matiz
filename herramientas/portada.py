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

CIAN, AZUL, MORADO, ROSA, AMARILLO = "#29e0ff", "#5c9eff", "#cc6bff", "#ff4db8", "#ffcc47"
LA_M = [(0, 1, CIAN), (.42, .46, AZUL), (.16, .46, AMARILLO), (.42, .46, MORADO), (0, 1, ROSA)]  # inicio, alto y color de cada barra del icono
SIGNOS = [  # música, juego, navegador, mensajes y videollamada
    '<path d="M-6 12V-13l17-4V8" fill="none" stroke="#fff" stroke-width="4.5" stroke-linejoin="round" stroke-linecap="round"/><circle cx="-11" cy="12" r="6" fill="#fff"/><circle cx="6" cy="8" r="6" fill="#fff"/>',
    '<rect x="-19" y="-11" width="38" height="23" rx="11.5" fill="#fff"/><path d="M-10 -4v9M-14.5 .5h9" stroke="#1b1746" stroke-width="3.5" stroke-linecap="round"/><circle cx="8" cy="-2" r="2.7" fill="#1b1746"/><circle cx="12" cy="4" r="2.7" fill="#1b1746"/>',
    '<circle r="16" fill="none" stroke="#fff" stroke-width="4"/><path d="M-16 0h32M0 -16c-9 9-9 23 0 32c9-9 9-23 0-32" fill="none" stroke="#fff" stroke-width="3.5"/>',
    '<path d="M-17 -13h34a4 4 0 0 1 4 4v15a4 4 0 0 1-4 4h-20l-9 8v-8h-5a4 4 0 0 1-4-4v-15a4 4 0 0 1 4-4z" fill="#fff"/>',
    '<rect x="-20" y="-12" width="27" height="24" rx="6" fill="#fff"/><path d="M10 -3l10-7v20l-10-7z" fill="#fff"/>']

# Ancho de cada texto con la letra de Apple. Sin él, en otros sistemas sale más ancho y se corta.
ANCHOS = {"Cada app,": 392, "a su volumen": 507, "Every app at": 417, "its own volume": 509, "Baja la música sin bajar": 366, "la llamada. Gratis para Mac.": 437,
          "Turn down the music, not": 401, "the call. Free for Mac.": 340, "Descargar para Mac": 253, "Download for Mac": 228, "Chat de voz": 145, "Voice chat": 130}
fijo = lambda texto: f' textLength="{ANCHOS[texto]}" lengthAdjust="spacingAndGlyphs"' if texto in ANCHOS else ""

def portada(nombre, titulo, detalle, letra=88):
    """Cinco volúmenes iguales que se ordenan hasta formar la M."""
    W, H, X, PASO, ANCHO, BASE, ALTO = 1200, 620, 640, 106, 72, 494, 410; g = css = mueve = ""
    logo = "".join(f'<rect x="{62+i*12.7:.1f}" y="{64+52*(1-a-b):.1f}" width="9.5" height="{52*b:.1f}" rx="4.7" fill="{c}"/>' for i, (a, b, c) in enumerate(LA_M))
    for i, ((a, b, c), signo) in enumerate(zip(LA_M, SIGNOS)):
        x = X + i * PASO; fin = f"y:{BASE-ALTO*(a+b):.1f}px;height:{ALTO*b:.1f}px;fill:{c}"; igual = f"y:{BASE-ALTO*.62:.1f}px;height:{ALTO*.62:.1f}px;fill:#8d88c9"
        css += f"@keyframes b{i}{{0%,14%,100%{{{igual}}}{24+i*3}%,93%{{{fin}}}}}"; mueve += f".b{i}{{animation:b{i} 9s cubic-bezier(.3,1.35,.5,1) infinite}}"
        g += f'<rect x="{x}" y="{BASE-ALTO}" width="{ANCHO}" height="{ALTO}" rx="{ANCHO/2}" fill="#fff" fill-opacity=".07"/><rect class="b{i}" x="{x}" y="{BASE-ALTO*(a+b):.1f}" width="{ANCHO}" height="{ALTO*b:.1f}" rx="{ANCHO/2}" fill="{c}"/><g transform="translate({x+ANCHO/2} 548)">{signo}</g>'
    lineas = lambda L, x, y, paso, estilo: "".join(f'<text x="{x}" y="{y+k*paso}" {estilo}{fijo(l)}>{l}</text>' for k, l in enumerate(L))
    (DOCS / nombre).write_text(f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" role="img" aria-label="Matiz. {" ".join(titulo)}. {" ".join(detalle)}">
<defs>{FONDO}</defs>
<style>text{{font-family:{LETRA};fill:#fff}}{css}@media (prefers-reduced-motion:no-preference){{{mueve}}}</style>
<rect width="{W}" height="{H}" rx="36" fill="url(#f)"/>{logo}
<text x="138" y="108" font-size="50" font-weight="800" letter-spacing="-1.5">Matiz</text>
{lineas(titulo, 56, 276, 92, f'font-size="{letra}" font-weight="800" letter-spacing="-3"')}
{lineas(detalle, 60, 452, 48, 'font-size="36" font-weight="500" style="fill:#d5d3f5"')}
{g}
</svg>\n''')

def boton(nombre, texto, ancho):
    (DOCS / nombre).write_text(f'''<svg xmlns="http://www.w3.org/2000/svg" width="{ancho}" height="68" viewBox="0 0 {ancho} 68" role="img" aria-label="{texto}"><rect width="{ancho}" height="68" rx="34" fill="{CIAN}"/><path d="M41 19v22M31 32l10 10 10-10M29 50h24" fill="none" stroke="#14113a" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><text x="70" y="43" font-family="{LETRA}" font-size="26" font-weight="800" fill="#14113a"{fijo(texto)}>{texto}</text></svg>\n''')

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
<text x="56" y="88" font-size="40" font-weight="800">{tu}</text><text x="56" y="128" font-size="29" style="fill:#d5d3f5" fill-opacity=".75">{tu2}</text>
<text x="56" y="244" font-size="40" font-weight="800">{publico}</text><text x="56" y="284" font-size="29" style="fill:#d5d3f5" fill-opacity=".75">{publico2}</text>
{"".join(filas)}
</svg>\n''')

ESTILO = f"<style>text{{font-family:{LETRA};fill:#fff}}.g{{fill:#d5d3f5;fill-opacity:.78}}</style>"

def rampa(x, y, ancho, alto, vol, color, n=22, mudo=False):
    """La rampa de barras de la app. y es la base."""
    paso = ancho / n; r = ""
    for i in range(n):
        h = 8 + (alto - 8) * ((i + 1) / n) ** 1.35; on = i + .5 < vol * n and not mudo
        r += f'<rect x="{x+i*paso:.1f}" y="{y-h:.1f}" width="{paso*.62:.1f}" height="{h:.1f}" rx="{paso*.31:.1f}" fill="{color if on else "#fff"}"{"" if on else ' fill-opacity=".15"'}/>'
    return r

def tacha(x, y):
    """La marca roja de silencio."""
    return f'<circle cx="{x}" cy="{y}" r="16" fill="#ed3854"/><path d="M{x-6} {y-6}l12 12M{x+6} {y-6}l-12 12" stroke="#fff" stroke-width="4" stroke-linecap="round"/>'

def usos(nombre, titulo, filas):
    W, A = 1200, 158; H = 28 + A * len(filas); g = ""
    for k, (que, como, a, b) in enumerate(filas):
        y = 14 + k * A
        if k: g += f'<rect x="56" y="{y}" width="1088" height="2" fill="#fff" fill-opacity=".1"/>'
        g += f'<text x="56" y="{y+74}" font-size="38" font-weight="800">{que}</text><text class="g" x="56" y="{y+116}" font-size="31">{como}</text>'
        for x, (app, vol, color) in ((640, a), (912, b)):
            g += rampa(x, y + 84, 232, 52, vol, color, mudo=not vol)
            g += f'<text x="{x}" y="{y+124}" font-size="27" font-weight="600"{fijo(app)}>{app}</text>' + (f'<text x="{x+226}" y="{y+124}" font-size="27" font-weight="700" text-anchor="end" style="fill:{color}">{round(vol*100)}</text>' if vol else tacha(x + 211, y + 114))
    (DOCS / nombre).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" role="img" aria-label="{titulo}"><defs>{FONDO}</defs>{ESTILO}<rect width="{W}" height="{H}" rx="36" fill="url(#f)"/>{g}</svg>\n')

portada("portada.svg", ["Cada app,", "a su volumen"], ["Baja la música sin bajar", "la llamada. Gratis para Mac."])
portada("cover.svg", ["Every app at", "its own volume"], ["Turn down the music, not", "the call. Free for Mac."], 78)
boton("descargar.svg", "Descargar para Mac", 340)
boton("download.svg", "Download for Mac", 324)
directo("directo.svg", "Tú", "Spotify en silencio en tu Mac", "Tu público", "La música sigue en el directo")
directo("live.svg", "You", "Spotify muted on your Mac", "Your audience", "The music stays in the stream")
usos("usos.svg", "Usos de Matiz", [
    ("En una videollamada", "Bajas la música, no las voces", ("Música", .25, CIAN), ("Llamada", 1, MORADO)),
    ("Jugando con amigos", "Oyes a tu equipo, no solo el juego", ("Juego", .4, AMARILLO), ("Chat de voz", 1, ROSA)),
    ("Estudiando o trabajando", "Música suave y cero distracciones", ("Música", .35, CIAN), ("Mensajes", 0, ROSA)),
    ("Viendo una película", "Lo demás se calla sin cerrarlo", ("Película", 1, AZUL), ("Navegador", 0, ROSA))])
usos("uses.svg", "What Matiz is for", [
    ("On a video call", "Turn down the music, not the voices", ("Music", .25, CIAN), ("Call", 1, MORADO)),
    ("Playing with friends", "Hear your team, not just the game", ("Game", .4, AMARILLO), ("Voice chat", 1, ROSA)),
    ("Studying or working", "Soft music and no distractions", ("Music", .35, CIAN), ("Messages", 0, ROSA)),
    ("Watching a movie", "Everything else goes quiet", ("Movie", 1, AZUL), ("Browser", 0, ROSA))])
