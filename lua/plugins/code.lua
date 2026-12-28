-- These are only formatted on save in projects that have their own style rules.
-- Space f m formats any file by hand.
local prettier_rules = {
  ".prettierrc",
  ".prettierrc.json",
  ".prettierrc.yml",
  ".prettierrc.yaml",
  ".prettierrc.js",
  ".prettierrc.cjs",
  ".prettierrc.mjs",
  ".prettierrc.toml",
  "prettier.config.js",
  "prettier.config.cjs",
  "prettier.config.mjs",
}
local needs_rules = {
  python = { "ruff.toml", ".ruff.toml", "pyproject.toml" },
  javascript = prettier_rules,
  javascriptreact = prettier_rules,
  typescript = prettier_rules,
  typescriptreact = prettier_rules,
}

-- prettierd keeps running in the background, so saving stays fast
local prettier = { "prettierd", "prettier", stop_after_first = true }

return {
  -- NvChad extras that nothing here uses
  { "nvzone/menu", enabled = false },
  { "nvzone/minty", enabled = false },

  -- Format on save (:FormatToggle turns it off/on)
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        c = { "clang-format" },
        cpp = { "clang-format" },
        html = prettier,
        css = prettier,
        javascript = prettier,
        javascriptreact = prettier,
        typescript = prettier,
        typescriptreact = prettier,
        python = { "ruff_format" },
      },
      format_on_save = function(buf)
        local rules = needs_rules[vim.bo[buf].filetype]
        if vim.g.disable_autoformat or (rules and not vim.fs.root(buf, rules)) then
          return
        end
        return { timeout_ms = 2000, lsp_format = "never" }
      end,
    },
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- Syntax colors: add a language here, then run :TSInstallAll
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "python",
        "javascript",
        "jsdoc",
        "typescript",
        "tsx",
        "html",
        "css",
        "json",
        "yaml",
        "toml",
        "sql",
        "dockerfile",
        "c",
        "cpp",
        "cmake",
        "make",
        "bash",
        "nu",
        "diff",
        "regex",
        "markdown",
        "markdown_inline",
        "lua",
        "luadoc",
        "printf",
        "vim",
        "vimdoc",
      },
    },
  },
}
