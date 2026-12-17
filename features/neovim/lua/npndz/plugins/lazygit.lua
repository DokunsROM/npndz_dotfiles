-- lazygit covers the whole Neovim window. LazyVim's own is a float at 90% of it.
return {
  {
    "folke/snacks.nvim",
    opts = {
      lazygit = {
        -- 0 is full size.
        win = { width = 0, height = 0 },
      },
    },
  },
}
