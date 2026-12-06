-- Outils de review de code (diff plein écran, historique, branche vs main)
--
--   <leader>gg       lazygit en plein écran (sans marges ni bordure)
--   <leader>gv…      groupe "review" basé sur codediff.nvim (diff façon VSCode)
--
-- Dans une vue CodeDiff : ]c/[c hunk suivant/précédent, ]f/[f fichier suivant/précédent,
-- t bascule inline <-> côte à côte, - stage/unstage le fichier, g? aide, q quitter.

-- Branche par défaut du remote (origin/main, origin/develop…), utilisée pour
-- reviewer toute une branche depuis son point de divergence.
local function default_branch()
  local ref = vim.fn.systemlist({ "git", "symbolic-ref", "--quiet", "--short", "refs/remotes/origin/HEAD" })[1]
  if vim.v.shell_error == 0 and ref and ref ~= "" then
    return ref
  end
  for _, name in ipairs({ "origin/main", "origin/master", "main", "master" }) do
    vim.fn.system({ "git", "rev-parse", "--verify", "--quiet", name })
    if vim.v.shell_error == 0 then
      return name
    end
  end
  return "main"
end

return {
  -- lazygit en plein écran : on récupère toute la place pour le diff
  {
    "folke/snacks.nvim",
    opts = {
      styles = {
        lazygit = { width = 0, height = 0, border = "none" },
      },
    },
  },

  {
    "folke/which-key.nvim",
    opts = {
      spec = { { "<leader>gv", group = "review (codediff)", icon = { icon = " ", color = "orange" } } },
    },
  },

  {
    "esmuellert/codediff.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
    cmd = "CodeDiff",
    opts = {
      diff = { layout = "side-by-side" },
      explorer = { position = "left", width = 35 },
      history = { position = "bottom", height = 12 },
    },
    keys = {
      { "<leader>gvv", "<cmd>CodeDiff<cr>", desc = "Changements en cours (working tree)" },
      { "<leader>gvs", "<cmd>CodeDiff --staged<cr>", desc = "Changements stagés" },
      { "<leader>gvc", "<cmd>CodeDiff HEAD~1 HEAD<cr>", desc = "Dernier commit" },
      {
        "<leader>gvb",
        function()
          vim.cmd("CodeDiff " .. default_branch() .. "...")
        end,
        desc = "Branche entière vs main (merge-base)",
      },
      { "<leader>gvh", "<cmd>CodeDiff history<cr>", desc = "Historique des commits" },
      {
        "<leader>gvH",
        function()
          vim.cmd("CodeDiff history " .. default_branch() .. "..HEAD")
        end,
        desc = "Commits de la branche",
      },
      { "<leader>gvf", "<cmd>CodeDiff history %<cr>", desc = "Historique du fichier" },
      { "<leader>gvh", ":CodeDiff history<cr>", mode = "x", desc = "Historique des lignes sélectionnées" },
      { "<leader>gvr", ":CodeDiff ", desc = "CodeDiff <rev>… (saisie libre)" },
    },
  },
}
