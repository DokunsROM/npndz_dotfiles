# bash. Its config file is ~/.local/state/npndz_dotfiles/bash/config.sh:
# lines that source the features' files.

# bash_add_config <file>: adds a line that sources one of the feature's files.
bash_add_config() {
    echo ". \"\$HOME/.local/share/npndz_dotfiles/features/${PWD##*/}/$1\"" >> ~/.local/state/npndz_dotfiles/bash/config.sh
}

# bash_add_import: adds the one import to the end of the user's ~/.bashrc.
bash_add_import() {
    local line='. "$HOME/.local/state/npndz_dotfiles/bash/config.sh"'
    import_wanted bash '~/.bashrc' "$line" || return 0
    echo "$line" >> ~/.bashrc
}
