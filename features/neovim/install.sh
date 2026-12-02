# Neovim is started further down, before Noctalia has ever written this file.
# Empty is enough: the colour scheme leaves things alone until it is filled.
touch "$STATE/nvim/palette.lua"
nvim_add_config
nvim_add_import
noctalia_add_custom_theme_template nvim_palette_template.lua "$STATE/nvim/palette.lua" "pkill -SIGUSR1 -x nvim || true"
sudo dnf install -y neovim ripgrep fd-find nodejs tree-sitter-cli gcc

# Neovim as the editor that terminal programs open (the EDITOR variable).
# Fedora sets it with a package, and nano's is installed by default; the two
# cannot be installed together, so installing Neovim's removes nano's.
sudo dnf install -y --allowerasing neovim-default-editor

# Fetch LazyVim's plugins now, so the first start is not spent waiting. Only
# when Neovim loads our config: if the user's own init.lua was left alone,
# their plugins are theirs to manage.
#
# -u names the file Neovim starts from. Its usual one, the user's init.lua,
# loads our config file, which is not in place until the install ends; the one
# being built is, so Neovim is started from that.
if grep -qsF "npndz_dotfiles/nvim/config.lua" ~/.config/nvim/init.lua; then
    nvim --headless -u "$(new_config "$NVIM_CONFIG")" "+Lazy! sync" +qa
fi
