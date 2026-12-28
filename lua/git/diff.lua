-- Side by side view (diffview.nvim) and moving between changes
local M = {}
local reopen -- project whose history opened the side by side view

-- changes of one commit, or of all commits from `oldest` to `newest`
function M.open(root, newest, oldest, file)
  oldest = oldest or newest
  local base = oldest.parents[1] or (oldest ~= newest and oldest.hash)
  reopen = root
  local cmd = {
    "DiffviewOpen",
    "-C" .. vim.fn.fnameescape(root),
    base and base .. ".." .. newest.hash or newest.hash .. "^!",
  }
  if file then
    cmd[#cmd + 1] = "--selected-file=" .. vim.fn.fnameescape(root .. "/" .. file)
  end
  vim.cmd(table.concat(cmd, " "))
end

-- closes the view and returns to the history if it came from there
function M.close()
  vim.cmd "DiffviewClose"
  if reopen then
    local root = reopen
    reopen = nil
    require("git.history").open(root)
  end
end

-- F7 / Shift+F7: next or previous change, in the editor or side by side
function M.step_change(step)
  if not vim.wo.diff then
    return require("gitsigns").nav_hunk(step > 0 and "next" or "prev")
  end
  local before = vim.fn.line "."
  vim.cmd("normal! " .. (step > 0 and "]c" or "[c"))
  if vim.fn.line "." ~= before then
    vim.cmd "normal! zz"
  elseif require("diffview.lib").get_current_view() then
    require("diffview.actions")[step > 0 and "select_next_entry" or "select_prev_entry"]()
  end
end

function M.foldtext()
  return ("  ⋯  %d unchanged lines"):format(vim.v.foldend - vim.v.foldstart + 1)
end

-- called by diffview for each side
function M.setup_window(_, win, ctx)
  vim.wo[win][0].foldtext = "v:lua.require'git.diff'.foldtext()"
  vim.wo[win][0].winbar = ctx.symbol == "a" and "%#GitTreeDim#  Before"
    or "%#GitTreeDim#  After%=F7 / Shift+F7 change   Tab file   q close  "
end

return M
