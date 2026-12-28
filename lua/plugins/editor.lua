return {
  -- Jump anywhere on screen
  {
    "folke/flash.nvim",
    opts = { modes = { search = { enabled = false } } },
    keys = {
      {
        "s",
        function()
          require("flash").jump()
        end,
        mode = { "n", "x", "o" },
        desc = "jump on screen",
      },
    },
  },

  -- Error list
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>tt", "<cmd>Trouble diagnostics toggle<CR>", desc = "trouble all errors" },
      { "<leader>tb", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "trouble errors in this file" },
    },
  },

  -- Session restore, saved per folder on exit
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {},
    keys = {
      {
        "<leader>qs",
        function()
          require("persistence").load()
        end,
        desc = "session restore this folder",
      },
      {
        "<leader>ql",
        function()
          require("persistence").load { last = true }
        end,
        desc = "session restore last",
      },
    },
    init = function()
      -- the file tree can't be restored from a session, so close it before saving
      vim.api.nvim_create_autocmd("User", {
        pattern = "PersistenceSavePre",
        callback = function()
          pcall(vim.cmd, "NvimTreeClose")
        end,
      })
    end,
  },

  -- Smooth scrolling
  { "karb94/neoscroll.nvim", event = "User FilePost", opts = { duration_multiplier = 0.6 } },
}
