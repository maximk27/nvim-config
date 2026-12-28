-- java: jdtls through nvim-jdtls (adds test running, debugging and jdt:// sources)
-- binary: see README. debug + test: `:MasonInstall java-debug-adapter java-test`

-- jdtls extensions; an empty list just means no debug/test support
local function bundles()
	local share = vim.fn.stdpath("data") .. "/mason/share"
	local jars = vim.fn.glob(share .. "/java-debug-adapter/com.microsoft.java.debug.plugin.jar", true, true)
	-- the versioned plugin jar is a duplicate, and these two are not OSGi bundles
	local skip = {
		["com.microsoft.java.test.runner-jar-with-dependencies.jar"] = true,
		["jacocoagent.jar"] = true,
	}
	for _, jar in ipairs(vim.fn.glob(share .. "/java-test/*.jar", true, true)) do
		local name = vim.fs.basename(jar)
		if not skip[name] and not name:match("^com%.microsoft%.java%.test%.plugin%-") then
			table.insert(jars, jar)
		end
	end
	return jars
end

-- each project needs its own index dir; the hash keeps same-named projects apart
local function start(dispatchers, config)
	local root = config.root_dir or vim.fn.getcwd()
	local name = vim.fs.basename(root) .. "-" .. vim.fn.sha256(root):sub(1, 8)
	local cmd = {
		"jdtls",
		-- keep .project/.classpath/.settings out of the project (same as vscode)
		"--jvm-arg=-Djava.import.generatesMetadataFilesAtProjectRoot=false",
		"-data",
		vim.fn.stdpath("cache") .. "/jdtls/" .. name,
	}

	local lombok = vim.fn.expand("~/.local/share/jdtls/lombok.jar")
	if vim.uv.fs_stat(lombok) then
		table.insert(cmd, 2, "--jvm-arg=-javaagent:" .. lombok)
	end
	return vim.lsp.rpc.start(cmd, dispatchers, { cwd = config.cmd_cwd, env = config.cmd_env })
end

local function config()
	vim.lsp.config("jdtls", {
		cmd = start,
		filetypes = { "java" },
		root_markers = {
			-- whole project first, so multi-module builds share one server
			{ "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts", ".jj", ".git" },
			{ "pom.xml", "build.gradle", "build.gradle.kts", "build.xml" },
		},
		init_options = {
			bundles = bundles(),
			extendedClientCapabilities = require("jdtls.capabilities"),
		},
		settings = {
			java = {
				signatureHelp = { enabled = true },
				eclipse = { downloadSources = true },
				maven = { downloadSources = true },
				-- never collapse imports into foo.*
				sources = { organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 } },
			},
		},
	})
	vim.lsp.enable("jdtls")

	vim.api.nvim_create_autocmd("LspAttach", {
		desc = "Java actions",
		callback = function(event)
			local client = vim.lsp.get_client_by_id(event.data.client_id)
			if not client or client.name ~= "jdtls" then
				return
			end
			local jdtls = require("jdtls")
			local function map(lhs, fn, desc)
				vim.keymap.set("n", lhs, fn, { buffer = event.buf, desc = desc })
			end
			map(";o", jdtls.organize_imports, "Organize imports")
			map("\\n", jdtls.test_nearest_method, "Debug nearest test")
			map("\\m", jdtls.test_class, "Debug test class")
		end,
	})
end

return {
	"mfussenegger/nvim-jdtls",
	url = "https://codeberg.org/mfussenegger/nvim-jdtls.git",
	ft = "java",
	dependencies = { "neovim/nvim-lspconfig", "mfussenegger/nvim-dap" },
	config = config,
}
