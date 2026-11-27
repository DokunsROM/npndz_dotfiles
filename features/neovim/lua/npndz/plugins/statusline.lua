return {
  -- LazyVim tints a few status-line pieces with code colours. They are UI,
  -- so they take the status line's own text colour instead. The error and
  -- git counts keep their colours.
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      for _, section in pairs(opts.sections or {}) do
        for _, component in ipairs(section) do
          if type(component) == "table" and component[1] ~= "diagnostics" and component[1] ~= "diff" then
            component.color = nil
          end
        end
      end
    end,
  },
}
