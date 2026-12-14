#!/usr/bin/env python3
"""Generate the REI ICE Telegram Desktop theme from the official night palette."""
import os, re, shutil, subprocess, zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "night", "colors.tdesktop-theme")
WORK = os.path.join(HERE, "build")
BG_SRC = os.path.expanduser("~/.local/share/rei-ayanami/obs-theme/assets/bg-rei.png")
OUT = os.path.join(HERE, "ReiAyanami.tdesktop-theme")

REI = {
    "ink0": (4, 6, 11), "ink1": (7, 10, 18), "ink2": (11, 17, 24),
    "ink3": (16, 26, 36), "ink4": (22, 35, 47), "ink5": (27, 49, 66),
    "steel": (63, 127, 164), "ice": (90, 174, 224), "iceHi": (169, 216, 242),
    "text": (232, 242, 250),
}
RAMP = [
    (0.00, REI["ink0"]), (0.07, REI["ink1"]), (0.16, REI["ink2"]), (0.28, REI["ink3"]),
    (0.40, REI["ink4"]), (0.50, REI["ink5"]), (0.585, REI["steel"]), (0.70, REI["ice"]),
    (0.84, REI["iceHi"]), (1.00, REI["text"]),
]
CYAN_RAMP = [
    (0.00, (8, 20, 28)), (0.12, (12, 38, 52)), (0.30, (21, 63, 86)),
    (0.48, (35, 100, 134)), (0.62, (63, 141, 180)), (0.78, REI["ice"]),
    (0.90, REI["iceHi"]), (1.00, (232, 242, 250)),
]


def lut(t, ramp):
    for i in range(1, len(ramp)):
        if t <= ramp[i][0]:
            t0, c0 = ramp[i - 1]
            t1, c1 = ramp[i]
            k = (t - t0) / (t1 - t0 or 1)
            return tuple(round(c0[j] + (c1[j] - c0[j]) * k) for j in range(3))
    return ramp[-1][1]


def rgb_to_hsl(r, g, b):
    r, g, b = r / 255, g / 255, b / 255
    mx, mn = max(r, g, b), min(r, g, b)
    d = mx - mn
    l = (mx + mn) / 2
    h = s = 0.0
    if d:
        s = d / (2 - mx - mn) if l > 0.5 else d / (mx + mn)
        if mx == r:
            h = ((g - b) / d + (g < b) * 6) / 6
        elif mx == g:
            h = ((b - r) / d + 2) / 6
        else:
            h = ((r - g) / d + 4) / 6
    return h * 360, s, l


def rel_lum(r, g, b):
    def f(v):
        v /= 255
        return v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)


def remap(hexstr):
    h = hexstr.lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    r, g, b = (int(h[i:i + 2], 16) for i in (0, 2, 4))
    alpha = h[6:8] if len(h) == 8 else None
    hue, sat, _ = rgb_to_hsl(r, g, b)
    lum = rel_lum(r, g, b)
    if sat < 0.085:
        out = lut(lum, RAMP)
    elif 62 <= hue <= 185:
        out = lut(lum, CYAN_RAMP)
    elif 185 < hue <= 255:
        out = lut(min(1.0, lum * 1.06), CYAN_RAMP)
    else:
        out = (r, g, b)
    s = "#%02x%02x%02x" % out
    if alpha:
        s += alpha.lower()
    return s


