local augroup = vim.api.nvim_create_augroup

-- Brief highlight flash on yank (replaces the highlightedyank plugin).
-- #268bd2 matches g:highlightedyank_highlight_color from .ideavimrc.
local function set_yank_hl()
  vim.api.nvim_set_hl(0, "YankHighlight", { bg = "#268bd2" })
end
set_yank_hl()
-- Re-apply after a colorscheme clears it.
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_yank_hl })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("yank_highlight", { clear = true }),
  callback = function()
    vim.highlight.on_yank({ higroup = "YankHighlight", timeout = 180 })
  end,
})

-- Reopen files at the last cursor position.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup("cursor_restore", { clear = true }),
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 1 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      vim.api.nvim_win_set_cursor(0, mark)
    end
  end,
})

-- Close these window types with `q`.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q", { clear = true }),
  pattern = { "help", "qf", "man", "lspinfo", "checkhealth" },
  callback = function(args)
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = args.buf, desc = "Close window" })
  end,
})
