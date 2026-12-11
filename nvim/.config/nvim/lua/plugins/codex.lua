return {
  {
    "nwiizo/codex.nvim",
    event = "VeryLazy",

    opts = {
      backend = "terminal",
      cwd = "root",

      terminal = {
        layout = "split",
        split_side = "right",
        split_width_percentage = 0.40,
        auto_insert = true,
      },
    },

    keys = {
      {
        "<leader>ax",
        "<cmd>CodexFocus<cr>",
        desc = "Codex: abrir ou ocultar",
      },
      {
        "<leader>ab",
        "<cmd>CodexAdd<cr>",
        desc = "Codex: adicionar arquivo",
      },
      {
        "<leader>aa",
        "<cmd>CodexAsk<cr>",
        desc = "Codex: perguntar",
      },
      {
        "<leader>as",
        ":<C-U>CodexSendVisual<CR>",
        mode = "v",
        desc = "Codex: enviar seleção",
      },
      {
        "<leader>ar",
        "<cmd>CodexReview<cr>",
        desc = "Codex: revisar código",
      },
      {
        "<leader>ac",
        "<cmd>CodexContinue<cr>",
        desc = "Codex: continuar sessão",
      },
    },
  },
}
