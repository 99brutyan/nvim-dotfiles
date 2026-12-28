-- Reads commits and files from git
local M = {}

function M.start(root, ...)
  return vim.system { "git", "-C", root, "-c", "log.showSignature=false", "-c", "core.quotePath=false", ... }
end

function M.find_root()
  local dir = vim.fn.expand "%:p:h"
  return vim.fn.isdirectory(dir) == 1 and vim.fs.root(dir, ".git") or vim.fs.root(vim.fn.getcwd(), ".git")
end

-- newest commits of all branches, as text for M.parse
function M.log(root, limit)
  local out = M.start(
    root,
    "log",
    "--exclude=refs/stash",
    "--all",
    "HEAD",
    "--date-order",
    "--max-count=" .. limit,
    "--format=%h%x1f%p%x1f%an%x1f%at%x1f%D%x1f%s"
  ):wait()
  return out.code == 0 and out.stdout or ""
end

function M.parse(raw)
  local commits = {}
  for line in vim.gsplit(raw, "\n", { trimempty = true }) do
    local f = vim.split(line, "\31", { plain = true })
    commits[#commits + 1] = {
      hash = f[1],
      parents = vim.split(f[2], " ", { trimempty = true }),
      author_name = f[3],
      time = tonumber(f[4]),
      author_date = "",
      refs = vim.split(f[5], ", ", { trimempty = true }),
      msg = f[6] ~= "" and f[6] or "(no message)",
      branch_names = {},
      tags = {},
    }
  end
  return commits
end

-- message and changed files of one commit
function M.details(root, commit)
  local args = { "diff-tree", "-r", "--root", "-M", "--raw", "--numstat", "-z", "--no-commit-id", "--no-abbrev" }
  if commit.parents[1] then
    args[#args + 1] = commit.parents[1]
  end
  args[#args + 1] = commit.hash

  -- both at the same time
  local show, tree =
    M.start(root, "show", "-s", "--format=%H%x1f%an <%ae>%x1f%B", commit.hash), M.start(root, unpack(args))
  local info = vim.split(show:wait().stdout, "\31", { plain = true })

  -- first all files with their versions, then the line counts in the same order
  local parts = vim.split(tree:wait().stdout, "\0", { plain = true })
  local files, i, n = {}, 1, 0
  while i <= #parts do
    local old_blob, new_blob, status = parts[i]:match "^:%d+ %d+ (%x+) (%x+) (%a)"
    local add, del, path = parts[i]:match "^(%S+)\t(%S+)\t(.*)$"
    if status then
      local moved = status == "R" or status == "C"
      files[#files + 1] = {
        old_blob = old_blob,
        new_blob = new_blob,
        status = (status == "A" or status == "D" or status == "R") and status or status == "C" and "A" or "M",
        old_path = parts[i + 1],
        path = parts[i + (moved and 2 or 1)],
      }
      i = i + (moved and 3 or 2)
    elseif add then
      n = n + 1
      if files[n] then
        files[n].add, files[n].del = tonumber(add), tonumber(del)
      end
      i = i + (path == "" and 3 or 1)
    else
      i = i + 1
    end
  end
  table.sort(files, function(a, b)
    local da, db = vim.fs.dirname(a.path), vim.fs.dirname(b.path)
    if da ~= db then
      return da < db
    end
    return a.path < b.path
  end)
  return { hash = info[1], author = info[2], body = vim.trim(info[3] or ""), files = files }
end

-- the file before and after the commit
function M.versions(root, file)
  local function read(id)
    return not id:match "^0+$" and M.start(root, "cat-file", "blob", id) or nil
  end
  local old, new = read(file.old_blob), read(file.new_blob)
  return old and old:wait().stdout or "", new and new:wait().stdout or ""
end

return M
