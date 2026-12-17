vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.loaded_nvim_dir_plugin = 1
vim.g.loaded_netrw_plugin = 1

local gh = function(url)
	return "https://github.com/" .. url
end

local cb = function(url)
	return "https://codeberg.org/" .. url
end

local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup
local map = vim.keymap.set

local opt = vim.opt

if vim.fn.executable("rg") == 1 then
	opt.grepprg = "rg --vimgrep --smart-case"
	opt.grepformat = "%f:%l:%c:%m"
end

vim.pack.add({
	{ src = cb("andyg/leap.nvim") },
	{ src = gh("nvim-mini/mini.nvim") },
	{ src = gh("mason-org/mason.nvim") },
	{ src = gh("mfussenegger/nvim-lint") },
	{ src = gh("stevearc/oil.nvim") },
	{ src = gh("stevearc/conform.nvim") },
	{ src = gh("romus204/tree-sitter-manager.nvim") },
})

----- options -----
vim.o.winborder = "none"
vim.o.pumborder = "none"
vim.o.complete = ".,w,b,o,u,t"
vim.o.completeopt = "fuzzy,menuone,noselect"
vim.o.wildmode = "longest:full,full"
vim.o.wildoptions = "fuzzy,pum,tagfile"

opt.encoding = "utf-8"
opt.matchpairs = { "(:)", "{:}", "[:]", "<:>" }

local indent = 4

opt.autoindent = true
opt.expandtab = false
opt.shiftwidth = indent
opt.smartindent = true
opt.tabstop = indent
opt.swapfile = false

opt.foldlevelstart = 99
opt.foldmethod = "syntax"

opt.number = true
opt.relativenumber = true

opt.cursorline = true
opt.termguicolors = true
opt.guicursor = "a:block"
opt.showmode = false
opt.hlsearch = false
opt.colorcolumn = "80,100"

opt.scrolloff = 8
opt.shadafile = "NONE"
opt.wrap = true

opt.history = 100
opt.redrawtime = 1500
opt.timeoutlen = 300
opt.ttimeoutlen = 10
opt.updatetime = 100

vim.cmd([[filetype plugin indent on]])

local function togglequickfix()
	local is_open = false
	for _, win in ipairs(vim.fn.getwininfo()) do
		if win.quickfix == 1 then
			is_open = true
			break
		end
	end

	if is_open then
		vim.cmd("cclose")
	else
		vim.cmd("copen")
	end
end

map("n", ";", ":")

map("n", "<leader>w", "<cmd>w<CR>", { desc = "save current buffer." })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "[q]uit." })

map("n", "<leader>h", "<C-w>h", { desc = "switch window left." })
map("n", "<leader>l", "<C-w>l", { desc = "switch window right." })
map("n", "<leader>k", "<C-w>k", { desc = "switch window up." })
map("n", "<leader>j", "<C-w>j", { desc = "switch window down." })

map("n", "<leader>qf", togglequickfix, { desc = "Open [q]uick[f]ix list." })

map({ "n", "i", "v" }, "<Up>", "<nop>")
map({ "n", "i", "v" }, "<Down>", "<nop>")
map({ "n", "i", "v" }, "<Left>", "<nop>")
map({ "n", "i", "v" }, "<Right>", "<nop>")

map("n", "<leader>ph", function()
	require("mini.pick").builtin.help()
end, { desc = "[p]ick [h]elp menu entries (mini.nvim)" })

map("n", "<leader>pg", function()
	require("mini.pick").builtin.grep_live()
end, { desc = "[p]ick [g]rep (mini.nvim)" })

map({ "n", "x" }, "<leader>gc", "<cmd>lua MiniGit.show_at_cursor()<CR>", { desc = "[g]it show at [c]ursor" })

map("n", "<leader>f", function()
	require("oil").toggle_float(nil, { vertical = true }, nil)
end, { desc = "Open oil.nvim in floating buffer. " })

map({ "n", "x", "o" }, "s", "<Plug>(leap)")
map("n", "S", "<Plug>(leap-from-window)")
map({ "x", "o" }, "x", "<Plug>(leap-next-to)")

