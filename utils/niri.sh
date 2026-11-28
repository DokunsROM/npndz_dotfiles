# niri. Its config file, $NIRI_CONFIG, holds include lines only.

# niri_add_config [file...]
# Adds an include of the feature's niri.kdl, or of each file named instead.
niri_add_config() {
    local name file

    for name in "${@:-niri.kdl}"; do
        file=$(feature_file "$name") || return

        echo "include \"$file\"" >> "$(new_config "$NIRI_CONFIG")"
    done
}

# niri_add_import
# Adds the one import to the user's own config, first, so their lines below it
# still win.
niri_add_import() {
    local line="include \"$(home_as '~' "$NIRI_CONFIG")\""

    import_wanted niri "$NIRI_USER" "$line" || return 0

    add_first_line "$NIRI_USER" "$line" || return
    import_done niri "$NIRI_USER"
}
