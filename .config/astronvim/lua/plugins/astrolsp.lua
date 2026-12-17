return {
  "AstroNvim/astrolsp",
  opts = function(_, opts)
    opts.servers = require("astrocore").list_insert_unique(
      opts.servers,
      { "basedpyright", "ruff", "clangd", "lemminx", "sqlls" }
    )
    local basedpyright = opts.config.basedpyright
    -- 使用 BasedPyright 自身的诊断级别，项目配置仍可覆盖。
    basedpyright.settings.basedpyright.analysis.diagnosticSeverityOverrides = nil
    basedpyright.before_init = function(_, config)
      local root = config.root_dir or vim.fn.getcwd()
      local python = vim.fs.joinpath(root, ".venv", "bin", "python")
      if vim.fn.executable(python) ~= 1 then
        python = vim.env.VIRTUAL_ENV and vim.fs.joinpath(vim.env.VIRTUAL_ENV, "bin", "python") or ""
      end
      config.settings.python = config.settings.python or {}
      config.settings.python.pythonPath = vim.fn.executable(python) == 1 and python or vim.fn.exepath "python3"
    end
  end,
}
