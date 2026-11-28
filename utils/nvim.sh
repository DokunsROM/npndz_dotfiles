# Neovim. Its config file, $NVIM_CONFIG, holds the code that starts the plugin
# manager, and the plugin specs it is given.

# nvim_add_config [file...]
# Adds the feature's nvim.lua to the plugin specs, or each file named instead.
# A file returns plugin specs, in LazyVim's own format.
nvim_add_config() {
    local name

    for name in "${@:-nvim.lua}"; do
        nvim_add_spec "$name" || return
    done
}

# nvim_add_spec <file>: adds one of the feature's files to the plugin specs.
nvim_add_spec() {
    local file
    file=$(feature_file "$1") || return

    local spec="    dofile(vim.fn.expand(\"$file\")),"

    # The first spec to arrive finds the file empty and writes it whole.
    if [ ! -s "$(new_config "$NVIM_CONFIG")" ]; then
        local bootstrap
        bootstrap="$(home_as '~' "$REPO")/features/neovim/bootstrap.lua"

        cat > "$(new_config "$NVIM_CONFIG")" <<LUA
dofile(vim.fn.expand("$bootstrap"))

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

    # Put the spec in just above the comment that starts the user's own part,
    # so ours always come before theirs, in the order the features ran.
    local rest
    rest=$(awk -v spec="$spec" '
        /-- The user.s own, last/ { print spec }
        { print }
    ' "$(new_config "$NVIM_CONFIG")") || return

    printf '%s\n' "$rest" > "$(new_config "$NVIM_CONFIG")"
}

# nvim_add_import
# Adds the one import to the user's own init.lua. The exception among the
# imports: a user who already has a Neovim config of their own keeps it
# untouched, because two plugin-manager setups in one config conflict. They
# are told so at the end of the install.
nvim_add_import() {
    local line="dofile(vim.fn.expand(\"$(home_as '~' "$NVIM_CONFIG")\"))"
    local init=$NVIM_USER

    # An init.vim beside it: Neovim does not start cleanly with both.
    if [ -e "${init%/*}/init.vim" ]; then
        tell_user "Neovim: you already have your own ~/.config/nvim/init.vim, so it was left alone and the LazyVim preset is not loaded."
        return 0
    fi

    # An init.lua that is theirs: it lacks our line, and the record does not
    # say we ever added it (so they did not simply remove it).
    if [ -e "$init" ] && ! grep -qxF -- "$line" "$init" && ! recorded import nvim; then
        tell_user "Neovim: you already have your own ~/.config/nvim/init.lua, so it was left alone and the LazyVim preset is not loaded. To load it, add this line to that file: $line"
        return 0
    fi

    import_wanted nvim "$init" "$line" || return 0

    add_first_line "$init" "$line" || return
    import_done nvim "$init"
}
