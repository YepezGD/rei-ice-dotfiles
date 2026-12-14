# REI ICE // MAGI SYSTEM

![Vista previa](docs/preview.jpg)

**Dotfiles y tema completo para CachyOS / Arch Linux / Archcraft y Nobara / Fedora**: Hyprland con configuración en Lua, barra **Noctalia**, widgets **MAGI/eww**, terminales, GTK/Qt, fuentes, fondos y scripts. Todo se instala con **una sola línea en la terminal**.

Inspirado en *Neon Genesis Evangelion*: paleta **REI ICE** (azul marino, blanco y celeste, con el rojo de los ojos de Rei como acento) y HUD **NERV/MAGI**.

```
Hyprland + Noctalia + eww/MAGI + Kitty + Fish + GTK/Qt + Plasma (opcional)
```

---

## Compatibilidad

| Distro | Paquetes | Notas |
|---|---|---|
| **CachyOS / Arch Linux** | `pacman` + AUR (`paru`) | Hyprland y Noctalia desde los repos; `eww` se compila desde AUR. |
| **Archcraft** | `pacman` + AUR (`yay`) | Usa el `yay` que Archcraft ya trae. Noctalia, Hyprland y los cursores salen de los repos de Arch; si falta algo, se instala desde AUR. |
| **Nobara / Fedora 44+** | `dnf` + COPR | Hyprland desde `sdegler/hyprland` (respaldo `nett00n/hyprland`); Noctalia oficial; `eww`, `yazi` y Bibata desde COPR. |
| **Fedora 42/43** | `dnf` + COPR | Noctalia se instala desde `lionheartp/Hyprland` como `noctalia-git`. |

El instalador detecta la distro automáticamente. Necesita **Hyprland ≥ 0.57** porque la configuración está escrita en Lua.

---

## Instalación en una línea

> Reemplaza `YepezGD` por tu usuario de GitHub.

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/YepezGD/rei-ice-dotfiles/main/install.sh)"
```

El instalador:

1. Detecta CachyOS/Arch, **Archcraft** o Nobara/Fedora.
2. Instala los paquetes del sistema:
   - **Arch / CachyOS / Archcraft**: repos oficiales + AUR (`paru` o `yay`). Si no hay helper AUR, instala `yay-bin`.
   - **Fedora/Nobara**: activa los COPR necesarios y usa `dnf`.
3. Detecta la GPU. En portátiles híbridos Intel + NVIDIA ofrece instalar el driver correcto (ver [NVIDIA](#nvidia-en-portátiles-híbridos-gtx-1050--intel)).
4. Instala las apps Flatpak (opcional, se puede omitir).
5. **Respalda** tu configuración actual en `~/.config-backup-rei-FECHA/`.
6. Copia configuraciones, scripts, fuentes, fondos y temas.
7. Detecta tus monitores y genera `variables.lua` + `monitors.lua`.
8. En Fedora/Nobara y Archcraft instala el prompt **Pure** de Fish con Fisher si el sistema no lo trae.

Al terminar, **cierra sesión y entra a «Hyprland (uwsm-managed)»**. Si esa sesión no existe, el instalador ajusta los lanzadores y puedes entrar a **Hyprland** normal. En el primer inicio se aplican automáticamente la paleta REI, las plantillas de apps y los fondos.

### Opciones

```bash
bash install.sh --no-flatpak      # sin Flatpaks
bash install.sh --no-packages     # solo copiar configuracion
bash install.sh --no-aur          # (Arch) sin AUR, por tanto sin eww
bash install.sh --with-plasma     # ademas Plasma + tema REI ICE para KDE
bash install.sh --with-nvidia     # detecta la GPU e instala/configura NVIDIA
bash install.sh --with-nvidia=hybrid   # portatil: iGPU + NVIDIA bajo demanda
bash install.sh --with-nvidia=primary  # NVIDIA dibuja todo el escritorio
bash install.sh --no-nvidia       # no tocar los drivers NVIDIA
bash install.sh --yes             # sin preguntas
```

También puedes clonar y ejecutar en local:

```bash
git clone https://github.com/YepezGD/rei-ice-dotfiles.git
cd rei-ice-dotfiles
./install.sh
```

---

## NVIDIA en portátiles híbridos (GTX 1050 + Intel)

Probado con **GeForce GTX 1050 Mobile (Pascal)** + **Intel UHD Graphics 630 (Core i5-9300H)**. La GTX 1050 **no** es compatible con `nvidia-open`: necesita la rama propietaria **580xx**.

```bash
# Instalación normal; el instalador detecta la GPU y pregunta
bash -c "$(curl -fsSL https://raw.githubusercontent.com/YepezGD/rei-ice-dotfiles/main/install.sh)" _ --with-nvidia

