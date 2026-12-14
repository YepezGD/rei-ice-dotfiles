#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════
#  REI ICE // MAGI SYSTEM
#  Instalador para CachyOS / Arch Linux y Nobara / Fedora
#  Hyprland + Noctalia + eww/MAGI + Plasma opcional
#
#  Uso (una linea):
#    bash -c "$(curl -fsSL https://raw.githubusercontent.com/TU_USUARIO/rei-ice-dotfiles/main/install.sh)"
#
#  Opciones:
#    --no-packages   No instalar paquetes (solo copiar configuracion)
#    --no-aur        (Arch) No instalar paquetes AUR (eww)
#    --no-flatpak    No instalar Flatpaks
#    --with-plasma   Instalar Plasma y el tema REI ICE para KDE
#    --yes           Sin preguntas
# ═══════════════════════════════════════════════════════════════════════
set -euo pipefail

REPO_URL="${REI_REPO_URL:-https://github.com/TU_USUARIO/rei-ice-dotfiles.git}"
BRANCH="${REI_BRANCH:-main}"

WITH_PACKAGES=1
WITH_AUR=1
WITH_FLATPAK=1
WITH_PLASMA=0
ASSUME_YES=0

for arg in "$@"; do
    case "$arg" in
        --no-packages) WITH_PACKAGES=0 ;;
        --no-aur)      WITH_AUR=0 ;;
        --no-flatpak)  WITH_FLATPAK=0 ;;
        --with-plasma) WITH_PLASMA=1 ;;
        --yes|-y)      ASSUME_YES=1 ;;
        -h|--help)
            cat <<'EOF'
REI ICE // MAGI SYSTEM — instalador para CachyOS / Arch y Nobara / Fedora

Uso:
  bash install.sh [opciones]

Opciones:
  --no-packages   No instalar paquetes (solo copiar configuracion)
  --no-aur        (Arch) No instalar paquetes AUR (eww)
  --no-flatpak    No instalar Flatpaks
  --with-plasma   Instalar Plasma y el tema REI ICE para KDE
  --yes, -y       Sin preguntas

Variables:
  REI_DISTRO=arch|fedora   Forzar la familia de distro (diagnostico)
  REI_REPO_URL=<url>       Repositorio alternativo para clonar
  REI_BRANCH=<rama>        Rama a usar (por defecto main)
EOF
            exit 0 ;;
        *) echo "Opcion desconocida: $arg" >&2; exit 1 ;;
    esac
done

# ── Salida con color ────────────────────────────────────────────────────
C_RESET='\033[0m'; C_CYAN='\033[1;36m'; C_RED='\033[1;31m'
C_YEL='\033[1;33m'; C_DIM='\033[2m'; C_OK='\033[1;32m'
log()  { printf "${C_CYAN}[REI]${C_RESET} %s\n" "$*"; }
ok()   { printf "${C_OK}[ OK]${C_RESET} %s\n" "$*"; }
warn() { printf "${C_YEL}[!!]${C_RESET} %s\n" "$*"; }
die()  { printf "${C_RED}[ERR]${C_RESET} %s\n" "$*" >&2; exit 1; }

# ── Comprobaciones previas y deteccion de distro ───────────────────────
[ "$(id -u)" -ne 0 ] || die "No ejecutes este script como root. Usa tu usuario normal (sudo se pide solo)."

. /etc/os-release 2>/dev/null || true

DISTRO_FAMILY="${REI_DISTRO:-}"
if [ -z "$DISTRO_FAMILY" ]; then
    if command -v pacman >/dev/null 2>&1; then
        DISTRO_FAMILY="arch"
    elif command -v dnf >/dev/null 2>&1; then
        DISTRO_FAMILY="fedora"
    else
        die "No se encontro pacman ni dnf. Este instalador soporta CachyOS/Arch y Nobara/Fedora."
    fi
fi

case "$DISTRO_FAMILY" in
    arch|fedora) ;;
    *) die "REI_DISTRO invalido: $DISTRO_FAMILY (usa arch o fedora)." ;;
esac

