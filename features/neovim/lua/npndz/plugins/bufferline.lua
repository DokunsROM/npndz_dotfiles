-- The tab bar. The bufferline plugin makes dozens of highlight groups of its own (one per state, diagnostic
-- level and file icon) and gives each a background it works out by darkening the editor's, which leaves a
-- near-black strip. This gives every one of them one of two of the theme's backgrounds instead: the open
-- file's tab is the editor's, and everything else is the status line's.
local function normalise()
  local colors = require("noctalia").colors()
  if not colors then return end
  local bar_background, open_tab_background = colors.bg_statusline, colors.bg
  for _, group_name in ipairs(vim.fn.getcompletion("BufferLine", "highlight")) do
    local highlight = vim.api.nvim_get_hl(0, { name = group_name, link = false })
    if next(highlight) then
      highlight.bg = group_name:find("Selected$") and open_tab_background or bar_background
      -- The plugin defines its groups as defaults; keeping that flag would make this a no-op.
      highlight.default = nil
      -- File names: dim on the bar, normal text on the open tab. Icons and diagnostics keep their colours.
      if group_name == "BufferLineBackground" or group_name == "BufferLineBufferVisible" then
        highlight.fg = colors.fg_secondary
      end
      if group_name == "BufferLineBufferSelected" then highlight.fg = colors.fg end
      -- Separators are drawn in the bar's colour so they stay invisible.
      if group_name:find("Separator") then highlight.fg = bar_background end
      if group_name == "BufferLineIndicatorSelected" then highlight.fg = colors.accent end
      vim.api.nvim_set_hl(0, group_name, highlight)
    end
  end
end

return {
  {
    "akinsho/bufferline.nvim",
    init = function()
      local autocommands = vim.api.nvim_create_augroup("bufferline_palette", { clear = true })
      -- The plugin (re)creates its groups when it loads, when the colour scheme changes, and as new kinds of
      -- file and diagnostics appear.
      vim.api.nvim_create_autocmd({ "ColorScheme", "BufAdd", "BufEnter", "DiagnosticChanged" }, {
        group = autocommands,
        callback = function() vim.schedule(normalise) end,
      })
      vim.api.nvim_create_autocmd("User", {
        group = autocommands,
        pattern = { "VeryLazy", "LazyLoad" },
        callback = function() vim.defer_fn(normalise, 50) end,
      })
    end,
  },
}
