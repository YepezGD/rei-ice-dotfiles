-- Arranque automatico // REI ICE / MAGI SYSTEM
-- Con UWSM los programas se lanzan como servicios de usuario; aqui van los
-- que necesitan el compositor ya listo.

hl.on("hyprland.start", function ()
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    hl.exec_cmd("noctalia")
    hl.exec_cmd("xhost +SI:localuser:root")

    -- Paleta REI, fondos y plantillas de Noctalia en el primer inicio.
    hl.exec_cmd("sleep 2 && $HOME/.local/bin/rei-ice-first-run")

    -- Widgets MAGI: se lanzan despues de que el compositor y el entorno de
    -- sesion esten listos, para que eww use Wayland y no X11.
    hl.exec_cmd("sleep 3 && $HOME/.local/bin/magi-autostart")
end)

hl.exec_cmd("sleep 1 && hyprctl setcursor Bibata-Modern-Ice 24")