-- Visit (jump - operate - jump back)
map({ "n", "x", "o" }, "gs", "<Plug>(leap-visit)", { desc = "(leap.nvim) visit" })

map({ "x", "o" }, "ar", "<Plug>(leap-visit-text-object)")
map({ "x", "o" }, "ir", "<Plug>(leap-visit-inner-text-object)")

map("o", "rr", function() -- "visit line" shortcut
	return (vim.v.count == 0 and "1" or "") .. "<Plug>(leap-visit)"
end, { expr = true })

autocmd("User", { -- automatic paste on return
	pattern = "VisitDone",
	group = augroup("Visit", {}),
	callback = function(event)
		if event.data.register:match('["*+]') and (event.data.mode:match("^[vV\22]") or (vim.v.operator == "y")) then
			vim.cmd("normal! p")
		end
	end,
})

-- Treeselect
map({ "x", "o" }, "an", function()
	require("leap.treesitter").select({
		opts = require("leap.user").with_traversal_keys("n", "N"),
	})
end)

-- taken from Neovim github issue #35303
local function pack_clean()
	local active_plugins = {}
	local unused_plugins = {}

	for _, plugin in ipairs(vim.pack.get()) do
		active_plugins[plugin.spec.name] = plugin.active
	end

	for _, plugin in ipairs(vim.pack.get()) do
		if not active_plugins[plugin.spec.name] then
			table.insert(unused_plugins, plugin.spec.name)
		end
	end

	if #unused_plugins == 0 then
		print("No unused plugins.")
		return
	end

	local choice = vim.fn.confirm("Remove unused plugins?", "&Yes\n&No", 2)
	if choice == 1 then
		vim.pack.del(unused_plugins)
	end
end

map("n", "<leader>pc", pack_clean)

autocmd("User", { -- automatic paste on return
	pattern = "VisitDone",
	group = augroup("Visit", {}),
	callback = function(event)
		if event.data.register:match('["*+]') and (event.data.mode:match("^[vV\22]") or (vim.v.operator == "y")) then
			vim.cmd("normal! p")
		end
	end,
})

require("dnblip").setup()

function _G.mywinbar()
	local filename = vim.fn.expand("%:~:.")
	local modified = " %m"
	if filename == "" then
		filename = "[no name]"
	end
	return filename .. modified .. "%="
end

autocmd("User", {
	pattern = "MiniGitUpdated",
	group = augroup("my.statusline.git", { clear = true }),
	command = "redrawstatus",
})

opt.winbar = "%{%v:lua.mywinbar()%}"

-- Highlight yanked text
autocmd("TextYankPost", {
	pattern = "*",
	group = augroup("my.yankhiglight", { clear = true }),
	callback = function()
		vim.hl.hl_op({ higroup = "Visual" })
	end,
})

vim.lsp.enable({
	"clangd",
	"gofmt",
	"gopls",
	"lua_ls",
	"superhtml",
})

-- TODO: Find a better way to implement this, or replace everything with tags and a linter..
autocmd("LspAttach", {
	group = augroup("my.lsp", { clear = true }),
	callback = function(ev)
		local opts = { buffer = ev.buf, silent = true }
		local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
		-- Keymaps for things to do with the LSP server
		if client:supports_method("textDocument/definition") then
			map("n", "gd", vim.lsp.buf.definition, opts)
		end

		if client:supports_method("textDocument/declaration") then
			map("n", "gD", vim.lsp.buf.declaration, opts)
		end

		if client:supports_method("textDocument/implementation") then
			map("n", "gi", vim.lsp.buf.implementation, opts)
		end

		if client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end

		if client:supports_method("textDocument/references") then
			map("n", "gr", vim.lsp.buf.references, opts)
		end

		if client:supports_method("textDocument/typeDefinition") then
			map("n", "gy", vim.lsp.buf.type_definition, opts)
		end

		vim.keymap.set("n", "K", function()
			local max_width = math.max(20, math.floor(vim.api.nvim_win_get_width(0) * 0.5))
			vim.lsp.buf.hover({ max_width = max_width })
		end, opts)
		map("n", "<leader>th", function()
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
		end, { desc = "[t]oggle inlay [h]ints" })
	end,
})

