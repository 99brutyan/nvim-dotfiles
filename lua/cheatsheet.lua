-- Searchable list of keys. Open with Space ? or :cheatsheet
--
-- Each line: { keys, what it does, extra search words, run = true }
-- `run` means Enter in the list also does it. New Space and F keys that have a
-- `desc` show up by themselves under "Other".
local M = {}

M.groups = {
  {
    "Basics",
    {
      { "i", "Start typing before the cursor", "insert edit write mode" },
      { "a", "Start typing after the cursor", "insert append edit" },
      { "o / O", "New line below / above and start typing", "insert add empty" },
      { "jk / <Esc>", "Stop typing, back to normal mode", "exit leave insert escape" },
      { "<C-s>", "Save file", "write store", run = true },
      { ":q", "Close window or quit nvim", "exit leave" },
      { ":qa!", "Quit nvim without saving anything", "exit force discard close" },
      { "u", "Undo", "back revert mistake", run = true },
      { "<C-r>", "Redo, bring back what you undid", "again forward", run = true },
      { ".", "Repeat the last edit", "again same" },
      { ";", "Type a command, same as :", "command line" },
      { "<leader>?", "Open this list", "cheatsheet help keys shortcuts keymaps mappings" },
    },
  },
  {
    "Edit",
    {
      { "yy", "Copy line", "yank clipboard" },
      { "dd", "Cut (delete) line", "remove clipboard" },
      { "p / P", "Paste after / before", "insert clipboard put" },
      { "<C-c>", "Copy the whole file", "yank all everything clipboard", run = true },
      { "v / V", "Select letters / whole lines", "visual mark highlight" },
      { "<C-v>", "Select a column", "visual block multiple cursors lines" },
      { "y / d", "Copy / cut the selection", "yank delete visual" },
      { "ggVG", "Select everything", "all whole file" },
      { "an / in", "While selecting: grow / shrink to the next code part", "expand treesitter node block" },
      { "x", "Delete one letter", "remove character" },
      { "ciw", "Replace the word", "change edit rename" },
      { 'ci"', "Replace the text inside quotes", "change string" },
      { "ci(", "Replace the text inside ( )", "change brackets parentheses arguments" },
      { "D", "Delete to the end of the line", "remove rest" },
      { "J", "Join the next line to this one", "merge" },
      { "<leader>/", "Comment on / off", "toggle disable code uncomment", run = true },
      { ">> / <<", "Indent more / less", "tab shift move right left" },
      { "<A-e>", "While typing: wrap the next word in the bracket", "surround autopairs" },
    },
  },
  {
    "Move",
    {
      { "h j k l", "Left, down, up, right", "arrows cursor" },
      { "s", "Jump anywhere on screen: type letters, then the label", "flash fast go" },
      { "w / b", "Next / previous word", "forward back" },
      { "0 / $", "Start / end of the line", "home end beginning" },
      { "gg / G", "Top / bottom of the file", "first last start end" },
      { "42G", "Go to line 42", "number jump" },
      { "<C-d> / <C-u>", "Half a page down / up", "scroll" },
      { "%", "Jump to the matching bracket", "parentheses pair" },
      { "<C-o> / <C-i>", "Back / forward to where you were", "previous jump history return" },
      { "zz", "Put this line in the middle of the screen", "center scroll" },
      { "<C-h> / <C-l>", "While typing: move left / right", "insert cursor" },
      { "<C-j> / <C-k>", "While typing: move down / up", "insert cursor" },
      { "<C-b> / <C-e>", "While typing: start / end of the line", "insert home end" },
    },
  },
  {
    "Search",
    {
      { "<leader>ff", "Find a file by name", "open search telescope project", run = true },
      { "<leader>fw", "Search text in the whole project", "find word grep all files", run = true },
      { "<leader>fz", "Search text in this file, as a list", "find fuzzy buffer", run = true },
      { "/", "Search in this file", "find text" },
      { "n / N", "Next / previous result", "search again match" },
      { "*", "Search the word under the cursor", "find same" },
      { "<Esc>", "Clear the search highlight", "remove yellow noh", run = true },
      { ":%s/old/new/gc", "Replace in the whole file, asks each time", "substitute change find" },
      { "<leader>fo", "Recent files", "history old last open", run = true },
      { "<leader>fb", "Find among open files", "buffers switch", run = true },
      { "<leader>fa", "Find any file, also hidden and ignored", "all env dotfiles", run = true },
    },
  },
  {
    "Files & windows",
    {
      { "<C-n>", "File tree on / off", "explorer sidebar folder nvimtree", run = true },
      { "<leader>e", "Go to the file tree", "explorer focus sidebar", run = true },
      { "<C-h> / <C-l>", "Window left / right (tree and file)", "switch move focus panel split" },
      { "<C-j> / <C-k>", "Window below / above", "switch move focus panel split" },
      { "<Tab> / <S-Tab>", "Next / previous open file", "buffer switch tab" },
      { "<leader>x", "Close this file", "buffer tab quit", run = true },
      { "<leader>b", "New empty file", "buffer create", run = true },
      { ":vsplit / :split", "Split the screen side by side / top and bottom", "window divide" },
      { "<C-w>=", "Make all windows the same size", "equal resize split", run = true },
      { "<leader>qs", "Reopen the last session of this folder", "restore project files persistence", run = true },
      { "<leader>ql", "Reopen the last session from anywhere", "restore project persistence", run = true },
    },
  },
  {
    "File tree",
    {
      { "<CR>", "In the tree: open file or folder", "enter" },
      { "a", "In the tree: new file (end with / for a folder)", "create add make directory" },
      { "r", "In the tree: rename", "change name" },
      { "d", "In the tree: delete", "remove file trash" },
      { "x / c / p", "In the tree: cut / copy / paste file", "move duplicate" },
      { "H", "In the tree: show hidden files", "dotfiles toggle" },
      { "R", "In the tree: refresh", "reload update" },
      { "g?", "In the tree: all tree keys", "help" },
    },
  },
  {
    "Code",
    {
      {
        "gd",
        "Go to the file where this function is defined (Ctrl+o: back)",
        "jump definition declaration source where declared",
        run = true,
      },
      {
        "gd",
        "On the function itself: list the files that use it",
        "usages references callers where used",
        run = true,
      },
      { "grr", "Find everywhere it is used", "references usages", run = true },
      { "K", "Show documentation", "hover info type help", run = true },
      { "<leader>ra", "Rename everywhere", "refactor variable function", run = true },
      { "gra", "Suggested fixes", "code action quick fix import eslint", run = true },
      { "gri", "Go to implementation", "jump", run = true },
      { "grt", "Go to the type", "definition jump class", run = true },
      { "gO", "List functions and classes in this file", "outline symbols structure", run = true },
      { "<leader>fm", "Format this file", "prettier ruff beautify style", run = true },
      { ":FormatToggle", "Format on save off / on", "auto prettier disable enable", run = true },
      { "<C-n> / <C-p>", "Completion: next / previous suggestion", "autocomplete menu" },
      { "<CR>", "Completion: accept suggestion", "autocomplete enter confirm" },
      { "<C-Space>", "Completion: show suggestions", "autocomplete open menu trigger" },
    },
  },
  {
    "Errors",
    {
      { "<leader>tt", "List all errors", "problems warnings diagnostics trouble", run = true },
      { "<leader>tb", "List errors in this file", "problems warnings diagnostics trouble", run = true },
      { "]d / [d", "Next / previous error", "problem warning diagnostic jump" },
      { "<C-w>d", "Show the full error under the cursor", "problem message diagnostic read", run = true },
    },
  },
  {
    "Git",
    {
      { "<leader>gg", "Commit, push, pull (lazygit)", "save upload download branch stage", run = true },
      { "<leader>gl", "History with all changes", "log commits tree graph branches", run = true },
      { "<leader>gd", "My uncommitted changes, side by side", "diff local modified", run = true },
      { "<F7> / <S-F7>", "Next / previous change", "block hunk jump modified" },
      { "<leader>gp", "Show what this block was before", "preview old hunk diff", run = true },
      { "<leader>gr", "Undo this changed block", "reset revert hunk discard" },
      { "<leader>gs", "Stage / unstage this block", "add hunk commit" },
      { "J / K", "In history: next / previous file", "log changes" },
      { "<Tab>", "In history: next panel", "log switch focus" },
      { "<CR>", "In history: open side by side", "log diff enter compare" },
      { "V … <CR>", "In history: compare several commits", "log range diff select" },
      { "y", "In history: copy commit ID", "log hash sha" },
      { "a / c / P / p", "In lazygit: stage all / commit / push / pull", "upload download add" },
    },
  },
  {
    "Terminal",
    {
      { "<A-i>", "Floating terminal on / off", "shell console command popup", run = true },
      { "<A-h>", "Terminal below on / off", "shell console horizontal", run = true },
      { "<A-v>", "Terminal at the side on / off", "shell console vertical", run = true },
      { "<C-x>", "In the terminal: stop typing, to scroll or copy", "escape normal exit" },
    },
  },
  {
    "Debug C/C++",
    {
      { "<F5>", "Start / continue", "run debugger launch gdb" },
      { "<leader>db", "Breakpoint on / off", "stop debugger", run = true },
      { "<F10>", "Step over", "debugger next line" },
      { "<F11> / <F12>", "Step into / out of the function", "debugger" },
      { "<leader>dq", "Stop debugging", "quit terminate debugger" },
      { "<leader>du", "Debug panels on / off", "debugger ui variables", run = true },
    },
  },
  {
    "Kitty",
    {
      { "<C-S-t>", "New terminal tab", "kitty open" },
      { "<C-S-CR>", "Split: new pane below", "kitty window terminal" },
      { "<C-S-\\>", "Split: new pane at the side", "kitty window terminal" },
      { "<C-S-Arrows>", "Move between panes", "kitty window switch focus" },
      { "<C-S-a> m / l", "Background less / more transparent", "kitty opacity blur" },
      { "<C-S-a> d", "Background back to normal", "kitty opacity blur default reset" },
    },
  },
  {
    "Setup",
    {
      { ":Lazy", "Plugins: update, install, clean", "manager upgrade", run = true },
      { ":Mason", "Language tools: install, update", "lsp formatter server", run = true },
      {
        ":SetupTools",
        "Install all language tools and syntax colors",
        "setup lsp formatter treesitter new computer",
        run = true,
      },
      { ":TSInstallAll", "Install syntax colors from the list", "treesitter highlight language", run = true },
    },
  },
}

