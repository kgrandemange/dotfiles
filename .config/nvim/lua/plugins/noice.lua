return {
  "folke/noice.nvim",
  opts = {
    cmdline = {
      view = "cmdline_popup",
      format = {
        cmdline = { icon = " " },
        search_down = { icon = "  " },
        search_up = { icon = "  " },
        filter = { icon = " " },
        lua = { icon = " " },
        help = { icon = "󰋖 " },
      },
    },
    lsp = {
      progress = {
        enabled = true,
      },
      override = {
        ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
        ["vim.lsp.util.stylize_markdown"] = true,
        ["cmp.entry.get_documentation"] = true,
      },
      hover = {
        enabled = true,
        silent = true,
      },
      signature = {
        enabled = true,
        auto_open = { enabled = true },
      },
    },
    presets = {
      bottom_search = false, -- use popup for search too
      command_palette = true, -- command centered like VS Code
      long_message_to_split = true, -- long messages go to split
      inc_rename = true, -- input dialog for inc-rename
      lsp_doc_border = true, -- border around hover docs
    },
    views = {
      cmdline_popup = {
        border = { style = "rounded" },
        position = { row = "40%", col = "50%" },
        size = { width = 60, height = "auto" },
      },
      mini = {
        win_options = {
          winblend = 0,
        },
      },
    },
    routes = {
      -- Hide "written" messages
      {
        filter = {
          event = "msg_show",
          kind = "",
          find = "written",
        },
        opts = { skip = true },
      },
      -- Hide search count messages
      {
        filter = {
          event = "msg_show",
          kind = "search_count",
        },
        opts = { skip = true },
      },
    },
  },
}
