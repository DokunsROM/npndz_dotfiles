-- Colours for Neovim, from the Noctalia palette.
--
-- LazyVim's theme, Tokyo Night, builds everything from a small set of colour tokens. This file gives each of
-- them a token from the palette, used for what its name says:
--
--   surface, surface_container...   backgrounds, from the editor up to raised panels
--   on_surface, on_surface_variant  text and secondary text
--   outline, outline_variant        borders of floating windows; dividers and thin lines
--   hover + on_hover                the row the cursor is on in a list or menu
--   primary + on_primary            the accent, and anything filled with it (the current search match)
--   secondary, tertiary             the second and third accents
--   error                           errors
--   terminal colours                code, and marks that need a fixed hue (added, changed, warnings)
--
-- The palette is ~/.local/state/npndz_dotfiles/nvim/palette.lua, which Noctalia writes from this feature's
-- template. It is empty from the install until the first login; while it is, Tokyo Night shows as it comes.

local palette = require("npndz.palette")

-- Tokyo Night's base tokens, each with what Tokyo Night uses it for.
local function base(p)
  return {
    bg = p.surface, -- the editor
    bg_dark = p.surface_container_lowest, -- panels: explorer, pickers, floating windows, menus, status line
    bg_dark1 = p.black, -- the darkest step
    bg_highlight = p.surface_container, -- the cursor line
    terminal_black = p.on_surface_variant, -- greyed-out code

    fg = p.on_surface, -- text
    fg_dark = p.on_surface, -- text in panels, the status line and the command line
    dark5 = p.on_surface_variant, -- secondary text
    dark3 = p.on_surface_variant, -- faint text
    comment = p.on_surface_variant, -- comments
    fg_gutter = p.outline_variant, -- fills behind raised pieces

    blue = p.primary, -- the main accent: titles, folder names
    orange = p.primary, -- the same accent: borders and titles of the explorer and pickers
    green = p.secondary, -- the second accent
    green1 = p.secondary,
    blue1 = p.tertiary, -- the third accent: prompts, special marks
    blue2 = p.tertiary, -- information
    cyan = p.tertiary,
    teal = p.tertiary, -- hints
    purple = p.tertiary,
    magenta = p.tertiary,
    yellow = p.yellow, -- warnings
    red = p.error,
    red1 = p.error, -- errors
    magenta2 = p.error,

    blue0 = p.tertiary, -- selection, which Tokyo Night shows at 40% strength
    blue7 = p.tertiary_container, -- changed text in a diff
    green2 = p.green, -- added lines in a diff, as a tint

    -- Tokyo Night uses these two for code only.
    blue5 = "#f29e74", -- operators: Ayu's operator colour, which the palette does not hold
    blue6 = p.bright_cyan, -- regular expressions

    git = { add = p.green, change = p.yellow, delete = p.red },
  }
end

-- Tokens Tokyo Night normally works out from the base ones.
local function derived(p)
  return {
    border = p.outline_variant, -- dividers between windows
    -- Borders of floating windows. Tokyo Night's own would be the third accent at 80%, too strong for a border.
    border_highlight = p.outline,
    black = p.on_primary, -- text on anything filled with an accent
    bg_search = p.hover, -- search matches
    -- The built-in terminal, where lazygit runs: the palette's terminal colours.
    terminal = {
      black = p.black, red = p.red, green = p.green, yellow = p.yellow,
      blue = p.blue, magenta = p.magenta, cyan = p.cyan, white = p.white,
      black_bright = p.bright_black, red_bright = p.bright_red, green_bright = p.bright_green, yellow_bright = p.bright_yellow,
      blue_bright = p.bright_blue, magenta_bright = p.bright_magenta, cyan_bright = p.bright_cyan, white_bright = p.bright_white,
    },
  }
end

