# kitty. Its config file, $KITTY_CONFIG, holds include lines only. kitty does
# not read ~ in an include, but it does read ${HOME}, so the paths are written
# that way. (Single quotes around '${HOME}' keep it as text.)

# kitty_add_config [file]: adds an include of the feature's kitty.conf.
kitty_add_config() {
    local file
    file=$(feature_file "${1:-kitty.conf}" '${HOME}') || return

    echo "include $file" >> "$KITTY_CONFIG"
}

# kitty_add_import: adds the one import to the user's own config, first, so
# their lines below it still win.
kitty_add_import() {
    local line="include $(home_as '${HOME}' "$KITTY_CONFIG")"

    import_wanted kitty "$KITTY_USER" "$line" || return 0

    add_first_line "$KITTY_USER" "$line" || return
    import_done kitty "$KITTY_USER"
}
