-- Oxocarbon light : onglets quasi blancs sur fond blanc, onglet actif
-- indistinguable. On recolore les groupes BufferLine* en clair uniquement
-- (le sombre reste derive du colorscheme).
local function apply_light_bufferline()
  if vim.o.background ~= "light" then
    return
  end
  local fill, inactive, selected = "#dcdcdc", "#e8e8e8", "#ffffff"
  for name in pairs(vim.api.nvim_get_hl(0, {})) do
    if name:find("^BufferLine") then
      local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
      local is_sel = name:find("Selected") ~= nil
      local is_fill = name:find("Fill") ~= nil or name:find("Separator") ~= nil
      local is_offset = name:find("Offset") ~= nil
      if not is_offset then
        hl.bg = is_fill and fill or (is_sel and selected or inactive)
        if name:find("Separator") then
          hl.fg = fill
        end
        vim.api.nvim_set_hl(0, name, hl)
      end
    end
  end
  local set = vim.api.nvim_set_hl
  set(0, "BufferLineBackground", { fg = "#6f6f6f", bg = inactive })
  set(0, "BufferLineBufferVisible", { fg = "#525252", bg = inactive })
  set(0, "BufferLineBufferSelected", { fg = "#161616", bg = selected, bold = true })
  set(0, "BufferLineIndicatorSelected", { fg = "#0f62fe", bg = selected })
  set(0, "BufferLineFill", { bg = fill })
end

return {
  "akinsho/bufferline.nvim",
  init = function()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("light_bufferline", { clear = true }),
      -- schedule : passe apres le reset des highlights de bufferline.
      callback = function()
        vim.schedule(apply_light_bufferline)
      end,
    })
  end,
  opts = {
    -- Pas de table `highlights` : bufferline derive ses couleurs du
    -- colorscheme actif (oxocarbon), donc suit le theme automatiquement.
    options = {
      tab_size = 25,
      max_name_length = 30,
      truncate_names = false,
      separator_style = "thin",
      indicator = {
        style = "underline",
      },
      diagnostics = "nvim_lsp",
      diagnostics_indicator = function(_, _, diag)
        local icons = { error = " ", warning = " ", hint = "󰌵 " }
        local ret = (diag.error and icons.error .. diag.error .. " " or "")
          .. (diag.warning and icons.warning .. diag.warning .. " " or "")
          .. (diag.hint and icons.hint .. diag.hint or "")
        return vim.trim(ret)
      end,
      offsets = {
        {
          filetype = "neo-tree",
          text = "  Explorer",
          highlight = "Directory",
          separator = true,
        },
      },
    },
  },
}
