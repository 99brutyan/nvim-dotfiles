require "nvchad.options"

vim.o.clipboard = "unnamedplus"

-- comparing files: match similar lines and highlight the exact changed words
vim.o.diffopt = "internal,filler,closeoff,indent-heuristic,algorithm:histogram,linematch:60,inline:word"
vim.opt.fillchars:append { diff = "╱", fold = " " }
