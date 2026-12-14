#!/usr/bin/env bash
# Aplica el tema REI ICE a la sesión de Plasma.
# - Colores, fuentes, iconos, fondo, GTK y escritorios: en cada inicio.
# - Panel y escritorio sin iconos: solo la primera vez.
set -u

STATE_DIR="$HOME/.local/state/rei-ice"
PICTURES="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")"
[ -d "$PICTURES/MAGI" ] || PICTURES="$HOME/Imágenes"
LOG="$STATE_DIR/plasma-apply.log"
MARKER="$HOME/.local/share/rei-ice/.plasma-applied"
mkdir -p "$STATE_DIR"

log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >> "$LOG"; }

log "=== inicio ==="

# 1. Tema de Plasma: colores, estilo, acento.
plasma-apply-colorscheme REI-ICE >> "$LOG" 2>&1 || log "fallo colorscheme"
plasma-apply-desktoptheme breeze-dark >> "$LOG" 2>&1 || log "fallo desktoptheme"
kwriteconfig6 --file kdeglobals --group General --key AccentColor "90,174,224" 2>/dev/null || true

# 2. Fuentes, iconos y terminal.
kwriteconfig6 --file kdeglobals --group General --key font "Adwaita Sans,11,-1,5,50,0,0,0,0,0" 2>/dev/null || true
kwriteconfig6 --file kdeglobals --group General --key menuFont "Adwaita Sans,11,-1,5,50,0,0,0,0,0" 2>/dev/null || true
kwriteconfig6 --file kdeglobals --group General --key toolBarFont "Adwaita Sans,11,-1,5,50,0,0,0,0,0" 2>/dev/null || true
kwriteconfig6 --file kdeglobals --group General --key smallestReadableFont "Adwaita Sans,9,-1,5,50,0,0,0,0,0" 2>/dev/null || true
kwriteconfig6 --file kdeglobals --group General --key fixed "JetBrains Mono,11,-1,5,50,0,0,0,0,0" 2>/dev/null || true
kwriteconfig6 --file kdeglobals --group General --key TerminalApplication kitty 2>/dev/null || true
kwriteconfig6 --file kdeglobals --group Icons --key Theme AdwaitaLegacy 2>/dev/null || true

# 3. GTK (Firefox, apps GNOME) a juego.
for v in 3.0 4.0; do
    kwriteconfig6 --file "gtk-$v/settings.ini" --group Settings --key gtk-theme-name adw-gtk3-dark 2>/dev/null || true
    kwriteconfig6 --file "gtk-$v/settings.ini" --group Settings --key gtk-icon-theme-name AdwaitaLegacy 2>/dev/null || true
    kwriteconfig6 --file "gtk-$v/settings.ini" --group Settings --key gtk-font-name "Adwaita Sans, 11" 2>/dev/null || true
    kwriteconfig6 --file "gtk-$v/settings.ini" --group Settings --key gtk-cursor-theme-name Bibata-Modern-Ice 2>/dev/null || true
    kwriteconfig6 --file "gtk-$v/settings.ini" --group Settings --key gtk-application-prefer-dark-theme true 2>/dev/null || true
done

# 4. Escritorios virtuales (3 por monitor, como Hyprland).
kwriteconfig6 --file kwinrc --group Desktops --key Number 3 2>/dev/null || true

# 5. Esperar a plasmashell (para fondo y panel).
PLASMA_READY=0
for _ in $(seq 1 30); do
    if qdbus6 org.kde.plasmashell /PlasmaShell >/dev/null 2>&1; then
        PLASMA_READY=1
        break
    fi
    sleep 1
done

if [ "$PLASMA_READY" = 1 ]; then
    plasma-apply-wallpaperimage "$PICTURES/MAGI/rei-ice-1920x1080.png" >> "$LOG" 2>&1 \
        || log "fallo wallpaper"
else
    log "plasmashell no respondió; se omite fondo/panel"
fi

# 6. Panel + escritorio sin iconos, solo la primera vez.
if [ ! -f "$MARKER" ] && [ "$PLASMA_READY" = 1 ]; then
    JS="$(cat "$HOME/.local/share/rei-ice/panel.js")"
    qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$JS" >> "$LOG" 2>&1 \
        || log "fallo panel"
    touch "$MARKER"
    log "panel aplicado"
fi

log "=== fin ==="
