-- Installs everything outside of the plugins: language servers, formatters and
-- syntax colors. Used by install.sh, or run :SetupTools.
local M = {}

M.tools = {
  "basedpyright",
  "ruff", -- Python
  "vtsls",
  "eslint-lsp",
  "prettier",
  "prettierd", -- JavaScript, TypeScript
  "html-lsp",
  "css-lsp",
  "clangd", -- C, C++
  "lua-language-server",
  "stylua",
  "tree-sitter-cli", -- builds the syntax colors
}

local function say(text)
  if #vim.api.nvim_list_uis() == 0 then
    io.stdout:write(text .. "\n")
  else
    vim.notify(text)
  end
end

local function install_tools()
  require("lazy").load { plugins = { "mason.nvim" } }
  local registry = require "mason-registry"
  local refreshed = false
  registry.refresh(function()
    refreshed = true
  end)
  vim.wait(60000, function()
    return refreshed
  end, 100)

  local waiting, failed = 0, {}
  for _, name in ipairs(M.tools) do
    local found, package = pcall(registry.get_package, name)
    if not found then
      failed[#failed + 1] = name
    elseif not package:is_installed() then
      waiting = waiting + 1
      package:install(
        {},
        vim.schedule_wrap(function(ok)
          waiting = waiting - 1
          say((ok and "  installed " or "  FAILED ") .. name)
          if not ok then
            failed[#failed + 1] = name
          end
        end)
      )
    end
  end
  if not vim.wait(600000, function()
    return waiting == 0
  end, 100) then
    failed[#failed + 1] = waiting .. " tools that took too long"
  end
  return failed
end

local function install_colors()
  require("lazy").load { plugins = { "nvim-treesitter" } }
  local languages = require("lazy.core.config").plugins["nvim-treesitter"].opts.ensure_installed
  local ok, done = pcall(function()
    return require("nvim-treesitter").install(languages):wait(600000)
  end)
  return ok and done
end

-- true when everything is installed
function M.run()
  say "Language servers and formatters..."
  local failed = install_tools()
  say "Syntax colors..."
  if not install_colors() then
    failed[#failed + 1] = "some syntax colors"
  end
  say(#failed == 0 and "All tools are ready" or "Could not install: " .. table.concat(failed, ", "))
  return #failed == 0
end

return M
