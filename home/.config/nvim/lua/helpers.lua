-- Helper functions migrated from custom/init.lua

local function inc_file_name_until_unique(path_to_file, suffix)
  suffix = suffix or "-clone"
  local file_name = string.match(path_to_file, "[^/]+$")
  local file_ext = string.match(path_to_file, "[.][^.]+$")
  local file_name_wo_ext = string.gsub(file_name, file_ext:gsub("%%W", "%%%%%%1"), "")
  local file_path = string.gsub(path_to_file, file_name:gsub("%%W", "%%%%%%1"), "")

  local inc = 1
  local new_file_name = file_path .. file_name_wo_ext .. tostring(suffix) .. tostring(inc) .. file_ext
  while vim.fn.filereadable(new_file_name) == 1 do
    inc = inc + 1
    new_file_name = file_path .. file_name_wo_ext .. tostring(suffix) .. tostring(inc) .. file_ext
  end
  return new_file_name
end

function Clone_buffer()
  local curr_bufnr = vim.api.nvim_get_current_buf()
  local curr_buf_content = vim.api.nvim_buf_get_lines(curr_bufnr, 0, -1, false)
  local curr_buf_content_str = table.concat(curr_buf_content, "\n")
  local curr_buf_name = vim.api.nvim_buf_get_name(curr_bufnr)
  local clone_name = inc_file_name_until_unique(curr_buf_name, "-clone")
  local clone_file = io.output(clone_name)
  clone_file:write(curr_buf_content_str)
  clone_file:close()
  vim.api.nvim_echo({{"Cloned current buffer to \"" .. clone_name .. "\""}}, false, {})
end

function Rename_file()
  local curr_bufnr = vim.api.nvim_get_current_buf()
  local curr_buf_name = vim.api.nvim_buf_get_name(curr_bufnr)
  local path_to_file = vim.fn.input("Copy file to: ")
  vim.cmd("file " .. path_to_file)
  vim.cmd("w")
  vim.fn.delete(curr_buf_name)
  vim.api.nvim_echo({{"Moved to \"" .. path_to_file .. "\""}}, false, {})
end

function Copy_file()
  local path_to_file = vim.fn.input("Copy file to: ")
  vim.cmd("file " .. path_to_file)
  vim.cmd("w")
  vim.api.nvim_echo({{"Copied to \"" .. path_to_file .. "\""}}, false, {})
end

function Delete_file()
  local curr_bufnr = vim.api.nvim_get_current_buf()
  local curr_buf_name = vim.api.nvim_buf_get_name(curr_bufnr)
  local confirmation = vim.fn.input("Really delete \"" .. curr_buf_name .. "\"? (y o n) ")
  if confirmation == "y" then
    vim.cmd("call delete(expand('%')) | bdelete!")
  end
end

function Telescope_file_browser_here()
  local curr_bufnr = vim.api.nvim_get_current_buf()
  local curr_buf_name = vim.api.nvim_buf_get_name(curr_bufnr)
  local file_name = string.match(curr_buf_name, "[^/]+$")
  local file_path = string.gsub(curr_buf_name, file_name:gsub("%%W", "%%%%%%1"), "")
  vim.cmd("Telescope file_browser grouped=true cwd=" .. tostring(file_path))
end

local session_path = vim.fn.expand('~/.local/state/nvim/sessions/')
vim.fn.mkdir(session_path, "p")

function Session_quick_save()
  vim.cmd("w")
  vim.cmd("mksession! " .. session_path .. "last.vim")
end

function Session_save_as()
  vim.cmd("w")
  local session_name = vim.fn.input("Save session to: ")
  if session_name ~= "" then
    vim.cmd("mksession! " .. session_path .. tostring(session_name))
  else
    vim.cmd("echo 'Path not provided'")
  end
end

function Session_quick_load()
  vim.cmd("source ~/.local/state/nvim/sessions/last.vim")
end

function Session_load()
  vim.cmd("!ls -la " .. session_path)
  local session_name = vim.fn.input("Session to restore: ")
  if session_name ~= "" then
    vim.cmd("source " .. session_path .. tostring(session_name))
  end
end
