local M  = {}

local headers = {
  nvchad = {
    "  NvChad                     ",
    "     ▄▄         ▄ ▄▄▄▄▄▄▄    ",
    "   ▄▀███▄     ▄██ █████▀     ",
    "   ██▄▀███▄   ███            ",
    "   ███  ▀███▄ ███            ",
    "   ███    ▀██ ███            ",
    "   ███      ▀ ███            ",
    "   ▀██ █████▄▀█▀▄██████▄     ",
    "     ▀ ▀▀▀▀▀▀▀ ▀▀▀▀▀▀▀▀▀▀    ",
    "        Powered by Neovim    ",
  },
  neovim = {
    "                                                     ",
    "  ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗ ",
    "  ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║ ",
    "  ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║ ",
    "  ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║ ",
    "  ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║ ",
    "  ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝ ",
    "                                                     ",
  },
  curvnvim = {
    [[                                                                     ]],
    [[       ███████████           █████      ██                     ]],
    [[      ███████████             █████                             ]],
    [[      ████████████████ ███████████ ███   ███████     ]],
    [[     ████████████████ ████████████ █████ ██████████████   ]],
    [[    █████████████████████████████ █████ █████ ████ █████   ]],
    [[  ██████████████████████████████████ █████ █████ ████ █████  ]],
    [[ ██████  ███ █████████████████ ████ █████ █████ ████ ██████ ]],
    [[ ██████   ██  ███████████████   ██ █████████████████ ]],
    [[ ██████   ██  ███████████████   ██ █████████████████ ]],
  },
}

local get_random_header = function ()
  local keys = {}
  for k, _ in pairs(headers) do
    table.insert(keys, k)
  end
  local random_key = math.random(1, #keys)
  local actual_key = keys[random_key]
  local piece = headers[actual_key]
  return piece
end

M.header = get_random_header()

M.buttons = {
  { txt = "󰈚  Recent Files", keys = "spc f r", cmd = "Telescope oldfiles" },
  { txt = "  Reload last session", keys = "spc q l", cmd = "lua Session_quick_load()" },
  { txt = "  Find File", keys = "spc f f", cmd = "Telescope file_browser grouped=true" },
  { txt = "󰈭  Find Word", keys = "spc f w", cmd = "Telescope live_grep" },
  { txt = "  Bookmarks", keys = "spc b L", cmd = "Telescope vim_bookmarks all" },
  { txt = "  Themes", keys = "spc h t", cmd = "Telescope themes" },
  { txt = "  Mappings", keys = "spc h c", cmd = "NvCheatsheet" },
}

return M
