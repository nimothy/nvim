local M = {}

local modes = {
  n = "normal",
  i = "insert",
  v = "visual",
  V = "visual",
  ["\22"] = "visual",
  s = "visual",
  S = "visual",
  ["\19"] = "visual",
  c = "command",
  r = "command",
  ["!"] = "command",
  R = "replace",
  t = "terminal",
}

---@param mode string full mode string from nvim_get_mode()
---@return string kind, string hex
function M.mode(mode)
  local p = require("sabine.palette")
  local kind = modes[mode:sub(1, 1)] or "normal"
  if mode:sub(1, 2) == "Rv" then
    kind = "replace"
  end
  return kind, p[p.modes[kind]]
end

local function set_mode_accent()
  local p = require("sabine.palette")
  local _, color = M.mode(vim.api.nvim_get_mode().mode)
  vim.api.nvim_set_hl(0, "CursorLineNr", { fg = color, bold = true })
  vim.api.nvim_set_hl(0, "StMode", { fg = p.bg0, bg = color, bold = true })
  vim.api.nvim_set_hl(0, "StModeEdge", { fg = color, bg = p.bg1 })
  vim.api.nvim_set_hl(0, "StModeText", { fg = color, bg = p.bg1, bold = true })
  vim.api.nvim_set_hl(0, "BufLineEdge", { fg = color, bg = p.bg0 })
  vim.api.nvim_set_hl(0, "BufLineActiveNum", { fg = color, bg = p.bg0, bold = true })
end

