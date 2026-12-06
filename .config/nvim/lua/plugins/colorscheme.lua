return {
  -- LazyVim installe catppuccin par defaut dans son propre bundle : le
  -- desactiver explicitement, sinon il reste installe/charge malgre le choix
  -- d'oxocarbon ci-dessous.
  { "catppuccin/nvim", enabled = false },

  -- Keep tokyonight as fallback
  {
    "folke/tokyonight.nvim",
    opts = {
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "transparent",
      },
    },
  },

  -- Oxocarbon (IBM Carbon) as primary theme : noir/blanc quasi purs, colle
  -- avec le fond opaque de WezTerm/tmux. Suit vim.o.background (voir
  -- config/options.lua) automatiquement, sans config supplementaire.
  {
    "nyoom-engineering/oxocarbon.nvim",
    lazy = false,
    priority = 1000,
  },

  -- Tell LazyVim to use oxocarbon
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "oxocarbon",
    },
  },
}
