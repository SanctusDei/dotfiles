local java25 = "/usr/lib/jvm/java-25-openjdk-amd64/bin/java"

return {
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = function(_, opts)
      opts.ensure_installed =
        require("astrocore").list_insert_unique(opts.ensure_installed, { "vscode-spring-boot-tools" })
    end,
  },
  {
    "JavaHello/spring-boot.nvim",
    commit = "9880be48170a21d97444b1eba75853fd3bad33c3",
    ft = { "java", "yaml", "jproperties" },
    dependencies = { "mason-org/mason.nvim" },
    main = "spring_boot",
    opts = {
      java_cmd = vim.fn.executable(java25) == 1 and java25 or nil,
      project_filter = function(root)
        return require("spring_boot.util").has_spring_boot_dependency(root)
      end,
      server = {
        on_attach = function(client, buf)
          if vim.bo[buf].filetype == "java" then
            return
          end
          local root = client.config.root_dir
          -- Spring reads application property metadata from JDTLS's classpath.
          vim.schedule(function()
            for _, java in ipairs(vim.lsp.get_clients({ name = "jdtls" })) do
              if java.config.root_dir == root then
                return
              end
            end
            local source = vim.fs.find(function(name)
              return name:match("%.java$")
            end, {
              path = vim.fs.joinpath(root, "src/main/java"),
              type = "file",
            })[1]
            if source then
              vim.fn.bufload(vim.fn.bufadd(source))
            end
          end)
        end,
      },
    },
    config = function(_, opts)
      local launch = require("spring_boot.launch")
      launch.root_markers = {
        { "pom.xml", "build.gradle", "build.gradle.kts", "settings.gradle", "settings.gradle.kts" },
        { ".git", "mvnw", "gradlew" },
      }
      require("spring_boot").setup(opts)
      local command = "vscode-spring-boot.ls.start"
      local start = vim.lsp.commands[command]
      if start then
        vim.lsp.commands[command] = function(...)
          start(...)
          return vim.NIL
        end
      end
    end,
  },
}
