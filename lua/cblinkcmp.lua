return {
	gh = "saghen/blink.cmp",
	branch = "v1.10.2",
	config = {
		keymap = {
			preset = "default",
		},
		appearance = {
			nerd_font_variant = "mono",
		},
		completion = {
			menu = {
				border = "rounded",
			},
			documentation = {
				auto_show = true,
				window = {
					border = "rounded",
				},
			},
		},
		signature = {
			enabled = true,
			window = {
				border = "rounded",
			},
		},
	},
	sources = {
		default = {
			"jupynium",
			-- ...
		},
		providers = {
			jupynium = {
				name = "Jupynium",
				module = "jupynium.blink_cmp",
				score_offset = 100,
			},
			-- ...
		},
	},
}