OVERRIDES = {
    "windowBg": "#070a12",
    "windowFg": "#e8f2fa",
    "windowBgOver": "#101a24",
    "windowBgRipple": "#16232f",
    "windowFgOver": "#ffffff",
    "windowSubTextFg": "#7d9aae",
    "windowSubTextFgOver": "#93aec0",
    "windowBoldFg": "#e8f2fa",
    "windowBoldFgOver": "#ffffff",
    "windowBgActive": "#5aaee0",
    "windowFgActive": "#ffffff",
    "windowActiveTextFg": "#5aaee0",
    "activeButtonBg": "#347fa8",
    "activeButtonBgOver": "#3f93c0",
    "activeButtonBgRipple": "#4aa3d2",
    "activeButtonFg": "#ffffff",
    "activeButtonSecondaryFg": "#c7e6f8",
    "activeLineFg": "#5aaee0",
    "activeLineFgError": "#e23a4e",
    "menuBg": "#0b1118",
    "menuBgOver": "#16232f",
    "menuBgRipple": "#1d3140",
    "menuIconFg": "#7d9aae",
    "menuIconFgOver": "#e8f2fa",
    "menuSeparatorFg": "#1d3140",
    "titleBg": "#0b1118",
    "titleBgActive": "#101a24",
    "titleButtonFg": "#7d9aae",
    "titleButtonFgOver": "#e8f2fa",
    "titleFg": "#8fb0c4",
    "titleFgActive": "#cfe6f5",
    "boxBg": "#0b1118",
    "boxSearchBg": "#0b1118",
    "boxTextFgGood": "#5aaee0",
    "boxTextFgError": "#e23a4e",
    "boxTitleFg": "#e8f2fa",
    "contactsBg": "#0b1118",
    "contactsBgOver": "#16232f",
    "contactsStatusFg": "#6f8ca0",
    "contactsStatusFgOver": "#7d9aae",
    "contactsStatusFgOnline": "#5aaee0",
    "dialogsBg": "#070a12",
    "dialogsBgOver": "#101a24",
    "dialogsBgActive": "#14425c",
    "dialogsNameFg": "#e8f2fa",
    "dialogsNameFgActive": "#ffffff",
    "dialogsDateFg": "#7d9aae",
    "dialogsDateFgActive": "#d6ecfa",
    "dialogsTextFg": "#93aec0",
    "dialogsTextFgActive": "#e8f2fa",
    "dialogsTextFgService": "#5aaee0",
    "dialogsTextFgServiceActive": "#bfe4f8",
    "dialogsTextFgOver": "#a8c3d4",
    "dialogsUnreadBg": "#e23a4e",
    "dialogsUnreadBgOver": "#ef5265",
    "dialogsUnreadBgMuted": "#6e2a34",
    "dialogsUnreadBgMutedOver": "#83303c",
    "dialogsUnreadBgActive": "#e23a4e",
    "dialogsUnreadBgMutedActive": "#8c3543",
    "dialogsUnreadFg": "#ffffff",
    "dialogsUnreadFgActive": "#ffffff",
    "dialogsOnlineBadgeFg": "#5aaee0",
    "dialogsOnlineBadgeFgActive": "#ffffff",
    "dialogsChatIconFg": "#bcd6e6",
    "dialogsChatIconFgActive": "#ffffff",
    "sideBarBg": "#0b1118",
    "sideBarBgActive": "#16232f",
    "sideBarBgRipple": "#1d3140",
    "sideBarTextFg": "#93aec0",
    "sideBarTextFgActive": "#5aaee0",
    "sideBarIconFg": "#7d9aae",
    "sideBarIconFgActive": "#5aaee0",
    "sideBarBadgeBg": "#e23a4e",
    "sideBarBadgeBgChecked": "#b2283f",
    "sideBarBadgeFg": "#ffffff",
    "historyTextInFg": "#e8f2fa",
    "historyTextOutFg": "#eef7fd",
    "historyTextInFgSelected": "#ffffff",
    "historyTextOutFgSelected": "#ffffff",
    "historyLinkInFg": "#5aaee0",
    "historyLinkOutFg": "#8fcdf0",
    "historyLinkInFgSelected": "#bfe4f8",
    "historyLinkOutFgSelected": "#d9effc",
    "historyUnreadBarBg": "#b2283f",
    "historyUnreadBarBorder": "#e23a4e00",
    "historyUnreadBarFg": "#ffffff",
    "historyToDownBg": "#101a24",
    "historyToDownBgOver": "#16232f",
    "historyToDownBgRipple": "#1d3140",
    "historyToDownFg": "#5aaee0",
    "historyToDownFgOver": "#8fcdf0",
    "historyToDownShadow": "#00000040",
    "msgInBg": "#101a24",
    "msgOutBg": "#173c52",
    "msgInBgSelected": "#2b5673",
    "msgOutBgSelected": "#2f6f96",
    "msgInShadow": "#00000000",
    "msgOutShadow": "#00000000",
    "msgInDateFg": "#6f8ca0",
    "msgOutDateFg": "#8fc2de",
    "msgInServiceFg": "#5aaee0",
    "msgOutServiceFg": "#a9d8f2",
    "msgInReplyBarColor": "#5aaee0",
    "msgOutReplyBarColor": "#8fcdf0",
    "msgInReplyBarSelColor": "#ffffff",
    "msgOutReplyBarSelColor": "#ffffff",
    "msgFileInBg": "#5aaee0",
    "msgFileOutBg": "#a9d8f2",
    "msgFileInFg": "#04101a",
    "msgFileOutFg": "#04101a",
    "msgFileInFgSelected": "#04101a",
    "msgFileOutFgSelected": "#04101a",
    "msgFileBg": "#16232f",
    "msgFileFg": "#5aaee0",
    "msgFileThumbLinkInFg": "#5aaee0",
    "msgFileThumbLinkOutFg": "#8fcdf0",
    "composeAreaBg": "#0b1118",
    "composeAreaFg": "#e8f2fa",
    "composeAreaFgService": "#5aaee0",
    "scrollBarBg": "#5aaee066",
    "scrollBarBgOver": "#5aaee0aa",
    "scrollBg": "#5aaee01a",
    "scrollBgOver": "#5aaee02c",
    "windowTitleBg": "#0b1118",
    "windowTitleFg": "#cfe6f5",
    "windowTitleCloseBgOver": "#e23a4e",
    "windowTitleCloseFg": "#e8f2fa",
    "windowTitleMinimizeBgOver": "#16232f",
    "windowTitleMinimizeFg": "#e8f2fa",
    "windowTitleMaximizeBgOver": "#16232f",
    "windowTitleMaximizeFg": "#e8f2fa",
    "boxDividerFg": "#1d3140",
    "boxTitleButtonFg": "#7d9aae",
    "contactsListBorderFg": "#1d3140",
    "contactsSearchBg": "#0b1118",
    "contactsSearchBorder": "#1d3140",
    "contactsSearchIconFg": "#7d9aae",
}

