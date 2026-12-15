#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════
#  REI ICE // MAGI SYSTEM
#  Instalador para CachyOS / Arch Linux / Archcraft y Nobara / Fedora
#  Hyprland + Noctalia + eww/MAGI + Plasma opcional
#
#  Uso (una linea):
#    bash -c "$(curl -fsSL https://raw.githubusercontent.com/YepezGD/rei-ice-dotfiles/main/install.sh)"
#
#  Opciones:
#    --no-packages   No instalar paquetes (solo copiar configuracion)
#    --no-aur        (Arch) No instalar paquetes AUR (eww)
#    --no-flatpak    No instalar Flatpaks
#    --with-plasma   Instalar Plasma y el tema REI ICE para KDE
#    --no-app-themes    No aplicar temas de Brave/Discord/OBS/WhatsApp/Telegram
#    --no-system-theme  No instalar temas de GRUB/Plymouth/login
#    --with-nvidia   Instalar drivers NVIDIA y configurar GPU (solo si se pide)
#    --with-nvidia=hybrid|primary  Forzar modo hibrido o NVIDIA principal
#    --no-nvidia     No tocar los drivers NVIDIA (por defecto)
#    --yes           Sin preguntas
# ═══════════════════════════════════════════════════════════════════════
set -euo pipefail

REPO_URL="${REI_REPO_URL:-https://github.com/YepezGD/rei-ice-dotfiles.git}"
BRANCH="${REI_BRANCH:-main}"

WITH_PACKAGES=1
WITH_AUR=1
WITH_FLATPAK=1
WITH_PLASMA=0
WITH_SYSTEM_THEME=1
WITH_BOOT_THEME=1
WITH_LOGIN_THEME=1
WITH_APP_THEMES=1
ASSUME_YES=0
NVIDIA_REQ=""
NVIDIA_DISABLE=0
NVIDIA_MODE="${REI_NVIDIA_MODE:-auto}"

while [ "$#" -gt 0 ]; do
    arg="$1"
    case "$arg" in
        --no-packages) WITH_PACKAGES=0 ;;
        --no-aur)      WITH_AUR=0 ;;
        --no-flatpak)  WITH_FLATPAK=0 ;;
        --with-plasma) WITH_PLASMA=1 ;;
        --with-boot-theme)  WITH_BOOT_THEME=1; WITH_SYSTEM_THEME=1 ;;
        --no-boot-theme)    WITH_BOOT_THEME=0 ;;
        --with-login-theme) WITH_LOGIN_THEME=1; WITH_SYSTEM_THEME=1 ;;
        --no-login-theme)   WITH_LOGIN_THEME=0 ;;
        --with-system-theme) WITH_SYSTEM_THEME=1; WITH_BOOT_THEME=1; WITH_LOGIN_THEME=1 ;;
        --no-system-theme)   WITH_SYSTEM_THEME=0; WITH_BOOT_THEME=0; WITH_LOGIN_THEME=0 ;;
        --with-app-themes) WITH_APP_THEMES=1 ;;
        --no-app-themes)   WITH_APP_THEMES=0 ;;
        --with-nvidia|--nvidia) NVIDIA_REQ=1; NVIDIA_MODE="${REI_NVIDIA_MODE:-auto}" ;;
        --with-nvidia=*) NVIDIA_REQ=1; NVIDIA_MODE="${arg#*=}" ;;
        --no-nvidia)   NVIDIA_REQ=0; NVIDIA_DISABLE=1 ;;
        --yes|-y)      ASSUME_YES=1 ;;
        -h|--help)
            cat <<'EOF'
REI ICE // MAGI SYSTEM — instalador para CachyOS / Arch / Archcraft y Nobara / Fedora

Uso:
  bash install.sh [opciones]

Opciones:
  --no-packages   No instalar paquetes (solo copiar configuracion)
  --no-aur        (Arch) No instalar paquetes AUR (eww)
  --no-flatpak    No instalar Flatpaks
  --with-plasma   Instalar Plasma y el tema REI ICE para KDE
  --no-boot-theme   No instalar el tema del menu de arranque (GRUB)
  --no-login-theme  No instalar el tema de inicio de sesion (SDDM/LightDM)
  --no-system-theme No instalar ningun tema de arranque ni login
  --no-app-themes   No aplicar los temas de Brave/Discord/OBS/WhatsApp/Telegram
  --with-app-themes Volver a aplicar los temas de aplicaciones
  --with-nvidia   Instalar drivers NVIDIA y configurar la GPU
  --with-nvidia=hybrid    Portatil: iGPU dibuja el escritorio, NVIDIA bajo demanda
  --with-nvidia=primary   NVIDIA dibuja todo el escritorio
  --no-nvidia     No tocar los drivers NVIDIA (por defecto)
  --yes, -y       Sin preguntas

