# Neovim. Its config file is ~/.local/state/npndz_dotfiles/nvim/config.lua:
# the code that starts the plugin manager, and the plugin specs it is given.

# nvim_add_config <file>: adds one of the feature's files to the plugin specs.
# The file returns plugin specs, in LazyVim's own format.
nvim_add_config() {
    local config=~/.local/state/npndz_dotfiles/nvim/config.lua
    local spec="    dofile(vim.fn.expand(\"~/.local/share/npndz_dotfiles/features/${PWD##*/}/$1\")),"
    # The first spec to arrive writes the file around itself.
    if [ ! -s "$config" ]; then
        cat > "$config" <<'LUA'
dofile(vim.fn.expand("~/.local/share/npndz_dotfiles/features/neovim/bootstrap.lua"))

require("lazy").setup({
  spec = {
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    -- The user's own, last, so it overrides the preset. Only if they have any.
    vim.uv.fs_stat(vim.fn.stdpath("config") .. "/lua/plugins") and { import = "plugins" } or nil,
  },
  -- Kept out of the user's config folder.
  lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json",
})
LUA
    fi
    # Ours go above the user's own.
    local rest
    rest=$(awk -v spec="$spec" '/-- The user.s own, last/ { print spec } { print }' "$config")
    printf '%s\n' "$rest" > "$config"
}

# nvim_add_import: adds the one import to the user's own init.lua. If they
# already have an init.lua of their own, it is left alone: two plugin-manager
# setups in one config conflict.
nvim_add_import() {
    local line='dofile(vim.fn.expand("~/.local/state/npndz_dotfiles/nvim/config.lua"))'
    if [ -e ~/.config/nvim/init.lua ] && ! grep -qxF -- "$line" ~/.config/nvim/init.lua && ! grep -q '^import  *nvim ' "$RECORD"; then
        tell_user "Neovim: you already have your own ~/.config/nvim/init.lua, so it was left alone and the LazyVim preset is not loaded. To load it, add this line to that file: $line"
        return 0
    fi
    import_wanted nvim '~/.config/nvim/init.lua' "$line" || return 0
    add_first_line ~/.config/nvim/init.lua "$line"
}
