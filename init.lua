-- For each buildin neovim setting can be opened help-window with description
-- like at https://neovim.io/doc/ with using single command:
--
-- :help '<any setting>'
do
	vim.loader.enable()

	-- Setting leader key, which is used for key-bindings
	vim.g.mapleader = " "

	-- Same as previous
	vim.g.maplocalleader = " "

	-- Signalling that we use nerd font
	vim.g.have_nerd_font = true

	-- Enabling numbers on the left
	vim.o.number = true

	-- Using relative numbers for faster jumps
	vim.o.relativenumber = true

	-- Sometimes it is comfortable to use mouse with reading code
	-- So, binding it to "n" or normal mode
	vim.o.mouse = "n"

	-- Disabling show modes in bottom panel like "-- Insert Mode --" or whatever
	vim.o.showmode = false

	-- Using this mode provides sharing copy-buffer with system and not using
	-- inner neovim one, so if you yank code inside editor text can be used
	-- in other programs
	vim.o.clipboard = "unnamedplus"

	-- Visual advancement if line is too long and is beeing wrapped indentation
	-- is stopped, so we see that line should be refactored
	vim.o.breakindent = true

	-- Saving undo-tree to file, so as program restarts undo-tree with changes
	-- is beeing loaded and can be used farther
	vim.o.undofile = true

	-- Ignore case with searching and other stuff
	vim.o.ignorecase = true

	-- If you press upper-case letters in search or other same stuff,
	-- vim.o.ignorecase will be ignored
	vim.o.smartcase = true

	-- How signcolumn (like git '+'-insertions) will be shown
	vim.o.signcolumn = "yes"

	-- Just dont touch this 2
	vim.o.updatetime = 250
	vim.o.timeoutlen = 300

	-- If splitting screen, new panel will be showned on the right of current
	vim.o.splitright = true

	-- Same as previous but for horizontal splits
	vim.o.splitbelow = true

	-- Disable showing trailing spaces / tabs and other unneeded parts of code
	-- So formaters/linters will do there work
	vim.o.list = false

	-- Cool settings, shows selection insied text and in special bottom window
	-- so you can check, if any other rows in whole file will be processed
	vim.o.inccommand = "split"

	-- I dont prefer using special background color change for showing where
	-- my cursor is, so it is disabled
	vim.o.cursorline = false

	-- Handy setting which sets a range in what our cursor can be located by
	-- erasing vim.o.scrolloff lines from begin & end of file, so if cursor
	-- is moved farther then this range whole buffer view will be moved
	vim.o.scrolloff = 10

	-- Smt about searching, this setting always were here
	vim.o.hlsearch = true

	-- Keeping directory current, with buildin 'Explore' window after second
	-- open
	vim.g.netrw_keepdir = 0

	-- Dont show help banner inside buildin explorer
	vim.g.netrw_banner = 0

	-- Enabling 24-bit RGB colors
	vim.o.termguicolors = true

	-- Cool setting to show/hide some part of code
	--
	-- From https://neovim.io/doc/user/options/#'conceallevel'
	--
	-- 0	Text is shown normally
	--
	-- 1	Each block of concealed text is replaced with one
	-- 		character.  If the syntax item does not have a custom
	-- 		replacement character defined (see :syn-cchar) the
	-- 		character defined in 'listchars' is used.
	-- 		It is highlighted with the "Conceal" highlight group.
	--
	-- 2	Concealed text is completely hidden unless it has a
	-- 		custom replacement character defined (see
	-- 		:syn-cchar).
	--
	-- 3	Concealed text is completely hidden.
	vim.o.conceallevel = 0

	-- Change tabs to spaces
	vim.o.expandtab = true

	-- How many spaces tab costs :)
	vim.o.tabstop = 4

	-- How many spaces to use with autoindent
	-- (0 - same as inside vim.o.tabstop)
	vim.o.shiftwidth = 0

	-- Let spaces behave like tabs
	vim.o.softtabstop = 4

	vim.o.colorcolumn = "80"

	vim.o.packpath = vim.o.packpath

	-- Ask gnome desktop if it is set and what theme (dark || light) it wants
	do
		vim.o.background = "dark"

		local gnome_query = "gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null"
		local handle = io.popen(gnome_query)
		local result = handle and handle:read("*a") or ""

		if handle then
			handle:close()
		end

		result = result:gsub("%s+", "")

		-- Only change to light if gsettings successfully returns the light mode string
		-- (In GNOME/GTK, 'default' usually means light mode)
		if result == "'default'" or result == "'prefer-light'" then
			vim.o.background = "light"
		elseif result == "'prefer-dark'" then
			vim.o.background = "dark"
		end
	end
