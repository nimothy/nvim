-- cursor-agent in a split on the right, one per project root.
local M = {}

M.cmd = "cursor-agent"

local function opts()
  return {
    cwd = Snacks.git.get_root() or vim.fn.getcwd(),
    win = { position = "right", width = 0.4 },
  }
end

function M.toggle()
  Snacks.terminal.toggle(M.cmd, opts())
end

---@param text string sent to the agent prompt, not submitted
function M.send(text)
  local term, created = Snacks.terminal.get(M.cmd, opts())
  if not term then
    return
  end
  if not term:valid() then
    term:show()
  end
  local function push()
    vim.api.nvim_chan_send(vim.bo[term.buf].channel, text)
    term:focus()
    vim.cmd.startinsert()
  end
  if created then
    vim.defer_fn(push, 1500)
  else
    push()
  end
end

local function relpath()
  local name = vim.api.nvim_buf_get_name(0)
  local root = Snacks.git.get_root() or vim.fn.getcwd()
  return vim.fs.relpath(root, name) or vim.fn.fnamemodify(name, ":.")
end

function M.send_file()
  M.send("@" .. relpath() .. " ")
end

function M.send_selection()
  local s, e = vim.fn.line("v"), vim.fn.line(".")
  if s > e then
    s, e = e, s
  end
  vim.cmd("normal! \27")
  M.send(("@%s:%d-%d "):format(relpath(), s, e))
end

vim.keymap.set("n", "<leader>aa", M.toggle, { desc = "Toggle cursor-agent" })
vim.keymap.set({ "n", "t" }, "<M-a>", M.toggle, { desc = "Toggle cursor-agent" })
vim.keymap.set("n", "<leader>af", M.send_file, { desc = "Send file to agent" })
vim.keymap.set("x", "<leader>as", M.send_selection, { desc = "Send selection to agent" })

return M
