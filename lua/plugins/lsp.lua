require("mason").setup({
  ui = { border = "rounded", icons = { package_installed = "✓", package_pending = "➜", package_uninstalled = "✗" } },
})

-- Like executable(), but skips Windows dirs on WSL: a miss there costs ~70ms per lookup.
local function has(bin)
  for dir in vim.gsplit(vim.env.PATH, ":", { plain = true }) do
    if not vim.startswith(dir, "/mnt/") and vim.uv.fs_stat(dir .. "/" .. bin) then
      return true
    end
  end
  return false
end

-- lspconfig server name -> mason package (false: needs a toolchain that isn't installed)
local servers = {
  lua_ls = "lua-language-server",
  vtsls = "vtsls",
  basedpyright = "basedpyright",
  ruff = "ruff",
  gopls = has("go") and "gopls" or false,
  rust_analyzer = "rust-analyzer",
  clangd = "clangd",
  csharp_ls = has("dotnet") and "csharp-language-server" or false,
  html = "html-lsp",
  cssls = "css-lsp",
  jsonls = "json-lsp",
  yamlls = "yaml-language-server",
  terraformls = "terraform-ls",
  dockerls = "dockerfile-language-server",
  bashls = "bash-language-server",
  marksman = "marksman",
  -- nixd is not in mason; it has to be installed another way
  nixd = has("nixd") and "nixd" or false,
}

-- formatters for conform, installed alongside
local tools = { "stylua", "prettier", "shfmt", "clang-format", "nixfmt" }
if servers.csharp_ls then
  tools[#tools + 1] = "csharpier"
end

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME, "${3rd}/luv/library" } },
      diagnostics = { globals = { "vim", "Snacks", "MiniIcons" } },
      hint = { enable = true, arrayIndex = "Disable" },
      completion = { callSnippet = "Replace" },
    },
  },
})

vim.lsp.config("basedpyright", {
  settings = { basedpyright = { analysis = { typeCheckingMode = "standard" } } },
})

vim.lsp.config("vtsls", {
  settings = {
    typescript = { inlayHints = { parameterNames = { enabled = "literals" }, functionLikeReturnTypes = { enabled = true } } },
  },
})

vim.lsp.config("nixd", {
  settings = {
    nixd = {
      formatting = { command = { "nixfmt" } },
    },
  },
})

local function executable(name)
  local cmd = vim.lsp.config[name] and vim.lsp.config[name].cmd
  return type(cmd) ~= "table" or has(cmd[1])
end

for name, pkg in pairs(servers) do
  if pkg ~= false and executable(name) then
    vim.lsp.enable(name)
  end
end

-- install anything missing in the background, then start it straight away
vim.schedule(function()
  local registry = require("mason-registry")
  local by_pkg = {}
  for name, pkg in pairs(servers) do
    if pkg then
      by_pkg[pkg] = name
    end
  end

  registry:on(
    "package:install:success",
    vim.schedule_wrap(function(pkg)
      local server = by_pkg[pkg.name]
      if server then
        vim.lsp.enable(server)
      end
      vim.notify(pkg.name .. " installed", vim.log.levels.INFO, { title = "mason" })
    end)
  )

  registry.refresh(function()
    for _, pkg_name in ipairs(vim.list_extend(vim.tbl_keys(by_pkg), tools)) do
      local ok, pkg = pcall(registry.get_package, pkg_name)
      if ok and not pkg:is_installed() and not pkg:is_installing() then
        pkg:install()
      end
    end
  end)
end)

vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  update_in_insert = false,
  virtual_text = { spacing = 2, prefix = "●", source = "if_many" },
  float = { border = "rounded", source = true },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "\u{f057} ",
      [vim.diagnostic.severity.WARN] = "\u{f071} ",
      [vim.diagnostic.severity.INFO] = "\u{f05a} ",
      [vim.diagnostic.severity.HINT] = "\u{f0eb} ",
    },
  },
})

-- Neovim 0.12 won't repaint lines that already drew an empty hint response for
-- the same buffer version, so hints sent once the server finishes indexing stay
-- hidden until the first edit. A refresh clears that state.
local hinted = {}
local on_hints = vim.lsp.handlers["textDocument/inlayHint"]
vim.lsp.handlers["textDocument/inlayHint"] = function(err, result, ctx, ...)
  local ret = on_hints(err, result, ctx, ...)
  local key = ctx.bufnr .. ":" .. ctx.client_id
  if not err and result and #result > 0 and not hinted[key] then
    hinted[key] = true
    vim.lsp.inlay_hint.on_refresh(nil, nil, ctx)
  end
  return ret
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("sabine.lsp", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end
    -- ruff handles lint + imports; basedpyright owns hover
    if client and client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end
  end,
})
