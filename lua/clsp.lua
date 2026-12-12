local map = function(keys, func, desc)
	vim.keymap.set("n", keys, func, { desc = "LSP: " .. desc })
end

local setup_lsp_keymaps = function(bufnr)
	map("K", function()
		local dap = require("dap")
		if dap.session() then
			require("dapui").eval()
		else
			vim.lsp.buf.hover({ border = "rounded" })
		end
	end, "Smart Hover (LSP or DAP)")

	map("<leader>lr", function()
		local clients = vim.lsp.get_clients({ bufnr = 0 })
		if #clients == 0 then
			vim.notify("No LSP clients attached", vim.log.levels.WARN)
			return
		end
		local names = {}
		for _, c in ipairs(clients) do
			table.insert(names, c.name)
			vim.lsp.enable(c.name, false)
		end
		vim.defer_fn(function()
			for _, name in ipairs(names) do
				vim.lsp.enable(name)
			end
			vim.notify("Restarted: " .. table.concat(names, ", "))
		end, 500)
	end, "[L]SP [R]estart")

	map("gd", vim.lsp.buf.definition, "Definition")
	map("grn", vim.lsp.buf.rename, "Rename")
	map("gra", vim.lsp.buf.code_action, "Action")
	map("grr", require("telescope.builtin").lsp_references, "References")
	map("gri", require("telescope.builtin").lsp_implementations, "Implementation")
	map("grd", require("telescope.builtin").lsp_definitions, "Definition")
	map("gO", require("telescope.builtin").lsp_document_symbols, "Symbols")
end

local setup_lsp_highlight = function(client, bufnr)
	if client and client:supports_method("textDocument/documentHighlight", bufnr) then
		local group = vim.api.nvim_create_augroup("lsp-highlight" .. bufnr, { clear = false })

		vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
			buffer = bufnr,
			group = group,
			callback = vim.lsp.buf.document_highlight,
		})

		vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
			buffer = bufnr,
			group = group,
			callback = vim.lsp.buf.clear_references,
		})

		vim.api.nvim_create_autocmd("LspDetach", {
			group = vim.api.nvim_create_augroup("lsp-detach", { clear = true }),
			callback = function(event2)
				vim.lsp.buf.clear_references()
				vim.api.nvim_clear_autocmds({ group = group, buffer = event2.buf })
			end,
		})
	end
end

local setup_lsp_inline = function(client, bufnr)
	if client and client:supports_method("textDocument/inlayHint", bufnr) then
		map("<leader>th", function()
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }))
		end, "[T]oggle Inlay [H]ints")
	end
end

local setup_lsp_attach = function()
	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
		callback = function(event)
			local client = vim.lsp.get_client_by_id(event.data.client_id)
			setup_lsp_keymaps(event.buf)
			setup_lsp_highlight(client, event.buf)
			setup_lsp_inline(client, event.buf)
		end,
	})
end

local setup_diagnostics = function()
	vim.diagnostic.config({
		update_in_insert = false,
		severity_sort = true,
		float = { border = "rounded", source = "if_many" },
		underline = { severity = vim.diagnostic.severity.ERROR },
		virtual_text = { prefix = "●", spacing = 4 },
		virtual_lines = false, -- Text shows up underneath the line, with virtual lines
		signs = {
			text = {
				[vim.diagnostic.severity.ERROR] = "E",
				[vim.diagnostic.severity.WARN] = "W",
				[vim.diagnostic.severity.INFO] = "I",
				[vim.diagnostic.severity.HINT] = "H",
			},
		},
		jump = {
			on_jump = function(_, bufnr)
				vim.diagnostic.open_float({
					bufnr = bufnr,
					scope = "cursor",
					focus = false,
				})
			end,
		},
	})
end

local setup_servers = function(servers)
	local ensure_installed = vim.tbl_keys(servers or {})
	local installer = require("mason-tool-installer")
	installer.setup({ ensure_installed = ensure_installed })
	for name, server in pairs(servers) do
		vim.lsp.config(name, server)
		vim.lsp.enable(name)
	end
end

