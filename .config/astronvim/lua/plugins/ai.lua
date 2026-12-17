local function toggle_codex() require("sidekick.cli").toggle "codex" end

-- 只填入 Codex 输入框，留给用户检查、补充并回车提交。
local function draft(message)
  return function() require("sidekick.cli").send { name = "codex", msg = message, submit = false } end
end

return {
  {
    "folke/sidekick.nvim",
    event = "VeryLazy",
    cmd = "Sidekick",
    opts = {
      nes = { enabled = false },
      copilot = { status = { enabled = false } },
      cli = {
        win = {
          config = function(term) term.opts.layout = vim.o.columns < 130 and "bottom" or "right" end,
          split = { width = 0.45, height = 0.45 },
          keys = { hide_f8 = { "<F8>", "hide", mode = "nt", desc = "隐藏 AI 对话" } },
        },
      },
    },
  },
  {
    "milanglacier/minuet-ai.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<M-/>", function() require("user.deepseek").complete() end, mode = "i", desc = "DeepSeek 手动补全" },
    },
    config = function() require("user.deepseek").setup() end,
  },
  {
    "AstroNvim/astrocore",
    opts = {
      commands = { Codex = { toggle_codex, desc = "打开或隐藏 Codex" } },
      mappings = {
        n = {
          ["<F8>"] = { toggle_codex, desc = "打开或隐藏 Codex" },
          ["<Leader>a"] = { desc = "AI · Codex" },
          ["<Leader>aa"] = { toggle_codex, desc = "打开或隐藏对话" },
          ["<Leader>af"] = { draft "{position}", desc = "引用文件和光标位置" },
          ["<Leader>ad"] = {
            draft "请分析 {file} 的诊断并给出修复建议。\n{diagnostics}",
            desc = "分析诊断",
          },
        },
        x = {
          ["<Leader>a"] = { desc = "AI · Codex" },
          ["<Leader>as"] = { draft "{selection}", desc = "引用选中代码" },
          ["<Leader>ae"] = { draft "请用中文解释下面的代码。\n{selection}", desc = "解释选中代码" },
        },
      },
    },
  },
}
