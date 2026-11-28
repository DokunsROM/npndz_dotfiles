# niri. Its config file is ~/.local/state/npndz_dotfiles/niri/config.kdl:
# include lines only.

# niri_add_config [file]
# Adds an include of the feature's niri.kdl. A feature with a second niri file
# names it.
niri_add_config() {
    local file
    file=$(feature_file "${1:-niri.kdl}") || return

    echo "include \"$file\"" >> ~/.local/state/npndz_dotfiles/niri/config.kdl
}

# niri_add_import: adds the one import to the user's own config, first, so
# their lines below it still win.
niri_add_import() {
    local line='include "~/.local/state/npndz_dotfiles/niri/config.kdl"'

    import_wanted niri '~/.config/niri/config.kdl' "$line" || return 0

    add_first_line ~/.config/niri/config.kdl "$line" || return
    import_done niri '~/.config/niri/config.kdl'
}
