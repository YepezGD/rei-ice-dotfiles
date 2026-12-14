import os
#!/usr/bin/env python3
"""Build the REI ICE stylesheet for WhatsApp Web: token remap + REI layer."""
import base64, json, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT_DIR = os.path.expanduser("~/.local/share/rei-ayanami/whatsie")
CSS_OUT = os.path.join(OUT_DIR, "rei-whatsapp.css")
BG = os.path.expanduser("~/.local/share/Steam/millennium/themes/ReiAyanami/assets/rei-ice.webp")

os.makedirs(OUT_DIR, exist_ok=True)

# 1. token remap: reuse the cached copy unless --refresh is passed (the live
#    page already carries the REI stylesheet, so re-reading it would remap our
#    own colours and drift the palette).
CACHE = os.path.join(HERE, "wa-tokens.css")
if "--refresh" in sys.argv or not os.path.exists(CACHE):
    raw = subprocess.check_output([sys.executable, os.path.join(HERE, "cdp.py"),
                                   os.path.join(HERE, "gen-css.js")], text=True)
    tokens = json.loads(raw)
    token_css = tokens["css"]
    mapped = tokens["mapped"]
    radii = tokens["radii"]
    with open(CACHE, "w") as f:
        f.write(token_css)
else:
    token_css = open(CACHE).read()
    mapped = token_css.count("!important;")
    radii = 0

# 2. REI layer
with open(BG, "rb") as f:
    bg_uri = "data:image/webp;base64," + base64.b64encode(f.read()).decode()

