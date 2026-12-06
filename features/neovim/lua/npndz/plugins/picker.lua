-- Dotfiles show up in the file finder, in text search and in the explorer. Git-ignored files show in the explorer only.
return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          files = { hidden = true },
          grep = { hidden = true },
          explorer = { hidden = true, ignored = true },
        },
      },
    },
  },
}
