require "nvchad.autocmds"

local autocmd = vim.api.nvim_create_autocmd

-- Julia highlighting enhancements
autocmd("FileType", {
  pattern = "julia",
  callback = function()
    -- Enable julia-vim extra colors
    vim.g.julia_highlight_operators = 1
    vim.g.julia_highlight_funccalls = 1

    -- Link extra colors to standard groups
    vim.api.nvim_set_hl(0, "juliaFunctionCall", { link = "Function" })
    vim.api.nvim_set_hl(0, "juliaParDelim", { link = "Delimiter" })
    vim.api.nvim_set_hl(0, "juliaSemicolon", { link = "Delimiter" })
    vim.api.nvim_set_hl(0, "juliaComma", { link = "Delimiter" })
    vim.api.nvim_set_hl(0, "juliaMacro", { link = "Macro" })
    vim.api.nvim_set_hl(0, "juliaType", { link = "Type" })

    -- TreeSitter overrides for Julia if theme is lacking
    vim.api.nvim_set_hl(0, "@function.julia", { link = "Function" })
    vim.api.nvim_set_hl(0, "@function.call.julia", { link = "Function" })
    vim.api.nvim_set_hl(0, "@variable.julia", { link = "Identifier" })
    vim.api.nvim_set_hl(0, "@variable.parameter.julia", { link = "Identifier" })
    vim.api.nvim_set_hl(0, "@keyword.import.julia", { link = "Include" })
    vim.api.nvim_set_hl(0, "@module.julia", { link = "Include" })
    vim.api.nvim_set_hl(0, "@type.julia", { link = "Type" })
  end,
})
