return {
  {
    "stevearc/conform.nvim",
    -- event = 'BufWritePre', -- uncomment for format on save
    opts = require "configs.conform",
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      {
        "rmagatti/goto-preview",
        config = function()
          require("goto-preview").setup()
        end
      },
      "JuliaEditorSupport/julia-vim",
      {
        "SmiteshP/nvim-navbuddy",
        dependencies = { "SmiteshP/nvim-navic", "MunifTanjim/nui.nvim" },
        opts = { lsp = { auto_attach = true } }
      },
      {
        "hedyhli/outline.nvim",
        config = function()
          require("outline").setup()
        end,
      },
      {
        "folke/trouble.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = {
          modes = { test = { mode = "diagnostics", preview = { type = "split", relative = "win", position = "right", size = 0.3 } } },
        },
      },
      {
        "folke/todo-comments.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        opts = {
          keywords = {
            FIX = { icon = " ", color = "#DC2626", alt = { "FIXME", "BUG", "FIXIT", "ISSUE" } },
            TODO = { icon = " ", color = "#2563EB" },
            HACK = { icon = " ", color = "#FBBF24" },
            WARN = { icon = " ", color = "#FBBF24", alt = { "WARNING", "XXX" } },
            PERF = { icon = " ", color = "#7C3AED", alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
            NOTE = { icon = " ", color = "#10B981", alt = { "INFO" } },
            TEST = { icon = "⏲ ", color = "#ff7b00", alt = { "TESTING", "PASSED", "FAILED" } },
          },
        }
      },
    },
    config = function()
      require "configs.lspconfig"
    end,
  },
  { import = "nvchad.blink.lazyspec" },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    -- This configuration pins the legacy master API.
    config = function(_, opts)
      require("nvim-treesitter.configs").setup(opts)
    end,
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "julia", "bash" })
      opts.highlight = { enable = true }
      opts.indent = { enable = true }
      return opts
    end,
  },
  {
    "utilyre/barbecue.nvim",
    name = "barbecue",
    version = "*",
    dependencies = { "SmiteshP/nvim-navic", "nvim-tree/nvim-web-devicons" },
    opts = {},
    lazy = false,
  },
  { "MattesGroeger/vim-bookmarks", lazy = false },
  {
    "kdheepak/lazygit.nvim",
    lazy = true,
    cmd = {
      "LazyGit",
      "LazyGitConfig",
      "LazyGitCurrentFile",
      "LazyGitFilter",
      "LazyGitFilterCurrentFile",
    },
    -- optional for floating window border decoration
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
  },
  {
    "tpope/vim-fugitive",
    lazy = false,
  },
  {
    url = "https://codeberg.org/andyg/leap.nvim",
    event = "BufRead",
    dependencies = { "tpope/vim-repeat" },
    config = function()
      vim.keymap.set({ "n", "x", "o" }, "s", "<Plug>(leap-forward)")
      vim.keymap.set({ "n", "x", "o" }, "S", "<Plug>(leap-backward)")
      vim.keymap.set({ "n", "x", "o" }, "gs", "<Plug>(leap-from-window)")
    end
  },
  { "wfxr/minimap.vim", lazy = true,
    cmd = { "MinimapToggle", "MinimapRefresh", "MinimapRescan", "MinimapUpdateHighlight" },
  },
  {
    "mason-org/mason.nvim", -- tools are installed manually on each PC
  },
  {
    "nvimtools/none-ls.nvim",
    ft = { "python", "julia" },
    opts = function()
      return require("configs.null-ls")
    end,
  },
  {
    "cameron-wags/rainbow_csv.nvim",
    config = true,
    ft = { "csv", "tsv", "csv_semicolon", "csv_whitespace", "csv_pipe", "rfc_csv", "rfc_semicolon" },
    cmd = { "RainbowDelim", "RainbowDelimSimple", "RainbowDelimQuoted", "RainbowMultiDelim" }
  },
  {
    "iamcco/markdown-preview.nvim",
    ft = { "markdown" },
    cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
    build = vim.fn.executable("npm") == 1 and "cd app && npm install" or false,
    init = function()
      vim.g.mkdp_filetypes = { "markdown" }
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "tom-anders/telescope-vim-bookmarks.nvim",
      "nvim-telescope/telescope-file-browser.nvim",
      "nvim-lua/popup.nvim",
      "nvim-lua/plenary.nvim",
    },
    opts = function()
      return require("configs.overwrites").telescope
    end,
  },
  {
    "nvim-telescope/telescope-media-files.nvim",
    config = function()
      require("telescope").load_extension("media_files")
    end,
    lazy = false,
  },
  { "christoomey/vim-tmux-navigator", lazy = false },
}
