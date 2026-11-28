# bash. Its config file, $BASH_CONFIG, holds lines that source the features'
# files. The paths are written with $HOME, for bash to fill in when it reads
# the line. (Single quotes around '$HOME' keep it as text.)

# bash_add_config [file]: adds a line that sources the feature's bash.sh.
bash_add_config() {
    local file
    file=$(feature_file "${1:-bash.sh}" '$HOME') || return

    # The line written is:  . "$HOME/.local/share/…/bash.sh"
    echo ". \"$file\"" >> "$BASH_CONFIG"
}

# bash_add_import: adds the one import to the end of the user's ~/.bashrc.
bash_add_import() {
    local line=". \"$(home_as '$HOME' "$BASH_CONFIG")\""

    import_wanted bash "$BASH_USER" "$line" || return 0

    # If the file's last line does not end with a newline, ours would be glued
    # onto it. tail -c1 prints the file's last character; $( ) drops a newline,
    # so the result is empty exactly when the file ends properly (or is empty).
    if [ -n "$(tail -c1 "$BASH_USER")" ]; then
        echo >> "$BASH_USER" || return
    fi

    echo "$line" >> "$BASH_USER" || return
    import_done bash "$BASH_USER"
}
