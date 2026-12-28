-- Options: https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
---@type ChadrcConfig
local M = {}
local code = require "configs.vscolors"

-- Statusline pills: transparent around the rounded caps, colors from kitty.conf
local hl = {
  St_file_bg = { bg = "purple" },
  St_file_txt = { fg = "white" },
  St_file_sep = { fg = "purple", bg = "NONE" },
  St_cwd_bg = { bg = "nord_blue" },
  St_cwd_txt = { fg = "white" },
  St_cwd_sep = { fg = "nord_blue", bg = "NONE" },
  St_Pos_bg = { bg = "teal" },
  St_Pos_txt = { fg = "white" },
  St_Pos_sep = { fg = "teal", bg = "NONE" },
}

-- JetBrains colors for changes: green added, blue changed, gray deleted
hl.DiffAdd = { bg = "#253B2E", fg = "NONE" }
hl.DiffChange = { bg = "#26344A", fg = "NONE" }
hl.DiffText = { bg = "#3B5F94", fg = "NONE" }
hl.DiffDelete = { bg = "#484A4A", fg = "NONE" }
local git_hl = {
  DiffTextAdd = { bg = "#3B5F94" },
  DiffviewDiffDeleteDim = { fg = "#393B40" },
  GitSignsAdd = { fg = "#549159" },
  GitSignsChange = { fg = "#548AF7" },
  GitSignsDelete = { fg = "#868A91" },
}

for _, mode in ipairs {
  "Normal",
  "Visual",
  "Insert",
  "Terminal",
  "NTerminal",
  "Replace",
  "Confirm",
  "Command",
  "Select",
} do
  hl["St_" .. mode .. "ModeSep"] = { bg = "NONE" }
  hl["St_" .. mode .. "Mode"] = { bold = true }
end

M.base46 = {
  theme = "vscode_dark",
  transparency = true, -- kitty draws the background, so its color, opacity and blur apply here
  integrations = { "dap" },
  hl_override = vim.tbl_extend("error", hl, code.override),
  hl_add = vim.tbl_extend("error", code.add, git_hl),

  -- Shades matching kitty.conf, for the elements that stay solid
  changed_themes = {
    vscode_dark = {
      base_30 = {
        black = "#121826", -- background
        darker_black = "#11151F", -- tab_bar_background
        black2 = "#1C2236", -- inactive_tab_background
        one_bg = "#1C2236",
        one_bg2 = "#2A3048", -- inactive_border_color
        one_bg3 = "#2A3048",
        line = "#2A3048",
        statusline_bg = "#11151F",
        -- lighter than stock, to stay readable over the blur
        grey = "#5A5F7D",
        grey_fg = "#84839A",
        light_grey = "#A6A9C4", -- inactive_tab_foreground
      },
      base_16 = {
        base00 = "#121826",
        base01 = "#1C2236",
        base02 = "#264F78", -- Visual Studio selection
        base03 = "#2A3048",
        base05 = "#DCDCDC",
      },
    },
  },
}

M.ui = {
  statusline = { theme = "minimal", separator_style = "round" },
}

return M
