-- L'extra `lazyvim.plugins.extras.lang.markdown` est activé via `lazyvim.json`
-- (render-markdown, marksman, markdownlint, markdown-preview).
local markdownlint_config = vim.fn.stdpath("config") .. "/.markdownlint-cli2.yaml"

return {
  -- ── markdownlint : config globale (désactive MD013 line-length) ──
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters = {
        ["markdownlint-cli2"] = {
          args = { "--config", markdownlint_config, "-" },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters = {
        ["markdownlint-cli2"] = {
          prepend_args = { "--config", markdownlint_config },
        },
      },
    },
  },

  -- ── Rendu inline dans le buffer ────────────────────────────────
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      heading = {
        sign = false,
        icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
      },
      checkbox = {
        enabled = true,
        unchecked = { icon = "󰄱 " },
        checked = { icon = "󰱒 " },
      },
      bullet = {
        icons = { "●", "○", "◆", "◇" },
      },
      pipe_table = {
        style = "full",
      },
    },
  },
}
