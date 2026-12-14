-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

local function style_quiet()
  if vim.g.colors_name ~= "quiet" then
    return
  end

  local highlights = {
    Normal = { fg = "#ffffff", bg = "#000000" },
    SnacksPicker = { fg = "#ffffff", bg = "#151515" },
    SnacksPickerInput = { fg = "#eeeeee", bg = "#222222" },
    SnacksPickerListCursorLine = { fg = "#ffffff", bg = "#363636", bold = true },
    SnacksPickerBorder = { fg = "#777777", bg = "#151515" },
    SnacksPickerTitle = { fg = "#eeeeee", bg = "#151515", bold = true },
    SnacksPickerTree = { fg = "#858585" },
    SnacksPickerDirectory = { fg = "#ffffff" },
    SnacksPickerGitStatusModified = { fg = "#eeeeee", bold = true },
    SnacksPickerGitStatusUntracked = { fg = "#acacac", italic = true },
  }

  for name, style in pairs(highlights) do
    vim.api.nvim_set_hl(0, name, style)
  end
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("QuietContrast", { clear = true }),
  pattern = "quiet",
  callback = style_quiet,
})
style_quiet()
