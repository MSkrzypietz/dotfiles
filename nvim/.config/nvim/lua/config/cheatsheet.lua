-- Shortcut helper: renders the README cheat sheet tables in a floating window.

local M = {}

local state = { win = nil, buf = nil }

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function strip_markdown(s)
  return (s:gsub("`", ""))
end

local function read_sections()
  local path = vim.fn.stdpath("config") .. "/README.md"
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok then
    return nil, "could not read " .. path
  end

  local sections = {}
  local in_sheet = false
  local current = nil

  for _, line in ipairs(lines) do
    if not in_sheet then
      if line:match("^##%s+Cheat sheet%s*$") then
        in_sheet = true
      end
    elseif line:match("^##%s") or line:match("^#%s") then
      break
    elseif line:match("^%s*|") then
      local inner = trim(line):gsub("^|", ""):gsub("|$", "")
      local key, action = inner:match("^([^|]*)|(.*)$")
      if key and action then
        key = strip_markdown(trim(key))
        action = strip_markdown(trim(action))
        local is_separator = key:gsub(":", ""):match("^%-+$") ~= nil
        local is_header = key:lower() == "key" and action:lower() == "action"
        if key ~= "" and not is_separator and not is_header then
          if not current then
            current = { rows = {} }
            table.insert(sections, current)
          end
          table.insert(current.rows, { key = key, action = action })
        end
      end
    elseif line:match("%S") then
      local title = strip_markdown(trim(line)):gsub(":%s*$", "")
      if title ~= "" then
        current = { title = title, rows = {} }
        table.insert(sections, current)
      end
    end
  end

  local has_rows = false
  for _, section in ipairs(sections) do
    if #section.rows > 0 then
      has_rows = true
      break
    end
  end
  if not has_rows then
    return nil, "no shortcuts found under '## Cheat sheet' in " .. path
  end

  return sections
end

local function render(sections)
  local key_width = 0
  for _, section in ipairs(sections) do
    for _, row in ipairs(section.rows) do
      key_width = math.max(key_width, vim.fn.strdisplaywidth(row.key))
    end
  end

  local lines = {}
  for _, section in ipairs(sections) do
    if #section.rows > 0 then
      if #lines > 0 then
        table.insert(lines, "")
      end
      if section.title then
        table.insert(lines, section.title)
      end
      for _, row in ipairs(section.rows) do
        local padding = string.rep(" ", key_width - vim.fn.strdisplaywidth(row.key))
        table.insert(lines, "  " .. row.key .. padding .. "   " .. row.action)
      end
    end
  end
  return lines
end

local function close_float()
  local win = state.win
  state.win = nil
  state.buf = nil
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_close(win, true)
  end
end

local function open_float(lines)
  local content_width = 0
  for _, line in ipairs(lines) do
    content_width = math.max(content_width, vim.fn.strdisplaywidth(line))
  end

  local cols, rows = vim.o.columns, vim.o.lines
  local max_width = math.max(1, cols - 4)
  local width = math.min(content_width + 2, max_width)
  local max_height = math.max(1, math.min(math.floor(rows * 0.8), rows - 4))
  local height = math.min(#lines, max_height)
  local row = math.max(0, math.floor((rows - height - 2) / 2))
  local col = math.max(0, math.floor((cols - width - 2) / 2))

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buflisted = false
  vim.bo[buf].bufhidden = "wipe"
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].readonly = true

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = " Keymap cheat sheet ",
    title_pos = "center",
    footer = " q / Esc / <leader>? close ",
    footer_pos = "center",
  })

  vim.wo[win].wrap = width < content_width + 2
  vim.wo[win].linebreak = true

  vim.keymap.set("n", "q", close_float, {
    buffer = buf,
    nowait = true,
    silent = true,
    desc = "Close cheat sheet",
  })
  vim.keymap.set("n", "<Esc>", close_float, {
    buffer = buf,
    nowait = true,
    silent = true,
    desc = "Close cheat sheet",
  })

  state.win = win
  state.buf = buf
end

function M.toggle()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    close_float()
    return
  end

  local sections, err = read_sections()
  if not sections then
    vim.notify("Cheat sheet: " .. err, vim.log.levels.WARN)
    return
  end

  open_float(render(sections))
end

return M