case "$DISTRO_FAMILY" in
    arch)
        case "${ID:-} ${ID_LIKE:-}" in
            *cachyos*|*arch*) ;;
            *) warn "Distribucion no Arch (${PRETTY_NAME:-desconocida}); se usara pacman y AUR." ;;
        esac ;;
    fedora)
        case "${ID:-} ${ID_LIKE:-}" in
            *nobara*) log "Detectado Nobara Linux (base Fedora)." ;;
            *fedora*) log "Detectado Fedora Linux." ;;
            *) warn "Distribucion no Fedora/Nobara (${PRETTY_NAME:-desconocida}); se usara dnf y COPR." ;;
        esac ;;
esac

if [ "$ASSUME_YES" -eq 0 ]; then
    printf "${C_YEL}"
    cat <<EOF
  ┌────────────────────────────────────────────────────────────┐
  │  REI ICE // MAGI SYSTEM                                    │
  │  Distro detectada: ${PRETTY_NAME:-desconocida}
  │  Se instalaran paquetes, configuraciones y temas.          │
  │  Tus archivos actuales se respaldan en ~/.config-backup-*  │
  └────────────────────────────────────────────────────────────┘
EOF
    printf "${C_RESET}"
    read -r -p "¿Continuar? [s/N] " answer
    [[ "$answer" =~ ^([sSyY]|si|sí)$ ]] || die "Cancelado."
fi

# ── Localizar el repositorio (clonar si viene de curl | bash) ──────────
SRC_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    cand="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    [ -d "$cand/config" ] && SRC_DIR="$cand"
fi

if [ -z "$SRC_DIR" ]; then
    CACHE="$HOME/.cache/rei-ice-dotfiles"
    log "Descargando repositorio en $CACHE ..."
    if [ -d "$CACHE/.git" ]; then
        git -C "$CACHE" pull --ff-only --quiet || true
    else
        mkdir -p "$(dirname "$CACHE")"
        git clone --depth=1 --branch "$BRANCH" "$REPO_URL" "$CACHE" \
            || die "No se pudo clonar $REPO_URL (revisa tu usuario/repositorio en REI_REPO_URL)."
    fi
    SRC_DIR="$CACHE"
fi

[ -d "$SRC_DIR/config" ] || die "Repositorio incompleto: falta $SRC_DIR/config"

# ── sudo (solo si se instalan paquetes del sistema) ────────────────────
SUDO=""
SUDO_KEEPALIVE=""
if [ "$WITH_PACKAGES" -eq 1 ] && [ "$(id -u)" -ne 0 ]; then
    SUDO="sudo"
    sudo -v || die "Se necesitan permisos de sudo."
    ( while true; do sudo -n true; sleep 60; kill -0 "$$" 2>/dev/null || exit; done ) 2>/dev/null &
    SUDO_KEEPALIVE=$!
    trap 'kill "$SUDO_KEEPALIVE" 2>/dev/null || true' EXIT
fi

# ── Utilidades de paquetes ─────────────────────────────────────────────
read_list() { grep -vE '^[[:space:]]*(#|$)' "$1" | sed 's/[[:space:]]*$//' || true; }

version_lt() { # version_lt A B  => A < B
    [ -n "${1:-}" ] || return 1
    [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -n1)" != "$2" ]
}

