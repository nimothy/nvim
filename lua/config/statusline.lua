-- Handwritten statusline. The mode pill takes Sabine's accent for the current mode.
local M = {}

local labels = {
  normal = "NORMAL",
  insert = "INSERT",
  visual = "VISUAL",
  command = "COMMAND",
  replace = "REPLACE",
  terminal = "TERMINAL",
}

local icons = {
  branch = "\u{e0a0}",
  left = "\u{e0b6}",
  right = "\u{e0b4}",
  error = "\u{f057} ",
  warn = "\u{f071} ",
  info = "\u{f05a} ",
  hint = "\u{f0eb} ",
  lsp = "\u{f0ad} ",
}

local function hl(group, text)
  return "%#" .. group .. "#" .. text
end

local function mode()
  local m = vim.api.nvim_get_mode().mode
  local kind = require("sabine").mode(m)
  local label = labels[kind]
  if m:sub(1, 1) == "V" then
    label = "V-LINE"
  elseif m:sub(1, 1) == "\22" then
    label = "V-BLOCK"
  end
  return hl("StModeEdge", icons.left) .. hl("StMode", label) .. hl("StModeEdge", icons.right)
end

local function git(buf)
  local head = vim.b[buf].gitsigns_head
  if not head or head == "" then
    return ""
  end
  local out = { hl("StBranch", icons.branch .. " " .. head) }
  local s = vim.b[buf].gitsigns_status_dict or {}
  if (s.added or 0) > 0 then out[#out + 1] = hl("StAdded", "+" .. s.added) end
  if (s.changed or 0) > 0 then out[#out + 1] = hl("StChanged", "~" .. s.changed) end
  if (s.removed or 0) > 0 then out[#out + 1] = hl("StRemoved", "-" .. s.removed) end
  return table.concat(out, " ")
end

local function file(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  local buftype = vim.bo[buf].buftype
  if buftype == "nofile" or buftype == "prompt" then
    return ""
  end
  if name == "" then
    return hl("StDim", "[scratch]")
  end
  if buftype == "terminal" then
    return hl("StHint", "\u{f489} ") .. hl("StFile", name:match("^term://.-//%d+:(.*)$") or name)
  end
  local rel = vim.fn.fnamemodify(name, ":~:.")
  local dir, tail = rel:match("^(.*/)([^/]+)$")
  local icon, icon_hl = MiniIcons.get("file", name)
  local out = hl(icon_hl, icon .. " ") .. hl("StDim", dir or "") .. hl("StFile", tail or rel)
  if vim.bo[buf].modified then
    out = out .. hl("StModified", " \u{25cf}")
  end
  if vim.bo[buf].readonly then
    out = out .. hl("StDim", " \u{f023}")
  end
  return out
end

local function diagnostics(buf)
  local counts = vim.diagnostic.count(buf)
  local sev = vim.diagnostic.severity
  local out = {}
  for _, d in ipairs({
    { sev.ERROR, "StError", icons.error },
    { sev.WARN, "StWarn", icons.warn },
    { sev.INFO, "StInfo", icons.info },
    { sev.HINT, "StHint", icons.hint },
  }) do
    local n = counts[d[1]]
    if n and n > 0 then
      out[#out + 1] = hl(d[2], d[3] .. n)
    end
  end
  return table.concat(out, " ")
end

local function lsp(buf)
  local names = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    names[#names + 1] = client.name
  end
  if #names == 0 then
    return ""
  end
  return hl("StLsp", icons.lsp .. table.concat(names, " "))
end

local function position()
  return hl("StModeText", "%l:%c") .. hl("StDim", " %P")
end

function M.render()
  local win = vim.g.statusline_winid or 0
  local buf = vim.api.nvim_win_get_buf(win)

  local left = vim.tbl_filter(function(s) return s ~= "" end, { mode(), git(buf), file(buf) })
  local right = vim.tbl_filter(function(s) return s ~= "" end, {
    diagnostics(buf),
    lsp(buf),
    vim.bo[buf].buftype == "" and hl("StDim", vim.bo[buf].filetype) or "",
    position(),
  })

  return hl("StBase", " ")
    .. table.concat(left, hl("StBase", "  "))
    .. hl("StBase", "%=")
    .. table.concat(right, hl("StBase", "  "))
    .. hl("StBase", " ")
end

vim.o.statusline = "%!v:lua.require'config.statusline'.render()"

vim.api.nvim_create_autocmd({ "DiagnosticChanged", "LspAttach", "LspDetach" }, {
  group = vim.api.nvim_create_augroup("sabine.statusline", { clear = true }),
  callback = function()
    vim.cmd.redrawstatus()
  end,
})

return M
