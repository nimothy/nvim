vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.autoformat = true
vim.g.markdown_recommended_style = 0

local o = vim.opt

-- look
o.termguicolors = true
o.number = true
o.relativenumber = false
o.cursorline = true
o.signcolumn = "yes"
o.laststatus = 3
o.showmode = false
o.ruler = false
o.pumheight = 12
o.winborder = "rounded"
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
o.fillchars = { eob = " ", fold = " ", foldopen = "\u{f078}", foldclose = "\u{f054}", foldsep = " ", diff = "╱" }
o.shortmess:append({ I = true, c = true, W = true })
o.smoothscroll = true
o.guicursor = table.concat({
  "n:block-CursorNormal",
  "v:block-CursorVisual",
  "c:block-CursorCommand",
  "i-ci-ve:ver25-CursorInsert",
  "r-cr-o:hor20-CursorReplace",
  "t:block-TermCursor",
}, ",")
o.wrap = false
o.linebreak = true

-- behaviour
o.mouse = "a"
o.undofile = true
o.undolevels = 10000
o.confirm = true
o.updatetime = 200
o.timeoutlen = 300
o.splitright = true
o.splitbelow = true
o.splitkeep = "screen"
o.scrolloff = 6
o.sidescrolloff = 8
o.virtualedit = "block"
o.jumpoptions = "view"
o.inccommand = "split"
o.ignorecase = true
o.smartcase = true
o.grepprg = "rg --vimgrep"
o.grepformat = "%f:%l:%c:%m"
o.completeopt = { "menu", "menuone", "noselect" }

-- indentation: 4 spaces by default, per-language overrides live in autocmds.lua
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.softtabstop = -1
o.shiftround = true
o.smartindent = true

-- folds (treesitter sets foldexpr per buffer)
o.foldlevel = 99
o.foldtext = ""
