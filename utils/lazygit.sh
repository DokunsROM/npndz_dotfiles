# lazygit. It has no import, but the LG_CONFIG_FILE variable can name several
# config files, separated by commas, and a later one wins. The variable is set
# in bash's config file.

# lazygit_add_config [file]
# Makes lazygit read the feature's lazygit.yml, then the user's own config.
lazygit_add_config() {
    local ours
    ours=$(feature_file "${1:-lazygit.yml}" '$HOME') || return
    local users='$HOME/.config/lazygit/config.yml'

    echo "export LG_CONFIG_FILE=\"$ours,$users\"" >> "$(new_config "$BASH_CONFIG")"
}
