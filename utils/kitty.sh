# kitty. Its config file is ~/.local/state/npndz_dotfiles/kitty/config.conf:
# include lines only.

# kitty_add_config <file>: adds an include of one of the feature's files.
kitty_add_config() {
    echo "include \${HOME}/.local/share/npndz_dotfiles/features/${PWD##*/}/$1" >> ~/.local/state/npndz_dotfiles/kitty/config.conf
}

# kitty_add_import: adds the one import to the user's own config, first, so
# their lines below it still win.
kitty_add_import() {
    local line='include ${HOME}/.local/state/npndz_dotfiles/kitty/config.conf'
    import_wanted kitty '~/.config/kitty/kitty.conf' "$line" || return 0
    add_first_line ~/.config/kitty/kitty.conf "$line"
}
