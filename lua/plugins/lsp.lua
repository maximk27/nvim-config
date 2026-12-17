local function config()
	require("mason").setup({})

	-- before any server is enabled, so the first client gets cmp capabilities
	vim.lsp.config("*", {
		capabilities = require("cmp_nvim_lsp").default_capabilities(),
		root_markers = { ".git" },
	})

	-- python
	vim.lsp.config("pyright", {
		settings = {
			python = {
				analysis = {
					typeCheckingMode = "basic",
					autoSearchPaths = true,
					useLibraryCodeForTypes = true,
					diagnosticMode = "workspace",
					extraPaths = { "." },
					venvPath = ".",
				},
			},
		},
	})

	vim.lsp.config("protobuf_language_server", {
		cmd = { "protobuf-language-server" },
		filetypes = { "proto", "cpp" },
		root_markers = { ".jj", ".git" },
		single_file_support = true,
		settings = {},
	})

	vim.lsp.config("lua_ls", {
		settings = {
			Lua = {
				diagnostics = {
					globals = { "vim" },
				},
			},
		},
	})

	vim.lsp.config("rust-analyzer", {
		cmd = { "rust-analyzer" },
		filetypes = { "rust" },
		settings = {
			["rust-analyzer"] = {
				imports = {
					granularity = { group = "module" },
					prefix = "self",
				},
				cargo = {
					buildScripts = { enable = true },
				},
				procMacro = { enable = true },
			},
		},
	})

	vim.lsp.config("bashls", {
		cmd = { "bash-language-server", "start" },
		filetypes = { "bash", "sh", "zsh" },
	})

	vim.lsp.config("marksman", {})
	vim.lsp.config("gopls", {})
	vim.lsp.config("clangd", {})
	vim.lsp.config("cmake", {})

	-- verilog / systemverilog (binary: `:MasonInstall verible`)
	vim.lsp.config("verible", {
		cmd = { "verible-verilog-ls", "--rules_config_search" },
	})

	-- c# (binary: `dotnet tool install --global csharp-ls`)
	-- metadata-uris lets gd jump into decompiled framework/Godot sources (csharpls-extended)
	vim.lsp.config("csharp_ls", {
		cmd = function(dispatchers, cfg)
			return vim.lsp.rpc.start({ "csharp-ls", "--features", "metadata-uris" }, dispatchers, {
				cwd = cfg.cmd_cwd or cfg.root_dir,
				env = cfg.cmd_env,
				detached = cfg.detached,
			})
		end,
	})
	require("csharpls_extended").buf_read_cmd_bind()

	-- gdscript: no binary, connects to the Godot editor's LSP (editor must be open)
	vim.lsp.config("gdscript", {})

	local ls_to_setup = {
		"pyright",
		"clangd",
		"lua_ls",
		"cmake",
		"rust-analyzer",
		"gopls",
		"bashls",
		"marksman",
		"protobuf_language_server",
		"verible",
		"csharp_ls",
		"gdscript",
	}

	for _, server in ipairs(ls_to_setup) do
		vim.lsp.enable(server)
	end

	vim.lsp.log.set_level("WARN")
end

return {
	{
		"neovim/nvim-lspconfig",
		event = "BufReadPre",
		dependencies = {
			"williamboman/mason.nvim",
			"hrsh7th/cmp-nvim-lsp",
			"Decodetalkers/csharpls-extended-lsp.nvim",
		},
		config = config,
	},

	{
		"folke/trouble.nvim",
		cmd = "Trouble",
		keys = {
			{ ";c", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>" },
			{ ";C", "<cmd>Trouble diagnostics toggle<cr>" },
		},
		opts = {
			win = {
				size = 5,
			},
			filters = {
				level = function(item)
					return item.severity <= vim.g.diag_min_severity
				end,
			},
			update_in_insert = true,
			warn_no_results = false,
			auto_close = false,
			open_no_results = true,
			focus = true,
			modes = {
				diagnostics = {
					position = "bottom",
					height = 10,
					-- severity cutoff toggled with ;t (see mine/lsp.lua)
					filter = { level = true },
				},
			},
		},
	},
}
