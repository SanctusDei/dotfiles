return function()
  local buf = vim.bo
  if buf.buftype ~= "" or not buf.modifiable or buf.readonly or vim.fn.expand "%:e" ~= "py" then return end
  if vim.api.nvim_buf_line_count(0) ~= 1 or vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] ~= "" then return end

  -- 与原 nvim 共用文件，每次调用都读取最新模板。
  local path = vim.fs.joinpath(vim.fs.dirname(vim.fn.stdpath "config"), "nvim", "templates", "python.py")
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok then return vim.notify("无法读取 Python 模板 " .. path, vim.log.levels.WARN) end
  if #lines == 0 then return end

  local row, col = 1, 0
  for i, line in ipairs(lines) do
    local code, count = line:gsub("%s*# @cursor%s*$", "")
    if count > 0 then
      lines[i] = code
      row, col = i, (code:find "%S" or 1) - 1
      break
    end
  end
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.api.nvim_win_set_cursor(0, { row, col })
end
