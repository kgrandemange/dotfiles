return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        volar = { enabled = false }, -- désactive volar
        ts_ls = { enabled = false }, -- désactive l’ancien tsserver
        vtsls = {
          settings = {
            typescript = {
              updateImportsOnFileMove = { enabled = "always" },
              suggest = { completeFunctionCalls = true },
            },
            javascript = {
              updateImportsOnFileMove = { enabled = "always" },
            },
            vtsls = {
              autoUseWorkspaceTsdk = true,
              enableMoveToFileCodeAction = true,
            },
          },
        },
      },
    },
  },
}
