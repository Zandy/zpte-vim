" ============================================================================
" ZPTE 模板语言缩进（Vim / Neovim）
"
" 简单形态：块指令开标签（if/foreach/for/loop/switch/macro/block + cache/php/
" autoescape/when/custom-loop + component/embed/slot）使下一行 +1 级缩进；
" 当前行为闭标签（<!--{/name}-->）或分支标签（else/elseif/case/default/loop-else 等）时 -1 级。
" ============================================================================

if exists('b:did_indent')
  finish
endif
let b:did_indent = 1

setlocal indentexpr=GetZPTEIndent()
setlocal indentkeys=o,O,!^F

if exists('*GetZPTEIndent')
  finish
endif

" 块指令名清单（开块标签）
let s:block_open = '\%(if\|foreach\|for\|loop\|switch\|macro\|block\|cache\|php\|autoescape\|when\|custom-loop\|component\|embed\|slot\)'
" 分支 / 提前闭合标签（本行需要 -1 级缩进）
let s:branch_tag = '\%(-\?/\|-\?\%(else\|elseif\|case\|default\|break-case\|break-default\|loop-else\|foreach-else\|for-else\|else-when\|end-when\)\)'

function! GetZPTEIndent() abort
  " 参考上一非空行
  let l:lnum = prevnonblank(v:lnum - 1)
  if l:lnum == 0
    return 0
  endif
  let l:ind = indent(l:lnum)
  let l:prev = getline(l:lnum)
  let l:cur = getline(v:lnum)

  " 上一行开启块指令且未在同一行闭合（含 - 修剪形态的闭标签）→ +1 级
  if prev =~# '<!--{-\?' . s:block_open . '\>' && prev !~# '<!--{-\?/'
    let l:ind += shiftwidth()
  endif

  " 当前行以闭标签 / 分支标签开头 → 先 -1 级对齐块首
  if cur =~# '^\s*<!--{' . s:branch_tag
    let l:ind -= shiftwidth()
  endif

  return l:ind
endfunction

let b:undo_indent = 'setlocal indentexpr< indentkeys< | unlet! b:did_indent'