-- Thanks to u/SergioVim in the r/neovim August monthly dotfile review thread..
autocmd("BufReadPost", {
	group = augroup("my.cursor", { clear = true }),
	desc = "Restore cursor position when opening a file",
	callback = function(event)
		local exclude = { "gitcommit", "COMMIT_EDITMSG" }
		local ft = vim.bo[event.buf].filetype

		if vim.tbl_contains(exclude, ft) or vim.b[event.buf].lazy_user_have_location then
			return
		end

		vim.b[event.buf].lazy_user_have_location = true
		local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
		local lcount = vim.api.nvim_buf_line_count(event.buf)

		if mark[1] > 0 and mark[1] <= lcount then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

autocmd("BufWritePre", {
	callback = function(args)
		if args.match:match("^%w%w+://") then
			return
		end
		local dir = vim.fn.fnamemodify(args.file, ":p:h")
		if vim.fn.isdirectory(dir) == 0 then
			vim.fn.mkdir(dir, "p")
		end

		require("mini.trailspace").trim()
	end,
})

autocmd("BufWritePost", {
	callback = function()
		require("lint").try_lint()
		vim.diagnostic.setqflist({ open = false })
	end,
})

autocmd("CursorHold", {
	group = augroup("my.diagnostic.clear", { clear = true }),
	callback = function()
		local line = vim.api.nvim_win_get_cursor(0)[1] - 1
		local diagnostics = vim.diagnostic.get(0, { lnum = line })

		if #diagnostics > 0 then
			table.sort(diagnostics, function(a, b)
				return a.severity < b.severity
			end)

			local top_diag = diagnostics[1]
			local msg = top_diag.message:gsub("\n", " ")

			vim.api.nvim_echo({ { msg, "WarningMsg" } }, false, {})
		end
	end,
})

autocmd("FileType", {
	pattern = { "go", "make", "dosbatch", "ps1", "sh" },
	callback = function()
		vim.opt_local.tabstop = 8
		vim.opt_local.shiftwidth = 8
		vim.opt_local.expandtab = true
		vim.opt_local.cindent = true
	end,
})

autocmd("FileType", {
	pattern = { "c", "cpp" },
	callback = function()
		vim.opt_local.tabstop = 2
		vim.opt_local.shiftwidth = 2
		vim.opt_local.expandtab = true
		vim.opt_local.cindent = true
		vim.opt_local.matchpairs = { "(:)", "{:}", "[:]", "<:>", "=:;" }
	end,
})

autocmd("FileType", {
	group = augroup("my.treesitter", { clear = true }),
	pattern = "*",
	callback = function(event)
		local lang = vim.treesitter.language.get_lang(vim.bo.filetype) or vim.bo.filetype
		if pcall(vim.treesitter.add, lang) then
			vim.treesitter.start(event.buf, lang)
		end
	end,
})

local delete_qf_line = function()
	local qf = vim.fn.getqflist()

	table.remove(qf, vim.fn.line("."))

	vim.fn.setqflist(qf, "r")

	vim.cmd("copen")

	local total_lines = #qf
	local target_line = math.min(vim.fn.line("."), total_lines)
	if target_line > 0 then
		vim.api.nvim_win_set_cursor(0, { target_line, 0 })
	end
end

autocmd("FileType", {
	pattern = "qf",
	callback = function()
		map("n", "dd", delete_qf_line, { buffer = true, silent = true })
	end,
})

autocmd({ "FileType", "BufWinEnter" }, {
	pattern = "*",
	callback = function(args)
		local is_valid = vim.api.nvim_buf_is_valid(args.buf)
		if not is_valid then
			return
		else
			local alert_pattern = [[\v<(TODO|BUG|HACK|FIXME|XXX|NOTE):?]]
			vim.fn.matchadd("Todo", alert_pattern, 10, -1, { window = 0 })
		end
	end,
})

vim.cmd("colorscheme falcon")

-- end of my config!
