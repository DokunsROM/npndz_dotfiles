-- The status line's colours for the "noctalia" colour scheme. The status line looks for a theme file named
-- after the colour scheme in use. Each mode has three parts: `a` is the mode's name, `b` the part beside it,
-- `c` the rest of the line.
local colors = require("noctalia").colors()

-- No palette yet: the status line works its colours out from Neovim's own.
if not colors then return require("lualine.themes.auto") end

local function mode(mode_color)
  return { a = { bg = mode_color, fg = colors.on_accent }, b = { bg = colors.subtle, fg = mode_color } }
end

local theme = {
  normal = mode(colors.accent),
  insert = mode(colors.success),
  command = mode(colors.yellow),
  visual = mode(colors.accent2),
  replace = mode(colors.error),
  terminal = mode(colors.success),
  inactive = {
    a = { bg = colors.bg_statusline, fg = colors.accent },
    b = { bg = colors.bg_statusline, fg = colors.subtle, gui = "bold" },
    c = { bg = colors.bg_statusline, fg = colors.subtle },
  },
}
theme.normal.c = { bg = colors.bg_statusline, fg = colors.fg_panel }
return theme
