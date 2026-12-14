-- Input configuration

hl.config({
    input = {
        -- sensitivity = -0.25,
        accel_profile = "flat",

        -- Teclado Xtrime/Xtrike Me GK-803 SP (español latinoamericano, ANSI)
        kb_model   = "pc105",
        kb_layout  = "latam",
        kb_variant = "",
        kb_options = "",
    },
     cursor = {
        no_hardware_cursors = true,
	inactive_timeout = 5,
     },
})

hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "down",       action = "close" })
hl.gesture({ fingers = 3, direction = "up",         action = "fullscreen" })
hl.gesture({ fingers = 3, direction = "left",       action = "float" })