# ═══════════════════════════════════════════════════════════════════════
#  ARCH / CACHYOS
# ═══════════════════════════════════════════════════════════════════════
install_arch() {
    log "Instalando paquetes de los repositorios oficiales..."
    local avail=() missing=()
    while IFS= read -r pkg; do
        if pacman -Si "$pkg" >/dev/null 2>&1; then avail+=("$pkg"); else missing+=("$pkg"); fi
    done < <(read_list "$SRC_DIR/packages/pacman.txt")

    if [ "${#avail[@]}" -gt 0 ]; then
        $SUDO pacman -S --needed --noconfirm "${avail[@]}" \
            || warn "Algun paquete fallo; revisa la salida de pacman."
    fi
    [ "${#missing[@]}" -eq 0 ] || warn "No encontrados en los repos: ${missing[*]}"

    if [ "$WITH_PLASMA" -eq 1 ]; then
        log "Instalando Plasma (tema REI ICE para KDE)..."
        $SUDO pacman -S --needed --noconfirm plasma-meta kde-gtk-config \
            || warn "Plasma no se pudo instalar por completo."
    fi

    if [ "$WITH_AUR" -eq 1 ]; then
        if ! command -v paru >/dev/null 2>&1; then
            log "paru no esta instalado; intentando instalarlo desde los repos..."
            $SUDO pacman -S --needed --noconfirm paru base-devel || true
        fi

        if command -v paru >/dev/null 2>&1; then
            log "Instalando paquetes AUR (eww se compila; puede tardar)..."
            local aur_avail=()
            while IFS= read -r pkg; do
                if paru -Si "$pkg" >/dev/null 2>&1; then aur_avail+=("$pkg"); fi
            done < <(read_list "$SRC_DIR/packages/aur.txt")

            if [ "${#aur_avail[@]}" -gt 0 ]; then
                paru -S --needed --noconfirm --sudoloop "${aur_avail[@]}" \
                    || warn "Algun paquete AUR fallo. Puedes reintentar: paru -S ${aur_avail[*]}"
            fi
        else
            warn "paru no disponible; se omiten los paquetes AUR."
        fi
    else
        warn "AUR omitido (--no-aur). eww no se instalara (los widgets MAGI lo necesitan)."
    fi
}

# ═══════════════════════════════════════════════════════════════════════
#  NOBARA / FEDORA
# ═══════════════════════════════════════════════════════════════════════
enable_copr() {
    local repo="$1"
    if $SUDO dnf copr enable -y "$repo" >/dev/null 2>&1; then
        log "COPR activado: $repo"
        return 0
    fi
    warn "No se pudo activar el COPR $repo"
    return 1
}

dnf_install_all() {
    local -a list=("$@")
    [ "${#list[@]}" -gt 0 ] || return 0
    if $SUDO dnf install -y --skip-broken --setopt=install_weak_deps=False "${list[@]}"; then
        return 0
    fi
    warn "La instalacion conjunta fallo; reintentando paquete por paquete..."
    local p
    for p in "${list[@]}"; do
        $SUDO dnf install -y "$p" || warn "Omitido (no disponible): $p"
    done
}

install_fedora() {
    # dnf5 (Fedora 41+) necesita dnf5-plugins para `dnf copr`. En dnf4 el
    # paquete equivalente es dnf-plugins-core. Se prueban por separado para
    # que el fallo de uno no impida instalar el otro.
    $SUDO dnf install -y dnf5-plugins >/dev/null 2>&1 \
        || $SUDO dnf install -y dnf-plugins-core >/dev/null 2>&1 \
        || warn "No se pudieron instalar los plugins de dnf/copr."

    log "Activando COPRs para Hyprland y complementos..."
    while IFS= read -r repo; do
        [ -n "$repo" ] || continue
        case "$repo" in
            sdegler/hyprland)
                enable_copr "$repo" || enable_copr "nett00n/hyprland" \
                    || warn "Sin COPR de Hyprland; se intentara con los repos de Nobara/Fedora." ;;
            *) enable_copr "$repo" || true ;;
        esac
    done < <(read_list "$SRC_DIR/packages/copr.txt")

    log "Actualizando metadatos de dnf..."
    $SUDO dnf makecache -y >/dev/null 2>&1 || true

    log "Instalando paquetes de Fedora/Nobara (puede tardar)..."
    local pkgs=()
    while IFS= read -r pkg; do pkgs+=("$pkg"); done < <(read_list "$SRC_DIR/packages/fedora.txt")
    dnf_install_all "${pkgs[@]}"

    # Noctalia es oficial en Fedora 44+. Si no esta, usar el COPR de LionHeartP.
    if ! command -v noctalia >/dev/null 2>&1; then
        warn "Noctalia no esta en los repos oficiales; probando el COPR lionheartp/Hyprland..."
        if enable_copr "lionheartp/Hyprland"; then
            $SUDO dnf install -y noctalia-git || warn "No se pudo instalar Noctalia."
        fi
    fi

    # Plasma opcional (Nobara suele traer KDE ya instalado).
    if [ "$WITH_PLASMA" -eq 1 ]; then
        log "Instalando Plasma (tema REI ICE para KDE)..."
        dnf_install_all plasma-desktop plasma-workspace kf6-kconfig qt6-qttools kde-gtk-config
    fi

    # Comprobaciones criticas. Si el COPR principal no tenia Hyprland para
    # esta version de Fedora/Nobara, se prueba el COPR alternativo.
    if ! command -v hyprland >/dev/null 2>&1 && ! command -v Hyprland >/dev/null 2>&1; then
        warn "Hyprland no se instalo; probando el COPR alternativo nett00n/hyprland..."
        if enable_copr "nett00n/hyprland"; then
            $SUDO dnf install -y hyprland uwsm xdg-desktop-portal-hyprland hyprpicker \
                || warn "El COPR alternativo tampoco pudo instalar Hyprland."
        fi
    fi
    command -v hyprland >/dev/null 2>&1 || command -v Hyprland >/dev/null 2>&1 \
        || die "Hyprland no se instalo. Activa el COPR sdegler/hyprland o nett00n/hyprland y reintenta."

    local hv
    hv="$(rpm -q --qf '%{VERSION}' hyprland 2>/dev/null || true)"
    if version_lt "$hv" "0.57"; then
        warn "Hyprland ${hv:-desconocido} es anterior a 0.57; la configuracion Lua puede no cargar."
        warn "Intentando hyprland-git desde el COPR..."
        $SUDO dnf install -y --allowerasing hyprland-git \
            || warn "No se pudo actualizar Hyprland. Actualiza el COPR sdegler/hyprland o nett00n/hyprland."
    fi

    command -v eww >/dev/null 2>&1 \
        || warn "eww no esta disponible: los widgets MAGI no arrancaran hasta instalarlo (COPR varlad/eww)."

    if command -v noctalia >/dev/null 2>&1; then
        ok "Noctalia instalado."
    else
        warn "Noctalia no esta instalado: la barra y los paneles no apareceran."
    fi
}

