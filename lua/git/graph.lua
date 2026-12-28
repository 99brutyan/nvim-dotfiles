-- Branch lines of the git history. gitgraph.nvim computes them, kitty draws them.
local M = {}

M.MAX_WIDTH = 30

local symbols = {
  merge_commit = "",
  commit = "",
  merge_commit_end = "",
  commit_end = "",
  GVER = "",
  GHOR = "",
  GCLD = "",
  GCRD = "╭",
  GCLU = "",
  GCRU = "",
  GLRU = "",
  GLRD = "",
  GLUD = "",
  GRUD = "",
  GFORKU = "",
  GFORKD = "",
  GRUDCD = "",
  GRUDCU = "",
  GLUDCD = "",
  GLUDCU = "",
  GLRDCL = "",
  GLRDCR = "",
  GLRUCL = "",
  GLRUCR = "",
}

function M.compute(commits)
  return require("gitgraph.core")._gitgraph(commits, {}, symbols, {})
end

function M.width(rows)
  local width = 3
  for _, row in ipairs(rows) do
    width = math.max(width, math.min(#row.cells, M.MAX_WIDTH))
  end
  return width
end

-- branch lines for one row, as colored pieces
function M.pieces(row)
  local pieces, color = {}, nil
  for j = math.min(#row.cells, M.MAX_WIDTH), 1, -1 do
    local cell = row.cells[j]
    if cell.commit then
      color = "Lane" .. (math.floor(j / 2) % 5 + 1)
    end
    -- horizontal lines take the color of the branch to their right
    table.insert(pieces, 1, { cell.symbol or " ", color })
  end
  return pieces
end

-- false for rows with only straight lines, those are left out
function M.has_bends(row)
  for _, cell in ipairs(row.cells) do
    if cell.symbol ~= " " and cell.symbol ~= symbols.GVER then
      return true
    end
  end
  return false
end

return M
