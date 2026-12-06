# nvim config

Config Neovim personnelle basée sur [LazyVim](https://github.com/LazyVim/LazyVim), pensée pour tourner dans [WezTerm](https://wezfurlong.org/wezterm/) + [tmux](https://github.com/tmux/tmux), avec un thème synchronisé entre les trois.

## Pré-requis

- Neovim >= 0.10
- Un [Nerd Font](https://www.nerdfonts.com/) (icônes bufferline/lualine/dashboard)
- `ripgrep` + `fd` (recherche/picker)
- `lazygit` (intégration git)
- `eslint_d` (formatage JS/TS/Vue à la sauvegarde)

## Thème : oxocarbon + sync dark/light

Le thème principal est [oxocarbon.nvim](https://github.com/nyoom-engineering/oxocarbon.nvim) (IBM Carbon), avec [tokyonight](https://github.com/folke/tokyonight.nvim) en fallback. `catppuccin/nvim` est explicitement désactivé (LazyVim l'installe par défaut).

Le mode dark/light suit celui du terminal plutôt qu'une préférence figée :

1. WezTerm bascule dark/light (`CMD+SHIFT+L`) et écrit l'état dans `~/.cache/wezterm-theme`, en exportant aussi `NVIM_THEME` comme variable d'environnement au lancement du terminal.
2. `lua/config/options.lua` lit `NVIM_THEME` très tôt (avant le chargement des plugins) pour fixer `vim.o.background`, afin qu'oxocarbon résolve le bon flavour dès le premier `:colorscheme`.
3. Le même fichier `~/.cache/wezterm-theme` est relu par tmux (statusline Catppuccin) et par la config zsh (fzf, bat) — nvim est un maillon de cette chaîne, pas la source de vérité.
4. `lua/config/autocmds.lua` corrige les couleurs de diff d'oxocarbon en light mode (codées en dur en dark dans le plugin) et garde les floats/inlay hints transparents.

La config WezTerm/tmux qui pilote cette synchro n'est pas dans ce repo (dotfiles `$HOME` non versionnés).

## Plugins custom notables

| Fichier | Rôle |
|---|---|
| `plugins/colorscheme.lua` | oxocarbon (primaire) + tokyonight (fallback), désactive catppuccin |
| `plugins/lsp.lua` | `vtsls` pour TS/Vue (désactive `ts_ls` et `volar` pour éviter les doublons) |
| `plugins/conform.lua` | `eslint_d` en formatter on-save (JS/TS/TSX/Vue) |
| `plugins/tmux.lua` | `vim-tmux-navigator` — navigation panes tmux ⇄ splits nvim au `Ctrl+hjkl` |
| `plugins/lazyvim.lua` | `lazygit.nvim`, ouvert via `<leader>lg` |
| `plugins/diffview.lua` | `diffview.nvim` — `<leader>gd` (diff dernier commit), `<leader>gh` (historique fichier) |
| `plugins/bufferline.lua` | onglets de buffers avec indicateurs de diagnostics LSP |
| `plugins/lualine.lua` | statusline custom (mode en icônes, clients LSP actifs, branche/diff git) |
| `plugins/noice.lua` | UI cmdline/messages/LSP (command palette façon VS Code) |
| `plugins/markdown.lua` | rendu markdown inline (`render-markdown.nvim`) |
| `plugins/ui-enhancements.lua` | indent guides (`ibl`) + preview couleurs inline (`colorizer`) |
| `plugins/dashboard.lua` | dashboard `snacks.nvim` avec header et raccourcis custom |

Extras LazyVim activés (`lazyvim.json`) : `lang.markdown`, `lang.typescript`, `lang.vue`, `coding.mini-surround`.

## Keymaps ajoutés

En plus des défauts LazyVim (`lua/config/keymaps.lua`) :

- `<leader>bp` / `<leader>bn` — déplacer le buffer courant à gauche/droite dans la bufferline
- `<C-l>` — clear le highlight de recherche
- `gvd` — `vsplit` + go-to-definition LSP

## Structure

```
lua/config/   options, keymaps, autocmds, bootstrap de lazy.nvim
lua/plugins/  spec des plugins custom (un fichier par plugin/thème)
```
