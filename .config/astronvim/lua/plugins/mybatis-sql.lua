return {
  "jmbuhr/otter.nvim",
  commit = "0c8ee9b6744e499406ae7da7ca75e753a8ee0698",
  ft = "xml",
  dependencies = { "neovim/nvim-lspconfig" },
  opts = {
    buffers = { set_filetype = true },
  },
  config = function(_, opts)
    local otter = require("otter")
    local keeper = require("otter.keeper")
    otter.setup(opts)

    local group = vim.api.nvim_create_augroup("MyBatisSqlCompletion", { clear = true })
    local function start(buf, root)
      local count = vim.api.nvim_buf_line_count(buf)
      local header = table.concat(vim.api.nvim_buf_get_lines(buf, 0, math.min(count, 40), false), "\n")
      if not header:find("<!DOCTYPE%s+mapper[%s>]") then
        return false
      end

      vim.api.nvim_buf_call(buf, function()
        otter.activate({ "sql" }, true, false)
      end)
      local sql_buf = keeper.rafts[buf] and keeper.rafts[buf].buffers.sql
      if not sql_buf then
        return false
      end

      -- Otter's hidden SQL buffer can miss the normal FileType LSP autocommand.
      local config = vim.tbl_extend("force", vim.lsp.config.sqlls, { root_dir = root })
      vim.lsp.start(config, { bufnr = sql_buf })
      return true
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      pattern = "xml",
      callback = function(args)
        local root = vim.fs.root(args.buf, ".sqllsrc.json")
        if not root or vim.fn.executable("sql-language-server") ~= 1 then
          return
        end
        if not start(args.buf, root) then
          vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
            group = group,
            buffer = args.buf,
            callback = function()
              return start(args.buf, root)
            end,
          })
        end
      end,
    })
  end,
}
