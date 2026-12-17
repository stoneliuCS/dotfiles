return {
	"tjdevries/present.nvim",
	ft = "markdown",
	config = function()
		require("present").setup({
			-- setup() replaces present's options with its defaults table, which
			-- has no `syntax`, so it must be restated or parsing slides crashes.
			syntax = {
				comment = "%%",
				stop = "<!%-%-%s*stop%s*%-%->",
			},
			executors = {
				-- Run a ```vim block as Ex commands, capturing :echo output.
				vim = function(block)
					local ok, out = pcall(vim.api.nvim_exec2, block.body, { output = true })
					return vim.split(ok and (out.output or "") or tostring(out), "\n")
				end,
				bash = require("present").create_system_executor("bash"),
			},
		})

		vim.keymap.set("n", "<leader>sp", "<cmd>PresentStart<cr>", { desc = "[S]tart [P]resentation" })
	end,
}
