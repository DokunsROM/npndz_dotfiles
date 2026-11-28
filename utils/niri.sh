# niri. Its config file is ~/.local/state/npndz_dotfiles/niri/config.kdl:
# include lines only.

# niri_add_config <file>: adds an include of one of the feature's files.
niri_add_config() {
    echo "include \"~/.local/share/npndz_dotfiles/features/${PWD##*/}/$1\"" >> ~/.local/state/npndz_dotfiles/niri/config.kdl
}

# niri_add_import: adds the one import to the user's own config, first, so
# their lines below it still win.
niri_add_import() {
    local line='include "~/.local/state/npndz_dotfiles/niri/config.kdl"'
    import_wanted niri '~/.config/niri/config.kdl' "$line" || return 0
    add_first_line ~/.config/niri/config.kdl "$line"
}
