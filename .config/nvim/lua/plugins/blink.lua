return {
	"saghen/blink.cmp",
	version = "1.x",
	event = "VeryLazy",
	dependencies = {
		{
			"L3MON4D3/LuaSnip",
			version = "v2.*",
			build = "make install_jsregexp",
			dependencies = { "rafamadriz/friendly-snippets" },
			config = function()
				require("luasnip.loaders.from_vscode").lazy_load()
				require("luasnip.loaders.from_vscode").lazy_load({
					paths = { vim.fn.stdpath("config") .. "/snippets" },
				})
			end,
		},
	},

	opts = {
		-- highlight = {
		-- 	-- sets the fallback highlight groups to nvim-cmp's highlight groups
		-- 	-- useful for when your theme doesn't support blink.cmp
		-- 	-- will be removed in a future release, assuming themes add support
		-- 	use_nvim_cmp_as_default = true,
		-- },
		-- set to 'mono' for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
		-- adjusts spacing to ensure icons are aligned

		keymap = { preset = "super-tab" },
		appearance = {
			nerd_font_variant = "normal",
			use_nvim_cmp_as_default = true,
		},
		-- keymap = { preset = 'default' },
		-- keymap = {
		-- 	accept = '<C-y>',
		-- }

		snippets = { preset = "luasnip" },

		completion = {
			documentation = { auto_show = true, auto_show_delay_ms = 200, window = { border = "single" } },
		},

		signature = { enabled = true },

		sources = {
			default = { "lsp", "path", "snippets", "buffer", "lazydev" },
			providers = {
				snippets = {
					score_offset = 10,
					should_show_items = function(ctx)
						return ctx.trigger.initial_kind ~= "trigger_character"
					end,
				},
				lazydev = {
					name = "LazyDev",
					module = "lazydev.integrations.blink",
					score_offset = 100,
				},
			},
		},

		fuzzy = { implementation = "prefer_rust_with_warning" },
		-- fuzzy = {
		-- 	prebuilt_binaries = {
		-- 		force_version = "v0.7.3",
		-- 	},
		-- },

		-- experimental auto-brackets support
		-- accept = { auto_brackets = { enabled = true } }
	},
}
