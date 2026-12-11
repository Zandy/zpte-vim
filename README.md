English | [中文](#zpte-vim--zpte-模板语言的-vim--neovim-语法支持)

# zpte-vim — Vim / Neovim Syntax Support for the ZPTE Template Language

[Zandy PHP Template Engine](../php-template-engine) is the template language of the
Zandy_Template engine (`<!--{if $x}-->…<!--{/if}-->` logic tags + `{$var|filter}` output).
This repo provides **Vim / Neovim** syntax highlighting, file type detection and block directive
indentation, corresponding to engine v1.20.x's editor support item (E9; v1.19 component/ICU syntax and v1.20 offset are covered).

## Recommended Path: Neovim Users Should Go Straight to LSP (the Industry Standard)

ZPTE's semantic capabilities (diagnostics/completion/hover/definition) are provided centrally by
**zpte-language-server**. **Neovim users are recommended to plug in directly via nvim-lspconfig**
(highlighting already has the nvim-treesitter ecosystem as an option):

```lua
-- Neovim: three-line wiring via nvim-lspconfig
local lspconfig = require("lspconfig")
lspconfig.util.on_setup = lspconfig.util.add_hook_before(lspconfig.util.on_setup, function() end)
-- Manual registration (when zpte has no built-in config):
vim.lsp.start({ name = "zpte", cmd = { "/path/to/zpte-language-server/bin/zpte-lsp" },
  filetypes = { "zpte", "html" } })
```

This repo's syntax/zpte.vim is the highlighting fallback aimed at the **Vim 8 legacy ecosystem**
(environments without an LSP client) — for semantic capabilities, use LSP.

## Highlight Regression

```bash
bash scripts/check-highlight.sh
```

Covers: `loop ... as ...` / `template ... with ...` keyword coloring, no false positives inside
quoted strings, and no misclassification of variables/identifiers such as `$as` / `$class`.

## Repo Structure

```
zpte-vim/
├── syntax/zpte.vim    # Syntax highlighting (region nesting: output nested inside logic tag args, literal fully passthrough)
├── ftdetect/zpte.vim  # File type detection (*.zpte / *.zpte.htm)
├── indent/zpte.vim    # Block directive indentation (open block +1, closing/branch tags -1)
└── README.md
```

## Highlight Mapping (Vim Standard Groups)

| Syntax element | Highlight group | Notes |
|---|---|---|
| Template comment `<!--{* … *}-->` | `Comment` | Stripped at compile time |
| Logic tag delimiters `<!--{` `}-->` | `Delimiter` | Includes the `-` whitespace-trim modifier |
| Directive names (full set: if/loop/…/cache) | `Keyword` | Multi-segment names (loop-else etc.) take the longest match |
| is test `is [not] <type>` | `Keyword` | All 11 types matched whole-word; island/is_open not misjudged |
| Output variable `{$expr}` | `Identifier` | Can be nested inside logic tag args (e.g. seo_meta) |
| `{time}` / `{now}` | `Number` | syn keyword, same position takes priority over constant matching |
| `{date}` / `{echo}` / `{LANG}` | `Function` | The format string of `{date "fmt"}` is `String` |
| `{CONST_NAME}` | `Constant` | All caps + underscores |
| `\|` pipe and filter names | `Operator` / `Function` | Filter args (after `:`) are `String` |
| literal / php blocks | Not colored | Content fully passthrough (contains=NONE), consistent with engine semantics |

The directive / filter / is test listings are aligned with the `zpte-vscode/server/data/zpte.json`
data source (each hardcoded in the syntax rules, not copying the data file).

## Installation

### Option 1: vim-plug

```vim
Plug 'Zandy/zpte-vim'
```

### Option 2: Native Package Management (Vim 8+ / Neovim)

```bash
# Vim
git clone https://github.com/Zandy/zpte-vim ~/.vim/pack/vendor/start/zpte-vim
# Neovim
git clone https://github.com/Zandy/zpte-vim ~/.local/share/nvim/site/pack/vendor/start/zpte-vim
```

### Option 3: Manually Copy into runtimepath

Copy the `syntax/`, `ftdetect/` and `indent/` directories into `~/.vim/` (for Neovim,
`~/.config/nvim/`):

```bash
cp -r syntax ftdetect indent ~/.vim/
```

Open a `*.zpte` or `*.zpte.htm` file and it takes effect automatically (`:set filetype?` should
show `zpte`).

## Indent Behavior

`indentexpr=GetZPTEIndent()`: if the previous line starts with a block directive open tag
(if/foreach/loop/switch/macro/block/cache/php/autoescape/when/custom-loop, not closed on the same
line), `+shiftwidth()`; if the current line starts with a closing tag `<!--{/name}-->` or a
branch tag (else/elseif/case/default/break-case/break-default/loop-else/foreach-else/for-else/
else-when/end-when, including `-` trim forms), `-shiftwidth()`.

## Known Limitations

- php block content gets no nested PHP highlighting (passthrough)
- Delimiters are the engine's default forms (`<!--{ }-->` / `{ }` / `<!--{* *}-->`); custom
  delimiters (`[% %]` etc.) are out of scope
- is tests are mapped to `Keyword` as a whole; test types are not colored separately
- The logic tag argument body is not colored as a whole (to avoid match overlaps with nested
  output / is tests); only delimiters, directive names, is tests and nested output are colored

---

[English](#zpte-vim--vim--neovim-syntax-support-for-the-zpte-template-language) | 中文

# zpte-vim — ZPTE 模板语言的 Vim / Neovim 语法支持

[Zandy PHP Template Engine](../php-template-engine) 是 Zandy_Template 模板引擎的模板语言（`<!--{if $x}-->…<!--{/if}-->` 逻辑标签 + `{$var|filter}` 输出）。本仓库为 **Vim / Neovim** 提供语法高亮、文件类型检测与块指令缩进，对应引擎 v1.20.x 的编辑器支持项（E9；v1.19 组件/ICU 语法 + v1.20 offset 已覆盖）。

## 推荐路径：Neovim 用户请直接接 LSP（业界标准）

ZPTE 的语义能力（诊断/补全/悬停/定义）由 **zpte-language-server** 统一供给。
**Neovim 用户推荐 nvim-lspconfig 直接接入**（高亮已有 nvim-treesitter 生态可选）：

```lua
-- Neovim：nvim-lspconfig 三行接入
local lspconfig = require("lspconfig")
lspconfig.util.on_setup = lspconfig.util.add_hook_before(lspconfig.util.on_setup, function() end)
-- 手动注册（zpte 无内置配置时）：
vim.lsp.start({ name = "zpte", cmd = { "/path/to/zpte-language-server/bin/zpte-lsp" },
  filetypes = { "zpte", "html" } })
```

本仓库的 syntax/zpte.vim 面向 **Vim 8 传统生态**（无 LSP client 环境）的
高亮兜底——语义能力请接 LSP。

## 高亮回归

```bash
bash scripts/check-highlight.sh
```

覆盖：`loop ... as ...` / `template ... with ...` 关键字着色、引号字符串内
不误判、`$as` / `$class` 等变量/标识符不误判。

## 仓库结构

```
zpte-vim/
├── syntax/zpte.vim    # 语法高亮（region 嵌套：输出嵌在逻辑标签参数内、literal 全透传）
├── ftdetect/zpte.vim  # 文件类型检测（*.zpte / *.zpte.htm）
├── indent/zpte.vim    # 块指令缩进（开块 +1，闭标签/分支标签 -1）
└── README.md
```

## 高亮映射（Vim 标准组）

| 语法元素 | 高亮组 | 说明 |
|---|---|---|
| 模板注释 `<!--{* … *}-->` | `Comment` | 编译期剥离 |
| 逻辑标签定界符 `<!--{` `}-->` | `Delimiter` | 含 `-` 空白修剪修饰符 |
| 指令名（if/loop/…/cache 全集） | `Keyword` | 多段名（loop-else 等）取最长匹配 |
| is 测试 `is [not] <类型>` | `Keyword` | 11 种类型整词识别，island/is_open 不误判 |
| 输出变量 `{$expr}` | `Identifier` | 可嵌套在逻辑标签参数内（如 seo_meta） |
| `{time}` / `{now}` | `Number` | syn keyword，同位优先于常量匹配 |
| `{date}` / `{echo}` / `{LANG}` | `Function` | `{date "fmt"}` 的格式串为 `String` |
| `{CONST_NAME}` | `Constant` | 全大写 + 下划线 |
| `\|` 管道与过滤器名 | `Operator` / `Function` | 过滤器参数（`:` 后）为 `String` |
| literal / php 块 | 不着色 | 内容全部透传（contains=NONE），与引擎语义一致 |

指令 / 过滤器 / is 类型清单与 `zpte-vscode/server/data/zpte.json` 数据源对齐（各自硬编码于语法规则，不复制数据文件）。

## 安装

### 方式一：vim-plug

```vim
Plug 'Zandy/zpte-vim'
```

### 方式二：原生包管理（Vim 8+ / Neovim）

```bash
# Vim
git clone https://github.com/Zandy/zpte-vim ~/.vim/pack/vendor/start/zpte-vim
# Neovim
git clone https://github.com/Zandy/zpte-vim ~/.local/share/nvim/site/pack/vendor/start/zpte-vim
```

### 方式三：手动拷贝 runtimepath

把 `syntax/`、`ftdetect/`、`indent/` 三个目录拷入 `~/.vim/`（Neovim 为 `~/.config/nvim/`）：

```bash
cp -r syntax ftdetect indent ~/.vim/
```

打开 `*.zpte` 或 `*.zpte.htm` 文件即可自动生效（`:set filetype?` 应显示 `zpte`）。

## 缩进行为

`indentexpr=GetZPTEIndent()`：上一行以块指令开标签（if/foreach/loop/switch/macro/block/cache/php/autoescape/when/custom-loop，未同行闭合）开头则 `+shiftwidth()`；当前行以闭标签 `<!--{/name}-->` 或分支标签（else/elseif/case/default/break-case/break-default/loop-else/foreach-else/for-else/else-when/end-when，含 `-` 修剪形态）开头则 `-shiftwidth()`。

## 已知限制

- php 块内容不做 PHP 嵌套高亮（透传）
- 定界符为引擎默认形态（`<!--{ }-->` / `{ }` / `<!--{* *}-->`）；自定义定界符（`[% %]` 等）不在支持范围
- is 测试整体映射 `Keyword`，测试类型未单独分色
- 逻辑标签参数体不整体着色（避免与嵌套输出 / is 测试的匹配重叠），仅定界符、指令名、is 测试与嵌套输出着色
