-- use 2 indent for web
vim.api.nvim_create_autocmd("FileType", {
	pattern = {
		"html",
		"css",
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
		"cmake",
	},
	command = "setlocal tabstop=2 shiftwidth=2 softtabstop=2",
})

-- verilog: spaces, width from the project's .verible-format (default 4)
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "verilog", "systemverilog" },
	callback = function(args)
		local n = require("mine.verible").settings(args.buf).indent
		vim.opt_local.expandtab = true
		vim.opt_local.tabstop = n
		vim.opt_local.shiftwidth = n
		vim.opt_local.softtabstop = n
	end,
})

-- indentation
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "c", "cpp" },
	callback = function()
		vim.opt_local.cindent = true
		vim.opt_local.cinoptions = "l1,(s"
		vim.opt_local.cinwords = "if,else,switch,case,for,while,do"
		vim.opt_local.formatoptions:remove({ "c", "o" })
	end,
})

local header_template = "#pragma once"
local launch_json_template = [[
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Run launch.json",
      "type": "cppdbg",
      "request": "launch",
      "program": "${workspaceFolder}/<executable>",
      "args": [],
      "cwd": "${workspaceFolder}/<where_to_run>",
      "stopAtEntry": false,
      "externalConsole": false,
      "MIMode": "gdb",
      "miDebuggerPath": "/usr/bin/gdb"
    }
  ]
}
]]

local language_templates = {
	{ "*.h", header_template },
	{ "*.hpp", header_template },
	{ "*.inl", header_template },
	{ "*launch.json", launch_json_template },
}

for i = 1, #language_templates do
	local pair = language_templates[i]
	vim.api.nvim_create_autocmd({ "BufNewFile", "BufReadPost" }, {
		pattern = pair[1],
		callback = function()
			local template_lines = vim.split(pair[2], "\n")
			local line_count = vim.api.nvim_buf_line_count(0)
			-- trigger only if empty
			if line_count == 1 then
				vim.api.nvim_buf_set_lines(0, 0, 0, false, template_lines)
			end
		end,
	})
end

-- godot: gdscript/shaders use tabs (matches the Godot editor)
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "gdscript", "gdshader", "gdresource" },
	command = "setlocal noexpandtab tabstop=4 shiftwidth=4 softtabstop=0",
})

-- godot: when started inside a Godot project, listen on a fixed pipe so Godot's
-- "external editor" setting can open files in this nvim (see godot_pipe below)
if vim.fn.filereadable(vim.fn.getcwd() .. "/project.godot") == 1 then
	local godot_pipe = vim.fn.stdpath("cache") .. "/godot.pipe"
	if not vim.uv.fs_stat(godot_pipe) then
		pcall(vim.fn.serverstart, godot_pipe)
	end
end
