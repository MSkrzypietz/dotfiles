-- Muscle-memory mappings ported from .ideavimrc, plus exploration essentials.

local map = vim.keymap.set

-- Moving around ----------------------------------------------------------------
map("n", "J", "mzJ`z") -- join lines, keep the cursor in place
map("n", "<C-d>", "<C-d>zz") -- half-page jumps, keep the cursor centered
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv") -- search jumps, keep the match centered
map("n", "N", "Nzzzv")
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- Buffers ----------------------------------------------------------------------
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Close buffer" })

-- Registers --------------------------------------------------------------------
-- unnamedplus already syncs yanks with the system clipboard;
-- these stay purely for muscle memory.
map("n", "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map("v", "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map("n", "<leader>Y", '"+Y', { desc = "Yank line to system clipboard" })

map("n", "<leader>d", '"_d', { desc = "Delete without clobbering the register" })
map("v", "<leader>d", '"_d', { desc = "Delete without clobbering the register" })
map("x", "<leader>p", '"_dP', { desc = "Paste over selection, keep register" })

-- Comments (built-in gc operator; was <Action>(Commentary)) ---------------------
-- Most terminals send <C-/> as <C-_, so bind both spellings.
map("n", "<C-/>", "gcc", { remap = true, desc = "Toggle comment" })
map("v", "<C-/>", "gc", { remap = true, desc = "Toggle comment" })
map("n", "<C-_>", "gcc", { remap = true, desc = "Toggle comment" })
map("v", "<C-_>", "gc", { remap = true, desc = "Toggle comment" })

-- Misc from .ideavimrc ---------------------------------------------------------
map("i", "<C-c>", "<Esc>")
map("n", "Q", "<nop>")

map("n", "<leader>?", function()
  require("config.cheatsheet").toggle()
end, { desc = "Show keymap cheat sheet" })

-- Diagnostics (replaces <Action>(ShowErrorDescription)) ------------------------
map("n", "<C-k>", vim.diagnostic.open_float, { desc = "Show error under cursor" })
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })
