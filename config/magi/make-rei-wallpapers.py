#!/usr/bin/env python3
"""Fondos Rei Ayanami (arte glitch) con marco NERV, adaptados a cada monitor."""
from PIL import Image, ImageDraw, ImageFont
import os

BASE = os.path.expanduser("~/.config/magi/assets/rei-base.png")
OUT = os.path.expanduser("~/Imágenes/MAGI")
FONTS = os.path.expanduser("~/.local/share/fonts")
RAJ_S = f"{FONTS}/Rajdhani/Rajdhani-SemiBold.ttf"
RAJ_B = f"{FONTS}/Rajdhani/Rajdhani-Bold.ttf"
MONO = "/usr/share/fonts/TTF/JetBrainsMono-Regular.ttf"

RED = (226, 58, 78)
LAV = (159, 180, 232)
WHITE = (232, 237, 247)
GRAY = (111, 118, 130)


def spaced(d, xy, text, font, fill, spacing=0.0):
    x, y = xy
    for ch in text:
        d.text((x, y), ch, font=font, fill=fill)
        x += d.textlength(ch, font=font) + spacing
    return x


def compose(w, h, crop, out):
    s = w / 1920
    img = Image.open(BASE).convert("RGB")
    if crop:
        img = img.crop((0, 0, w, h))
    d = ImageDraw.Draw(img)

    # --- esquinas NERV ---
    inset, ln = int(26 * s), int(34 * s)
    for (px, py, dx, dy) in [(inset, inset, 1, 1), (w - inset, inset, -1, 1),
                             (inset, h - inset, 1, -1), (w - inset, h - inset, -1, -1)]:
        d.line([(px, py), (px + dx * ln, py)], fill=RED, width=2)
        d.line([(px, py), (px, py + dy * ln)], fill=RED, width=2)

    # --- linea inferior ---
    d.line([(0, h - 3), (w, h - 3)], fill=RED, width=2)

    # --- bloque de identificacion ---
    f_name = ImageFont.truetype(RAJ_S, max(15, int(30 * s)))
    f_micro = ImageFont.truetype(MONO, max(8, int(12 * s)))
    bx = w - int(380 * s)
    by = h - int(96 * s)

    d.line([(bx, by - int(22 * s)), (bx + int(300 * s), by - int(22 * s))], fill=(120, 26, 38), width=2)
    spaced(d, (bx, by), "REI AYANAMI", f_name, WHITE, 3 * s)
    spaced(d, (bx, by + int(40 * s)), "PILOT // UNIT-00", f_micro, LAV, 2 * s)
    spaced(d, (bx, by + int(60 * s)), "PATTERN BLUE / SYNC 00.0", f_micro, GRAY, 1.6 * s)

    img.save(out)
    print("generado", out, img.size)


os.makedirs(OUT, exist_ok=True)
compose(1920, 1080, False, f"{OUT}/rei-1920x1080.png")
compose(1024, 768, True, f"{OUT}/rei-1024x768.png")