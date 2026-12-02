-- Dashboard greetings. Each is { before, who, after }; `who` is painted magenta.
-- A random one is picked from the current time slot, plus any that match today.
local name = "Nim"
local callsign = "Spectre-5"

-- { from hour, greetings }; before the first slot it's still the night before
local slots = {
  {
    5,
    {
      { "Good morning, ", name, "." },
      { "Up before the twin suns, ", name, "?" },
      { "Rise and shine, ", callsign, "." },
      { "Morning, ", name, ". The Ghost is fuelled and ready." },
      { "Early start, ", name, ". Hera would approve." },
    },
  },
  {
    9,
    {
      { "Good morning, ", name, "." },
      { "Hello there, ", name, "." },
      { "Morning, ", callsign, ". Spectres, report in." },
      { "Morning, ", name, ". Paint something worth seeing." },
      { "Ready when you are, ", name, "." },
    },
  },
  {
    12,
    {
      { "Afternoon, ", callsign, "." },
      { "Good afternoon, ", name, "." },
      { "Hello there, ", name, "." },
      { "Back from lunch, ", name, "? Stay on target." },
      { "Afternoon, ", name, ". May the Force be with you." },
      { "Afternoon, ", name, ". Let's make some noise." },
    },
  },
  {
    17,
    {
      { "Evening, ", name, "." },
      { "Good evening, ", name, "." },
      { "Still flying, ", callsign, "?" },
      { "Evening, ", name, ". This is the way." },
      { "One more run, ", name, "?" },
    },
  },
  {
    22,
    {
      { "Working late, ", name, "?" },
      { "Burning the midnight oil, ", name, "?" },
      { "Night shift, ", callsign, "." },
      { "Still here, ", name, "? Even Chopper's powered down." },
      { "It's late, ", name, ". Never tell me the odds." },
      { "Quiet out there, ", name, ". Too quiet." },
    },
  },
}

-- Added to the pool when they match, so they turn up now and then.
local weekly = {
  { day = 2, before = 12, line = { "Another Monday, ", name, ". This is the way." } },
  { day = 2, before = 12, line = { "Monday, ", callsign, ". Back to the Rebellion." } },
  { day = 6, after = 15, line = { "It's Friday, ", name, ". Punch it!" } },
  { day = 6, after = 15, line = { "Friday, ", callsign, ". Nearly time for some downtime." } },
  { day = 1, line = { "Coding on the weekend, ", name, "?" } },
  { day = 7, line = { "Saturday, ", name, "? The Empire never sleeps either." } },
}

-- These take over the whole day.
local dates = {
  ["01-01"] = { "Happy New Year, ", name, "." },
  ["05-04"] = { "May the Fourth be with you, ", name, "." },
  ["05-05"] = { "Revenge of the Fifth, ", name, "." },
  ["12-25"] = { "Happy Life Day, ", name, "." },
  ["12-31"] = { "Last run of the year, ", name, "." },
}

local M = {}

---@param t? osdate defaults to now
---@return string[] { before, who, after }
function M.pick(t)
  t = t or os.date("*t") --[[@as osdate]]

  local today = dates[("%02d-%02d"):format(t.month, t.day)]
  if today then
    return today
  end

  local pool = slots[#slots][2]
  for _, slot in ipairs(slots) do
    if t.hour >= slot[1] then
      pool = slot[2]
    end
  end
  pool = vim.list_extend({}, pool)

  for _, w in ipairs(weekly) do
    if w.day == t.wday and t.hour < (w.before or 24) and t.hour >= (w.after or 0) then
      pool[#pool + 1] = w.line
    end
  end

  math.randomseed(vim.uv.hrtime())
  return pool[math.random(#pool)]
end

return M