local function python_path(root)
	if vim.env.VIRTUAL_ENV then
		return vim.env.VIRTUAL_ENV .. "/bin/python"
	end
	local out = vim.system({ "poetry", "env", "info", "--path" }, { cwd = root, text = true }):wait()
	if out.code == 0 then
		return vim.trim(out.stdout) .. "/bin/python"
	end
	return "python3"
end

return {
	gh = "neovim/nvim-lspconfig",
	deps = {
		{ gh = "williamboman/mason.nvim", config = {} },
		{ gh = "williamboman/mason-lspconfig.nvim", config = {} },
		{ gh = "WhoIsSethDaniel/mason-tool-installer.nvim", config = {} },
	},
	config = function()
		vim.filetype.add({
			extension = {
				inl = "cpp",
			},
		})

		setup_lsp_attach()
		setup_diagnostics()
		setup_servers({

			stylua = {},
			ruff = {},
			shfmt = {},
			shellcheck = {},

			clangd = {
				-- Command line flags to make clangd smoother
				cmd = {
					"clangd",
					"--background-index",
					"--clang-tidy",
					"--header-insertion=iwyu",
					"--completion-style=detailed",
					"--function-arg-placeholders=1",
				},
			},
			lua_ls = {
				settings = {
					Lua = {
						completion = { callSnippet = "Replace" },
						hint = {
							enable = true,
							semicolon = "Disable",
						},
						workspace = {
							checkThirdParty = false,
						},
					},
				},
			},

			-- lua_ls = {
			-- 	settings = {
			-- 		Lua = {
			-- 			completion = { callSnippet = "Replace" },
			-- 			diagnostics = {
			-- 				globals = { "vim" },
			-- 			},
			-- 			workspace = {
			-- 				-- Make the server aware of Neovim runtime files
			-- 				library = vim.api.nvim_get_runtime_file("", true),
			-- 				checkThirdParty = false,
			-- 			},
			-- 		},
			-- 	},
			-- },
			ty = {
				-- settings = {
				-- 	ty = {
				-- 		completions = {
				-- 			autoImport = true,
				-- 			completeFunctionParentheses = true,
				-- 		},
				-- 	},
				-- },
				-- cmd = { vim.fn.getcwd() .. "/.venv/bin/ty", "server" }, -- либо просто 'ty', если ставишь через `uv tool install ty`
				settings = {
					ty = {
						completions = {
							autoImport = true,
							completeFunctionParentheses = true,
						},
					},
				},
			},

			-- basedpyright = {
			-- 	before_init = function(_, config)
			-- 		config.settings = config.settings or {}
			-- 		config.settings.python = config.settings.python or {}
			-- 		config.settings.python.pythonPath = python_path(config.root_dir)
			-- 	end,
			-- 	settings = {
			-- 		basedpyright = {
			-- 			disableOrganizeImports = true, -- пусть этим займётся ruff
			-- 			analysis = {
			-- 				diagnosticMode = "openFilesOnly",
			-- 				typeCheckingMode = "basic",
			-- 				useLibraryCodeForTypes = true,
			-- 				autoImportCompletions = true,
			-- 				inlayHints = {
			-- 					variableTypes = false,
			-- 					callArgumentNames = false,
			-- 					functionReturnTypes = false,
			-- 					genericTypes = false,
			-- 				},
			-- 				diagnosticSeverityOverrides = {
			-- 					-- шум basedpyright поверх pyright
			-- 					reportAny = false,
			-- 					reportExplicitAny = false,
			-- 					reportUnknownMemberType = false,
			-- 					reportUnknownVariableType = false,
			-- 					reportUnknownArgumentType = false,
			-- 					reportUnknownParameterType = false,
			-- 					reportUnknownLambdaType = false,
			-- 					reportMissingTypeStubs = false,
			-- 					reportUnusedCallResult = false,
			-- 					reportImplicitOverride = false,
			-- 					reportImplicitStringConcatenation = false,
			-- 					reportPrivateImportUsage = false,
			-- 					-- полезное, но не как ошибка
			-- 					reportUnreachable = "hint",
			-- 					reportAttributeAccessIssue = "warning",
			-- 					reportOptionalMemberAccess = "warning",
			-- 				},
			-- 			},
			-- 		},
			-- 	},
			-- },
		})
	end,
}
