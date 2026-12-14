# MAGI SYSTEM // widgets de escritorio

Suite de widgets para eww con estética **NERV / MAGI (Evangelion)**.
Tema actual: **REI ICE (oscuro moderno)** — azul marino profundo, texto
blanco, acento celeste y rojo de los ojos de Rei como detalle. Tipografía
**Rajdhani** (títulos) + **JetBrains Mono** (datos). La variante clara
(blanco/celeste) está incluida en la misma paleta. El tema anterior
(naranja NERV) queda guardado en `~/.config/magi/backup/nerv-orange/`.

## Componentes

| Ventana  | Contenido                                                        |
|----------|------------------------------------------------------------------|
| `magi`   | Cabecera MAGI + estado de MELCHIOR (CPU), BALTHASAR (RAM), CASPAR (disco) |
| `clock`  | Reloj grande, fecha y "NERV HQ // SECTOR 601"                    |
| `telemetry` | Uptime, load, temperatura, red, disco, swap, procesos, volumen |
| `media`  | Pista en reproducción vía MPRIS (o `NO SIGNAL`)                  |
| `spectrum` | Analizador de audio (cava) dibujado con bloques                 |

## Archivos

- `~/.config/eww/eww.yuck` — definición de ventanas y pollers
- `~/.config/eww/eww.scss` — tema REI ICE (celeste/blanco/rojo)
- `~/.config/magi/cava.conf` — configuración del espectro
- `~/.local/bin/magi-telemetry` — demonio de métricas (escribe en `$XDG_RUNTIME_DIR/magi`)
- `~/.local/bin/magi-spectrum` — cava → bloques para eww
- `~/.local/bin/magi-meter` — genera las barras `████░░░░` de los MAGI
- `~/.local/bin/magi-autostart` — arranca todo y oculta los widgets de noctalia
- `~/.config/hypr/config/autostart.lua` — llama a `magi-autostart` al iniciar sesión

### Tema del sistema (REI)

- `~/.config/noctalia/palettes/REI.json` — paleta activa para noctalia
  (barra, GTK, Qt, kitty, alacritty, btop, kcolorscheme)
- `~/.config/noctalia/palettes/MAGI.json` — paleta NERV naranja (alternativa)
- `~/Imágenes/MAGI/rei-ice-1920x1080.png` — fondo Rei moderno para DP-1
  (fundido a azul marino para integrar los widgets)
- `~/Imágenes/MAGI/rei-close-1024x768.png` — fondo Rei close-up para
  HDMI-A-2, a juego con DP-1 (clave alta, celeste/blanco, fundido a azul
  marino en la esquina inferior derecha)
- `~/Imágenes/MAGI/rei-tokyo-1024x768.png` — fondo Tokio-3 (Rei gigante),
  alternativa
- `~/Imágenes/MAGI/rei-ice-1024x768.png` — alternativa de Rei moderno para
  HDMI-A-2
- `~/Imágenes/MAGI/rei-*.png` — fondo Rei glitch anterior (alternativa)
- `~/Imágenes/MAGI/nerv-*.png` — fondos MAGI naranjas (alternativa)
- `~/.config/magi/assets/rei-modern.jpg` — arte original de alta resolución
- `~/.config/magi/make-rei-ice-wallpapers.py` — regenera los fondos modernos
- `~/.config/magi/assets/rei-close.png` — arte close-up original (4096x1714)
- `~/.config/magi/make-rei-close-wallpaper.py` — regenera el fondo close-up
- `~/.config/magi/assets/rei-city.jpg` — arte Tokio-3 original
- `~/.config/magi/make-rei-tokyo-wallpaper.py` — regenera el fondo Tokio-3
- `~/.config/magi/assets/rei-base.png` — arte glitch anterior
- `~/.config/magi/make-rei-wallpapers.py` — regenera los fondos glitch
- `~/.config/hypr/config/colors.lua` — variables `NERV*` y `REI*`
- `~/.config/hypr/config/decorations.lua` — borde activo rojo, blur reducido
- `~/.config/hypr/config/misc.lua` — splash rojo
- `~/.config/magi/backup/` — respaldos (original CachyOS, MAGI naranja y
  widgets monocromos)

