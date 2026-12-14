local theme = {
  normal = {
    a = { fg = "#ffffff", bg = "#363636", gui = "bold" },
    b = { fg = "#eeeeee", bg = "#222222" },
    c = { fg = "#ffffff", bg = "#151515" },
  },
  inactive = {
    a = { fg = "#bcbcbc", bg = "#222222" },
    b = { fg = "#bcbcbc", bg = "#151515" },
    c = { fg = "#bcbcbc", bg = "#151515" },
  },
}

for mode, background in pairs({
  insert = "#4a4a4a",
  visual = "#525252",
  replace = "#595959",
  command = "#454545",
  terminal = "#303030",
}) do
  theme[mode] = { a = { fg = "#ffffff", bg = background, gui = "bold" } }
end

return {
  {
    "nvim-lualine/lualine.nvim",
    opts = { options = { theme = theme } },
  },
}
