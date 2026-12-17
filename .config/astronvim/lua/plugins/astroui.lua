return {
  { "AstroNvim/astroui", opts = { colorscheme = "catppuccin-mocha" } },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = { flavour = "mocha", transparent_background = false, styles = { comments = { "italic" } } },
  },
  {
    "rebelot/heirline.nvim",
    opts = function(_, opts)
      local status = require "astroui.status"
      -- 调整内置文件信息组件，并在位置组件前增加编码。
      opts.statusline[1] = status.component.mode { mode_text = {} }
      opts.statusline[3] = status.component.file_info { filename = { padding = { right = 1 } }, filetype = {} }
      table.insert(opts.statusline, #opts.statusline - 1, {
        provider = status.provider.file_encoding { padding = { left = 1, right = 1 } },
      })
    end,
  },
  { "folke/snacks.nvim", opts = { animate = { enabled = false }, scroll = { enabled = false } } },
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      enable_git_status = true,
      window = { position = "left", width = 32 },
      filesystem = { follow_current_file = { enabled = true } },
    },
  },
}
