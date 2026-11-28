# lazygit. It has no import, but the LG_CONFIG_FILE variable can name several
# config files, separated by commas, and a later one wins. The variable is set
# in bash's config file.

# lazygit_add_config [file]: makes lazygit read the feature's lazygit.yml
# before the user's own config.
lazygit_add_config() {
    local file
    file=$(feature_file "${1:-lazygit.yml}") || return

    # Ours first, then the user's. $HOME is written as text, for bash to fill in.
    # (Single quotes keep $HOME as text; ${file/#\~/...} puts it in place of the ~.)
    local home='$HOME'
    local ours=${file/#\~/$home}
    local users='$HOME/.config/lazygit/config.yml'

    echo "export LG_CONFIG_FILE=\"$ours,$users\"" >> ~/.local/state/npndz_dotfiles/bash/config.sh
}
