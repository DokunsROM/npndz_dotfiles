-- The buffer line plugin generates dozens of highlight groups of its own (one
-- per state, diagnostic level and file icon), each with a background it
-- computes by darkening the editor's. Setting only some of them leaves
-- mismatched blocks in the tab bar, so this gives every one of them one of
-- two palette backgrounds: the open file's tab is the file's surface, and
-- everything else is the tab bar's.
local function normalise()
  local p = require("npndz.palette")()
  if not p then return end
  local bar, current = p.surface_container_low, p.surface
  for _, name in ipairs(vim.fn.getcompletion("BufferLine", "highlight")) do
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    if next(hl) then
      local bg = name:find("Selected$") and current or bar
      hl.bg = bg
      -- The plugin defines its groups as defaults; keeping that flag would
      -- make this redefinition a no-op.
      hl.default = nil
      -- Separators are drawn in their own background so they stay invisible.
      if name:find("Separator") then hl.fg = bar end
      vim.api.nvim_set_hl(0, name, hl)
    end
  end
end

return {
  {
    "akinsho/bufferline.nvim",
    init = function()
      local group = vim.api.nvim_create_augroup("bufferline_palette", { clear = true })
      -- The plugin (re)creates its groups when it loads, when the colour
      -- scheme changes, and as new kinds of file and diagnostics appear.
      vim.api.nvim_create_autocmd({ "ColorScheme", "BufAdd", "BufEnter", "DiagnosticChanged" }, {
        group = group,
        callback = function() vim.schedule(normalise) end,
      })
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = { "VeryLazy", "LazyLoad" },
        callback = function() vim.defer_fn(normalise, 50) end,
      })
    end,
  },
}
