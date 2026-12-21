-- Neovim config for exploration-first editing (agent does the heavy lifting).
--
-- Layout:
--   lua/config/options.lua  — settings ported from .ideavimrc
--   lua/config/keymaps.lua  — muscle-memory mappings + essentials
--   lua/config/autocmds.lua — yank highlight, cursor restore, ...
--   lua/plugins/*.lua       — lazy.nvim specs, one file per area

-- Leader must be set before plugins load so <leader> mappings work.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")
require("config.autocmds")

-- Bootstrap lazy.nvim --------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({ { "Failed to clone lazy.nvim:\n" .. out, "ErrorMsg" } }, true, {})
  end
end
vim.opt.rtp:prepend(lazypath)

-- lazy.nvim resets runtimepath and guesses Neovim's lib dir itself, which on
-- some distros (e.g. Ubuntu with an empty /usr/lib64) misses /usr/lib/nvim
-- and its bundled treesitter parsers. Add the real dir back explicitly.
local nvim_lib = (function()
  local root = vim.fn.fnamemodify(vim.v.progpath, ":p:h:h")
  for _, rel in ipairs({ "/lib/nvim", "/lib64/nvim" }) do
    local path = root .. rel
    if vim.uv.fs_stat(path) then
      return path
    end
  end
end)()

require("lazy").setup({
  spec = { { import = "plugins" } },
  install = { colorscheme = { "catppuccin", "habamax" } },
  checker = { enabled = false },
  change_detection = { notify = false },
  rocks = { enabled = false }, -- no plugin here needs luarocks
  performance = {
    rtp = {
      paths = nvim_lib and { nvim_lib } or {},
    },
  },
})
