local augroup = vim.api.nvim_create_augroup("LspFormatting", {})
local null_ls = require('null-ls')
local methods = require('null-ls.methods')
local helpers = require('null-ls.helpers')

local julia = {
  method = methods.internal.FORMATTING,
  name = 'JuliaFormatter',
  meta = {
    url = "https://github.com/domluna/JuliaFormatter.jl",
    description = 'Format Julia code with JuliaFormatter',
  },
  filetypes = {'julia'},
  generator = helpers.formatter_factory{
    command = 'juliafmt',
    to_temp_file = true,
    from_temp_file = true,
    args = { '$FILENAME' },
  }
}

local opts = {
  sources = vim.tbl_values({
    vim.fn.executable('black') == 1 and null_ls.builtins.formatting.black or nil,
    vim.fn.executable('mypy') == 1 and null_ls.builtins.diagnostics.mypy.with({
      extra_args = function()
      local virtual = os.getenv("VIRTUAL_ENV") or os.getenv("CONDA_PREFIX") or "/usr"
      return { "--python-executable", virtual .. "/bin/python3" }
      end,
    }) or nil,
    vim.fn.executable('juliafmt') == 1 and julia or nil,
  }),
  on_attach = function(client, bufnr)
    if client.supports_method('textDocument/formatting') then
      vim.api.nvim_clear_autocmds({ group = augroup, buffer = bufnr })
      vim.api.nvim_create_autocmd('BufWritePre', {
        group = augroup,
        buffer = bufnr,
        callback = function()
          vim.lsp.buf.format({bufnr = bufnr})
        end,
      })
    end
  end,
}
return opts
