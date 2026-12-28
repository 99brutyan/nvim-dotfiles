-- Turns two versions of a file into changed blocks: added, changed and deleted
-- lines with syntax colors, and the exact changed words highlighted.
local M = {}

local CONTEXT = 3 -- unchanged lines shown around a block
local MAX_ROWS = 3000
local MAX_BYTES = 500000

local function split(text)
  local lines = vim.split((text:gsub("\r\n", "\n")), "\n", { plain = true })
  if lines[#lines] == "" then
    lines[#lines] = nil
  end
  return lines
end

-- syntax colors for the given line ranges: { [line] = { { from, to, group }, ... } }
local function syntax(text, lines, path, ranges)
  local out = {}
  if #ranges == 0 or #text > MAX_BYTES then
    return out
  end
  local ft = vim.filetype.match { filename = path, contents = lines }
  local lang = ft and vim.treesitter.language.get_lang(ft)
  if not lang then
    return out
  end

  local function read_tree(tree, ltree, first, last)
    local name_of = ltree:lang()
    local query = vim.treesitter.query.get(name_of, "highlights")
    if not query then
      return
    end
    for id, node in query:iter_captures(tree:root(), text, first, last) do
      local name = query.captures[id]
      if not name:match "^_" and not name:match "spell" and name ~= "conceal" then
        local r1, c1, r2, c2 = node:range()
        for r = math.max(r1, first), math.min(r2, last - 1) do
          local from, to = r == r1 and c1 or 0, math.min(r == r2 and c2 or math.huge, #lines[r + 1])
          if to > from then
            out[r + 1] = out[r + 1] or {}
            table.insert(out[r + 1], { from, to, "@" .. name .. "." .. name_of })
          end
        end
      end
    end
  end

  pcall(function()
    local parser = vim.treesitter.get_string_parser(text, lang)
    for _, range in ipairs(ranges) do
      local first, last = range[1] - 1, math.min(range[2], #lines)
      parser:parse { first, last }
      parser:for_each_tree(function(tree, ltree)
        read_tree(tree, ltree, first, last)
      end)
    end
  end)
  return out
end

-- lines that will be visible, for the old and the new version
local function visible_ranges(hunks, last_new)
  local old, new, rows = {}, {}, 0
  for _, h in ipairs(hunks) do
    local sa, ca, sb, cb = unpack(h)
    if ca > 0 then
      old[#old + 1] = { sa, sa + ca - 1 }
    end
    local first = math.max(1, sb - CONTEXT - 1)
    local last = math.min(last_new, sb + cb + CONTEXT + 1)
    local before = new[#new]
    if before and first <= before[2] + 1 then
      before[2] = math.max(before[2], last)
    elseif first <= last then
      new[#new + 1] = { first, last }
    end
    rows = rows + ca + cb
    if rows > MAX_ROWS then
      break
    end
  end
  return old, new
end

local function tokens(lines, first, count)
  local list, text = {}, {}
  for l = first, first + count - 1 do
    local pos, line = 1, lines[l]
    while pos <= #line do
      local _, stop = line:find("^[%w_\128-\255]+", pos)
      if not stop then
        _, stop = line:find("^%s+", pos)
      end
      stop = stop or pos
      list[#list + 1] = { l, pos - 1, stop }
      text[#text + 1] = line:sub(pos, stop)
      pos = stop + 1
    end
    list[#list + 1] = { l, #line, #line }
    text[#text + 1] = "\\n"
  end
  return list, table.concat(text, "\n") .. "\n"
end

-- exact words that differ inside a changed block
local function changed_words(old, new, sa, ca, sb, cb)
  local a, b = {}, {}
  local ta, text_a = tokens(old, sa, ca)
  local tb, text_b = tokens(new, sb, cb)
  if #ta + #tb > 6000 then
    return a, b
  end
  local touched = 0
  local function collect(out, list, first, count)
    for i = first, first + count - 1 do
      local t = list[i]
      out[t[1]] = out[t[1]] or {}
      local last = out[t[1]][#out[t[1]]]
      if last and last[2] == t[2] then
        last[2] = t[3]
      elseif t[3] > t[2] then
        table.insert(out[t[1]], { t[2], t[3] })
      end
    end
    touched = touched + count
  end
  for _, h in ipairs(vim.text.diff(text_a, text_b, { result_type = "indices" })) do
    collect(a, ta, h[1], h[2])
    collect(b, tb, h[3], h[4])
  end
  -- almost everything differs: marking single words would only be noise
  if touched > 0.75 * (#ta + #tb) then
    return {}, {}
  end
  return a, b
end

--- Returns rows ({ text, line_hl, marks }) and blocks ({ row, last, kind })
function M.build(old_text, new_text, path, old_path)
  local rows, blocks = {}, {}
  local function note(text)
    rows[#rows + 1] = { text = "  " .. text, marks = { { 0, #text + 2, "GitTreeDim" } } }
  end

  if old_text:find("\0", 1, true) or new_text:find("\0", 1, true) then
    note "Binary file, nothing to show"
    return rows, blocks
  end
  old_text, new_text = old_text:gsub("\r\n", "\n"), new_text:gsub("\r\n", "\n")
  local old, new = split(old_text), split(new_text)
  local hunks =
    vim.text.diff(old_text, new_text, { result_type = "indices", algorithm = "histogram", indent_heuristic = true })
  if #hunks == 0 then
    note "The contents did not change (renamed, moved, or only line endings or permissions differ)"
    return rows, blocks
  end

  local old_ranges, new_ranges = visible_ranges(hunks, #new)
  local old_syntax = syntax(old_text, old, old_path or path, old_ranges)
  local new_syntax = syntax(new_text, new, path, new_ranges)
  local digits = math.max(3, #tostring(math.max(#old, #new)))
  local number = "%" .. digits .. "s"

  local function add(old_nr, new_nr, kind, words)
    local source, colors, nr = new, new_syntax, new_nr
    if not new_nr then
      source, colors, nr = old, old_syntax, old_nr
    end
    local sign = kind == "Add" and "+" or kind == "Del" and "-" or " "
    local bar = kind and "▎" or " "
    local prefix = (" " .. number .. " " .. number .. " "):format(old_nr or "", new_nr or "")
    local from = #prefix + #bar + 2
    local marks = {
      { 0, #prefix, "GitTreeNumber" },
      { #prefix, from, kind and ("GitTree" .. kind .. "Sign") or "GitTreeNumber" },
    }
    for _, m in ipairs(colors[nr] or {}) do
      marks[#marks + 1] = { from + m[1], from + m[2], m[3] }
    end
    for _, m in ipairs(words and words[nr] or {}) do
      marks[#marks + 1] = { from + m[1], from + m[2], "GitTree" .. kind .. "Word" }
    end
    rows[#rows + 1] = {
      text = prefix .. bar .. sign .. " " .. source[nr],
      line_hl = kind and "GitTree" .. kind .. "Line",
      marks = marks,
    }
  end

  local old_at, new_at = 1, 1 -- next unchanged line to show
  local function unchanged(until_new, first, last)
    local count = until_new - new_at
    local head, tail = first and 0 or CONTEXT, last and 0 or CONTEXT
    for i = 0, count - 1 do
      if count <= head + tail + 1 or i < head or i >= count - tail then
        add(old_at + i, new_at + i)
      elseif i == head then
        note(("⋯  %d unchanged lines"):format(count - head - tail))
      end
    end
    old_at, new_at = old_at + count, new_at + count
  end

  for i, h in ipairs(hunks) do
    local sa, ca, sb, cb = unpack(h)
    -- with nothing on one side, the position is the line before the block
    if ca == 0 then
      sa = sa + 1
    end
    if cb == 0 then
      sb = sb + 1
    end
    unchanged(sb, i == 1, false)
    local old_words, new_words = {}, {}
    if ca > 0 and cb > 0 then
      old_words, new_words = changed_words(old, new, sa, ca, sb, cb)
    end
    local block = { row = #rows + 1, kind = ca == 0 and "Added" or cb == 0 and "Deleted" or "Changed" }
    for l = sa, sa + ca - 1 do
      add(l, nil, "Del", old_words)
    end
    for l = sb, sb + cb - 1 do
      add(nil, l, "Add", new_words)
    end
    block.last = #rows
    blocks[#blocks + 1] = block
    old_at, new_at = sa + ca, sb + cb
    if #rows > MAX_ROWS then
      note "⋯  The rest is not shown here, press Enter for the full file"
      return rows, blocks
    end
  end
  unchanged(#new + 1, false, true)
  return rows, blocks
end

return M