function M.groups(p)
  return {
    -- editor
    Normal = { fg = p.fg, bg = p.bg },
    NormalNC = { fg = p.fg, bg = p.bg },
    NormalFloat = { fg = p.fg, bg = p.bg1 },
    FloatBorder = { fg = p.purple, bg = p.bg1 },
    FloatTitle = { fg = p.bg0, bg = p.magenta, bold = true },
    FloatFooter = { fg = p.muted, bg = p.bg1 },
    WinSeparator = { fg = p.border },
    Cursor = { fg = p.bg, bg = p.orange },
    lCursor = "Cursor",
    CursorNormal = { fg = p.bg, bg = p[p.modes.normal] },
    CursorInsert = { fg = p.bg, bg = p[p.modes.insert] },
    CursorVisual = { fg = p.bg, bg = p[p.modes.visual] },
    CursorCommand = { fg = p.bg, bg = p[p.modes.command] },
    CursorReplace = { fg = p.bg, bg = p[p.modes.replace] },
    TermCursor = { fg = p.bg, bg = p.teal },
    CursorLine = { bg = p.bg1 },
    CursorColumn = "CursorLine",
    ColorColumn = { bg = p.bg1 },
    LineNr = { fg = p.line_nr },
    CursorLineNr = { fg = p.orange, bold = true },
    SignColumn = { bg = p.bg },
    FoldColumn = { fg = p.muted },
    Folded = { fg = p.fg_dim, bg = p.bg2 },
    Visual = { bg = p.visual },
    VisualNOS = "Visual",
    Search = { fg = p.yellow, bg = p.search },
    IncSearch = { fg = p.bg0, bg = p.orange, bold = true },
    CurSearch = "IncSearch",
    Substitute = { fg = p.bg0, bg = p.magenta },
    MatchParen = { fg = p.orange, bg = p.bg3, bold = true },
    Pmenu = { fg = p.fg, bg = p.bg1 },
    PmenuSel = { bg = p.visual, bold = true },
    PmenuSbar = { bg = p.bg2 },
    PmenuThumb = { bg = p.purple },
    PmenuMatch = { fg = p.orange, bold = true },
    PmenuKind = { fg = p.teal },
    PmenuExtra = { fg = p.muted },
    StatusLine = { fg = p.fg_dim, bg = p.bg1 },
    StatusLineNC = { fg = p.muted, bg = p.bg1 },
    TabLine = { fg = p.muted, bg = p.bg1 },
    TabLineSel = { fg = p.bg0, bg = p.orange, bold = true },
    TabLineFill = { bg = p.bg0 },
    WinBar = { fg = p.fg_dim, bg = p.bg },
    WinBarNC = { fg = p.muted, bg = p.bg },
    NonText = { fg = p.bg3 },
    Whitespace = { fg = p.bg3 },
    SpecialKey = { fg = p.bg3 },
    EndOfBuffer = { fg = p.bg },
    Directory = { fg = p.blue },
    Title = { fg = p.magenta, bold = true },
    Conceal = { fg = p.muted },
    ErrorMsg = { fg = p.red, bold = true },
    WarningMsg = { fg = p.yellow },
    MoreMsg = { fg = p.teal },
    ModeMsg = { fg = p.orange, bold = true },
    Question = { fg = p.teal },
    QuickFixLine = { bg = p.bg2, bold = true },
    WildMenu = "PmenuSel",
    SpellBad = { undercurl = true, sp = p.red },
    SpellCap = { undercurl = true, sp = p.yellow },
    SpellRare = { undercurl = true, sp = p.purple },
    SpellLocal = { undercurl = true, sp = p.teal },
    DiffAdd = { bg = p.diff_add },
    DiffChange = { bg = p.diff_change },
    DiffDelete = { fg = p.red, bg = p.diff_delete },
    DiffText = { bg = p.diff_text },
    Added = { fg = p.lime },
    Changed = { fg = p.blue },
    Removed = { fg = p.red },

    -- paint swatches, handy for plugins and the dashboard
    SabineOrange = { fg = p.orange },
    SabineMagenta = { fg = p.magenta },
    SabinePurple = { fg = p.purple },
    SabineYellow = { fg = p.yellow },
    SabineTeal = { fg = p.teal },
    SabineBlue = { fg = p.blue },
    SabineMuted = { fg = p.muted, italic = true },

    -- syntax
    Comment = { fg = p.comment, italic = true },
    Constant = { fg = p.purple },
    String = { fg = p.lime },
    Character = "String",
    Number = { fg = p.purple },
    Boolean = { fg = p.purple, bold = true },
    Float = "Number",
    Identifier = { fg = p.fg },
    Function = { fg = p.orange },
    Statement = { fg = p.magenta },
    Conditional = "Statement",
    Repeat = "Statement",
    Label = "Statement",
    Keyword = { fg = p.magenta },
    Exception = "Statement",
    Operator = { fg = p.teal },
    PreProc = { fg = p.teal },
    Include = { fg = p.magenta },
    Define = "PreProc",
    Macro = { fg = p.teal },
    PreCondit = "PreProc",
    Type = { fg = p.yellow },
    StorageClass = { fg = p.magenta },
    Structure = "Type",
    Typedef = "Type",
    Special = { fg = p.teal },
    SpecialChar = "Special",
    Tag = { fg = p.magenta },
    Delimiter = { fg = p.muted },
    SpecialComment = { fg = p.muted, italic = true },
    Debug = { fg = p.red },
    Underlined = { underline = true },
    Error = { fg = p.red },
    Todo = { fg = p.bg0, bg = p.yellow, bold = true },

    -- treesitter
    ["@variable"] = { fg = p.fg },
    ["@variable.builtin"] = { fg = p.red, italic = true },
    ["@variable.parameter"] = { fg = p.fg_dim, italic = true },
    ["@variable.member"] = { fg = p.blue },
    ["@property"] = { fg = p.blue },
    ["@constant"] = "Constant",
    ["@constant.builtin"] = { fg = p.purple, bold = true },
    ["@constant.macro"] = "Macro",
    ["@module"] = { fg = p.teal },
    ["@module.builtin"] = { fg = p.teal, italic = true },
    ["@label"] = { fg = p.magenta },
    ["@string"] = "String",
    ["@string.documentation"] = { fg = p.comment },
    ["@string.escape"] = { fg = p.teal },
    ["@string.regexp"] = { fg = p.teal },
    ["@string.special"] = { fg = p.teal },
    ["@string.special.url"] = { fg = p.blue, underline = true },
    ["@character"] = "Character",
    ["@number"] = "Number",
    ["@boolean"] = "Boolean",
    ["@type"] = "Type",
    ["@type.builtin"] = { fg = p.yellow, italic = true },
    ["@type.definition"] = "Type",
    ["@attribute"] = { fg = p.teal },
    ["@function"] = "Function",
    ["@function.builtin"] = { fg = p.orange, italic = true },
    ["@function.call"] = "Function",
    ["@function.macro"] = "Macro",
    ["@function.method"] = "Function",
    ["@function.method.call"] = "Function",
    ["@constructor"] = { fg = p.yellow },
    ["@operator"] = "Operator",
    ["@keyword"] = "Keyword",
    ["@keyword.function"] = { fg = p.magenta, italic = true },
    ["@keyword.return"] = { fg = p.magenta, bold = true },
    ["@keyword.import"] = "Include",
    ["@keyword.exception"] = { fg = p.red },
    ["@keyword.directive"] = "PreProc",
    ["@punctuation.delimiter"] = "Delimiter",
    ["@punctuation.bracket"] = { fg = p.fg_dim },
    ["@punctuation.special"] = { fg = p.teal },
    ["@comment"] = "Comment",
    ["@comment.error"] = { fg = p.bg0, bg = p.red, bold = true },
    ["@comment.warning"] = { fg = p.bg0, bg = p.yellow, bold = true },
    ["@comment.todo"] = { fg = p.bg0, bg = p.purple, bold = true },
    ["@comment.note"] = { fg = p.bg0, bg = p.teal, bold = true },
    ["@tag"] = "Tag",
    ["@tag.builtin"] = "Tag",
    ["@tag.attribute"] = { fg = p.orange, italic = true },
    ["@tag.delimiter"] = { fg = p.muted },
    ["@markup.heading.1"] = { fg = p.magenta, bold = true },
    ["@markup.heading.2"] = { fg = p.orange, bold = true },
    ["@markup.heading.3"] = { fg = p.yellow, bold = true },
    ["@markup.heading.4"] = { fg = p.lime, bold = true },
    ["@markup.heading.5"] = { fg = p.teal, bold = true },
    ["@markup.heading.6"] = { fg = p.purple, bold = true },
    ["@markup.strong"] = { bold = true },
    ["@markup.italic"] = { italic = true },
    ["@markup.strikethrough"] = { strikethrough = true },
    ["@markup.underline"] = { underline = true },
    ["@markup.quote"] = { fg = p.muted, italic = true },
    ["@markup.raw"] = { fg = p.teal },
    ["@markup.link"] = { fg = p.blue },
    ["@markup.link.url"] = { fg = p.blue, underline = true },
    ["@markup.link.label"] = { fg = p.orange },
    ["@markup.list"] = { fg = p.orange },
    ["@markup.list.checked"] = { fg = p.lime },
    ["@markup.list.unchecked"] = { fg = p.muted },
    ["@diff.plus"] = "Added",
    ["@diff.minus"] = "Removed",
    ["@diff.delta"] = "Changed",

    -- lsp
    ["@lsp.type.namespace"] = "@module",
    ["@lsp.type.parameter"] = "@variable.parameter",
    ["@lsp.type.property"] = "@property",
    ["@lsp.type.interface"] = { fg = p.yellow, italic = true },
    ["@lsp.type.enumMember"] = { fg = p.purple },
    ["@lsp.type.decorator"] = "@attribute",
    ["@lsp.typemod.function.defaultLibrary"] = "@function.builtin",
    ["@lsp.typemod.variable.defaultLibrary"] = "@variable.builtin",
    LspReferenceText = { bg = p.bg2 },
    LspReferenceRead = { bg = p.bg2 },
    LspReferenceWrite = { bg = p.bg2, underline = true, sp = p.orange },
    LspInlayHint = { fg = p.comment, bg = p.bg1, italic = true },
    LspSignatureActiveParameter = { fg = p.orange, bold = true, underline = true },
    LspCodeLens = { fg = p.comment },

    -- diagnostics
    DiagnosticError = { fg = p.red },
    DiagnosticWarn = { fg = p.yellow },
    DiagnosticInfo = { fg = p.blue },
    DiagnosticHint = { fg = p.teal },
    DiagnosticOk = { fg = p.lime },
    DiagnosticUnderlineError = { undercurl = true, sp = p.red },
    DiagnosticUnderlineWarn = { undercurl = true, sp = p.yellow },
    DiagnosticUnderlineInfo = { undercurl = true, sp = p.blue },
    DiagnosticUnderlineHint = { undercurl = true, sp = p.teal },
    DiagnosticVirtualTextError = { fg = p.red, bg = p.diff_delete, italic = true },
    DiagnosticVirtualTextWarn = { fg = p.yellow, bg = p.search, italic = true },
    DiagnosticVirtualTextInfo = { fg = p.blue, bg = p.diff_change, italic = true },
    DiagnosticVirtualTextHint = { fg = p.teal, bg = p.bg1, italic = true },
    DiagnosticUnnecessary = { fg = p.comment, undercurl = true, sp = p.comment },
    DiagnosticDeprecated = { strikethrough = true, sp = p.muted },

    -- statusline (StMode* are set per mode)
    StBase = { fg = p.fg_dim, bg = p.bg1 },
    StDim = { fg = p.muted, bg = p.bg1 },
    StFile = { fg = p.fg, bg = p.bg1, bold = true },
    StModified = { fg = p.magenta, bg = p.bg1, bold = true },
    StBranch = { fg = p.purple, bg = p.bg1, bold = true },
    StAdded = { fg = p.lime, bg = p.bg1 },
    StChanged = { fg = p.blue, bg = p.bg1 },
    StRemoved = { fg = p.red, bg = p.bg1 },
    StError = { fg = p.red, bg = p.bg1 },
    StWarn = { fg = p.yellow, bg = p.bg1 },
    StInfo = { fg = p.blue, bg = p.bg1 },
    StHint = { fg = p.teal, bg = p.bg1 },
    StLsp = { fg = p.teal, bg = p.bg1 },

    -- tabline (BufLineEdge / BufLineActiveNum are set per mode)
    BufLine = { fg = p.muted, bg = p.bg0 },
    BufLineNum = { fg = p.line_nr, bg = p.bg0 },
    BufLineActive = { fg = p.fg, bg = p.bg0, bold = true },
    BufLineFill = { bg = p.bg0 },
    BufLineModified = { fg = p.magenta, bg = p.bg0 },

    -- render-markdown
    RenderMarkdownH1Bg = { bg = p.h1 },
    RenderMarkdownH2Bg = { bg = p.h2 },
    RenderMarkdownH3Bg = { bg = p.h3 },
    RenderMarkdownH4Bg = { bg = p.h4 },
    RenderMarkdownH5Bg = { bg = p.h5 },
    RenderMarkdownH6Bg = { bg = p.h6 },
    RenderMarkdownCode = { bg = p.bg1 },
    RenderMarkdownCodeInline = { fg = p.teal, bg = p.bg1 },
    RenderMarkdownCodeBorder = { bg = p.bg2 },
    RenderMarkdownBullet = { fg = p.orange },
    RenderMarkdownDash = { fg = p.border },
    RenderMarkdownQuote = { fg = p.purple },
    RenderMarkdownChecked = { fg = p.lime },
    RenderMarkdownUnchecked = { fg = p.muted },
    RenderMarkdownTodo = { fg = p.yellow },
    RenderMarkdownTableHead = { fg = p.magenta },
    RenderMarkdownTableRow = { fg = p.border },
    RenderMarkdownLink = { fg = p.blue },

    -- grug-far
    GrugFarResultsMatch = { fg = p.bg0, bg = p.orange, bold = true },
    GrugFarResultsMatchAdded = { fg = p.lime, bg = p.diff_add },
    GrugFarResultsMatchRemoved = { fg = p.red, bg = p.diff_delete, strikethrough = true },
    GrugFarResultsPath = { fg = p.blue, bold = true },
    GrugFarResultsLineNr = { fg = p.line_nr },
    GrugFarInputLabel = { fg = p.magenta, bold = true },
    GrugFarHelpHeader = { fg = p.muted },

    -- blink.cmp
    BlinkCmpMenu = "Pmenu",
    BlinkCmpMenuBorder = { fg = p.border, bg = p.bg1 },
    BlinkCmpMenuSelection = "PmenuSel",
    BlinkCmpLabelMatch = { fg = p.orange, bold = true },
    BlinkCmpLabelDeprecated = { fg = p.muted, strikethrough = true },
    BlinkCmpLabelDetail = { fg = p.muted },
    BlinkCmpLabelDescription = { fg = p.muted },
    BlinkCmpSource = { fg = p.comment },
    BlinkCmpGhostText = { fg = p.comment, italic = true },
    BlinkCmpDoc = "NormalFloat",
    BlinkCmpDocBorder = { fg = p.purple, bg = p.bg1 },
    BlinkCmpDocSeparator = { fg = p.border, bg = p.bg1 },
    BlinkCmpSignatureHelp = "NormalFloat",
    BlinkCmpSignatureHelpBorder = { fg = p.teal, bg = p.bg1 },
    BlinkCmpSignatureHelpActiveParameter = "LspSignatureActiveParameter",
    BlinkCmpKind = { fg = p.teal },
    BlinkCmpKindText = { fg = p.fg_dim },
    BlinkCmpKindMethod = { fg = p.orange },
    BlinkCmpKindFunction = { fg = p.orange },
    BlinkCmpKindConstructor = { fg = p.yellow },
    BlinkCmpKindField = { fg = p.blue },
    BlinkCmpKindVariable = { fg = p.fg },
    BlinkCmpKindClass = { fg = p.yellow },
    BlinkCmpKindInterface = { fg = p.yellow },
    BlinkCmpKindModule = { fg = p.teal },
    BlinkCmpKindProperty = { fg = p.blue },
    BlinkCmpKindUnit = { fg = p.purple },
    BlinkCmpKindValue = { fg = p.purple },
    BlinkCmpKindEnum = { fg = p.yellow },
    BlinkCmpKindKeyword = { fg = p.magenta },
    BlinkCmpKindSnippet = { fg = p.purple },
    BlinkCmpKindColor = { fg = p.magenta },
    BlinkCmpKindFile = { fg = p.blue },
    BlinkCmpKindReference = { fg = p.blue },
    BlinkCmpKindFolder = { fg = p.blue },
    BlinkCmpKindEnumMember = { fg = p.purple },
    BlinkCmpKindConstant = { fg = p.purple },
    BlinkCmpKindStruct = { fg = p.yellow },
    BlinkCmpKindEvent = { fg = p.orange },
    BlinkCmpKindOperator = { fg = p.teal },
    BlinkCmpKindTypeParameter = { fg = p.yellow },

    -- snacks
    SnacksNormal = "NormalFloat",
    SnacksBackdrop = { bg = p.bg0 },
    SnacksDashboardNormal = "Normal",
    SnacksDashboardDesc = { fg = p.fg_dim },
    SnacksDashboardIcon = { fg = p.orange },
    SnacksDashboardKey = { fg = p.magenta, bold = true },
    SnacksDashboardFooter = { fg = p.muted, italic = true },
    SnacksDashboardHeader = { fg = p.orange },
    SnacksDashboardSpecial = { fg = p.purple },
    SnacksDashboardTitle = { fg = p.magenta, bold = true },
    SnacksPickerMatch = { fg = p.orange, bold = true },
    SnacksPickerPrompt = { fg = p.magenta, bold = true },
    SnacksPickerBorder = "FloatBorder",
    SnacksPickerTitle = "FloatTitle",
    SnacksPickerInputBorder = { fg = p.magenta, bg = p.bg1 },
    SnacksPickerListCursorLine = { bg = p.bg2 },
    SnacksPickerDir = { fg = p.muted },
    SnacksPickerTree = { fg = p.border },
    SnacksPickerSelected = { fg = p.magenta },
    SnacksPickerToggle = { fg = p.bg0, bg = p.teal },
    SnacksIndent = { fg = p.bg2 },
    SnacksIndentScope = { fg = p.purple },
    SnacksIndentChunk = { fg = p.purple },
    SnacksNotifierBorderInfo = { fg = p.teal, bg = p.bg1 },
    SnacksNotifierBorderWarn = { fg = p.yellow, bg = p.bg1 },
    SnacksNotifierBorderError = { fg = p.red, bg = p.bg1 },
    SnacksNotifierTitleInfo = { fg = p.teal, bold = true },
    SnacksNotifierTitleWarn = { fg = p.yellow, bold = true },
    SnacksNotifierTitleError = { fg = p.red, bold = true },
    SnacksNotifierIconInfo = { fg = p.teal },
    SnacksInputBorder = { fg = p.orange, bg = p.bg1 },
    SnacksInputTitle = { fg = p.bg0, bg = p.orange, bold = true },
    SnacksInputIcon = { fg = p.orange },

    -- flash
    FlashBackdrop = { fg = p.comment },
    FlashMatch = { fg = p.blue, bg = p.bg2 },
    FlashCurrent = { fg = p.orange, bg = p.bg2, bold = true },
    FlashLabel = { fg = p.bg0, bg = p.magenta, bold = true },

    -- gitsigns
    GitSignsAdd = { fg = p.lime },
    GitSignsChange = { fg = p.blue },
    GitSignsDelete = { fg = p.red },
    GitSignsCurrentLineBlame = { fg = p.comment, italic = true },

    -- which-key
    WhichKey = { fg = p.orange },
    WhichKeyGroup = { fg = p.magenta },
    WhichKeyDesc = { fg = p.fg },
    WhichKeySeparator = { fg = p.muted },
    WhichKeyNormal = "NormalFloat",
    WhichKeyBorder = "FloatBorder",
    WhichKeyTitle = "FloatTitle",

    -- trouble
    TroubleNormal = { fg = p.fg, bg = p.bg0 },
    TroubleNormalNC = { fg = p.fg, bg = p.bg0 },

    -- mini.icons
    MiniIconsAzure = { fg = p.blue },
    MiniIconsBlue = { fg = p.blue },
    MiniIconsCyan = { fg = p.teal },
    MiniIconsGreen = { fg = p.lime },
    MiniIconsGrey = { fg = p.muted },
    MiniIconsOrange = { fg = p.orange },
    MiniIconsPurple = { fg = p.purple },
    MiniIconsRed = { fg = p.red },
    MiniIconsYellow = { fg = p.yellow },
  }
