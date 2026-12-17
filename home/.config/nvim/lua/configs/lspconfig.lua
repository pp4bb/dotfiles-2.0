require("nvchad.configs.lspconfig").defaults()

if vim.fn.executable("lua-language-server") == 0 then vim.lsp.enable("lua_ls", false) end

local servers = { "html", "cssls" }
for _, name in ipairs(servers) do
  local cmd = vim.lsp.config[name].cmd
  if type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1 then
    vim.lsp.enable(name)
  end
end

-- Add the user's lsp server configurations
local nvlsp = require("nvchad.configs.lspconfig")

-- We add ruff here as it is now an LSP and it's more stable than using it in none-ls
local extra_servers = { "pyright", "julials", "ruff" }

for _, lsp in ipairs(extra_servers) do
  local opts = {
    on_attach = nvlsp.on_attach,
    on_init = nvlsp.on_init,
    capabilities = nvlsp.capabilities,
  }

  if lsp == 'julials' then
    -- Julia needs the explicit env where LanguageServer.jl is installed
    opts.cmd = {
      "julia",
      "--project=@nvim-lspconfig",
      "--startup-file=no",
      "--history-file=no",
      "-e",
      "using LanguageServer; runserver()",
    }
    opts.settings = {
      julia = {
        symbolCacheDownload = true,
        lint = {
          missingrefs = "none",
        },
      },
    }
    opts.handlers = {
      ["textDocument/publishDiagnostics"] = function(err, result, ctx, cfg)
        if not result or not result.diagnostics then return end
        local filtered = {}
        for _, d in ipairs(result.diagnostics) do
          if d.code ~= "UnusedBinding" then
            table.insert(filtered, d)
          end
        end
        result.diagnostics = filtered
        if vim.lsp.handlers["textDocument/publishDiagnostics"] then
           vim.lsp.handlers["textDocument/publishDiagnostics"](err, result, ctx, cfg)
        end
      end,
    }
  end

  if lsp == "ruff" then
    opts.on_attach = function(client, bufnr)
      -- Disable hover in favor of Pyright
      client.server_capabilities.hoverProvider = false
      nvlsp.on_attach(client, bufnr)
    end
  end

  vim.lsp.config(lsp, opts)
  local binary = ({ pyright = "pyright-langserver", julials = "julia", ruff = "ruff" })[lsp]
  if vim.fn.executable(binary) == 1 then vim.lsp.enable(lsp) end
end
