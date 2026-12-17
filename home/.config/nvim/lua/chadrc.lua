-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :(

---@type ChadrcConfig
local M = {}

M.base46 = {
	theme = "gatekeeper",

	hl_override = {
		Comment = { italic = true },
		["@comment"] = { italic = true },
    -- NvDashAscii = { bg = "white" },
    NvDashButtons = { fg = "white" },
	},
}

M.nvdash = {
  load_on_startup = true,
  header = require("configs.dashboard").header,
  buttons = require("configs.dashboard").buttons,
}

M.ui = {
  tabufline = { lazyload = false },
  statusline = {
    modules = {
      -- We override modules for the statusline as before
      cursor_position = function()
        return " Ln %l, Col %c "
      end,
    }
  }
}

return M
