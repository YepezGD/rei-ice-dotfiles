-- Look and feel configuration -- REI ICE (claro y celeste)

hl.config({
general = {
        gaps_in = 3,
        gaps_out = 8,
        border_size = 2,
        extend_border_grab_area = 10,
        resize_on_border = true,
        col = {
            -- Celeste de Rei para la ventana activa, borde suave para las inactivas.
            active_border = REIICE,
            inactive_border = REIINACT,
        },
    },
    group = {
        col = {
            border_active = REIICE,
            border_inactive = REIINACT,
            border_locked_active = REIICE_L,
            border_locked_inactive = REIINACT,
        },
        groupbar = {
            col = {
                active = REIICE,
                inactive = REIINACT,
                locked_active = REIICE_L,
                locked_inactive = REIINACT,
            },
        },
    },
    decoration = {
        dim_special = 0.35,
        rounding = 0,
        active_opacity = 0.98,
        inactive_opacity = 0.90,
        fullscreen_opacity = 1,
        -- Menos difuminado: lectura mas nitida, tipo consola MAGI.
        blur = {
            enabled = true,
            size = 4,
            passes = 3,
            special = true,
            popups = true,
        },
        shadow = {
            enabled = true,
            range = 10,
            render_power = 2,
            color = REISHADOW,
        },
    },
})