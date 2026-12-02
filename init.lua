vim.g.start_time = vim.uv.hrtime()
vim.loader.enable()

require("config.options")
require("config.clipboard")
require("config.pack")

vim.cmd.colorscheme("sabine")

require("plugins.snacks")
require("plugins.editor")
require("plugins.treesitter")
require("plugins.git")
require("plugins.lsp")
require("plugins.completion")
require("plugins.format")
require("plugins.whichkey")
require("plugins.session")
require("plugins.markdown")

require("config.keymaps")
require("config.autocmds")
require("config.statusline")
require("config.agent")