## Uso manual

```bash
~/.local/bin/magi-autostart     # arrancar/reiniciar todo
eww reload                      # recargar tras editar yuck/scss
eww close-all && eww open-many magi clock telemetry media spectrum
eww kill                        # cerrar los widgets
```

## Capturas de pantalla

| Tecla | Accion |
|---|---|
| `Print` | Region (arrastrar el area) |
| `Super + Print` | Monitor enfocado |
| `Super + Shift + Print` | Ventana activa |

Guardan en `~/Imágenes/Capturas/` y copian al portapapeles. El script es
`~/.local/bin/magi-screenshot` y acepta `region`, `full`, `window` o
`annotate`.

## Pantalla de inicio de sesión (Noctalia Greeter)

> Esta sección aplica a CachyOS/Arch, donde existe `noctalia-greeter`.
> En Nobara/Fedora se usa el bloqueo integrado de Noctalia.

Estilo **REI ICE** sincronizado con el escritorio:

- Paleta REI oscura fijada en `greeter.toml` (celeste `#5AAEE0`, azul
  marino `#0B1118`, rojo `#E23A4E`).
- Fondos de ambos monitores por Sync: `rei-ice-1920x1080.png` en DP-1 y
  `rei-close-1024x768.png` en HDMI-A-2.
- Tipografia **Rajdhani** en toda la interfaz.
- Esquinas rectas, logo de Noctalia y selector de esquema ocultos.
- Reloj HUD arriba al centro: hora + `NERV HQ // dd.mm.aaaa`.
- Usuario `luis` preseleccionado; botones de energia abajo a la derecha.

Archivos del sistema:

- `/var/lib/noctalia-greeter/greeter.toml` — configuracion declarativa
  (se crea un respaldo `greeter.toml.bak.*` antes de cada cambio).
- `/var/lib/noctalia-greeter/.config/fontconfig/fonts.conf` — alias
  `sans-serif -> Rajdhani` para el usuario `greeter`.
- `/usr/share/fonts/rajdhani/` — Rajdhani disponible para todo el sistema.

La sincronizacion automatica sigue activa en
`~/.config/noctalia/config.toml` (`[shell.greeter_sync] auto_sync = true`),
asi que los fondos se actualizan al cambiarlos en el escritorio. La paleta
queda fijada en `greeter.toml` para que el login no cambie de tema.

Revertir al greeter por defecto:

```bash
sudo rm /var/lib/noctalia-greeter/greeter.toml
sudo rm /var/lib/noctalia-greeter/.config/fontconfig/fonts.conf
sudo rm -rf /usr/share/fonts/rajdhani
```

El greeter vuelve a usar solo Sync (paleta y fondos del escritorio).

## Arranque (Limine + Plymouth)

Estilo **REI ICE / NERV** en todo el arranque, sin tocar las entradas del
kernel (las administra `limine-entry-tool`).

### Menu de Limine 12.9.6

- Fondo `1920x1080` con el arte de Rei a la derecha, marco HUD celeste,
  rejilla tenue y marca `N.E.R.V. // MAGI SYSTEM 601` arriba a la izquierda
  (`/boot/limine-rei.png`).
- El menu de Limine se dibuja centrado; el fondo mantiene esa zona en azul
  marino para que las entradas se lean bien incluso con las 80 snapshots.
- Paleta de terminal REI (fondo navy translucido, texto blanco, acentos
  celeste y rojo), ayuda superior oculta y branding
  `CENTRAL DOGMA // TOKYO-3`.
- `timeout`, `default_entry` y `remember_last_entry` se conservan.
- Limine no soporta animaciones en tiempo de ejecucion (solo wallpapers
  estaticos BMP/PNG/JPEG/QOI). El unico movimiento del menu es el digito de
  la cuenta atras, que usa el acento celeste `interface_help_colour_bright`;
  la animacion real del arranque empieza en Plymouth, justo despues.

Opciones globales en `/boot/limine.conf` (antes de la primera entrada):

