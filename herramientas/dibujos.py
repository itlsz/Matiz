#!/usr/bin/env python3
"""Dibuja las ilustraciones del README, para computadora y celular, en docs/es y docs/en.

Uso: python3 herramientas/dibujos.py
La portada y el ecualizador salen de la app real: los crea herramientas/ventana.sh.
"""
import math
import random
from pathlib import Path

DOCS = Path(__file__).resolve().parent.parent / "docs"
LETRA = "ui-rounded,'SF Pro Rounded',system-ui,-apple-system,'Segoe UI',Roboto,Arial,sans-serif"
CIAN, AZUL, AMARILLO, MORADO, ROSA = "#29e0ff", "#5c9eff", "#ffcc47", "#cc6bff", "#ff4db8"
TINTA, SUAVE, ROJO = "#14113a", "#d5d3f5", "#ed3854"
LA_M = [(0, 1), (.42, .46), (.16, .46), (.42, .46), (0, 1)]  # dónde empieza y cuánto mide cada barra del icono
FONDO = '<linearGradient id="f" x2="0" y2="1"><stop stop-color="#2a2468"/><stop offset="1" stop-color="#0d0d26"/></linearGradient>'
NOTA = (
    '<path d="M-6 12V-13l17-4V8" fill="none" stroke="#fff" stroke-width="4.5" stroke-linejoin="round"/>'
    '<circle cx="-11" cy="12" r="6" fill="#fff"/><circle cx="6" cy="8" r="6" fill="#fff"/>')


# Piezas

def texto(x, y, contenido, puntos, peso=500, color="#fff", ancla="start"):
    return (f'<text x="{x}" y="{y}" font-size="{puntos}" font-weight="{peso}" fill="{color}" '
            f'text-anchor="{ancla}">{contenido}</text>')


def tarjeta(x, y, ancho, alto, radio=36):
    return f'<rect x="{x}" y="{y}" width="{ancho}" height="{alto}" rx="{radio}" fill="url(#f)"/>'


def linea(x, y, ancho):
    return f'<rect x="{x}" y="{y}" width="{ancho}" height="2" fill="#fff" fill-opacity=".1"/>'


def rampa(x, base, ancho, alto, volumen, color, barras=22):
    """Las barras de volumen de la app, que crecen hacia la derecha."""
    paso = ancho / barras
    piezas = []
    for i in range(barras):
        h = 8 + (alto - 8) * ((i + 1) / barras) ** 1.35
        tono = f'fill="{color}"' if i + .5 < volumen * barras else 'fill="#fff" fill-opacity=".15"'
        piezas.append(f'<rect x="{x + i * paso:.1f}" y="{base - h:.1f}" width="{paso * .62:.1f}" '
                      f'height="{h:.1f}" rx="{paso * .31:.1f}" {tono}/>')
    return "".join(piezas)


def silencio(x, y, radio=16):
    """La marca roja que pone la app al silenciar."""
    d = radio * .38
    return (f'<circle cx="{x}" cy="{y}" r="{radio}" fill="{ROJO}"/>'
            f'<path d="M{x - d:.1f} {y - d:.1f}l{2 * d:.1f} {2 * d:.1f}M{x + d:.1f} {y - d:.1f}l{-2 * d:.1f} {2 * d:.1f}" '
            f'stroke="#fff" stroke-width="{radio / 4:.1f}" stroke-linecap="round"/>')


def guarda(idioma, nombre, ancho, alto, titulo, dibujo, estilo=""):
    carpeta = DOCS / idioma
    carpeta.mkdir(parents=True, exist_ok=True)
    (carpeta / f"{nombre}.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {ancho} {alto}" role="img" aria-label="{titulo}">'
        f'<defs>{FONDO}</defs><style>text{{font-family:{LETRA}}}{estilo}</style>{dibujo}</svg>\n')


# Ilustraciones

def boton(idioma, contenido, ancho):
    flecha = (f'<path d="M41 19v22M31 32l10 10 10-10M29 50h24" fill="none" stroke="{TINTA}" stroke-width="5" '
              'stroke-linecap="round" stroke-linejoin="round"/>')
    pastilla = f'<rect width="{ancho}" height="68" rx="34" fill="{CIAN}"/>'
    guarda(idioma, "descargar", ancho, 68, contenido, pastilla + flecha + texto(70, 43, contenido, 26, 800, TINTA))


