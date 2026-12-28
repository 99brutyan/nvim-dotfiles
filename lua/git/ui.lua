-- Windows, colors and text drawing for the git history
local M = {}
local api = vim.api

M.ns = api.nvim_create_namespace "git_history"

local colors = {
  Lane1 = { fg = "#548AF7" },
  Lane2 = { fg = "#C77DBB" },
  Lane3 = { fg = "#2AACB8" },
  Lane4 = { fg = "#CF8E6D" },
  Lane5 = { fg = "#6AAB73" },
  Text = { fg = "#DFE1E5" },
  Bold = { fg = "#FFFFFF", bold = true },
  Dim = { fg = "#868A91" },
  Title = { fg = "#DFE1E5", bold = true },
  Border = { fg = "#393B40" },
  Active = { fg = "#548AF7" },
  Selection = { bg = "#2E436E" },
  -- labels in the log
  Head = { fg = "#F2C55C", bold = true },
  Branch = { fg = "#6AAB73" },
  Remote = { fg = "#C77DBB" },
  Tag = { fg = "#A8ADBD" },
  -- file names by status
  FileA = { fg = "#73BD79" },
  FileM = { fg = "#70AEFF" },
  FileD = { fg = "#868A91", strikethrough = true },
  FileR = { fg = "#70AEFF" },
  -- changed blocks
  Number = { fg = "#6F737A" },
  AddLine = { bg = "#253B2E" },
  AddWord = { bg = "#3D7A4E" },
  AddSign = { fg = "#6AAB73", bold = true },
  DelLine = { bg = "#43302F" },
  DelWord = { bg = "#8A4442" },
  DelSign = { fg = "#E06C67", bold = true },
}

function M.set_colors()
  for name, hl in pairs(colors) do
    api.nvim_set_hl(0, "GitTree" .. name, hl)
  end
end

-- cut or pad text to an exact width on screen
function M.fit(text, width)
  local w = api.nvim_strwidth(text)
  if w > width then
    local n = math.min(vim.fn.strchars(text), width)
    repeat
      n = n - 1
      text = vim.fn.strcharpart(text, 0, n)
    until api.nvim_strwidth(text) <= width - 1 or n <= 0
    text = text .. "…"
    w = api.nvim_strwidth(text)
  end
  return text .. (" "):rep(width - w)
end

-- lines are lists of { text, highlight } pieces
function M.write(buf, lines)
  local text, marks = {}, {}
  for i, pieces in ipairs(lines) do
    local parts, col = {}, 0
    for _, p in ipairs(pieces) do
      parts[#parts + 1] = p[1]
      if p[2] and #p[1] > 0 then
        marks[#marks + 1] = { i - 1, col, col + #p[1], "GitTree" .. p[2] }
      end
      col = col + #p[1]
    end
    text[i] = table.concat(parts)
  end
  vim.bo[buf].modifiable = true
  api.nvim_buf_clear_namespace(buf, M.ns, 0, -1)
  api.nvim_buf_set_lines(buf, 0, -1, false, text)
  for _, m in ipairs(marks) do
    api.nvim_buf_set_extmark(buf, M.ns, m[1], m[2], { end_col = m[3], hl_group = m[4] })
  end
  vim.bo[buf].modifiable = false
end

function M.file_icon(name)
  return (require("nvim-web-devicons").get_icon(name, nil, { default = true })) .. " "
end

-- positions of the three windows; no file list when the screen is narrow
function M.layout(name)
  local width, height = vim.o.columns - 4, vim.o.lines - 3
  local top = math.max(5, math.floor((height - 4) * 0.42))
  local detail = vim.o.columns >= 110 and math.min(60, math.floor(width * 0.34)) or 0
  local base = { relative = "editor", border = "rounded", title_pos = "left" }
  local list = vim.tbl_extend("force", base, {
    row = 0,
    col = 1,
    height = top,
    width = width - (detail > 0 and detail + 2 or 0),
    title = " Log: " .. name .. " ",
  })
  local blocks = vim.tbl_extend("force", base, {
    row = top + 2,
    col = 1,
    height = math.max(3, height - top - 4),
    width = width,
    title = " Changes ",
    footer_pos = "center",
    footer = " F7 / Shift+F7 change   J / K file   Tab panel   Enter side by side   / search   q close ",
  })
  return list,
    blocks,
    detail > 0 and vim.tbl_extend("force", base, {
      row = 0,
      col = list.width + 3,
      height = top,
      width = detail,
      title = " Changed files ",
    })
end

local HIGHLIGHTS = "CursorLine:GitTreeSelection,FloatTitle:GitTreeTitle,FloatFooter:GitTreeDim,FloatBorder:"

function M.set_active(win, active)
  vim.wo[win].winhighlight = HIGHLIGHTS .. (active and "GitTreeActive" or "GitTreeBorder")
end

function M.open_window(config, enter)
  local buf = api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].tabstop = 4
  local win = api.nvim_open_win(buf, enter, config)
  local wo = vim.wo[win]
  wo.number, wo.relativenumber, wo.signcolumn, wo.foldcolumn = false, false, "no", "0"
  wo.wrap, wo.cursorline, wo.cursorlineopt = false, enter, "line"
  M.set_active(win, enter)
  return { buf = buf, win = win }
end

return M
