# Neovim. Run by install.sh, from this folder.

# Created empty if it is not there; touch leaves an existing file as it is.
touch ~/.local/state/npndz_dotfiles/nvim/palette.lua
nvim_add_config
nvim_add_import
noctalia_add_custom_theme_template nvim_palette_template.lua ~/.local/state/npndz_dotfiles/nvim/palette.lua "pkill -SIGUSR1 -x nvim || true"
sudo dnf install -y neovim ripgrep fd-find nodejs tree-sitter-cli gcc

# Start Neovim without a window, have LazyVim download its plugins, and quit.
nvim --headless "+Lazy! sync" +qa