os.makedirs(WORK, exist_ok=True)

src_lines = open(SRC).read().splitlines()
out_lines = []
known = set()
for line in src_lines:
    m = re.match(r"^(\s*)([A-Za-z0-9_]+)(\s*:\s*)(#[0-9a-fA-F]{3,8})(\s*;)(.*)$", line)
    if not m:
        out_lines.append(line)
        continue
    indent, key, sep, value, semi, rest = m.groups()
    known.add(key)
    new = OVERRIDES.get(key) or remap(value)
    out_lines.append("%s%s%s%s%s%s" % (indent, key, sep, new, semi, rest))

# keys absent from night palette but used by REI overrides
extra = []
for key, value in OVERRIDES.items():
    if key not in known:
        extra.append("%s: %s;" % (key, value))
if extra:
    out_lines.append("")
    out_lines.append("// REI ICE additions")
    out_lines.extend(extra)

with open(os.path.join(WORK, "colors.tdesktop-theme"), "w") as f:
    f.write("\n".join(out_lines) + "\n")

# background: portrait canvas, Rei duotone at the bottom, dark scrim on top
band = os.path.join(WORK, "rei-band.png")
subprocess.run([
    "magick", BG_SRC, "-resize", "1200x675", "-brightness-contrast", "-4x8", band,
], check=True)
subprocess.run([
    "magick", "-size", "1200x1600", "xc:#070a12",
    band, "-geometry", "+0+880", "-composite",
    "(", "-size", "1200x1600", "gradient:rgba(7,10,18,0.80)-rgba(7,10,18,0.05)", ")",
    "-compose", "over", "-composite",
    "-background", "black", "-vignette", "0x110",
    "-quality", "88", os.path.join(WORK, "background.jpg"),
], check=True)

if os.path.exists(OUT):
    os.remove(OUT)
with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as z:
    z.write(os.path.join(WORK, "colors.tdesktop-theme"), "colors.tdesktop-theme")
    z.write(os.path.join(WORK, "background.jpg"), "background.jpg")

print("theme:", OUT, os.path.getsize(OUT), "bytes")
print("bg:", os.path.getsize(os.path.join(WORK, "background.jpg")), "bytes")