Variables:
  REI_DISTRO=arch|fedora   Forzar la familia de distro (diagnostico)
  REI_NVIDIA_MODE=hybrid|primary  Modo NVIDIA por defecto
  REI_GPU=nvidia-580|nvidia-470|nvidia-open|none  Forzar deteccion de GPU
  REI_REPO_URL=<url>       Repositorio alternativo para clonar
  REI_BRANCH=<rama>        Rama a usar (por defecto main)

Los temas nunca modifican drivers, modulos ni parametros del kernel.
EOF
            exit 0 ;;
        *) echo "Opcion desconocida: $arg" >&2; exit 1 ;;
    esac
    shift
done

case "$NVIDIA_MODE" in
    auto|hybrid|primary) ;;
    *) echo "Modo NVIDIA invalido: $NVIDIA_MODE (usa hybrid o primary)." >&2; exit 1 ;;
esac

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
        die "No se encontro pacman ni dnf. Este instalador soporta CachyOS/Arch/Archcraft y Nobara/Fedora."
    fi
fi

case "$DISTRO_FAMILY" in
    arch|fedora) ;;
    *) die "REI_DISTRO invalido: $DISTRO_FAMILY (usa arch o fedora)." ;;
esac

case "$DISTRO_FAMILY" in
    arch)
        case "${ID:-} ${ID_LIKE:-}" in
            *archcraft*) log "Detectado Archcraft (base Arch)." ;;
            *cachyos*) log "Detectado CachyOS (base Arch)." ;;
            *arch*) log "Detectado Arch Linux." ;;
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

# ── Deteccion de GPU (Intel/AMD + NVIDIA hibrida) ──────────────────────
GPU_NVIDIA=0
GPU_IGPU=0
GPU_NAME=""
GPU_BRANCH=""
GPU_FORCED=0

