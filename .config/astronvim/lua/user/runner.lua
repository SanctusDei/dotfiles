local function missing(name) vim.notify(name .. " not found", vim.log.levels.ERROR) end

local function python(file)
  local executable = vim.fn.exepath "python"
  if executable == "" then executable = vim.fn.exepath "python3" end
  if executable == "" then return missing "Python" end
  return { executable, "-u", file }
end

local function cpp(file)
  local toolchain = require("user.cpp")[vim.bo.filetype]
  if vim.fn.executable(toolchain.compiler) ~= 1 then return missing(toolchain.compiler) end
  -- 路径作为独立参数传入，退出时清理本次编译产物。
  return {
    "bash",
    "-c",
    [[
      tmp=$(mktemp -d) || exit 1
      trap 'rm -rf -- "$tmp"' EXIT
      "$1" "$2" "$3" -Wall -Wextra -g -o "$tmp/program" && "$tmp/program"
    ]],
    "runner",
    toolchain.compiler,
    toolchain.standard,
    file,
  }
end

local function java(file)
  local root = vim.fs.root(0, { "pom.xml" })
  if not root then
    local executable = vim.fn.exepath "java"
    if executable == "" then return missing "Java" end
    return { executable, file }
  end

  local wrapper = vim.fs.joinpath(root, "mvnw")
  if vim.fn.filereadable(wrapper) == 1 then return { "bash", wrapper, "spring-boot:run" }, root end
  if vim.fn.executable "mvn" == 1 then return { "mvn", "spring-boot:run" }, root end
  return missing "Maven"
end

local runners = { python = python, c = cpp, cpp = cpp, java = java }

return function()
  local runner = runners[vim.bo.filetype]
  if not runner then return vim.notify("Unsupported file type: " .. vim.bo.filetype, vim.log.levels.WARN) end

  local file = vim.fn.expand "%:p"
  local cmd, cwd = runner(file)
  if not cmd then return end
  vim.cmd "update"
  vim.cmd "botright 12new"
  vim.fn.jobstart(cmd, { term = true, cwd = cwd or vim.fs.dirname(file) })
  vim.cmd "startinsert"
end
