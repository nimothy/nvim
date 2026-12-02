local map = vim.keymap.set

-- 0.12 ships gr* LSP maps; `gr` below is references, so clear them to avoid the wait
for _, lhs in ipairs({ "grn", "grr", "gri", "grt", "grx" }) do
  pcall(vim.keymap.del, "n", lhs)
end
pcall(vim.keymap.del, { "n", "x" }, "gra")

-- basics
map("n", "<Esc>", "<cmd>nohlsearch<CR><Esc>")
map({ "n", "i", "x", "s" }, "<C-s>", "<cmd>w<CR><Esc>", { desc = "Save" })
map("n", "<leader>qq", "<cmd>qa<CR>", { desc = "Quit all" })
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
map("x", "<", "<gv")
map("x", ">", ">gv")
map("n", "<A-j>", "<cmd>m .+1<CR>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<CR>==", { desc = "Move line up" })
map("x", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move selection down", silent = true })
map("x", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Move selection up", silent = true })

-- system clipboard, on demand
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to clipboard" })
map("n", "<leader>Y", '"+y$', { desc = "Yank to clipboard (eol)" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste from clipboard" })
map({ "n", "x" }, "<leader>P", '"+P', { desc = "Paste from clipboard (before)" })

-- windows
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
map("n", "<leader>-", "<C-w>s", { desc = "Split below" })
map("n", "<leader>|", "<C-w>v", { desc = "Split right" })
map("n", "<C-Up>", "<cmd>resize +2<CR>")
map("n", "<C-Down>", "<cmd>resize -2<CR>")
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>")
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>")

-- buffers
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Prev buffer" })
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<leader>bb", "<cmd>e #<CR>", { desc = "Alternate buffer" })
map("n", "<leader>bd", function() Snacks.bufdelete() end, { desc = "Delete buffer" })
map("n", "<leader>bo", function() Snacks.bufdelete.other() end, { desc = "Delete other buffers" })

-- find / search (snacks picker)
local pick = function(source, opts)
  return function() Snacks.picker[source](opts) end
end
map("n", "<leader><space>", pick("smart"), { desc = "Find files (smart)" })
map("n", "<leader>,", pick("buffers"), { desc = "Buffers" })
map("n", "<leader>/", pick("grep"), { desc = "Grep" })
map("n", "<leader>:", pick("command_history"), { desc = "Command history" })
map("n", "<leader>e", function() Snacks.explorer() end, { desc = "Explorer" })
map("n", "<leader>ff", pick("files"), { desc = "Files" })
map("n", "<leader>fr", pick("recent"), { desc = "Recent" })
map("n", "<leader>fb", pick("buffers"), { desc = "Buffers" })
map("n", "<leader>fc", pick("files", { cwd = vim.fn.stdpath("config") }), { desc = "Config files" })
map("n", "<leader>sg", pick("grep"), { desc = "Grep" })
map({ "n", "x" }, "<leader>sw", pick("grep_word"), { desc = "Grep word / selection" })
map("n", "<leader>sb", pick("lines"), { desc = "Buffer lines" })
map("n", "<leader>sh", pick("help"), { desc = "Help" })
map("n", "<leader>sk", pick("keymaps"), { desc = "Keymaps" })
map("n", "<leader>sd", pick("diagnostics"), { desc = "Diagnostics" })
map("n", "<leader>ss", pick("lsp_symbols"), { desc = "Symbols" })
map("n", "<leader>sS", pick("lsp_workspace_symbols"), { desc = "Workspace symbols" })
map("n", "<leader>sR", pick("resume"), { desc = "Resume last search" })
map({ "n", "x" }, "<leader>sr", function()
  local ext = vim.bo.buftype == "" and vim.fn.expand("%:e")
  require("grug-far").open({
    transient = true,
    prefills = { filesFilter = ext and ext ~= "" and "*." .. ext or nil },
  })
end, { desc = "Search and replace" })
map("n", "<leader>su", pick("undo"), { desc = "Undo history" })
map("n", "<leader>sn", function() Snacks.notifier.show_history() end, { desc = "Notifications" })
map("n", "<leader>uC", pick("colorschemes"), { desc = "Colorschemes" })

-- lsp
map("n", "gd", pick("lsp_definitions"), { desc = "Definition" })
map("n", "gD", pick("lsp_declarations"), { desc = "Declaration" })
map("n", "gr", pick("lsp_references"), { desc = "References", nowait = true })
map("n", "gI", pick("lsp_implementations"), { desc = "Implementation" })
map("n", "gy", pick("lsp_type_definitions"), { desc = "Type definition" })
map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "<leader>cr", vim.lsp.buf.rename, { desc = "Rename" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map({ "n", "x" }, "<leader>cf", function() require("conform").format() end, { desc = "Format" })
map("n", "<leader>cm", "<cmd>Mason<CR>", { desc = "Mason" })
map("n", "<leader>cl", "<cmd>checkhealth vim.lsp<CR>", { desc = "LSP info" })
map("n", "]]", function() Snacks.words.jump(vim.v.count1) end, { desc = "Next reference" })
map("n", "[[", function() Snacks.words.jump(-vim.v.count1) end, { desc = "Prev reference" })

-- diagnostics (trouble)
map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", { desc = "Diagnostics" })
map("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", { desc = "Buffer diagnostics" })
map("n", "<leader>xq", "<cmd>Trouble qflist toggle<CR>", { desc = "Quickfix" })
map("n", "<leader>cs", "<cmd>Trouble symbols toggle<CR>", { desc = "Symbols outline" })

-- git
map("n", "<leader>gg", function() Snacks.lazygit() end, { desc = "Lazygit" })
map("n", "<leader>gl", function() Snacks.lazygit.log() end, { desc = "Git log" })
map("n", "<leader>gf", function() Snacks.lazygit.log_file() end, { desc = "File history" })
map("n", "<leader>gs", pick("git_status"), { desc = "Git status" })
map({ "n", "x" }, "<leader>gB", function() Snacks.gitbrowse() end, { desc = "Open in browser" })

-- flash
map({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Flash" })
map({ "n", "x", "o" }, "S", function() require("flash").treesitter() end, { desc = "Flash treesitter" })
map("o", "r", function() require("flash").remote() end, { desc = "Remote flash" })

-- terminal
map({ "n", "t" }, "<C-/>", function() Snacks.terminal() end, { desc = "Terminal" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Normal mode" })

-- ui toggles
Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
Snacks.toggle.option("relativenumber", { name = "Relative numbers" }):map("<leader>uL")
Snacks.toggle.diagnostics():map("<leader>ud")
Snacks.toggle.inlay_hints():map("<leader>uh")
Snacks.toggle.treesitter():map("<leader>uT")
Snacks.toggle.indent():map("<leader>ug")
Snacks.toggle.scroll():map("<leader>uS")
Snacks.toggle({
  name = "Format on save",
  get = function() return vim.g.autoformat end,
  set = function(on) vim.g.autoformat = on end,
}):map("<leader>uf")
