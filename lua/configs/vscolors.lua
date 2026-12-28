-- Visual Studio dark code colors
local blue, control, type_, func = "#569CD6", "#D8A0DF", "#4EC9B0", "#DCDCAA"
local var, member, text, gray = "#9CDCFE", "#DADADA", "#DCDCDC", "#9B9B9B"
local comment, string_, number, macro = "#57A64A", "#D69D85", "#B5CEA8", "#BEB7FF"

local function set(groups)
  local hl = {}
  for color, names in pairs(groups) do
    for _, name in ipairs(names) do
      hl[name] = { fg = color }
    end
  end
  return hl
end

return {
  -- groups the theme already defines
  override = set {
    [comment] = { "Comment", "@comment" },
    [string_] = { "String", "Character", "@string", "@character" },
    ["#FFD68F"] = { "SpecialChar", "@string.escape" },
    [number] = { "Number", "Float", "@number", "@number.float" },
    [blue] = {
      "Keyword",
      "Boolean",
      "StorageClass",
      "Structure",
      "Typedef",
      "Statement",
      "@keyword",
      "@keyword.function",
      "@keyword.operator",
      "@keyword.storage",
      "@type.builtin",
      "@constant.builtin",
      "@variable.builtin",
      "@tag",
    },
    [control] = {
      "Conditional",
      "Repeat",
      "@keyword.return",
      "@keyword.conditional",
      "@keyword.conditional.ternary",
      "@keyword.repeat",
      "@keyword.exception",
    },
    [type_] = { "Type", "@constructor", "@attribute" },
    [func] = {
      "Function",
      "@function",
      "@function.builtin",
      "@function.call",
      "@function.method",
      "@function.method.call",
    },
    [macro] = { "@function.macro", "@constant.macro", "@constant" },
    [gray] = { "PreProc", "Include", "Define", "@keyword.directive", "@keyword.directive.define" },
    [var] = { "Identifier", "@variable", "@variable.parameter", "@tag.attribute" },
    [member] = { "@variable.member", "@property", "@module" },
    ["#B4B4B4"] = { "Operator", "@operator" },
    [text] = { "Delimiter", "@punctuation.bracket", "@punctuation.delimiter" },
  },

  -- language-specific extras
  add = set {
    [control] = { "@keyword.import.javascript", "@keyword.coroutine" },
    [var] = { "@property.css", "@property.json" },
    ["#D7BA7D"] = { "@type.css", "@tag.css", "@constant.css" },
    ["#808080"] = { "@tag.delimiter.html" },
  },
}
