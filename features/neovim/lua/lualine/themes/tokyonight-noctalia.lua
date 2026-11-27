-- Status line colours, from the Noctalia palette only: a bottom bar on the
-- container surface, a raised second section, and the mode as a filled
-- accent with that accent's own text colour.
-- lualine asks for this file only while the "noctalia" style is in use, which
-- needs a palette.
local p = require("npndz.palette")()

local function mode(fill, text)
  return {
    a = { fg = text, bg = fill, gui = "bold" },
    b = { fg = p.on_surface, bg = p.surface_container_high },
    c = { fg = p.on_surface_variant, bg = p.surface_container },
  }
end

local quiet = { fg = p.on_surface_variant, bg = p.surface_container }
return {
  normal = mode(p.primary, p.on_primary),
  insert = mode(p.secondary, p.on_secondary),
  visual = mode(p.tertiary, p.on_tertiary),
  replace = mode(p.error, p.on_error),
  command = mode(p.tertiary, p.on_tertiary),
  terminal = mode(p.secondary, p.on_secondary),
  inactive = { a = quiet, b = quiet, c = quiet },
}