def barra_de_menu(x, y, ancho):
    """La M elegida en la barra de menú."""
    centro = x + ancho / 2
    piezas = [f'<rect x="{x}" y="{y}" width="{ancho}" height="84" rx="22" fill="#5546c8"/>',
              f'<rect x="{centro - 48}" y="{y + 11}" width="96" height="62" rx="16" fill="#fff" fill-opacity=".24"/>']
    for i, (inicio, alto) in enumerate(LA_M):
        piezas.append(f'<rect x="{centro - 22 + i * 9.8:.1f}" y="{y + 22 + 40 * (1 - inicio - alto):.1f}" width="6.6" '
                      f'height="{40 * alto:.1f}" rx="3.3" fill="#fff"/>')
    return "".join(piezas)


def nota_en_silencio(x, y, ancho):
    centro = x + ancho / 2
    return (f'<rect x="{centro - 42}" y="{y}" width="84" height="84" rx="22" fill="{MORADO}"/>'
            f'<g transform="translate({centro} {y + 44}) scale(1.35)">{NOTA}</g>' + silencio(centro + 38, y + 74, 20))


def pasos(idioma, titulo, lista):
    dibujos = [barra_de_menu, lambda x, y, ancho: rampa(x, y + 84, ancho, 84, .62, CIAN, 18), nota_en_silencio]
    for celular in (False, True):
        ancho, alto, salto = (620, 284, 304) if celular else (388, 292, 406)
        piezas = []
        for i, ((que, como), dibuja) in enumerate(zip(lista, dibujos)):
            x, y = (0, i * salto) if celular else (i * salto, 0)
            letra, detalle = (46, 34) if celular else (34, 26)
            piezas += [tarjeta(x, y, ancho, alto), texto(x + 34, y + 66, f"{i + 1}. {que}", letra, 800),
                       texto(x + 34, y + (116 if celular else 106), como, detalle, 500, SUAVE),
                       dibuja(x + 34, y + alto - 122, ancho - 68)]
        medidas = (620, 892) if celular else (1200, 292)
        guarda(idioma, "pasos-celular" if celular else "pasos", *medidas, titulo, "".join(piezas))


def app(x, base, ancho, alto, puntos, nombre, volumen, color):
    """Una app con su barra, su nombre y su volumen o la marca de silencio."""
    abajo = base + puntos * 1.45
    estado = (texto(x + ancho - 6, abajo, round(volumen * 100), puntos, 700, color, "end") if volumen
              else silencio(x + ancho - 21, abajo - puntos * .36))
    return rampa(x, base, ancho, alto, volumen, color) + texto(x, abajo, nombre, puntos, 600) + estado


def usos(idioma, titulo, filas):
    paso = 158
    piezas = [tarjeta(0, 0, 1200, 28 + paso * len(filas))]
    for i, (que, como, una, otra) in enumerate(filas):
        y = 14 + i * paso
        piezas += [linea(56, y, 1088)] if i else []
        piezas += [texto(56, y + 74, que, 38, 800), texto(56, y + 116, como, 30, 500, SUAVE),
                   app(640, y + 84, 232, 52, 27, *una), app(912, y + 84, 232, 52, 27, *otra)]
    guarda(idioma, "usos", 1200, 28 + paso * len(filas), titulo, "".join(piezas))

    paso = 270
    piezas = [tarjeta(0, 0, 620, 20 + paso * len(filas))]
    for i, (que, como, una, otra) in enumerate(filas):
        y = 10 + i * paso
        piezas += [linea(34, y, 552)] if i else []
        piezas += [texto(34, y + 62, que, 43, 800), texto(34, y + 108, como, 32, 500, SUAVE),
                   app(34, y + 190, 256, 54, 31, *una), app(330, y + 190, 256, 54, 31, *otra)]
    guarda(idioma, "usos-celular", 620, 20 + paso * len(filas), titulo, "".join(piezas))