extras = """
/* ============================================================
   REI ICE — capa visual (fondo, scanlines, tipografia, hairlines)
   ============================================================ */

:root, html, body, body.dark, .dark {
  --WDS-lines-divider: rgba(90, 174, 224, 0.20) !important;
  --WDS-lines-outline-default: rgba(90, 174, 224, 0.34) !important;
  --WDS-lines-outline-deemphasized: rgba(90, 174, 224, 0.18) !important;
  --WDS-accent: #5aaee0 !important;
  --WDS-accent-emphasized: #e8f2fa !important;
  --WDS-accent-deemphasized: rgba(90, 174, 224, 0.22) !important;
  --WDS-content-action-emphasized: #5aaee0 !important;
  --WDS-content-external-link: #5aaee0 !important;
  --WDS-systems-bubble-surface-incoming: rgba(15, 25, 35, 0.94) !important;
  --WDS-systems-bubble-surface-outgoing: rgba(27, 66, 92, 0.92) !important;
  --WDS-systems-bubble-surface-system: rgba(11, 17, 24, 0.9) !important;
  --WDS-systems-bubble-surface-overlay: rgba(90, 174, 224, 0.10) !important;
  --WDS-systems-bubble-surface-business: rgba(20, 44, 60, 0.94) !important;
  --WDS-systems-bubble-surface-e2e: rgba(40, 30, 18, 0.9) !important;
  --WDS-systems-chat-surface-composer: rgba(11, 17, 24, 0.92) !important;
  --WDS-systems-chat-surface-tray: rgba(7, 10, 18, 0.92) !important;
  --WDS-components-surface-nav-bar: rgba(7, 10, 18, 0.94) !important;
  --WDS-surface-highlight: rgba(90, 174, 224, 0.12) !important;
  --WDS-components-active-list-row: rgba(90, 174, 224, 0.12) !important;
  --WDS-content-read: #5aaee0 !important;
  --WDS-secondary-positive: #5aaee0 !important;
  --WDS-secondary-positive-deemphasized: rgba(90, 174, 224, 0.16) !important;
  --WDS-persistent-always-branded: #5aaee0 !important;
  --WDS-persistent-activity-indicator: #e23a4e !important;
  --font-family-default: 'Rajdhani', 'Roboto', sans-serif !important;
  --font-family-system-fds: 'Rajdhani', 'Roboto', sans-serif !important;
  --font-family-apple: 'Rajdhani', 'Roboto', sans-serif !important;
  --font-family-code: 'JetBrains Mono', ui-monospace, monospace !important;
  --font-family-segoe: 'Rajdhani', 'Roboto', sans-serif !important;
}

html, body {
  background: #070a12 !important;
  color: #e8f2fa !important;
}

/* Rei duotono detras de las superficies translucidas */
body::before {
  content: "";
  position: fixed;
  inset: 0;
  z-index: 0;
  pointer-events: none;
  background-image:
    radial-gradient(120% 90% at 78% 12%, rgba(90, 174, 224, 0.16), transparent 60%),
    linear-gradient(180deg, rgba(7, 10, 18, 0.60) 0%, rgba(7, 10, 18, 0.82) 100%),
    url("%BG%");
  background-size: cover, cover, cover;
  background-position: center center;
  background-repeat: no-repeat;
  opacity: 0.46;
}

/* Scanlines + vineta + marco hairline */
body::after {
  content: "";
  position: fixed;
  inset: 0;
  z-index: 2147483000;
  pointer-events: none;
  background-image:
    repeating-linear-gradient(0deg, rgba(232, 242, 250, 0.030) 0px, rgba(232, 242, 250, 0.030) 1px, transparent 1px, transparent 3px),
    radial-gradient(115% 100% at 50% 45%, transparent 58%, rgba(4, 6, 11, 0.55) 100%);
  mix-blend-mode: normal;
}

/* Tipografia REI */
body, body *:not(svg):not(svg *):not(i):not([class*="emoji"]):not([class*="icon"]) {
  font-family: 'Rajdhani', 'Roboto', sans-serif !important;
  letter-spacing: 0.012em;
}
[data-testid="msg-meta"], [data-testid="msg-time"], time, code, pre, kbd {
  font-family: 'JetBrains Mono', ui-monospace, monospace !important;
}
[data-testid="conversation-header"] [title],
[data-testid="cell-frame-title"] {
  letter-spacing: 0.03em;
}

/* Superficies rectas */
[data-testid="cell-frame-container"],
[data-testid="cell-frame-container"] *,
[data-testid="conversation-header"],
button, input, textarea, select {
  border-radius: 2px !important;
}

/* Hairline cian en los paneles principales */
#side, [data-testid="conversation-header"], [data-testid="conversation-panel-body"] {
  box-shadow: inset 0 0 0 1px rgba(90, 174, 224, 0.16) !important;
}

/* Badges no leidos en rojo Rei, texto hielo */
[data-testid="icon-unread-count"] {
  background-color: #e23a4e !important;
  color: #ffffff !important;
  border-radius: 2px !important;
  box-shadow: 0 0 0 1px rgba(226, 58, 78, 0.55), 0 0 10px rgba(226, 58, 78, 0.30) !important;
}

/* Seleccion y foco */
::selection { background: rgba(226, 58, 78, 0.35) !important; color: #e8f2fa !important; }
:focus-visible { outline: 1px solid rgba(90, 174, 224, 0.8) !important; outline-offset: 1px; }

/* Scrollbars finos */
* { scrollbar-width: thin; scrollbar-color: rgba(90, 174, 224, 0.45) transparent; }
::-webkit-scrollbar { width: 6px; height: 6px; }
::-webkit-scrollbar-thumb { background: rgba(90, 174, 224, 0.40); }
::-webkit-scrollbar-thumb:hover { background: rgba(90, 174, 224, 0.70); }
::-webkit-scrollbar-track { background: transparent; }

/* Composer con hairline y acento */
footer, [data-testid="conversation-compose-box"] {
  border-top: 1px solid rgba(90, 174, 224, 0.18) !important;
}

/* Marca REI en la cabecera de la lista */
[data-testid="wa-wordmark"] svg { display: none !important; }
[data-testid="wa-wordmark"]::after {
  content: "REI // ICE";
  font-family: 'JetBrains Mono', ui-monospace, monospace !important;
  font-size: 14px;
  font-weight: 700;
  letter-spacing: 0.16em;
  color: #e8f2fa;
  text-shadow: 0 0 10px rgba(90, 174, 224, 0.55);
  white-space: nowrap;
}

/* Franja Rei en el rail de navegacion (solo el rail, no la cabecera) */
header[data-testid="chatlist-header"]:has([data-testid="navbar-primary-section"]) {
  background-color: #05080f !important;
  background-image:
    linear-gradient(180deg, rgba(7, 10, 18, 0.55) 0%, rgba(7, 10, 18, 0.88) 100%),
    url("%BG2%") !important;
  background-size: cover, cover !important;
  background-position: 12% center, 12% 62% !important;
  background-repeat: no-repeat !important;
  border-right: 1px solid rgba(90, 174, 224, 0.20) !important;
  box-shadow: inset -1px 0 0 rgba(90, 174, 224, 0.10) !important;
}

/* Rei de fondo en el panel de conversacion (bajo una capa oscura) */
[data-testid="conversation-panel-body"] {
  background-image:
    linear-gradient(180deg, rgba(7, 10, 18, 0.58) 0%, rgba(7, 10, 18, 0.82) 100%),
    url("%BG2%") !important;
  background-size: cover !important;
  background-position: center 72% !important;
  background-repeat: no-repeat !important;
}
[data-testid="intro-panel"] {
  background-image:
    linear-gradient(180deg, rgba(7, 10, 18, 0.72) 0%, rgba(7, 10, 18, 0.92) 100%),
    url("%BG2%") !important;
  background-size: cover !important;
  background-position: center !important;
  background-repeat: no-repeat !important;
}

/* Campos y filtros rectos */
[data-testid="chat-list-search"], [data-testid="chat-list-search-container"] div,
input, [contenteditable="true"] {
  border-radius: 2px !important;
}

/* Tarjeta del panel de inicio: sin esquinas redondeadas */
[data-testid="intro_panel_v2_title_card"] {
  border-radius: 2px !important;
}
""".replace("%BG%", bg_uri).replace("%BG2%", bg_uri)

css = "/* REI ICE :: WhatsApp (Whatsie) — generated %s */\n%s\n%s\n" % (
    __import__("datetime").date.today().isoformat(), token_css, extras)

with open(CSS_OUT, "w") as f:
    f.write(css)

print("wrote", CSS_OUT, len(css), "bytes; tokens:", mapped, "radii:", radii)
