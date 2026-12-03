-- Our options. They run when the preset loads, after LazyVim has set its own.

-- Format only on request (<leader>cf), never on save.
vim.g.autoformat = false

-- No swap files: no ".swp" beside the work, and no "swap file already exists" question when a file is open
-- in two sessions. What they were for, getting unsaved work back after a crash, is given up.
vim.opt.swapfile = false

-- `nvim <folder>` starts in that folder with the dashboard, the same as running
-- plain `nvim` inside it, instead of opening the file explorer. The explorer
-- is still on <leader>e.
if vim.fn.argc(-1) == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
  vim.cmd.cd(vim.fn.fnameescape(vim.fn.argv(0)))
  vim.cmd("%argdelete")
  vim.cmd("silent! 0file")
end
