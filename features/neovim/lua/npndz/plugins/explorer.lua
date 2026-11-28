-- Snacks draws the explorer with the same highlight groups as its floating
-- pickers, so the two would always share a background. The explorer's
-- windows get a highlight namespace of their own, in which those groups use
-- the explorer's colours (the Explorer* groups from colorscheme.lua).
local ns = vim.api.nvim_create_namespace("explorer_colours")

local function define()
  for _, group in ipairs({ "SnacksPickerList", "SnacksPickerInput", "SnacksPicker", "NormalFloat" }) do
    vim.api.nvim_set_hl(ns, group, { link = "ExplorerNormal" })
  end
  for _, group in ipairs({ "SnacksPickerListBorder", "SnacksPickerInputBorder", "FloatBorder" }) do
    vim.api.nvim_set_hl(ns, group, { link = "ExplorerBorder" })
  end
  for _, group in ipairs({ "SnacksPickerListTitle", "SnacksPickerInputTitle", "FloatTitle" }) do
    vim.api.nvim_set_hl(ns, group, { link = "ExplorerTitle" })
  end
  -- The row the cursor is on has the hover background, as in the pickers.
  vim.api.nvim_set_hl(ns, "SnacksPickerListCursorLine", { link = "ExplorerCursorLine" })
  vim.api.nvim_set_hl(ns, "CursorLine", { link = "ExplorerCursorLine" })
end

local function apply()
  if not (Snacks and Snacks.picker) then return end
  for _, picker in ipairs(Snacks.picker.get({ source = "explorer" })) do
    for _, part in ipairs({ picker.list, picker.input }) do
      local win = part and part.win and part.win.win
      if win and vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_set_hl_ns(win, ns)
      end
    end
  end
end

return {
  {
    "folke/snacks.nvim",
    init = function()
      define()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "snacks_picker_list", "snacks_picker_input" },
        callback = function() vim.schedule(apply) end,
      })
    end,
  },
}
