-- Every plugin lives here. If it's not on this list, it's not in the editor.
-- Update with :lua vim.pack.update()   Remove with :lua vim.pack.del({ "name" })

vim.api.nvim_create_autocmd("PackChanged", {
  desc = "Rebuild treesitter parsers after updating nvim-treesitter",
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "nvim-treesitter" and kind == "update" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})

local gh = function(repo)
  return "https://github.com/" .. repo
end

vim.pack.add({
  -- the swiss army knife: picker, explorer, dashboard, notifier, lazygit, terminal, animations
  gh("folke/snacks.nvim"),
  gh("nvim-mini/mini.nvim"), -- icons, surround, pairs

  -- language smarts
  gh("neovim/nvim-lspconfig"),
  gh("mason-org/mason.nvim"),
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
  gh("rafamadriz/friendly-snippets"),
  gh("stevearc/conform.nvim"),
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  { src = gh("nvim-treesitter/nvim-treesitter-textobjects"), version = "main" },

  -- moving and seeing
  gh("folke/flash.nvim"),
  gh("folke/which-key.nvim"),
  gh("folke/trouble.nvim"),
  gh("lewis6991/gitsigns.nvim"),
  gh("MagicDuck/grug-far.nvim"),
  gh("MeanderingProgrammer/render-markdown.nvim"),

  -- between sessions
  gh("folke/persistence.nvim"),
}, { confirm = false })