end
-------------------------------------------------------------------------------
-- Basic mappings
-------------------------------------------------------------------------------
do
	vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

	vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, {
		desc = "Show diagnostic [E]rror messages",
	})

	vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, {
		desc = "Open diagnostic [Q]uickfix list",
	})

	vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

	vim.keymap.set("n", "<Up>", ":resize -2<CR>")
	vim.keymap.set("n", "<Down>", ":resize +2<CR>")
	vim.keymap.set("n", "<Left>", ":vertical resize -2<CR>")
	vim.keymap.set("n", "<Right>", ":vertical resize +2<CR>")

	vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
	vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
	vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
	vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

	vim.api.nvim_create_user_command("Wqa", "wqa", {})
	vim.api.nvim_create_user_command("WQa", "wqa", {})
	vim.api.nvim_create_user_command("WQA", "wqa", {})

	vim.api.nvim_create_user_command("Wa", "wa", {})
	vim.api.nvim_create_user_command("WA", "wa", {})
	-- vim.api.nvim_create_user_command("wA", "wa", {})
end

do
	vim.api.nvim_create_autocmd("TextYankPost", {
		desc = "Highlight when yanking (copying) text",
		group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
		callback = function()
			vim.hl.on_yank()
		end,
	})
end

do
	local function run_build(name, cmd, cwd)
		local result = vim.system(cmd, { cwd = cwd }):wait()
		if result.code ~= 0 then
			local stderr = result.stderr or ""
			local stdout = result.stdout or ""
			local output = stderr ~= "" and stderr or stdout
			if output == "" then
				output = "No output from build command."
			end
			vim.notify(("Build failed for %s:\n%s"):format(name, output), vim.log.levels.ERROR)
		end
	end

	vim.api.nvim_create_autocmd("PackChanged", {
		callback = function(ev)
			local name = ev.data.spec.name
			local kind = ev.data.kind
			if kind ~= "install" and kind ~= "update" then
				return
			end

			if name == "telescope-fzf-native.nvim" and vim.fn.executable("make") == 1 then
				run_build(name, { "make" }, ev.data.path)
				return
			end

			if name == "LuaSnip" then
				if vim.fn.has("win32") ~= 1 and vim.fn.executable("make") == 1 then
					run_build(name, { "make", "install_jsregexp" }, ev.data.path)
				end
				return
			end

			if name == "nvim-treesitter" then
				if not ev.data.active then
					vim.cmd.packadd("nvim-treesitter")
				end
				vim.cmd("TSUpdate")
				return
			end
		end,
	})

	do
		local man = require("plman")

		man.add_plugin({ gh = "NMAC427/guess-indent.nvim" })
		man.add_plugin({ gh = "nvim-tree/nvim-web-devicons" })
		man.add_plugin({ gh = "j-hui/fidget.nvim" })
		man.add_plugin({ gh = "folke/lazydev.nvim" })
		man.add_plugin({ gh = "sainnhe/gruvbox-material" })

		man.add_plugin({ file = "cneogen" })
		man.add_plugin({ file = "cgitsigns" })
		man.add_plugin({ file = "cwhichkey" })
		man.add_plugin({ file = "charpoon" })

		man.add_plugin({ file = "cmini" })
		man.add_plugin({ file = "ctelescope" })
		man.add_plugin({ file = "ctheme" })

		man.add_plugin({ file = "cyazi" })
		man.add_plugin({ file = "clsp" })
		man.add_plugin({ file = "cblinkcmp" })
		man.add_plugin({ file = "cconform" })
		man.add_plugin({ file = "ctreesitter" })
		man.add_plugin({ file = "cdap" })
		man.add_plugin({ file = "cluasnip" })

		man.add_plugin({ file = "cjupynium" })
		man.add_plugin({ file = "cneotree" })
		man.add_plugin({ file = "ccsv" })
		man.add_plugin({ file = "cmolten" })

		man.add_plugin({ file = "cmarkdown" })
		man.add_plugin({ file = "ctmux" })

		man.apply()
	end
end
