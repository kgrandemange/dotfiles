return {
  -- ── File explorer (snacks.nvim) ─────────────────────────────────
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = {
            win = {
              list = {
                keys = {
                  -- "afficher les fichiers cachés" doit aussi révéler
                  -- les fichiers ignorés par git (node_modules, dist, ...)
                  ["H"] = { "toggle_hidden", "toggle_ignored" },
                },
              },
            },
          },
        },
      },
    },
  },
}
