# Rei Ayanami // REI ICE — Brave + Discord + OBS + WhatsApp + Telegram

Personalización REI ICE para Brave, Discord, OBS Studio, WhatsApp (Whatsie)
y Telegram Desktop, a juego con Hyprland y Steam.

Paleta: navy `#0b1118` / `#070a12`, cian `#5aaee0`, rojo Rei `#e23a4e`,
blanco `#e8f2fa`, esquinas rectas, hairlines de 1px, Rajdhani + JetBrains Mono.

> **Instalación automática:** `install.sh` copia esta carpeta a
> `~/.local/share/rei-ayanami/` y ejecuta `rei-app-themes`, que crea los
> lanzadores de Brave y WhatsApp, activa el tema de Discord/Vencord y el de
> OBS cuando están instalados. Telegram se aplica a mano (más abajo).
> Para reaplicar: `rei-app-themes` o `rei-app-themes --only brave,obs`.

---

## Brave

Personalización completa: tema del navegador + **Nueva pestaña propia**
(REI // ICE) + limpieza de la interfaz de Brave. Todo se carga con dos
extensiones desempaquetadas mediante un lanzador, así que sobrevive a
reinicios y actualizaciones sin tocar el perfil.

### Cómo se lanza

`~/.local/bin/brave` es un wrapper (va primero en el `PATH`) que ejecuta:

```bash
/opt/brave-bin/brave \
  --load-extension=<brave-theme>,<brave-ntp> \
  "$@"
```

- Lanzador de escritorio: `~/.local/share/applications/brave-browser.desktop`
  (`Name=Brave // REI ICE`, icono Rei, `Exec=brave %U`).
- Icono: `~/.local/share/icons/rei-ayanami/brave-rei.png`.
- Lanzar `/usr/bin/brave` directamente abre Brave **sin** el tema ni la NTP
  (útil para comparar o volver a lo stock).

### Extensiones

| Extensión | Ruta | ID |
| --- | --- | --- |
| Tema REI ICE | `~/.local/share/rei-ayanami/brave-theme` | `elccgahbipdliegljfdcohkeichkkjeb` |
| Nueva pestaña REI // ICE | `~/.local/share/rei-ayanami/brave-ntp` | `knfcpkndngbjlegfpfahgnpphpeefojd` |

El tema pinta frame/toolbar/pestañas en navy, texto blanco hielo y acentos
cian. La NTP sustituye por completo la página de nueva pestaña.

### Nueva pestaña (REI // ICE)

- Reloj grande, fecha, semana ISO, zona horaria y temporizador de sesión.
- Buscador: **Google** para texto, apertura directa si parece una URL.
  Escribe en cualquier sitio para buscar; `/` enfoca, `Esc` sale.
- Motor de búsqueda del navegador: **Google** (barra de direcciones y NTP).
- 8 accesos rápidos (YouTube, GitHub, Steam, Discord, Reddit, X, Twitch,
  Gmail) con teclas `1`–`8`. Se editan con `E` y se guardan en `localStorage`.
- Rail de telemetría decorativo; en anchos ≤1180 px se convierte en una
  tira compacta de 3 medidores.
- Rejilla, scanlines, barrido y viñeta; respeta `prefers-reduced-motion`.
- Fondos: **CITY** (por defecto), ICE y CLOSE. Se cambian con `B`.
- Acento: **ICE** o **CRIMSON**, con `T`.
- Ayuda de atajos con `?`.

### Limpieza de la interfaz de Brave

Preferencias aplicadas (perfil `Default`):

- Sidebar oculta (`brave.sidebar.sidebar_show_option=3`,
  `brave.show_side_panel_button=false`).
- Sin botones de favoritos, captura, wallet ni Leo
  (`brave.show_bookmarks_button`, `brave.show_screenshot_button`,
  `brave.wallet.show_wallet_icon_on_toolbar`,
  `brave.ai_chat.show_toolbar_button` = `false`).
- Rewards fuera de la barra de direcciones y widgets de la NTP nativa
  (news, VPN, rewards, together) desactivados.
- Pie nativo de nueva pestaña desactivado
  (`ntp_footer.settings.extension_attribution=false`,
  `NewTabPage.FooterVisible=false`). Ese pie era la atribución de la
  extensión que sobrescribe la NTP.
- Perfil renombrado a `REI // ICE` en `Local State`.

Los iconos de extensiones propias (Proton Pass, Plasma Integration,
Dark Reader) se dejan intactos. Para ocultarlos, usa el menú de piezas
(`🧩`) → fijar/desfijar; no se desinstala nada.

### Modo oscuro global (Dark Reader + paleta REI)

**Dark Reader** aplica modo oscuro a **todas** las webs (claras y ya
oscuras) con la paleta REI:

| Ajuste | Valor |
| --- | --- |
| Fondo (`darkSchemeBackgroundColor`) | `#0b1118` |
| Texto (`darkSchemeTextColor`) | `#e8f2fa` |
| Esquema claro de respaldo | fondo `#e8f2fa`, texto `#0b1118` |
| Selección (`selectionColor`) | `#5aaee0` (texto negro automático) |
| Scrollbar (`scrollbarColor`) | `#5aaee0` |
| Motor | Dinámico (`dynamicTheme`) |
| Controles del sistema | Oscuros (`styleSystemControls`) |
| Detectar tema oscuro | Desactivado (fuerza REI también en webs oscuras) |

La configuración vive en el almacenamiento `sync` de la extensión, así
que persiste entre reinicios. Copia completa de referencia (importable
desde Dark Reader → Ajustes → Gestionar ajustes → Importar):
`~/.local/share/rei-ayanami/dark-reader-rei-settings.json`.

Para desactivarlo: icono de Dark Reader → interruptor general, o
`brave://extensions` → Dark Reader → Quitar. El resto del tema REI no
depende de Dark Reader.

### Volver al fondo clásico de la NTP nativa

La NTP nativa sigue configurada como respaldo (fondo
`rei-ice-1920x1080.png`, reloj 24 h, sin news/stats). Si desactivas la
extensión, la nueva pestaña seguirá viéndose REI.

Para volver al fondo antiguo: Nueva pestaña → engranaje (Personalizar) →
Imagen de fondo → `wallhaven-8xqkeofdf_1920x1080.png` (sigue en la lista).

### Desactivar / volver a Brave stock

- **Temporal:** ejecuta `/usr/bin/brave` (sin wrapper) o borra el wrapper.
- **Permanente:**
  1. `rm ~/.local/bin/brave`
  2. Restaura o elimina `~/.local/share/applications/brave-browser.desktop`.
  3. Copia las preferencias de `~/.local/share/rei-ayanami/backups/<fecha>/`.
  4. Reinicia Brave.

El tema y la NTP no se instalan en el perfil: al quitar el wrapper dejan de
cargarse. Para quitar solo una parte, edita la línea `--load-extension` del
wrapper y elimina la ruta correspondiente.

### Si Brave se actualiza

El wrapper sigue funcionando. Si el tema dejara de aplicarse, borra
`~/.local/share/rei-ayanami/brave-theme/Cached Theme.pak` y vuelve a abrir
Brave (se regenera). Los IDs son estables porque dependen de la ruta.

### Copias de seguridad

`~/.local/share/rei-ayanami/backups/<fecha-hora>/` contiene `Preferences`,
`Local State`, el manifest del tema y `Cached Theme.pak`. La copia más
reciente: `ls -dt ~/.local/share/rei-ayanami/backups/*/ | head -1`.

### Notas

- El tema controla barra de pestañas, toolbar, textos y acentos; la barra
  de direcciones y el anillo de foco los dibuja Brave con su estilo.
- Brave 157.x / Chromium 157: los prefs antiguos de Rewards
  (`brave.show_brave_rewards_button`) están obsoletos; el botón actual se
  controla con `brave.rewards.show_brave_rewards_button_in_location_bar`.

---

## Discord

Tema CSS para **Vencord**:

- Fondo Rei difuminado y virado a la paleta, con scanlines CRT.
- Esquinas rectas en toda la UI (avatares siguen redondos).
- Vidrio esmerilado en barra de servidores, canales, miembros y panel de usuario.
- Logo de Rei en el botón de inicio.
- Tipografías Rajdhani (UI) + JetBrains Mono (timestamps, código, tooltips).
- Acentos cian, badges y menciones en rojo Rei.
- Título de ventana con prefijo `REI //`.
- Botones primarios cian con texto navy.

### Dónde está

- Tema activo de Vencord: `~/.config/Vencord/themes/ReiAyanami.theme.css`
- Copia estable / fuentes: `~/.local/share/rei-ayanami/discord-theme`
- Fondo usado: `~/.local/share/rei-ayanami/discord-theme/rei-discord-bg.webp`

### Activar / desactivar

Vencord: **Ajustes → Vencord → Themes** y marca/desmarca
**Rei Ayanami // REI ICE**.

También puedes editar `~/.config/Vencord/settings/settings.json`:

```json
"enabledThemes": ["ReiAyanami.theme.css"]
```

### Si Discord se actualiza

Vencord parchea `~/.config/discord/app-<versión>/resources/app.asar`.
Cuando Discord instala una versión nueva, hay que reaplicar el parche:

```bash
~/.local/share/rei-ayanami/discord-theme/reinstall-vencord.sh
```

El script:
- localiza la instalación `~/.config/discord/app-*` más reciente,
- reutiliza el instalador guardado en `discord-theme/bin/` (lo descarga si falta),
- cierra Discord si está abierto (pide confirmación),
- reaplica el parche de Vencord y reactiva el tema.

Opciones: `--force` (no pregunta), `--no-close` (falla si Discord está abierto).

Después, abre Discord con `discord`.

### Desinstalar Vencord (volver a Discord limpio)

```bash
~/.local/share/rei-ayanami/discord-theme/bin/VencordInstallerCli-linux \
  -uninstall -location "$(ls -d ~/.config/discord/app-* | sort -V | tail -1)"
```

Si el instalador no estuviera, descárgalo desde
<https://github.com/Vencord/Installer/releases> (asset `VencordInstallerCli-linux`).

---

## OBS Studio

Tema **REI ICE** para OBS Studio (Flatpak `com.obsproject.Studio`, 33.0.0),
construido como variante del tema base **Yami** del propio OBS.

- Fondo Rei en duotono hielo (`rei-ice` → navy/cian), con scanlines,
  rejilla y viñeta.
- Docks translúcidos sobre el fondo (vidrio), títulos con hairline cian.
- Paleta navy `#0b1118` / cian `#5aaee0` / rojo Rei `#e23a4e`.
- Esquinas rectas en toda la UI, tabs cuadradas con subrayado cian,
  bordes de 1px.
- Rajdhani en la interfaz y JetBrains Mono en relojes, contadores y
  valores numéricos.
- Botón de grabación en rojo Rei cuando está activo; emisión en cian.

### Dónde está

| Qué | Ruta |
| --- | --- |
| Tema | `~/.var/app/com.obsproject.Studio/config/obs-studio/themes/ReiAyanami.ovt` |
| Fondo | `~/.var/app/com.obsproject.Studio/config/obs-studio/themes/ReiAyanami/bg-rei.png` |
| Config | `~/.var/app/com.obsproject.Studio/config/obs-studio/user.ini` |
| Respaldo | `~/.var/app/com.obsproject.Studio/config/obs-studio/user.ini.bak-rei` |
| Copia estable / fuentes | `~/.local/share/rei-ayanami/obs-theme` |

El tema se identifica como `com.rei.ayanami.obs` y extiende
`com.obsproject.Yami`. La selección vive en `[Appearance]` de `user.ini`:

```ini
[Appearance]
FontScale=10
Density=1
Theme=com.rei.ayanami.obs
AutoReload=true
```

`AutoReload=true` recarga el tema al guardar el `.ovt` (útil para ajustar
en vivo). Los temas **nuevos** solo se descubren al reiniciar OBS.

### Activar / cambiar

En OBS: **Ajustes → Apariencia → Tema: Yami · Estilo: REI ICE**.

Si editas `user.ini` con OBS abierto, ciérralo primero: OBS reescribe el
archivo al salir y perderías el cambio.

### Regenerar el fondo

```bash
SRC=~/.local/share/Steam/millennium/themes/ReiAyanami/assets/rei-ice.webp
OUT=~/.var/app/com.obsproject.Studio/config/obs-studio/themes/ReiAyanami
magick "$SRC" -resize 1920x1080! -colorspace Gray -blur 0x1.2 \
  -level 3%,94% +level-colors '#050a10','#b6dff5' -modulate 66,100,100 \
  "$OUT/base.png"
magick -size 1x3 xc:none -fill 'rgba(0,0,0,0.28)' -draw 'point 0,0' "$OUT/scan.png"
magick "$OUT/base.png" \( -size 1920x1080 tile:"$OUT/scan.png" \) \
  -compose over -composite "$OUT/scanfull.png"
magick "$OUT/scanfull.png" \
  \( -size 1920x1080 radial-gradient:'rgba(0,0,0,0)'-'rgba(0,0,0,0.74)' \) \
  -compose over -composite "$OUT/bg-rei.png"
rm -f "$OUT/base.png" "$OUT/scan.png" "$OUT/scanfull.png"
```

### Volver a Yami / OBS limpio

1. Cierra OBS.
2. En `user.ini`, pon `Theme=com.obsproject.Yami` (o borra la línea).
3. Opcional: borra `themes/ReiAyanami.ovt` y `themes/ReiAyanami/`.
4. Abre OBS.

Para restaurar también la configuración previa:
`cp user.ini.bak-rei user.ini` (con OBS cerrado).

---

## WhatsApp (Whatsie)

Tema **REI ICE** para Whatsie 6.2.0 (Flatpak `com.ktechpit.whatsie`),
aplicado sobre WhatsApp Web mediante el protocolo DevTools de QtWebEngine.

- Remapeo automático de **todos** los tokens CSS de WhatsApp Web (~1200
  variables `--x*` y `--WDS-*`) a la paleta REI: superficies opacas navy,
  texto hielo, acentos cian y estados en rojo Rei.
- Capa visual: fondo Rei translúcido, scanlines, viñeta, Rajdhani +
  JetBrains Mono, hairlines cian, esquinas de 2px, badges rojos y la marca
  `REI // ICE` en la cabecera.
- Franja Rei en el rail de navegación izquierdo.

### Cómo funciona

Whatsie no expone CSS personalizado en la versión 6.2.0, así que el tema
vive fuera de la app:

1. `whatsie-rei` arranca Whatsie con `QTWEBENGINE_REMOTE_DEBUGGING=9222`.
2. `rei-injector.py` se conecta al endpoint DevTools, instala la hoja en
   cada documento nuevo (`Page.addScriptToEvaluateOnNewDocument`) y la
   vuelve a aplicar a la página viva.
3. `rei-whatsapp.css` se vigila por fecha de modificación: al regenerarlo
   basta con guardarlo y el inyector lo recarga en ~5 s.

### Dónde está

| Qué | Ruta |
| --- | --- |
| Lanzador | `~/.local/share/rei-ayanami/whatsie/whatsie-rei` |
| Inyector | `~/.local/share/rei-ayanami/whatsie/rei-injector.py` |
| Cliente CDP | `~/.local/share/rei-ayanami/whatsie/cdp.py` |
| Hoja activa | `~/.local/share/rei-ayanami/whatsie/rei-whatsapp.css` |
| Generador / tokens | `~/.local/share/rei-ayanami/whatsie/build_css.py`, `gen-css.js`, `wa-tokens.css` |
| Log | `~/.local/share/rei-ayanami/whatsie/injector.log` |
| Lanzador de escritorio | `~/.local/share/applications/com.ktechpit.whatsie.desktop` |

### Activar / desactivar

- **Activar:** abre *WhatsApp · REI* desde el menú, o ejecuta
  `~/.local/share/rei-ayanami/whatsie/whatsie-rei`.
- **Solo para esta sesión:** el tema se puede quitar con
  `document.getElementById('rei-ice').remove()` desde la consola DevTools
  (`http://127.0.0.1:9222`).
- **Volver a Whatsie limpio:** cierra Whatsie (`--quit`), borra el
  `.desktop` de `~/.local/share/applications/` y lanza
  `/usr/bin/flatpak run com.ktechpit.whatsie`. El tema no toca la sesión de
  WhatsApp: no hay que volver a escanear el QR.

### Regenerar la hoja

El generador lee los tokens de la **página limpia** (sin el tema inyectado);
si ya está tematizada, reutiliza la caché para no remapear dos veces:

```bash
cd ~/.local/share/rei-ayanami/whatsie
python3 build_css.py            # usa wa-tokens.css cacheado + capa REI
python3 build_css.py --refresh  # relee tokens (requiere Whatsie sin tema)
```

El resultado se escribe directamente en `rei-whatsapp.css` y el inyector lo
recarga solo. Para forzar la recarga inmediata sin esperar:
`pkill -f '[r]ei-injector\.py'` y vuelve a abrir el lanzador.

### Notas

- Si Whatsie se inicia sin el lanzador, el puerto 9222 no existe y el tema
  no se aplica (la app sigue funcionando normal).
- El inyector espera hasta 3 min a que aparezca la página; es normal ver
  `reconnect: Connection refused` en el log mientras arranca.
- Las imágenes de fondo y el CSS se incrustan como `data:` URI dentro de
  `rei-whatsapp.css` (~1 MB); no dependen de archivos externos.

---

## Telegram Desktop

Tema `.tdesktop-theme` nativo (ZIP con `colors.tdesktop-theme` +
`background.jpg`) generado a partir de la paleta oficial `night` de
Telegram, remapeada a REI.

- Lista de chats, barra lateral, menús y cabecera en navy.
- Burbujas entrantes navy translúcido y salientes azul acero.
- Acentos cian, contadores y badges en rojo Rei, texto hielo.
- Fondo vertical 1200×1600: Rei en duotono en la mitad inferior, degradado
  oscuro arriba para no perder legibilidad.

### Dónde está

| Qué | Ruta |
| --- | --- |
| Tema aplicado (ZIP) | `~/.local/share/rei-ayanami/telegram-theme/ReiAyanami.tdesktop-theme` |
| Colores | `~/.local/share/rei-ayanami/telegram-theme/colors.tdesktop-theme` |
| Fondo | `~/.local/share/rei-ayanami/telegram-theme/background.jpg` |
| Generador | `~/.local/share/rei-ayanami/telegram-theme/make_theme.py` |

El tema queda guardado cifrado en `~/.local/share/TelegramDesktop/tdata/`,
así que **persiste tras reiniciar** sin hacer nada más.

### Aplicar / cambiar

1. Abre Telegram.
2. Envía el `.tdesktop-theme` a **Mensajes guardados** (arrástralo o usa el
   clip).
3. Pulsa el archivo → **Apply this theme**.
4. Confirma con **Keep changes** (el aviso dura ~14 s; si expira, vuelve a
   aplicarlo).

La CLI **no** importa temas: `Telegram archivo.tdesktop-theme` lo envía como
mensaje (diálogo *Forward to…*). Hay que pasar por Mensajes guardados.

### Regenerar el tema

```bash
python3 ~/.local/share/rei-ayanami/telegram-theme/make_theme.py
```

Reescribe el ZIP en la misma carpeta. Después vuelve a enviarlo a Mensajes
guardados y aplicarlo. El generador usa la paleta `night` incluida en
`telegram-theme/night/` y el fondo Rei de
`~/.local/share/rei-ayanami/obs-theme/assets/bg-rei.png`.

### Volver al tema por defecto

**Ajustes → Ajustes de chat → Tema →** elige *Night* (o *Classic*). También
puedes borrar el mensaje del tema en Mensajes guardados; el tema activo no
se borra hasta cambiarlo.


---

## Noctalia (shell)

Transparencia tipo vidrio en la shell, a juego con REI ICE: barra, dock,
paneles flotantes, notificaciones y OSD dejan ver el wallpaper con blur del
compositor.

| Elemento | Ajuste |
| --- | --- |
| Barra | `background_opacity = 0.78`, `compositor_blur = true` |
| Cápsulas de la barra | `opacity = 0.82` |
| Dock | `background_opacity = 0.78`, `compositor_blur = true`, `shadow = false` |
| Dock: forma y borde | `radius = 10`, `border = "outline_variant"`, `border_width = 1` |
| Dock: animaciones | `magnification = true`, `magnification_scale = 1.45` |
| Paneles flotantes | `[shell.panel] transparency_mode = "glass"` |
| Notificaciones | `background_opacity = 0.90` |
| OSD | `background_opacity = 0.90` |
| Ventana de Ajustes | `settings_window_translucent = true` |

El blur de las capas se pide desde Hyprland (`windowrules.lua`) con reglas
`blur = true` para `noctalia-bar-*`, `noctalia-panel`, `noctalia-notification`
y `noctalia-osd`. El dock **no** lleva regla de blur en Hyprland: al ocultarse
solo (auto-hide) dejaba su rectángulo de blur flotando sobre la ventana.

> **Dock sin halo.** El «cuadro de glow» pegado al dock tenía dos causas: la
> regla de blur de Hyprland para `noctalia-dock` (el rectángulo difuminado se
> quedaba visible cuando el dock se ocultaba detrás de una ventana) y la sombra
> propia (`dock.shadow`). Se quitaron ambas. Se conservan la transparencia
> (`background_opacity = 0.78`), el blur interno de Noctalia
> (`compositor_blur = true`) y las animaciones de magnificación al pasar el
> cursor. Para recuperar la sombra: `noctalia msg config-set dock.shadow true`
> y `noctalia msg dock-reload`.

Archivos:

- `~/.config/noctalia/config.toml` — copia previa en
  `config.toml.bak-rei-transparency`.
- `~/.local/state/noctalia/settings.toml` — ajustes del dock (sombra,
  magnificación, radio y borde); copia previa en
  `settings.toml.bak-rei-dock`.
- `~/.config/hypr/config/windowrules.lua` — copia previa en
  `windowrules.lua.bak-rei-transparency`.

Para más o menos vidrio, cambia `background_opacity` (0 = invisible,
1 = opaco) y recarga:

```bash
noctalia msg config-reload
```

Para volver atrás:

```bash
cp ~/.config/noctalia/config.toml.bak-rei-transparency ~/.config/noctalia/config.toml
cp ~/.local/state/noctalia/settings.toml.bak-rei-dock ~/.local/state/noctalia/settings.toml
cp ~/.config/hypr/config/windowrules.lua.bak-rei-transparency ~/.config/hypr/config/windowrules.lua
hyprctl reload
```
