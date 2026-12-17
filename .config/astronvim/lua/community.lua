-- 可选语言包取消注释后重启并运行 :Lazy install。
return {
  "AstroNvim/astrocommunity",

  -- 主题
  { import = "astrocommunity.colorscheme.catppuccin" },

  -- Python
  { import = "astrocommunity.pack.python.base" },
  { import = "astrocommunity.pack.python.basedpyright" },
  { import = "astrocommunity.pack.python.ruff" },

  -- C / C++
  { import = "astrocommunity.pack.cpp" },
  { import = "astrocommunity.pack.cmake" },

  -- Java
  { import = "astrocommunity.pack.java" },

  -- Web
  -- { import = "astrocommunity.pack.html-css" },
  -- { import = "astrocommunity.pack.typescript" },

  -- 数据库
  -- { import = "astrocommunity.pack.sql" },

  -- 配置文件
  { import = "astrocommunity.pack.json" },
  { import = "astrocommunity.pack.yaml" },
  { import = "astrocommunity.pack.toml" },

  -- 文档
  { import = "astrocommunity.pack.markdown" },

  -- 脚本
  { import = "astrocommunity.pack.lua" },
  { import = "astrocommunity.pack.bash" },
}
