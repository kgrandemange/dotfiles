return {
  -- ── Indent guides ───────────────────────────────────────────────
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = "LazyFile",
    opts = {
      indent = {
        char = "│",
        tab_char = "│",
      },
      scope = {
        enabled = true,
        show_start = false,
        show_end = false,
      },
      exclude = {
        filetypes = {
          "help",
          "dashboard",
          "neo-tree",
          "Trouble",
          "trouble",
          "lazy",
          "mason",
          "notify",
          "toggleterm",
          "lazyterm",
        },
      },
    },
  },

  -- ── Inline color previews ──────────────────────────────────────
  {
    "norcalli/nvim-colorizer.lua",
    event = "BufReadPre",
    opts = {
      "css",
      "scss",
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
      "vue",
      "html",
      "lua",
      "toml",
      "yaml",
      "conf",
      html = { mode = "foreground" },
      css = { rgb_fn = true },
    },
  },
}