# ── Instalacion de paquetes ────────────────────────────────────────────
if [ "$WITH_PACKAGES" -eq 1 ]; then
    case "$DISTRO_FAMILY" in
        arch)   install_arch ;;
        fedora) install_fedora ;;
    esac
else
    warn "Paquetes omitidos (--no-packages)."
fi

# ── Flatpak (opcional) ──────────────────────────────────────────────────
if [ "$WITH_FLATPAK" -eq 1 ]; then
    if command -v flatpak >/dev/null 2>&1; then
        log "Preparando Flathub e instalando aplicaciones..."
        flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo || true
        while IFS= read -r app; do
            [ -n "$app" ] || continue
            flatpak install -y --noninteractive flathub "$app" || warn "Flatpak fallo: $app"
        done < <(read_list "$SRC_DIR/packages/flatpak.txt")
    else
        warn "flatpak no esta instalado; se omite (--no-flatpak para silenciar)."
    fi
fi

# ── Respaldo de configuraciones existentes ─────────────────────────────
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.config-backup-rei-$STAMP"

backup_path() {
    local target="$1"
    [ -e "$target" ] || [ -L "$target" ] || return 0
    local rel="${target#"$HOME"/}"
    mkdir -p "$BACKUP/$(dirname "$rel")"
    mv "$target" "$BACKUP/$rel"
}

log "Respaldando configuracion existente en $BACKUP ..."
mkdir -p "$BACKUP"

