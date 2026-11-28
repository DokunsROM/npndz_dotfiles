# Neovim. Run by install.sh, from this folder.

# Created empty if it is not there; touch leaves an existing file as it is.
touch ~/.local/state/npndz_dotfiles/nvim/palette.lua
nvim_add_config
nvim_add_import
noctalia_add_custom_theme_template nvim_palette_template.lua ~/.local/state/npndz_dotfiles/nvim/palette.lua "pkill -SIGUSR1 -x nvim || true"
sudo dnf install -y neovim ripgrep fd-find nodejs tree-sitter-cli gcc

# Start Neovim without a window, have LazyVim download its plugins, and quit.
# Only when Neovim loads our config: if the user's own init.lua was left alone,
# their plugins are theirs to manage. (grep -F: plain text, not a pattern.
# -s: say nothing if the file is not there.)
if grep -qsF "npndz_dotfiles/nvim/config.lua" ~/.config/nvim/init.lua; then
    nvim --headless "+Lazy! sync" +qa
fi
