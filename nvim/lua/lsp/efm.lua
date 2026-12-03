do
	local luacheck = require("efmls-configs.linters.luacheck")
	local stylua = require("efmls-configs.formatters.stylua")
	local fixjson = require("efmls-configs.formatters.fixjson")
	local hadolint = require("efmls-configs.linters.hadolint")
	local checkmake = require("efmls-configs.linters.checkmake")
	local golangci_lint = require("efmls-configs.linters.golangci_lint")
	local goimports = require("efmls-configs.formatters.goimports")

	vim.lsp.config("efm", {
		filetypes = {
			"go",
			"json",
			"jsonc",
			"lua",
			"dockerfile",
			"makefile",
		},

		init_options = {
			documentFormatting = true,
		},

		settings = {
			languages = {
				go = { golangci_lint, goimports },
				json = { fixjson },
				jsonc = { fixjson },
				lua = { luacheck, stylua },
				dockerfile = { hadolint },
				makefile = { checkmake },
			},
		},
	})
end
