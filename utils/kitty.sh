# kitty. Its config file is ~/.local/state/npndz_dotfiles/kitty/config.conf:
# include lines only. kitty does not read ~ in an include, but it does read
# ${HOME}, so the paths are written that way.

# kitty_add_config [file]: adds an include of the feature's kitty.conf.
kitty_add_config() {
    local file
    file=$(feature_file "${1:-kitty.conf}") || return

    # Replace the ~ at the start of the path with the text ${HOME}.
    # (Single quotes keep it as text; ${file/#\~/...} does the replacing.)
    local home='${HOME}'
    echo "include ${file/#\~/$home}" >> ~/.local/state/npndz_dotfiles/kitty/config.conf
}

# kitty_add_import: adds the one import to the user's own config, first, so
# their lines below it still win.
kitty_add_import() {
    # Single quotes: ${HOME} is written into the file as it is, for kitty to read.
    local line='include ${HOME}/.local/state/npndz_dotfiles/kitty/config.conf'

    import_wanted kitty '~/.config/kitty/kitty.conf' "$line" || return 0

    add_first_line ~/.config/kitty/kitty.conf "$line" || return
    import_done kitty '~/.config/kitty/kitty.conf'
}
