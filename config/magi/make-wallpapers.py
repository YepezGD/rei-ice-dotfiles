#!/usr/bin/env python3
"""Genera fondos de pantalla estilo NERV/MAGI para cada monitor."""
from PIL import Image, ImageDraw, ImageFont
import math, os

ORANGE = (255, 106, 0)
AMBER = (255, 176, 0)
GREEN = (139, 224, 78)
WHITE = (242, 242, 242)
GRAY = (138, 138, 138)
DIM = (34, 34, 34)
BG = (7, 7, 7)
FONTS = os.path.expanduser("~/.local/share/fonts")
RAJ_B = f"{FONTS}/Rajdhani/Rajdhani-Bold.ttf"
RAJ_S = f"{FONTS}/Rajdhani/Rajdhani-SemiBold.ttf"
RAJ_M = f"{FONTS}/Rajdhani/Rajdhani-Medium.ttf"
MONO = "/usr/share/fonts/TTF/JetBrainsMono-Regular.ttf"


def spaced(draw, xy, text, font, fill, spacing=0.0):
    x, y = xy
    for ch in text:
        draw.text((x, y), ch, font=font, fill=fill)
        x += draw.textlength(ch, font=font) + spacing
    return x


def hexagon(cx, cy, r):
    return [(cx + r * math.cos(math.radians(60 * i - 30)),
             cy + r * math.sin(math.radians(60 * i - 30))) for i in range(6)]


