-- rice-noir — généré par ricectl.  Active-le avec :colorscheme rice-noir
vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then vim.cmd("syntax reset") end
vim.o.termguicolors = true
vim.o.background = "dark"
vim.g.colors_name = "rice-noir"

local c = {
  bg = "{{colors.bg}}", alt = "{{colors.bg_alt}}", fg = "{{colors.fg}}", dim = "{{colors.fg_dim}}",
  icon = "{{colors.icon}}", accent = "{{colors.accent}}", urgent = "{{colors.urgent}}",
  border = "{{colors.border_inactive}}",
  red = "{{term.red}}", green = "{{term.green}}", yellow = "{{term.yellow}}",
  blue = "{{term.blue}}", magenta = "{{term.magenta}}", cyan = "{{term.cyan}}",
}
local hl = function(g, o) vim.api.nvim_set_hl(0, g, o) end

hl("Normal", { fg = c.fg, bg = c.bg })
hl("NormalFloat", { fg = c.fg, bg = c.alt })
hl("FloatBorder", { fg = c.border, bg = c.alt })
hl("CursorLine", { bg = c.alt })
hl("CursorLineNr", { fg = c.accent, bold = true })
hl("LineNr", { fg = c.dim })
hl("SignColumn", { bg = c.bg })
hl("Visual", { bg = c.border })
hl("Search", { fg = c.bg, bg = c.icon })
hl("IncSearch", { fg = c.bg, bg = c.accent })
hl("StatusLine", { fg = c.fg, bg = c.alt })
hl("StatusLineNC", { fg = c.dim, bg = c.bg })
hl("WinSeparator", { fg = c.border })
hl("VertSplit", { fg = c.border })
hl("Pmenu", { fg = c.fg, bg = c.alt })
hl("PmenuSel", { fg = c.accent, bg = c.border })
hl("TabLine", { fg = c.dim, bg = c.bg })
hl("TabLineSel", { fg = c.accent, bg = c.alt })
hl("TabLineFill", { bg = c.bg })
hl("NonText", { fg = c.border })
hl("EndOfBuffer", { fg = c.bg })
hl("MatchParen", { fg = c.accent, bold = true, underline = true })

hl("Comment", { fg = c.dim, italic = true })
hl("Constant", { fg = c.yellow })
hl("String", { fg = c.green })
hl("Character", { fg = c.green })
hl("Number", { fg = c.yellow })
hl("Boolean", { fg = c.yellow })
hl("Identifier", { fg = c.fg })
hl("Function", { fg = c.blue })
hl("Statement", { fg = c.magenta })
hl("Keyword", { fg = c.magenta })
hl("Operator", { fg = c.icon })
hl("PreProc", { fg = c.cyan })
hl("Type", { fg = c.cyan })
hl("Special", { fg = c.accent })
hl("Delimiter", { fg = c.icon })
hl("Title", { fg = c.accent, bold = true })
hl("Todo", { fg = c.bg, bg = c.accent, bold = true })
hl("Error", { fg = c.urgent })
hl("ErrorMsg", { fg = c.urgent })
hl("WarningMsg", { fg = c.yellow })
hl("DiagnosticError", { fg = c.urgent })
hl("DiagnosticWarn", { fg = c.yellow })
hl("DiagnosticInfo", { fg = c.blue })
hl("DiagnosticHint", { fg = c.dim })
hl("DiffAdd", { fg = c.green })
hl("DiffChange", { fg = c.yellow })
hl("DiffDelete", { fg = c.red })
