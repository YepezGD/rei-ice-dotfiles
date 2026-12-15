# REI ICE // MAGI SYSTEM

![Vista previa](docs/preview.jpg)

**Dotfiles y tema completo para CachyOS / Arch Linux / Archcraft y Nobara / Fedora**: Hyprland con configuración en Lua, barra **Noctalia**, widgets **MAGI/eww**, terminales, GTK/Qt, fuentes, fondos, temas de apps y arranque/login de Rei. Todo se instala con **una sola línea en la terminal**.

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
3. Detecta la GPU, pero **no toca los drivers NVIDIA** salvo que lo pidas con `--with-nvidia` (ver [NVIDIA](#nvidia-en-portátiles-híbridos-gtx-1050--intel)).
4. Instala las apps Flatpak (opcional, se puede omitir).
5. **Respalda** tu configuración actual en `~/.config-backup-rei-FECHA/`.
6. Copia configuraciones, scripts, fuentes, fondos y temas.
7. Aplica los temas de Brave, Discord/Vencord, OBS, WhatsApp (Whatsie) y Telegram.
8. Instala el tema de arranque y login cuando el equipo lo permite: GRUB, Plymouth y SDDM/LightDM (en Archcraft, menú y pantalla de Rei).
9. Detecta tus monitores y genera `variables.lua` + `monitors.lua`.
10. En Fedora/Nobara y Archcraft instala el prompt **Pure** de Fish con Fisher si el sistema no lo trae.

Al terminar, **cierra sesión y entra a «Hyprland (uwsm-managed)»**. Si esa sesión no existe, el instalador ajusta los lanzadores y puedes entrar a **Hyprland** normal. En el primer inicio se aplican automáticamente la paleta REI, las plantillas de apps y los fondos.

### Opciones

```bash
bash install.sh --no-flatpak      # sin Flatpaks
bash install.sh --no-packages     # solo copiar configuracion
bash install.sh --no-aur          # (Arch) sin AUR, por tanto sin eww
bash install.sh --with-plasma     # ademas Plasma + tema REI ICE para KDE
bash install.sh --no-app-themes   # sin temas de Brave/Discord/OBS/WhatsApp/Telegram
bash install.sh --no-system-theme # sin tema de GRUB/Plymouth/login
bash install.sh --no-boot-theme   # sin tema del menu de arranque
bash install.sh --no-login-theme  # sin tema de la pantalla de inicio
bash install.sh --with-nvidia     # detecta la GPU e instala/configura NVIDIA
bash install.sh --with-nvidia=hybrid   # portatil: iGPU + NVIDIA bajo demanda
bash install.sh --with-nvidia=primary  # NVIDIA dibuja todo el escritorio
bash install.sh --no-nvidia       # no tocar los drivers NVIDIA (por defecto)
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
# Instalación normal: NO se toca el driver de la GPU
bash -c "$(curl -fsSL https://raw.githubusercontent.com/YepezGD/rei-ice-dotfiles/main/install.sh)"

# Solo si quieres instalar/configurar NVIDIA, pidelo explicitamente:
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
| **Arranque + login** | Tema GRUB, splash Plymouth y pantalla SDDM/LightDM de Rei; se omite solo si el equipo usa otro gestor. |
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
- **Menú de arranque y login**: si Archcraft usa GRUB y SDDM, el instalador instala el tema Rei en ambos; si usa Limine, greetd o GDM, lo detecta y no toca el gestor actual. Puedes reaplicarlo con `rei-system-theme --boot` o `rei-system-theme --login`.
- **Kitty**: se instala la configuración completa (`~/.config/kitty/kitty.conf` + `themes/noctalia.conf`), con transparencia, cursor trail y JetBrains Mono.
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

Los atajos siguen respondiendo aunque haya una ventana en pantalla completa: `misc.lua` usa `binds.disable_keybind_grabbing = true`, así los juegos, navegadores y apps Electron no capturan las teclas de Hyprland.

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
│   ├── bin/                   # magi-*, rei-ice-first-run, rei-prime-run
│   │                          # rei-app-themes y rei-system-theme
│   └── share/                 # rei-ice (Plasma) + esquema de colores
├── wallpapers/                # fondos Rei / NERV
├── fonts/Rajdhani/            # fuente OFL incluida
├── extras/rei-ayanami/        # temas para Brave/Discord/OBS/WhatsApp/Telegram
├── extras/boot/               # temas GRUB, SDDM y Plymouth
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

## Arranque y pantalla de inicio

El instalador aplica el tema visual de Rei al arranque **solo cuando el equipo lo permite**, sin tocar drivers, módulos ni la línea de comandos del kernel:

| Componente | Qué hace | Cuándo se aplica |
|---|---|---|
| **GRUB** | Menú con fondo Rei, entradas en cian y marco HUD. | Si existe `grub-mkconfig`/`grub2-mkconfig` y `/boot/grub` o `/boot/grub2`. |
| **Plymouth** | Splash animado REI ICE durante el arranque. | Si Plymouth está instalado. No modifica `HOOKS` ni el cmdline. |
| **SDDM** | Pantalla de login QML: fondo Rei, usuario, contraseña y sesión. | Si SDDM es el gestor activo (Archcraft). |
| **LightDM GTK** | Fondo Rei en el greeter GTK. | Si LightDM es el gestor activo. |
| **greetd / GDM** | No se toca nada; se avisa y se conserva tu configuración. | CachyOS con greetd, Fedora con GDM, etc. |

Reaplicar o cambiar solo una parte:

```bash
rei-system-theme --dry-run          # ver que haria, sin cambios
rei-system-theme --boot             # solo GRUB
rei-system-theme --plymouth         # solo splash
rei-system-theme --login            # solo SDDM/LightDM
rei-system-theme --all              # todo
```

Los archivos originales quedan como `*.bak-rei`. Para desactivar el tema de GRUB, borra la línea `GRUB_THEME=` de `/etc/default/grub` y regenera la configuración.

### Solo arranque y login (repo independiente)

Si únicamente quieres el menú de GRUB, el splash de Plymouth y la pantalla SDDM/LightDM, sin el resto del escritorio, usa **[archcraft-rei-login](https://github.com/YepezGD/archcraft-rei-login)**:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/YepezGD/archcraft-rei-login/main/install.sh)"
```

Es autónomo, tiene `--dry-run` y su `uninstall.sh` restaura los `*.bak-rei` y solo elimina lo que instaló ese repositorio.

---

## Temas para aplicaciones

En `extras/rei-ayanami/` están los temas Rei para Vencord/Discord, OBS, Telegram, WhatsApp (Whatsie), Brave y la página de nueva pestaña. El instalador los copia a `~/.local/share/rei-ayanami/` y ejecuta `rei-app-themes`, que deja cada tema activado cuando la app está instalada:

| App | Cómo queda |
|---|---|
| **Brave** | Wrapper `~/.local/bin/brave` + lanzador «Brave // REI ICE»: tema y nueva pestaña se cargan en cada arranque. |
| **Discord** | Tema copiado a Vencord y añadido a `enabledThemes`; requiere Vencord. |
| **OBS Studio** | Tema `com.rei.ayanami.obs` + fondo copiados y activados en `user.ini` (con OBS cerrado). Si OBS nunca se abrió, ábrelo una vez, ciérralo y ejecuta `rei-app-themes --only obs`. |
| **WhatsApp (Whatsie)** | Lanzador «WhatsApp · REI» que inyecta el CSS vía DevTools; no hay que reescanear el QR. |
| **Telegram** | Tema `.tdesktop-theme` preparado; se activa enviándolo a Mensajes guardados (Telegram no admite temas por CLI). |

Reaplicar o elegir solo algunas apps:

```bash
rei-app-themes                       # todas
rei-app-themes --only brave,obs      # solo Brave y OBS
rei-app-themes --no-discord          # omitir Discord
rei-app-themes --discord-patch       # ademas reparchar Vencord si Discord se actualizo
```

El detalle de cada tema está en `~/.local/share/rei-ayanami/README.md`.

### Steam + Millennium (repo independiente)

El tema **Rei Ayanami** para Steam con [Millennium](https://steambrew.app/) vive en su propio repositorio: **[steam-rei-millennium](https://github.com/YepezGD/steam-rei-millennium)**.

```bash
# primero instala Millennium (Arch/CachyOS/Archcraft): yay -S millennium
bash -c "$(curl -fsSL https://raw.githubusercontent.com/YepezGD/steam-rei-millennium/main/install.sh)"
```

Detecta Steam nativo o Flatpak, copia el tema a `millennium/themes/ReiAyanami`, lo deja activo y respalda el anterior. Incluye `--uninstall` y notas sobre la CSP de Valve en tienda/comunidad.

### Kitty

La configuración completa de Kitty se copia a `~/.config/kitty` (`kitty.conf` + `themes/noctalia.conf`): transparencia, cursor trail, padding, JetBrains Mono y la paleta REI. Para reaplicarla sin reinstalar todo:

```bash
rei-app-themes --kitty
```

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

Los temas de arranque/login dejan copias `*.bak-rei` (por ejemplo `/etc/default/grub.bak-rei`, `/etc/plymouth/plymouthd.conf.bak-rei` y `/etc/sddm.conf.d/99-rei-theme.conf.bak-rei`). Los temas de apps se revierten borrando el wrapper `~/.local/bin/brave`, el lanzador `~/.local/share/applications/com.ktechpit.whatsie.desktop` o desactivando el tema en la propia app.

---

## Créditos y licencias

- Configuración y scripts: **MIT** (ver `LICENSE`).
- Hyprland, Noctalia, eww, Kitty, CachyOS, Nobara y Fedora: sus respectivas licencias.
- Fuentes: JetBrains Mono, Rajdhani y Adwaita Sans bajo SIL OFL. Rajdhani se incluye en `fonts/Rajdhani/` con su licencia.
- Los fondos y el arte de Rei Ayanami son **fan art** con fines personales; *Evangelion* y sus personajes pertenecen a sus autores. Si vas a redistribuir el repositorio, revisa los derechos de las imágenes.

Hecho con cariño para que reinstalar CachyOS, Archcraft o Nobara no signifique perder el escritorio. 🩵
