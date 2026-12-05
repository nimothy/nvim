local parsers = {
  "bash", "c", "c_sharp", "cpp", "css", "diff", "dockerfile", "git_config", "git_rebase",
  "gitcommit", "gitignore", "go", "gomod", "gosum", "hcl", "html", "javascript", "jsdoc",
  "json", "lua", "luadoc", "markdown", "markdown_inline", "nix", "python", "query", "regex",
  "rust", "scss", "terraform", "toml", "tsx", "typescript", "vim", "vimdoc", "yaml",
}

local ts = require("nvim-treesitter")
ts.setup()

local installed = ts.get_installed()
local missing = vim.tbl_filter(function(lang)
  return not vim.list_contains(installed, lang)
end, parsers)
if #missing > 0 then
  ts.install(missing)
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("sabine.treesitter", { clear = true }),
  callback = function(ev)
    if not pcall(vim.treesitter.start, ev.buf) then
      return
    end
    vim.wo[0][0].foldmethod = "expr"
    vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

require("nvim-treesitter-textobjects").setup({
  select = { lookahead = true },
  move = { set_jumps = true },
})

local select = require("nvim-treesitter-textobjects.select")
local move = require("nvim-treesitter-textobjects.move")

local objects = {
  f = { "@function", "function" },
  c = { "@class", "class" },
  a = { "@parameter", "argument" },
}

for key, obj in pairs(objects) do
  local query, name = obj[1], obj[2]
  vim.keymap.set({ "x", "o" }, "a" .. key, function()
    select.select_textobject(query .. ".outer", "textobjects")
  end, { desc = "around " .. name })
  vim.keymap.set({ "x", "o" }, "i" .. key, function()
    select.select_textobject(query .. ".inner", "textobjects")
  end, { desc = "inside " .. name })
  vim.keymap.set({ "n", "x", "o" }, "]" .. key, function()
    move.goto_next_start(query .. ".outer", "textobjects")
  end, { desc = "Next " .. name })
  vim.keymap.set({ "n", "x", "o" }, "[" .. key, function()
    move.goto_previous_start(query .. ".outer", "textobjects")
  end, { desc = "Prev " .. name })
end

-- Incremental selection: <CR> grows to the enclosing node, <BS> shrinks back.
local stack = {}

local function select_node(node)
  local sr, sc, er, ec = node:range()
  if ec == 0 and er > sr then
    er = er - 1
    ec = #vim.api.nvim_buf_get_lines(0, er, er + 1, true)[1]
  end
  local mode = vim.api.nvim_get_mode().mode
  if mode ~= "v" then
    if mode == "V" or mode == "\22" then
      vim.cmd("normal! \27")
    end
    vim.api.nvim_win_set_cursor(0, { sr + 1, sc })
    vim.cmd("normal! v")
  else
    vim.api.nvim_win_set_cursor(0, { sr + 1, sc })
    vim.cmd("normal! o")
  end
  vim.api.nvim_win_set_cursor(0, { er + 1, math.max(ec - 1, 0) })
end

local function same_range(a, b)
  local a1, a2, a3, a4 = a:range()
  local b1, b2, b3, b4 = b:range()
  return a1 == b1 and a2 == b2 and a3 == b3 and a4 == b4
end

vim.keymap.set("n", "<CR>", function()
  local node = vim.bo.buftype == "" and vim.treesitter.get_node({ ignore_injections = false })
  if not node then
    return vim.api.nvim_feedkeys(vim.keycode("<CR>"), "n", false)
  end
  stack = { node }
  select_node(node)
end, { desc = "Select treesitter node" })

vim.keymap.set("x", "<CR>", function()
  local node = stack[#stack]
  if not node then
    return
  end
  local parent = node:parent()
  while parent and same_range(parent, node) do
    parent = parent:parent()
  end
  if parent then
    stack[#stack + 1] = parent
    select_node(parent)
  end
end, { desc = "Grow selection" })

vim.keymap.set("x", "<BS>", function()
  if #stack > 1 then
    table.remove(stack)
    select_node(stack[#stack])
  end
end, { desc = "Shrink selection" })
