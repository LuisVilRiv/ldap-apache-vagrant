#!/usr/bin/env python3
"""Convierte salida de terminal (con colores ANSI) en una captura PNG.
Uso: ansi2png.py entrada.ansi salida.png "titulo de la ventana"
"""
import re
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFont

TAM = 16
ALTO_LINEA = 22
PAD = 18
BARRA = 34
MARGEN = 22

BG = (30, 30, 30)
FG = (238, 238, 236)
NORMAL = {30: (46, 52, 54), 31: (204, 0, 0), 32: (78, 154, 6), 33: (196, 160, 0),
          34: (52, 101, 164), 35: (117, 80, 123), 36: (6, 152, 154), 37: (211, 215, 207)}
BRILLO = {30: (85, 87, 83), 31: (239, 41, 41), 32: (138, 226, 52), 33: (252, 233, 79),
          34: (114, 159, 207), 35: (173, 127, 168), 36: (52, 226, 226), 37: (238, 238, 236)}

SGR = re.compile(r"\x1b\[([0-9;]*)m")
OTRAS = re.compile(r"\x1b\[[0-9;?]*[A-Za-ln-z]")


def fuente(estilo):
    ruta = subprocess.run(["fc-match", "-f", "%{file}", f"DejaVu Sans Mono:{estilo}"],
                          capture_output=True, text=True).stdout.strip()
    return ImageFont.truetype(ruta, TAM)


def trocear(linea, estado):
    trozos, pos = [], 0
    for m in SGR.finditer(linea):
        if m.start() > pos:
            trozos.append((linea[pos:m.start()], estado[0], estado[1]))
        for c in (m.group(1) or "0").split(";"):
            n = int(c or 0)
            if n == 0:
                estado[0], estado[1] = None, False
            elif n == 1:
                estado[1] = True
            elif n == 22:
                estado[1] = False
            elif 30 <= n <= 37:
                estado[0] = n
            elif 90 <= n <= 97:
                estado[0] = n - 60
                estado[1] = True
            elif n == 39:
                estado[0] = None
        pos = m.end()
    if pos < len(linea):
        trozos.append((linea[pos:], estado[0], estado[1]))
    return trozos


def main():
    entrada, salida = sys.argv[1], sys.argv[2]
    titulo = sys.argv[3] if len(sys.argv) > 3 else "terminal"
    texto = open(entrada, encoding="utf-8", errors="replace").read()
    texto = OTRAS.sub("", texto.replace("\r", "")).expandtabs(8).rstrip("\n")
    lineas = texto.split("\n")

    normal, negrita = fuente("book"), fuente("bold")
    ancho_car = normal.getlength("M")
    max_car = max(len(SGR.sub("", l)) for l in lineas)
    ancho_win = int(max(680, max_car * ancho_car + 2 * PAD))
    alto_win = BARRA + len(lineas) * ALTO_LINEA + 2 * PAD

    img = Image.new("RGB", (ancho_win + 2 * MARGEN, alto_win + 2 * MARGEN), (229, 229, 229))
    d = ImageDraw.Draw(img)
    x0, y0 = MARGEN, MARGEN
    d.rounded_rectangle([x0 + 4, y0 + 6, x0 + ancho_win + 4, y0 + alto_win + 6], 10, fill=(200, 200, 200))
    d.rounded_rectangle([x0, y0, x0 + ancho_win, y0 + alto_win], 10, fill=BG)
    d.rounded_rectangle([x0, y0, x0 + ancho_win, y0 + BARRA], 10, fill=(60, 60, 60))
    d.rectangle([x0, y0 + BARRA - 10, x0 + ancho_win, y0 + BARRA], fill=(60, 60, 60))
    for i, c in enumerate([(255, 95, 86), (255, 189, 46), (39, 201, 63)]):
        cx = x0 + 20 + i * 22
        d.ellipse([cx - 6, y0 + BARRA // 2 - 6, cx + 6, y0 + BARRA // 2 + 6], fill=c)
    tw = normal.getlength(titulo)
    d.text((x0 + (ancho_win - tw) / 2, y0 + 8), titulo, font=normal, fill=(190, 190, 190))

    estado = [None, False]
    y = y0 + BARRA + PAD
    for linea in lineas:
        x = x0 + PAD
        for txt, col, neg in trocear(linea, estado):
            color = FG if col is None else (BRILLO if neg else NORMAL)[col]
            d.text((x, y), txt, font=negrita if neg else normal, fill=color)
            x += len(txt) * ancho_car
        y += ALTO_LINEA
    img.save(salida)


if __name__ == "__main__":
    main()