---------------------------------- keys as readable text ----------------------------------

local names = { leader = "Space", CR = "Enter", BS = "Backspace" }
local modifiers = { C = "Ctrl", S = "Shift", A = "Alt", M = "Alt" }

local function readable_key(keys)
  if keys:match "^:%a" or keys:match "^:%%" then
    return keys
  end
  local out, rest = {}, keys
  while rest ~= "" do
    local special = rest:match "^<([%w%-\\]+)>"
    if special then
      rest = rest:sub(#special + 3)
      local mods = {}
      while special:match "^[CSAM]%-." do
        mods[#mods + 1] = modifiers[special:sub(1, 1)]
        special = special:sub(3)
      end
      mods[#mods + 1] = names[special] or special
      out[#out + 1] = table.concat(mods, "+")
    elseif rest:match "^%d+" then
      out[#out + 1] = rest:match "^%d+"
      rest = rest:sub(#out[#out] + 1)
    else
      out[#out + 1] = vim.fn.strcharpart(rest, 0, 1)
      rest = rest:sub(#out[#out] + 1)
    end
  end
  return table.concat(out, " ")
end

local function readable(keys)
  local parts = {}
  for part in vim.gsplit(keys, " ", { plain = true }) do
    parts[#parts + 1] = (part == "/" and keys ~= "/") and "/" or readable_key(part)
  end
  return table.concat(parts, " ")
end

local function collect()
  local items, known = {}, {}
  local function add(group, keys, text, words, run)
    local shown = readable(keys)
    items[#items + 1] = {
      group = group,
      keys = keys,
      shown = shown,
      text = text,
      run = run,
      visible = (group .. " " .. shown .. " " .. text):lower(),
      hidden = ((words or "") .. " " .. keys .. " " .. shown:gsub(" ", "")):lower(),
    }
  end
  for _, group in ipairs(M.groups) do
    for _, e in ipairs(group[2]) do
      add(group[1], e[1], e[2], e[3], e.run)
      for part in e[1]:gmatch "%S+" do
        known[vim.keycode(part:gsub("<leader>", " "))] = true
      end
    end
  end
  known[vim.keycode " ch"], known[vim.keycode "<F19>"] = true, true
  -- keys added later that are not described above
  for _, maps in ipairs { vim.api.nvim_get_keymap "n", vim.api.nvim_buf_get_keymap(0, "n") } do
    for _, m in ipairs(maps) do
      local raw = vim.keycode(m.lhs)
      if m.desc and not known[raw] and (m.lhs:match "^ ." or m.lhs:match "^<F%d+>$") then
        known[raw] = true
        add("Other", (m.lhs:gsub("^ ", "<leader>")), m.desc, "", true)
      end
    end
  end
  return items
end

---------------------------------- search ----------------------------------

-- true when two words differ by at most one letter (added, missing, wrong or swapped)
local function nearly(a, b)
  if math.abs(#a - #b) > 1 then
    return false
  end
  local i = 1
  while i <= #a and a:sub(i, i) == b:sub(i, i) do
    i = i + 1
  end
  local ra, rb = a:sub(i + 1), b:sub(i + 1)
  return ra == rb
    or a:sub(i) == rb
    or ra == b:sub(i)
    or (a:sub(i, i) == b:sub(i + 1, i + 1) and a:sub(i + 1, i + 1) == b:sub(i, i) and a:sub(i + 2) == b:sub(i + 2))
end

-- lower is better; nil when it does not match. Every typed word has to match.
function M.score(item, prompt)
  local total = 0
  for word in prompt:lower():gmatch "%S+" do
    local at = item.visible:find(word, 1, true)
    if at then
      local starts = at == 1 or item.visible:sub(at - 1, at - 1):match "[^%w]"
      total = total + (starts and 0 or 1)
    elseif item.hidden:find(word, 1, true) then
      total = total + 2
    else
      local close = false
      if #word >= 4 then
        for other in (item.visible .. " " .. item.hidden):gmatch "%w+" do
          close = close or nearly(word, other) or (#other > #word and nearly(word, other:sub(1, #word)))
        end
      end
      if not close then
        return nil
      end
      total = total + 5
    end
  end
  return total
end

local function run(item)
  if not item.run then
    return vim.notify(item.shown .. "   " .. item.text)
  end
  if item.keys:sub(1, 1) == ":" then
    return vim.cmd(item.keys:sub(2))
  end
  vim.api.nvim_feedkeys(vim.keycode((item.keys:gsub("<leader>", " "))), "m", false)
end

function M.open(prompt)
  local items = collect()
  local pickers, finders, sorters =
    require "telescope.pickers", require "telescope.finders", require "telescope.sorters"
  local actions, action_state = require "telescope.actions", require "telescope.actions.state"
  local key_width, group_width = 0, 0
  for i, item in ipairs(items) do
    item.order = i
    key_width = math.max(key_width, vim.api.nvim_strwidth(item.shown))
    group_width = math.max(group_width, #item.group)
  end
  for name, hl in pairs { Group = { fg = "#868A91" }, Key = { fg = "#FFD68F", bold = true }, Text = { fg = "#DFE1E5" } } do
    vim.api.nvim_set_hl(0, "Cheatsheet" .. name, hl)
  end

  local function pad(text, width)
    return text .. (" "):rep(width - vim.api.nvim_strwidth(text))
  end

  pickers
    .new({}, {
      prompt_title = "What do you want to do?",
      results_title = "Enter: do it (when possible)   Esc Esc: close",
      default_text = prompt or "",
      previewer = false,
      layout_strategy = "vertical",
      layout_config = {
        width = function(_, cols)
          return math.min(cols - 4, 110)
        end,
        height = 0.85,
        prompt_position = "top",
        mirror = true,
      },
      finder = finders.new_table {
        results = items,
        entry_maker = function(item)
          return {
            value = item,
            ordinal = item.visible,
            display = function()
              local a, b = pad(item.shown, key_width) .. "   ", pad(item.text, 0)
              local c = pad(item.group, group_width) .. "   "
              return c .. a .. b,
                {
                  { { 0, #c }, "CheatsheetGroup" },
                  { { #c, #c + #a }, "CheatsheetKey" },
                  { { #c + #a, #c + #a + #b }, "CheatsheetText" },
                }
            end,
          }
        end,
      },
      sorter = sorters.new {
        scoring_function = function(_, text, _, entry)
          local score = M.score(entry.value, text)
          return score and score + 1 + entry.value.order / 10000 or -1
        end,
        highlighter = function(_, text, display)
          local marks, line = {}, display:lower()
          for word in text:lower():gmatch "%S+" do
            local from, to = line:find(word, 1, true)
            if from then
              marks[#marks + 1] = { start = from, finish = to }
            end
          end
          return marks
        end,
      },
      attach_mappings = function(buf)
        actions.select_default:replace(function()
          local entry = action_state.get_selected_entry()
          actions.close(buf)
          if entry then
            vim.schedule(function()
              run(entry.value)
            end)
          end
        end)
        return true
      end,
    })
    :find()
end

return M
