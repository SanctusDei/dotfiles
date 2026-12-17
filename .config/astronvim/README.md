# WSL AstroNvim 使用手册

在 Windows Terminal 打开新的 Ubuntu / Zsh 标签页，进入项目根目录，运行 `astro .`。直接编辑文件可用 `astro src/main.py`。当前 Zsh 要立即使用新函数，可运行 `source ~/.zshrc`。

## AI 对话与手动补全

在项目根目录运行 `astro .`，按 `F8` 打开 Codex。宽屏时对话在右侧，窄屏时在下方。首次打开若遇到 Codex 更新提示，按 `Esc` 可跳过本次更新。用 `F8` 隐藏对话后，同一次编辑会话里再次打开可继续聊天。

| 模式 | 快捷键 | 作用 |
| --- | --- | --- |
| 普通 | `F8`、`Space a a` 或 `:Codex` | 打开或隐藏 Codex |
| Codex 输入框 | `F8`、`Ctrl-z` | 分别为隐藏对话、保留对话并回到编辑区 |
| 普通 | `Space a f` | 在草稿中引用当前文件和光标位置 |
| 普通 | `Space a d` | 把当前文件的诊断信息加入草稿，请 Codex 分析 |
| 可视选区 | `Space a s`、`Space a e` | 加入选中代码，或同时附上中文解释请求 |
| 插入 | `Alt+/` | 向 DeepSeek 请求一次行内建议 |
| 插入 | `Alt+y`、`Alt+l`、`Alt+x` | 接受全部、接受一行、取消建议 |