# ── Copiar configuraciones ─────────────────────────────────────────────
log "Instalando configuraciones en ~/.config ..."
for entry in "$SRC_DIR"/config/*; do
    name="$(basename "$entry")"
    [ "$name" = "autostart" ] && [ "$WITH_PLASMA" -eq 0 ] && continue

    target="$HOME/.config/$name"
    backup_path "$target"
    mkdir -p "$(dirname "$target")"
    cp -a "$entry" "$target"
done

# qt6ct guarda la ruta de su esquema de colores con $USER; se resuelve a la
# ruta real para que funcione con cualquier nombre de usuario y distro.
QT6CT_CONF="$HOME/.config/qt6ct/qt6ct.conf"
if [ -f "$QT6CT_CONF" ]; then
    sed -i "s|/home/\$USER|${HOME//&/\\&}|g" "$QT6CT_CONF"
fi

# Scripts
log "Instalando scripts en ~/.local/bin ..."
mkdir -p "$HOME/.local/bin"
for f in "$SRC_DIR"/local/bin/*; do
    backup_path "$HOME/.local/bin/$(basename "$f")"
    cp -a "$f" "$HOME/.local/bin/"
    chmod +x "$HOME/.local/bin/$(basename "$f")"
done

# Datos: tema Plasma, colores, extras
mkdir -p "$HOME/.local/share"
for d in "$SRC_DIR"/local/share/*; do
    name="$(basename "$d")"
    [ "$name" = "rei-ice" ] && [ "$WITH_PLASMA" -eq 0 ] && continue
    backup_path "$HOME/.local/share/$name"
    cp -a "$d" "$HOME/.local/share/$name"
done

if [ -d "$SRC_DIR/extras/rei-ayanami" ]; then
    backup_path "$HOME/.local/share/rei-ayanami"
    cp -a "$SRC_DIR/extras/rei-ayanami" "$HOME/.local/share/rei-ayanami"
fi

# Fuentes incluidas (Rajdhani, OFL)
if [ -d "$SRC_DIR/fonts" ]; then
    log "Instalando fuentes en ~/.local/share/fonts ..."
    mkdir -p "$HOME/.local/share/fonts"
    for fam in "$SRC_DIR"/fonts/*; do
        [ -d "$fam" ] || continue
        backup_path "$HOME/.local/share/fonts/$(basename "$fam")"
        cp -a "$fam" "$HOME/.local/share/fonts/"
    done
fi

# Fondos de pantalla
PICTURES="$(xdg-user-dir PICTURES 2>/dev/null || true)"
[ -n "$PICTURES" ] && [ "$PICTURES" != "$HOME" ] || PICTURES="$HOME/Pictures"
log "Copiando fondos a $PICTURES/MAGI ..."
mkdir -p "$PICTURES/MAGI"
cp -a "$SRC_DIR"/wallpapers/*.png "$PICTURES/MAGI/" 2>/dev/null || true
cp -a "$SRC_DIR"/wallpapers/*.gif "$PICTURES/MAGI/" 2>/dev/null || true

# ── Deteccion de monitores ─────────────────────────────────────────────
detect_monitors() {
    local f name
    for f in /sys/class/drm/card*-*/status; do
        [ -r "$f" ] || continue
        [ "$(cat "$f" 2>/dev/null)" = "connected" ] || continue
        name="$(basename "$(dirname "$f")")"
        name="${name#card*-}"
        case "$name" in eDP*|LVDS*|DSI*) echo "0 $name" ;;
                       DP*|DisplayPort*) echo "1 $name" ;;
                       HDMI*) echo "2 $name" ;;
                       *) echo "3 $name" ;; esac
    done | sort -n -k1,1 | awk '{print $2}' | awk '!seen[$0]++'
}

mapfile -t MONITORS < <(detect_monitors)
if [ "${#MONITORS[@]}" -eq 0 ]; then
    MONITORS=("eDP-1")
    warn "No se detectaron monitores; usando eDP-1 como principal (edita variables.lua si hace falta)."
fi

M1="${MONITORS[0]}"
M2="${MONITORS[1]:-$M1}"
M3="${MONITORS[2]:-$M1}"
log "Monitor principal: $M1"

VARS="$HOME/.config/hypr/config/variables.lua"
if [ -f "$VARS" ]; then
    sed -i "s/__MONITOR1__/$M1/g; s/__MONITOR2__/$M2/g; s/__MONITOR3__/$M3/g" "$VARS"
fi

MONCFG="$HOME/.config/hypr/config/monitors.lua"
if [ -f "$MONCFG" ]; then
    {
        printf '\n-- Monitores detectados por el instalador el %s\n' "$(date '+%F %T')"
        for m in "${MONITORS[@]}"; do
            printf 'hl.monitor({ output = "%s", mode = "preferred", position = "auto", scale = "1" })\n' "$m"
        done
    } >>"$MONCFG"
fi

# ── Ajustes segun la distro / sesion ───────────────────────────────────
# Si no existe una sesion gestionada por uwsm, lanzar apps con uwsm fallaria.
if command -v uwsm >/dev/null 2>&1 && [ -f /usr/share/wayland-sessions/hyprland-uwsm.desktop ]; then
    SESSION_HINT="Hyprland (uwsm-managed)"
