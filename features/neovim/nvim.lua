-- Our preset: this feature's folder, loaded as a local plugin.
-- Its settings are the files in lua/npndz/plugins/, and its options are
-- lua/npndz/config/options.lua, run when the plugin loads at start-up.
return {
  {
    dir = vim.fn.expand("~/.local/share/npndz_dotfiles/features/neovim"),
    name = "npndz",
    import = "npndz.plugins",
    config = function() require("npndz.config.options") end,
  },
}
