-- Stop all LSP clients after nvim has been unfocused for a while, restart them on return.
-- Restart re-runs vim.lsp.enable()'s FileType autocmd on every buffer, so whatever
-- servers are enabled come back for the buffers they belong to.
local grace_ms = vim.g.lsp_idle_grace_ms or 10 * 60 * 1000

local timer = assert(vim.uv.new_timer())
local stopped = false
local group = vim.api.nvim_create_augroup("mine.lsp_idle", {})

local function stop_all()
	local clients = vim.lsp.get_clients()
	if #clients == 0 then
		return
	end
	for _, client in ipairs(clients) do
		client:stop()
	end
	-- some servers (lua_ls) ignore the polite shutdown; kill whatever is left
	vim.defer_fn(function()
		for _, client in ipairs(clients) do
			if vim.lsp.get_client_by_id(client.id) then
				client:stop(true)
			end
		end
	end, 3000)
	stopped = true
	vim.notify("LSP stopped (idle)", vim.log.levels.INFO)
end

local function restart_all()
	stopped = false
	-- give clients that are still shutting down a moment to exit, so they aren't reused
	vim.defer_fn(function()
		-- the group only exists once vim.lsp.enable() has been called
		local ok, au = pcall(vim.api.nvim_get_autocmds, { group = "nvim.lsp.enable", event = "FileType" })
		if ok and #au > 0 then
			vim.cmd.doautoall("nvim.lsp.enable FileType")
		end
	end, 500)
end

vim.api.nvim_create_autocmd("FocusLost", {
	group = group,
	callback = function()
		timer:start(grace_ms, 0, vim.schedule_wrap(stop_all))
	end,
})

vim.api.nvim_create_autocmd("FocusGained", {
	group = group,
	callback = function()
		timer:stop()
		if stopped then
			restart_all()
		end
	end,
})
