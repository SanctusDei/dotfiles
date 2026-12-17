return {
  "saghen/blink.cmp",
  init = function()
    vim.g.omni_sql_default_compl_type = vim.g.omni_sql_default_compl_type or "syntax"
  end,
  opts = {
    sources = {
      per_filetype = {
        sql = { inherit_defaults = true, "omni" },
      },
    },
  },
}
