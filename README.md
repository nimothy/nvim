# Sabine

A Neovim config of my own, themed on Sabine Wren from *Star Wars Rebels*: Mandalorian steel with graffiti paint.
It replaces LazyVim. Every plugin is one I chose, and the colorscheme, statusline, tabline, dashboard greetings and incremental selection are all handwritten.
It starts in about 35ms with 16 plugins.

![Dashboard: the Starbird, a greeting for the time of day, and startup time](assets/dashboard.png)

![Editing Lua with the explorer open, inlay hints and the mode-coloured statusline](assets/editor.png)

| Completion with docs | Picker with preview |
|---|---|
| ![blink.cmp completion menu and documentation in insert mode](assets/completion.png) | ![snacks file picker with a live preview](assets/picker.png) |

> [!WARNING]
> **This repo is public.** Before you commit, check that nothing in the change is:
>
> - an API key, token or password (AI keys especially, if an AI plugin ever gets added)
> - a work hostname, internal URL, server name or file path
> - anything from work: project names, code or config
>
> Commits here use `me@nimothy.com`, set in this repo's local git config.
> Before pushing, run `git log -p origin/main..` and read what's going out.

## What's in it

| Area | Tool |
|---|---|
| Plugins | Neovim's built-in `vim.pack`, pinned by `nvim-pack-lock.json` |
| Theme | `sabine` colorscheme. The cursor, cursor-line number, statusline and tabline take the mode's colour |
| Find, explore, dashboard, notifications, lazygit | [snacks.nvim](https://github.com/folke/snacks.nvim) |
| Completion | [blink.cmp](https://github.com/saghen/blink.cmp) |
| LSP | Built-in `vim.lsp` + [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig), servers installed by [mason](https://github.com/mason-org/mason.nvim) |
| Formatting | [conform.nvim](https://github.com/stevearc/conform.nvim), on save |
| Syntax | [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) (main branch) + textobjects |
| Editing | [flash](https://github.com/folke/flash.nvim), [mini.surround and mini.pairs](https://github.com/nvim-mini/mini.nvim) |
| Git | [gitsigns](https://github.com/lewis6991/gitsigns.nvim), lazygit |
| Diagnostics | [trouble](https://github.com/folke/trouble.nvim) |
| Search and replace | [grug-far](https://github.com/MagicDuck/grug-far.nvim) |
| Markdown | [render-markdown](https://github.com/MeanderingProgrammer/render-markdown.nvim) |
| Sessions | [persistence](https://github.com/folke/persistence.nvim) |
| AI | `cursor-agent` in a split on the right |
| Statusline, tabline | Handwritten, no plugin |

Languages: Lua, TypeScript/JavaScript, Python, Go, Rust, C/C++, C#, HTML/CSS, JSON, YAML, Terraform, Docker, Bash and Markdown.

## Setting up a new machine

### Requirements

| Need | Why |
|---|---|
| **Neovim 0.12+** | `vim.pack` and `vim.lsp.config` |
| `git`, `curl`, `tar`, `unzip`, `gzip` | Installing plugins and mason packages |
| A C compiler (`gcc` or `clang`) | Compiling treesitter parsers |
| **tree-sitter CLI 0.26.1+** | nvim-treesitter needs it. Install it from your package manager, **not npm** |
| `ripgrep`, `fd` | Picker, grep and search and replace |
| `lazygit` | `<leader>gg` |
| Node.js + npm | Mason installs the TypeScript, HTML, CSS, JSON, YAML, Bash and Docker servers, and prettier, through npm |
| Python 3 with `venv` | Mason installs basedpyright through pip |
| A **Nerd Font v3** in the terminal | Icons. Set it on the machine running the terminal: FiraCode Nerd Font Mono in Alacritty and Windows Terminal |
| A truecolor terminal with undercurl | Theme and diagnostics. Alacritty, Ghostty, WezTerm and Kitty all work |

Optional. Anything missing is skipped quietly:

| Need | For |
|---|---|
| .NET SDK | C# (`csharp-ls`, `csharpier`) |
| Go | `gopls`, `gofmt` |
| rustup | `rustfmt` (mason installs rust-analyzer itself) |
| Terraform | `terraform fmt` |
| [cursor-agent](https://cursor.com/cli) | `<leader>aa` |

**Fedora**

```sh
sudo dnf install neovim git gcc make curl unzip ripgrep fd-find lazygit tree-sitter-cli nodejs npm python3
```

**Ubuntu and Debian:** the packaged Neovim is usually too old, so install it from the [Neovim releases](https://github.com/neovim/neovim/releases) instead.
Install `tree-sitter` from its [releases](https://github.com/tree-sitter/tree-sitter/releases) and `lazygit` from [its repo](https://github.com/jesseduffield/lazygit#installation).
The `fd` package installs as `fdfind`, and snacks picks that up automatically.

### Clipboard

Neovim's registers stay separate from the system clipboard. `<leader>y` and `<leader>p` use the system clipboard, and `lua/config/clipboard.lua` works out how:

- **WSL:** `win32yank.exe` must be on the Windows `PATH`. It ships with Neovim for Windows, or install it with `winget install equalsraf.win32yank`.
- **SSH or Zellij:** OSC 52, so copying lands on the local machine's clipboard. Alacritty ignores OSC 52 paste requests, so paste from the local machine with the terminal's own paste key.
- **Native Linux:** Neovim's own detection. Install `wl-clipboard` (Wayland) or `xclip` (X11).

### Install

```sh
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null   # if there's an old config
git clone <this repo> ~/.config/nvim
nvim
```

The first launch takes a minute or two:

1. vim.pack clones the plugins at the commits pinned in `nvim-pack-lock.json`.
2. Treesitter compiles about 35 parsers.
3. Mason installs the language servers and formatters in the background, with a notification for each.

Once mason has finished, restart Neovim. Run `:checkhealth` if anything looks wrong.

### Keeping up to date

- **Update plugins:** press `u` on the dashboard or run `:lua vim.pack.update()`. Review the changes, then `:write` to apply them. Commit the updated `nvim-pack-lock.json`.
- **Update language servers:** `:Mason`, then `U`.
- **Remove a plugin:** delete it from `lua/config/pack.lua`, delete its setup file, then run `:lua vim.pack.del({ "name" })`.

## Layout

```text
init.lua                  load order
colors/sabine.lua         :colorscheme sabine
lua/sabine/
  palette.lua             every colour, and which colour each mode uses
  init.lua                highlight groups
  greetings.lua           dashboard greetings, your name and callsign
lua/config/
  pack.lua                the plugin list (the only place plugins are added)
  options.lua             vim.opt, cursor shapes
  keymaps.lua             global keymaps
  autocmds.lua            yank flash, indentation per language, ...
  clipboard.lua           WSL / SSH / Zellij / native clipboard
  statusline.lua          handwritten statusline
  tabline.lua             handwritten buffer line + <leader>b jumps
  agent.lua               cursor-agent split
lua/plugins/              one file of setup per plugin or area
assets/                   README screenshots
```

## Keys worth knowing

The leader key is `Space`. Press it and wait to see which-key's list of everything.
Most keys match LazyVim.

| Keys | Does |
|---|---|
| `<leader><space>` / `<leader>ff` | Find files |
| `<leader>/` | Grep |
| `<leader>,` | Buffers |
| `<leader>e` | Explorer |
| `<leader>sr` / `<leader>sR` | Search and replace (grug-far) / resume the last search |
| `<leader>sk` | Search all keymaps |
| `<leader>b1`–`b9`, `b0` | Jump to a buffer in the tabline (`b0` is the last) |
| `Shift+h` / `Shift+l`, `<leader>bh` / `bl` | Previous / next buffer |
| `<leader>bd` | Close the buffer |
| `<leader>wh/j/k/l` | Move between windows (`Ctrl+h/j/k/l` too, unless Zellij takes them) |
| `gd`, `gr`, `gI`, `gy`, `K` | Definition, references, implementation, type, hover |
| `<leader>ca`, `<leader>cr`, `<leader>cf` | Code action, rename, format |
| `<leader>xx` | Diagnostics (trouble) |
| `<leader>gg` | Lazygit |
| `]h` / `[h`, `<leader>gh…` | Git hunks: jump, stage, reset, preview, blame |
| `s` / `S` | Flash jump / treesitter select |
| `gsa`, `gsd`, `gsr` | Add, delete or replace surroundings |
| `Enter` / `Backspace` | Grow / shrink the selection by syntax node |
| `af`, `if`, `ac`, `ic`, `aa`, `ia` | Function, class and argument textobjects (`]f`, `[f` and so on to jump) |
| `<leader>aa`, `Alt+a` | Toggle cursor-agent |
| `<leader>af` / `<leader>as` | Send the file / selection to the agent as `@path:lines` |
| `<leader>qs` / `<leader>ql` | Restore this directory's session / the last session |
| `<leader>u…` | Toggles: wrap, spell, diagnostics, inlay hints, format on save, markdown rendering |
| `Ctrl+/` | Terminal |

## Making it yours

- **Colours:** `lua/sabine/palette.lua`. The `modes` table chooses which colour each mode uses.
- **Greetings:** `lua/sabine/greetings.lua`. Each one is a line of `{ before, who, after }`. There are pools for each time of day, weekday extras, and special dates that take over the whole day.
- **Name and callsign:** at the top of `greetings.lua`.
- **Agent command:** `M.cmd` in `lua/config/agent.lua`.
- **Indentation per language:** `lua/config/autocmds.lua`. A project's `.editorconfig` still wins.
- **Language servers:** the `servers` table in `lua/plugins/lsp.lua`, using lspconfig names mapped to mason packages.

Files use LF line endings, which `.gitattributes` enforces.
