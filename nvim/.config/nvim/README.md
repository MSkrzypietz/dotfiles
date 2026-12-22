# Neovim config

A lean, exploration-first Neovim setup — for reading code, making small edits,
and formatting, while agents do the heavy lifting. Ported from my `.ideavimrc`.

## Requirements

- **Neovim ≥ 0.11** (validated on 0.13)
- **git**
- **tree-sitter CLI (0.26.1+)** and a **C compiler** — treesitter parsers are built
  from source on first start:
  - macOS: `brew install tree-sitter`
  - Arch: `sudo pacman -S tree-sitter`
  - Debian/Ubuntu: no distro package — take a binary from
    [tree-sitter releases](https://github.com/tree-sitter/tree-sitter/releases)
    (`tree-sitter-linux-x64.gz`, put it on your PATH as `tree-sitter`)
    or `cargo install tree-sitter-cli`
  - the C compiler is also used by the telescope-fzf-native build
- a **Nerd Font** (e.g. JetBrainsMono Nerd Font) — icons in the file tree & statusline:

  ```bash
  mkdir -p ~/.local/share/fonts && cd ~/.local/share/fonts
  curl -LO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz
  tar xf JetBrainsMono.tar.xz && fc-cache -fv
  ```

  (Arch: `pacman -S ttf-jetbrains-mono-nerd`, macOS: `brew install --cask font-jetbrains-mono-nerd-font`.)
  Then set your terminal's font to **JetBrainsMono Nerd Font Mono** — broken icons simply
  mean the terminal isn't using a Nerd Font yet.
- clipboard provider on Linux: `xclip` / `xsel` / `wl-clipboard`

Language servers are auto-detected — the config skips any that aren't installed:

```bash
# Go (LSP + formatter)
go install golang.org/x/tools/cmd/gopls@latest
go install golang.org/x/tools/cmd/goimports@latest

# TypeScript / JavaScript (ts_ls requires TypeScript < 7 for now)
npm i -g typescript@6 typescript-language-server

# Lua (optional — editing this config itself)
# https://github.com/LuaLS/lua-language-server
```

## Install

```bash
ln -s ~/dotfiles/nvim/.config/nvim ~/.config/nvim
```

First start installs all plugins automatically. Run `:checkhealth` to verify.

## Layout

```
init.lua                 bootstrap: leader, config modules, lazy.nvim
lua/config/options.lua   settings (ported from .ideavimrc)
lua/config/keymaps.lua   mappings (ported from .ideavimrc + essentials)
lua/config/autocmds.lua  yank highlight, cursor restore, close-with-q
lua/config/cheatsheet.lua shortcut helper popup (reads this README)
lua/plugins/editor.lua   telescope (fuzzy finder), flash (motions), gitsigns, neogit + diffview (git UI)
lua/plugins/ui.lua       catppuccin, lualine, neo-tree file tree
lua/plugins/lsp.lua      treesitter, LSP servers, blink.cmp, conform.nvim
```

## Cheat sheet

Ported from `.ideavimrc`:

| Key            | Action                                          |
| -------------- | ----------------------------------------------- |
| `<leader>`     | Space                                           |
| `J`            | join lines, cursor stays in place               |
| `<C-d>`/`<C-u>`| half-page jump, cursor centered                 |
| `n`/`N`        | next/prev match, centered                       |
| `<leader>y`/`Y`| yank to system clipboard                        |
| `<leader>d`    | delete without clobbering the register          |
| `<leader>p`    | paste over selection, keep register (visual)    |
| `<C-/>`        | toggle comment                                  |
| `<C-c>`        | escape (insert mode)                            |
| `<C-k>`        | show error under cursor                         |

New, for exploration:

| Key            | Action                                          |
| -------------- | ----------------------------------------------- |
| `<C-p>`        | find files (GoLand muscle memory)               |
| `<leader>ff`   | find files                                       |
| `<leader>fg`   | live grep in project                            |
| `<leader>fl`   | fuzzy search lines in current file              |
| `<leader>fs`   | document symbols (functions, types, ...)        |
| `<leader>fd`   | all diagnostics                                  |
| `<leader>fb`   | buffers / `<leader>fr` recent files              |
| `<leader>e` or `<A-1>` | file tree (neo-tree)                    |
| `gd` / `gD` / `gI` | go to definition / declaration / implementation |
| `gr`           | references                                       |
| `K`            | docs under cursor                                |
| `<leader>rn`   | rename symbol                                    |
| `<leader>ca`   | code action                                      |
| `<leader>cf`   | format buffer (Go and TS/JS also format on save) |
| `<leader>gg`   | git status (Neogit: `s` stage, `c` commit, `?` help) |
| `<leader>gc`   | git commit                                       |
| `<leader>gp`   | git push                                         |
| `s` / `S`      | flash: jump to any visible spot / treesitter node |
| `<S-h>`/`<S-l>`| prev/next buffer                                 |
| `[d` / `]d`    | prev/next diagnostic                             |
| `<leader>?`    | show this shortcut cheat sheet                   |
| `<Esc>`        | clear search highlight                           |

## Extending

Add a plugin spec to any file in `lua/plugins/` (or a new file there — they're
auto-imported). For example, to add Lua formatting with StyLua: install it and
add `lua = { "stylua" }` to `formatters_by_ft` (and `lua = "stylua"` to the
auto-format map) in `lua/plugins/lsp.lua`.
