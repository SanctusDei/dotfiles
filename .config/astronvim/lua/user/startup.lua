-- WSL 上重复查找不存在的命令会反复访问 Windows 挂载盘。
-- 仅在插件初始化期间复用相邻的相同查询，随后立即恢复原函数。
return function()
  local executable = vim.fn.executable
  local last_name, last_path, last_cwd, last_result
  vim.fn.executable = function(name)
    local path, cwd = vim.env.PATH, vim.uv.cwd()
    if name ~= last_name or path ~= last_path or cwd ~= last_cwd then
      last_result = executable(name)
      last_name, last_path, last_cwd = name, path, cwd
    end
    return last_result
  end
  local ok, err = pcall(require, "lazy_setup")
  vim.fn.executable = executable
  if not ok then error(err) end
end
