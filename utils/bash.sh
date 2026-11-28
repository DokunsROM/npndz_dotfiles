# bash. Its config file is ~/.local/state/npndz_dotfiles/bash/config.sh:
# lines that source the features' files. The paths are written with $HOME,
# for bash to fill in when it reads the line.

# bash_add_config [file]: adds a line that sources the feature's bash.sh.
bash_add_config() {
    local file
    file=$(feature_file "${1:-bash.sh}") || return

    # Replace the ~ at the start of the path with the text $HOME.
    # (Single quotes keep it as text; ${file/#\~/...} does the replacing.)
    local home='$HOME'

    # The line written is:  . "$HOME/.local/share/…/bash.sh"
    echo ". \"${file/#\~/$home}\"" >> ~/.local/state/npndz_dotfiles/bash/config.sh
}

# bash_add_import: adds the one import to the end of the user's ~/.bashrc.
bash_add_import() {
    # Single quotes: $HOME is written into the file as it is.
    local line='. "$HOME/.local/state/npndz_dotfiles/bash/config.sh"'

    import_wanted bash '~/.bashrc' "$line" || return 0

    # If the file's last line does not end with a newline, ours would be glued
    # onto it. tail -c1 prints the file's last character; $( ) drops a newline,
    # so the result is empty exactly when the file ends properly (or is empty).
    if [ -n "$(tail -c1 ~/.bashrc)" ]; then
        echo >> ~/.bashrc || return
    fi

    echo "$line" >> ~/.bashrc || return
    import_done bash '~/.bashrc'
}
