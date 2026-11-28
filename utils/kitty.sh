# kitty. Its config file, $KITTY_CONFIG, holds include lines only. kitty does
# not read ~ in an include, but it does read ${HOME}, so paths are written
# that way.

# kitty_add_config [file...]
# Adds an include of the feature's kitty.conf, or of each file named instead.
kitty_add_config() {
    local name file

    for name in "${@:-kitty.conf}"; do
        file=$(feature_file "$name" '${HOME}') || return

        echo "include $file" >> "$(new_config "$KITTY_CONFIG")"
    done
}

# kitty_add_import
# Adds the one import to the user's own config, first, so their lines below it
# still win.
kitty_add_import() {
    local line="include $(home_as '${HOME}' "$KITTY_CONFIG")"

    import_wanted kitty "$KITTY_USER" "$line" || return 0

    add_first_line "$KITTY_USER" "$line" || return
    import_done kitty "$KITTY_USER"
}
