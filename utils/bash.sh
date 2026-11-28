# bash. Its config file, $BASH_CONFIG, holds lines that source the features'
# files. Paths are written with $HOME, for bash to fill in when it reads them.

# bash_add_config [file]: adds a line that sources the feature's bash.sh.
bash_add_config() {
    local file
    file=$(feature_file "${1:-bash.sh}" '$HOME') || return

    echo ". \"$file\"" >> "$(new_config "$BASH_CONFIG")"
}

# bash_add_import: adds the one import to the end of the user's ~/.bashrc.
bash_add_import() {
    local line=". \"$(home_as '$HOME' "$BASH_CONFIG")\""

    import_wanted bash "$BASH_USER" "$line" || return 0

    # A file whose last line has no newline would get ours glued onto that
    # line. If the last character is not a newline, end the line first.
    if [ -n "$(tail -c1 "$BASH_USER")" ]; then
        echo >> "$BASH_USER" || return
    fi

    echo "$line" >> "$BASH_USER" || return
    import_done bash "$BASH_USER"
}
