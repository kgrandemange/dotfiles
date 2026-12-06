-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

local function git_root()
  local root = vim.fn.systemlist("git rev-parse --show-toplevel")[1]
  if vim.v.shell_error ~= 0 then
    return nil
  end
  return root
end

map("n", "<leader><leader>", function()
  Snacks.picker.files({ cwd = git_root() })
end, { desc = "Find Files (git root)" })

vim.keymap.del("n", "<leader>bp")

map("n", "<leader>bp", "<cmd>BufferLineMovePrev<cr>", { desc = "Move buffer left" })
map("n", "<leader>bn", "<cmd>BufferLineMoveNext<cr>", { desc = "Move buffer right" })
map("n", "<C-l>", ":nohlsearch<CR><C-l>", { silent = true })
map("n", "gvd", "<cmd>vsplit | lua vim.lsp.buf.definition()<CR>", { silent = true })
