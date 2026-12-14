#!/usr/bin/env python3
"""Watermark N.E.R.V. para el splash de Plymouth (fondo transparente)."""
import os
from PIL import Image, ImageDraw, ImageFont

W, H = 384, 118
FONTS = os.path.expanduser("~/.local/share/fonts/Rajdhani")
RAJ_B = f"{FONTS}/Rajdhani-Bold.ttf"
MONO = "/usr/share/fonts/TTF/JetBrainsMono-Regular.ttf"
WHITE = (232, 242, 250, 255)
CELESTE = (127, 196, 232, 255)
RED = (226, 58, 78, 255)

img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
d = ImageDraw.Draw(img)


def spaced(d, xy, text, font, fill, spacing=0.0):
    x, y = xy
    for ch in text:
        d.text((x, y), ch, font=font, fill=fill)
        x += d.textlength(ch, font=font) + spacing


def spaced_width(d, text, font, spacing):
    return sum(d.textlength(c, font=font) for c in text) + spacing * (len(text) - 1)


f_logo = ImageFont.truetype(RAJ_B, 52)
f_sub = ImageFont.truetype(MONO, 12)
logo = "N.E.R.V."
lw = spaced_width(d, logo, f_logo, 8)
spaced(d, ((W - lw) / 2, 4), logo, f_logo, WHITE, 8)

sub = "MAGI SYSTEM // 601"
sw = spaced_width(d, sub, f_sub, 3)
spaced(d, ((W - sw) / 2, 74), sub, f_sub, CELESTE, 3)

# regla fina con marca roja
x0, x1 = (W - 260) / 2, (W + 260) / 2
d.line([(x0, 96), (x1, 96)], fill=(90, 174, 224, 255), width=2)
d.rectangle([x0, 94, x0 + 40, 98], fill=RED)

img.save(os.path.expanduser("~/.config/magi/assets/plymouth-watermark.png"))
print("ok")
