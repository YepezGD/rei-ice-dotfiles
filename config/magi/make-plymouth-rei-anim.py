#!/usr/bin/env python3
"""Genera la animacion NERV/MAGI del splash Plymouth del tema `rei`.

Salida: frames throbber-0001.png ... throbber-NNNN.png (240x240, fondo
transparente) + preview GIF sobre el degradado navy del tema.
"""
from __future__ import annotations

import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

OUT = 240          # tamano final de cada frame
SS = 4             # supersampling
S = OUT * SS
CX = CY = S / 2.0
N = 64             # frames (~2.1 s a 30 fps, loop perfecto)
TAU = math.tau

# Las formas se disenan en un lienzo logico de 800 px y se escalan.
K = S / 800.0


def k(value: float) -> float:
    return value * K


ICE = (90, 174, 224)      # #5aaee0
ICE_L = (127, 196, 232)   # #7fc4e8
WHITE = (232, 242, 250)   # #e8f2fa
RED = (226, 58, 78)       # #e23a4e
NAVY_TOP = (11, 17, 24)   # #0b1118
NAVY_BOT = (16, 29, 41)   # #101d29


def rgba(color, alpha):
    return (color[0], color[1], color[2], max(0, min(255, int(alpha))))


def ring(draw, radius, width, color, alpha):
    r = k(radius)
    draw.ellipse(
        (CX - r, CY - r, CX + r, CY + r),
        outline=rgba(color, alpha),
        width=max(1, int(k(width))),
    )


def line(draw, p1, p2, color, alpha, width):
    draw.line(
        (p1[0], p1[1], p2[0], p2[1]),
        fill=rgba(color, alpha),
        width=max(1, int(k(width))),
    )


def polar(radius, angle):
    r = k(radius)
    return (CX + r * math.cos(angle), CY + r * math.sin(angle))


def box(radius):
    r = k(radius)
    return (CX - r, CY - r, CX + r, CY + r)


