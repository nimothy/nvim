-- Handwritten buffer line, numbered in the order Shift+h/l walks through it.
local M = {}

-- Real files only: no directories, no special buffers, and no empty unnamed buffers
-- (e.g. the one `nvim .` leaves behind) unless something has been typed into them.
local function shown(buf)
  if not vim.bo[buf].buflisted or vim.bo[buf].buftype ~= "" then
    return false
  end
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then
    return vim.bo[buf].modified
  end
  local stat = vim.uv.fs_stat(name)
  return not stat or stat.type == "file"
end

local function listed()
  return vim.tbl_filter(shown, vim.api.nvim_list_bufs())
end

-- Buffers that share a filename get their parent dir so they can be told apart.
local function labels(bufs)
  local names, seen = {}, {}
  for _, buf in ipairs(bufs) do
    local path = vim.api.nvim_buf_get_name(buf)
    local tail = path == "" and "[new]" or vim.fn.fnamemodify(path, ":t")
    names[buf] = tail
    seen[tail] = (seen[tail] or 0) + 1
  end
  for _, buf in ipairs(bufs) do
    if seen[names[buf]] > 1 and vim.api.nvim_buf_get_name(buf) ~= "" then
      names[buf] = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":h:t") .. "/" .. names[buf]
    end
  end
  return names
end

function M.render()
  local bufs = listed()
  local names = labels(bufs)
  local current = vim.api.nvim_get_current_buf()
  local parts = {}

  for i, buf in ipairs(bufs) do
    local active = buf == current
    local base = active and "BufLineActive" or "BufLine"
    local icon, icon_hl = MiniIcons.get("file", vim.api.nvim_buf_get_name(buf))
    local cell = {
      "%" .. buf .. "@v:lua.require'config.tabline'.click@",
      "%#" .. (active and "BufLineEdge" or "BufLineFill") .. "#" .. (active and "▎" or " "),
      "%#" .. base .. "Num#" .. i .. " ",
      "%#" .. (active and icon_hl or base) .. "#" .. icon .. " ",
      "%#" .. base .. "#" .. names[buf],
      vim.bo[buf].modified and ("%#BufLineModified# \u{25cf}") or "  ",
      "%#" .. base .. "# %X",
    }
    parts[#parts + 1] = table.concat(cell)
  end

  return table.concat(parts) .. "%#BufLineFill#%="
end

function M.click(buf)
  vim.cmd.buffer(buf)
end

---@param delta integer 1 for next, -1 for previous; wraps around
function M.step(delta)
  local bufs = listed()
  if #bufs == 0 then
    return
  end
  local index = 0
  for i, buf in ipairs(bufs) do
    if buf == vim.api.nvim_get_current_buf() then
      index = i
    end
  end
  if index == 0 then
    index = delta > 0 and 0 or 1
  end
  vim.cmd.buffer(bufs[(index - 1 + delta) % #bufs + 1])
end

vim.o.showtabline = 2
vim.o.tabline = "%!v:lua.require'config.tabline'.render()"

vim.keymap.set("n", "<S-h>", function() M.step(-1) end, { desc = "Prev buffer" })
vim.keymap.set("n", "<S-l>", function() M.step(1) end, { desc = "Next buffer" })

return M
