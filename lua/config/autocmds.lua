local function augroup(name)
  return vim.api.nvim_create_augroup("sabine." .. name, { clear = true })
end
local autocmd = vim.api.nvim_create_autocmd

-- `nvim some/dir` works from that dir, so :w, pickers, grep and sessions are relative to it
if vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
  vim.cmd.cd(vim.fn.fnameescape(vim.fn.argv(0)))
end

autocmd("TextYankPost", {
  group = augroup("yank"),
  callback = function()
    vim.hl.on_yank({ higroup = "IncSearch", timeout = 180 })
  end,
})

autocmd("BufReadPost", {
  group = augroup("last_position"),
  desc = "Reopen files where you left off",
  callback = function(ev)
    if vim.bo[ev.buf].filetype == "gitcommit" or vim.b[ev.buf].last_position_done then
      return
    end
    vim.b[ev.buf].last_position_done = true
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

autocmd("VimResized", {
  group = augroup("resize"),
  command = "tabdo wincmd =",
})

autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = { "help", "qf", "man", "checkhealth", "lspinfo", "notify", "nvim-pack", "grug-far", "startuptime" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true, desc = "Close" })
  end,
})

autocmd("FileType", {
  group = augroup("prose"),
  pattern = { "markdown", "gitcommit", "text" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- Each language's own convention. .editorconfig files still win.
local indent = {
  [2] = {
    "lua", "javascript", "javascriptreact", "typescript", "typescriptreact", "vue", "svelte",
    "json", "jsonc", "html", "css", "scss", "yaml", "terraform", "hcl", "markdown",
    "sh", "bash", "zsh", "nix", "toml",
  },
  tabs = { "go", "gomod", "make" },
}

autocmd("FileType", {
  group = augroup("indent"),
  pattern = indent[2],
  callback = function()
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
    vim.opt_local.expandtab = true
  end,
})

autocmd("FileType", {
  group = augroup("indent_tabs"),
  pattern = indent.tabs,
  callback = function()
    vim.opt_local.expandtab = false
    vim.opt_local.shiftwidth = 0
    vim.opt_local.tabstop = 4
  end,
})

autocmd("BufWritePre", {
  group = augroup("mkdir"),
  desc = "Create missing parent directories on save",
  callback = function(ev)
    if ev.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(ev.match) or ev.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})
