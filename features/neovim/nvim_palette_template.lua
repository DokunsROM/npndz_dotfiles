-- The colours of our Neovim colour scheme, "noctalia" (lua/noctalia.lua), from the active Noctalia palette.
-- Noctalia renders this template to ~/.local/state/npndz_dotfiles/nvim/palette.lua on every palette change.
-- Edit the template, not the generated file.
--
-- This is the one place where a palette colour is given to Neovim. On the left is the theme's name for a
-- colour, which says what it colours; on the right, the palette colour it takes. To see everything a name
-- colours, search this feature's lua/ folder for it.
return {
  -- Backgrounds --

  bg                   = '{{colors.surface.default.hex}}',
  -- The explorer and other side panels.
  bg_sidebar           = '{{colors.surface_container_lowest.default.hex}}',
  -- The tab bar too.
  bg_statusline        = '{{colors.surface_container_lowest.default.hex}}',
  -- Floating windows: pickers, hover docs, the completion menu.
  bg_float             = '{{colors.surface_container_lowest.default.hex}}',
  -- Neovim's built-in popup menu.
  bg_menu              = '{{colors.surface_container_lowest.default.hex}}',
  -- Code blocks in Markdown.
  bg_code              = '{{colors.surface_container_lowest.default.hex}}',
  -- Inline code in Markdown. Darker than bg_search, so that the two fills differ and the accent text on it
  -- stays readable.
  bg_code_inline       = '{{colors.surface_container_high.default.hex}}',
  -- Folded lines too.
  bg_cursorline        = '{{colors.surface_container.default.hex}}',
  -- The previewed line in a picker, and the argument being typed in a signature popup.
  bg_cursorline_strong = '{{colors.surface_container_highest.default.hex}}',
  bg_search            = '{{colors.hover.default.hex}}',
  fg_search            = '{{colors.on_hover.default.hex}}',
  -- The row the cursor is on in a list or menu, and the text on it.
  bg_selected          = '{{colors.hover.default.hex}}',
  fg_selected          = '{{colors.on_hover.default.hex}}',
  -- Selected text. The theme shows it as a tint of this, not at full strength.
  selection            = '{{colors.tertiary.default.hex}}',

  -- Text --

  fg           = '{{colors.on_surface.default.hex}}',
  -- Side panels, the status line and the command line. Brackets in code too.
  fg_panel     = '{{colors.on_surface.default.hex}}',
  fg_float     = '{{colors.on_surface.default.hex}}',
  -- Names of tabs that are not open, values in the key hints.
  fg_secondary = '{{colors.on_surface_variant.default.hex}}',
  -- Line numbers, inlay hints, end-of-line marks, the guide of the indent level the cursor is in.
  fg_faint     = '{{colors.on_surface_variant.default.hex}}',
  -- Unused code, and the rest of a completion shown ahead of the cursor.
  fg_unused    = '{{colors.on_surface_variant.default.hex}}',
  comment      = '{{colors.on_surface_variant.default.hex}}',
  -- The faintest. Mostly text (sign column, whitespace marks, status line of other windows), but also the
  -- fill behind the other uses of the word under the cursor.
  subtle       = '{{colors.outline_variant.default.hex}}',

  -- Lines --

  -- Dividers between windows, and indent guides.
  border       = '{{colors.outline_variant.default.hex}}',
  border_float = '{{colors.outline.default.hex}}',

  -- Accents --

  -- Titles, folder names, matched characters, the current search match.
  accent      = '{{colors.primary.default.hex}}',
  -- Text on anything filled with an accent.
  on_accent   = '{{colors.on_primary.default.hex}}',
  -- Prompts, tags, special marks.
  accent2     = '{{colors.tertiary.default.hex}}',
  -- Changed text in a diff, and the tint behind inlay hints.
  accent2_dim = '{{colors.tertiary_container.default.hex}}',
  -- Ticked boxes, the status line in insert mode.
  success     = '{{colors.secondary.default.hex}}',
  -- What must stand out: jump labels, the text a substitution replaces.
  attention   = '{{colors.error.default.hex}}',

  -- Diagnostics --

  error   = '{{colors.error.default.hex}}',
  warning = '{{colors.terminal_normal_yellow.default.hex}}',
  info    = '{{colors.tertiary.default.hex}}',
  hint    = '{{colors.tertiary.default.hex}}',

  -- Git --

  -- The signs beside changed lines. A diff fills its added lines with a tint of git_add; its removed and
  -- changed lines are tints of error and accent2_dim.
  git_add    = '{{colors.terminal_normal_green.default.hex}}',
  git_change = '{{colors.terminal_normal_yellow.default.hex}}',
  git_delete = '{{colors.terminal_normal_red.default.hex}}',

  -- Code --

  -- Which terminal colour each kind of code takes follows Ayu Mirage's own theme file (ayu-mirage.json, the
  -- VS Code theme). The first two are Ayu's own colours, which the palette does not hold.
  keyword   = '#ffa659',
  operator  = '#f29e74',
  -- Function names.
  func      = '{{colors.terminal_bright_yellow.default.hex}}',
  -- Attributes of a tag.
  attribute = '{{colors.terminal_bright_yellow.default.hex}}',
  string    = '{{colors.terminal_bright_green.default.hex}}',
  -- Single characters, and escapes inside a string.
  escape    = '{{colors.terminal_bright_cyan.default.hex}}',
  regexp    = '{{colors.terminal_bright_cyan.default.hex}}',
  constant  = '{{colors.terminal_bright_magenta.default.hex}}',
  parameter = '{{colors.terminal_bright_magenta.default.hex}}',
  type      = '{{colors.terminal_bright_blue.default.hex}}',
  -- Not one kind of thing, a hue: documentation strings, input prompts, the status line in command mode.
  yellow    = '{{colors.terminal_normal_yellow.default.hex}}',

  -- Levels --

  -- Markdown headings 1 to 6, and nested indent guides.
  rainbow1 = '{{colors.primary.default.hex}}',
  rainbow2 = '{{colors.terminal_normal_yellow.default.hex}}',
  rainbow3 = '{{colors.secondary.default.hex}}',
  rainbow4 = '{{colors.tertiary.default.hex}}',
  rainbow5 = '{{colors.tertiary.default.hex}}',
  rainbow6 = '{{colors.tertiary.default.hex}}',
  rainbow7 = '{{colors.primary.default.hex}}',
  rainbow8 = '{{colors.error.default.hex}}',

  -- The built-in terminal --

  -- Where lazygit runs. File icons take their hues from these too.
  terminal = {
    black          = '{{colors.terminal_normal_black.default.hex}}',
    red            = '{{colors.terminal_normal_red.default.hex}}',
    green          = '{{colors.terminal_normal_green.default.hex}}',
    yellow         = '{{colors.terminal_normal_yellow.default.hex}}',
    blue           = '{{colors.terminal_normal_blue.default.hex}}',
    magenta        = '{{colors.terminal_normal_magenta.default.hex}}',
    cyan           = '{{colors.terminal_normal_cyan.default.hex}}',
    white          = '{{colors.terminal_normal_white.default.hex}}',
    black_bright   = '{{colors.terminal_bright_black.default.hex}}',
    red_bright     = '{{colors.terminal_bright_red.default.hex}}',
    green_bright   = '{{colors.terminal_bright_green.default.hex}}',
    yellow_bright  = '{{colors.terminal_bright_yellow.default.hex}}',
    blue_bright    = '{{colors.terminal_bright_blue.default.hex}}',
    magenta_bright = '{{colors.terminal_bright_magenta.default.hex}}',
    cyan_bright    = '{{colors.terminal_bright_cyan.default.hex}}',
    white_bright   = '{{colors.terminal_bright_white.default.hex}}',
  },
}
