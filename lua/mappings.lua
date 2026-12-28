-- Your keys. Git, debugger and other plugin keys are in lua/plugins/.
-- Everything is searchable with Space ? (texts are in lua/cheatsheet.lua).
local map = vim.keymap.set

local function cmd(modes, keys, command, desc)
  map(modes, keys, "<cmd>" .. command .. "<CR>", { desc = desc })
end

-- general
map("n", ";", ":", { desc = "type a command" })
map("i", "jk", "<Esc>", { desc = "leave insert mode" })
cmd("n", "<Esc>", "noh", "clear search highlight")
cmd({ "n", "i", "x" }, "<C-s>", "w", "save file")
cmd("n", "<C-c>", "%y+", "copy whole file")
map("n", "<leader>/", "gcc", { desc = "comment line on/off", remap = true })
map("x", "<leader>/", "gc", { desc = "comment selection on/off", remap = true })
map({ "n", "x" }, "<leader>fm", function()
  require("conform").format { lsp_format = "fallback" }
end, { desc = "format file" })
map("n", "<leader>?", function()
  require("cheatsheet").open()
end, { desc = "search all keys" })
map("n", "<leader>ch", function()
  require("cheatsheet").open()
end, { desc = "search all keys" })

-- move while typing
map("i", "<C-h>", "<Left>", { desc = "move left" })
map("i", "<C-l>", "<Right>", { desc = "move right" })
map("i", "<C-j>", "<Down>", { desc = "move down" })
map("i", "<C-k>", "<Up>", { desc = "move up" })
map("i", "<C-b>", "<Esc>^i", { desc = "start of line" })
map("i", "<C-e>", "<End>", { desc = "end of line" })

-- windows
map("n", "<C-h>", "<C-w>h", { desc = "window left" })
map("n", "<C-l>", "<C-w>l", { desc = "window right" })
map("n", "<C-j>", "<C-w>j", { desc = "window below" })
map("n", "<C-k>", "<C-w>k", { desc = "window above" })

-- open files (the bar on top)
map("n", "<Tab>", function()
  require("nvchad.tabufline").next()
end, { desc = "next open file" })
map("n", "<S-Tab>", function()
  require("nvchad.tabufline").prev()
end, { desc = "previous open file" })
map("n", "<leader>x", function()
  require("nvchad.tabufline").close_buffer()
end, { desc = "close file" })
cmd("n", "<leader>b", "enew", "new empty file")

-- find
cmd("n", "<C-n>", "NvimTreeToggle", "file tree on/off")
cmd("n", "<leader>e", "NvimTreeFocus", "go to file tree")
cmd("n", "<leader>ff", "Telescope find_files", "find file")
cmd("n", "<leader>fa", "Telescope find_files follow=true no_ignore=true hidden=true", "find any file, also hidden")
cmd("n", "<leader>fo", "Telescope oldfiles", "recent files")
cmd("n", "<leader>fb", "Telescope buffers", "find open file")
cmd("n", "<leader>fw", "Telescope live_grep", "search text in project")
cmd("n", "<leader>fz", "Telescope current_buffer_fuzzy_find", "search text in this file")

-- terminals
local function term(pos, id)
  return function()
    require("nvchad.term").toggle { pos = pos, id = id }
  end
end
map({ "n", "t" }, "<A-i>", term("float", "floatTerm"), { desc = "floating terminal on/off" })
map({ "n", "t" }, "<A-h>", term("sp", "htoggleTerm"), { desc = "terminal below on/off" })
map({ "n", "t" }, "<A-v>", term("vsp", "vtoggleTerm"), { desc = "terminal at the side on/off" })
map("t", "<C-x>", "<C-\\><C-n>", { desc = "leave typing in terminal" })

-- commands
pcall(vim.api.nvim_del_user_command, "NvCheatsheet")
vim.api.nvim_create_user_command("Cheatsheet", function(o)
  require("cheatsheet").open(o.args)
end, { nargs = "*", desc = "Search all keys" })
vim.cmd [[cnoreabbrev <expr> cheatsheet getcmdtype() == ":" && getcmdline() ==# "cheatsheet" ? "Cheatsheet" : "cheatsheet"]]

vim.api.nvim_create_user_command("FormatToggle", function()
  vim.g.disable_autoformat = not vim.g.disable_autoformat
  vim.notify("Format on save: " .. (vim.g.disable_autoformat and "off" or "on"))
end, { desc = "Turn format on save off/on" })

vim.api.nvim_create_user_command("SetupTools", function()
  require("setup").run()
end, { desc = "Install language servers, formatters and syntax colors" })
