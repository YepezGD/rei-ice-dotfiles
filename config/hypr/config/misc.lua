hl.config({
    -- Atajos siempre activos, incluso con una ventana en pantalla completa.
    -- Evita que los clientes (juegos, navegadores, apps Electron) capturen
    -- las teclas y dejen de responder los binds de Hyprland.
    binds = {
        disable_keybind_grabbing = true,
    },
    dwindle = {
        preserve_split = true,
    },
    ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
    },
    misc = {
        col = {
            splash = REIICE,
        },
        middle_click_paste = false,
        animate_manual_resizes = true,
        animate_mouse_windowdragging = true,
        enable_swallow = true,
        swallow_regex = "(kitty|ghostty|[Kk]onsole|Alacritty|gnome-terminal|xfce[0-9]?-terminal)",
        vrr = 0,
    },
    render = {
        -- 1 = forzar scanout directo (juegos a pantalla completa): quita un
        -- frame completo de latencia al compositor. Si aparece tearing o
        -- glitches en algun juego, volver a 2 (auto).
        -- 0 = desactivado: prueba para el stutter de Minecraft Bedrock en
        -- pantalla completa (windowed iba fluido).
        direct_scanout = 0,
    },
    xwayland = {
        force_zero_scaling = true
    },
})
