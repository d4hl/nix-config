local default_opts = { noremap = true, silent = true, desc = "..." }

local function update_table(from, to)
	local result = vim.deepcopy(from or nil)

	for k, v in pairs(to) do
		result[k] = v
	end

	return result
end

local function map_cmd(mode, binding, command, opts)
	if opts then
		opts = update_table(default_opts, opts)
	else
		opts = default_opts
	end

	if type(command) == "string" then
		command = { command }
	end

	local cmd_str = ""
	for _, cmd in ipairs(command) do
		cmd_str = cmd_str .. "<cmd>" .. cmd .. "<CR>"
	end

	vim.keymap.set(mode, binding, cmd_str, opts)
end

local function map_action(mode, binding, action, opts)
	if opts then
		opts = update_table(default_opts, opts)
	else
		opts = default_opts
	end

	vim.keymap.set(mode, binding, action, opts)
end

local function map(mode, binding, func, args, opts)
	if opts then
		opts = update_table(default_opts, opts)
	else
		opts = default_opts
	end

	if args then
		vim.keymap.set(mode, binding, function() func(args) end, opts)
	else
		vim.keymap.set(mode, binding, func, opts)
	end
end


map_cmd("n", "-", "Oil", { desc = "go to file directory" })
map_action("n", "<C-a>", "ggVG", { desc = "select all"})
map_action("i", "<M-Space>", "<Nop>", { desc = "Ignore Alt+Space in insert mode" })

map_action({ "n", "v" }, "<leader>y", "\"+y", { desc = "yoink to clipboard" })
map_action({ "n", "v" }, "<leader>d", "\"+d", { desc = "delete to clipboard" })

-- Lazy
map_cmd("n", "<leader>L", "Lazy", { desc = "Lazy" })

-- LSP
map({ "n", "v" }, "<leader>cf", vim.lsp.buf.format, nil, { desc = "LSP code format" })
map("n", "<leader>cr", vim.lsp.buf.rename, nil, { desc = "LSP code rename" })
map("n", "<leader>ca", vim.lsp.buf.code_action, nil, { desc = "LSP code actions" })
map("n", "<leader>cd", vim.diagnostic.open_float, nil, { desc = "LSP code diagnostics" })
map("n", "gd", vim.lsp.buf.definition, nil, { desc = "LSP definition" })
map("n", "gr", vim.lsp.buf.references, nil, { desc = "LSP references" })
map("n", "gD", vim.lsp.buf.declaration, nil, { desc = "LSP declaration" })
map("n", "gI", vim.lsp.buf.implementation, nil, { desc = "LSP implementation" })
map("n", "<leader>ci", vim.lsp.buf.incoming_calls, nil, { desc = "LSP incoming function calls" })
map("n", "<leader>co", vim.lsp.buf.outgoing_calls, nil, { desc = "LSP outgoing function calls" })
map("n", "<leader>ct", vim.lsp.buf.type_definition, nil, { desc = "LSP type defenition" })
map("n", "<leader>ch", vim.lsp.buf.typehierarchy, nil, { desc = "LSP type hierarchy" })

-- GIT
map_cmd("n", "<leader>gb", "Gitsigns blame_line", { desc = "GS blame line" })
map_cmd("n", "<leader>gB", "Gitsigns blame", { desc = "GS blame file"})
map_cmd("n", "<leader>gd", "Gitsigns diffthis", { desc = "GS diff this" })
map_cmd("n", "<leader>gr", "Gitsigns reset_hunk", { desc = "reset hunk to staged" })
map_cmd("n", "<leader>gR", "Gitsigns reset_buffer", { desc = "reset file to staged" })
map_cmd("n", "<leader>gi", "Gitsigns reset_buffer_index", { desc = "unstage file" })
map_cmd("n", "<leader>gs", "Gitsigns stage_hunk", { desc = "stage hunk" })
map_cmd("n", "<leader>gS", "Gitsigns stage_buffer", { desc = "stage file" })
map_cmd("n", "<leader>gp", "Gitsigns preview_hunk_inline", { desc = "show hunk diff preview" })

map_cmd("n", "]h", "Gitsigns next_hunk", { desc = "next change hunk" })
map_cmd("n", "[h", "Gitsigns prev_hunk", { desc = "prev change hunk" })
map_cmd({ "x", "o" }, "ih", "Gitsigns select_hunk", { desc = "inner git hunk" })

-- Telescope
local telescope = require("telescope.builtin")
local opts = require("telescope.themes").get_ivy({})
map("n", "<leader>fb", telescope.buffers, opts, { desc = "buffers" })
map("n", "<leader>ff", telescope.find_files, opts, { desc = "find files" })
map("n", "<leader>fl", telescope.live_grep, opts, { desc = "live grep" })
map("n", "<leader>fh", telescope.help_tags, opts, { desc = "live grep" })
map("n", "<leader>fs", telescope.colorscheme, opts, { desc = "file versions" })
map("n", "<leader>fv", telescope.git_bcommits, opts, { desc = "file versions" })
map("n", "<leader>fB", telescope.git_branches, opts, { desc = "branches" })
map("n", "<leader>fc", telescope.git_commits, opts, { desc = "commits" })

-- quickfix / loclist
map_cmd("n", "<leader>qo", "copen", { desc = "qflist close" })
map_cmd("n", "<leader>lo", "lopen", { desc = "loclist close" })
map_cmd("n", "<leader>qc", "cclose", { desc = "qflist close" })
map_cmd("n", "<leader>lc", "lclose", { desc = "loclist close" })
map("n", "<leader>qd", vim.diagnostic.setqflist, nil, { desc = "qflist diagnostics" })
map("n", "<leader>ld", vim.diagnostic.setloclist, nil, { desc = "loclist diagnostics" })
map_cmd("n", "<leader>qg", "Gitsigns setqflist", { desc = "qflist git hunks" })
map_cmd("n", "<leader>lg", "Gitsigns setloclist", { desc = "loclist git hunks" })
