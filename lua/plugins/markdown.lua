require("render-markdown").setup({
  file_types = { "markdown" },
  completions = { blink = { enabled = true } },
  heading = {
    icons = { "\u{f0ca1} ", "\u{f0ca3} ", "\u{f0ca5} ", "\u{f0ca7} ", "\u{f0ca9} ", "\u{f0cab} " },
    width = "block",
    left_pad = 1,
    right_pad = 2,
  },
  code = { width = "block", left_pad = 1, right_pad = 2, border = "thin" },
  checkbox = { checked = { icon = "\u{f0132} " }, unchecked = { icon = "\u{f0131} " } },
})

Snacks.toggle({
  name = "Render markdown",
  get = function() return require("render-markdown.state").enabled end,
  set = function(on) require("render-markdown").set(on) end,
}):map("<leader>um")
