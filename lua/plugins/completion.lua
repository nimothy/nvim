require("blink.cmp").setup({
  keymap = {
    preset = "super-tab",
    ["<CR>"] = { "accept", "fallback" },
  },
  appearance = { nerd_font_variant = "mono" },
  completion = {
    list = { selection = { preselect = false, auto_insert = false } },
    menu = {
      border = "rounded",
      draw = {
        treesitter = { "lsp" },
        columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "source_name" } },
      },
    },
    documentation = { auto_show = true, auto_show_delay_ms = 200, window = { border = "rounded" } },
    ghost_text = { enabled = true },
  },
  signature = { enabled = true, window = { border = "rounded" } },
  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
  },
  cmdline = { enabled = true, completion = { menu = { auto_show = true } } },
  fuzzy = { implementation = "prefer_rust_with_warning" },
})
