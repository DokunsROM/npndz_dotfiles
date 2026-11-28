# niri. Its config file, $NIRI_CONFIG, holds include lines only.

# niri_add_config [file]
# Adds an include of the feature's niri.kdl. A feature with a second niri file
# names it.
niri_add_config() {
    local file
    file=$(feature_file "${1:-niri.kdl}") || return

    echo "include \"$file\"" >> "$NIRI_CONFIG"
}

# niri_add_import: adds the one import to the user's own config, first, so
# their lines below it still win.
niri_add_import() {
    # niri reads ~ in an include.
    local line="include \"$(home_as '~' "$NIRI_CONFIG")\""

    import_wanted niri "$NIRI_USER" "$line" || return 0

    add_first_line "$NIRI_USER" "$line" || return
    import_done niri "$NIRI_USER"
}
