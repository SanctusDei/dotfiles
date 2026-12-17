local M = {}

local function key_variable()
  if (vim.env.DEEPSEEK_API_KEY or "") ~= "" then return "DEEPSEEK_API_KEY" end
  -- 仅当兼容接口指向 DeepSeek 时才复用该凭据。
  local url = (vim.env.ANTHROPIC_BASE_URL or ""):gsub("/$", "")
  if url == "https://api.deepseek.com/anthropic" and (vim.env.ANTHROPIC_AUTH_TOKEN or "") ~= "" then
    return "ANTHROPIC_AUTH_TOKEN"
  end
end

local request_valid = false

function M.complete()
  if vim.bo.buftype ~= "" or not vim.bo.modifiable then return end
  if not key_variable() then return vim.notify("请设置 DEEPSEEK_API_KEY", vim.log.levels.WARN) end
  require("blink.cmp").hide()
  local action = require("minuet.virtualtext").action
  action.dismiss()
  request_valid = true
  action.next()
end

function M.setup()
  -- 等待响应时若继续编辑、切换缓冲区或取消，丢弃迟到的建议。
  vim.api.nvim_create_autocmd({ "CursorMovedI", "TextChangedI", "TextChangedP", "InsertLeave", "BufLeave" }, {
    group = vim.api.nvim_create_augroup("DeepSeekCompletion", { clear = true }),
    callback = function() request_valid = false end,
  })
  vim.keymap.set("i", "<M-x>", function()
    request_valid = false
    require("minuet.virtualtext").action.dismiss()
  end, { desc = "取消 DeepSeek 补全" })

  -- 仅本次 FIM 请求由 curl 8.3+ 从环境读取密钥，避免密钥出现在进程参数中。
  local auth_args
  local function authenticate(request)
    local key = assert(key_variable())
    request.headers.Authorization = nil
    auth_args = { "--disable", "--variable", "%" .. key, "--expand-header", "Authorization: Bearer {{" .. key .. "}}" }
    return request
  end

  require("minuet").setup {
    provider = "openai_fim_compatible",
    context_window = 4096,
    n_completions = 1,
    request_timeout = 10,
    curl_extra_args = function()
      local args = auth_args
      auth_args = nil
      return args or {}
    end,
    provider_options = {
      openai_fim_compatible = {
        name = "DeepSeek",
        model = "deepseek-flash",
        end_point = "https://api.deepseek.com/beta/completions",
        api_key = key_variable, -- 提供变量名，实际请求头由 authenticate 替换
        transform = { authenticate },
        stream = true,
        get_text_fn = {
          stream = function(chunk)
            if request_valid then return chunk.choices[1].text end
          end,
        },
        optional = { max_tokens = 160 },
      },
    },
    virtualtext = {
      auto_trigger_ft = {},
      show_on_completion_menu = true,
      keymap = { accept = "<M-y>", accept_line = "<M-l>" },
    },
  }
end

return M
