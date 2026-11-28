-- Colours for Neovim, from the Noctalia palette.
--
-- The mapping is fixed. If something looks wrong, the palette is what should
-- change, not this file.
--
--   * Neovim runs in the terminal, so the file is the terminal background
--     (surface) with the terminal's text colour, and code uses the 16
--     terminal colours in the conventional way, or in the theme's own
--     way for the palettes listed in `theme_code`.
--   * Panels take the Material role that matches their job (see `roles`).
--   * UI accents are `primary`; filled pieces are `primary` with `on_primary`.
--
-- tokyonight (LazyVim's default theme) supplies the long tail of plugin
-- groups; this file gives it the palette and then sets the roles exactly.
-- The palette is ~/.local/state/npndz_dotfiles/nvim/palette.lua, which Noctalia
-- writes from this feature's template. It is empty from the install until the
-- first login; while it is, nothing here recolours and tokyonight shows as it
-- comes.

local palette = require("npndz.palette")

-- Highlight groups whose colour is content, not UI. Everything else is UI.
local content_patterns = {
  "^@", "^Diagnostic", "^Diff", "^diff", "Git", "^Added$", "^Changed$", "^Removed$",
  "Icon", "Kind", "Error", "Warn", "Info", "Hint", "Ok$", "Debug", "Trace", "Todo", "^Spell",
  "^markdown", "^html", "^css", "^help", "^qf", "^Rainbow", "^rainbow", "^Dap", "^Neotest", "^health",
  "^RenderMarkdown", "^Sidekick", "^Octo", "^Neogit", "^Glyph", "^Navic", "^LspKind", "^Aerial.+Icon",
  "^Dashboard", "^SnacksDashboard", "^Alpha", "Rainbow", "^Hlargs", "^Illuminated", "^LspReference",
  "^Mini.-Sign", "^SnacksPickerGit", "^SnacksImage", "^Test",
}
local content_names = {}
for _, name in ipairs({
  "Comment", "Constant", "String", "Character", "Number", "Boolean", "Float", "Identifier", "Function",
  "Statement", "Conditional", "Repeat", "Label", "Operator", "Keyword", "Exception", "PreProc", "Include",
  "Define", "Macro", "PreCondit", "Type", "StorageClass", "Structure", "Typedef", "Special", "SpecialChar",
  "Tag", "Delimiter", "SpecialComment", "Underlined", "Bold", "Italic", "Error", "ErrorMsg", "WarningMsg",
}) do
  content_names[name] = true
end

local function is_content(group)
  if content_names[group] then return true end
  for _, pattern in ipairs(content_patterns) do
    if group:find(pattern) then return true end
  end
  return false
end

-- The name of the palette selected in Noctalia. Noctalia's templates do not
-- carry the name, so it is read from the files that can select a palette, in
-- the order Noctalia lets them win: what was picked in its settings window,
-- the user's own config, then our preset.
local function palette_name()
  for _, path in ipairs({
    "~/.local/state/noctalia/settings.toml",
    "~/.config/noctalia/config.toml",
    "~/.local/share/npndz_dotfiles/features/theme/noctalia.toml",
  }) do
    local file = io.open(vim.fn.expand(path))
    if file then
      local text = "\n" .. file:read("*a")
      file:close()
      local source = text:match('\nsource%s*=%s*"([^"]*)"')
      if source then
        local key = ({ custom = "custom_palette", builtin = "builtin", community = "community_palette" })[source] or "custom_palette"
        return text:match("\n" .. key .. '%s*=%s*"([^"]*)"') or ""
      end
    end
  end
  return ""
end

-- Some themes have their own idea of which colour each kind of code token
-- takes. For those palettes the theme's assignment is used; values are a
-- terminal colour name, a palette name, or a hex the theme uses for code that
-- is not one of its terminal colours. Each list is, in order: keywords,
-- functions, strings, numbers and constants, types, tags, attributes,
-- operators, punctuation, comments, plain names.
local theme_code = {
  ["Ayu_Mirage"] = { "#ffa659", "bright_yellow", "bright_green", "bright_magenta", "#5ccfe6", "#5ccfe6", "bright_yellow", "#f29e74", "on_surface", "#6e7c8f", "on_surface" },
}
local conventional = { "magenta", "blue", "green", "yellow", "cyan", "red", "yellow", "white", "white", "bright_black", "on_surface" }

-- Code: which colour each kind of token takes.
local function code(p)
  local roles = theme_code[palette_name()] or conventional
  local function c(i) local v = roles[i]; return v:sub(1, 1) == "#" and v or p[v] end
  local groups = {
    { c(1), {
      "Statement", "Conditional", "Repeat", "Label", "Keyword", "PreProc", "Include", "Define", "PreCondit", "Exception",
      "@keyword", "@keyword.function", "@keyword.import", "@keyword.return", "@keyword.conditional", "@keyword.repeat",
      "@keyword.operator", "@keyword.exception", "@keyword.type", "@keyword.modifier", "@keyword.coroutine", "@keyword.directive",
      "@lsp.type.keyword",
    } },
    { c(2), {
      "Function", "@function", "@function.call", "@function.method", "@function.method.call", "@function.builtin",
      "@constructor", "@lsp.type.function", "@lsp.type.method",
    } },
    { c(3), { "String", "Character", "@string", "@string.special", "@lsp.type.string" } },
    { c(4), {
      "Constant", "Number", "Boolean", "Float", "@number", "@number.float", "@boolean", "@constant", "@constant.builtin",
      "@constant.macro", "@lsp.type.enumMember", "@lsp.type.number", "@lsp.type.boolean",
    } },
    { c(5), {
      "Type", "StorageClass", "Structure", "Typedef", "@type", "@type.builtin", "@type.definition",
      "@lsp.type.type", "@lsp.type.class", "@lsp.type.interface", "@lsp.type.enum", "@lsp.type.struct", "@lsp.type.namespace",
      "@lsp.typemod.type.defaultLibrary", "@lsp.typemod.class.defaultLibrary", "@string.escape", "@string.regexp",
    } },
    { c(6), { "Tag", "@tag", "@tag.builtin", "@variable.builtin" } },
    { c(7), { "@tag.attribute" } },
    { c(8), { "Operator", "@operator", "@lsp.type.operator" } },
    { c(9), { "Delimiter", "@punctuation", "@punctuation.bracket", "@punctuation.delimiter", "@punctuation.special", "@tag.delimiter" } },
    { c(10), { "Comment", "SpecialComment", "@comment", "@comment.documentation", "@string.documentation" } },
    { c(11), {
      "Identifier", "Special", "@variable", "@variable.member", "@variable.parameter", "@property", "@field", "@module",
      "@lsp.type.variable", "@lsp.type.property", "@lsp.type.parameter",
    } },
  }
  return groups
end
-- tokyonight's options for a palette: the surface roles, then every group.
local function options(p)
  return {
    style = "noctalia",
    styles = { sidebars = "dark", floats = "normal", comments = { italic = false }, keywords = { italic = false } },

    on_colors = function(c)
      -- Surface roles.
      -- Explorer: navigation drawer
      c.bg_sidebar = p.surface_container_low
      -- Floating windows: the same panel step as the explorer
      c.bg_float = p.surface_container_low
      -- Completion menu: menu
      c.bg_popup = p.surface_container
      -- Status line: bottom bar
      c.bg_statusline = p.surface_container
      c.fg_sidebar = p.on_surface
      c.fg_float = p.on_surface
      c.border = p.outline_variant
      c.border_highlight = p.outline_variant
      c.black = p.surface
      c.bg_visual = p.primary
      c.bg_search = p.primary
    end,

    on_highlights = function(hl, c)
      -- In UI groups, a hue becomes the accent (`primary`); a filled hue
      -- becomes `primary` with `on_primary` text.
      local accent = {}
      for _, key in ipairs({ "blue", "blue1", "blue2", "blue5", "blue6", "cyan", "teal", "green", "green1", "green2",
        "orange", "yellow", "magenta", "magenta2", "purple", "red" }) do
        accent[c[key]:lower()] = p.primary
      end
      accent[c.red1:lower()] = p.error
      accent[c.comment:lower()] = p.on_surface_variant
      accent[c.dark3:lower()] = p.on_surface_variant
      for group, spec in pairs(hl) do
        if type(spec) == "table" and not is_content(group) then
          local fill = type(spec.bg) == "string" and accent[spec.bg:lower()]
          if fill then
            spec.bg = p.primary
            spec.fg = p.on_primary
          elseif type(spec.fg) == "string" and accent[spec.fg:lower()] then
            spec.fg = accent[spec.fg:lower()]
          end
          if type(spec.sp) == "string" and accent[spec.sp:lower()] then
            spec.sp = accent[spec.sp:lower()]
          end
        end
      end

      -- Code.
      for _, entry in ipairs(code(p)) do
        for _, group in ipairs(entry[2]) do
          hl[group] = { fg = entry[1] }
        end
      end

      -- Text roles.
      local muted = { fg = p.on_surface_variant }
      hl.LineNr, hl.LineNrAbove, hl.LineNrBelow = muted, muted, muted
      hl.CursorLineNr = { fg = p.on_surface, bold = true }
      hl.GitSignsCurrentLineBlame = { fg = p.bright_black }
      hl.Folded = { fg = p.on_surface_variant, bg = p.surface_container }

      -- Rows and selection. `hover` is an accent in many Noctalia themes, so
      -- it is only used together with its own text colour, `on_hover`.
      -- Hovered row
      hl.CursorLine = { bg = p.surface_container }
      -- The terminal selection
      hl.Visual = { fg = p.on_primary, bg = p.primary }
      -- The row the cursor is on in a list (pickers, the explorer): the hover
      -- background only. Setting a text colour too would paint over the colours
      -- within the row, the matched characters among them.
      hl.SnacksPickerListCursorLine = { bg = p.hover }
      -- The characters that match what was typed: filled, like the current
      -- search match. A text colour alone gets lost among the syntax colours.
      hl.SnacksPickerMatch = { fg = p.on_primary, bg = p.primary }
      hl.Search = { fg = p.on_hover, bg = p.hover }
      hl.IncSearch = { fg = p.on_primary, bg = p.primary }
      hl.CurSearch = { fg = p.on_primary, bg = p.primary }
      hl.MatchParen = { fg = p.primary, bold = true }
      hl.PmenuSel = { fg = p.on_hover, bg = p.hover }
      hl.PmenuThumb = { bg = p.outline_variant }
      hl.PmenuSbar = { bg = p.surface_container }
      hl.PmenuMatch = { fg = p.primary, bold = true }
      hl.PmenuMatchSel = { fg = p.on_hover, bg = p.hover, bold = true }
      hl.BlinkCmpLabelMatch = { fg = p.primary, bold = true }
      hl.BlinkCmpMenu = { fg = p.on_surface, bg = p.surface_container }
      hl.BlinkCmpMenuBorder = { fg = p.outline_variant, bg = p.surface_container }
      hl.BlinkCmpMenuSelection = { fg = p.on_hover, bg = p.hover }
      hl.LspSignatureActiveParameter = { bg = p.surface_container_highest, bold = true }
      hl.SnacksPickerPreviewCursorLine = { bg = p.surface_container_highest }

      -- Lines.
      hl.WinSeparator = { fg = p.outline_variant }
      hl.SnacksIndent = { fg = p.outline_variant, nocombine = true }
      hl.SnacksIndentScope = { fg = p.outline_variant, nocombine = true }
      hl.SnacksPickerTree = { fg = p.outline_variant }
      hl.FloatShadow = { bg = p.surface }
      hl.FloatShadowThrough = { bg = p.surface }

      -- Floating windows: one background throughout, accent titles.
      local float = p.surface_container_low
      hl.FloatTitle = { fg = p.primary, bg = float, bold = true }
      hl.WhichKeyNormal = { fg = p.on_surface, bg = float }
      hl.WhichKeyBorder = { fg = p.outline_variant, bg = float }
      hl.WhichKeyTitle = { fg = p.primary, bg = float, bold = true }
      hl.WhichKeyDesc = { fg = p.on_surface }
      hl.WhichKeySeparator = { fg = p.on_surface_variant }
      hl.TroubleNormal = { fg = p.on_surface, bg = float }

      -- The buffer line's own groups are set in bufferline.lua, because the
      -- plugin generates them itself after the colour scheme loads.
      hl.TabLineFill = { bg = p.surface_container_low }

      -- Status marks: terminal colours; error backgrounds use the palette's
      -- own error container.
      hl.Added = { fg = p.green }
      hl.Changed = { fg = p.yellow }
      hl.Removed = { fg = p.red }
      hl.OkMsg = { fg = p.green }
      hl.DiagnosticOk = { fg = p.green }
      hl.DiagnosticError = { fg = p.red }
      hl.DiagnosticVirtualTextError = { fg = p.red, bg = p.error_container }
      hl.DiagnosticUnderlineOk = { sp = p.green, undercurl = true }
      hl.DiagnosticDeprecated = { sp = p.red, strikethrough = true }
      hl.debugBreakpoint = { fg = p.primary, bg = p.surface_container }

      -- The explorer's own groups (wired in explorer.lua): a navigation
      -- drawer, not a dialog.
      hl.ExplorerNormal = { fg = p.on_surface, bg = p.surface_container_low }
      hl.ExplorerBorder = { fg = p.primary, bg = p.surface_container_low }
      hl.ExplorerTitle = { fg = p.primary, bg = p.surface_container_low, bold = true }
      hl.ExplorerCursorLine = { bg = p.hover }

      -- lazygit, opened inside Neovim, reads these (see lazygit.lua). Its
      -- panel titles share the border colour, so they use text colours.
      hl.LazygitActiveBorder = { fg = p.primary, bold = true }
      hl.LazygitInactiveBorder = { fg = p.on_surface_variant }
      -- lazygit can only take a background for its selected line, so the
      -- text keeps its own colours there.
      hl.LazygitSelectedLine = { bg = p.hover }
    end,
  }
end

return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      -- Sets tokyonight up from the palette as it is now.
      local function setup()
        local p = palette()
        if not p then
          -- No palette yet: plain tokyonight, nothing recoloured.
          require("tokyonight").setup({})
          return
        end
        -- tokyonight's palette keys. Surfaces and text are the palette; hues
        -- are the terminal colours, used for the content groups not set by
        -- the options (icons, markdown, plugin status marks).
        require("tokyonight.colors").styles.noctalia = function()
          return {
            -- The file: the terminal background
            bg = p.surface,
            bg_dark = p.surface_container_low,
            bg_dark1 = p.surface_container_low,
            bg_highlight = p.surface_container,
            terminal_black = p.surface_container_highest,
            fg = p.on_surface,
            fg_dark = p.on_surface,
            dark5 = p.on_surface_variant,
            dark3 = p.bright_black,
            comment = p.bright_black,
            fg_gutter = p.outline_variant,

            blue = p.blue, cyan = p.cyan, blue1 = p.cyan, blue2 = p.cyan, blue5 = p.bright_cyan, blue6 = p.bright_cyan,
            green = p.green, green1 = p.bright_green, green2 = p.green, teal = p.cyan,
            magenta = p.magenta, purple = p.bright_magenta, magenta2 = p.red,
            orange = p.yellow, yellow = p.bright_yellow, red = p.bright_red, red1 = p.red,

            blue0 = p.primary,
            blue7 = p.surface_container_high,

            git = { add = p.green, change = p.yellow, delete = p.red },
          }
        end
        require("tokyonight").setup(options(p))
      end
      setup()

      -- Noctalia signals running sessions after it rewrites the palette.
      if _G.__palette_signal then
        pcall(function() _G.__palette_signal:stop() end)
      end
      local signal = vim.uv.new_signal()
      _G.__palette_signal = signal
      signal:start("sigusr1", vim.schedule_wrap(function()
        if (vim.g.colors_name or ""):find("^tokyonight") then
          package.loaded["lualine.themes.tokyonight-noctalia"] = nil
          setup()
          pcall(vim.cmd.colorscheme, "tokyonight")
        end
      end))
    end,
  },
  { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight" } },
}
