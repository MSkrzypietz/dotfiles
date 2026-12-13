-- Options ported from .ideavimrc, plus a few sane defaults.

local opt = vim.opt

-- From .ideavimrc -------------------------------------------------------------
opt.clipboard = "unnamedplus" -- share the system clipboard
opt.number = true
opt.relativenumber = true

opt.incsearch = true -- show matches while typing the search
opt.ignorecase = true -- search case-insensitively...
opt.smartcase = true -- ...unless it contains capitals
opt.gdefault = true -- :s/foo/bar/ replaces all matches in the line

opt.scrolloff = 8 -- keep 8 lines of context around the cursor
opt.belloff = "all" -- was `set visualbell`: just stay silent

-- Sane defaults ---------------------------------------------------------------
opt.termguicolors = true -- 24-bit color, required by catppuccin
opt.cursorline = true
opt.signcolumn = "yes" -- no text jumping when diagnostics appear
opt.updatetime = 200 -- snappier diagnostics and git signs
opt.undofile = true -- persistent undo history across restarts
opt.splitbelow = true
opt.splitright = true
opt.mouse = "a" -- mouse scroll/click works like in an IDE
