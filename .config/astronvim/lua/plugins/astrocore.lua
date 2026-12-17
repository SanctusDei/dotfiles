return {
  "AstroNvim/astrocore",
  opts = {
    commands = {
      PythonTemplate = {
        function() require "user.python_template"() end,
        desc = "在空 Python 文件中插入刷题模板",
      },
    },
    mappings = {
      n = {
        ["<F6>"] = { function() require "user.runner"() end, desc = "Run Current File" },
      },
    },
    on_keys = { auto_hlsearch = false }, -- 搜索结果持续高亮，:nohlsearch 可临时清除。
    options = {
      -- 全局默认值，保留 ftplugin 和 EditorConfig 的局部覆盖。
      opt = {
        -- 缩进
        tabstop = 4,
        shiftwidth = 4,
        softtabstop = 4,
        expandtab = true,
        smartindent = true,

        -- 界面
        guicursor = "a:block",
        number = true,
        relativenumber = true,
        cursorline = true,
        termguicolors = true,
        signcolumn = "yes",
        scrolloff = 8,
        sidescrolloff = 8,

        -- 搜索与换行
        ignorecase = true,
        smartcase = true,
        hlsearch = true,
        incsearch = true,
        wrap = false,

        -- 编辑与窗口
        undofile = true,
        splitright = true,
        splitbelow = true,
        mouse = "a",
        winborder = "rounded",
        clipboard = "unnamedplus",
      },
    },
  },
}
