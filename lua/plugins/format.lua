local web = { "prettier" }

require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    python = { "ruff_organize_imports", "ruff_format" },
    go = { "gofmt" },
    rust = { "rustfmt" },
    c = { "clang-format" },
    cpp = { "clang-format" },
    cs = { "csharpier" },
    javascript = web,
    javascriptreact = web,
    typescript = web,
    typescriptreact = web,
    json = web,
    jsonc = web,
    html = web,
    css = web,
    scss = web,
    yaml = web,
    markdown = web,
    nix = { "nixfmt" },
    sh = { "shfmt" },
    bash = { "shfmt" },
    terraform = { "terraform_fmt" },
    hcl = { "terraform_fmt" },
  },
  default_format_opts = { lsp_format = "fallback" },
  format_on_save = function(buf)
    if vim.g.autoformat and vim.b[buf].autoformat ~= false then
      return { timeout_ms = 1000 }
    end
  end,
})

vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
