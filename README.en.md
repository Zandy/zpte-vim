# zpte-vim — Vim / Neovim Syntax Support for the ZPTE Template Language

[Zandy PHP Template Engine](../php-template-engine) is the template language of the
Zandy_Template engine (`<!--{if $x}-->…<!--{/if}-->` logic tags + `{$var|filter}` output).
This repo provides **Vim / Neovim** syntax highlighting, file type detection and block directive
indentation, corresponding to engine v1.17.x's editor support item (E9).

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
Plug 'zandy/zpte-vim'
```

### Option 2: Native Package Management (Vim 8+ / Neovim)

```bash
# Vim
git clone https://github.com/zandy/zpte-vim ~/.vim/pack/vendor/start/zpte-vim
# Neovim
git clone https://github.com/zandy/zpte-vim ~/.local/share/nvim/site/pack/vendor/start/zpte-vim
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
