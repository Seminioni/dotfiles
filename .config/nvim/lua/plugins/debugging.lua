return {
	{
		"rcarriga/nvim-dap-ui",
		dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
		keys = {
			{
				"<leader>k",
				function()
					require("dapui").toggle()
				end,
				desc = "Debug UI toggle",
			},
		},
		opts = {},
	},
	{
		"mfussenegger/nvim-dap",
		keys = {
			{
				"<leader>xc",
				function()
					require("dap").continue()
				end,
				desc = "Debug continue / start",
			},
			{
				"<leader>xn",
				function()
					require("dap").step_over()
				end,
				desc = "Debug step over",
			},
			{
				"<leader>xs",
				function()
					require("dap").step_into()
				end,
				desc = "Debug step into",
			},
			{
				"<leader>xo",
				function()
					require("dap").step_out()
				end,
				desc = "Debug step out",
			},
			{
				"<leader>xb",
				function()
					require("dap").toggle_breakpoint()
				end,
				desc = "Debug toggle breakpoint",
			},
			{
				"<leader>xB",
				function()
					require("dap").set_breakpoint(vim.fn.input("Condition: "))
				end,
				desc = "Debug conditional breakpoint",
			},
			{
				"<leader>xr",
				function()
					require("dap").repl.open()
				end,
				desc = "Debug REPL",
			},
			{
				"<leader>xh",
				function()
					require("dap.ui.widgets").hover()
				end,
				desc = "Debug inspect value",
				mode = { "n", "v" },
			},
		},
		config = function()
			local dap = require("dap")

			dap.adapters.lldb = {
				type = "executable",
				command = "/Library/Developer/CommandLineTools/usr/bin/lldb-dap",
				name = "lldb",
			}

			dap.configurations.zig = {
				{
					name = "Launch zig binary",
					type = "lldb",
					request = "launch",
					program = function()
						return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/zig-out/bin/", "file")
					end,
					cwd = "${workspaceFolder}",
					stopOnEntry = false,
					args = {},
				},
			}
		end,
	},
}
