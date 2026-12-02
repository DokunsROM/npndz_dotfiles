-- The tab bar. The bufferline plugin makes dozens of highlight groups of its own (one per state, diagnostic
-- level and file icon) and gives each a background it works out by darkening the editor's, which leaves a
-- near-black strip. This gives every one of them one of two palette backgrounds instead: the open file's tab
-- is the editor's surface, and everything else is the panel surface.
local function normalise()
  local p = require("npndz.palette")()
  if not p then return end
  local bar, current = p.surface_container_lowest, p.surface
  for _, name in ipairs(vim.fn.getcompletion("BufferLine", "highlight")) do
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    if next(hl) then
      hl.bg = name:find("Selected$") and current or bar
      -- The plugin defines its groups as defaults; keeping that flag would make this a no-op.
      hl.default = nil
      -- File names: dim on the bar, normal text on the open tab. Icons and diagnostics keep their colours.
      if name == "BufferLineBackground" or name == "BufferLineBufferVisible" then hl.fg = p.on_surface_variant end
      if name == "BufferLineBufferSelected" then hl.fg = p.on_surface end
      -- Separators are drawn in the bar's colour so they stay invisible.
      if name:find("Separator") then hl.fg = bar end
      if name == "BufferLineIndicatorSelected" then hl.fg = p.primary end
      vim.api.nvim_set_hl(0, name, hl)
    end
  end
end

return {
  {
    "akinsho/bufferline.nvim",
    init = function()
      local group = vim.api.nvim_create_augroup("bufferline_palette", { clear = true })
      -- The plugin (re)creates its groups when it loads, when the colour scheme changes, and as new kinds of
      -- file and diagnostics appear.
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
