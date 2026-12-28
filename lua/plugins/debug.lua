-- C/C++ debugger. Compile with -g first.
local function dap(fn)
  return function()
    require("dap")[fn]()
  end
end

return {
  "mfussenegger/nvim-dap",
  dependencies = {
    { "rcarriga/nvim-dap-ui", dependencies = "nvim-neotest/nvim-nio", opts = {} },
  },
  keys = {
    { "<F5>", dap "continue", desc = "debug start / continue" },
    { "<F10>", dap "step_over", desc = "debug step over" },
    { "<F11>", dap "step_into", desc = "debug step into" },
    { "<F12>", dap "step_out", desc = "debug step out" },
    { "<leader>db", dap "toggle_breakpoint", desc = "debug toggle breakpoint" },
    { "<leader>dq", dap "terminate", desc = "debug stop" },
    {
      "<leader>du",
      function()
        require("dapui").toggle()
      end,
      desc = "debug toggle panels",
    },
  },
  config = function()
    local dap, dapui = require "dap", require "dapui"
    dofile(vim.g.base46_cache .. "dap")

    vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DapBreakpoint" })
    vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DapStopped", linehl = "DapStoppedLine" })

    -- open the panels when debugging starts, close them when it ends
    dap.listeners.before.launch.dapui = function()
      dapui.open()
    end
    dap.listeners.before.event_terminated.dapui = function()
      dapui.close()
    end
    dap.listeners.before.event_exited.dapui = function()
      dapui.close()
    end

    dap.adapters.gdb = { type = "executable", command = "gdb", args = { "--interpreter=dap" } }
    dap.configurations.c = {
      {
        name = "Run program",
        type = "gdb",
        request = "launch",
        cwd = "${workspaceFolder}",
        program = function()
          local path = vim.fn.input("Program: ", vim.fn.getcwd() .. "/", "file")
          return path ~= "" and path or dap.ABORT
        end,
      },
    }
    dap.configurations.cpp = dap.configurations.c
  end,
}
