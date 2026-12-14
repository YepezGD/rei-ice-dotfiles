-- ── Movimiento // REI ICE (MAGI SYSTEM) ────────────────────────────────
-- Curvas y animaciones de calidad: entradas suaves, salidas rapidas,
-- movimiento con springs y transiciones de workspace con desvanecido.
-- Ver: https://wiki.hypr.land/Configuring/Animations/

-- Curvas bezier
hl.curve("reiOut",    { type = "bezier", points = { {0.16, 1},   {0.30, 1}   } }) -- expo out
hl.curve("reiIn",     { type = "bezier", points = { {0.70, 0},   {0.84, 0}   } }) -- expo in
hl.curve("reiSmooth", { type = "bezier", points = { {0.25, 0.1}, {0.25, 1}   } })
hl.curve("reiSnap",   { type = "bezier", points = { {0.20, 0},   {0.00, 1}   } })
hl.curve("reiSoft",   { type = "bezier", points = { {0.40, 0},   {0.20, 1}   } })
hl.curve("reiLinear", { type = "bezier", points = { {0, 0},      {1, 1}      } })

-- Springs (amortiguacion alta = sin rebote visible)
hl.curve("reiWindow",    { type = "spring", mass = 1, stiffness = 380, dampening = 40 })
hl.curve("reiWindowOut", { type = "spring", mass = 1, stiffness = 560, dampening = 48 })
hl.curve("reiMove",      { type = "spring", mass = 1, stiffness = 820, dampening = 57 })
hl.curve("reiLayer",     { type = "spring", mass = 1, stiffness = 480, dampening = 44 })

-- Base
hl.animation({ leaf = "global", enabled = true, speed = 6, bezier = "reiOut" })

-- Ventanas: aparecen con popin suave, cierran rapido, se mueven con spring
hl.animation({ leaf = "windows",     enabled = true, speed = 4, bezier = "reiOut",      style = "popin 88%" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 4, spring = "reiWindow",    style = "popin 88%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3, spring = "reiWindowOut", style = "popin 84%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, spring = "reiMove",      style = "slide" })

-- Capas (barra, paneles, OSD): entrada desde escala + fade
hl.animation({ leaf = "layers",     enabled = true, speed = 4, bezier = "reiOut",      style = "popin 96%" })
hl.animation({ leaf = "layersIn",   enabled = true, speed = 4, spring = "reiLayer",     style = "popin 96%" })
hl.animation({ leaf = "layersOut",  enabled = true, speed = 3, spring = "reiWindowOut", style = "popin 94%" })

-- Fades
hl.animation({ leaf = "fadeIn",         enabled = true, speed = 5, bezier = "reiOut"    })
hl.animation({ leaf = "fadeOut",        enabled = true, speed = 4, bezier = "reiIn"     })
hl.animation({ leaf = "fadeSwitch",     enabled = true, speed = 5, bezier = "reiSmooth" })
hl.animation({ leaf = "fadeShadow",     enabled = true, speed = 5, bezier = "reiSmooth" })
hl.animation({ leaf = "fadeGlow",       enabled = true, speed = 5, bezier = "reiSmooth" })
hl.animation({ leaf = "fadeDim",        enabled = true, speed = 5, bezier = "reiSmooth" })
hl.animation({ leaf = "fadeLayers",     enabled = true, speed = 4, bezier = "reiOut"    })
hl.animation({ leaf = "fadeLayersIn",   enabled = true, speed = 4, bezier = "reiOut"    })
hl.animation({ leaf = "fadeLayersOut",  enabled = true, speed = 3, bezier = "reiIn"     })
hl.animation({ leaf = "fadePopups",     enabled = true, speed = 4, bezier = "reiOut"    })
hl.animation({ leaf = "fadePopupsIn",   enabled = true, speed = 4, bezier = "reiOut"    })
hl.animation({ leaf = "fadePopupsOut",  enabled = true, speed = 3, bezier = "reiIn"     })
hl.animation({ leaf = "fadeDpms",       enabled = true, speed = 5, bezier = "reiSmooth" })

-- Workspaces: deslizamiento corto (18 %) con desvanecido
hl.animation({ leaf = "workspaces",    enabled = true, speed = 6, bezier = "reiSmooth", style = "slidefade 18%" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 6, bezier = "reiOut",    style = "slidefade 18%" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 5, bezier = "reiIn",     style = "slidefade 18%" })

-- Workspace especial (scratchpad): cae desde arriba y se desvanece
hl.animation({ leaf = "specialWorkspace",    enabled = true, speed = 5, bezier = "reiOut", style = "slidefadevert top 20%"    })
hl.animation({ leaf = "specialWorkspaceIn",  enabled = true, speed = 5, bezier = "reiOut", style = "slidefadevert top 20%"    })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 4, bezier = "reiIn",  style = "slidefadevert bottom 20%" })

-- Extras
hl.animation({ leaf = "zoomFactor",   enabled = true, speed = 6, bezier = "reiOut" })
hl.animation({ leaf = "monitorAdded", enabled = true, speed = 7, bezier = "reiOut" })
