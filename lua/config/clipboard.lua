-- Registers stay separate from the system clipboard; <leader>y / <leader>p reach it.
--   SSH or Zellij  -> OSC 52 copy through the terminal (Alacritty puts it on the Windows clipboard).
--                     Alacritty won't answer OSC 52 paste requests, so paste falls back to the
--                     unnamed register; use Ctrl+Shift+V for text from Windows.
--   WSL            -> win32yank.exe
--   native Linux   -> Neovim's own detection (wl-copy, xclip, ...)

if vim.env.SSH_TTY or vim.env.SSH_CONNECTION or vim.env.ZELLIJ then
  local osc52 = require("vim.ui.clipboard.osc52")
  local function paste()
    return { vim.fn.split(vim.fn.getreg('"'), "\n"), vim.fn.getregtype('"') }
  end
  vim.g.clipboard = {
    name = "osc52",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = paste, ["*"] = paste },
  }
-- no executable() check: on WSL it walks the Windows PATH over /mnt/c (~75ms)
elseif vim.fn.has("wsl") == 1 then
  vim.g.clipboard = "win32yank"
end
