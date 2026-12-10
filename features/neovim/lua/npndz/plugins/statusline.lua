-- The status line's clock, written as the bar's clock writes the time: 12-hour, no leading zero, AM or PM.
-- LazyVim's own is 24-hour whatever the region.
return {
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.sections.lualine_z = { function() return " " .. os.date("%-I:%M %p") end }
    end,
  },
}
