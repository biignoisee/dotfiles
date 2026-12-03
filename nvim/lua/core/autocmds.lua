-- ============================================================================
-- AUTOCMDS
-- ============================================================================

local augroup = vim.api.nvim_create_augroup("UserConfig", { clear = true })

-- highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup,
	callback = function()
		vim.hl.on_yank()
	end,
})

-- return to last cursor position
vim.api.nvim_create_autocmd("BufReadPost", {
	group = augroup,
	desc = "Restore last cursor position",
	callback = function()
		if vim.o.diff then -- except in diff mode
			return
		end

		local last_pos = vim.api.nvim_buf_get_mark(0, '"') -- {line, col}
		local last_line = vim.api.nvim_buf_line_count(0)

		local row = last_pos[1]
		if row < 1 or row > last_line then
			return
		end

		pcall(vim.api.nvim_win_set_cursor, 0, last_pos)
	end,
})

-- wrap, linebreak and spellcheck on markdown and text files
vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = { "markdown", "text", "gitcommit" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.spell = true
	end,
})


-- format on save (solo con efm)
vim.api.nvim_create_autocmd("BufWritePre", {
	group = augroup,
	desc = "Format on save with efm",
	callback = function(args)
		if vim.g.disable_autoformat or vim.b[args.buf].disable_autoformat then
			return
		end

		local clients = vim.lsp.get_clients({ bufnr = args.buf, name = "efm" })
		if #clients == 0 then
			return
		end

		vim.lsp.buf.format({
			bufnr = args.buf,
			name = "efm",
			async = false,
			timeout_ms = 2000,
		})
	end,
})

-- toggle: :FormatToggle (global) / :FormatToggle! (solo este buffer)
vim.api.nvim_create_user_command("FormatToggle", function(opts)
	if opts.bang then
		vim.b.disable_autoformat = not vim.b.disable_autoformat
		vim.notify("Autoformat (buffer): " .. (vim.b.disable_autoformat and "OFF" or "ON"))
	else
		vim.g.disable_autoformat = not vim.g.disable_autoformat
		vim.notify("Autoformat (global): " .. (vim.g.disable_autoformat and "OFF" or "ON"))
	end
end, { bang = true, desc = "Toggle format on save" })