def draw_frame(t: float) -> Image.Image:
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    core = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow, "RGBA")
    cd = ImageDraw.Draw(core, "RGBA")

    ang = t * TAU
    pulse = 0.5 + 0.5 * math.sin(TAU * 3.0 * t)

    # ── anillo exterior + marcas HUD ───────────────────────────────────
    ring(cd, 340, 2, ICE, 90)
    ring(gd, 340, 9, ICE, 32)
    ring(cd, 306, 1.5, ICE_L, 55)
    ring(gd, 306, 7, ICE_L, 20)

    for i in range(72):
        th = ang + i * TAU / 72.0
        major = i % 6 == 0
        r1 = 316
        r2 = 340 if major else 332
        color = RED if i in (0, 24, 48) else (WHITE if major else ICE)
        alpha = 235 if major else 120
        p1, p2 = polar(r1, th), polar(r2, th)
        line(cd, p1, p2, color, alpha, 4 if major else 2.5)
        line(gd, p1, p2, color, alpha * 0.30, 14 if major else 8)

    # ── arcos segmentados girando al reves ─────────────────────────────
    for i in range(3):
        start = math.degrees(-ang + i * TAU / 3.0)
        cd.arc(box(266), start, start + 58, fill=rgba(ICE_L, 200), width=int(k(13)))
        gd.arc(box(266), start, start + 58, fill=rgba(ICE_L, 65), width=int(k(40)))

    # ── barrido radar con estela ───────────────────────────────────────
    head = ang % TAU
    for i in range(40):
        a1 = head - i * math.radians(2.4)
        a2 = a1 + math.radians(2.6)
        frac = 1.0 - i / 40.0
        alpha = 150.0 * frac * frac
        cd.arc(box(300), math.degrees(a1), math.degrees(a2),
               fill=rgba(ICE_L, alpha), width=int(k(15)))
        gd.arc(box(300), math.degrees(a1), math.degrees(a2),
               fill=rgba(ICE_L, alpha * 0.35), width=int(k(44)))

    # ── hexagono NERV con pulso ────────────────────────────────────────
    rhex = 170.0 * (1.0 + 0.030 * math.sin(TAU * 3.0 * t))
    hexpts = [polar(rhex, -math.pi / 2 + i * TAU / 6.0) for i in range(6)]
    hexpts.append(hexpts[0])
    cd.line(hexpts, fill=rgba(ICE, 215), width=int(k(5)), joint="curve")
    gd.line(hexpts, fill=rgba(ICE, 75), width=int(k(22)), joint="curve")

    rhex2 = rhex * 0.86
    hexpts2 = [polar(rhex2, -math.pi / 2 + i * TAU / 6.0) for i in range(6)]
    hexpts2.append(hexpts2[0])
    cd.line(hexpts2, fill=rgba(ICE_L, 60), width=int(k(2.5)), joint="curve")

    for px, py in hexpts[:-1]:
        rr = k(4)
        cd.ellipse((px - rr, py - rr, px + rr, py + rr), fill=rgba(WHITE, 220))
        rg = k(13)
        gd.ellipse((px - rg, py - rg, px + rg, py + rg), fill=rgba(ICE_L, 55))

    # ── nucleo MAGI: tres nodos con pulso desfasado ────────────────────
    for i in range(3):
        th = -math.pi / 2 + i * TAU / 3.0
        nx, ny = polar(72, th)
        ph = 0.5 + 0.5 * math.sin(TAU * 3.0 * t - i * TAU / 3.0)
        rr = k(7.0 + 3.5 * ph)
        color = RED if i == 0 else ICE_L
        cd.ellipse((nx - rr, ny - rr, nx + rr, ny + rr), fill=rgba(color, 240))
        rg = rr * 3
        gd.ellipse((nx - rg, ny - rg, nx + rg, ny + rg), fill=rgba(color, 60))

    # cruz central tenue + punto
    for dx, dy in ((1, 0), (0, 1)):
        cd.line(
            (CX - k(30) * dx, CY - k(30) * dy, CX + k(30) * dx, CY + k(30) * dy),
            fill=rgba(ICE_L, 65), width=int(k(2.5)),
        )
    rc = k(6)
    cd.ellipse((CX - rc, CY - rc, CX + rc, CY + rc), fill=rgba(WHITE, 235))
    rg = k(22)
    gd.ellipse((CX - rg, CY - rg, CX + rg, CY + rg), fill=rgba(ICE_L, 75))

    glow = glow.filter(ImageFilter.GaussianBlur(k(11)))
    out = Image.alpha_composite(glow, core)
    return out.resize((OUT, OUT), Image.LANCZOS)


def build_preview(frames, path, size=260):
    bg = Image.new("RGB", (size, size), NAVY_TOP)
    px = bg.load()
    for y in range(size):
        f = y / max(1, size - 1)
        col = tuple(int(NAVY_TOP[i] + (NAVY_BOT[i] - NAVY_TOP[i]) * f) for i in range(3))
        for x in range(size):
            px[x, y] = col
    imgs = []
    for fr in frames:
        fg = fr.resize((size, size), Image.LANCZOS)
        imgs.append(Image.alpha_composite(bg.convert("RGBA"), fg).convert("P", palette=Image.ADAPTIVE))
    imgs[0].save(
        path, save_all=True, append_images=imgs[1:],
        duration=33, loop=0, disposal=2, optimize=True,
    )


def main():
    outdir = sys.argv[1] if len(sys.argv) > 1 else "/tmp/opencode/rei-plymouth-anim"
    os.makedirs(outdir, exist_ok=True)
    frames = []
    for i in range(N):
        fr = draw_frame(i / N)
        fr.save(os.path.join(outdir, f"throbber-{i + 1:04d}.png"), optimize=True)
        frames.append(fr)
        if (i + 1) % 16 == 0:
            print(f"  {i + 1}/{N} frames")
    build_preview(frames, os.path.join(outdir, "preview.gif"))
    print(f"OK {N} frames -> {outdir}")


if __name__ == "__main__":
    main()
