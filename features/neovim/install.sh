# Neovim. Run by install.sh, from this folder.
touch ~/.local/state/npndz_dotfiles/nvim/palette.lua
nvim_add_config nvim.lua
nvim_add_import
noctalia_add_custom_template nvim_palette_template.lua ~/.local/state/npndz_dotfiles/nvim/palette.lua "pkill -SIGUSR1 -x nvim || true"
sudo dnf install -y neovim ripgrep fd-find nodejs tree-sitter-cli gcc
nvim --headless "+Lazy! sync" +qa
