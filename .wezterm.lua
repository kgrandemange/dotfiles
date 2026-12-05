local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- ── Font ──────────────────────────────────────────────────────────
config.font = wezterm.font("MesloLGS Nerd Font Mono")
config.font_size = 16
config.line_height = 1.3

-- ── Window ────────────────────────────────────────────────────────
config.window_decorations = "RESIZE"
config.macos_window_background_blur = 0
config.window_padding = {
	left = 12,
	right = 12,
	top = 12,
	bottom = 6,
}
config.window_close_confirmation = "NeverPrompt"
config.adjust_window_size_when_changing_font_size = false

-- ── Lecture / scrollback ──────────────────────────────────────────
config.scrollback_lines = 10000

-- ── Cursor ────────────────────────────────────────────────────────
config.default_cursor_style = "BlinkingBar"
config.cursor_blink_ease_in = "EaseOut"
config.cursor_blink_ease_out = "EaseOut"
config.cursor_blink_rate = 500
config.animation_fps = 60

-- ── Tab bar (désactivée puisque tu utilises tmux) ─────────────────
config.enable_tab_bar = false

-- ── Catppuccin Mocha palette ──────────────────────────────────────
local mocha = {
	rosewater = "#f5e0dc",
	flamingo = "#f2cdcd",
	pink = "#f5c2e7",
	mauve = "#cba6f7",
	red = "#f38ba8",
	maroon = "#eba0ac",
	peach = "#fab387",
	yellow = "#f9e2af",
	green = "#a6e3a1",
	teal = "#94e2d5",
	sky = "#89dceb",
	sapphire = "#74c7ec",
	blue = "#89b4fa",
	lavender = "#b4befe",
	text = "#cdd6f4",
	subtext1 = "#bac2de",
	subtext0 = "#a6adc8",
	overlay2 = "#9399b2",
	overlay1 = "#7f849c",
	overlay0 = "#6c7086",
	surface2 = "#585b70",
	surface1 = "#45475a",
	surface0 = "#313244",
	base = "#1e1e2e",
	mantle = "#181825",
	crust = "#11111b",
}

-- ── Catppuccin Latte palette ──────────────────────────────────────
local latte = {
	rosewater = "#dc8a78",
	flamingo = "#dd7878",
	pink = "#ea76cb",
	mauve = "#8839ef",
	red = "#d20f39",
	maroon = "#e64553",
	peach = "#fe640b",
	yellow = "#df8e1d",
	green = "#40a02b",
	teal = "#179299",
	sky = "#04a5e5",
	sapphire = "#209fb5",
	blue = "#1e66f5",
	lavender = "#7287fd",
	text = "#4c4f69",
	subtext1 = "#5c5f77",
	subtext0 = "#6c6f85",
	overlay2 = "#7c7f93",
	overlay1 = "#8c8fa1",
	overlay0 = "#9ca0b0",
	surface2 = "#acb0be",
	surface1 = "#bcc0cc",
	surface0 = "#ccd0da",
	base = "#eff1f5",
	mantle = "#e6e9ef",
	crust = "#dce0e8",
}

local function scheme_for_palette(p)
	return {
		foreground = p.text,
		background = p.base,
		cursor_bg = p.rosewater,
		cursor_border = p.rosewater,
		cursor_fg = p.crust,
		selection_bg = p.surface2,
		selection_fg = p.text,
		scrollbar_thumb = p.surface2,
		split = p.overlay0,
		compose_cursor = p.flamingo,
		ansi = {
			p.surface1, -- black
			p.red,
			p.green,
			p.yellow,
			p.blue,
			p.pink,
			p.teal,
			p.subtext1,
		},
		brights = {
			p.surface2, -- bright black
			p.red,
			p.green,
			p.yellow,
			p.blue,
			p.pink,
			p.teal,
			p.subtext0,
		},
	}
end

-- Theme selection (auto-detection macOS + bascule manuelle)
-- Lisibilite maximale : blanc/noir purs en fond et texte (opacite 1.0, l'ecran
-- du MacBook Pro rend ce contraste tres bien). nvim_theme pilote vim.o.background
-- cote neovim (voir lua/config/options.lua), qui utilise oxocarbon.
local function theme_settings(mode)
	if mode == "light" then
		local colors = scheme_for_palette(latte)
		colors.background = "#ffffff"
		colors.foreground = "#000000"
		return {
			colors = colors,
			opacity = 1.0,
			nvim_theme = "light",
		}
	else
		local colors = scheme_for_palette(mocha)
		colors.background = "#000000"
		colors.foreground = "#ffffff"
		return {
			colors = colors,
			opacity = 1.0,
			nvim_theme = "dark",
		}
	end
end

