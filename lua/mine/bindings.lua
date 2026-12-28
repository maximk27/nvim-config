-- stupid
vim.keymap.set("n", "<C-Space>", "<NOP>")
vim.keymap.set("i", "<C-c>", "<ESC>", { noremap = true, silent = true })

-- stop pinky hurt
vim.keymap.set("n", ";w", ":w")
vim.keymap.set("n", ";q", ":q")

-- for mouse copy and paste easy
vim.keymap.set("n", "<C-n>", function()
	vim.fn.append(vim.fn.line(".") - 1, "")
end, { desc = "Insert blank line above" })

-- a mouse selection copies on release and drops back to normal mode, ready to paste (gv reselects)
-- moving a single column is just a shaky click: no copy, cursor stays where it was pressed
vim.keymap.set("x", "<LeftRelease>", function()
	local from, to = vim.fn.getpos("v"), vim.fn.getpos(".")
	if vim.fn.mode() == "v" and from[2] == to[2] and math.abs(from[3] - to[3]) <= 1 then
		vim.cmd("normal! \27")
		vim.fn.setpos(".", from)
	else
		vim.cmd("normal! y")
	end
end, { desc = "Copy mouse selection" })
-- double click = word, triple click = line
vim.keymap.set("x", "<2-LeftRelease>", "y", { desc = "Copy clicked word" })
vim.keymap.set("x", "<3-LeftRelease>", "y", { desc = "Copy clicked line" })
-- in insert mode the release arrives before the selection starts, so copy on press
vim.keymap.set("i", "<2-LeftMouse>", "<LeftMouse><C-o>yiw", { desc = "Copy clicked word" })
vim.keymap.set("i", "<3-LeftMouse>", "<LeftMouse><C-o>yy", { desc = "Copy clicked line" })

-- right click pastes where you click, or over the selection without losing the clipboard
local function right_click_paste()
	local pos = vim.fn.getmousepos()
	if pos.winid == 0 or pos.line == 0 then
		return "" -- statusline, separators
	end
	local line = vim.fn.getbufline(vim.fn.winbufnr(pos.winid), pos.line)[1] or ""
	local past_end = pos.column > #line and vim.fn.getregtype("+") ~= "V"
	return "<LeftMouse>" .. (past_end and '"+p' or '"+P')
end
-- quick repeated clicks arrive as <2-...> etc.
for _, n in ipairs({ "", "2-", "3-", "4-" }) do
	local click = "<" .. n .. "RightMouse>"
	vim.keymap.set("n", click, right_click_paste, { expr = true, desc = "Paste at click" })
	vim.keymap.set("i", click, "<LeftMouse><C-r><C-o>+", { desc = "Paste at click" })
	vim.keymap.set("x", click, '"+P', { desc = "Paste over selection" })
	vim.keymap.set({ "n", "i", "x" }, "<" .. n .. "RightRelease>", "<Nop>")
end
vim.keymap.set({ "n", "i", "x" }, "<RightDrag>", "<Nop>")

-- no multicursor on ctrl+click (built into nvim 0.13); Q and friends still work
-- plugins/debug.lua remaps it to toggle a breakpoint
vim.keymap.set("n", "<C-LeftMouse>", "<Nop>")

-- reset
vim.keymap.set("n", "_", ":e!<CR>", { noremap = true, silent = true })

-- indent
vim.keymap.set("v", ">", ">gv", { noremap = true, silent = true })
vim.keymap.set("v", "<", "<gv", { noremap = true, silent = true })

vim.keymap.set({ "n", "v" }, "<Up>", "5k", { noremap = true, silent = true })
vim.keymap.set({ "n", "v" }, "<Down>", "5j", { noremap = true, silent = true })

vim.keymap.set({ "i", "c" }, "<A-BS>", "<C-w>", { noremap = true, silent = true })

-- pasting non overwrite
vim.keymap.set({ "n", "v" }, "<M-p>", '"_dP', { noremap = true, silent = true })
vim.keymap.set({ "n", "v" }, "<M-c>", '"_c', { noremap = true, silent = true })
vim.keymap.set({ "n", "v" }, "<M-d>", '"_d', { noremap = true, silent = true })

vim.keymap.set("n", "<M-C>", '"_C', { noremap = true, silent = true })
vim.keymap.set("n", "<M-D>", '"_D', { noremap = true, silent = true })

-- scrolling
vim.keymap.set("n", "<C-u>", "10<C-y>", { noremap = true, silent = true })
vim.keymap.set("n", "<C-d>", "10<C-e>", { noremap = true, silent = true })

-- window
vim.keymap.set("n", "<Left>", "<C-w>h")
vim.keymap.set("n", "<Right>", "<C-w>l")

-- global marks
vim.keymap.set("n", "mm", "mM")
vim.keymap.set("n", "''", "'M")
