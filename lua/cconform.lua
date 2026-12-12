return {
	gh = "stevearc/conform.nvim",
	keys = {
		{
			"<leader>f",
			function()
				require("conform").format({ async = true, lsp_format = "fallback" })
			end,
			mode = "",
			desc = "[F]ormat buffer",
		},
	},
	config = function()
		local module = require("conform")

		vim.keymap.set("n", "<leader>f", function()
			module.format({ async = true, lsp_format = "fallback" })
		end, { desc = "[F]ormat buffer" })

		module.setup({
			notify_on_error = false,
			format_on_save = function(bufnr)
				-- Disable "format_on_save lsp_fallback" for languages that don't
				-- have a well standardized coding style. You can add additional
				-- languages here or re-enable it for the disabled ones.
				local disable_filetypes = { c = true, cpp = true, json = true, inl = true }
				if disable_filetypes[vim.bo[bufnr].filetype] then
					return nil
				else
					return {
						timeout_ms = 500,
						lsp_format = "fallback",
					}
				end
			end,
			formatters_by_ft = {
				lua = { "stylua" },
				cpp = { "clang_format" },
				c = { "clang_format" },
				python = {
					"ruff_fix",
					"ruff_format",
				},
				cmake = { "cmake_format" },
				yaml = { "yamlfix" },
				json = { "fixjson" },
				sh = { "shfmt" },
				zsh = { "shfmt" },
				bash = { "shfmt" },
				md = { "prettier", "markdownlint-cli2" },
				markdown = { "prettier", "markdownlint-cli2" },
			},
		})
	end,
}
