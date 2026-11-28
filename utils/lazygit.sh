# lazygit. It has no import, but the LG_CONFIG_FILE variable can name several
# config files, and a later one wins. The variable is set in bash's config file.

# lazygit_add_config <file>: makes lazygit read one of the feature's files
# before the user's own.
lazygit_add_config() {
    echo "export LG_CONFIG_FILE=\"\$HOME/.local/share/npndz_dotfiles/features/${PWD##*/}/$1,\$HOME/.config/lazygit/config.yml\"" >> ~/.local/state/npndz_dotfiles/bash/config.sh
}
