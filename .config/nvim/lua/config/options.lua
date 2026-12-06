-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

-- ── WezTerm + modern terminal optimizations ──────────────────────
vim.opt.termguicolors = true -- 24-bit RGB colors (WezTerm supports it)
vim.opt.cursorline = true -- highlight cursor line

-- Undercurl support (WezTerm handles this natively)
vim.cmd([[let &t_Cs = "\e[4:3m"]])
vim.cmd([[let &t_Ce = "\e[4:0m"]])

-- Smooth cursor / reduce visual lag
vim.opt.updatetime = 200
vim.opt.timeoutlen = 300

-- Better visual feedback
vim.opt.signcolumn = "yes" -- always show sign column (no layout shift)
vim.opt.showmode = false -- lualine already shows mode
vim.opt.pumblend = 10 -- slight transparency on popup menus
vim.opt.winblend = 10 -- slight transparency on floating windows

-- Line numbers
vim.opt.relativenumber = true
vim.opt.number = true

-- ── Theme : suit celui du terminal ────────────────────────────────
-- Fixe ici, tres tot, pour qu'oxocarbon resolve le bon flavour des le premier
-- :colorscheme (sinon flash au demarrage). Le fichier d'etat reecrit par
-- WezTerm fait foi ; NVIM_THEME ne sert que de repli, car il peut etre perime
-- (shell ou pane tmux lance avant le dernier toggle).
local ok, lines = pcall(vim.fn.readfile, vim.fn.expand("~/.cache/wezterm-theme"))
local theme = ok and vim.trim(lines[1] or "") or ""
if theme ~= "light" and theme ~= "dark" then
  theme = vim.env.NVIM_THEME
end
vim.o.background = theme == "light" and "light" or "dark"

-- ── Orthographe : anglais + français ──────────────────────────────
-- LazyVim active `spell` sur markdown/gitcommit/text avec `spelllang=en` :
-- tout le français était souligné. Dico FR dans ~/.local/share/nvim/site/spell.
vim.opt.spelllang = { "en", "fr" }
