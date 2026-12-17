require "nvchad.mappings"

local map = vim.keymap.set
local nomap = vim.keymap.del

-- Remove NvChad defaults that conflict with user's preferred custom mappings
pcall(nomap, "n", "<leader>b")
pcall(nomap, "n", "<leader>h")
pcall(nomap, "n", "<leader>ff")
pcall(nomap, "n", "<C-h>")
pcall(nomap, "n", "<C-l>")
pcall(nomap, "n", "<C-j>")
pcall(nomap, "n", "<C-k>")

-- Register WhichKey groups
local wk = require("which-key")
wk.add {
  { "<leader>b", group = "buffer/bookmarks" },
  { "<leader>c", group = "code" },
  { "<leader>d", group = "file-browser" },
  { "<leader>f", group = "dired" },
  { "<leader>g", group = "git" },
  { "<leader>h", group = "help" },
  { "<leader>hb", group = "bindings" },
  { "<leader>i", group = "insert" },
  { "<leader>l", group = "lsp" },
  { "<leader>m", group = "minimap" },
  { "<leader>o", group = "open" },
  { "<leader>p", group = "project" },
  { "<leader>q", group = "session/quit" },
  { "<leader>s", group = "search" },
  { "<leader>t", group = "toggle" },
  { "<leader>w", group = "window" },
  { "g", group = "goto" },
  { "gp", group = "goto-preview" },
}

-- Basics
map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>", { desc = "Escape insert mode" })

-- Bookmarks
map("n", "<leader>bL", "<cmd> Telescope vim_bookmarks all <CR>", { desc = "List bookmarks" })
map("n", "<leader>bm", "<cmd> BookmarkToggle <CR>", { desc = "Toggle bookmark" })
map("n", "<leader>bt", "<cmd> Telescope marks <CR>", { desc = "Telescope bookmarks" })

-- Buffers
map("n", "<leader>b[", "<cmd> bprevious <CR>", { desc = "Previous buffer" })
map("n", "<leader>bp", "<cmd> bprevious <CR>", { desc = "Previous buffer" })
map("n", "<leader>b]", "<cmd> bNext <CR>", { desc = "Next buffer" })
map("n", "<leader>bn", "<cmd> bNext <CR>", { desc = "Next buffer" })
map("n", "<leader>bl", "<cmd> blast <CR>", { desc = "Switch to last buffer" })
map("n", "<leader>bb", "<cmd> Telescope buffers <CR>", { desc = "Telescope buffer" })
map("n", "<leader>bc", "<cmd> lua Clone_buffer() <CR>", { desc = "Clone buffer" })
map("n", "<leader>bd", "<cmd> bdelete <CR>", { desc = "Kill buffer" })
map("n", "<leader>bk", "<cmd> bdelete <CR>", { desc = "Kill buffer" })
map("n", "<leader>bO", "<cmd> %bd|e# <CR>", { desc = "Kill other buffers" })
map("n", "<leader>bK", "<cmd> %bdelete <CR>", { desc = "Kill all buffers" })
map("n", "<leader>bi", "<cmd> buffers <CR>", { desc = "Nvim buffers" })
map("n", "<leader>bN", "<cmd> enew <CR>", { desc = "New empty buffer" })
map("n", "<leader>bs", "<cmd> w <CR>", { desc = "Save buffer" })
map("n", "<leader>bS", "<cmd> wa <CR>", { desc = "Save all buffers" })
map("n", "<leader>by", "<cmd> %y <CR>", { desc = "Yank buffer" })

-- Code
map("n", "<leader>ca", function() vim.lsp.buf.code_action() end, { desc = "LSP code action" })

-- FileBrowser
map("n", "<leader>dd", "<cmd> Telescope file_browser grouped=true <CR>", { desc = "Open telescope browser" })
map("n", "<leader>dj", "<cmd> lua Telescope_file_browser_here() <CR>", { desc = "Browser jump to current" })

-- Files
local pcp = "~/.config/nvim/lua/"
map("n", "<leader>fC", "<cmd> lua Copy_file() <CR>", { desc = "Copy this file" })
map("n", "<leader>fd", "<cmd> Telescope file_browser grouped=true <CR>", { desc = "Find directory" })
map("n", "<leader>fD", "<cmd> lua Delete_file() <CR>", { desc = "Delete this file" })
map("n", "<leader>ff", "<cmd> Telescope file_browser grouped=true <CR>", { desc = "Find file" })
map("n", "<leader>fF", "<cmd> Telescope find_files <CR>", { desc = "Find file from here" })
map("n", "<leader>fp", "<cmd> Telescope find_files cwd=" .. pcp .. "<CR>", { desc = "Find file in private config" })
map("n", "<leader>fP", "<cmd> Telescope file_browser grouped=true cwd=" .. pcp .. "<CR>", { desc = "Browse private config" })
map("n", "<leader>fr", "<cmd> Telescope oldfiles <CR>", { desc = "Find recent files" })
map("n", "<leader>fR", "<cmd> lua Rename_file() <CR>", { desc = "Rename/Move file" })
map("n", "<leader>fs", "<cmd> w <CR>", { desc = "Save file" })
map("n", "<leader>fS", function()
  local name = vim.fn.input("Write file: ")
  if name ~= "" then vim.cmd("saveas " .. name) end
end, { desc = "Save file as..." })
map("n", "<leader>fy", function() vim.cmd("let @\" = expand('%:p')") end, { desc = "Yank file path" })
map("n", "<leader>fY", function() vim.cmd("let @\" = expand('%')") end, { desc = "Yank relative file path" })

