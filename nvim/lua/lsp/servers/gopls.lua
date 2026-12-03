-- lua/lsp/servers/gopls.lua

-- Refresca los codelens (run test, go mod tidy, etc.) en buffers de Go.
-- Sin esto gopls los calcula pero Neovim no los muestra.
local function setup_codelens(client, bufnr)
	if not client:supports_method("textDocument/codeLens", bufnr) then
		return
	end

	local group = vim.api.nvim_create_augroup("GoplsCodelens_" .. bufnr, { clear = true })
	vim.api.nvim_create_autocmd({ "BufEnter", "InsertLeave", "BufWritePost" }, {
		group = group,
		buffer = bufnr,
		callback = function()
			vim.lsp.codelens.refresh({ bufnr = bufnr })
		end,
	})
	vim.lsp.codelens.refresh({ bufnr = bufnr })

	vim.keymap.set("n", "<leader>cl", vim.lsp.codelens.run, {
		buffer = bufnr,
		silent = true,
		desc = "Go: ejecutar codelens",
	})
end

return {
	cmd = { "gopls" },
	filetypes = { "go", "gomod", "gowork", "gotmpl" },
	-- go.work primero: en monorepos con varios módulos usa el workspace entero
	root_markers = { "go.work", "go.mod", ".git" },

	on_attach = function(client, bufnr)
		setup_codelens(client, bufnr)
	end,

	settings = {
		gopls = {
			-- Formato y completado
			gofumpt = true, -- gofmt más estricto (viene incluido en gopls)
			usePlaceholders = true, -- completa los argumentos de las funciones
			completeUnimported = true, -- sugiere paquetes aún no importados y agrega el import
			matcher = "Fuzzy",
			semanticTokens = true,

			-- Análisis estático
			staticcheck = true,
			vulncheck = "Imports", -- avisa de vulnerabilidades conocidas en tus dependencias
			analyses = {
				nilness = true,
				shadow = true,
				unusedparams = true,
				unusedwrite = true,
				unusedvariable = true,
				useany = true,
			},

			-- Inlay hints (tu LspAttach ya los activa)
			hints = {
				assignVariableTypes = true,
				compositeLiteralFields = true,
				compositeLiteralTypes = true,
				constantValues = true,
				functionTypeParameters = true,
				parameterNames = true,
				rangeVariableTypes = true,
			},

			-- Codelens visibles sobre funciones y en go.mod
			codelenses = {
				generate = true, -- ejecutar //go:generate
				test = true, -- correr un test o benchmark
				tidy = true, -- go mod tidy
				upgrade_dependency = true,
				vendor = true,
				run_govulncheck = true,
				gc_details = false, -- muy ruidoso; actívalo si estás optimizando
			},

			-- No indexar carpetas pesadas
			directoryFilters = { "-.git", "-node_modules", "-vendor", "-.idea", "-.vscode" },
		},
	},
}
