#!/usr/bin/env python3
"""Fondo Rei close-up para el monitor secundario (1366x768).

Misma linea artistica que DP-1: ilustracion en clave alta, blanco y
celeste, con el ojo rojo de Rei como unico acento calido. La esquina
inferior derecha se funde a azul marino para integrar la ficha HUD.
"""
from PIL import Image, ImageDraw, ImageFont
import math
import os

SRC = os.path.expanduser("~/.config/magi/assets/rei-close.png")
OUT = os.path.expanduser("~/Imágenes/MAGI/rei-close-1366x768.png")
OUT_OLD = os.path.expanduser("~/Imágenes/MAGI/rei-close-1024x768.png")
FONTS = os.path.expanduser("~/.local/share/fonts")
RAJ_S = f"{FONTS}/Rajdhani/Rajdhani-SemiBold.ttf"
MONO = "/usr/share/fonts/TTF/JetBrainsMono-Regular.ttf"

NAVY = (11, 17, 24)
CELESTE = (90, 174, 224)
CELESTE_L = (127, 196, 232)
RED = (226, 58, 78)
WHITE = (232, 242, 250)
GRAY = (147, 184, 208)

W, H = 1366, 768
CROP_X = 1048  # deja fuera la firma manuscrita de la izquierda y centra el rostro


def spaced(d, xy, text, font, fill, spacing=0.0):
    x, y = xy
    for ch in text:
        d.text((x, y), ch, font=font, fill=fill)
        x += d.textlength(ch, font=font) + spacing


src = Image.open(SRC).convert("RGB")
sw, sh = src.size
cw = int(sh * W / H)
img = src.crop((CROP_X, 0, CROP_X + cw, sh)).resize((W, H), Image.LANCZOS)

# --- fundido radial a azul marino en la esquina inferior derecha ---
mask = Image.new("L", (W, H), 0)
mp = mask.load()
for y in range(H):
    for x in range(W):
        dist = math.hypot(x - W, (y - H) / 0.85)
        a = max(0.0, 1 - dist / 620)
        mp[x, y] = int(225 * (a ** 1.5))
img = Image.composite(Image.new("RGB", (W, H), NAVY), img, mask)

d = ImageDraw.Draw(img)

# --- esquinas finas celestes ---
inset, ln = 20, 28
for (px, py, dx, dy) in [(inset, inset, 1, 1), (W - inset, inset, -1, 1),
                         (inset, H - inset, 1, -1), (W - inset, H - inset, -1, -1)]:
    d.line([(px, py), (px + dx * ln, py)], fill=CELESTE_L, width=2)
    d.line([(px, py), (px, py + dy * ln)], fill=CELESTE_L, width=2)

# --- linea inferior + marca roja ---
d.line([(0, H - 3), (W, H - 3)], fill=CELESTE, width=2)
d.rectangle([0, H - 3, 34, H], fill=RED)

# --- ficha tecnica ---
f_name = ImageFont.truetype(RAJ_S, 20)
f_micro = ImageFont.truetype(MONO, 9)
bx, by = W - 258, H - 68

d.line([(bx, by - 14), (bx + 200, by - 14)], fill=CELESTE, width=2)
spaced(d, (bx, by), "REI AYANAMI", f_name, WHITE, 1.6)
spaced(d, (bx, by + 28), "PILOT // UNIT-00", f_micro, CELESTE_L, 1.2)
spaced(d, (bx, by + 44), "PATTERN BLUE / SYNC 00.0", f_micro, GRAY, 1.0)

img.save(OUT)
img.save(OUT_OLD)
print("generado", OUT, img.size)