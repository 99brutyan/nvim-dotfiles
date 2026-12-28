-- Git history window in the style of JetBrains IDEs:
-- log on top, changed files on the right, changed blocks below.
local M = {}
local api = vim.api
local blocks, diff, graph = require "git.blocks", require "git.diff", require "git.graph"
local repo, ui = require "git.repo", require "git.ui"
local fit = ui.fit
local label_ns = api.nvim_create_namespace "git_history_labels"

local FIRST_COMMITS = 300 -- shown at once, the rest follows a moment later
local MAX_COMMITS = 2000

-- root: project folder          log: { raw, commits, by_hash, graph }
-- list, detail, blocks: windows  rows, row_of: line <-> commit
-- details, file, changes: what is shown for the current commit
local state = {}

local function warn(msg)
  vim.notify(msg, vim.log.levels.WARN)
end

local function valid(w)
  return w and api.nvim_win_is_valid(w.win)
end

---------------------------------- log ----------------------------------

local function load_log(limit)
  local raw = repo.log(state.root, limit)
  -- nothing new since last time: keep what is already computed
  if state.log and raw ~= "" and vim.startswith(state.log.raw, raw) then
    return
  end
  local commits = repo.parse(raw)
  local by_hash = {}
  for _, c in ipairs(commits) do
    by_hash[c.hash] = c
  end
  state.log = { raw = raw, commits = commits, by_hash = by_hash, graph = graph.compute(commits), limit = limit }
end

local function short_date(time, today, yesterday)
  local day = os.date("%Y%j", time)
  if day == today then
    return os.date("Today %H:%M", time)
  elseif day == yesterday then
    return os.date("Yesterday %H:%M", time)
  end
  return os.date("%d.%m.%Y %H:%M", time)
end