ONDA = (".v{transform-box:fill-box;transform-origin:center}"
        "@media (prefers-reduced-motion:no-preference){.v{animation:v 1.5s ease-in-out infinite alternate}}"
        "@keyframes v{0%{transform:scaleY(.35)}45%{transform:scaleY(1)}70%{transform:scaleY(.6)}"
        "100%{transform:scaleY(.92)}}")


def onda(x, centro, ancho, alto, suena, barras=34):
    azar = random.Random(7)
    paso = ancho / barras
    colores = [CIAN, AZUL, MORADO, ROSA]
    piezas = []
    for i in range(barras):
        forma = .25 + .75 * abs(math.sin(i * .55) * math.cos(i * .21)) * azar.uniform(.7, 1)
        h = alto * forma if suena else 8
        tono = (f'class="v" style="animation-delay:-{i * 37 % 23 / 10}s" fill="{colores[i * 4 // barras]}"' if suena
                else 'fill="#fff" fill-opacity=".28"')
        piezas.append(f'<rect {tono} x="{x + i * paso:.1f}" y="{centro - h / 2:.1f}" width="{paso / 2:.1f}" '
                      f'height="{h:.1f}" rx="{paso / 4:.1f}"/>')
    return "".join(piezas)


def directo(idioma, tu, publico):
    titulo = f"{tu[0]}: {tu[1]}. {publico[0]}: {publico[1]}."
    piezas = [tarjeta(0, 0, 1200, 340), linea(56, 169, 1088)]
    for (quien, que), y, suena in ((tu, 0, False), (publico, 156, True)):
        piezas += [texto(56, y + 88, quien, 40, 800), texto(56, y + 128, que, 29, 500, SUAVE),
                   onda(540, y + 92, 612, 96, suena)]
    guarda(idioma, "directo", 1200, 340, titulo, "".join(piezas), ONDA)

    piezas = [tarjeta(0, 0, 620, 510), linea(34, 212, 552)]
    for (quien, que), y, suena in ((tu, 0, False), (publico, 212, True)):
        piezas += [texto(34, y + 68, quien, 46, 800), texto(34, y + 114, que, 33, 500, SUAVE),
                   onda(34, y + (212 if suena else 162), 558, 120, suena, 26)]
    guarda(idioma, "directo-celular", 620, 510, titulo, "".join(piezas), ONDA)


boton("es", "Descargar para Mac", 340)
boton("en", "Download for Mac", 324)

pasos("es", "Úsala en tres pasos", [
    ("Clic en la M", "Aparecen tus apps abiertas."), ("Mueve la barra", "Matiz la recuerda."),
    ("Clic en el icono", "Se calla. Otro clic y vuelve.")])
pasos("en", "Use it in three steps", [
    ("Click the M", "Your open apps show up."), ("Drag the bar", "Matiz remembers it."),
    ("Click the icon", "It mutes. Click to unmute.")])

usos("es", "Usos de Matiz", [
    ("En una videollamada", "Bajas la música, no las voces", ("Música", .25, CIAN), ("Llamada", 1, MORADO)),
    ("Jugando con amigos", "Oyes a tu equipo, no solo el juego", ("Juego", .4, AMARILLO), ("Voces", 1, ROSA)),
    ("Estudiando o trabajando", "Música suave y cero distracciones", ("Música", .35, CIAN), ("Mensajes", 0, ROSA)),
    ("Viendo una película", "Lo demás se calla sin cerrarlo", ("Película", 1, AZUL), ("Navegador", 0, ROSA))])
usos("en", "What Matiz is for", [
    ("On a video call", "Turn down the music, not the voices", ("Music", .25, CIAN), ("Call", 1, MORADO)),
    ("Playing with friends", "Hear your team, not just the game", ("Game", .4, AMARILLO), ("Voices", 1, ROSA)),
    ("Studying or working", "Soft music and no distractions", ("Music", .35, CIAN), ("Messages", 0, ROSA)),
    ("Watching a movie", "Everything else goes quiet", ("Movie", 1, AZUL), ("Browser", 0, ROSA))])

directo("es", ("Tú", "Spotify en silencio en tu Mac"), ("Tu público", "La música sigue en el directo"))
directo("en", ("You", "Spotify muted on your Mac"), ("Your audience", "The music stays in the stream"))
