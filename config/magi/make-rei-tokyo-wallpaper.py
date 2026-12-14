#!/usr/bin/env python3
"""Fondo Tokio-3 (Rei gigante) para el monitor secundario 1024x768."""
from PIL import Image, ImageDraw, ImageFont
import os

SRC = os.path.expanduser("~/.config/magi/assets/rei-city.jpg")
OUT = os.path.expanduser("~/Imágenes/MAGI/rei-tokyo-1024x768.png")
FONTS = os.path.expanduser("~/.local/share/fonts")
RAJ_S = f"{FONTS}/Rajdhani/Rajdhani-SemiBold.ttf"
MONO = "/usr/share/fonts/TTF/JetBrainsMono-Regular.ttf"

NAVY = (18, 36, 51)
CELESTE = (90, 174, 224)
CELESTE_D = (63, 159, 212)
RED = (226, 58, 78)
GRAY = (73, 107, 133)


def spaced(d, xy, text, font, fill, spacing=0.0):
    x, y = xy
    for ch in text:
        d.text((x, y), ch, font=font, fill=fill)
        x += d.textlength(ch, font=font) + spacing


src = Image.open(SRC).convert("RGB")
sw, sh = src.size
cw = sh * 4 // 3
x0 = (sw - cw) // 2
img = src.crop((x0, 0, x0 + cw, sh)).resize((1024, 768), Image.LANCZOS)
# panel oscuro tipo HUD para la ficha (legibilidad sobre el cielo)
f_name = ImageFont.truetype(RAJ_S, 20)
f_micro = ImageFont.truetype(MONO, 9)
bx, by = 1024 - 250, 768 - 70
ov = Image.new("RGBA", (1024, 768), (0, 0, 0, 0))
od = ImageDraw.Draw(ov)
od.rectangle([bx - 16, by - 28, 1000, 761], fill=(11, 17, 24, 165))
img = Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")
d = ImageDraw.Draw(img)

# esquinas
inset, ln = 20, 28
for (px, py, dx, dy) in [(inset, inset, 1, 1), (1024 - inset, inset, -1, 1),
                         (inset, 768 - inset, 1, -1), (1024 - inset, 768 - inset, -1, -1)]:
    d.line([(px, py), (px + dx * ln, py)], fill=CELESTE_D, width=2)
    d.line([(px, py), (px, py + dy * ln)], fill=CELESTE_D, width=2)

# linea inferior + marca roja
d.line([(0, 765), (1024, 765)], fill=CELESTE_D, width=2)
d.rectangle([0, 765, 34, 768], fill=RED)

# ficha tecnica
d.line([(bx, by - 14), (bx + 190, by - 14)], fill=CELESTE, width=2)
spaced(d, (bx, by), "REI AYANAMI", f_name, (232, 242, 250), 1.6)
spaced(d, (bx, by + 28), "TOKYO-3 // NERV HQ", f_micro, (127, 196, 232), 1.2)
spaced(d, (bx, by + 44), "PATTERN BLUE / SYNC 00.0", f_micro, CELESTE, 1.0)

img.save(OUT)
print("generado", OUT, img.size)