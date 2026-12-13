return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	init = function()
		-- Inside tmux, snacks' XTVERSION query is answered by tmux itself, so
		-- Kitty is never detected. Force it when we're actually in Kitty.
		if vim.env.KITTY_WINDOW_ID then
			vim.env.SNACKS_KITTY = "1"
		end
	end,
	opts = {
		image = { enabled = true },
	},
	config = function(_, opts)
		-- snacks sends an XTVERSION query (ESC[>q) to detect the terminal and
		-- waits for the reply. Inside tmux (escape-time 10ms) a late or split
		-- reply gets read as Alt-P plus typed text, which is the stray
		-- ">|kitty(0.49.0)" that shows up in the picker prompt. The SNACKS_KITTY
		-- override above is applied after that query is sent, so pre-seed the
		-- detection result to skip the query entirely.
		if vim.env.KITTY_WINDOW_ID then
			require("snacks.image.terminal")._terminal = { terminal = "kitty", version = "unknown" }
		end
		require("snacks").setup(opts)
	end,
}
