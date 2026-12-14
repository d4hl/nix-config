return {
	"folke/noice.nvim",
	dependencies = {
		{
			"rcarriga/nvim-notify",
			opts = { background_colour = "#000000" },
		},
	},
	opts = {
		cmdline = {
			enabled = true
		},
		messages = {
			enabled = true
		}
	}
}
