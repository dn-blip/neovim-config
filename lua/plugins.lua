---@diagnostic disable undefined-global
local M = {}
local setup_mason = function()
	local ensure_installed = {
		"stylua",
		"selene",
		"clangd",
		"lua-language-server",
		"ruff",
		"superhtml",
		"csskit",
	}

	require("mason").setup()

	local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
	vim.env.PATH = mason_bin .. ":" .. vim.env.PATH

	local check_installed_tools = function(tools)
		-- update registry
		local registry = require("mason-registry")
		registry.update(function(success, err)
			if not success then
				vim.notify("Failed to update Mason registry: " .. tostring(err), vim.log.levels.WARN)
				return
			end
			for _, tool in ipairs(tools) do
				local package = registry.get_package(tool)
				if not package:is_installed() then
					package:install()
				else
					print(string.format("Package %s already installed!", tool))
				end
			end
		end)
	end

	vim.schedule(function()
		check_installed_tools(ensure_installed)
	end)
end

local setup_oil = function()
	require("oil").setup({
		default_file_explorer = true,
		delete_to_trash = true,
		watch_for_changes = true,
		columns = {
			"icons",
			"permissions",
			"size",
			"mtime",
		},
		keymaps = {
			["g?"] = { "actions.show_help", mode = "n" },
			["h"] = { "actions.parent", mode = "n" },
			["l"] = function()
				local entry = require("oil").get_cursor_entry()
				if entry and entry.type ~= "directory" then
					return
				else
					require("oil").select()
				end
			end,
			["<Tab>"] = "actions.preview",
			["<CR>"] = "actions.select",
			["q"] = "actions.close",
			["<C-c>"] = "actions.close",
		},
	})
end

local setup_codetools = function()
	vim.diagnostic.config({
		underline = true,
		virtual_text = false,
		severity_sort = true,
		update_in_insert = true,

		signs = {
			text = {
				[vim.diagnostic.severity.ERROR] = "E",
				[vim.diagnostic.severity.WARN] = "W",
				[vim.diagnostic.severity.INFO] = "I",
				[vim.diagnostic.severity.HINT] = "H",
			},
			numhl = {
				[vim.diagnostic.severity.ERROR] = "ErrorMsg",
				[vim.diagnostic.severity.WARN] = "WarningMsg",
			},
		},
	})

	require("lint").linters_by_ft = {
		lua = { "selene" },
		python = { "ruff" },
		c = { "cppcheck" },
		cpp = { "cppcheck" },
	}

	require("conform").setup({
		formatters_by_ft = {
			lua = { "stylua" },
			cpp = { "clang-format" },
			css = { "csskit" },
			go = { "gofmt" },
			python = { "ruff" },
		},

		formatters = {
			csskit = {
				command = "csskit",
				args = { "fmt", "-" },
				stdin = true,
			},
		},

		format_on_save = {
			timeout_ms = 500,
			lsp_format = "fallback",
		},
	})
end

local setup_mini = function()
	require("mini.animate").setup()
	require("mini.bracketed").setup({
		treesitter = { suffix = "", options = {} },
	})

	require("mini.diff").setup()
	require("mini.git").setup()

	require("mini.icons").setup({ style = "ascii" })
	require("mini.indentscope").setup()

	require("mini.move").setup()
	require("mini.notify").setup()
	require("mini.pick").setup()
	require("mini.pairs").setup()

	require("mini.statusline").setup({ use_icons = false })
	require("mini.trailspace").setup()

	local miniclue = require("mini.clue")

	miniclue.setup({
		triggers = {
			-- Leader triggers
			{ mode = { "n", "x" }, keys = "<Leader>" },

			-- `[` and `]` keys
			{ mode = "n", keys = "[" },
			{ mode = "n", keys = "]" },

			-- Built-in completion
			{ mode = "i", keys = "<C-x>" },

			-- `g` key
			{ mode = { "n", "x" }, keys = "g" },

			-- Marks
			{ mode = { "n", "x" }, keys = "'" },
			{ mode = { "n", "x" }, keys = "`" },

			-- Registers
			{ mode = { "n", "x" }, keys = '"' },
			{ mode = { "i", "c" }, keys = "<C-r>" },

			-- Window commands
			{ mode = "n", keys = "<C-w>" },

			-- `z` key
			{ mode = { "n", "x" }, keys = "z" },
		},
		clues = {
			-- Enhance this by adding descriptions for <Leader> mapping groups
			miniclue.gen_clues.square_brackets(),
			miniclue.gen_clues.builtin_completion(),
			miniclue.gen_clues.g(),
			miniclue.gen_clues.marks(),
			miniclue.gen_clues.registers(),
			miniclue.gen_clues.windows(),
			miniclue.gen_clues.z(),
		},
	})
end

local setup_treesitter = function()
	require("tree-sitter-manager").setup({
		auto_install = true,
		--    Use built-in Neovim treesitter parsers
		noauto_install = {
			"c",
			"lua",
			"markdown",
			"markdown_inline",
			"query",
			"vim",
			"vimdoc",
		},

		highlight = { "lua", "c", "cpp", "python", "html", "css", "zig", "go" },
	})
end

local setup = function()
	setup_mason()
	setup_oil()
	setup_codetools()
	setup_mini()
	setup_treesitter()
end

M.setup = setup

return M
