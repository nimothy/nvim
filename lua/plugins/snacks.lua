-- The Starbird Sabine painted across the Ghost, top to bottom in her colours.
local starbird = {
  { "     ▄                             ▄", "SabineYellow" },
  { "    ▐█▄                           ▄█▌", "SabineYellow" },
  { "    ▐███▄          ▄█▄          ▄███▌", "SabineOrange" },
  { "     ████▄        █████        ▄████", "SabineOrange" },
  { "     ▐█████▄     ▀█████▀     ▄█████▌", "SabineOrange" },
  { "      ▀███████▄▄  ▐███▌  ▄▄███████▀", "SabineMagenta" },
  { "        ▀███████████████████████▀", "SabineMagenta" },
  { "           ▀▀███████████████▀▀", "SabineMagenta" },
  { "               ▐█████████▌", "SabinePurple" },
  { "              ▄███▀▐█▌▀███▄", "SabinePurple" },
  { "             ███▀  ▐█▌  ▀███", "SabinePurple" },
  { "            ▀▀     ▀█▀     ▀▀", "SabinePurple" },
}

local name = "Nim"

-- { from hour, before, who, after }
local greetings = {
  { 5, "Good morning, ", name, "." },
  { 12, "Afternoon, ", "Spectre-5", "." },
  { 17, "Evening, ", name, "." },
  { 22, "Working late, ", name, "?" },
}

local function header()
  local items = {}
  for i, line in ipairs(starbird) do
    -- mirror the indent on the right so each line centres on the bird, not the block
    local indent = line[1]:match("^ *")
    local text = line[1] .. indent
    items[#items + 1] = {
      text = { { text, hl = line[2] } },
      align = "center",
      padding = i == #starbird and 1 or 0,
    }
  end
  return items
end

local function greeting()
  local hour = tonumber(os.date("%H"))
  local g = greetings[#greetings] -- before 5am it's still late
  for _, candidate in ipairs(greetings) do
    if hour >= candidate[1] then
      g = candidate
    end
  end
  return {
    align = "center",
    padding = 2,
    text = {
      { g[2], hl = "SabineOrange" },
      { g[3], hl = "SabineMagenta" },
      { g[4], hl = "SabineOrange" },
    },
  }
end

local function footer()
  local ms = (vim.uv.hrtime() - vim.g.start_time) / 1e6
  return {
    align = "center",
    text = {
      { ("%d plugins"):format(#vim.pack.get()), hl = "SabinePurple" },
      { "  \u{2022}  ", hl = "SabineMuted" },
      { ("%.0fms"):format(ms), hl = "SabineTeal" },
    },
  }
end

require("snacks").setup({
  bigfile = { enabled = true },
  quickfile = { enabled = true },
  input = { enabled = true },
  words = { enabled = true },
  scope = { enabled = true },
  statuscolumn = { enabled = true },
  scroll = { enabled = true },
  explorer = { enabled = true, replace_netrw = true },
  lazygit = { configure = true },

  notifier = {
    enabled = true,
    style = "fancy",
    timeout = 3000,
  },

  indent = {
    enabled = true,
    animate = { duration = { step = 15, total = 250 } },
  },

  picker = {
    enabled = true,
    prompt = "\u{f054} ",
    sources = {
      explorer = { hidden = true, ignored = false },
      files = { hidden = true },
      grep = { hidden = true },
      -- same buffers as the tabline
      buffers = {
        filter = {
          filter = function(item)
            return require("config.tabline").shown(item.buf)
          end,
        },
      },
    },
  },

  dashboard = {
    enabled = true,
    preset = {
      keys = {
        { icon = "\u{f002} ", key = "f", desc = "Find file", action = ":lua Snacks.dashboard.pick('files')" },
        { icon = "\u{f016} ", key = "n", desc = "New file", action = ":ene | startinsert" },
        { icon = "\u{f15c} ", key = "g", desc = "Grep", action = ":lua Snacks.dashboard.pick('live_grep')" },
        { icon = "\u{f1da} ", key = "r", desc = "Recent files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
        { icon = "\u{f0c7} ", key = "s", desc = "Restore session", section = "session" },
        { icon = "\u{e725} ", key = "l", desc = "Lazygit", action = ":lua Snacks.lazygit()" },
        { icon = "\u{f06a9} ", key = "a", desc = "Agent", action = ":lua require('config.agent').toggle()" },
        { icon = "\u{f013} ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', { cwd = vim.fn.stdpath('config') })" },
        { icon = "\u{f021} ", key = "u", desc = "Update plugins", action = ":lua vim.pack.update()" },
        { icon = "\u{f08b} ", key = "q", desc = "Quit", action = ":qa" },
      },
    },
    sections = {
      header,
      greeting,
      { section = "keys", gap = 1, padding = 2 },
      footer,
    },
  },
})