-- Git
map("n", "<leader>gg", "<cmd> LazyGit <CR>", { desc = "LazyGit" })

-- Goto
map("n", "g<Left>", "<cmd> tabprevious <CR>", { desc = "Previous tab" })
map("n", "g<Right>", "<cmd> tabnext <CR>", { desc = "Next tab" })
map("n", "gpd", "<cmd>lua require('goto-preview').goto_preview_definition()<CR>", { desc = "Preview definition" })
map("n", "gpt", "<cmd>lua require('goto-preview').goto_preview_type_definition()<CR>", { desc = "Preview type definition" })
map("n", "gpi", "<cmd>lua require('goto-preview').goto_preview_implementation()<CR>", { desc = "Preview implementation" })
map("n", "gpr", "<cmd>lua require('goto-preview').goto_preview_references()<CR>", { desc = "Preview references" })
map("n", "gP", "<cmd>lua require('goto-preview').close_all_win()<CR>", { desc = "Close preview windows" })

-- Help
map("n", "<leader>h<CR>", "<cmd> help <CR>", { desc = "info-neovim-manual" })
map("n", "<leader>h?", "<cmd> help help <CR>", { desc = "help-for-help" })
map("n", "<leader>hbb", function()
  local input = vim.fn.input("WhichKey: ")
  if input ~= "" then vim.cmd("WhichKey " .. input) end
end, { desc = "Which-key query lookup" })
map("n", "<leader>hbf", function() vim.cmd("WhichKey") end, { desc = "Which-key full keymaps" })
map("n", "<leader>hc", "<cmd> NvCheatsheet <CR>", { desc = "NvCheatsheet" })
map("n", "<leader>ht", "<cmd> Telescope themes <CR>", { desc = "load themes" })

-- Insert
map("n", "<leader>it", "<cmd> Telescope registers <CR>", { desc = "Insert from register" })

-- LSP
map("n", "<leader>lr", "<cmd> LspRestart <CR>", { desc = "Restart lsp" })

-- Minimap
map("n", "<leader>mm", "<cmd> MinimapToggle <CR>", { desc = "Toggle minimap" })
map("n", "<leader>mr", "<cmd> MinimapRefresh <CR>", { desc = "Refresh minimap" })
map("n", "<leader>mR", "<cmd> MinimapRescan <CR>", { desc = "Rescan minimap" })
map("n", "<leader>mh", "<cmd> MinimapUpdateHighlight <CR>", { desc = "Update minimap highlight" })

-- Open
map("n", "<leader>op", "<cmd> NvimTreeToggle <CR>", { desc = "Project side bar" })
map("n", "<leader>oh", function() require("nvchad.term").new { pos = "sp" } end, { desc = "New horizontal term" })
map("n", "<leader>ov", function() require("nvchad.term").new { pos = "vsp" } end, { desc = "New vertical term" })

-- Project
map("n", "<leader>pa", function() vim.lsp.buf.add_workspace_folder() end, { desc = "Add new project" })
map("n", "<leader>pd", function() vim.lsp.buf.remove_workspace_folder() end, { desc = "Remove known project" })
map("n", "<leader>pl", function() print(vim.inspect(vim.lsp.buf.list_workspace_folders())) end, { desc = "List project folders" })

-- Quit/Session
map("n", "<leader>ql", "<cmd> lua Session_quick_load() <CR>", { desc = "Restore last session" })
map("n", "<leader>qL", "<cmd> lua Session_load() <CR>", { desc = "Restore session from file" })
map("n", "<leader>qq", function() Session_quick_save() vim.cmd("qa") end, { desc = "Quit NeoVim" })
map("n", "<leader>qQ", function()
  local confirmation = vim.fn.input("Really quit session without saving? (y o n) ")
  if confirmation == "y" then vim.cmd("qa!") end
end, { desc = "Quit NeoVim without saving" })
map("n", "<leader>qs", "<cmd> lua Session_quick_save() <CR>", { desc = "Quick save current session" })
map("n", "<leader>qS", "<cmd> lua Session_save_as() <CR>", { desc = "Save session to file" })

