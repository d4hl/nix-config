-- Local INI server. Use :lua vim.lsp.buf.document_symbol() for the outline.
local function document_symbols(uri)
	local symbols = {}
	local section

	for index, line in ipairs(vim.api.nvim_buf_get_lines(vim.uri_to_bufnr(uri), 0, -1, false)) do
		local name = line:match("^%s*%[([^%]]+)%]")
		local kind = vim.lsp.protocol.SymbolKind.Namespace
		if name then
			section = name
		else
			name = line:match("^%s*([^#;%s:=][^:=]-)%s*[:=]")
			kind = vim.lsp.protocol.SymbolKind.Key
		end

		if name then
			local position = { line = index - 1, character = 0 }
			table.insert(symbols, {
				name = name,
				kind = kind,
				containerName = kind == vim.lsp.protocol.SymbolKind.Key and section or nil,
				location = { uri = uri, range = { start = position, ["end"] = position } },
			})
		end
	end

	return symbols
end

vim.lsp.config("ini_ls", {
	filetypes = { "dosini", "ini" },
	cmd = function(dispatchers)
		local closing = false
		local request_id = 0

		local function terminate()
			if not closing then
				closing = true
				vim.schedule(function() dispatchers.on_exit(0, 0) end)
			end
		end

		return {
			request = function(method, params, callback)
				request_id = request_id + 1
				local id = request_id
				vim.schedule(function()
					if method == "initialize" then
						callback(nil, { capabilities = { documentSymbolProvider = true } })
					elseif method == "textDocument/documentSymbol" then
						callback(nil, document_symbols(params.textDocument.uri))
					elseif method == "shutdown" then
						callback(nil, vim.NIL)
					else
						callback({ code = -32601, message = "Method not found" })
					end
				end)
				return true, id
			end,
			notify = function(method)
				if method == "exit" then
					terminate()
				end
				return true
			end,
			is_closing = function() return closing end,
			terminate = terminate,
		}
	end,
})
vim.lsp.enable("ini_ls")