else
    SESSION_HINT="Hyprland"
    BINDS="$HOME/.config/hypr/config/binds.lua"
    if [ -f "$BINDS" ]; then
        sed -i 's|local launchPrefix = "uwsm app -- "|local launchPrefix = ""|' "$BINDS"
    fi
fi

# ── Plantillas con rutas personales ────────────────────────────────────
if command -v python3 >/dev/null 2>&1; then
    python3 - "$HOME/.local/share/rei-ice/panel.js" "$PICTURES" <<'PY' 2>/dev/null || true
import pathlib, sys
p = pathlib.Path(sys.argv[1]); pics = sys.argv[2]
if p.is_file():
    p.write_text(p.read_text().replace("__PICTURES__", pics))
PY
    python3 - "$HOME/.config/autostart/rei-ice-plasma.desktop" "$HOME" <<'PY' 2>/dev/null || true
import pathlib, sys
p = pathlib.Path(sys.argv[1]); home = sys.argv[2]
if p.is_file():
    p.write_text(p.read_text().replace("__HOME__", home))
PY
else
    sed -i "s|__PICTURES__|$PICTURES|g" "$HOME/.local/share/rei-ice/panel.js" 2>/dev/null || true
    sed -i "s|__HOME__|$HOME|g" "$HOME/.config/autostart/rei-ice-plasma.desktop" 2>/dev/null || true
fi
chmod +x "$HOME/.local/share/rei-ice/apply-plasma.sh" 2>/dev/null || true

# ── Prompt Pure para Fish (si el sistema no lo trae) ───────────────────
# Arch/CachyOS lo instala como fish-pure-prompt. En Fedora/Nobara no existe
# el paquete, asi que se instala con Fisher solo si falta.
if [ "$WITH_PACKAGES" -eq 1 ] && command -v fish >/dev/null 2>&1; then
    if ! fish -c 'functions -q _pure' >/dev/null 2>&1; then
        log "Instalando el prompt Pure para Fish..."
        fish -c 'curl -fsSL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source; and fisher install pure-fish/pure' >/dev/null 2>&1 \
            || warn "No se pudo instalar Pure; Fish usara su prompt por defecto."
    fi
fi

# qt6ct ya tiene la ruta de usuario resuelta; solo se refresca la cache.
fc-cache -f >/dev/null 2>&1 || true

# ── Resumen ─────────────────────────────────────────────────────────────
ok "Configuracion instalada."
printf '\n'
printf "  ${C_DIM}Distro:${C_RESET}   %s (%s)\n" "${PRETTY_NAME:-desconocida}" "$DISTRO_FAMILY"
printf "  ${C_DIM}Respaldo:${C_RESET} %s\n" "$BACKUP"
printf "  ${C_DIM}Fondos:${C_RESET}   %s/MAGI\n" "$PICTURES"
printf "  ${C_DIM}Monitor:${C_RESET}  %s\n" "$M1"
printf "  ${C_DIM}Sesion:${C_RESET}   %s\n" "$SESSION_HINT"
printf '\n'
printf "  ${C_CYAN}Siguiente paso:${C_RESET} cierra sesion y entra a ${C_OK}%s${C_RESET}.\n" "$SESSION_HINT"
printf "  En el primer inicio se aplican la paleta REI, las plantillas y los fondos.\n"
printf "  Si algo no se aplica, ejecuta: ${C_CYAN}~/.local/bin/rei-ice-first-run${C_RESET} y reinicia eww:\n"
printf "  ${C_CYAN}~/.local/bin/magi-autostart${C_RESET}\n"
printf '\n'
printf "  ${C_DIM}Atajos: SUPER+Return terminal · SUPER+Space lanzador · SUPER+Q cerrar\n"
printf "  SUPER+P captura de color · Print region · SUPER+Print pantalla completa${C_RESET}\n\n"

if [ "$WITH_PLASMA" -eq 1 ]; then
    printf "  Plasma: el tema REI ICE se aplica al iniciar la sesion de KDE.\n"
    printf "  Manual: %s\n\n" "~/.local/share/rei-ice/apply-plasma.sh"
fi