```
term_palette: 0b1118;e23a4e;7fc4e8;e8f2fa;5aaee0;9fb8cc;8fd0e8;e8f2fa
term_palette_bright: 3b5265;ff5a6c;b8e2f5;f6fbff;7fc4e8;c9dcea;a9e2f7;ffffff
term_background: 800b1118
term_foreground: e8f2fa
interface_branding: CENTRAL DOGMA // TOKYO-3
interface_branding_colour: 5aaee0
interface_help_hidden: yes
wallpaper: boot():/limine-rei.png
wallpaper_style: stretched
```

`limine-update` / las actualizaciones de kernel conservan estas opciones
(comprobado). Antes de aplicar el tema se guarda
`/boot/limine.conf.pre-rei-AAAAMMDD-HHMMSS`.

Regenerar el fondo (arte, marco y textos):

```bash
python3 ~/.config/magi/make-limine-rei.py
sudo install -m 644 ~/Imágenes/MAGI/limine-rei-1920x1080.png /boot/limine-rei.png
```

### Splash de Plymouth (`rei`)

- Tema `rei` basado en el `two-step` de CachyOS: fondo azul marino
  (`#0B1118` -> `#101D29`) y watermark `N.E.R.V. // MAGI SYSTEM 601`.
- Animacion NERV/MAGI de 64 frames (240x240, 30 fps, loop de ~2.1 s):
  reticula HUD con marcas que rotan, arcos contrarrotatorios, barrido radar
  con estela, hexagono NERV con pulso y nucleo MAGI de tres nodos.
- Previews: `~/Imágenes/MAGI/plymouth-rei-anim-preview.gif` y
  `~/Imágenes/MAGI/plymouth-rei-anim-preview.mp4` (1080p, 3 loops).
- Ya no usa el logo BGRT del firmware (`UseFirmwareBackground=false`).
- Tema por defecto en `/etc/plymouth/plymouthd.conf` (`Theme=rei`), con
  respaldo `plymouthd.conf.pre-rei-*`.
- Los archivos del tema se incluyen en el initramfs de ambos kernels.

Regenerar el watermark:

```bash
python3 ~/.config/magi/make-plymouth-watermark.py
```

Regenerar e instalar la animacion del splash:

```bash
python3 ~/.config/magi/make-plymouth-rei-anim.py /tmp/opencode/rei-plymouth-anim
sudo rm -f /usr/share/plymouth/themes/rei/throbber-*.png
sudo install -m 644 /tmp/opencode/rei-plymouth-anim/throbber-*.png \
  /usr/share/plymouth/themes/rei/
sudo mkinitcpio -P
```

Revertir el arranque al estilo CachyOS:

```bash
# Limine: restaurar el respaldo y quitar el fondo
sudo cp /boot/limine.conf.pre-rei-AAAAMMDD-HHMMSS /boot/limine.conf
sudo rm /boot/limine-rei.png

# Plymouth: volver al tema CachyOS
sudo cp /etc/plymouth/plymouthd.conf.pre-rei-AAAAMMDD-HHMMSS /etc/plymouth/plymouthd.conf
sudo plymouth-set-default-theme -R cachyos
sudo rm -rf /usr/share/plymouth/themes/rei
```

## Animaciones (movimiento REI)

Movimiento suave en todo el escritorio, sin rebotes ni efectos pesados.

### Hyprland

Configurado en `~/.config/hypr/config/animations.lua`:

- Curvas propias: `reiOut` (expo out), `reiIn` (expo in), `reiSmooth`,
  `reiSnap` y springs `reiWindow`, `reiWindowOut`, `reiMove`, `reiLayer`.
- Ventanas: entran con `popin 88%` (spring `reiWindow` 380/40) y salen con
  `popin 84%` (spring `reiWindowOut` 560/48), sin rebote; se mueven con
  `reiMove` 820/57. El redimensionado manual y el arrastre tambien se animan
  (`misc:animate_manual_resizes` y `animate_mouse_windowdragging`).
