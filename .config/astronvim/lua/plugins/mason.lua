-- 复用 PATH 中的工具，保留 :Mason 的手动安装功能。
return {
  "WhoIsSethDaniel/mason-tool-installer.nvim",
  opts = function(_, opts)
    opts.ensure_installed = vim.tbl_filter(function(tool)
      local name = type(tool) == "table" and tool[1] or tool
      if name == "debugpy" then return false end -- 按需安装 Python 调试适配器
      return vim.fn.executable(name) == 0
    end, opts.ensure_installed or {})
  end,
}
