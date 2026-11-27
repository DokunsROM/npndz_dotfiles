return {
  -- Colour lazygit from the colourscheme's lazygit groups, so its borders,
  -- panel titles and selection use the palette and stay readable.
  {
    "folke/snacks.nvim",
    opts = {
      lazygit = {
        theme = {
          [241] = { fg = "LazygitInactiveBorder" },
          activeBorderColor = { fg = "LazygitActiveBorder", bold = true },
          searchingActiveBorderColor = { fg = "LazygitActiveBorder", bold = true },
          inactiveBorderColor = { fg = "LazygitInactiveBorder" },
          optionsTextColor = { fg = "LazygitInactiveBorder" },
          selectedLineBgColor = { bg = "LazygitSelectedLine" },
        },
      },
    },
  },
}