- Capas (barra, paneles, OSD): `popin 96%` con spring.
- Noctalia, con el mismo lenguaje que las ventanas (`windowrules.lua`):
  - `noctalia-panel` (lanzador, ajustes, calendario...) entra y sale con
    `popin 88%`, igual que una ventana de Hyprland.
  - `noctalia-notification` entra deslizandose desde el borde derecho con
    `slide right` y sale con el mismo movimiento.
  - `noctalia-osd` (volumen, brillo...) entra con `popin 88%`.
  - Solo afectan a esas capas de Noctalia; el resto de capas de Hyprland
    (barra, OSD propios, menus) siguen con `popin 96%`/`94%`.
  - Son `hl.layer_rule(...)` con `animation`; se aplican al mapear/desmapear
    la capa. El contenido interno (hover, listas, foco) lo anima Noctalia.
- Workspaces: `slidefade 18%` (deslizamiento corto con desvanecido).
- Scratchpad: cae desde arriba con `slidefadevert top 20%`.
- Fades completos: ventanas, capas, popups, sombras, dim y DPMS.
- Zoom de fullscreen y aparicion de monitores animados.
- Blur de popups activado para que los menus no se vean planos.

Recargar sin reiniciar:

```bash
hyprctl reload
hyprctl configerrors
```

### Noctalia Shell

En `~/.config/noctalia/config.toml`:

- `[shell.animation]` activo a velocidad `0.85`: paneles, hover y menus se
  mueven ~18 % mas lentos y suaves.
- Barra superior y dock **fijos**, sin auto-ocultado: `auto_hide=false`,
  `smart_auto_hide=false` y `reserve_space=true` en la barra; el dock queda
  siempre visible desde los ajustes de Noctalia.
- `hover_highlight` activo: los widgets se tinen suavemente al pasar el raton.
- Bloqueo con transicion `fade`/`zoom` de 900 ms y escritorio desenfocado.
- Cambio de fondo con `fade`/`zoom`/`disc`/`wipe` a 1100 ms y bordes suaves.

Aplicar:

```bash
noctalia msg config-reload
```

### Terminales y GTK

- Kitty: estela de cursor de 3 celdas con decaimiento suave (reiniciar kitty
  para verlo; las ventanas nuevas ya lo toman).
- GTK 3/4: `gtk-enable-animations=1` en `~/.config/gtk-*/settings.ini`.

### Revertir

```bash
B=~/.config/magi/backups/animaciones
cp $B/animations.lua ~/.config/hypr/config/animations.lua
cp $B/windowrules.lua.pre-noctalia-anim ~/.config/hypr/config/windowrules.lua
cp $B/misc.lua ~/.config/hypr/config/misc.lua
cp $B/decorations.lua ~/.config/hypr/config/decorations.lua
cp $B/noctalia-config.toml ~/.config/noctalia/config.toml
cp $B/kitty.conf ~/.config/kitty/kitty.conf
cp $B/gtk-3.0-settings.ini ~/.config/gtk-3.0/settings.ini
cp $B/gtk-4.0-settings.ini ~/.config/gtk-4.0/settings.ini
hyprctl reload && noctalia msg config-reload

# Plymouth: restaurar el tema anterior (spinner 32 px) y reconstruir
sudo rm -f /usr/share/plymouth/themes/rei/throbber-*.png
sudo tar xzf $B/plymouth-rei-theme-backup.tar.gz -C /usr/share/plymouth/themes
sudo mkinitcpio -P
```

## Personalizar

- Colores/tamaños de los widgets: `~/.config/eww/eww.scss`.
- Métricas y textos: `~/.config/eww/eww.yuck` (cada `defpoll` lee un archivo
  de `$XDG_RUNTIME_DIR/magi`).
- Colores de toda la distro: edita `~/.config/noctalia/palettes/REI.json`
  y aplica con:

  ```bash
  noctalia msg color-scheme-set custom REI
  noctalia msg templates-apply
  ```

- Alternar tema oscuro / claro (la paleta REI trae ambos):

  ```bash
  noctalia msg theme-mode-set dark    # azul marino + celeste (actual)
  noctalia msg theme-mode-set light   # blanco + celeste
  noctalia msg templates-apply
  ```

- Alternar entre la paleta Rei y la naranja NERV:

  ```bash
  noctalia msg color-scheme-set custom MAGI   # naranja
  noctalia msg color-scheme-set custom REI    # Rei
  noctalia msg templates-apply
  ```