**Codex** 通过 [Sidekick](https://github.com/folke/sidekick.nvim) 复用本机 Codex CLI 登录。上述引用和解释操作只填写草稿，检查后按 `Enter` 提交。需要它修改文件时，先保存本地编辑，再说明修改要求。若登录失效，可在 Zsh 运行 `codex login`。

**DeepSeek** 通过 [Minuet](https://github.com/milanglacier/minuet-ai.nvim) 使用 [FIM 接口](https://api-docs.deepseek.com/zh-cn/guides/fim_completion/)。普通输入、停顿和 `Ctrl-Space` 均不会请求 AI。每次按 `Alt+/` 会把当前缓冲区光标前后合计最多 4096 个字符及语言、缩进提示发给 `deepseek-flash`，请求一条建议，可能产生 API 费用。小文件可能整体包含在内。等待时继续输入、切换缓冲区或按 `Alt+x` 会丢弃过期建议。

补全优先读取 `DEEPSEEK_API_KEY`。当 `ANTHROPIC_BASE_URL` 为 `https://api.deepseek.com/anthropic` 时，也可复用已有的 `ANTHROPIC_AUTH_TOKEN`。密钥由 curl 8.3+ 从环境读取。修改环境变量后，从相应的 Zsh 会话重新启动 `astro`。

## Python 刷题模板

在 Zsh 运行 `astro --template 两数之和.py`，或者在已打开的空 `.py` 文件内执行 `:PythonTemplate`。光标会定位到 `Solution.solve()` 的 `pass`。模板只在可编辑且完全空白（零个字符）的 Python 缓冲区插入一次，使用 `:w` 保存。普通 `astro 文件.py` 按常规打开。

模板正文与原来的 `nvim --template` 共用 `~/.config/nvim/templates/python.py`。修改那里会同时影响两个入口。第一个行尾 `# @cursor` 指定落点，插入后标记自动移除。

## 安装与目录

本机为 Ubuntu 24.04.5 LTS、WSL2、x86_64。配置基于 AstroNvim 官方 template 提交 `84b6c99`，当前核心为 v7.0.0。官方 v7 需要稳定版 Neovim 0.12+、C 编译器和 Tree-sitter CLI。这里为 Astro 单独安装了 Neovim 0.13.0 Release。原来的 `nvim` 入口仍指向 `/usr/bin/nvim` 0.13.0-dev。[官方安装文档](https://docs.astronvim.com/) · [官方模板](https://github.com/AstroNvim/template)

交互式 Zsh 的 `astro` 函数定义在 `~/.zshrc`。它只为本次启动及其子进程设置 `NVIM_APPNAME` 和 PATH。从当前目录向上找到 `pyproject.toml` 时，通过 `uv run` 启动。非交互脚本可以直接调用独立的 Neovim，以下命令不处理 uv 环境和 `--template`。

```sh
NVIM_APPNAME=astronvim PATH="$HOME/.local/share/astronvim/tools/bin:$PATH" nvim "$@"
```

```text
~/.config/astronvim/
├── init.lua                   引导 lazy.nvim
├── lazy-lock.json             插件版本锁
├── examples/                  未启用的模板，不自动加载
└── lua/
    ├── lazy_setup.lua         插件加载顺序和全局选项
    ├── community.lua          主题和语言包
    ├── plugins/
    │   ├── ai.lua             Codex 对话和 DeepSeek 手动补全
    │   ├── astrocore.lua      编辑选项、命令和快捷键
    │   ├── astrolsp.lua       Python 解释器、诊断和 clangd
    │   ├── astroui.lua        主题、状态栏、文件树和动画
    │   ├── dap-cpp.lua        C/C++ 调试
    │   ├── java.lua           JDTLS 工作区和扩展
    │   └── mason.lua          工具安装策略
    └── user/
        ├── startup.lua        启动期间的 WSL 命令查找优化
        ├── cpp.lua            运行和调试共用的编译器、语言标准
        ├── deepseek.lua       补全请求、凭据选择和过期建议处理
        ├── python_template.lua  Python 模板插入
        └── runner.lua         F6 运行逻辑
```

新增插件声明放在 `lua/plugins/`。辅助模块放在 `lua/user/`，通过 `require` 按需加载。修改后可在配置目录检查格式和静态错误。

```sh
cd ~/.config/astronvim
~/.local/share/astronvim/mason/bin/stylua --check init.lua lua
~/.local/share/astronvim/mason/bin/selene init.lua lua
```

插件、解析器和私有工具位于 `~/.local/share/astronvim/{lazy,site,tools}`。Mason 使用同目录下的 `mason/`。日志、撤销和备份位于 `~/.local/state/astronvim/`，临时缓存和 Java 索引位于 `~/.cache/astronvim/`。安装前备份在 `~/.local/state/astronvim/backups/`。配置以外修改的已有文件为 `~/.zshrc`。

| 组件 | 当前版本或作用 |
| --- | --- |
| Neovim、Tree-sitter CLI、LazyGit、fd | 私有工具分别为 0.13.0、0.27.2、0.67.0、9.0.0 |
| Git、curl、ripgrep、GCC | 复用 2.43.0、8.5.0、用户 PATH 中的 rg（交互 Zsh 为 14.1.0）、13.3 |
| Node、Python、uv | 复用 25.8.1、3.12.3、0.13.1 |
| BasedPyright、Ruff、pytest | 1.40.2、0.17.4、9.2.0。BasedPyright 复用现有 Node，Ruff 来自现有 uv 工具，pytest 在 Astro 私有环境 |
| Java、Maven、JDTLS | nvim-jdtls 使用 OpenJDK 25 和 Mason 的 JDTLS，单文件运行使用 PATH 中的 java |
| CMake、clangd、clang-format | 复用 3.28.3、18.1.3、18.1.3 |
| WSLg 剪贴板 | Ubuntu wl-clipboard 2.2.1，私有目录提供 wl-copy / wl-paste |

## 界面与插件

默认主题为 Catppuccin Mocha，背景色为 `#1e1e2e`，注释斜体。临时切换用 `:colorscheme astrodark` 或 `:colorscheme catppuccin-mocha`。永久切换可修改 `lua/plugins/astroui.lua` 中的 `colorscheme`。

| 插件 | 在本配置中的用途 |
| --- | --- |
| AstroCore、AstroUI、AstroLSP | 管理编辑选项、界面、诊断、LSP 和格式化 |
| Heirline | 状态栏和顶部 Buffer 栏。显示模式、分支、变更、文件名、文件类型、诊断、编码和位置 |
| Neo-tree、mini.icons | 左侧 32 列文件树、图标、Git 状态和当前文件跟踪 |
| Snacks | 文件搜索、项目全文搜索、缩进线、主题一致的选择窗口 |
| blink.cmp、LuaSnip、friendly-snippets、nvim-autopairs | LSP 补全、片段与括号配对 |
| nvim-treesitter、nvim-lspconfig | 语法解析器、语言服务启动配置 |
| Gitsigns、ToggleTerm、LazyGit | Git 行标记、内置终端和 Git 界面 |
| which-key、smart-splits、better-escape、resession | 快捷键提示、窗口移动、插入模式退出、会话恢复 |
| lazy.nvim、Mason | 插件版本管理和可选外部开发工具 |

Windows Terminal 在 Windows 侧渲染字体。下载 JetBrainsMono.zip，在 Windows 解压，选中 JetBrainsMono Nerd Font Mono 的 Regular、Bold、Italic、Bold Italic 字体，右键安装。在 Terminal 的「设置 → 配置文件 → Ubuntu → 外观 → 字体」选择实际安装的 **JetBrainsMono Nerd Font Mono**。若宿主启用了透明效果，可在同一页将背景不透明度设为 100%。重新打开标签页检查图标和斜体。[Nerd Fonts 发布页](https://github.com/ryanoasis/nerd-fonts/releases/latest) · [Windows Terminal 外观设置](https://learn.microsoft.com/en-us/windows/terminal/customize-settings/profile-appearance)

## 常用操作

Leader 为 Space。表中空格用于分隔顺次按下的键。按 Space 后稍候可查看当前可用的映射。

| 操作 | 按键 |
| --- | --- |
| 切换文件树、切换树与编辑区焦点 | `Space e`、`Space o` |
| 显示或隐藏隐藏文件 | 文件树内 `H` |
| 模糊查文件、全文检索 | `Space f f`、`Space f w` |
| 上一个、下一个 Buffer；选择 Buffer | `[b`、`]b`、`Space b b` |
| 切换窗口 | `Ctrl-h/j/k/l`，也可用 Vim 的 `Ctrl-w` 后接方向键 |
| 退出插入模式 | 快速输入 `jk` |
| Visual 连续缩进并保留选区 | `Tab`、`Shift-Tab` |
| 保存并运行当前文件 | `F6`（Python、C、C++、Java），含 pom.xml 的 Java 项目运行 Spring Boot |
| 启动或继续调试、切换断点、暂停调试 | `F5`、`F9`、`Space d p` |
| 打开浮动终端、切换终端 | `Space t f`、`F7` |
| 打开 LazyGit | Git 项目中 `Space g g` |
| 定义、引用、重命名、代码动作 | `gd`、`Space l R`、`Space l r`、`Space l a` |
| 格式化、切换当前 Buffer 保存时格式化 | `Space l f`、`Space u f` |
| 手动补全、选择候选、确认 | `Ctrl-Space`、`Ctrl-n/p`、`Enter` |
| 查看诊断、前后诊断 | `:lua vim.diagnostic.open_float()`、`[d` / `]d` |
| 保存/加载当前项目会话、恢复上次会话 | `Space S S`、`Space S .`、`Space S l` |
| 复制/粘贴 Windows 剪贴板 | Visual 选区后 `"+y`、普通模式 `"+p`；默认寄存器也使用系统剪贴板 |

`guicursor=a:block` 对所有模式生效。一般文件默认 4 个空格，项目 `.editorconfig` 和语言配置可覆盖。搜索结果持续高亮，`:nohlsearch` 可清除当前高亮。持久撤销使用 `undofile`。

## 开发工作流

**Python。** 从含 `pyproject.toml` 的项目根目录启动。BasedPyright 优先选择项目 `.venv/bin/python`，其次选择已激活环境，最后选择 PATH 中的 `python3`。Ruff 提供诊断、Code Action 和格式化。两者读取项目自己的配置。可用 `Space l v` 手动选择虚拟环境。

```sh
uv sync                  # 已有 uv 项目
uv run pytest -q         # 在项目依赖环境测试
astro .
```

项目尚未声明 pytest 时，可运行 `uv run --with pytest pytest -q`。Astro 内置终端也提供私有 `pytest`，适合无第三方依赖的练习。需要项目专属依赖时应使用项目解释器。打开 Python 文件后可用 `:checkhealth vim.lsp` 查看服务，或用下列命令核对解释器。

```vim
:lua for _, c in ipairs(vim.lsp.get_clients({bufnr=0, name="basedpyright"})) do print(c.config.settings.python.pythonPath) end
```

**Java。** 在 Maven 项目根目录运行 `astro .`，打开 `src/main/java` 下的文件，等待首次导入依赖和构建索引。JDTLS 按 Java 文件启动，识别 `pom.xml`、Maven Wrapper 等根标记，索引路径按项目绝对路径区分。Spring Boot、MyBatis 项目的 Java 类型和方法依赖 Maven 类路径，专用框架导航和 XML 映射属于扩展功能。当前由 nvim-jdtls 启动 Mason 安装的服务。JDK 路径和扩展过滤规则见 `lua/plugins/java.lua`。

**C/C++。** 使用现有 clangd，格式化遵循项目 `.clang-format`。CMake 项目可生成编译数据库，让 clangd 获得实际的头文件路径、宏和编译参数。

```sh
cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
cmake --build build
astro .
```

对非标准构建目录，可在项目 `.clangd` 中设置 `CompileFlags.CompilationDatabase` 指向相应目录。交叉编译项目应提供目标工具链实际生成的数据库。

**添加其他语言。** 在 `lua/community.lua` 取消相应 `import` 的注释，重启，运行 `:Lazy install` 和 `:MasonToolsInstall`，打开对应文件，使用 `:checkhealth vim.lsp` 验证。HTML/CSS 用 `pack.html-css`，JS/TS 用 `pack.typescript`。另有 `sql`、`json`、`yaml`、`toml`、`markdown`、`lua`、`bash` 和 `cmake`。只需要语法高亮时可用 `:TSInstall <parser>`。当前已启用按文件类型自动安装解析器。语言包可能依赖 Mason 的特定包管理器，遇到错误时用 `:MasonLog` 查看具体依赖。[AstroCommunity 语言包](https://github.com/AstroNvim/astrocommunity/tree/main/lua/astrocommunity/pack)

## 更新、备份和恢复

1. 更新前备份配置和锁文件。运行 `:Lazy check` 查看插件更新，`:Lazy update` 应用。AstroNvim 固定了部分上游插件，若提示再次更新，请重启后按提示执行。更新后保留并备份新的 `lazy-lock.json`。
2. `:Mason` 管理 Mason 工具，`:MasonToolsUpdate` 更新由它管理的项目，`:TSUpdate` 更新解析器。私有 Neovim 使用上游发布包单独维护。私有 BasedPyright 在 `tools/node-tools` 有自己的 npm 锁文件；Ruff 由原有 uv 工具环境维护。
3. 配置备份示例如下。第一条压缩包包含完整配置和插件锁文件。第二条保留当前私有可执行文件，适合同一 WSL 用户和路径恢复。

```sh
backup="$HOME/.local/state/astronvim/backups"
stamp=$(date +%Y%m%d-%H%M%S)
mkdir -p "$backup"
tar -czf "$backup/config-$stamp.tar.gz" -C "$HOME/.config" astronvim
tar -czf "$backup/tools-$stamp.tar.gz" -C "$HOME/.local/share/astronvim" tools
```

恢复时先退出 Astro，在同一 Zsh 会话执行下面的步骤，把示例文件名换成选定的备份。当前配置会先整体改名保留。若只需回退插件，可从旧配置备份取出对应的 `lazy-lock.json`，再运行 `:Lazy restore`。

```sh
backup="$HOME/.local/state/astronvim/backups"
archive="$backup/config-YYYYMMDD-HHMMSS.tar.gz"
# 先查看内容，再选择要恢复的归档
tar -tzf "$archive" | head
# 下列命令仅在归档可读、当前配置成功移开后解包
test -r "$archive" && mv "$HOME/.config/astronvim" "$HOME/.config/astronvim.before-restore-$(date +%s)" && tar -xzf "$archive" -C "$HOME/.config"
astro
```

在编辑器内执行 `:Lazy restore`。恢复私有工具时同样先将当前 `tools` 改名保留，再把工具包解到 `~/.local/share/astronvim/`。普通 `nvim` 可直接启动。撤销 Astro 入口时，从 `~/.zshrc` 移除 `astro()` 函数和对应的 `unalias astro`，保留普通 nvim 共用的 `_master_launch_nvim`，下一次打开 Zsh 即生效。安装前的 Zsh 文件为 `backups/zshrc.before-astro`，可用 `diff -u` 查看差异。

## 初次安装时的验收记录

- 在 headless 和实际伪终端中启动成功。47 项插件锁定提交均与磁盘一致。Catppuccin Mocha 的背景和注释属性、AstroDark 切换、Heirline 的模式/文件/编码/位置、固定 Block 光标选项、`jk` 退出、Neo-tree 宽度、文件搜索、全文检索、终端及会话保存恢复均已检查。
- Python 临时项目中验证了 uv 的 `.venv` 选择、类型错误诊断、补全弹窗及 LSP 候选、定义、跨文件引用及重命名、Ruff 格式化、Code Action 和 pytest。实测两空格 EditorConfig 可以覆盖默认四空格。
- Git 临时仓库中验证了 Gitsigns 的分支与新增行计数，以及通过快捷键打开的真实 LazyGit 界面。LuaSnip 展开测试通过。持久撤销经过关闭、重新启动后撤销的实际检查。
- JDTLS 在含 `pom.xml` 的工程完成导入并实际返回补全、定义、两个引用和类型错误。CMake 临时工程编译运行成功；clangd 日志确认读取 `build/compile_commands.json`，定义请求通过，C++ Tree-sitter 解析成功。
- `:Lazy`、`:Mason` 窗口实际打开。终端版 `:checkhealth` 报告保存在 `~/.local/state/astronvim/verification/checkhealth.txt`。AstroCore 的映射冲突检查通过。当前插件无需 LuaRocks，但 Lazy 健康检查会报告缺少 hererocks。Snacks 的图片、PDF、LaTeX 和 Mermaid 渲染缺少相应工具或 Kitty 图形协议。部分语言提供程序、gdu、btm 也未安装。
- WSLg 使用 wl-copy/wl-paste。Windows、WSLg、Neovim 的 `+` 寄存器读到的文字经内存比对一致。验收时 Windows 剪贴板含 HTML 和浏览器专用格式，因此保留了当时的剪贴板。可选择一段可丢弃的文本，在编辑器中 `"+yy` 后切换到 Windows 记事本粘贴，核对反向传输。
- 字体字形、斜体外观、宿主光标闪烁与屏幕观感需要在 Windows Terminal 人工确认。按需语言包及真实 Spring Boot/MyBatis、嵌入式工具链项目未做端到端测试。
- 安装前后原 `~/.config/nvim` 内容摘要一致，原配置、数据、状态目录的文件名、大小和修改时间清单摘要一致。普通 Zsh 中的 `nvim` 和 `astro` 分别报告原开发版和独立稳定版。
