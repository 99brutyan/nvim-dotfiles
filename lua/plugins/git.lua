-- Git: history window (lua/git/), side by side view, change bars in the editor
local function git_key(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { desc = desc })
end
local function step(n)
  return function()
    require("git.diff").step_change(n)
  end
end

return {
  {
    "isakbm/gitgraph.nvim",
    init = function()
      vim.api.nvim_create_user_command("GitTree", function()
        require("git.history").open()
      end, { desc = "Git history" })
      git_key("<leader>gl", "<cmd>GitTree<CR>", "git history tree")
      git_key("<leader>gd", "<cmd>DiffviewOpen<CR>", "git my uncommitted changes")
      git_key("<F7>", step(1), "git next change")
      git_key("<S-F7>", step(-1), "git previous change")
      git_key("<F19>", step(-1), "git previous change") -- how some terminals send Shift+F7
      git_key("<leader>gp", "<cmd>Gitsigns preview_hunk_inline<CR>", "git show what this block was before")
      git_key("<leader>gr", "<cmd>Gitsigns reset_hunk<CR>", "git undo this block")
      git_key("<leader>gs", "<cmd>Gitsigns stage_hunk<CR>", "git stage / unstage this block")
    end,
  },

  {
    "lewis6991/gitsigns.nvim",
    opts = function(_, opts)
      local signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "▸" },
        topdelete = { text = "▸" },
        changedelete = { text = "▎" },
      }
      return vim.tbl_deep_extend("force", opts, { signs = signs, signs_staged = signs })
    end,
  },

  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    opts = function()
      dofile(vim.g.base46_cache .. "git")
      local q = {
        {
          "n",
          "q",
          function()
            require("git.diff").close()
          end,
          { desc = "close changes" },
        },
      }
      return {
        enhanced_diff_hl = true,
        keymaps = { view = q, file_panel = q, file_history_panel = q },
        hooks = {
          diff_buf_win_enter = function(...)
            require("git.diff").setup_window(...)
          end,
        },
      }
    end,
  },

  -- Commit, push, pull
  {
    "kdheepak/lazygit.nvim",
    cmd = "LazyGit",
    dependencies = "nvim-lua/plenary.nvim",
    keys = { { "<leader>gg", "<cmd>LazyGit<CR>", desc = "git open lazygit" } },
  },
}
