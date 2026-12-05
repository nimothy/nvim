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

Languages: Lua, TypeScript/JavaScript, Python, Go, Rust, C/C++, C#, HTML/CSS, JSON, YAML, Nix, Terraform, Docker, Bash and Markdown.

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
| Nix | `nixd` and `nixfmt`. Mason does not ship `nixd`, so install both yourself |
| [cursor-agent](https://cursor.com/cli) | `<leader>aa` |
| ImageMagick, and Kitty, Ghostty or WezTerm | Images in the picker preview, image files, and Markdown. See [Images](#images) |

### Quick setup

Install the requirements, then follow [Install](#install). Each block covers everything in the first table, plus a clipboard tool.

**Fedora**

```sh
sudo dnf install neovim git gcc make curl unzip ripgrep fd-find lazygit tree-sitter-cli nodejs npm python3 wl-clipboard ImageMagick
```

**Ubuntu and Debian**

The packaged Neovim, tree-sitter and lazygit are too old or missing, so they come from their GitHub releases (x86_64 shown; use the `arm64` builds on ARM).

```sh
sudo apt update
sudo apt install -y git gcc make curl unzip ripgrep fd-find nodejs npm python3-venv wl-clipboard xclip imagemagick

# Neovim 0.12+
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64 && sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim

# tree-sitter CLI
curl -L https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz | gunzip > tree-sitter
sudo install -m 755 tree-sitter /usr/local/bin/

# lazygit
LAZYGIT_VERSION=$(curl -s https://api.github.com/repos/jesseduffield/lazygit/releases/latest | grep -Po '"tag_name": *"v\K[^"]*')
curl -Lo lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/download/v${LAZYGIT_VERSION}/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"
tar xf lazygit.tar.gz lazygit && sudo install lazygit /usr/local/bin/
```

The `fd` package installs as `fdfind`, and snacks picks that up automatically.

**NixOS**

Needs NixOS 26.05 or unstable: 25.11 ships Neovim 0.11 and tree-sitter 0.25, which are too old.
Add this to `configuration.nix` and run `sudo nixos-rebuild switch`:

```nix
environment.systemPackages = with pkgs; [
  neovim git gcc gnumake curl unzip ripgrep fd lazygit tree-sitter nodejs python3 wl-clipboard imagemagick
];

# Mason downloads prebuilt language servers and formatters, which expect a normal
# Linux dynamic loader. nix-ld provides one.
programs.nix-ld.enable = true;
```

Anything already on `PATH` is used instead of installing it with mason, so you can put language servers in that list too (for example `lua-language-server`, `rust-analyzer`, `basedpyright`).
If home-manager manages `~/.config/nvim`, point it at this repo or leave that path out of home-manager.

To try it on a machine with Nix, without touching an existing `~/.config/nvim`:

```sh
nix run github:nimothy/nvim
```

That puts Neovim, `nixd`, `nixfmt`, and the other tools on `PATH`, and uses `~/.config/sabine`. The first launch still clones the plugins and builds the parsers.

### Clipboard

Neovim's registers stay separate from the system clipboard. `<leader>y` and `<leader>p` use the system clipboard, and `lua/config/clipboard.lua` works out how:

- **WSL:** `win32yank.exe` must be on the Windows `PATH`. It ships with Neovim for Windows, or install it with `winget install equalsraf.win32yank`.
- **SSH or Zellij:** OSC 52, so copying lands on the local machine's clipboard. Alacritty ignores OSC 52 paste requests, so paste from the local machine with the terminal's own paste key.
- **Native Linux:** Neovim's own detection. Install `wl-clipboard` (Wayland) or `xclip` (X11).

### Images

[snacks.image](https://github.com/folke/snacks.nvim/blob/main/docs/image.md) shows images in the picker preview, when you open an image file, and in Markdown.
The terminal has to draw them, so it only works in a terminal with the Kitty graphics protocol:

- **Kitty and Ghostty:** everything, including images inline in Markdown.
- **WezTerm:** previews, image files and floating images over Markdown links, but not inline.
- **Alacritty, Windows Terminal and Zellij:** no images. Nothing breaks: image files open as plain buffers.

Inside tmux, snacks turns on `allow-passthrough` itself. Run `:checkhealth snacks` to see what it found.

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
| `<leader>fn`, `<leader>cR` | New file, rename the current file (updates imports via LSP) |
| `]e` / `[e`, `]w` / `[w` | Next / previous error, warning |
| `<leader>.` / `<leader>S` | Scratch buffer / pick a scratch buffer |
| `<leader>uz` / `<leader>uZ` | Zen mode / zoom the window |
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

## License

Copyright (C) 2026 Nim Anderson

[GPL-3.0-or-later](LICENSE). You can use, change and share this config, but anything you distribute that's built from it has to stay under the GPL, with its source available.
The plugins it installs keep their own licenses.

Sabine Wren, the Starbird and *Star Wars Rebels* belong to Lucasfilm. This is a fan project with no connection to them.
