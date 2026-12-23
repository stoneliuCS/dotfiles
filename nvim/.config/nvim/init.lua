-- Load Lazy Configuration File
require("config.lazy")

-- Load the theme
vim.cmd([[colorscheme kanagawa]])

-- Load filetype detection for extensions Neovim doesn't recognize out of the box
require("config.filetype")

-- Load the lsps
vim.lsp.config("luals", require("config.lsp.luals"))
vim.lsp.config("texlab", require("config.lsp.texlab"))
vim.lsp.config("pyright", require("config.lsp.pyright"))
vim.lsp.config("vtsls", require("config.lsp.vtsls"))
vim.lsp.config("dockerls", require("config.lsp.dockerls"))
vim.lsp.config("yamlls", require("config.lsp.yamlls"))
vim.lsp.config("gopls", require("config.lsp.gopls"))
vim.lsp.config("rust-analyzer", require("config.lsp.rust-analyzer"))
vim.lsp.config("tinymist", require("config.lsp.tinymist"))
vim.lsp.config("templ", require("config.lsp.templ"))
vim.lsp.config("tailwindcss", require("config.lsp.tailwindcss"))
vim.lsp.config("clangd", require("config.lsp.clangd"))
vim.lsp.config("apex_ls", require("config.lsp.apex_ls"))
vim.lsp.config("agentscript_ls", require("config.lsp.agentscript_ls"))
vim.lsp.config("soql_ls", require("config.lsp.soql_ls"))
vim.lsp.config("lemminx", require("config.lsp.lemminx"))
vim.lsp.config("jsonls", require("config.lsp.jsonls"))
vim.lsp.config("swift", require("config.lsp.swift"))

-- Enable LSPs
vim.lsp.enable({
	"luals",
	"texlab",
	"pyright",
	"dockerls",
	"yamlls",
	"gopls",
	"rust-analyzer",
	"tinymist",
	"templ",
	"vtsls",
	"tailwindcss",
	"clangd",
	"apex_ls",
	"agentscript_ls",
	"soql_ls",
	"lemminx",
	"jsonls",
  "swift"
})
