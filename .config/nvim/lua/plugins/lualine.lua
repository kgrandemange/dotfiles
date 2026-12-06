-- Theme clair dedie : le theme "auto" d'oxocarbon met du gris clair sur des
-- aplats roses/violets en light (illisible). Palette IBM Carbon, texte blanc
-- sur couleurs saturees pour le mode, gris neutres pour le reste.
local function light_theme()
  local c = {
    white = "#ffffff",
    text = "#393939",
    muted = "#6f6f6f",
    bar = "#f4f4f4",
    section = "#e0e0e0",
    blue = "#0f62fe",
    green = "#198038",
    purple = "#8a3ffc",
    red = "#da1e28",
    orange = "#ba4e00",
  }
  local function mode(color)
    return {
      a = { fg = c.white, bg = color, gui = "bold" },
      b = { fg = c.text, bg = c.section },
      c = { fg = c.muted, bg = c.bar },
      x = { fg = c.muted, bg = c.bar },
      y = { fg = c.text, bg = c.section },
      z = { fg = c.white, bg = color, gui = "bold" },
    }
  end
  return {
    normal = mode(c.blue),
    insert = mode(c.green),
    visual = mode(c.purple),
    replace = mode(c.red),
    command = mode(c.orange),
    inactive = {
      a = { fg = c.muted, bg = c.bar },
      b = { fg = c.muted, bg = c.bar },
      c = { fg = c.muted, bg = c.bar },
    },
  }
end

return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
      -- Fonction reevaluee a chaque setup() (ColorScheme / background change) :
      -- "auto" en sombre (valide), palette dediee en clair.
      theme = function()
        return vim.o.background == "light" and light_theme() or "auto"
      end,
      component_separators = { left = "", right = "" },
      section_separators = { left = "", right = "" },
      globalstatus = true,
    })

    opts.sections = {
      lualine_a = {
        {
          "mode",
          fmt = function(str)
            local mode_map = {
              NORMAL = "",
              INSERT = "",
              VISUAL = "󰈈",
              ["V-LINE"] = "󰈈",
              ["V-BLOCK"] = "󰈈",
              COMMAND = "",
              REPLACE = "",
              TERMINAL = "",
              SELECT = "󰈈",
            }
            return mode_map[str] or str
          end,
          separator = { left = "", right = "" },
          padding = { left = 1, right = 1 },
        },
      },
      lualine_b = {
        {
          "branch",
          icon = "",
          padding = { left = 1, right = 1 },
        },
        {
          "diff",
          symbols = { added = " ", modified = " ", removed = " " },
          padding = { left = 0, right = 1 },
        },
      },
      lualine_c = {
        {
          "diagnostics",
          symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " },
          padding = { left = 1, right = 1 },
        },
        {
          "filetype",
          icon_only = true,
          padding = { left = 1, right = 0 },
        },
        {
          "filename",
          path = 1,
          symbols = { modified = " ●", readonly = " 󰌾", unnamed = "[No Name]" },
          padding = { left = 0, right = 1 },
        },
      },
      lualine_x = {
        {
          function()
            local clients = vim.lsp.get_clients({ bufnr = 0 })
            if #clients == 0 then
              return ""
            end
            local names = {}
            for _, client in ipairs(clients) do
              table.insert(names, client.name)
            end
            return "  " .. table.concat(names, ", ")
          end,
          padding = { left = 1, right = 1 },
        },
      },
      lualine_y = {
        {
          "encoding",
          fmt = function(str)
            return str ~= "utf-8" and str or ""
          end,
          padding = { left = 1, right = 1 },
        },
        {
          "fileformat",
          fmt = function(str)
            return str ~= "unix" and str or ""
          end,
          padding = { left = 0, right = 1 },
        },
      },
      lualine_z = {
        {
          "location",
          separator = { left = "", right = "" },
          padding = { left = 1, right = 1 },
        },
      },
    }

    return opts
  end,
}
