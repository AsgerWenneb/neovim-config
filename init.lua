-- Packages
vim.pack.add({
	-- Color scheme
	{ src = "https://github.com/navarasu/onedark.nvim" },

	-- File explorer
	{ src = "https://github.com/stevearc/oil.nvim" },

	-- Default configurations for MANY LSPs
	{ src = "https://github.com/neovim/nvim-lspconfig" },

	-- What is this used for?
	{ src = "https://github.com/L3MON4D3/LuaSnip" },

	-- I think this is syntax highlighting, but do i even use it?
	-- And why main?
	{
		src = "https://github.com/nvim-treesitter/nvim-treesitter",
		version = "main"
	},

	-- Manage installed LSPs and other LSP related stuff
	{ src = "https://github.com/mason-org/mason.nvim" },

	-- Telescope and dependencies
	{ src = "https://github.com/nvim-lua/plenary.nvim" },
	{ src = "https://github.com/nvim-telescope/telescope-fzf-native.nvim" },
	{ src = "https://github.com/nvim-telescope/telescope.nvim" },

	-- Show keybinds
	{ src = "https://github.com/folke/which-key.nvim" },

	-- TODO: Learn how to use these two
	-- { src = "https://github.com/NeogitOrg/neogit" },
	{ src = "https://github.com/sindrets/diffview.nvim" },

	-- Show git diff besides numbers
	{ src = "https://github.com/lewis6991/gitsigns.nvim" },

	-- Status line and lsp progress in status line
	{ src = "https://github.com/nvim-lualine/lualine.nvim" },
	{ src = "https://github.com/linrongbin16/lsp-progress.nvim" },

	-- Better undo history
	-- Do I actually want this?
	{ src = "https://github.com/mbbill/undotree" },
})

vim.cmd([[set mouse=]])
vim.cmd([[set nohlsearch]])
vim.cmd.colorscheme("onedark")
vim.cmd(":hi statusline guibg=NONE")

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.wrap = false
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.smartcase = true
vim.opt.ignorecase = true
vim.opt.swapfile = true
vim.opt.undofile = true
vim.opt.scrolloff = 10

-- prevent the built-in vim.lsp.completion autotrigger from selecting the first item
vim.opt.completeopt = { "menuone", "noselect", "popup" }

vim.g.mapleader = ' '

-- Keymaps
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- vim.keymap.set("x", "<leader>p", "\"_dP", { desc = "[P]aste without yank" })
vim.keymap.set({ "n", "v" }, "<leader>p", "\"+p", { desc = "[p]aste from system clipboard" })
vim.keymap.set({ "n", "v" }, "<leader>y", "\"+y", { desc = "[y]ank to system clipboard" })
vim.keymap.set("i", "<C-c>", "<Esc>")

-- Move between vim panes
vim.keymap.set("n", "<C-h>", "<C-w>h")
vim.keymap.set("n", "<C-j>", "<C-w>j")
vim.keymap.set("n", "<C-k>", "<C-w>k")
vim.keymap.set("n", "<C-l>", "<C-w>l")

vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float, { desc = 'Open floating diagnostic message' })

-- File explorer
vim.keymap.set("n", "<leader>e", "<cmd> Oil <CR>", { desc = "[v] Open file explorer" })

-- Center cursor after page down/up
-- Trying scrolloff option instead
-- vim.keymap.set("n", "<C-d>", "<C-d>")
-- vim.keymap.set("n", "<C-u>", "<C-u>")


require("gitsigns").setup()
-- require("neogit").setup()
require "mason".setup()
require("oil").setup({
	view_options = {
		show_hidden = true
	}
})

-- Setup new status line and add lsp-progress
require("lsp-progress").setup()
require('lualine').setup({
	sections = {
		lualine_c = {
			function()
				return require('lsp-progress').progress()
			end
		}
	}
})
vim.api.nvim_create_augroup("lualine_augroup", { clear = true })
vim.api.nvim_create_autocmd("User", {
	group = "lualine_augroup",
	pattern = "LspProgressStatusUpdated",
	callback = require("lualine").refresh,
})

-- Open typst pdf
vim.api.nvim_create_user_command("OpenPdf", function()
	local filepath = vim.api.nvim_buf_get_name(0)
	if filepath:match("%.typ$") then
		local pdf_path = filepath:gsub("%.typ$", ".pdf")
		vim.system({ "zathura", pdf_path })
	end
end, {})

