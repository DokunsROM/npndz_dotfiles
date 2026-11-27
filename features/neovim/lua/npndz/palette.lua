-- The palette Noctalia writes for Neovim, from this feature's template.
-- The file is put in place empty at install and filled in at the first login.
-- Returns the palette as a table, or nil while the file is still empty.
return function()
  local ok, palette = pcall(dofile, vim.fn.expand("~/.local/state/npndz_dotfiles/nvim/palette.lua"))
  return ok and type(palette) == "table" and palette or nil
end