-- branch and tag labels, as many as fit
local function ref_pieces(refs, max_width)
  local labels, remote = {}, {}
  for _, ref in ipairs(refs) do
    local branch = ref:match "^origin/(.+)$"
    if branch then
      remote[branch] = true
    end
  end
  for _, ref in ipairs(refs) do
    local name, kind = ref:gsub("^HEAD %-> ", ""), "Branch"
    if ref:match "^HEAD" then
      kind = "Head"
    elseif ref:match "^tag: " then
      name, kind = ref:sub(6), "Tag"
    elseif ref:match "^origin/" then
      kind = "Remote"
    end
    if kind ~= "Tag" and kind ~= "Remote" and remote[name] then
      remote[name] = "shown"
      name = "origin & " .. name
    end
    labels[#labels + 1] = { name, kind, ref:match "^origin/(.+)$" }
  end

  local out, width, hidden = {}, 0, 0
  for _, l in ipairs(labels) do
    if l[1] ~= "origin/HEAD" and not (l[3] and remote[l[3]] == "shown") then
      local w = api.nvim_strwidth(l[1]) + 3
      if width + w <= max_width then
        out[#out + 1] = { " \u{f02b} " .. l[1], l[2] }
        width = width + w
      else
        hidden = hidden + 1
      end
    end
  end
  if hidden > 0 then
    local more = " +" .. hidden
    out[#out + 1] = { more, "Dim" }
    width = width + #more
  end
  return out, width
end

local function draw_list()
  local width = api.nvim_win_get_width(state.list.win)
  local graph_width = graph.width(state.log.graph)
  local today, yesterday = os.date "%Y%j", os.date("%Y%j", os.time() - 86400)

  local author_width, date_width = width >= 80 and 16 or 0, 16
  local hash_width = #state.log.commits[1].hash
  local msg_width = math.max(10, width - graph_width - author_width - date_width - hash_width - 8)

  local lines = {}
  state.rows, state.row_of = {}, {}
  for _, row in ipairs(state.log.graph) do
    local commit = row.commit and state.log.by_hash[row.commit.hash]
    if commit or graph.has_bends(row) then
      local line = { { " " } }
      vim.list_extend(line, graph.pieces(row))
      if commit then
        local refs, refs_width = ref_pieces(commit.refs, math.floor(msg_width * 0.6))
        line[#line + 1] = { (" "):rep(graph_width - math.min(#row.cells, graph.MAX_WIDTH) + 2) }
        line[#line + 1] = { fit(commit.msg, msg_width - refs_width), #commit.parents > 1 and "Dim" or "Text" }
        vim.list_extend(line, refs)
        vim.list_extend(line, {
          { author_width > 0 and "  " .. fit(commit.author_name, author_width - 2) or "", "Dim" },
          { "  " .. fit(short_date(commit.time, today, yesterday), date_width), "Dim" },
          { "  " .. commit.hash, "Number" },
        })
        state.rows[#lines + 1] = commit
        state.row_of[commit.hash] = #lines + 1
      end
      lines[#lines + 1] = line
    end
  end
  ui.write(state.list.buf, lines)
end

local function current()
  return state.rows[api.nvim_win_get_cursor(state.list.win)[1]]
end

-- the older commits, without moving what is on screen
local function load_rest()
  local list = state.list
  if not valid(list) or state.log.limit == MAX_COMMITS or #state.log.commits < state.log.limit then
    return
  end
  if api.nvim_get_mode().mode ~= "n" then
    return vim.defer_fn(load_rest, 200) -- busy selecting or searching
  end
  local commit = current()
  load_log(MAX_COMMITS)
  api.nvim_win_call(list.win, function()
    local view = vim.fn.winsaveview()
    draw_list()
    local row = state.row_of[commit.hash] or 1
    view.topline, view.lnum = math.max(1, view.topline + row - view.lnum), row
    vim.fn.winrestview(view)
  end)
end

---------------------------------- changed files ----------------------------------

local function draw_details(commit, d)
  local lines = {}
  local function add(...)
    lines[#lines + 1] = { { " " }, ... }
  end

  local plus, minus, per_dir = 0, 0, {}
  for _, f in ipairs(d.files) do
    plus, minus = plus + (f.add or 0), minus + (f.del or 0)
    local dir = vim.fs.dirname(f.path)
    per_dir[dir] = (per_dir[dir] or 0) + 1
  end
  add(
    { #d.files .. (#d.files == 1 and " file  " or " files  "), "Bold" },
    { "+" .. plus .. " ", "AddSign" },
    { "-" .. minus, "DelSign" }
  )

  local shown_dir = "."
  state.file_rows, state.file_at = {}, {}
  for i, f in ipairs(d.files) do
    local dir, name = vim.fs.dirname(f.path), vim.fs.basename(f.path)
    if dir ~= shown_dir then
      shown_dir = dir
      add(
        { "\u{f07b} ", "Dim" },
        { dir .. "  ", "Text" },
        { per_dir[dir] .. (per_dir[dir] == 1 and " file" or " files"), "Dim" }
      )
    end
    add(
      { dir ~= "." and "  " or "" },
      { ui.file_icon(name), "File" .. (f.status == "D" and "M" or f.status) },
      { name, "File" .. f.status },
      { f.status == "R" and "  from " .. f.old_path or "", "Dim" },
      { f.add and "  +" .. f.add or "  binary", f.add and "AddSign" or "Dim" },
      { f.del and " -" .. f.del or "", "DelSign" }
    )
    state.file_rows[i], state.file_at[#lines] = #lines, i
  end

  add()
  for i, line in ipairs(vim.split(d.body, "\n")) do
    add { line, i == 1 and "Bold" or "Text" }
  end
  add()
  add { d.author, "Text" }
  add({ os.date("%d.%m.%Y %H:%M", commit.time) .. "  ", "Dim" }, { d.hash:sub(1, 10), "Lane1" })
  if #commit.parents > 1 then
    add { "Merge of " .. table.concat(commit.parents, " and "), "Dim" }
  end
  ui.write(state.detail.buf, lines)
end

---------------------------------- changed blocks ----------------------------------

local function block_at(row)
  local index = 0
  for i, b in ipairs(state.changes) do
    if b.row <= row then
      index = i
    end
  end
  return index
end

-- the label at the right of each block; the current one stands out
local function draw_labels()
  local w = state.blocks
  local current = state.changes[1] and math.max(1, block_at(api.nvim_win_get_cursor(w.win)[1])) or 0
  api.nvim_buf_clear_namespace(w.buf, label_ns, 0, -1)
  for i, b in ipairs(state.changes) do
    api.nvim_buf_set_extmark(w.buf, label_ns, b.row - 1, 0, {
      virt_text = {
        { (" %s  %d of %d "):format(b.kind, i, #state.changes), i == current and "GitTreeActive" or "GitTreeDim" },
      },
      virt_text_pos = "right_align",
      hl_mode = "combine",
    })
  end
  local f = state.file
  local title = f and (" %s%s "):format(ui.file_icon(vim.fs.basename(f.path)), f.path) or " No changed files "
  if #state.changes > 0 then
    title = title .. ("  change %d of %d "):format(current, #state.changes)
  end
  api.nvim_win_set_config(w.win, { title = { { title, "GitTreeTitle" } }, title_pos = "left" })
end

local function show_file(index, at_end)
  local d = state.details
  local f = d.files[index]
  state.file, state.file_index, state.changes = f, index, {}
  local w = state.blocks
  local text, rows = { "" }, {}
  if f then
    if not f.rows then
      local old, new = repo.versions(state.root, f)
      f.rows, f.changes = blocks.build(old, new, f.path, f.old_path)
    end
    rows, state.changes, text = f.rows, f.changes, {}
    for i, r in ipairs(rows) do
      text[i] = r.text
    end
  end

  vim.bo[w.buf].modifiable = true
  api.nvim_buf_clear_namespace(w.buf, ui.ns, 0, -1)
  api.nvim_buf_set_lines(w.buf, 0, -1, false, text)
  for i, r in ipairs(rows) do
    if r.line_hl then
      api.nvim_buf_set_extmark(w.buf, ui.ns, i - 1, 0, { line_hl_group = r.line_hl })
    end
    for n, m in ipairs(r.marks) do
      api.nvim_buf_set_extmark(
        w.buf,
        ui.ns,
        i - 1,
        m[1],
        { end_col = m[2], hl_group = m[3], priority = 100 + math.min(n, 90) }
      )
    end
  end
  vim.bo[w.buf].modifiable = false

  local change = state.changes[at_end and #state.changes or 1]
  api.nvim_win_call(w.win, function()
    vim.fn.winrestview { topline = 1, leftcol = 0 }
    api.nvim_win_set_cursor(w.win, { change and change.row or 1, 0 })
    if change and change.row > api.nvim_win_get_height(w.win) - 3 then
      vim.cmd "normal! zz"
    end
  end)
  draw_labels()

  if valid(state.detail) then
    api.nvim_buf_clear_namespace(state.detail.buf, label_ns, 0, -1)
    local row = state.file_rows[index]
    if row then
      api.nvim_buf_set_extmark(state.detail.buf, label_ns, row - 1, 0, { line_hl_group = "GitTreeSelection" })
      api.nvim_win_set_cursor(state.detail.win, { row, 0 })
    end
  end
end

local function step_file(step, at_end)
  local index = (state.file_index or 1) + step
  if state.details.files[index] then
    show_file(index, at_end)
    return true
  end
end

-- next / previous changed block, continuing into the next file
local function step_block(step)
  local w = state.blocks
  local row = api.nvim_win_get_cursor(w.win)[1]
  local index = block_at(row) + step
  if step < 0 and state.changes[index + 1] and row > state.changes[index + 1].row then
    index = index + 1
  end
  local change = state.changes[index]
  if change then
    api.nvim_win_set_cursor(w.win, { change.row, 0 })
    api.nvim_win_call(w.win, function()
      vim.cmd "normal! zz"
    end)
    draw_labels()
  elseif not step_file(step, step < 0) then
    vim.notify(step > 0 and "Last change in this commit" or "First change in this commit")
  end
end

local function show_commit(commit)
  if state.shown == commit.hash then
    return
  end
  state.shown = commit.hash
  state.cache[commit.hash] = state.cache[commit.hash] or repo.details(state.root, commit)
  state.details = state.cache[commit.hash]
  if valid(state.detail) then
    draw_details(commit, state.details)
  end
  show_file(1)
end

---------------------------------- windows ----------------------------------

local function windows()
  local none = { win = -1 }
  return vim.tbl_filter(valid, { state.list or none, state.detail or none, state.blocks or none })
end

local function close()
  pcall(api.nvim_del_augroup_by_name, "GitHistory")
  for _, w in ipairs(windows()) do
    pcall(api.nvim_win_close, w.win, true)
  end
  state.list, state.detail, state.blocks = nil, nil, nil
end

local function show_diff(newest, oldest, file)
  local root = state.root
  state.last = newest.hash
  close()
  diff.open(root, newest, oldest, file)
end

local function set_keys()
  local function map(w, mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = w.buf, nowait = true, desc = desc })
  end
  local function side_by_side()
    show_commit(current())
    show_diff(current(), nil, state.file and state.file.path)
  end

  for _, w in ipairs(windows()) do
    map(w, "n", "q", close, "close")
    map(w, "n", "<Esc>", close, "close")
    map(w, "n", "<CR>", side_by_side, "show side by side")
    map(w, "n", "<F7>", function()
      step_block(1)
    end, "next change")
    map(w, "n", "<S-F7>", function()
      step_block(-1)
    end, "previous change")
    map(w, "n", "<F19>", function()
      step_block(-1)
    end, "previous change")
    map(w, "n", "J", function()
      step_file(1)
    end, "next file")
    map(w, "n", "K", function()
      step_file(-1)
    end, "previous file")
    map(w, "n", "<Tab>", function()
      show_commit(current())
      local all = windows()
      for i, other in ipairs(all) do
        if other.win == w.win then
          api.nvim_set_current_win(all[i % #all + 1].win)
          return
        end
      end
    end, "next panel")
    map(w, "n", "y", function()
      vim.fn.setreg("+", current().hash)
      vim.notify("Copied " .. current().hash)
    end, "copy commit ID")
    map(w, "n", "r", function()
      state.last = current().hash
      M.open(state.root)
    end, "refresh")
  end

  map(state.list, "x", "<CR>", function()
    local a, b = vim.fn.line "v", vim.fn.line "."
    vim.cmd.normal { vim.keycode "<Esc>", bang = true }
    local first, last
    for i = math.min(a, b), math.max(a, b) do
      first, last = first or state.rows[i], state.rows[i] or last
    end
    if first then
      show_diff(first, last)
    end
  end, "show changes of selected commits")
end

local function set_autocmds()
  local group = api.nvim_create_augroup("GitHistory", { clear = true })
  local last_row, request = 1, 0

  local function mark_active()
    for _, w in ipairs(windows()) do
      ui.set_active(w.win, w.win == api.nvim_get_current_win())
    end
  end
  mark_active()
  api.nvim_create_autocmd("WinEnter", { group = group, callback = mark_active })

  api.nvim_create_autocmd("CursorMoved", {
    group = group,
    buffer = state.list.buf,
    callback = function()
      -- skip rows that only hold branch lines
      local row, col = unpack(api.nvim_win_get_cursor(0))
      local step, total = row >= last_row and 1 or -1, api.nvim_buf_line_count(0)
      local target = row
      while target >= 1 and target <= total and not state.rows[target] do
        target = target + step
      end
      if not state.rows[target] then
        target = last_row
      end
      if target ~= row then
        api.nvim_win_set_cursor(0, { target, col })
      end
      last_row = target

      -- wait for the cursor to rest, so holding j stays fast
      request = request + 1
      local id = request
      vim.defer_fn(function()
        if id == request and valid(state.list) then
          show_commit(current())
        end
      end, 25)
    end,
  })

  if state.detail then
    api.nvim_create_autocmd("CursorMoved", {
      group = group,
      buffer = state.detail.buf,
      callback = function()
        local index = state.file_at[vim.fn.line "."]
        if index and index ~= state.file_index then
          show_file(index)
        end
      end,
    })
  end
  api.nvim_create_autocmd("CursorMoved", { group = group, buffer = state.blocks.buf, callback = draw_labels })

  api.nvim_create_autocmd("WinClosed", {
    group = group,
    callback = function(args)
      for _, w in ipairs { state.list or {}, state.detail or {}, state.blocks or {} } do
        if w.win == tonumber(args.match) then
          return vim.schedule(close)
        end
      end
    end,
  })

  api.nvim_create_autocmd("VimResized", {
    group = group,
    callback = function()
      state.last = current().hash
      vim.schedule(function()
        M.open(state.root)
      end)
    end,
  })
end

---------------------------------- open ----------------------------------

-- the last viewed commit, or the current branch
local function start_row()
  local last = state.last and state.row_of[state.last]
  if last then
    return last
  end
  for row, commit in pairs(state.rows) do
    if commit.refs[1] and commit.refs[1]:match "^HEAD" then
      return row
    end
  end
  return 1
end

function M.open(root)
  close()
  root = root or repo.find_root()
  if not root then
    return warn "Not inside a git project"
  end
  if root ~= state.root then
    state = { root = root, cache = {} }
  end
  state.shown = nil
  load_log(FIRST_COMMITS)
  if #state.log.commits == 0 then
    state.log = nil
    return warn "This project has no commits yet"
  end

  ui.set_colors()
  local list, below, detail = ui.layout(vim.fs.basename(root))
  state.list = ui.open_window(list, true)
  state.blocks = ui.open_window(below, false)
  if detail then
    state.detail = ui.open_window(detail, false)
    vim.wo[state.detail.win].wrap, vim.wo[state.detail.win].linebreak = true, true
  end
  draw_list()
  set_keys()
  api.nvim_win_set_cursor(state.list.win, { start_row(), 0 })
  set_autocmds()

  -- show the log right away, then fill in the rest
  vim.schedule(function()
    if not valid(state.list) then
      return
    end
    vim.cmd.redraw()
    -- code colors, in case no file was opened yet
    require("lazy").load { plugins = { "nvim-treesitter" } }
    show_commit(current())
    vim.defer_fn(load_rest, 50)
  end)
end

return M
