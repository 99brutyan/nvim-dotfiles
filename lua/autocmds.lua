-- Replaces nvchad.autocmds, which sets up every opened file twice

-- "FilePost" loads the plugins that are only needed once a file is open
vim.api.nvim_create_autocmd({ "UIEnter", "BufReadPost", "BufNewFile" }, {
  group = vim.api.nvim_create_augroup("NvFilePost", { clear = true }),
  callback = function(args)
    if args.event == "UIEnter" then
      vim.g.ui_entered = true
    end
    local buf = vim.api.nvim_buf_is_valid(args.buf) and args.buf or vim.api.nvim_get_current_buf()
    if vim.g.ui_entered and vim.api.nvim_buf_get_name(buf) ~= "" and vim.bo[buf].buftype ~= "nofile" then
      vim.api.nvim_del_augroup_by_name "NvFilePost"
      -- a moment later: the file shows first, and language servers can only
      -- attach outside of this autocommand
      vim.schedule(function()
        vim.api.nvim_exec_autocmds("User", { pattern = "FilePost", modeline = false })
      end)
    end
  end,
})

-- syntax colors. The first file of a language takes 50-250 ms to prepare, so
-- show the text first and color it right after.
local prepared = {}

local function color(buf)
  if vim.api.nvim_buf_is_loaded(buf) and not vim.treesitter.highlighter.active[buf] then
    pcall(vim.treesitter.start, buf)
  end
end

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    if prepared[args.match] then
      return color(args.buf)
    end
    prepared[args.match] = true
    vim.schedule(function()
      vim.cmd.redraw()
      color(args.buf)
    end)
  end,
})

vim.api.nvim_create_user_command("TSInstallAll", function()
  local spec = require("lazy.core.config").plugins["nvim-treesitter"]
  require("nvim-treesitter").install(spec.opts.ensure_installed)
end, { desc = "Install syntax colors from the list in lua/plugins/code.lua" })
