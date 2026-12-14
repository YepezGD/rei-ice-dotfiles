# Configuracion de Fish // REI ICE
# CachyOS / Arch trae su propia configuracion; en Nobara / Fedora no existe,
# asi que solo se carga si esta presente.
if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
end

# Rutas de usuario
fish_add_path "$HOME/.local/bin"

# El prompt Pure se instala con fish-pure-prompt (Arch) o con Fisher
# (Fedora/Nobara). Si no esta, Fish usa su prompt por defecto.

# Saludo
# function fish_greeting
# end
