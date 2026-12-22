-- Looks: colorscheme, statusline, file tree.

-- NERDTree-style first/last sibling jumps for neo-tree. At the edge of the
-- current directory, keep walking through the parent's siblings until an open
-- directory with children is found, then land on its first/last child.
local function jump_sibling(state, direction)
  local node = state.tree:get_node()
  if not node then
    return
  end

  local parent_id = node:get_parent_id()
  local siblings = state.tree:get_nodes(parent_id)
  local index
  for i, sibling in ipairs(siblings) do
    if sibling:get_id() == node:get_id() then
      index = i
      break
    end
  end
  if not index then
    return
  end

  local renderer = require("neo-tree.ui.renderer")
  local focus = function(target)
    renderer.focus_node(state, target:get_id())
  end

  if direction == "last" and index < #siblings then
    focus(siblings[#siblings])
    return
  elseif direction == "first" and index > 1 then
    focus(siblings[1])
    return
  end

  if not parent_id then
    return
  end
  local parent = state.tree:get_node(parent_id)
  if not parent then
    return
  end

  local uncles = state.tree:get_nodes(parent:get_parent_id())
  local parent_index
  for i, uncle in ipairs(uncles) do
    if uncle:get_id() == parent:get_id() then
      parent_index = i
      break
    end
  end
  if not parent_index then
    return
  end

  local step = direction == "last" and 1 or -1
  local i = parent_index + step
  while i >= 1 and i <= #uncles do
    local candidate = uncles[i]
    if candidate:is_expanded() and candidate:has_children() then
      local children = state.tree:get_nodes(candidate:get_id())
      if #children > 0 then
        focus(direction == "last" and children[#children] or children[1])
        return
      end
    end
    i = i + step
  end
end

return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      integrations = {
        neogit = true,
        diffview = true,
      },
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {},
  },

  -- File tree (NERDTree / GoLand project drawer replacement).
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    cmd = "Neotree",
    keys = {
      { "<leader>e", "<cmd>Neotree toggle<cr>", desc = "File tree" },
      { "<A-1>", "<cmd>Neotree toggle<cr>", desc = "File tree (GoLand muscle memory)" },
    },
    opts = {
      close_if_last_window = true,
      window = { width = 30 },
      filesystem = {
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
        window = {
          mappings = {
            ["J"] = {
              function(state)
                jump_sibling(state, "last")
              end,
              desc = "Jump to last sibling at this level",
            },
            ["K"] = {
              function(state)
                jump_sibling(state, "first")
              end,
              desc = "Jump to first sibling at this level",
            },
          },
        },
      },
    },
  },
}