detect_gpu() {
    local dev cls ven
    if [ -n "${REI_GPU:-}" ]; then
        GPU_FORCED=1
        case "$REI_GPU" in
            nvidia-580)  GPU_NVIDIA=1; GPU_BRANCH="580";  GPU_NAME="NVIDIA (forzada, rama 580xx)" ;;
            nvidia-470)  GPU_NVIDIA=1; GPU_BRANCH="470";  GPU_NAME="NVIDIA (forzada, rama 470xx)" ;;
            nvidia-open) GPU_NVIDIA=1; GPU_BRANCH="open"; GPU_NAME="NVIDIA (forzada, open)" ;;
            none)        GPU_NVIDIA=0 ;;
            *) warn "REI_GPU desconocido: $REI_GPU"; GPU_FORCED=0 ;;
        esac
    fi

    if [ "$GPU_FORCED" -eq 0 ]; then
        for dev in /sys/bus/pci/devices/*; do
            [ -r "$dev/class" ] || continue
            cls="$(cat "$dev/class" 2>/dev/null)"
            case "$cls" in 0x0300*|0x0302*|0x0380*) ;; *) continue ;; esac
            ven="$(cat "$dev/vendor" 2>/dev/null)"
            case "$ven" in
                0x10de) GPU_NVIDIA=1 ;;
                0x8086|0x1002) GPU_IGPU=1 ;;
            esac
        done
    fi

    [ "${REI_IGPU:-0}" = "1" ] && GPU_IGPU=1

    if command -v lspci >/dev/null 2>&1; then
        local lspci_name
        lspci_name="$(lspci 2>/dev/null \
            | grep -iE 'VGA compatible|3D controller|Display controller' \
            | grep -i nvidia | head -1 | sed 's/.*: //' || true)"
        [ -n "$lspci_name" ] && GPU_NAME="$lspci_name"
    fi

    [ "$GPU_NVIDIA" -eq 1 ] || return 0

    if [ -z "$GPU_BRANCH" ]; then
        # GTX 1050 (GP107) es Pascal: usa la rama legacy 580xx, no nvidia-open.
        case "$GPU_NAME" in
            *"RTX 50"*|*"RTX PRO"*|*B100*|*B200*)                         GPU_BRANCH="open" ;;
            *"RTX 40"*|*"RTX 6000 Ada"*|*L4*|*L40*)                      GPU_BRANCH="open" ;;
            *"RTX 30"*|*A100*|*A2000*|*A4000*|*A5000*|*A6000*|*"RTX A"*)   GPU_BRANCH="open" ;;
            *"GTX 16"*|*"RTX 20"*|*T400*|*T600*|*T1000*|*T2000*)           GPU_BRANCH="open" ;;
            *"GTX 10"*|*"GT 10"*|*MX1*|*MX2*|*MX3*|*"Quadro P"*|*"Tesla P"*|*"Titan Xp"*|*"Titan V"*|*GV100*)
                                                                          GPU_BRANCH="580" ;;
            *"GTX 9"*|*"GTX 750"*|*"GTX 745"*|*"Quadro M"*|*"Tesla M"*)   GPU_BRANCH="580" ;;
            *"GTX 7"*|*"GTX 6"*|*"GT 7"*|*"GT 6"*|*"Quadro K"*|*"Tesla K"*) GPU_BRANCH="470" ;;
            *)                                                            GPU_BRANCH="open" ;;
        esac
    fi
}

resolve_nvidia_mode() {
    case "$NVIDIA_MODE" in
        auto)
            if [ "$GPU_IGPU" -eq 1 ]; then NVIDIA_MODE="hybrid"; else NVIDIA_MODE="primary"; fi ;;
    esac
}

# ── Utilidades AUR (Arch / CachyOS / Archcraft) ────────────────────────
aur_helper() {
    local helper
    for helper in paru yay; do
        if command -v "$helper" >/dev/null 2>&1 && "$helper" --version >/dev/null 2>&1; then
            echo "$helper"
            return 0
        fi
    done
}

ensure_aur_helper() {
    local helper tmp
    helper="$(aur_helper)"
    if [ -n "$helper" ]; then echo "$helper"; return 0; fi

    # Archcraft trae yay; si esta roto o desactualizado, se reinstala desde
    # su propio repositorio antes de compilar nada.
    if command -v paru >/dev/null 2>&1 || command -v yay >/dev/null 2>&1; then
        log "El helper AUR no responde; intentando reinstalarlo desde los repos..."
        $SUDO pacman -S --needed --noconfirm paru >/dev/null 2>&1 \
            || $SUDO pacman -S --needed --noconfirm yay >/dev/null 2>&1 || true
        helper="$(aur_helper)"
        [ -n "$helper" ] && { echo "$helper"; return 0; }
    fi

    log "No hay helper AUR (paru/yay); instalando yay-bin..."
    $SUDO pacman -S --needed --noconfirm base-devel git >/dev/null 2>&1 || return 1
    tmp="$(mktemp -d)"
    if git clone --depth=1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin" \
        && ( cd "$tmp/yay-bin" && makepkg -si --noconfirm ); then
        rm -rf "$tmp"
        helper="$(aur_helper)"
        [ -n "$helper" ] && { echo "$helper"; return 0; }
    fi
    rm -rf "$tmp"
    return 1
}

aur_install() {
    local helper="$1"; shift
    [ "${#}" -gt 0 ] || return 0
    case "$helper" in
        paru) paru -S --needed --noconfirm --sudoloop "$@" ;;
        yay)  yay  -S --needed --noconfirm --sudoloop "$@" ;;
        *) return 1 ;;
    esac
}

aur_has() {
    local helper="$1" pkg="$2"
    "$helper" -Si "$pkg" >/dev/null 2>&1
}

multilib_enabled() {
    pacman -Sl multilib 2>/dev/null | grep -q '^multilib lib32-glibc '
}

# ═══════════════════════════════════════════════════════════════════════
#  ARCH / CACHYOS / ARCHCRAFT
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

    # Archcraft trae yay; CachyOS y Arch suelen traer paru. Se usa el que
    # exista y, si no hay ninguno, se compila yay-bin una sola vez.
    local helper=""
    if [ "$WITH_AUR" -eq 1 ]; then
        helper="$(ensure_aur_helper || true)"

        if [ -n "$helper" ]; then
            log "Usando helper AUR: $helper"
            log "Instalando paquetes AUR (eww se compila; puede tardar)..."
            local aur_avail=()
            while IFS= read -r pkg; do
                aur_has "$helper" "$pkg" && aur_avail+=("$pkg")
            done < <(read_list "$SRC_DIR/packages/aur.txt")

            if [ "${#aur_avail[@]}" -gt 0 ]; then
                aur_install "$helper" "${aur_avail[@]}" \
                    || warn "Algun paquete AUR fallo. Puedes reintentar: $helper -S ${aur_avail[*]}"
            fi
        else
            warn "No se pudo preparar un helper AUR; se omiten los paquetes AUR."
        fi
    else
        warn "AUR omitido (--no-aur). eww no se instalara (los widgets MAGI lo necesitan)."
    fi

    # Noctalia esta en los repos de Arch/CachyOS y en los de Archcraft. En
    # instantaneas antiguas de Archcraft puede faltar: se compila desde AUR.
    if ! command -v noctalia >/dev/null 2>&1; then
        if [ -z "$helper" ] && [ "$WITH_AUR" -eq 1 ]; then
            helper="$(ensure_aur_helper || true)"
        fi
        if [ -n "$helper" ]; then
            log "Noctalia no esta en los repos; instalando noctalia-git desde AUR..."
            aur_install "$helper" noctalia-git || warn "No se pudo instalar Noctalia desde AUR."
        else
            warn "Noctalia no esta instalado y no hay helper AUR disponible."
        fi
    fi

    # Bibata solo esta en los repos de CachyOS; en Arch/Archcraft se obtiene
    # del AUR.
    if ! pacman -Q bibata-cursor-theme >/dev/null 2>&1; then
        if [ -z "$helper" ] && [ "$WITH_AUR" -eq 1 ]; then
            helper="$(ensure_aur_helper || true)"
        fi
        if [ -n "$helper" ] && aur_has "$helper" bibata-cursor-theme; then
            log "Instalando cursores Bibata desde AUR..."
            aur_install "$helper" bibata-cursor-theme \
                || warn "No se pudieron instalar los cursores Bibata."
        fi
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

# ── NVIDIA en Arch / CachyOS / Archcraft ───────────────────────────────
NVIDIA_DRIVER_OK=0

install_nvidia_arch() {
    local branch="$GPU_BRANCH" helper="" k repo_branch=0
    local -a base_pkgs=(dkms) drv_pkgs=() aur_pkgs=() conflicts=(
        nvidia nvidia-lts nvidia-dkms nvidia-open nvidia-open-lts nvidia-open-dkms
        nvidia-utils lib32-nvidia-utils
        nvidia-580xx-dkms nvidia-580xx-utils lib32-nvidia-580xx-utils
        nvidia-470xx-dkms nvidia-470xx-utils lib32-nvidia-470xx-utils
    )

    log "Instalando driver NVIDIA (rama $branch) para ${GPU_NAME:-GPU NVIDIA}..."

    # CachyOS empaqueta las ramas legacy en su repo; Arch/Archcraft las tienen
    # en AUR. Se prefiere el repo cuando existe (paquetes firmados y sin compilar).
    if [ "$branch" = "580" ] || [ "$branch" = "470" ]; then
        if pacman -Si "nvidia-${branch}xx-dkms" >/dev/null 2>&1; then
            repo_branch=1
        else
            helper="$(ensure_aur_helper || true)"
            if [ -z "$helper" ]; then
                warn "No hay helper AUR; no se puede instalar la rama $branch. Se conserva el driver actual."
                return 1
            fi
        fi
    fi

    # Cabeceras de todos los kernels instalados: DKMS compila para cada uno.
    for k in $(pacman -Qq 2>/dev/null | grep -E '^(linux|linux-[a-z0-9-]+)$' \
        | grep -vE '^linux-(headers|api-headers|firmware|firmware-[a-z0-9-]+)$'); do
        pacman -Si "$k-headers" >/dev/null 2>&1 && base_pkgs+=("$k-headers")
    done

    # Quitar drivers en conflicto (p. ej. nvidia-open en una Pascal) antes de
    # instalar la rama correcta. Se hace paquete por paquete para no abortar.
    for k in "${conflicts[@]}"; do
        $SUDO pacman -Rdd --noconfirm "$k" >/dev/null 2>&1 || true
    done

    $SUDO pacman -S --needed --noconfirm "${base_pkgs[@]}" \
        || warn "No se pudieron instalar dkms/cabeceras; el driver puede no compilar."

    case "$branch" in
        580|470)
            if [ "$repo_branch" -eq 1 ]; then
                drv_pkgs=("nvidia-${branch}xx-dkms" "nvidia-${branch}xx-utils")
                pacman -Si "nvidia-${branch}xx-settings" >/dev/null 2>&1 \
                    && drv_pkgs+=("nvidia-${branch}xx-settings")
                multilib_enabled && pacman -Si "lib32-nvidia-${branch}xx-utils" >/dev/null 2>&1 \
                    && drv_pkgs+=("lib32-nvidia-${branch}xx-utils")
                log "Instalando NVIDIA ${branch}xx desde los repos..."
                $SUDO pacman -S --needed --noconfirm "${drv_pkgs[@]}" \
                    || warn "Fallo la instalacion de NVIDIA ${branch}xx desde los repos."
            else
                aur_pkgs=("nvidia-${branch}xx-dkms" "nvidia-${branch}xx-utils")
                aur_has "$helper" "nvidia-${branch}xx-settings" \
                    && aur_pkgs+=("nvidia-${branch}xx-settings")
                multilib_enabled && aur_pkgs+=("lib32-nvidia-${branch}xx-utils")
                log "Instalando NVIDIA ${branch}xx desde AUR (compilacion DKMS)..."
                aur_install "$helper" "${aur_pkgs[@]}" \
                    || warn "Fallo la instalacion de NVIDIA ${branch}xx desde AUR."
            fi ;;
        *)
            drv_pkgs=(nvidia-open-dkms nvidia-utils nvidia-settings)
            multilib_enabled && drv_pkgs+=(lib32-nvidia-utils)
            $SUDO pacman -S --needed --noconfirm "${drv_pkgs[@]}" \
                || warn "Fallo la instalacion de nvidia-open-dkms." ;;
    esac

    # PRIME Render Offload para portatiles hibridos (prime-run / rei-prime-run).
    $SUDO pacman -S --needed --noconfirm nvidia-prime >/dev/null 2>&1 \
        || warn "nvidia-prime no se pudo instalar; usa rei-prime-run."

    if pacman -Qq 2>/dev/null | grep -Eq '^(nvidia-(580xx|470xx)-dkms|nvidia-open-dkms|nvidia-dkms)$' \
        || command -v nvidia-smi >/dev/null 2>&1; then
        NVIDIA_DRIVER_OK=1
    fi
}

# ── NVIDIA en Nobara / Fedora ──────────────────────────────────────────
enable_rpmfusion() {
    local rel
    rel="$(rpm -E %fedora 2>/dev/null || true)"
    [ -n "$rel" ] || { warn "No se pudo determinar la version de Fedora."; return 1; }
    if rpm -q rpmfusion-nonfree-release >/dev/null 2>&1; then
        return 0
    fi
    log "Activando RPM Fusion (free y nonfree)..."
    $SUDO dnf install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${rel}.noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${rel}.noarch.rpm" \
        || { warn "No se pudo activar RPM Fusion."; return 1; }
}

install_nvidia_fedora() {
    local branch="$GPU_BRANCH" kver
    local -a pkgs=(akmods)

    log "Instalando driver NVIDIA (rama $branch) para ${GPU_NAME:-GPU NVIDIA}..."
    enable_rpmfusion || true

    kver="$(uname -r)"
    $SUDO dnf install -y "kernel-devel-${kver}" >/dev/null 2>&1 \
        || $SUDO dnf install -y kernel-devel >/dev/null 2>&1 \
        || warn "No se pudo instalar kernel-devel; akmods podria fallar."

    case "$branch" in
        580) pkgs+=(akmod-nvidia-580xx xorg-x11-drv-nvidia-580xx-cuda) ;;
        470) pkgs+=(akmod-nvidia-470xx xorg-x11-drv-nvidia-470xx-cuda) ;;
        *)   pkgs+=(akmod-nvidia xorg-x11-drv-nvidia-cuda) ;;
    esac

    dnf_install_all "${pkgs[@]}"

    if [ "$branch" = "580" ] && ! rpm -q akmod-nvidia-580xx >/dev/null 2>&1; then
        warn "RPM Fusion no tiene akmod-nvidia-580xx para esta version; probando akmod-nvidia."
        dnf_install_all akmod-nvidia xorg-x11-drv-nvidia-cuda
    fi

    command -v akmods >/dev/null 2>&1 && $SUDO akmods --force >/dev/null 2>&1 || true

    if rpm -qa 2>/dev/null | grep -Eq '^(akmod-nvidia-(580xx|470xx)|akmod-nvidia)-[0-9]'; then
        NVIDIA_DRIVER_OK=1
    fi
}

# ── Configuracion NVIDIA por usuario y del sistema ─────────────────────
configure_nvidia_user() {
    local mode="$1" gpu_lua="$HOME/.config/hypr/config/gpu.lua"

    mkdir -p "$HOME/.config/hypr/config" "$HOME/.config/uwsm/env.d" "$HOME/.config/environment.d"

    if [ "$mode" = "primary" ]; then
        cat >"$gpu_lua" <<'EOF'
-- REI ICE // NVIDIA como GPU principal (generado por install.sh)
-- La sesion uwsm tambien recibe estas variables desde ~/.config/uwsm/env.d.
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
hl.env("XDG_SESSION_TYPE", "wayland")
EOF
        cat >"$HOME/.config/uwsm/env.d/90-rei-nvidia" <<'EOF'
# REI ICE // NVIDIA como GPU principal
export GBM_BACKEND=nvidia-drm
export __GLX_VENDOR_LIBRARY_NAME=nvidia
export LIBVA_DRIVER_NAME=nvidia
export NVD_BACKEND=direct
export XDG_SESSION_TYPE=wayland
EOF
        cat >"$HOME/.config/environment.d/90-rei-nvidia.conf" <<'EOF'
GBM_BACKEND=nvidia-drm
__GLX_VENDOR_LIBRARY_NAME=nvidia
LIBVA_DRIVER_NAME=nvidia
NVD_BACKEND=direct
XDG_SESSION_TYPE=wayland
EOF
        ok "NVIDIA configurado como GPU principal."
    else
        cat >"$gpu_lua" <<'EOF'
-- REI ICE // Portatil hibrido Intel/AMD + NVIDIA (generado por install.sh)
--
-- El escritorio se dibuja en la iGPU (menos consumo y sin pantallas negras).
-- Para ejecutar un programa con la NVIDIA:
--
--   rei-prime-run <programa>        (incluido en ~/.local/bin)
--   prime-run <programa>            (si instalaste nvidia-prime)
--
-- Para forzar NVIDIA como GPU principal:
--   ./install.sh --with-nvidia=primary
EOF
        rm -f "$HOME/.config/uwsm/env.d/90-rei-nvidia" \
              "$HOME/.config/environment.d/90-rei-nvidia.conf"
        ok "Modo hibrido configurado: iGPU dibuja el escritorio y NVIDIA se usa con rei-prime-run."
    fi
}

configure_nvidia_system_arch() {
    log "Configurando nvidia-drm (modeset) e initramfs..."
    printf 'options nvidia_drm modeset=1 fbdev=1\n' \
        | $SUDO tee /etc/modprobe.d/rei-nvidia.conf >/dev/null
    printf 'blacklist nouveau\noptions nouveau modeset=0\n' \
        | $SUDO tee /etc/modprobe.d/rei-nouveau.conf >/dev/null

    # Drop-in de mkinitcpio: no se toca /etc/mkinitcpio.conf.
    $SUDO mkdir -p /etc/mkinitcpio.conf.d
    printf 'MODULES+=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)\n' \
        | $SUDO tee /etc/mkinitcpio.conf.d/rei-nvidia.conf >/dev/null
    $SUDO mkinitcpio -P \
        || warn "mkinitcpio fallo; ejecuta 'sudo mkinitcpio -P' antes de reiniciar."
}

configure_nvidia_system_fedora() {
    log "Configurando nvidia-drm (modeset) y dracut..."
    printf 'options nvidia_drm modeset=1 fbdev=1\n' \
        | $SUDO tee /etc/modprobe.d/rei-nvidia.conf >/dev/null
    printf 'blacklist nouveau\noptions nouveau modeset=0\n' \
        | $SUDO tee /etc/modprobe.d/rei-nouveau.conf >/dev/null

    if command -v grubby >/dev/null 2>&1; then
        $SUDO grubby --update-kernel=ALL --args="nvidia_drm.modeset=1" \
            || warn "grubby fallo; agrega nvidia_drm.modeset=1 a la linea del kernel."
    else
        warn "Añade nvidia_drm.modeset=1 a la linea del kernel de tu gestor de arranque."
    fi

    command -v dracut >/dev/null 2>&1 && { $SUDO dracut -f --regenerate-all \
        || warn "dracut fallo; ejecuta 'sudo dracut -f --regenerate-all' antes de reiniciar."; }
}

# ── Deteccion de GPU y decision NVIDIA ─────────────────────────────────
# pciutils es necesario para leer el nombre comercial de la GPU; en Archcraft
# suele venir, pero se asegura antes de decidir la rama del driver.
if ! command -v lspci >/dev/null 2>&1 && [ "$WITH_PACKAGES" -eq 1 ]; then
    case "$DISTRO_FAMILY" in
        arch)   $SUDO pacman -S --needed --noconfirm pciutils >/dev/null 2>&1 || true ;;
        fedora) $SUDO dnf install -y pciutils >/dev/null 2>&1 || true ;;
    esac
fi

detect_gpu
resolve_nvidia_mode

ENABLE_NVIDIA=0
NVIDIA_ACTIVE=0
if [ "$GPU_NVIDIA" -eq 1 ]; then
    log "GPU NVIDIA detectada: ${GPU_NAME:-desconocida} (rama ${GPU_BRANCH})"

    if [ "$NVIDIA_DISABLE" -eq 1 ]; then
        log "Drivers NVIDIA omitidos (--no-nvidia)."
    elif [ "$NVIDIA_REQ" = "1" ]; then
        ENABLE_NVIDIA=1
    else
        warn "GPU NVIDIA detectada; no se toca el driver. Usa --with-nvidia solo si lo quieres instalar."
    fi
else
    [ "$NVIDIA_REQ" = "1" ] && warn "No se detecto GPU NVIDIA; se omite --with-nvidia."
fi

if [ "$ENABLE_NVIDIA" -eq 1 ] && [ "$GPU_NVIDIA" -eq 1 ]; then
    NVIDIA_ACTIVE=1
    if [ "$WITH_PACKAGES" -eq 1 ]; then
        case "$DISTRO_FAMILY" in
            arch)   install_nvidia_arch ;;
            fedora) install_nvidia_fedora ;;
        esac
    else
        warn "Paquetes omitidos: se configura NVIDIA pero no se instala el driver."
    fi

    # Si se pidio NVIDIA como principal pero el driver no quedo confirmado,
    # se deja el modo hibrido: forzar GBM sin driver puede dejar la sesion en negro.
    if [ "$NVIDIA_MODE" = "primary" ] && [ "$NVIDIA_DRIVER_OK" -eq 0 ] \
        && ! command -v nvidia-smi >/dev/null 2>&1; then
        warn "Driver NVIDIA no confirmado; se usara modo hibrido para evitar una pantalla negra."
        NVIDIA_MODE="hybrid"
    fi
fi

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

# Temas de arranque y login: se guardan junto a los demas datos para poder
# reaplicarlos despues con rei-system-theme sin volver a clonar el repo.
if [ -d "$SRC_DIR/extras/boot" ]; then
    REI_DATA="$HOME/.local/share/rei-ice"
    mkdir -p "$REI_DATA"
    backup_path "$REI_DATA/boot"
    mkdir -p "$REI_DATA/boot/assets"
    cp -a "$SRC_DIR/extras/boot/." "$REI_DATA/boot/"
    for f in limine-rei-1920x1080.png rei-ice-1920x1080.png; do
        [ -f "$SRC_DIR/wallpapers/$f" ] && cp -f "$SRC_DIR/wallpapers/$f" "$REI_DATA/boot/assets/$f"
    done
fi

# Copia de Kitty para poder reaplicar la configuracion con
# `rei-app-themes --kitty` (el instalador ya la deja en ~/.config/kitty).
if [ -d "$SRC_DIR/config/kitty" ]; then
    backup_path "$HOME/.local/share/rei-ice/kitty"
    mkdir -p "$HOME/.local/share/rei-ice"
    cp -a "$SRC_DIR/config/kitty" "$HOME/.local/share/rei-ice/kitty"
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

# ── Temas de aplicaciones ──────────────────────────────────────────────
if [ "$WITH_APP_THEMES" -eq 1 ]; then
    if [ -x "$HOME/.local/bin/rei-app-themes" ]; then
        log "Aplicando temas de Brave, Discord, OBS, WhatsApp y Telegram..."
        "$HOME/.local/bin/rei-app-themes" \
            || warn "Algun tema de aplicacion no se pudo aplicar; revisa la salida anterior."
    else
        warn "No se encontro rei-app-themes; se omiten los temas de aplicaciones."
    fi
else
    log "Temas de aplicaciones omitidos (--no-app-themes)."
fi

# ── Tema de arranque y pantalla de inicio ──────────────────────────────
if [ "$WITH_SYSTEM_THEME" -eq 1 ]; then
    if [ -x "$HOME/.local/bin/rei-system-theme" ]; then
        THEME_ARGS=()
        [ "$WITH_BOOT_THEME" -eq 1 ]  || THEME_ARGS+=(--no-boot)
        [ "$WITH_LOGIN_THEME" -eq 1 ] || THEME_ARGS+=(--no-login)
        log "Instalando el tema de arranque y login (GRUB/Plymouth/SDDM)..."
        "$HOME/.local/bin/rei-system-theme" "${THEME_ARGS[@]}" \
            || warn "El tema del sistema no se pudo aplicar por completo."
    else
        warn "No se encontro rei-system-theme; se omiten arranque y login."
    fi
else
    log "Temas de arranque y login omitidos (--no-system-theme)."
fi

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

# ── NVIDIA: configuracion de usuario y del sistema ─────────────────────
if [ "$NVIDIA_ACTIVE" -eq 1 ]; then
    configure_nvidia_user "$NVIDIA_MODE"
    if [ "$WITH_PACKAGES" -eq 1 ] && [ "$NVIDIA_DRIVER_OK" -eq 1 ]; then
        case "$DISTRO_FAMILY" in
            arch)   configure_nvidia_system_arch ;;
            fedora) configure_nvidia_system_fedora ;;
        esac
    else
        warn "Driver NVIDIA no confirmado: no se modifico el arranque. Revisa 'nvidia-smi' tras reiniciar."
    fi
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
printf "  ${C_DIM}Kitty:${C_RESET}    ~/.config/kitty (tema noctalia REI)\n"
if [ "$WITH_APP_THEMES" -eq 1 ]; then
    printf "  ${C_DIM}Temas:${C_RESET}    Brave, Discord, OBS, WhatsApp y Telegram\n"
fi
if [ "$WITH_SYSTEM_THEME" -eq 1 ]; then
    printf "  ${C_DIM}Arranque:${C_RESET} GRUB/Plymouth/login (si el equipo lo permite)\n"
fi
if [ "$NVIDIA_ACTIVE" -eq 1 ]; then
    printf "  ${C_DIM}GPU:${C_RESET}      NVIDIA rama %s, modo %s\n" "$GPU_BRANCH" "$NVIDIA_MODE"
fi
printf '\n'
printf "  ${C_CYAN}Siguiente paso:${C_RESET} cierra sesion y entra a ${C_OK}%s${C_RESET}.\n" "$SESSION_HINT"
printf "  En el primer inicio se aplican la paleta REI, las plantillas y los fondos.\n"
printf "  Si algo no se aplica, ejecuta: ${C_CYAN}~/.local/bin/rei-ice-first-run${C_RESET} y reinicia eww:\n"
printf "  ${C_CYAN}~/.local/bin/magi-autostart${C_RESET}\n"
printf '\n'
printf "  ${C_DIM}Atajos: SUPER+Return terminal · SUPER+Space lanzador · SUPER+Q cerrar\n"
printf "  SUPER+P captura de color · Print region · SUPER+Print pantalla completa${C_RESET}\n\n"

if [ "$NVIDIA_ACTIVE" -eq 1 ]; then
    printf "  ${C_YEL}NVIDIA:${C_RESET} reinicia el equipo para cargar nvidia-drm y el driver %s.\n" "$GPU_BRANCH"
    if [ "$NVIDIA_MODE" = "hybrid" ]; then
        printf "  El escritorio usa la iGPU. Para abrir algo con la NVIDIA:\n"
        printf "    ${C_CYAN}rei-prime-run <programa>${C_RESET}   (o prime-run si esta instalado)\n"
    else
        printf "  NVIDIA dibuja todo el escritorio. Verifica con: ${C_CYAN}hyprctl systeminfo${C_RESET}\n"
    fi
    printf "  Comprueba el driver con: ${C_CYAN}nvidia-smi${C_RESET}\n\n"
fi

if [ "$WITH_PLASMA" -eq 1 ]; then
    printf "  Plasma: el tema REI ICE se aplica al iniciar la sesion de KDE.\n"
    printf "  Manual: %s\n\n" "~/.local/share/rei-ice/apply-plasma.sh"
fi

if [ "$WITH_SYSTEM_THEME" -eq 1 ]; then
    printf "  ${C_DIM}Tema de arranque/login:${C_RESET} se vera al reiniciar.\n"
    printf "  Reaplicar o cambiar solo una parte: ${C_CYAN}rei-system-theme --boot|--login|--plymouth${C_RESET}\n"
    printf "  Los originales quedan como ${C_DIM}*.bak-rei${C_RESET}; no se toco el kernel ni los drivers.\n\n"
fi

if [ "$WITH_APP_THEMES" -eq 1 ]; then
    printf "  ${C_DIM}Temas de apps:${C_RESET} abre Brave y WhatsApp desde el menu (lanzadores REI).\n"
    printf "  Discord usa Vencord; abre OBS (o reinicialo) para ver su tema.\n"
    printf "  Telegram: envia el .tdesktop-theme a Mensajes guardados y pulsa «Apply this theme».\n"
    printf "  Reaplicar: ${C_CYAN}rei-app-themes${C_RESET} · detalle: ${C_DIM}~/.local/share/rei-ayanami/README.md${C_RESET}\n\n"
fi
