return {
	gh = "benlubas/molten-nvim",
	alias = "molten",
	deps = {
		{
			gh = "3rd/image.nvim",
			config = {
				backend = "kitty",
				integrations = {},
				max_width = 100,
				max_heigt = 12,
				max_height_window_percentage = math.huge,
				window_overlay_clear_enabled = true,
				window_overlay_clear_ft_ignore = {
					"cmp_menu",
					"cmp_docs",
					"",
				},
			},
		},
	},
	version = "^1.0.0",
	config = function()
		vim.g.molten_image_provider = "image.nvim"
		vim.g.molten_output_win_max_height = 20
	end,
}