# O bien, tras clonar:
./install.sh --with-nvidia

# Forzar el modo (recomendado en portátiles: hybrid)
./install.sh --with-nvidia=hybrid
```

Qué hace:

| Distro | Driver para Pascal (GTX 1050) |
|---|---|
| **CachyOS / Arch / Archcraft** | `nvidia-580xx-dkms`, `nvidia-580xx-utils` y `nvidia-580xx-settings`: desde el repo de CachyOS si existe, si no desde AUR, más `dkms` y las cabeceras de todos tus kernels. |
| **Nobara / Fedora** | Activa **RPM Fusion** y instala `akmod-nvidia-580xx` + `xorg-x11-drv-nvidia-580xx-cuda`. |

### Modos

- **`hybrid`** (por defecto si hay iGPU Intel/AMD): el escritorio lo dibuja la iGPU, con menos consumo y sin pantallas negras. La NVIDIA se usa por aplicación:

  ```bash
  rei-prime-run kitty
  rei-prime-run steam
  prime-run <programa>     # si nvidia-prime esta instalado
  ```

- **`primary`**: la NVIDIA dibuja todo el escritorio. El instalador escribe `~/.config/hypr/config/gpu.lua` y `~/.config/uwsm/env.d/90-rei-nvidia` con `GBM_BACKEND=nvidia-drm`, `__GLX_VENDOR_LIBRARY_NAME=nvidia`, `LIBVA_DRIVER_NAME=nvidia` y `NVD_BACKEND=direct`.

> En portátiles híbridos no se fuerza GBM/GLX: la pantalla interna suele estar cableada a la iGPU y forzar la NVIDIA puede dejar la sesión en negro. Si el HDMI/DisplayPort de tu laptop está cableado a la NVIDIA y el monitor externo no aparece en modo híbrido, prueba `--with-nvidia=primary`.

### Arranque y verificación

El instalador configura `nvidia_drm.modeset=1`, añade los módulos al initramfs y **debes reiniciar**:

```bash
nvidia-smi
hyprctl systeminfo | grep -i -A2 gpu
rei-prime-run glxinfo -B | grep -i "OpenGL renderer"
```

En Arch el drop-in es `/etc/mkinitcpio.conf.d/rei-nvidia.conf` y se ejecuta `mkinitcpio -P`; en Fedora se usa `grubby` + `dracut`. Si algo falla, los archivos están en `/etc/modprobe.d/rei-nvidia.conf` y puedes volver a ejecutar el instalador en modo `hybrid`.

> **Secure Boot:** los módulos de NVIDIA no están firmados. Si tu laptop lo tiene activo, tendrás que firmar los módulos (DKMS/MOK) o desactivar Secure Boot; si no, `nvidia-smi` fallará aunque el driver esté instalado.

---

## Qué incluye

| Zona | Contenido |
|---|---|
| **Hyprland** | Config modular en Lua (`config/*.lua`): animaciones spring, bordes, blur, reglas de ventana, workspaces, gestos, atajos. |
| **Noctalia** | Barra, dock, lanzador, notificaciones, OSD, bloqueo, plantillas de color para apps. Paletas `REI` y `MAGI`. |
| **MAGI / eww** | Widgets de escritorio: reloj, telemetría, medidores MELCHIOR/BALTHASAR/CASPAR, espectro de audio con cava, media. |
| **Terminales** | Kitty (transparencia, cursor trail, JetBrains Mono), Alacritty y Foot con tema Noctalia. |
| **Escritorio** | Dolphin, Thunar, Firefox, Yazi, Micro, btop, Cava, Conky, Satty, Fastfetch, MangoHud, Gamemode. |
| **Tema** | GTK `adw-gtk3-dark`, iconos `AdwaitaLegacy`, cursor `Bibata-Modern-Ice`, fuentes Adwaita Sans + JetBrains Mono + Rajdhani. |
| **Fondos** | Colección Rei/NERV en `~/Imágenes/MAGI` (1920×1080, 1366×768 y 1024×768). |
| **Plasma (opcional)** | Esquema de colores `REI-ICE`, panel, fondo y autostart del tema. |
| **Extras** | Temas Rei para Discord/Vencord, OBS, Telegram, WhatsApp (Whatsie), Brave NTP y New Tab. |

---

## Primer inicio

1. Cierra sesión y elige **Hyprland (uwsm-managed)** en el gestor de sesiones. Si no aparece, elige **Hyprland**; el instalador ya dejó los lanzadores sin `uwsm`.
2. Noctalia arranca sola; a los pocos segundos aparecen los widgets MAGI.
3. Si la paleta o el fondo no se aplicaron:

```bash
~/.local/bin/rei-ice-first-run
noctalia msg color-scheme-set custom REI
noctalia msg templates-apply
~/.local/bin/magi-autostart          # reinicia los widgets
```

### Fondos por monitor

El primer inicio elige el fondo según la resolución de cada pantalla. Para cambiarlo a mano:

```bash
noctalia msg wallpaper-set eDP-1 "$HOME/Imágenes/MAGI/rei-ice-1920x1080.png"
noctalia msg wallpaper-set HDMI-A-1 "$HOME/Imágenes/MAGI/rei-close-1366x768.png"
```

### Portátiles HiDPI

Si la interfaz se ve pequeña, edita `~/.config/hypr/config/monitors.lua`:

```lua
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = "1.5" })
```

Luego `hyprctl reload` y ajusta `ui_scale` en `~/.config/noctalia/config.toml` si hace falta.

---

## Diferencias entre Arch/Archcraft y Fedora

| Tema | CachyOS / Arch / Archcraft | Nobara / Fedora |
|---|---|---|
| **Helper AUR** | `paru` en CachyOS; `yay` en Archcraft; si falta, se instala `yay-bin` | No aplica |
| **Hyprland** | `hyprland` en repos | COPR `sdegler/hyprland`; si falla, `nett00n/hyprland` |
| **Noctalia** | `noctalia` en repos (CachyOS, Arch y Archcraft); si falta, `noctalia-git` AUR | Oficial en Fedora 44+; en 42/43 `noctalia-git` desde `lionheartp/Hyprland` |
| **eww** | AUR (paru/yay) | COPR `varlad/eww` |
| **Yazi** | `yazi` en repos | COPR `varlad/yazi` |
| **Cursores Bibata** | CachyOS: `bibata-cursor-theme`; Arch/Archcraft: AUR | COPR `peterwu/rendezvous` (`bibata-cursor-themes`) |
| **Prompt Pure** | CachyOS: `fish-pure-prompt`; Arch/Archcraft: Fisher | Se instala con Fisher si falta |
| **NVIDIA Pascal (GTX 1050)** | `nvidia-580xx-dkms` (repo de CachyOS o AUR) | `akmod-nvidia-580xx` desde RPM Fusion |
| **Greeter / Shelly** | `noctalia-greeter` en CachyOS/Arch; `shelly` solo CachyOS | No disponibles; se usa el bloqueo integrado de Noctalia |

Las listas están en `packages/pacman.txt`, `packages/aur.txt`, `packages/fedora.txt` y `packages/copr.txt`. El instalador tolera paquetes que no existan en tu versión y continúa con el resto.

### Notas para Archcraft

- Usa el **`yay`** que Archcraft ya incluye; si está roto, el instalador intenta reinstalarlo desde el repo de Archcraft y, como último recurso, compila `yay-bin`.
- Noctalia, Hyprland y los cursores Bibata salen de los repos de Arch; si una instantánea antigua no los tiene, se instalan desde AUR (`noctalia-git`, `bibata-cursor-theme`).
- Archcraft no siempre ofrece la sesión `hyprland-uwsm.desktop`: el instalador detecta si existe y, si no, quita el prefijo `uwsm app --` de los lanzadores.
- Solo se respaldan y sustituyen las carpetas que gestiona REI ICE (`hypr`, `noctalia`, `eww`, terminales, GTK/Qt, etc.). Tus configuraciones de Openbox, i3, bspwm u otros WMs de Archcraft no se tocan.

---

## Atajos principales

| Tecla | Acción |
|---|---|
| `SUPER + Return` | Terminal (Kitty) |
| `SUPER + Space` | Lanzador de Noctalia |
| `SUPER + Q` | Cerrar ventana |
| `SUPER + E` | Dolphin |
| `SUPER + T` | Editor de texto |
| `SUPER + W` | Firefox |
| `SUPER + L` | Bloquear sesión |
| `SUPER + V` | Historial del portapapeles |
| `SUPER + X` | Centro de control |
| `SUPER + Z` | Ajustes de Noctalia |
| `SUPER + P` | Cuentagotas de color |
| `Print` | Captura de región |
| `SUPER + Print` | Captura de pantalla completa |
| `SUPER + SHIFT + Print` | Captura de ventana |
| `SUPER + 1/2/3` | Enfocar monitor |
| `SUPER + ALT + 1..9` | Ir a workspace |
| `SUPER + SHIFT + S` | Mover ventana al scratchpad |
| `SUPER + S` | Mostrar/ocultar scratchpad |
| `SUPER + SHIFT + W` | Selector de fondo |

La lista completa está en `config/hypr/config/binds.lua`.

---

## Estructura del repositorio

```
rei-ice-dotfiles/
├── install.sh                 # instalador para Arch/Archcraft y Fedora
├── config/                    # espejo de ~/.config
│   ├── hypr/                  # Hyprland (Lua, incluye config/gpu.lua)
│   ├── noctalia/              # config + paletas REI / MAGI
│   ├── eww/                   # widgets MAGI
│   ├── kitty/ alacritty/ foot/
│   ├── btop/ cava/ conky/ yazi/ micro/ satty/ MangoHud/
│   ├── gtk-3.0/ gtk-4.0/ qt6ct/
│   ├── fish/ uwsm/
│   └── autostart/             # tema Plasma (opcional)
├── local/
│   ├── bin/                   # magi-*, rei-ice-first-run y rei-prime-run
│   └── share/                 # rei-ice (Plasma) + esquema de colores
├── wallpapers/                # fondos Rei / NERV
├── fonts/Rajdhani/            # fuente OFL incluida
├── extras/rei-ayanami/        # temas para apps
├── packages/                  # pacman / AUR / fedora / COPR / flatpak
└── docs/                      # landing para GitHub Pages
```

---

## Personalización

### Cambiar entre paleta Rei y MAGI naranja

```bash
noctalia msg color-scheme-set custom REI    # celeste / azul marino
noctalia msg color-scheme-set custom MAGI   # naranja NERV
noctalia msg templates-apply
```

### Modo claro / oscuro

```bash
noctalia msg theme-mode-set dark
noctalia msg theme-mode-set light
noctalia msg templates-apply
```

La paleta `REI` ya trae variante clara y oscura en `config/noctalia/palettes/REI.json`.

### Cambiar acentos de Hyprland

Edita `config/hypr/config/colors.lua` y usa las variables `REIICE`, `REIRED`, etc. en `decorations.lua`, `misc.lua` y `windowrules.lua`.

### Regenerar fondos

Los scripts originales están en `config/magi/make-*.py`. Necesitan las imágenes base en `~/.config/magi/assets/` y `python-pillow`:

```bash
python3 ~/.config/magi/make-rei-ice-wallpapers.py
```

---

## Plasma opcional (KDE)

```bash
./install.sh --with-plasma
```

Instala Plasma (`plasma-meta` en Arch; `plasma-desktop` y `plasma-workspace` en Fedora) y el esquema `REI-ICE`. El tema se aplica al iniciar la sesión de Plasma mediante `~/.config/autostart/rei-ice-plasma.desktop`. Para aplicarlo a mano:

```bash
~/.local/share/rei-ice/apply-plasma.sh
```

---

## Temas para aplicaciones

En `extras/rei-ayanami/` están los temas Rei para Vencord/Discord, OBS, Telegram, WhatsApp (Whatsie), Brave y la página de nueva pestaña. Se copian a `~/.local/share/rei-ayanami/`. Sigue las instrucciones de su `README.md` para activarlos.

---

## Desinstalar / volver atrás

El instalador guarda todo lo reemplazado en `~/.config-backup-rei-FECHA/`:

```bash
ls ~/.config-backup-rei-*
# restaura lo que necesites, por ejemplo:
rm -rf ~/.config/hypr
cp -a ~/.config-backup-rei-FECHA/.config/hypr ~/.config/hypr
```

Los scripts están en `~/.local/bin/magi-*` y `~/.local/bin/rei-ice-first-run`; los datos en `~/.local/share/rei-ice/`.

---

## Créditos y licencias

- Configuración y scripts: **MIT** (ver `LICENSE`).
- Hyprland, Noctalia, eww, Kitty, CachyOS, Nobara y Fedora: sus respectivas licencias.
- Fuentes: JetBrains Mono, Rajdhani y Adwaita Sans bajo SIL OFL. Rajdhani se incluye en `fonts/Rajdhani/` con su licencia.
- Los fondos y el arte de Rei Ayanami son **fan art** con fines personales; *Evangelion* y sus personajes pertenecen a sus autores. Si vas a redistribuir el repositorio, revisa los derechos de las imágenes.

Hecho con cariño para que reinstalar CachyOS, Archcraft o Nobara no signifique perder el escritorio. 🩵
