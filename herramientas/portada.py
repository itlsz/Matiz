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
<text x="56" y="264" font-size="29" fill-opacity=".72" style="fill:#d5d3f5">{detalle}</text>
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
<text x="56" y="88" font-size="40" font-weight="800">{tu}</text><text x="56" y="128" font-size="29" style="fill:#d5d3f5" fill-opacity=".75">{tu2}</text>
<text x="56" y="244" font-size="40" font-weight="800">{publico}</text><text x="56" y="284" font-size="29" style="fill:#d5d3f5" fill-opacity=".75">{publico2}</text>
{"".join(filas)}
</svg>\n''')

CIAN, AZUL, MORADO, ROSA, AMARILLO = "#29e0ff", "#5c9eff", "#cc6bff", "#ff4db8", "#ffcc47"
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
        g += f'<text x="56" y="{y+74}" font-size="38" font-weight="800">{que}</text><text class="g" x="56" y="{y+116}" font-size="29">{como}</text>'
        for x, (app, vol, color) in ((640, a), (912, b)):
            g += rampa(x, y + 84, 232, 52, vol, color, mudo=not vol)
            g += f'<text x="{x}" y="{y+124}" font-size="27" font-weight="600">{app}</text>' + (f'<text x="{x+226}" y="{y+124}" font-size="27" font-weight="700" text-anchor="end" style="fill:{color}">{round(vol*100)}</text>' if vol else tacha(x + 211, y + 114))
    (DOCS / nombre).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" role="img" aria-label="{titulo}"><defs>{FONDO}</defs>{ESTILO}<rect width="{W}" height="{H}" rx="36" fill="url(#f)"/>{g}</svg>\n')

NOTA = '<path d="M27 47V20l22-5v26" fill="none" stroke="#fff" stroke-width="5" stroke-linejoin="round"/><circle cx="22" cy="47" r="7" fill="#fff"/><circle cx="44" cy="41" r="7" fill="#fff"/>'
CAMARA = '<rect x="12" y="20" width="29" height="25" rx="7" fill="#fff"/><path d="M45 29l10-6v19l-10-6z" fill="#fff" stroke="#fff" stroke-width="3" stroke-linejoin="round"/>'
MANDO = '<rect x="9" y="21" width="47" height="25" rx="12.5" fill="#fff"/><path d="M22 28v11M16.500 33.500h11" stroke="#1b1840" stroke-width="4" stroke-linecap="round"/><circle cx="42" cy="30" r="3" fill="#1b1840"/><circle cx="47" cy="37" r="3" fill="#1b1840"/>'

def ventana(nombre, titulo, apps, silencio, notas, desc):
    W, H, X, Y, L = 1200, 600, 56, 56, 600; g = f'<rect x="{X}" y="{Y}" width="{L}" height="488" rx="30" fill="#0c0b22" fill-opacity=".72" stroke="#fff" stroke-opacity=".16" stroke-width="2"/>'
    g += f'<text x="{X+32}" y="{Y+62}" font-size="31" font-weight="800">{titulo}</text><circle cx="{X+L-54}" cy="{Y+51}" r="23" fill="#5cebbf"/><path d="M{X+L-54} {Y+38}v12M{X+L-62} {Y+44}a12 12 0 1 0 16 0" fill="none" stroke="#0d1229" stroke-width="4" stroke-linecap="round"/>'
    for k, (app, vol, color, dibujo) in enumerate(apps):
        y = Y + 118 + k * 122; mudo = not vol
        g += f'<g transform="translate({X+32} {y+10}) scale(1.23)"><rect width="65" height="65" rx="16" fill="{"#45436a" if mudo else color}"/>{dibujo}</g>'
        if mudo: g += tacha(X + 108, y + 86)
        g += f'<text x="{X+142}" y="{y+26}" font-size="27" font-weight="700">{app}</text><text x="{X+L-32}" y="{y+26}" font-size="{26 if mudo else 32}" font-weight="800" text-anchor="end" style="fill:{"#aaa6d6" if mudo else color}">{silencio if mudo else round(vol*100)}</text>' + rampa(X + 142, y + 92, 430, 54, vol, color, 30, mudo)
    for y, (a, b), desde in zip((107, 232, 354), notas, (X + L - 22, X + L - 10, X + L - 10)):
        g += f'<path d="M{desde} {y}H716" stroke="#fff" stroke-opacity=".45" stroke-width="3" stroke-linecap="round"/><circle cx="722" cy="{y}" r="7" fill="#fff"/><text x="752" y="{y+3}" font-size="37" font-weight="800">{a}</text><text class="g" x="752" y="{y+43}" font-size="28">{b}</text>'
    (DOCS / nombre).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" role="img" aria-label="{desc}"><defs>{FONDO}</defs>{ESTILO}<rect width="{W}" height="{H}" rx="36" fill="url(#f)"/>{g}</svg>\n')

portada("portada.svg", "Cada app, a su volumen.", "Gratis y de código abierto para macOS")
portada("cover.svg", "Every app at its own volume.", "Free and open source for macOS")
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
ventana("ventana.svg", "Volumen por aplicación", [("Música", .6, CIAN, NOTA), ("Juego", 0, ROSA, MANDO), ("Videollamada", 1, MORADO, CAMARA)], "En silencio",
    [("Siempre lista", "Se abre al encender la Mac"), ("Arrastra", "Para cambiar el volumen"), ("Haz clic en el icono", "Para silenciar o volver a oír")], "La ventana de Matiz y cómo se usa")
ventana("window.svg", "Volume by app", [("Music", .6, CIAN, NOTA), ("Game", 0, ROSA, MANDO), ("Video call", 1, MORADO, CAMARA)], "Muted",
    [("Always ready", "Opens with your Mac"), ("Drag", "To change the volume"), ("Click the icon", "To mute or unmute the app")], "The Matiz window and how to use it")
