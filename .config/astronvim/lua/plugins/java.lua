local markers = {
  "pom.xml",
  "build.gradle",
  "build.gradle.kts",
  "settings.gradle",
  "settings.gradle.kts",
  "mvnw",
  "gradlew",
  ".git",
}

local function workspace_path(root) return vim.fs.joinpath(vim.fn.stdpath "cache", "jdtls", vim.fn.sha256(root)) end

return {
  -- 保留 AstroLSP 的启动配置。启用社区 Java 包时由 nvim-jdtls 接管。
  {
    "AstroNvim/astrolsp",
    opts = function(_, opts)
      opts.servers = require("astrocore").list_insert_unique(opts.servers, { "jdtls" })
      opts.config.jdtls = {
        cmd = function(dispatchers, config)
          local root = config.root_dir or vim.fn.getcwd()
          local workspace = workspace_path(root)
          return vim.lsp.rpc.start({ "jdtls", "-data", workspace }, dispatchers, { cwd = root })
        end,
      }
    end,
  },
  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      opts.cmd[1] = "/usr/lib/jvm/java-25-openjdk-amd64/bin/java"
      opts.settings = vim.tbl_deep_extend("force", opts.settings or {}, {
        java = { import = { gradle = { enabled = false }, maven = { enabled = true } } },
      })

      -- Mason 的别名可能指向同一文件，JDTLS 自带的 ASM 也不能重复加载。
      local seen = {}
      opts.init_options.bundles = vim.tbl_filter(function(path)
        local name = vim.fs.basename(path)
        local real = vim.uv.fs_realpath(path)
        if
          not real
          or seen[real]
          or name == "jacocoagent.jar"
          or name == "com.microsoft.java.test.runner-jar-with-dependencies.jar"
          or vim.uv.fs_stat(vim.env.MASON .. "/share/jdtls/plugins/" .. name)
        then
          return false
        end
        seen[real] = true
        return true
      end, opts.init_options.bundles)
    end,
    config = function(_, opts)
      local group = vim.api.nvim_create_augroup("MasterJdtls", { clear = true })
      vim.api.nvim_create_autocmd("LspAttach", {
        group = group,
        pattern = "*.java",
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client.name == "jdtls" then require("jdtls.dap").setup_dap_main_class_configs() end
        end,
      })
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = "java",
        callback = function(args)
          local root = vim.fs.root(args.buf, markers) or vim.fs.dirname(vim.api.nvim_buf_get_name(args.buf))
          if not root or root == "" then root = vim.fn.getcwd() end
          local config = vim.deepcopy(opts)
          config.root_dir = root
          if require("spring_boot.util").has_spring_boot_dependency(root) then
            vim.list_extend(config.init_options.bundles, require("spring_boot").java_extensions())
          end
          for i, arg in ipairs(config.cmd) do
            if arg == "-data" then
              config.cmd[i + 1] = workspace_path(root)
              break
            end
          end
          require("jdtls").start_or_attach(config)
        end,
      })
    end,
  },
}
