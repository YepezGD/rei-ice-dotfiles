#!/usr/bin/env python3
"""Fondos modernos de Rei (blanco/celeste) para DP-1 y HDMI-A-2.
DP-1 funde el lado derecho a azul marino para integrar los widgets oscuros.
"""
from PIL import Image, ImageDraw, ImageFont
import os

SRC = os.path.expanduser("~/.config/magi/assets/rei-modern.jpg")
OUT = os.path.expanduser("~/Imágenes/MAGI")
FONTS = os.path.expanduser("~/.local/share/fonts")
RAJ_S = f"{FONTS}/Rajdhani/Rajdhani-SemiBold.ttf"
MONO = "/usr/share/fonts/TTF/JetBrainsMono-Regular.ttf"

NAVY = (18, 36, 51)
NIGHT = (11, 17, 24)
CELESTE = (90, 174, 224)
CELESTE_L = (127, 196, 232)
RED = (226, 58, 78)
GRAY = (93, 127, 153)
WHITE = (232, 242, 250)


def spaced(d, xy, text, font, fill, spacing=0.0):
    x, y = xy
    for ch in text:
        d.text((x, y), ch, font=font, fill=fill)
        x += d.textlength(ch, font=font) + spacing


def frame(img, out, fade_color=None, dark=False):
    w, h = img.size
    s = w / 1920

    if fade_color is not None:
        ov = Image.new("RGBA", (w, h), fade_color + (0,))
        od = ImageDraw.Draw(ov)
        start = int(w * 0.60)
        for x in range(start, w):
            a = int(244 * ((x - start) / max(1, (w - start - 1))) ** 0.8)
            od.line([(x, 0), (x, h)], fill=fade_color + (a,))
        img = Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")
        # rejilla tenue solo sobre la zona fundida
        gd = ImageDraw.Draw(img)
        step = max(32, int(48 * s))
        for gx in range(start + step, w, step):
            gd.line([(gx, 0), (gx, h)], fill=(24, 38, 50), width=1)
        for gy in range(0, h, step):
            gd.line([(start, gy), (w, gy)], fill=(24, 38, 50), width=1)

    d = ImageDraw.Draw(img)
    ink = WHITE if dark else NAVY
    sub = CELESTE if dark else GRAY

    # esquinas finas celestes
    inset, ln = int(26 * s), int(34 * s)
    for (px, py, dx, dy) in [(inset, inset, 1, 1), (w - inset, inset, -1, 1),
                             (inset, h - inset, 1, -1), (w - inset, h - inset, -1, -1)]:
        d.line([(px, py), (px + dx * ln, py)], fill=CELESTE_L, width=2)
        d.line([(px, py), (px, py + dy * ln)], fill=CELESTE_L, width=2)

    # linea inferior + marca roja
    d.line([(0, h - 3), (w, h - 3)], fill=CELESTE, width=2)
    d.rectangle([0, h - 3, int(54 * s), h], fill=RED)

    # ficha tecnica
    f_name = ImageFont.truetype(RAJ_S, max(15, int(30 * s)))
    f_micro = ImageFont.truetype(MONO, max(8, int(12 * s)))
    bx = w - int(380 * s)
    by = h - int(100 * s)

    d.line([(bx, by - int(22 * s)), (bx + int(300 * s), by - int(22 * s))], fill=CELESTE, width=2)
    spaced(d, (bx, by), "REI AYANAMI", f_name, ink, 3 * s)
    spaced(d, (bx, by + int(40 * s)), "PILOT // UNIT-00", f_micro, sub, 2 * s)
    spaced(d, (bx, by + int(60 * s)), "PATTERN BLUE / SYNC 00.0", f_micro, CELESTE, 1.6 * s)

    img.save(out)
    print("generado", out, img.size)


src = Image.open(SRC).convert("RGB")
sw, sh = src.size

# DP-1: rostro a la izquierda, fundido a azul marino a la derecha
dp = src.crop((0, sh - 1973, sw, sh)).resize((1920, 1080), Image.LANCZOS)
frame(dp, f"{OUT}/rei-ice-1920x1080.png", fade_color=NIGHT, dark=True)

# HDMI-A-2: 4:3 casi completo, luminoso
cw = sh * 4 // 3
x0 = (sw - cw) // 2
hd = src.crop((x0, 0, x0 + cw, sh)).resize((1024, 768), Image.LANCZOS)
frame(hd, f"{OUT}/rei-ice-1024x768.png")