- Fondos actuales (Rei ICE):

  ```bash
  noctalia msg wallpaper-set DP-1     "$HOME/Imágenes/MAGI/rei-ice-1920x1080.png"
  noctalia msg wallpaper-set HDMI-A-2 "$HOME/Imágenes/MAGI/rei-close-1024x768.png"
  ```

  Alternativas para el monitor secundario en `~/Imágenes/MAGI/`:
  `rei-tokyo-1024x768.png` (Rei sobre Tokio-3), `rei-ice-1024x768.png` y
  `rei-1024x768.png`.

- Barras del espectro: `bars` en `~/.config/magi/cava.conf`; tamaño de letra
  en `.spectrum` de `eww.scss`.

## Si los widgets aparecen como ventanas

Eso ocurre cuando eww arranca con el backend X11 porque el entorno no trae
`WAYLAND_DISPLAY`. El script `magi-autostart` ya lo detecta y fuerza
`GDK_BACKEND=wayland`; si pasa igual, ejecuta a mano:

```bash
~/.local/bin/magi-autostart
hyprctl layers | grep gtk-layer
```

Deben aparecer 5 superficies `gtk-layer-shell` y ninguna ventana `eww`
en `hyprctl clients`.

## Desactivar / revertir

### Volver al tema naranja NERV

```bash
cp ~/.config/magi/backup/nerv-orange/eww.scss      ~/.config/eww/eww.scss
cp ~/.config/magi/backup/nerv-orange/colors.lua      ~/.config/hypr/config/colors.lua
cp ~/.config/magi/backup/nerv-orange/decorations.lua ~/.config/hypr/config/decorations.lua
cp ~/.config/magi/backup/nerv-orange/misc.lua        ~/.config/hypr/config/misc.lua
noctalia msg color-scheme-set custom MAGI
noctalia msg templates-apply
noctalia msg wallpaper-set DP-1     "$HOME/Imágenes/MAGI/nerv-1920x1080.png"
noctalia msg wallpaper-set HDMI-A-2 "$HOME/Imágenes/MAGI/nerv-1024x768.png"
# o el Rei glitch anterior:
# noctalia msg wallpaper-set DP-1     "$HOME/Imágenes/MAGI/rei-1920x1080.png"
# noctalia msg wallpaper-set HDMI-A-2 "$HOME/Imágenes/MAGI/rei-1024x768.png"
hyprctl reload && eww reload
```

### Volver a los fondos anteriores

```bash
noctalia msg wallpaper-set DP-1     "$HOME/Imágenes/wallhaven-8xqkeofdf_1920x1080.png"
noctalia msg wallpaper-set HDMI-A-2 "$HOME/Imágenes/wallhaven-2yeq39vcvcv_3840x2160.png"
```

O usa `noctalia msg wallpaper-previous <conector>` para deshacer el último cambio.

### Volver al tema monocromo original

1. Comenta la línea `hl.exec_cmd("sleep 2 && $HOME/.local/bin/magi-autostart")`
   en `~/.config/hypr/config/autostart.lua`.
2. `eww kill` y mata los demonios:

   ```bash
   pkill -f bin/magi-telemetry
   pkill -f bin/magi-spectrum
   ```

3. Recupera los widgets de noctalia: `noctalia msg desktop-widgets-show`.
4. Vuelve a la paleta original:

   ```bash
   noctalia msg color-scheme-set wallpaper m3-monochrome
   noctalia msg templates-apply
   ```

5. Restaura Hyprland y los widgets:

   ```bash
   cp ~/.config/magi/backup/colors.lua      ~/.config/hypr/config/colors.lua
   cp ~/.config/magi/backup/decorations.lua ~/.config/hypr/config/decorations.lua
   cp ~/.config/magi/backup/misc.lua        ~/.config/hypr/config/misc.lua
   cp ~/.config/magi/backup/eww.scss.monochrome ~/.config/eww/eww.scss
   cp ~/.config/magi/backup/eww.yuck.monochrome ~/.config/eww/eww.yuck
   hyprctl reload && eww reload
   ```
