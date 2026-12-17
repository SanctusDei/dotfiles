return {
  "mfussenegger/nvim-dap",

  config = function()
    require "astronvim.plugins.configs.nvim-dap"()
    local dap = require "dap"

    local function compile()
      vim.cmd "update"

      local file = vim.fn.expand "%:p"
      local toolchain = require("user.cpp")[vim.bo.filetype]

      local output_dir = vim.fn.stdpath "cache" .. "/debug"
      vim.fn.mkdir(output_dir, "p")

      local output = output_dir .. "/" .. vim.fn.sha256(file)

      local result = vim
        .system({
          toolchain.compiler,
          toolchain.standard,
          "-g",
          "-O0",
          "-Wall",
          file,
          "-o",
          output,
        }, { text = true })
        :wait()

      if result.code ~= 0 then
        vim.notify(result.stderr or "Compilation failed", vim.log.levels.ERROR)
        return dap.ABORT
      end

      return output
    end

    local configuration = {
      name = "Compile and Debug Current File",
      type = "codelldb",
      request = "launch",
      program = compile,
      cwd = "${fileDirname}",
      stopOnEntry = false,
    }

    for _, ft in ipairs { "c", "cpp" } do
      dap.configurations[ft] = dap.configurations[ft] or {}
      table.insert(dap.configurations[ft], 1, configuration)
    end
  end,
}