end

function M.terminal(p)
  local colors = {
    p.bg2, p.red, p.lime, p.yellow, p.blue, p.magenta, p.teal, p.fg_dim,
    p.muted, p.red, p.lime, p.yellow, p.blue, p.purple, p.teal, p.fg,
  }
  for i, c in ipairs(colors) do
    vim.g["terminal_color_" .. (i - 1)] = c
  end
end

function M.load()
  package.loaded["sabine.palette"] = nil
  local p = require("sabine.palette")

  if vim.g.colors_name then
    vim.cmd("hi clear")
  end
  vim.o.background = "dark"
  vim.g.colors_name = "sabine"

  for group, spec in pairs(M.groups(p)) do
    vim.api.nvim_set_hl(0, group, type(spec) == "string" and { link = spec } or spec)
  end
  M.terminal(p)
  set_mode_accent()

  local group = vim.api.nvim_create_augroup("sabine.mode", { clear = true })
  vim.api.nvim_create_autocmd("ModeChanged", {
    group = group,
    callback = function()
      set_mode_accent()
      vim.cmd.redrawstatus()
      vim.cmd.redrawtabline()
    end,
  })
  vim.api.nvim_create_autocmd("ColorSchemePre", {
    group = group,
    callback = function()
      vim.api.nvim_clear_autocmds({ group = group })
    end,
  })
end

return M
