local function setup_native_statusline()
	local function get_diagnostics()
		-- count/is_enabled are 0.10+
		if not vim.diagnostic.count or not vim.diagnostic.is_enabled() then
			return ""
		end

		local sev = vim.diagnostic.severity
		local counts = vim.diagnostic.count(0)
		local err_count = counts[sev.ERROR] or 0
		local warn_count = counts[sev.WARN] or 0
		local parts = {}

		-- warnings only when toggled on with ;t (mine/lsp.lua)
		if warn_count > 0 and (vim.g.diag_min_severity or sev.ERROR) >= sev.WARN then
			table.insert(parts, string.format("%%#DiagnosticWarn#█████(%d)%%*", warn_count))
		end
		if err_count > 0 then
			-- Uses native DiagnosticError highlight group from solarized
			table.insert(parts, string.format("%%#DiagnosticError#█████████████(%d)%%*", err_count))
		end
		return table.concat(parts, " ")
	end

	-- Assemble statusline segments dynamically
	_G.custom_statusline = function()
		local is_focused = (vim.g.statusline_winid == vim.api.nvim_get_current_win())

		local file_name = "%f %m%r"
		local diag = is_focused and get_diagnostics() or ""
		local filetype = is_focused and "%Y" or ""

		-- Combine left (c) and right (y) sections separated by %= (pushes rest to right side)
		return string.format(" %s  %%= %s %s ", file_name, diag, filetype)
	end

	-- Apply custom statusline to Neovim
	vim.opt.statusline = "%!v:lua.custom_statusline()"
	vim.opt.laststatus = 2
end

setup_native_statusline()

-- light/dark is shared with alacritty through ~/scripts/theme-mode (dotfiles), which writes
-- the mode to this file; every running nvim watches it and follows
local mode_dir = (vim.env.XDG_STATE_HOME or vim.fn.expand("~/.local/state")) .. "/theme-mode"
local mode_file = mode_dir .. "/mode"

local function read_mode()
	local f = io.open(mode_file)
	local mode = f and f:read("*l")
	if f then
		f:close()
	end
	return (mode == "dark" or mode == "light") and mode or "light"
end

local function apply_mode(mode)
	if vim.o.background == mode and vim.g.colors_name then
		return
	end
	vim.o.background = mode
	vim.cmd.colorscheme(vim.g.colors_name or "default")
end

-- watch the directory: theme-mode replaces the file (rename), which a file watch would lose
vim.fn.mkdir(mode_dir, "p")
local watcher = vim.uv.new_fs_event()
if watcher then
	watcher:start(mode_dir, {}, function(_, fname)
		if fname == "mode" then
			vim.schedule(function()
				apply_mode(read_mode())
			end)
		end
	end)
end

-- toggles everything (alacritty too) when the script is around, else just this nvim
vim.keymap.set("n", "<leader>=", function()
	local script = vim.fn.expand("~/scripts/theme-mode")
	if vim.fn.executable(script) == 1 then
		vim.system({ script, "toggle" })
	else
		apply_mode(vim.o.background == "dark" and "light" or "dark")
	end
end, { desc = "Toggle light/dark theme" })

vim.opt.fillchars:append({ diff = "·" })
vim.opt.diffopt:remove("inline:char")
vim.opt.diffopt:append("inline:word")

-- lite / fresh machines won't have solarized: use the export in colors/, else the built-in default
local has_solarized, solarized = pcall(require, "solarized")
if not has_solarized then
	vim.o.background = read_mode()
	if not pcall(vim.cmd.colorscheme, "solarized-autumn") then
		vim.cmd.colorscheme("default")
	end
	return
end

solarized.setup({
	variant = "autumn",
	styles = {
		enabled = true,
		comments = { bold = true, italic = true },
	},
	plugins = {
		treesitter = true,
		lspconfig = false,
	},
	-- gruvbox background and normal text, solarized accents
	on_colors = function(colors, color)
		local dark = vim.o.background == "dark"
		local base = dark and { base04 = "#1d2021", base03 = "#282828", base02 = "#3c3836", base0 = "#ebdbb2" }
			or { base4 = "#f2e5bc", base3 = "#fbf1c7", base2 = "#ebdbb2", base00 = "#3c3836" }
		-- the mix_* tints are accents blended into the background, so redo them for the new one
		for _, name in ipairs({ "blue", "cyan", "green", "magenta", "orange", "red", "violet", "yellow" }) do
			base["mix_" .. name] = color.blend(colors[name], dark and base.base03 or base.base3, dark and 0.3 or 0.1)
		end
		return base
	end,
	on_highlights = function(colors, color)
		local darken = color.darken
		local blend = color.blend
		-- diff tints are blended into the editor background, whichever mode is active
		local bg = vim.o.background == "dark" and colors.base03 or colors.base3
		local normal = vim.o.background == "dark" and colors.base0 or colors.base00

		return {
			-- parameters look like normal text
			Parameter = { fg = normal, italic = false },
			["@variable.parameter"] = { fg = normal, italic = false },
			["@lsp.type.parameter"] = { fg = normal, italic = false },

			Search = { bg = colors.yellow, fg = colors.base03, bold = true },
			IncSearch = { bg = colors.orange, fg = colors.base03, bold = true },

			DiffAdd = { bg = blend(colors.green, bg, 0.15), fg = "NONE" },
			DiffChange = { bg = blend(colors.green, bg, 0.15), fg = "NONE" },
			DiffText = { bg = blend(colors.green, bg, 0.35), fg = "NONE", bold = false, reverse = false },
			DiffDelete = { bg = "NONE", fg = colors.base1, reverse = false, strikethrough = false },
			DiffOldLine = { bg = blend(colors.red, bg, 0.15) },
			DiffOldText = { bg = blend(colors.red, bg, 0.35) },
		}
	end,
})

vim.o.background = read_mode()
vim.cmd.colorscheme("solarized")