-- Search
map("n", "<leader>sb", "<cmd> Telescope current_buffer_fuzzy_find <CR>", { desc = "Search buffer" })
map("n", "<leader>sB", "<cmd> Telescope live_grep grep_open_files=true <CR>", { desc = "Search all open buffers" })
map("n", "<leader>si", "<cmd> Navbuddy <CR>", { desc = "Jump to symbol" })

-- Toggle
map("n", "<leader>td", "<cmd> Trouble diagnostics toggle focus=true <CR>", { desc = "Workspace diagnostics" })
map("n", "<leader>tl", "<cmd> Trouble loclist toggle <CR>", { desc = "Location list" })
map("n", "<leader>tm", "<cmd> MarkdownPreviewToggle <CR>", { desc = "Toggle markdown preview" })
map("n", "<leader>tq", "<cmd> Trouble qflist toggle <CR>", { desc = "Quick fix" })
map("n", "<leader>ts", "<cmd> Outline <CR>", { desc = "Symbols outline" })
map("n", "<leader>tt", "<cmd> Trouble diagnostics toggle focus=true filter.buf=0 <CR>", { desc = "Local diagnostics" })

-- Tmux
map("n", "<C-h>", "<cmd> TmuxNavigateLeft <CR>", { desc = "tmux window left" })
map("n", "<C-l>", "<cmd> TmuxNavigateRight <CR>", { desc = "tmux window right" })
map("n", "<C-j>", "<cmd> TmuxNavigateDown <CR>", { desc = "tmux window down" })
map("n", "<C-k>", "<cmd> TmuxNavigateUp <CR>", { desc = "tmux window up" })

-- Window
map("n", "<leader>w+", "<cmd> wincmd + <CR>", { desc = "window-increase-height" })
map("n", "<leader>w-", "<cmd> wincmd - <CR>", { desc = "window-decrease-height" })
map("n", "<leader>w<", "<cmd> wincmd < <CR>", { desc = "window-decrease-width" })
map("n", "<leader>w=", "<cmd> wincmd = <CR>", { desc = "balance-windows" })
map("n", "<leader>w>", "<cmd> wincmd > <CR>", { desc = "window-increase-width" })
map("n", "<leader>w_", "<cmd> wincmd _ <CR>", { desc = "window-set-hight" })
map("n", "<leader>w|", "<cmd> wincmd | <CR>", { desc = "window-set-width" })
map("n", "<leader>wb", "<cmd> wincmd b <CR>", { desc = "window-bottom-right" })
map("n", "<leader>wc", "<cmd> wincmd c <CR>", { desc = "window-delete" })
map("n", "<leader>wd", "<cmd> wincmd c <CR>", { desc = "window-delete" })
map("n", "<leader>wh", "<cmd> wincmd h <CR>", { desc = "window-left" })
map("n", "<leader>wH", "<cmd> wincmd H <CR>", { desc = "window-move-left" })
map("n", "<leader>wj", "<cmd> wincmd j <CR>", { desc = "window-down" })
map("n", "<leader>wJ", "<cmd> wincmd J <CR>", { desc = "window-move-down" })
map("n", "<leader>wk", "<cmd> wincmd k <CR>", { desc = "window-up" })
map("n", "<leader>wK", "<cmd> wincmd K <CR>", { desc = "window-move-up" })
map("n", "<leader>wl", "<cmd> wincmd l <CR>", { desc = "window-right" })
map("n", "<leader>wL", "<cmd> wincmd L <CR>", { desc = "window-move-right" })
map("n", "<leader>wn", "<cmd> new <CR>", { desc = "window-new" })
map("n", "<leader>wN", "<cmd> vnew <CR>", { desc = "window-new-vertical" })
map("n", "<leader>wo", "<cmd> only <CR>", { desc = "delete-other-windows" })
map("n", "<leader>wp", "<cmd> wincmd p <CR>", { desc = "window-move-previous" })
map("n", "<leader>wq", "<cmd> quit <CR>", { desc = "quit" })
map("n", "<leader>wr", "<cmd> wincmd r <CR>", { desc = "window-rotate-downwards" })
map("n", "<leader>wR", "<cmd> wincmd R <CR>", { desc = "window-rotate-upwards" })
map("n", "<leader>ws", "<cmd> split <CR>", { desc = "window-split" })
map("n", "<leader>wt", "<cmd> wincmd t <CR>", { desc = "window-top-left" })
map("n", "<leader>wT", "<cmd> wincmd T <CR>", { desc = "tear-off-window" })
map("n", "<leader>wv", "<cmd> vsplit <CR>", { desc = "window-vsplit" })
map("n", "<leader>ww", "<cmd> wincmd w <CR>", { desc = "window-next" })
map("n", "<leader>wW", "<cmd> wincmd W <CR>", { desc = "window-prev" })
map("n", "<leader>wx", "<cmd> wincmd x <CR>", { desc = "window-exchange" })
