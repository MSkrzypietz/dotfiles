-- Language intelligence: treesitter highlighting, LSP, completion, formatting.

return {
  -- Proper syntax highlighting.
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({ install_dir = vim.fn.stdpath("data") .. "/site" })
      require("nvim-treesitter").install({
        "go",
        "gomod",
        "gowork",
        "lua",
        "vim",
        "vimdoc",
        "query",
        "markdown",
        "markdown_inline",
        "typescript",
        "tsx",
        "javascript",
      })
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })
    end,
  },

  -- Language servers: gopls (Go), ts_ls (TS/JS), lua_ls (this config).
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    config = function()
      -- ts_ls: enable hovers that can expand abbreviated types when requested.
      vim.lsp.config("ts_ls", {
        init_options = { supportsHoverVerbosity = true },
      })

      -- gopls: staticcheck gives GoLand-like inspections.
      vim.lsp.config("gopls", {
        settings = {
          gopls = {
            staticcheck = true,
            completeUnimported = true,
            usePlaceholders = true,
            analyses = { unusedparams = true, unusedwrite = true, nilness = true },
          },
        },
      })

      -- lua_ls: understands the Neovim API while editing this config.
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            workspace = { checkThirdParty = false, library = vim.api.nvim_get_runtime_file("", true) },
          },
        },
      })

      -- Only enable servers whose binaries exist, so missing tools don't spam errors.
      -- Some server configs (e.g. ts_ls) define `cmd` as a function instead of a
      -- command table, so name the executable to check for those.
      local cmd_overrides = { ts_ls = "typescript-language-server" }
      local servers = { "gopls", "ts_ls", "lua_ls" }
      vim.lsp.enable(
        vim
          .iter(servers)
          :filter(function(name)
            local cmd = vim.lsp.config[name] and vim.lsp.config[name].cmd
            local exe = type(cmd) == "table" and cmd[1] or cmd_overrides[name]
            return exe ~= nil and vim.fn.executable(exe) == 1
          end)
          :totable()
      )

      -- Like vim.lsp.buf.hover(), but ask ts_ls for expanded types so hovering
      -- an interface shows its fields and methods.
      local function hover()
        local bufnr = vim.api.nvim_get_current_buf()
        local ts_client = vim
          .iter(vim.lsp.get_clients({ bufnr = bufnr }))
          :filter(function(c)
            return c.name == "ts_ls" and c:supports_method("textDocument/hover", bufnr)
          end)
          :next()
        if not ts_client then
          return vim.lsp.buf.hover()
        end
        local params = vim.lsp.util.make_position_params(0, ts_client.offset_encoding)
        params.verbosityLevel = 1
        ts_client:request("textDocument/hover", params, vim.lsp.handlers.hover, bufnr)
      end

      -- Buffer-local keymaps, set when a language server attaches.
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp_keymaps", { clear = true }),
        callback = function(event)
          local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = event.buf, desc = desc })
          end

          map("gd", vim.lsp.buf.definition, "Go to definition")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")
          map("gI", vim.lsp.buf.implementation, "Go to implementation")
          map("gr", function()
            require("telescope.builtin").lsp_references()
          end, "References")
          map("K", hover, "Show docs")
          map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")

          -- Inlay hints (inline parameter names, like GoLand).
          vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
          map("<leader>uh", function()
            vim.lsp.inlay_hint.enable(
              not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }),
              { bufnr = event.buf }
            )
          end, "Toggle inlay hints")
        end,
      })
    end,
  },

  -- Autocomplete (Tab to accept, like an IDE).
  {
    "saghen/blink.cmp",
    version = "1.*",
    opts = {
      keymap = { preset = "super-tab" },
    },
  },

  -- Formatting: goimports (falls back to gofmt, then gopls) and prettier on save.
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      { "<leader>cf", function()
        require("conform").format({ async = true, lsp_format = "fallback" })
      end, desc = "Format buffer" },
    },
    opts = {
      formatters_by_ft = {
        go = { "goimports", "gofmt" },
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
      },
      -- Auto-format on save when the formatter for that filetype is installed;
      -- other filetypes only format via <leader>cf.
      format_on_save = function(bufnr)
        local exe = ({
          go = "gofmt",
          javascript = "prettier",
          javascriptreact = "prettier",
          typescript = "prettier",
          typescriptreact = "prettier",
        })[vim.bo[bufnr].filetype]
        if exe and vim.fn.executable(exe) == 1 then
          return { timeout_ms = 500, lsp_format = "fallback" }
        end
        return false
      end,
    },
  },
}
