#!/bin/bash
# Turns on LazyVim's extras for web work: Vue, TypeScript, Tailwind and ESLint.
# Run by hand after the install. The same as ticking them in :LazyExtras, and
# unticking them there undoes it.

# The ticking is done by LazyVim's own code, the way :LazyExtras does it, and
# not by writing its file (~/.config/nvim/lazyvim.json) from here: a file
# LazyVim did not write itself gets "migrated" at the next start, which
# garbles the names.
tick_extras='
    local ticked = LazyVim.config.json.data.extras
    for _, extra in ipairs({ "lang.vue", "lang.typescript", "lang.tailwind", "linting.eslint" }) do
        local module = "lazyvim.plugins.extras." .. extra
        if not vim.tbl_contains(ticked, module) then
            table.insert(ticked, module)
        end
    end
    table.sort(ticked)
    LazyVim.json.save()
'

# Neovim takes a command as one line, so the line breaks above become spaces.
nvim --headless "+lua $(echo "$tick_extras" | tr '\n' ' ')" +qa || exit

# Fetch the plugins the extras bring in, so the next start is not spent waiting.
nvim --headless "+Lazy! sync" +qa
