-- The active Noctalia palette, for Neovim. Noctalia renders this template to
-- ~/.local/state/npndz_dotfiles/nvim/palette.lua on every palette change; the
-- colour scheme in lua/npndz/plugins/colorscheme.lua reads it. Edit the
-- template, not the generated file.
return {
  -- The palette, under Noctalia's own names. These colour the UI.
  surface            = '{{colors.surface.default.hex}}',
  surface_container_lowest = '{{colors.surface_container_lowest.default.hex}}',
  surface_container  = '{{colors.surface_container.default.hex}}',
  surface_container_highest = '{{colors.surface_container_highest.default.hex}}',
  hover              = '{{colors.hover.default.hex}}',
  on_hover           = '{{colors.on_hover.default.hex}}',
  outline            = '{{colors.outline.default.hex}}',
  outline_variant    = '{{colors.outline_variant.default.hex}}',
  on_surface         = '{{colors.on_surface.default.hex}}',
  on_surface_variant = '{{colors.on_surface_variant.default.hex}}',
  primary            = '{{colors.primary.default.hex}}',
  on_primary         = '{{colors.on_primary.default.hex}}',
  secondary          = '{{colors.secondary.default.hex}}',
  tertiary           = '{{colors.tertiary.default.hex}}',
  tertiary_container = '{{colors.tertiary_container.default.hex}}',
  error              = '{{colors.error.default.hex}}',

  -- The 16 terminal colours. These colour code, status marks and icons.
  black          = '{{colors.terminal_normal_black.default.hex}}',
  red            = '{{colors.terminal_normal_red.default.hex}}',
  green          = '{{colors.terminal_normal_green.default.hex}}',
  yellow         = '{{colors.terminal_normal_yellow.default.hex}}',
  blue           = '{{colors.terminal_normal_blue.default.hex}}',
  magenta        = '{{colors.terminal_normal_magenta.default.hex}}',
  cyan           = '{{colors.terminal_normal_cyan.default.hex}}',
  white          = '{{colors.terminal_normal_white.default.hex}}',
  bright_black   = '{{colors.terminal_bright_black.default.hex}}',
  bright_red     = '{{colors.terminal_bright_red.default.hex}}',
  bright_green   = '{{colors.terminal_bright_green.default.hex}}',
  bright_yellow  = '{{colors.terminal_bright_yellow.default.hex}}',
  bright_blue    = '{{colors.terminal_bright_blue.default.hex}}',
  bright_magenta = '{{colors.terminal_bright_magenta.default.hex}}',
  bright_cyan    = '{{colors.terminal_bright_cyan.default.hex}}',
  bright_white   = '{{colors.terminal_bright_white.default.hex}}',
}