-- Source de vérité : le fichier d'état, sinon l'apparence macOS en dernier recours.
-- Sans ça, chaque rechargement du config (save du fichier lua, etc.) réécrirait
-- l'état depuis macOS et ferait osciller tmux.
local function read_theme_mode()
	local home = os.getenv("HOME")
	if home then
		local f = io.open(home .. "/.cache/wezterm-theme", "r")
		if f then
			local content = f:read("*a") or ""
			f:close()
			content = content:gsub("%s+", "")
			if content == "light" or content == "dark" then
				return content
			end
		end
	end
	local appearance = wezterm.gui.get_appearance()
	return appearance:find("Dark") and "dark" or "light"
end

local current_theme_mode = read_theme_mode()

-- Ecrit le mode courant dans un fichier d'etat et fait resourcer tmux, pour
-- que les onglets/le statusbar (plugin Catppuccin) suivent le meme theme.
local function sync_tmux_theme(mode)
	local home = os.getenv("HOME")
	if not home then
		return
	end
	local f = io.open(home .. "/.cache/wezterm-theme", "w")
	if f then
		f:write(mode)
		f:close()
	else
		wezterm.log_error("sync_tmux_theme: impossible d'ecrire ~/.cache/wezterm-theme")
	end
	-- Shell de login : les apps GUI (Dock/Spotlight) n'heritent pas du PATH du
	-- shell, donc "tmux" seul ne serait pas trouve (installe via Homebrew).
	-- Le plugin catppuccin/tmux fige ses variables @thm_* avec "set -o" (set
	-- seulement si non deja definie) : un simple resource ne les recalcule
	-- jamais une fois le serveur tmux demarre. Il faut les unset avant.
	local shell = os.getenv("SHELL") or "/bin/zsh"
	local tmux_cmd = "tmux show-options -g | awk '/^@thm_/{print $1}' | xargs -I{} tmux set-option -gu {}; "
		.. "tmux source-file '"
		.. home
		.. "/.tmux.conf'"
	local ok, err = pcall(function()
		wezterm.background_child_process({ shell, "-lc", tmux_cmd })
	end)
	if not ok then
		wezterm.log_error("sync_tmux_theme: echec du resource tmux: " .. tostring(err))
	end
end

local function apply_initial_theme(mode)
	local settings = theme_settings(mode)
	config.colors = settings.colors
	config.window_background_opacity = settings.opacity
	config.set_environment_variables = { NVIM_THEME = settings.nvim_theme }
	-- Pas de sync_tmux_theme ici : le state file est déjà en place, tmux le lira
	-- à sa prochaine source. Rejouer un source-file à chaque reload du config
	-- (save du fichier lua) déclencherait un flash inutile côté tmux.
end

apply_initial_theme(current_theme_mode)

-- CMD+SHIFT+L : bascule dark/light a la volee, sans relancer WezTerm.
-- Note : l'action est assignee directement via action_callback plutot que
-- wezterm.on(event), qui s'empilerait a chaque rechargement de config et
-- ferait tourner plusieurs gestionnaires obsoletes sur une seule pression.
-- On relit l'etat courant depuis le fichier a chaque toggle plutot que de se
-- fier a la variable locale : si d'anciens handlers sont encore en RAM (avant
-- un CMD+Q), ils convergent tous vers le meme etat final au lieu d'osciller.
config.keys = {
	{
		key = "L",
		mods = "CMD|SHIFT",
		action = wezterm.action_callback(function(window, _pane)
			local new_mode = read_theme_mode() == "dark" and "light" or "dark"
			current_theme_mode = new_mode
			local settings = theme_settings(new_mode)
			local overrides = window:get_config_overrides() or {}
			overrides.colors = settings.colors
			overrides.window_background_opacity = settings.opacity
			window:set_config_overrides(overrides)
			sync_tmux_theme(new_mode)
		end),
	},
}

-- ── AltGr (macOS compose keys) ────────────────────────────────────
config.send_composed_key_when_left_alt_is_pressed = true
config.send_composed_key_when_right_alt_is_pressed = true

-- ── Liens custom (Cmd+Click), ex: tickets Jira d'un client ─────────
-- Étend les règles par défaut (URLs, emails...) au lieu de les remplacer.
-- Les règles spécifiques à un client vivent dans ~/.wezterm.local.lua
-- (non versionné, voir ~/.dotfiles.gitignore) pour ne rien exposer ici.
local hyperlink_rules = wezterm.default_hyperlink_rules()
local ok, local_rules = pcall(dofile, os.getenv("HOME") .. "/.wezterm.local.lua")
if ok and type(local_rules) == "table" then
	for _, rule in ipairs(local_rules) do
		table.insert(hyperlink_rules, rule)
	end
end
config.hyperlink_rules = hyperlink_rules

return config
