local wk = require("which-key")

wk.setup({
  preset = "helix",
  delay = 250,
  win = { border = "rounded" },
})

wk.add({
  { "<leader>a", group = "agent", icon = { icon = "\u{f06a9} ", hl = "SabineTeal" } },
  { "<leader>b", group = "buffer" },
  { "<leader>c", group = "code" },
  { "<leader>f", group = "file" },
  { "<leader>g", group = "git" },
  { "<leader>gh", group = "hunks" },
  { "<leader>q", group = "quit" },
  { "<leader>s", group = "search" },
  { "<leader>u", group = "ui" },
  { "<leader>w", proxy = "<c-w>", group = "windows" },
  { "<leader>x", group = "diagnostics" },
  { "gs", group = "surround" },
  { "[", group = "prev" },
  { "]", group = "next" },
  { "g", group = "goto" },
})
