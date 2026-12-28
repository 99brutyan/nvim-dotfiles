require("nvchad.configs.lspconfig").defaults()

-- drop NvChad keys that are rarely useful (Space D does the same as g r t)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    for _, keys in ipairs { "<leader>wa", "<leader>wr", "<leader>wl", "<leader>D" } do
      pcall(vim.keymap.del, "n", keys, { buffer = args.buf })
    end

    local definition = require "definition"
    definition.track(vim.lsp.get_client_by_id(args.data.client_id))
    vim.keymap.set("n", "gd", definition.go, { buffer = args.buf, desc = "go to definition" })
  end,
})

vim.lsp.config("clangd", {
  cmd = { "clangd", "--background-index", "--clang-tidy", "--completion-style=detailed" },
})

-- Python: completion and navigation. Ruff reports the mistakes, so strict type
-- checking stays off (it gives many false errors in Django projects).
vim.lsp.config("basedpyright", {
  settings = { basedpyright = { analysis = { typeCheckingMode = "off" } } },
  before_init = function(_, config)
    -- use the project's own virtual environment
    for _, name in ipairs { ".venv", "venv", "env" } do
      local python = (config.root_dir or vim.fn.getcwd()) .. "/" .. name .. "/bin/python"
      if vim.fn.executable(python) == 1 then
        config.settings.python = { pythonPath = python }
        return
      end
    end
  end,
})

-- Real mistakes only (undefined names, unused imports, broken syntax).
-- A project's own ruff rules win over these.
vim.lsp.config("ruff", {
  init_options = {
    settings = {
      configurationPreference = "filesystemFirst",
      lint = { select = { "E4", "E7", "E9", "F" } },
    },
  },
})

vim.lsp.enable { "html", "cssls", "clangd", "basedpyright", "ruff", "vtsls", "eslint" }