-- States. A fill always comes with its own text colour, so the text stays readable on it.
local function states(p)
  local float = p.surface_container_lowest
  return {
    LineNr = { fg = p.on_surface_variant },
    LineNrAbove = { fg = p.on_surface_variant },
    LineNrBelow = { fg = p.on_surface_variant },
    CursorLineNr = { fg = p.on_surface, bold = true },
    Folded = { fg = p.on_surface_variant, bg = p.surface_container },
    -- Search: every match is a hover fill, the current one an accent fill.
    Search = { fg = p.on_hover, bg = p.hover },
    IncSearch = { fg = p.on_primary, bg = p.primary },
    CurSearch = { fg = p.on_primary, bg = p.primary },
    MatchParen = { fg = p.primary, bold = true },
    -- The row the cursor is on in a list: the hover fill. Only the background, so the row keeps its own colours.
    SnacksPickerListCursorLine = { bg = p.hover },
    SnacksPickerPreviewCursorLine = { bg = p.surface_container_highest },
    -- The characters that match what was typed.
    SnacksPickerMatch = { fg = p.primary, bold = true },
    -- Completion menu: the selected row is a hover fill, matched characters the accent.
    PmenuSel = { fg = p.on_hover, bg = p.hover },
    PmenuSbar = { bg = float },
    PmenuThumb = { bg = p.outline_variant },
    PmenuMatch = { fg = p.primary, bold = true },
    PmenuMatchSel = { fg = p.primary, bg = p.hover, bold = true },
    BlinkCmpMenuSelection = { fg = p.on_hover, bg = p.hover },
    BlinkCmpLabelMatch = { fg = p.primary, bold = true },
    LspSignatureActiveParameter = { bg = p.surface_container_highest, bold = true },
    -- Floating windows: an accent title on the panel background.
    FloatTitle = { fg = p.primary, bg = float, bold = true },
    -- Thin lines.
    SnacksIndent = { fg = p.outline_variant, nocombine = true },
    SnacksIndentScope = { fg = p.on_surface_variant, nocombine = true },
    SnacksPickerTree = { fg = p.outline_variant },
    TabLineFill = { bg = float },
    -- File icons keep their own hues, from the terminal colours.
    MiniIconsBlue = { fg = p.blue }, MiniIconsAzure = { fg = p.bright_blue }, MiniIconsCyan = { fg = p.cyan },
    MiniIconsGreen = { fg = p.green }, MiniIconsYellow = { fg = p.yellow }, MiniIconsOrange = { fg = p.bright_yellow },
    MiniIconsRed = { fg = p.red }, MiniIconsPurple = { fg = p.magenta }, MiniIconsGrey = { fg = p.on_surface },
  }
end

-- Code. Tokyo Night colours code with the same tokens as the interface accents above, so each kind of code
-- that a theme colours differently is set here. The assignment follows Ayu Mirage's own theme file
-- (ayu-mirage.json, the VS Code theme): which terminal colour each kind of code takes.
local function code(p)
  local keyword = "#ffa659" -- Ayu's keyword orange, which the palette does not hold
  return {
    Statement = { fg = keyword }, Keyword = { fg = keyword }, PreProc = { fg = keyword },
    ["@keyword"] = { fg = keyword }, ["@keyword.function"] = { fg = keyword },
    Function = { fg = p.bright_yellow },
    String = { fg = p.bright_green },
    Character = { fg = p.bright_cyan }, ["@string.escape"] = { fg = p.bright_cyan },
    Constant = { fg = p.bright_magenta }, ["@constant.builtin"] = { fg = p.bright_magenta },
    Type = { fg = p.bright_blue }, ["@constructor"] = { fg = p.bright_blue },
    Identifier = { fg = p.on_surface }, ["@variable.member"] = { fg = p.on_surface }, ["@property"] = { fg = p.on_surface },
    ["@variable.parameter"] = { fg = p.bright_magenta },
    ["@variable.builtin"] = { fg = p.tertiary, italic = true },
    ["@punctuation.delimiter"] = { fg = p.on_surface },
    ["@tag"] = { fg = p.tertiary }, ["@tag.tsx"] = { fg = p.tertiary }, ["@tag.javascript"] = { fg = p.tertiary },
    ["@tag.attribute"] = { fg = p.bright_yellow },
  }
end

return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      -- Sets Tokyo Night up from the palette as it is now.
      local function setup()
        local p = palette()
        if not p then
          -- No palette yet: plain Tokyo Night, nothing recoloured.
          require("tokyonight").setup({})
          return
        end
        -- Registers the base tokens as a Tokyo Night style of our own.
        require("tokyonight.colors").styles.noctalia = function() return base(p) end
        require("tokyonight").setup({
          style = "noctalia",
          styles = { keywords = { italic = false } }, -- upright keywords, as in Ayu
          on_colors = function(c)
            for name, value in pairs(derived(p)) do c[name] = value end
          end,
          on_highlights = function(hl)
            for name, spec in pairs(states(p)) do hl[name] = spec end
            for name, spec in pairs(code(p)) do hl[name] = spec end
          end,
        })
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
