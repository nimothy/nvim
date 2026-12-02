require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

-- gs prefix leaves `s` free for flash
require("mini.surround").setup({
  mappings = {
    add = "gsa",
    delete = "gsd",
    find = "gsf",
    find_left = "gsF",
    highlight = "gsh",
    replace = "gsr",
    update_n_lines = "gsn",
  },
})

require("mini.pairs").setup({
  modes = { insert = true, command = true, terminal = false },
  skip_next = [=[[%w%%%'%[%"%.%`%$]]=],
  skip_ts = { "string" },
  skip_unbalanced = true,
  markdown = true,
})

require("flash").setup({
  modes = { search = { enabled = false } },
})

require("grug-far").setup({ headerMaxWidth = 80 })

require("trouble").setup({
  focus = true,
  modes = {
    symbols = { win = { position = "right", size = 0.3 } },
  },
})
