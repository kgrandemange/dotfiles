-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

vim.o.winborder = "rounded"

-- ── Highlight overrides (applied after colorscheme loads) ────────
-- CursorLine et Visual : pas d'override, les valeurs d'oxocarbon s'adaptent
-- deja correctement au dark/light (contrairement aux anciennes couleurs
-- Catppuccin codees en dur ici, qui restaient sombres meme en light theme).
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("custom_highlights", { clear = true }),
  callback = function()
    -- Transparent inlay hints
    vim.api.nvim_set_hl(0, "LspInlayHint", { bg = "NONE", fg = "#6c7086" })

    -- Transparent floating windows (keeps rounded borders clean)
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "NONE" })
    vim.api.nvim_set_hl(0, "FloatBorder", { bg = "NONE", fg = "#6c7086" })

    -- oxocarbon.nvim hardcodes DiffAdd/DiffChange/DiffText/DiffDelete to its
    -- dark-mode backgrounds regardless of vim.o.background (see
    -- oxocarbon/init.lua:148-151), so in light mode diffs render as near-black
    -- blocks with dark text on top (unreadable in diffview.nvim, fugitive,
    -- :diffthis, etc). Give it a light-mode counterpart, keep fg = NONE so it
    -- still follows Normal like the original.
    if vim.o.background == "light" then
      vim.api.nvim_set_hl(0, "DiffAdd", { bg = "#d3f0e8", fg = "NONE" })
      vim.api.nvim_set_hl(0, "DiffChange", { bg = "#dde6f7", fg = "NONE" })
      vim.api.nvim_set_hl(0, "DiffText", { bg = "#b9cdf5", fg = "NONE" })
      vim.api.nvim_set_hl(0, "DiffDelete", { bg = "#fbdde4", fg = "NONE" })
    end
  end,
})

-- Trigger once now for the current colorscheme
vim.cmd("doautocmd ColorScheme")

-- ── Watcher du thème WezTerm/tmux (~/.cache/wezterm-theme) ───────
-- WezTerm réécrit ce fichier à chaque CMD+SHIFT+L. Un fs_event nous permet
-- de basculer oxocarbon dark↔light sans redémarrer nvim. Sans ça, seul
-- vim.o.background lu au boot depuis NVIM_THEME s'appliquerait (options.lua).
local theme_state_file = vim.fn.expand("~/.cache/wezterm-theme")

local function read_theme_mode()
  local f = io.open(theme_state_file, "r")
  if not f then
    return nil
  end
  local content = (f:read("*a") or ""):gsub("%s+", "")
  f:close()
  if content == "light" or content == "dark" then
    return content
  end
  return nil
end

local function apply_theme_mode(mode)
  if mode ~= "light" and mode ~= "dark" then
    return
  end
  if vim.o.background == mode then
    return
  end
  vim.o.background = mode
  -- Oxocarbon lit vim.o.background au moment du :colorscheme, il faut donc
  -- le rejouer pour recalculer la palette (et re-déclencher notre autocmd
  -- ColorScheme ci-dessus qui remet les overrides Diff*/Float).
  local scheme = vim.g.colors_name
  if scheme and scheme ~= "" then
    pcall(vim.cmd.colorscheme, scheme)
  end
end

local theme_watch_handle = vim.uv.new_fs_event()
if theme_watch_handle then
  theme_watch_handle:start(theme_state_file, {}, function(err)
    if err then
      return
    end
    vim.schedule(function()
      local mode = read_theme_mode()
      if mode then
        apply_theme_mode(mode)
      end
    end)
  end)

  vim.api.nvim_create_autocmd("VimLeavePre", {
    callback = function()
      pcall(function()
        theme_watch_handle:stop()
      end)
      pcall(function()
        theme_watch_handle:close()
      end)
    end,
  })
end
