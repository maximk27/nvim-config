local function config()
	local dap = require("dap")
	local dapui = require("dapui")
	dapui.setup({
		-- long c++ type names push the value out of view
		render = { max_type_length = 20 },
		layouts = {
			{
				elements = {
					{ id = "scopes", size = 0.55 },
					{ id = "stacks", size = 0.25 },
					{ id = "watches", size = 0.2 },
				},
				position = "left",
				size = 55,
			},
			{
				-- program output, gdb commands and the mouse buttons
				elements = { { id = "repl", size = 1 } },
				position = "bottom",
				size = 10,
			},
		},
	})

	vim.fn.sign_define("DapBreakpoint", { text = "▲", texthl = "DapBreakpointColor", linehl = "", numhl = "" })

	-- c/c++: gdb speaks DAP itself (gdb 14+), nothing to install
	dap.adapters.gdb = {
		type = "executable",
		command = "gdb",
		-- --nx: skip ~/.gdbinit, GEF replaces `start` and breaks stopping at main
		args = { "--nx", "--interpreter=dap", "--eval-command", "set print pretty on" },
	}

	-- older launch.json files say cppdbg; program/args/cwd mean the same in gdb
	-- (stopAtEntry, environment and setupCommands are ignored)
	dap.adapters.cppdbg = dap.adapters.gdb

	dap.configurations.cpp = {
		{
			name = "Launch file",
			type = "gdb",
			request = "launch",
			program = function()
				local path = vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
				return path ~= "" and path or dap.ABORT
			end,
			args = function()
				local input = vim.fn.input("Arguments: ")
				return vim.split(input, " ", { trimempty = true })
			end,
			cwd = "${workspaceFolder}",
			stopAtBeginningOfMainSubprogram = true,
		},
	}
	dap.configurations.c = dap.configurations.cpp

	--
	vim.keymap.set("n", "\\t", function()
		dap.terminate()
		dapui.close()
	end, { desc = "Terminate" })

	vim.keymap.set("n", "\\q", function()
		dapui.toggle()
	end, { desc = "Toggle debug UI" })
	vim.keymap.set("n", "\\c", function()
		dap.continue()
	end, { desc = "Start / continue" })
	vim.keymap.set("n", "\\r", function()
		dap.restart()
	end, { desc = "Restart" })
	vim.keymap.set("n", "\\w", function()
		dap.step_over()
	end, { desc = "Step over" })
	vim.keymap.set("n", "\\s", function()
		dap.step_into()
	end, { desc = "Step into" })
	vim.keymap.set("n", "\\o", function()
		dap.step_out()
	end, { desc = "Step out" })
	vim.keymap.set("n", "\\b", function()
		dap.toggle_breakpoint()
	end, { desc = "Toggle breakpoint" })

	vim.keymap.set({ "n", "x" }, "\\e", function()
		dapui.eval()
	end, { desc = "Show value under cursor" })

	-- toggle a breakpoint on the clicked line; false if it isn't a line in a file
	local function click_breakpoint(pos)
		local win = pos.winid
		if win == 0 or pos.line == 0 then
			return false
		end
		local buf = vim.api.nvim_win_get_buf(win)
		if vim.bo[buf].buftype ~= "" or vim.api.nvim_buf_get_name(buf) == "" then
			return false
		end
		vim.schedule(function()
			vim.api.nvim_set_current_win(win)
			vim.api.nvim_win_set_cursor(win, { pos.line, 0 })
			dap.toggle_breakpoint()
		end)
		return true
	end

	-- click left of the text (sign column, line numbers)
	for _, click in ipairs({ "<LeftMouse>", "<2-LeftMouse>" }) do
		vim.keymap.set("n", click, function()
			local pos = vim.fn.getmousepos()
			local in_gutter = pos.winid ~= 0 and pos.wincol <= vim.fn.getwininfo(pos.winid)[1].textoff
			return in_gutter and click_breakpoint(pos) and "" or click
		end, { expr = true, desc = "Toggle breakpoint in the sign column" })
	end

	-- ctrl+click anywhere on the line
	vim.keymap.set("n", "<C-LeftMouse>", function()
		click_breakpoint(vim.fn.getmousepos())
	end, { desc = "Toggle breakpoint" })

	dap.listeners.before.attach.dapui_config = function()
		dapui.open()
	end
	dap.listeners.before.launch.dapui_config = function()
		dapui.open()
	end
	-- stays open when the program ends, so its output can be read (\t or \q closes it)
end

return {
	"rcarriga/nvim-dap-ui",
	dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
	event = "VeryLazy",
	config = config,
}
