-- 引导 lazy.nvim，随后加载 AstroNvim 和本地配置。
local lazypath = vim.env.LAZY or vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

local function startup_error(message)
  vim.api.nvim_echo({ { message, "ErrorMsg" }, { "Press any key to exit...", "MoreMsg" } }, true, {})
  vim.fn.getchar()
  vim.cmd.quit()
end

if not (vim.env.LAZY or vim.uv.fs_stat(lazypath)) then
  local result = vim.fn.system {
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  }
  if vim.v.shell_error ~= 0 then return startup_error(("Error cloning lazy.nvim:\n%s\n"):format(result)) end
end

vim.opt.rtp:prepend(lazypath)
if not pcall(require, "lazy") then return startup_error(("Unable to load lazy from: %s\n"):format(lazypath)) end

require "user.startup"()
