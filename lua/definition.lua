-- g d: go to the file and line where the thing under the cursor is defined.
-- Already there? Then list the files where it is used.
-- Right after opening a JS/TS project the language server only knows the
-- `import` line, so this keeps asking until the project is loaded.
local M = {}

local LOADING = 15000 -- ms after start in which a JS/TS server may still be loading
local started = {}

local function age(client)
  started[client.id] = started[client.id] or vim.uv.now()
  return vim.uv.now() - started[client.id]
end
M.track = age

-- all answers as a list without duplicates
local function collect(results)
  local items, seen = {}, {}
  for id, r in pairs(results or {}) do
    local result = r.result
    if result and not vim.tbl_isempty(result) then
      result = vim.islist(result) and result or { result }
      for _, item in ipairs(vim.lsp.util.locations_to_items(result, vim.lsp.get_client_by_id(id).offset_encoding)) do
        local key = item.filename .. ":" .. item.lnum
        if not seen[key] then
          seen[key] = true
          items[#items + 1] = item
        end
      end
    end
  end
  return items
end

local function is_import(item)
  return item.text:match "^%s*import[%s{*]"
    or item.text:match "^%s*from%s+%S+%s+import"
    or item.text:match "require%s*%("
end

local function only_import(items, file)
  for _, item in ipairs(items) do
    if item.filename ~= file or not is_import(item) then
      return false
    end
  end
  return true -- also when there is no answer at all
end

local function only_in(items, file)
  for _, item in ipairs(items) do
    if item.filename ~= file then
      return false
    end
  end
  return true
end

-- is the cursor on the name in the definition itself?
local function at_definition(items, file, cursor)
  for _, item in ipairs(items) do
    local col = cursor[2] + 1
    if
      item.filename == file
      and item.lnum == cursor[1]
      and col >= item.col
      and col <= math.max(item.end_col or 0, item.col)
    then
      return true
    end
  end
  return false
end

local function show_usages(items)
  -- an import line says nothing new when the same file also uses the name
  local used, files, count = {}, {}, 0
  for _, item in ipairs(items) do
    used[item.filename] = used[item.filename] or not is_import(item)
  end
  items = vim.tbl_filter(function(item)
    return not (used[item.filename] and is_import(item))
  end, items)
  if #items == 0 then
    return vim.notify "Not used anywhere else"
  end
  for _, item in ipairs(items) do
    count = count + (files[item.filename] and 0 or 1)
    files[item.filename] = true
  end
  table.sort(items, function(a, b)
    if a.filename ~= b.filename then
      return a.filename < b.filename
    end
    return a.lnum < b.lnum
  end)
  local title = ("Used in %d %s, %d %s"):format(
    #items,
    #items == 1 and "place" or "places",
    count,
    count == 1 and "file" or "files"
  )
  vim.fn.setqflist({}, " ", { title = title, items = items })
  require("telescope.builtin").quickfix {
    prompt_title = title,
    path_display = { "filename_first" },
    trim_text = true,
    fname_width = 60,
  }
end

local function jump(items)
  if #items > 1 then
    vim.fn.setqflist({}, " ", { title = "Definitions", items = items })
    return require("telescope.builtin").quickfix { prompt_title = "Several definitions" }
  end
  local item = items[1]
  vim.cmd "normal! m'" -- so Ctrl+o comes back here
  if vim.api.nvim_buf_get_name(0) ~= item.filename then
    vim.cmd.edit(vim.fn.fnameescape(item.filename))
  end
  vim.api.nvim_win_set_cursor(0, { math.min(item.lnum, vim.api.nvim_buf_line_count(0)), math.max(item.col - 1, 0) })
  vim.cmd "normal! zz"
end

function M.go()
  local buf, win, file = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win(), vim.api.nvim_buf_get_name(0)
  local cursor, waiting = vim.api.nvim_win_get_cursor(win), false
  local js = vim.lsp.get_clients({ bufnr = buf, name = "vtsls" })[1]

  local function moved()
    return vim.api.nvim_get_current_win() ~= win
      or vim.api.nvim_get_current_buf() ~= buf
      or not vim.deep_equal(vim.api.nvim_win_get_cursor(win), cursor)
  end
  local function done()
    if waiting then
      vim.api.nvim_echo({ { "" } }, false, {})
    end
  end

  -- asks the language servers; while a JS/TS project is loading, asks again as
  -- long as the answer looks `incomplete`
  local function ask(method, extra, incomplete, finish)
    vim.lsp.buf_request_all(buf, method, function(client)
      return vim.tbl_extend("force", vim.lsp.util.make_position_params(win, client.offset_encoding), extra)
    end, function(results)
      if moved() then
        return
      end
      local items = collect(results)
      if js and incomplete(items, file) and age(js) < LOADING then
        if not waiting then
          waiting = true
          vim.api.nvim_echo({ { "Loading the project, one moment…" } }, false, {})
        end
        return vim.defer_fn(function()
          if not moved() then
            ask(method, extra, incomplete, finish)
          end
        end, 300)
      end
      finish(items)
    end)
  end

  ask("textDocument/definition", {}, only_import, function(items)
    if at_definition(items, file, cursor) then
      return ask("textDocument/references", { context = { includeDeclaration = false } }, only_in, function(usages)
        done()
        show_usages(usages)
      end)
    end
    done()
    if #items == 0 then
      return vim.notify "No definition found"
    end
    jump(items)
  end)
end

return M
