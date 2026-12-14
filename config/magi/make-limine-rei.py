#!/usr/bin/env python3
"""Fondo de arranque Limine // REI ICE (MAGI SYSTEM).

1920x1080: zona central-izquierda oscura (el menu de Limine se dibuja
centrado), arte de Rei a la derecha fundido en azul marino y marco HUD.
"""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

SRC = os.path.expanduser("~/.config/magi/assets/rei-modern.jpg")
OUT = os.path.expanduser("~/Imágenes/MAGI/limine-rei-1920x1080.png")
FONTS = os.path.expanduser("~/.local/share/fonts")
RAJ_SB = f"{FONTS}/Rajdhani/Rajdhani-SemiBold.ttf"
RAJ_B = f"{FONTS}/Rajdhani/Rajdhani-Bold.ttf"
MONO = "/usr/share/fonts/TTF/JetBrainsMono-Regular.ttf"

W, H = 1920, 1080
NAVY = (11, 17, 24)
NAVY2 = (13, 26, 37)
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


def spaced_width(d, text, font, spacing):
    return sum(d.textlength(c, font=font) for c in text) + spacing * (len(text) - 1)


# ── base: gradiente vertical + rejilla tenue ─────────────────────────────
base = Image.new("RGB", (W, H), NAVY)
bd = ImageDraw.Draw(base)
for y in range(H):
    t = y / H
    r = int(NAVY[0] + (NAVY2[0] - NAVY[0]) * t)
    g = int(NAVY[1] + (NAVY2[1] - NAVY[1]) * t)
    b = int(NAVY[2] + (NAVY2[2] - NAVY[2]) * t)
    bd.line([(0, y), (W, y)], fill=(r, g, b))

grid = Image.new("RGBA", (W, H), (0, 0, 0, 0))
gd = ImageDraw.Draw(grid)
for gx in range(0, W, 48):
    gd.line([(gx, 0), (gx, H)], fill=(20, 36, 50, 70), width=1)
for gy in range(0, H, 48):
    gd.line([(0, gy), (W, gy)], fill=(20, 36, 50, 70), width=1)
base = Image.alpha_composite(base.convert("RGBA"), grid)

# ── arte de Rei a la derecha, fundido hacia el menu ──────────────────────
src = Image.open(SRC).convert("RGB")
sw, sh = src.size
panel_w = 860
crop_w = int(sh * panel_w / H)
x0 = int(sw * 0.11)
art = src.crop((x0, 0, x0 + crop_w, sh)).resize((panel_w, H), Image.LANCZOS)

# mascara horizontal suave: 0 en x<=1040, 1 en x>=1660
mask = Image.new("L", (W, H), 0)
md = ImageDraw.Draw(mask)
start, end = 1120, 1580
for x in range(start, end):
    t = (x - start) / (end - start)
    # smoothstep para que no se note el borde
    ts = t * t * (3 - 2 * t)
    md.line([(x, 0), (x, H)], fill=int(255 * ts))
md.rectangle([end, 0, W, H], fill=255)

art_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
art_layer.paste(art, (W - panel_w, 0))
art_layer.putalpha(mask)
base = Image.alpha_composite(base, art_layer)

# ── vineta suave detras del menu (centro-izquierda) ─────────────────────
vig = Image.new("RGBA", (W, H), (0, 0, 0, 0))
vd = ImageDraw.Draw(vig)
vd.ellipse([440, 300, 1360, 800], fill=(11, 17, 24, 105))
vig = vig.filter(ImageFilter.GaussianBlur(110))
base = Image.alpha_composite(base, vig)

d = ImageDraw.Draw(base)

# ── marca superior izquierda (el menu de Limine va centrado) ─────────────
f_logo = ImageFont.truetype(RAJ_B, 66)
f_sub = ImageFont.truetype(MONO, 15)
logo = "N.E.R.V."
spaced(d, (54, 90), logo, f_logo, WHITE, 10)

sub = "MAGI SYSTEM // 601"
sw_ = spaced_width(d, sub, f_sub, 4)
spaced(d, (54, 168), sub, f_sub, CELESTE, 4)

# regla con marca roja
rx0, rx1 = 54, 414
d.line([(rx0, 206), (rx1, 206)], fill=CELESTE, width=2)
d.rectangle([rx0, 204, rx0 + 64, 208], fill=RED)

# ── esquinas HUD ────────────────────────────────────────────────────────
inset, ln = 26, 36
for (px, py, dx, dy) in [(inset, inset, 1, 1), (W - inset, inset, -1, 1),
                        (inset, H - inset, 1, -1), (W - inset, H - inset, -1, -1)]:
    d.line([(px, py), (px + dx * ln, py)], fill=CELESTE_L, width=2)
    d.line([(px, py), (px, py + dy * ln)], fill=CELESTE_L, width=2)

# ── pie HUD ─────────────────────────────────────────────────────────────
d.line([(0, H - 3), (W, H - 3)], fill=CELESTE, width=2)
d.rectangle([0, H - 3, 54, H], fill=RED)

f_small = ImageFont.truetype(RAJ_SB, 20)
f_micro = ImageFont.truetype(MONO, 12)
spaced(d, (54, 902), "REI // BOOT SEQUENCE", f_small, CELESTE_L, 2.2)
spaced(d, (54, 934), "PATTERN BLUE / SYNC 00.0", f_micro, GRAY, 1.6)

f_right = ImageFont.truetype(MONO, 12)
rtext = "NERV HQ // TOKYO-3"
rw = spaced_width(d, rtext, f_right, 1.8)
spaced(d, (W - 54 - rw, 1020), rtext, f_right, GRAY, 1.8)
rtext2 = "MELCHIOR / BALTHASAR / CASPAR"
rw2 = spaced_width(d, rtext2, f_right, 1.6)
spaced(d, (W - 54 - rw2, 988), rtext2, f_right, CELESTE, 1.6)

base.convert("RGB").save(OUT, optimize=True)
print("generado", OUT, base.size, os.path.getsize(OUT), "bytes")
