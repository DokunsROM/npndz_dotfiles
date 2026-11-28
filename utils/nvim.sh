# Neovim. Its config file, $NVIM_CONFIG, holds the code that starts the plugin
# manager, and the plugin specs it is given.

# nvim_add_config [file]
# Adds the feature's nvim.lua to the plugin specs. The file returns plugin
# specs, in LazyVim's own format.
nvim_add_config() {
    local file
    file=$(feature_file "${1:-nvim.lua}") || return

    # The line that loads the file, indented to sit inside the spec list.
    local spec="    dofile(vim.fn.expand(\"$file\")),"

    # The first spec to arrive finds the file empty and writes it whole.
    # (-s: the file exists and is not empty.)
    # (The Lua below is written out as it is, except for $bootstrap.)
    if [ ! -s "$NVIM_CONFIG" ]; then
        local bootstrap
        bootstrap="$(home_as '~' "$REPO")/features/neovim/bootstrap.lua"

        cat > "$NVIM_CONFIG" <<LUA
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

    # Put the spec in above the comment that starts the user's own part, so
    # ours always come before theirs. awk prints every line as it is, and
    # prints the spec first when it reaches that comment.
    # (Held in a variable first: writing straight to the file would empty it
    # before awk has read it. If awk fails, the file is left as it was.)
    local rest
    rest=$(awk -v spec="$spec" '
        /-- The user.s own, last/ { print spec }
        { print }
    ' "$NVIM_CONFIG") || return

    printf '%s\n' "$rest" > "$NVIM_CONFIG"
}

# nvim_add_import: adds the one import to the user's own init.lua.
# The exception among the imports: if the user already has an init.lua of
# their own, it is left alone, because two plugin-manager setups in one config
# conflict. They are told so at the end of the install.
nvim_add_import() {
    local line="dofile(vim.fn.expand(\"$(home_as '~' "$NVIM_CONFIG")\"))"
    local init=$NVIM_USER

    # An init.vim is a config of their own too, and Neovim refuses to start
    # cleanly with both an init.vim and an init.lua.
    # (${init%/*} is the folder init.lua is in.)
    if [ -e "${init%/*}/init.vim" ]; then
        tell_user "Neovim: you already have your own ~/.config/nvim/init.vim, so it was left alone and the LazyVim preset is not loaded."
        return 0
    fi

    # "Their own" init.lua means: the file is there, it does not have our line,
    # and the record does not say we ever added it.
    if [ -e "$init" ] && ! grep -qxF -- "$line" "$init" && ! recorded import nvim; then
        tell_user "Neovim: you already have your own ~/.config/nvim/init.lua, so it was left alone and the LazyVim preset is not loaded. To load it, add this line to that file: $line"
        return 0
    fi

    import_wanted nvim "$init" "$line" || return 0

    add_first_line "$init" "$line" || return
    import_done nvim "$init"
}