-- Lsp config setup
local lspconfig = require("lspconfig")
vim.lsp.enable({
	"lua_ls",
	"rust_analyzer",
	"clangd",
	"tinymist",
	"pylsp",
})
lspconfig.tinymist.setup {
	settings = {
		formatterMode = "typstyle",
		exportPdf = "onSave",
		-- Why this line?
		semanticTokens = "disable"
	},
	-- Typst with multiple files can get confused about which file is main
	-- Use this to pin the main file
	on_attach = function(client, bufnr)
		vim.keymap.set("n", "<leader>tp", function()
			client:exec_cmd({
				title = "pin",
				command = "tinymist.pinMain",
				arguments = { vim.api.nvim_buf_get_name(0) },
			}, { bufnr = bufnr })
		end, { desc = "[T]inymist [P]in", noremap = true })

		vim.keymap.set("n", "<leader>tu", function()
			client:exec_cmd({
				title = "unpin",
				command = "tinymist.pinMain",
				arguments = { vim.v.null },
			}, { bufnr = bufnr })
		end, { desc = "[T]inymist [U]npin", noremap = true })
	end,
}
-- Still experimenting with LSP completion
vim.keymap.set('n', '<leader>lf', vim.lsp.buf.format, { desc = "[l]anguage [f]ormat" })
vim.keymap.set("i", "<C-space>", vim.lsp.completion.get, { desc = "trigger autocompletion" })
vim.api.nvim_create_autocmd('LspAttach', {
	group = vim.api.nvim_create_augroup('my.lsp', {}),
	callback = function(args)
		local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
		if client:supports_method('textDocument/implementation') then
			-- Create a keymap for vim.lsp.buf.implementation ...
		end
		if client:supports_method('textDocument/completion') then
			-- Optional: trigger autocompletion on EVERY keypress. May be slow!
			-- local chars = {}; for i = 32, 126 do table.insert(chars, string.char(i)) end
			-- client.server_capabilities.completionProvider.triggerCharacters = chars

			vim.lsp.completion.enable(true, client.id, args.buf, {
				autotrigger = true,
				convert = function(item)
					return { abbr = item.label:gsub("%b()", "") }
				end,
			})
		end
		-- Auto-format ("lint") on save.
		-- Usually not needed if server supports "textDocument/willSaveWaitUntil".
		if not client:supports_method('textDocument/willSaveWaitUntil')
			and client:supports_method('textDocument/formatting') then
			vim.api.nvim_create_autocmd('BufWritePre', {
				group = vim.api.nvim_create_augroup('my.lsp', { clear = false }),
				buffer = args.buf,
				callback = function()
					vim.lsp.buf.format({ bufnr = args.buf, id = client.id, timeout_ms = 1000 })
				end,
			})
		end
	end,
})

-- Snippet stuff for later use
-- require("luasnip").setup({ enable_autosnippets = true })
-- require("luasnip.loaders.from_lua").load({ paths = "~/.config/nvim/snippets/" })
-- local ls = require("luasnip")
-- vim.keymap.set("i","<C-e>", function() ls.expand_or_jump(1) end, { silent = true })


require('telescope').setup()
-- Enable telescope fzf native, if installed
pcall(require('telescope').load_extension, 'fzf')
vim.keymap.set('n', '<leader>sf', require('telescope.builtin').find_files, { desc = '[S]earch [F]iles' })
-- I dont use these keybinds
vim.keymap.set('n', '<leader>sg', require('telescope.builtin').live_grep, { desc = '[S]earch by [G]rep' })
vim.keymap.set('n', '<leader>gf', require('telescope.builtin').git_files, { desc = 'Search [G]it [F]iles' })
-- vim.keymap.set('n', '<leader>sd', require('telescope.builtin').diagnostics, { desc = '[S]earch [D]iagnostics' })

vim.keymap.set('n', '<leader>?', require('telescope.builtin').oldfiles, { desc = '[?] Find recently opened files' })
vim.keymap.set('n', '<leader><space>', require('telescope.builtin').buffers, { desc = '[ ] Find existing buffers' })
vim.keymap.set('n', '<leader>/', function()
	require('telescope.builtin').current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
		winblend = 10,
		previewer = false,
	})
end, { desc = '[/] Fuzzily search in current buffer' })

-- Undotree setup
vim.g.undotree_WindowLayout = 4
vim.keymap.set('n', '<leader>u', vim.cmd.UndotreeToggle, { desc = "[u]ndo tree" })