def frame(w, h, path, big_word=True):
    s = w / 1920
    img = Image.new("RGB", (w, h), BG)
    d = ImageDraw.Draw(img)

    # --- rejilla tecnica ---
    minor, major = max(24, int(40 * s)), max(120, int(200 * s))
    for x in range(0, w, minor):
        d.line([(x, 0), (x, h)], fill=(16, 16, 16), width=1)
    for y in range(0, h, minor):
        d.line([(0, y), (w, y)], fill=(16, 16, 16), width=1)
    for x in range(0, w, major):
        d.line([(x, 0), (x, h)], fill=(26, 26, 26), width=1)
    for y in range(0, h, major):
        d.line([(0, y), (w, y)], fill=(26, 26, 26), width=1)

    # --- franja de peligro en el borde izquierdo ---
    band = max(10, int(14 * s))
    d.rectangle([0, 0, band, h], fill=(18, 18, 18))
    step = int(46 * s)
    for y in range(-step, h + step, step):
        d.polygon([(0, y), (band, y - band), (band, y - band + step // 2), (0, y + step // 2)],
                  fill=ORANGE)

    # --- cabecera ---
    f_micro = ImageFont.truetype(MONO, max(9, int(11 * s)))
    f_small = ImageFont.truetype(RAJ_S, max(12, int(18 * s)))
    f_med = ImageFont.truetype(RAJ_S, max(16, int(26 * s)))
    f_big = ImageFont.truetype(RAJ_B, int(230 * s))

    x0 = int(60 * s)
    spaced(d, (x0, int(38 * s)), "N.E.R.V.", f_med, ORANGE, 6 * s)
    spaced(d, (x0 + int(150 * s), int(44 * s)), "CENTRAL DOGMA // TOKYO-3", f_micro, GRAY, 2.2 * s)
    spaced(d, (w - int(360 * s), int(44 * s)), "MAGI SYSTEM // 601", f_micro, GRAY, 2.2 * s)

    y_line = int(82 * s)
    d.line([(x0, y_line), (w - int(60 * s), y_line)], fill=(120, 52, 0), width=1)
    d.line([(x0, y_line), (x0 + int(420 * s), y_line)], fill=ORANGE, width=3)
    for i in range(10):
        tx = x0 + int(440 * s) + i * int(14 * s)
        d.line([(tx, y_line - int(4 * s)), (tx, y_line + int(4 * s))], fill=(90, 90, 90), width=1)

    # --- bloque de titulo ---
    if big_word:
        ty = int(120 * s)
        d.text((x0, ty), "MAGI", font=f_big, fill=BG, stroke_width=max(2, int(3 * s)),
               stroke_fill=ORANGE)
        spaced(d, (x0 + int(6 * s), ty + int(210 * s)), "S Y S T E M", f_med, ORANGE, 8 * s)
        spaced(d, (x0 + int(6 * s), ty + int(252 * s)),
               "MELCHIOR  /  BALTHASAR  /  CASPAR", f_micro, GRAY, 2.6 * s)
        d.line([(x0, ty + int(286 * s)), (x0 + int(560 * s), ty + int(286 * s))],
               fill=(60, 60, 60), width=1)

    # --- nucleos MAGI: tres hexagonos ---
    cx, cy = int(w * 0.40), int(h * 0.66)
    r = int(74 * s)
    off = int(92 * s)
    cores = [("MELCHIOR", cx, cy - off, ORANGE),
             ("BALTHASAR", cx - int(82 * s), cy + int(52 * s), AMBER),
             ("CASPAR", cx + int(82 * s), cy + int(52 * s), GREEN)]
    for name, x, y, col in cores:
        d.polygon(hexagon(x, y, r), outline=col, width=max(1, int(2 * s)))
        d.polygon(hexagon(x, y, int(r * 0.72)), outline=(90, 90, 90), width=1)
        d.ellipse([x - int(r * 0.28), y - int(r * 0.28), x + int(r * 0.28), y + int(r * 0.28)],
                  outline=col, width=max(1, int(2 * s)))
        d.line([(x - int(r * 0.28), y), (x + int(r * 0.28), y)], fill=col, width=1)
        d.line([(x, y - int(r * 0.28)), (x, y + int(r * 0.28))], fill=col, width=1)
        tw = sum(d.textlength(c, font=f_micro) + 1.5 * s for c in name)
        ly = y - r - int(24 * s) if name == "MELCHIOR" else y + r + int(10 * s)
        spaced(d, (x - tw / 2, ly), name, f_micro, col, 1.5 * s)

    # lineas de conexion entre nucleos
    d.line([cores[1][1:3], cores[2][1:3]], fill=(70, 70, 70), width=1)
    d.line([cores[0][1:3], cores[1][1:3]], fill=(70, 70, 70), width=1)
    d.line([cores[0][1:3], cores[2][1:3]], fill=(70, 70, 70), width=1)

    # --- bloque de datos inferior ---
    bx = int(w * 0.60)
    by = h - int(150 * s)
    f_data = ImageFont.truetype(MONO, max(9, int(12 * s)))
    lines = [
        ("LINK STATUS", "STABLE // 98.7%"),
        ("SYNC RATIO", "00.00 // NOMINAL"),
        ("PATTERN", "BLUE // CLEAR"),
    ]
    for i, (k, v) in enumerate(lines):
        yy = by + i * int(24 * s)
        spaced(d, (bx, yy), k, f_data, GRAY, 1.6 * s)
        spaced(d, (bx + int(190 * s), yy), v, f_data, GREEN if i == 0 else WHITE, 1.6 * s)
        d.line([(bx + int(150 * s), yy + int(13 * s)), (bx + int(178 * s), yy + int(13 * s))],
               fill=(60, 60, 60), width=1)
    d.line([(bx, by - int(14 * s)), (bx + int(380 * s), by - int(14 * s))], fill=(120, 52, 0), width=2)

    # --- marcas de esquina ---
    m = int(26 * s)
    for (px, py, dx, dy) in [(0, 0, 1, 1), (w, 0, -1, 1), (0, h, 1, -1), (w, h, -1, -1)]:
        d.line([(px, py), (px + dx * m, py)], fill=ORANGE, width=2)
        d.line([(px, py), (px, py + dy * m)], fill=ORANGE, width=2)

    # --- codigo vertical / microtexto ---
    f_tiny = ImageFont.truetype(MONO, max(8, int(9 * s)))
    for col, (tx, ty) in enumerate([(w - int(34 * s), int(h * 0.35)),
                                    (w - int(52 * s), int(h * 0.55))]):
        code = "MAGI-01  NERV  601  TOKYO3  98.7  "
        for i, ch in enumerate(code):
            d.text((tx, ty + i * int(11 * s)), ch, font=f_tiny,
                   fill=(90, 90, 90) if col == 0 else (70, 70, 70))

    # --- numero grande tenue ---
    f_num = ImageFont.truetype(RAJ_B, int(300 * s))
    d.text((w - int(330 * s), h - int(330 * s)), "01", font=f_num, fill=(16, 16, 16))

    # --- scanlines + vineta ---
    scan = Image.new("RGB", (w, h), (0, 0, 0))
    sd = ImageDraw.Draw(scan)
    for y in range(0, h, 3):
        sd.line([(0, y), (w, y)], fill=(14, 14, 14), width=1)
    img = Image.blend(img, scan, 0.18)

    # viñeta: oscurece bordes, deja el centro limpio
    rad = Image.radial_gradient("L").resize((w, h))
    mask = rad.point(lambda v: int(v * 0.5))
    black = Image.new("RGB", (w, h), (0, 0, 0))
    img = Image.composite(black, img, mask)

    img.save(path, quality=95)
    print("generado", path, img.size)


frame(1920, 1080, "/tmp/opencode/magi-1920x1080.png")
frame(1024, 768, "/tmp/opencode/magi-1024x768.png")