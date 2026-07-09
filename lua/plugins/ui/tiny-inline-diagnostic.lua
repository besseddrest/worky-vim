return {
	"rachartier/tiny-inline-diagnostic.nvim",
	event = "VeryLazy", -- Or `LspAttach`
	priority = 1000, -- needs to be loaded in first
	config = function()
		require("tiny-inline-diagnostic").setup({
			preset = "powerline",
			-- editor runs transparent (see chadrc M.base46.transparency); tell the
			-- plugin so it doesn't paint an opaque background box over the code.
			transparent_bg = true,
			blend = { factor = 0.15 },
			options = {
				-- wrap long diagnostics (ts_ls errors get very long) instead of
				-- forcing one giant line.
				overflow = { mode = "wrap" },
				-- only the diagnostic under the cursor, not every diagnostic on the
				-- line -- keeps the inline box small. Set true to see them all.
				show_all_diags_on_cursorline = false,
			},
		})
		vim.diagnostic.config({ virtual_text = false })
	end,
}
