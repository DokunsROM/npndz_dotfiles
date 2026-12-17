-- This feature's folder, loaded as a local plugin. That puts three things in Neovim's reach:
-- our settings, the files in lua/npndz/plugins/; our options, lua/npndz/config/options.lua, run when
-- the plugin loads at start-up; and our colour scheme, colors/noctalia.lua with lua/noctalia.lua.
return {
  {
    dir = vim.fn.expand("~/.local/share/npndz_dotfiles/features/neovim"),
    name = "npndz",
    import = "npndz.plugins",
    config = function() require("npndz.config.options") end,
  },
  -- gsa adds brackets or quotes around the selection, gsd deletes them, gsr replaces them.
  { import = "lazyvim.plugins.extras.coding.mini-surround" },
}
