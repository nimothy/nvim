-- Only APIs from old Neovim releases may be used before this check
if vim.fn.has("nvim-0.12") == 0 then
  local version = vim.fn.execute("version"):match("NVIM v[%w%.%-]+") or "an older Neovim"
  vim.api.nvim_echo({
    { "This config needs Neovim 0.12 or newer, and this is " .. version .. ".\n", "ErrorMsg" },
    { "See \"Quick setup\" in the README for how to install a current Neovim.", "WarningMsg" },
  }, true, {})
  return
end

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
require("config.tabline")
require("config.agent")
