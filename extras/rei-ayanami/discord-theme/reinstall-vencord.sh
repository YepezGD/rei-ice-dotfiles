#!/usr/bin/env bash
# Rei Ayanami // REI ICE
# Reaplica el parche de Vencord a la instalación de Discord más reciente.
# Úsalo después de que Discord se actualice (rompe el parche y desaparece el tema).
#
# Uso:
#   ./reinstall-vencord.sh            # cierra Discord si está abierto y reparcha
#   ./reinstall-vencord.sh --force    # no pregunta, cierra Discord sin confirmar
#   ./reinstall-vencord.sh --no-close # falla si Discord está abierto
set -euo pipefail

REPO="Vencord/Installer"
BASE_DIR="$HOME/.local/share/rei-ayanami/discord-theme"
BIN_DIR="$BASE_DIR/bin"
INSTALLER="$BIN_DIR/VencordInstallerCli-linux"
THEME_NAME="ReiAyanami.theme.css"
THEME_SRC="$BASE_DIR/$THEME_NAME"
THEME_DST="$HOME/.config/Vencord/themes/$THEME_NAME"
SETTINGS="$HOME/.config/Vencord/settings/settings.json"

FORCE=0
NO_CLOSE=0
for arg in "$@"; do
    case "$arg" in
        --force)    FORCE=1 ;;
        --no-close) NO_CLOSE=1 ;;
        -h|--help)
            cat <<'EOF'
Rei Ayanami // REI ICE
Reaplica el parche de Vencord a la instalación de Discord más reciente.
Úsalo después de que Discord se actualice (rompe el parche y desaparece el tema).

Uso:
  ./reinstall-vencord.sh            # cierra Discord si está abierto y reparcha
  ./reinstall-vencord.sh --force    # no pregunta, cierra Discord sin confirmar
  ./reinstall-vencord.sh --no-close # falla si Discord está abierto
EOF
            exit 0
            ;;
        *)
            echo "Opción desconocida: $arg" >&2
            exit 2
            ;;
    esac
done

say()  { printf '\033[38;5;39m>>\033[0m %s\n' "$*"; }
warn() { printf '\033[38;5;203m!!\033[0m %s\n' "$*" >&2; }
die()  { warn "$*"; exit 1; }

# --- 1. localizar la instalación de Discord más reciente ------------------
shopt -s nullglob
apps=( "$HOME"/.config/discord/app-* )
shopt -u nullglob
[ "${#apps[@]}" -gt 0 ] || die "No encuentro ninguna instalación en ~/.config/discord/app-*"

APP_DIR="$(printf '%s\n' "${apps[@]}" | sort -V | tail -1)"
[ -f "$APP_DIR/resources/app.asar" ] || die "No existe $APP_DIR/resources/app.asar"

say "Instalación de Discord: $APP_DIR"

# --- 2. asegurar el instalador de Vencord --------------------------------
mkdir -p "$BIN_DIR"
if [ ! -x "$INSTALLER" ]; then
    say "Descargando VencordInstallerCli (última release)..."
    URL="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" \
        | python3 -c 'import json,sys
d=json.load(sys.stdin)
a=next(x for x in d.get("assets",[]) if x["name"]=="VencordInstallerCli-linux")
print(a["browser_download_url"])')" || die "No pude obtener la URL del instalador"
    curl -fsSL --max-time 120 -o "$INSTALLER" "$URL" || die "Falló la descarga"
    chmod +x "$INSTALLER"
fi
say "Instalador: $INSTALLER"

# --- 3. cerrar Discord si hace falta -------------------------------------
main_pids() {
    pgrep -f '/\.config/discord/app-.*/Discord' 2>/dev/null | while read -r pid; do
        tr '\0' ' ' <"/proc/$pid/cmdline" 2>/dev/null | grep -q -- '--type=' || echo "$pid"
    done
}

PIDS="$(main_pids || true)"
if [ -n "$PIDS" ]; then
    if [ "$NO_CLOSE" -eq 1 ]; then
        die "Discord está abierto. Ciérralo y vuelve a ejecutar el script."
    fi
    if [ "$FORCE" -ne 1 ]; then
        warn "Discord está abierto (PID: $(echo $PIDS)). Se cerrará para reparchar."
        printf '¿Continuar? [s/N] '
        read -r reply </dev/tty || reply=""
        case "$reply" in
            s|S|si|sí|y|Y) ;;
            *) die "Cancelado." ;;
        esac
    fi
    say "Cerrando Discord..."
    # shellcheck disable=SC2086
    kill -TERM $PIDS 2>/dev/null || true
    for _ in $(seq 1 30); do
        [ -z "$(main_pids || true)" ] && break
        sleep 1
    done
    [ -z "$(main_pids || true)" ] || die "Discord no se cerró; ciérralo manualmente."
fi

# --- 4. reparchar ---------------------------------------------------------
say "Aplicando Vencord a $APP_DIR ..."
"$INSTALLER" -install -location "$APP_DIR"

# --- 5. asegurar tema activo ---------------------------------------------
mkdir -p "$HOME/.config/Vencord/themes"
if [ -f "$THEME_SRC" ] && [ ! -f "$THEME_DST" ]; then
    cp "$THEME_SRC" "$THEME_DST"
    say "Tema copiado a $THEME_DST"
fi

if [ -f "$SETTINGS" ]; then
    python3 - "$SETTINGS" "$THEME_NAME" <<'PY'
import json, sys
path, name = sys.argv[1], sys.argv[2]
try:
    d = json.load(open(path))
except Exception:
    d = {}
themes = d.get("enabledThemes") or []
if name not in themes:
    themes.append(name)
    d["enabledThemes"] = themes
    json.dump(d, open(path, "w"), indent=4, ensure_ascii=False)
    print(f"Tema '{name}' activado en settings.json")
else:
    print(f"Tema '{name}' ya estaba activo")
PY
else
    warn "No existe $SETTINGS (abre Discord/Vencord una vez y vuelve a ejecutar)."
fi

say "Listo. Abre Discord de nuevo con: discord"
