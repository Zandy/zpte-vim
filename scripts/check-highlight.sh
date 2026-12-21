#!/bin/bash
# ZPTE 语法高亮 / 缩进 / 代码栅栏 / README 接入说明回归
# 用法：bash scripts/check-highlight.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/zpte-vim-hl.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

# ----------------------------------------------------------------------------
# 高亮夹具：关键字 / 字符串保护区 / props / cache 指令与组件 cache 属性 /
# 组件 defer 属性 / ICU 复数选择块 / 含逗号普通 PHP 输出
# ----------------------------------------------------------------------------
cat > "$TMP/t.zpte" <<'EOF'
<!--{loop $rows as $row}-->x<!--{/loop}-->
<!--{template child.htm with=["k"=>"v"] only}-->
<!--{set $x='with as'}-->
<!--{set $as=1}-->
<!--{if $class}-->
<!--{props title="Default" count:int="0" kind:required}-->
<!--{cache key="user_list" time="3600"}-->
<!--{component name="card.htm" cache="3600" cache-key="k" cache-tags="t" defer}-->
{$n, plural, offset:1 =0 {none} one {# item} other {# items}}
{$g, select, male {he} other {#}}
{$fn(1,2)}
{$obj->method(1,2)}
{$arr['a,b']}
{$arr['a, plural']}
{$arr['x, select']}
{$arr["o, offset:1"]}
<!--{set $x="with as"}-->
EOF

# ----------------------------------------------------------------------------
# 代码栅栏夹具：同字符配对 / 闭合长度 >= 开启 / 闭合行尾仅空白
# ----------------------------------------------------------------------------
cat > "$TMP/f.zpte" <<'EOF'
```html
<!--{if $a}-->X<!--{/if}-->
~~~
```
~~~
<!--{if $b}-->X<!--{/if}-->
````
~~~
`````
<!--{if $c}-->X<!--{/if}-->
````
`````
```
````
```
``` not close
```
EOF

cat > "$TMP/check.vim" <<'VIM'
let root = $ZPTE_VIM_ROOT
let tmp = $ZPTE_VIM_TMP
let out = []

function! s:Col(lnum, pat, occ) abort
  let l:line = getline(a:lnum)
  let l:start = 0
  let l:idx = -1
  for l:i in range(a:occ)
    let l:idx = match(l:line, a:pat, l:start)
    if l:idx < 0
      return 0
    endif
    let l:start = l:idx + 1
  endfor
  return l:idx + 1
endfunction

function! s:Name(lnum, pat, occ) abort
  let l:c = s:Col(a:lnum, a:pat, a:occ)
  if l:c == 0
    return 'MISSING'
  endif
  return synIDattr(synID(a:lnum, l:c, 1), 'name')
endfunction

function! s:Resolved(lnum, pat, occ) abort
  let l:c = s:Col(a:lnum, a:pat, a:occ)
  if l:c == 0
    return 'MISSING'
  endif
  return synIDattr(synIDtrans(synID(a:lnum, l:c, 1)), 'name')
endfunction

function! s:At(lnum, col) abort
  return synIDattr(synID(a:lnum, a:col, 1), 'name')
endfunction

execute 'edit ' . fnameescape(tmp . '/t.zpte')
set nomore
let v:errmsg = ''
execute 'source ' . fnameescape(root . '/syntax/zpte.vim')
call add(out, 'source-errmsg=' . v:errmsg)

call add(out, 'as=' . s:At(1, 17))
call add(out, 'with=' . s:At(2, 25))
call add(out, 'string=' . s:At(3, 14))
call add(out, 'var-as=' . s:At(4, 12))
call add(out, 'var-class=' . s:At(5, 13))
call add(out, 'props=' . s:Name(6, 'props', 1))
call add(out, 'cache-directive=' . s:Name(7, 'cache', 1))
call add(out, 'component=' . s:Name(8, 'component', 1))
call add(out, 'component-cache-attr=' . s:Name(8, 'cache=', 1))
call add(out, 'component-cache-key-attr=' . s:Name(8, 'cache-key', 1))
call add(out, 'component-cache-tags-attr=' . s:Name(8, 'cache-tags', 1))
call add(out, 'component-defer-attr=' . s:Name(8, 'defer', 1))
call add(out, 'icu-var=' . s:Name(9, '\$n', 1))
call add(out, 'icu-plural=' . s:Name(9, 'plural', 1))
call add(out, 'icu-plural-link=' . s:Resolved(9, 'plural', 1))
call add(out, 'icu-offset=' . s:Name(9, 'offset', 1))
call add(out, 'icu-count=' . s:Name(9, '#', 1))
call add(out, 'icu-count-link=' . s:Resolved(9, '#', 1))
call add(out, 'icu-select=' . s:Name(10, 'select', 1))
call add(out, 'icu-select-link=' . s:Resolved(10, 'select', 1))
call add(out, 'icu-select-count=' . s:Name(10, '#', 1))
call add(out, 'comma-fn-tail=' . s:Name(11, '2', 1))
call add(out, 'comma-fn-close=' . s:Name(11, ')', 1))
call add(out, 'comma-method-tail=' . s:Name(12, '2', 1))
call add(out, 'comma-method-close=' . s:Name(12, ')', 1))
call add(out, 'comma-str-tail=' . s:Name(13, 'b', 1))
call add(out, 'comma-str-close=' . s:Name(13, ']', 1))
call add(out, 'quoted-plural-keyword=' . s:Name(14, 'plural', 1))
call add(out, 'quoted-plural-close=' . s:Name(14, ']', 1))
call add(out, 'quoted-select-keyword=' . s:Name(15, 'select', 1))
call add(out, 'quoted-select-close=' . s:Name(15, ']', 1))
call add(out, 'quoted-offset-keyword=' . s:Name(16, 'offset', 1))
call add(out, 'quoted-offset-close=' . s:Name(16, ']', 1))
call add(out, 'string-double-open=' . s:At(17, 14))
call add(out, 'string-double-as=' . s:Name(17, 'as', 1))

execute 'edit ' . fnameescape(tmp . '/f.zpte')
unlet! b:current_syntax
let v:errmsg = ''
execute 'source ' . fnameescape(root . '/syntax/zpte.vim')
call add(out, 'source-errmsg-fence=' . v:errmsg)

call add(out, 'fence-in-backtick=' . s:At(2, 1))
call add(out, 'fence-tilde-inside-backtick=' . s:At(3, 1))
call add(out, 'fence-close-backtick=' . s:At(4, 1))
call add(out, 'fence-open-tilde=' . s:At(5, 1))
call add(out, 'fence-in-tilde=' . s:At(6, 1))
call add(out, 'fence-backtick-inside-tilde=' . s:At(7, 1))
call add(out, 'fence-close-tilde=' . s:At(8, 1))
call add(out, 'fence-open-5=' . s:At(9, 1))
call add(out, 'fence-in-5=' . s:At(10, 1))
call add(out, 'fence-4-inside-5=' . s:At(11, 1))
call add(out, 'fence-close-5=' . s:At(12, 1))
call add(out, 'fence-open-3=' . s:At(13, 1))
call add(out, 'fence-close-4-on-3=' . s:At(14, 1))
call add(out, 'fence-open-trailing=' . s:At(15, 1))
call add(out, 'fence-trailing-text-not-close=' . s:At(16, 1))
call add(out, 'fence-close-final=' . s:At(17, 1))
call add(out, 'fence-no-directive-highlight=' . s:Name(2, 'if', 1))

call writefile(out, tmp . '/actual')
VIM

ZPTE_VIM_ROOT="$ROOT" ZPTE_VIM_TMP="$TMP" \
  vim -Nu NONE -n -es -c "source $TMP/check.vim" -c "qa!" </dev/null || true

cat > "$TMP/expected" <<'EOF'
source-errmsg=
as=zpteKeyword
with=zpteKeyword
string=zpteLogicString
var-as=zpteLogicTagOpen
var-class=zpteLogicTagOpen
props=zpteDirectiveName
cache-directive=zpteDirectiveNameShort
component=zpteDirectiveName
component-cache-attr=zpteLogicTagOpen
component-cache-key-attr=zpteLogicTagOpen
component-cache-tags-attr=zpteLogicTagOpen
component-defer-attr=zpteLogicTagOpen
icu-var=zpteOutputVar
icu-plural=zpteIcuKeyword
icu-plural-link=Keyword
icu-offset=zpteIcuKeyword
icu-count=zpteIcuCount
icu-count-link=Number
icu-select=zpteIcuKeyword
icu-select-link=Keyword
icu-select-count=zpteIcuCount
comma-fn-tail=zpteOutputVar
comma-fn-close=zpteOutputVar
comma-method-tail=zpteOutputVar
comma-method-close=zpteOutputVar
comma-str-tail=zpteOutputVar
comma-str-close=zpteOutputVar
quoted-plural-keyword=zpteOutputVar
quoted-plural-close=zpteOutputVar
quoted-select-keyword=zpteOutputVar
quoted-select-close=zpteOutputVar
quoted-offset-keyword=zpteOutputVar
quoted-offset-close=zpteOutputVar
string-double-open=zpteLogicString
string-double-as=zpteLogicString
source-errmsg-fence=
fence-in-backtick=zpteFence
fence-tilde-inside-backtick=zpteFence
fence-close-backtick=zpteDelimiter
fence-open-tilde=zpteDelimiter
fence-in-tilde=zpteFence
fence-backtick-inside-tilde=zpteFence
fence-close-tilde=zpteDelimiter
fence-open-5=zpteDelimiter
fence-in-5=zpteFence
fence-4-inside-5=zpteFence
fence-close-5=zpteDelimiter
fence-open-3=zpteDelimiter
fence-close-4-on-3=zpteDelimiter
fence-open-trailing=zpteDelimiter
fence-trailing-text-not-close=zpteFence
fence-close-final=zpteDelimiter
fence-no-directive-highlight=zpteFence
EOF

FAIL=0

if diff -u "$TMP/expected" "$TMP/actual" >/dev/null; then
  echo "✓ 高亮回归通过：关键字 / 保护区 / props / cache 区分 / ICU / 代码栅栏"
else
  echo "✗ 高亮回归失败："
  diff -u "$TMP/expected" "$TMP/actual" || true
  FAIL=1
fi

# ----------------------------------------------------------------------------
# 缩进夹具：for / component / embed / slot 开块 + foreach 回归
# ----------------------------------------------------------------------------
cat > "$TMP/i.zpte" <<'EOF'
<!--{for $i = 0; $i < 3; $i++}-->
<body>
<!--{/for}-->
<!--{component name="a.htm"}-->
<body>
<!--{/component}-->
<!--{embed name="b.htm"}-->
<body>
<!--{/embed}-->
<!--{slot name="x"}-->
<body>
<!--{/slot}-->
<!--{foreach $rows as $row}-->
<body>
<!--{/foreach}-->
EOF

cat > "$TMP/indent.expected" <<'EOF'
<!--{for $i = 0; $i < 3; $i++}-->
  <body>
<!--{/for}-->
<!--{component name="a.htm"}-->
  <body>
<!--{/component}-->
<!--{embed name="b.htm"}-->
  <body>
<!--{/embed}-->
<!--{slot name="x"}-->
  <body>
<!--{/slot}-->
<!--{foreach $rows as $row}-->
  <body>
<!--{/foreach}-->
EOF

cat > "$TMP/check_indent.vim" <<'VIM'
let root = $ZPTE_VIM_ROOT
let tmp = $ZPTE_VIM_TMP
execute 'edit ' . fnameescape(tmp . '/i.zpte')
setlocal shiftwidth=2 expandtab
execute 'source ' . fnameescape(root . '/indent/zpte.vim')
normal! gg=G
silent write
VIM

ZPTE_VIM_ROOT="$ROOT" ZPTE_VIM_TMP="$TMP" \
  vim -Nu NONE -n -es -c "source $TMP/check_indent.vim" -c "qa!" </dev/null || true

if diff -u "$TMP/indent.expected" "$TMP/i.zpte" >/dev/null; then
  echo "✓ 缩进回归通过：for / component / embed / slot 开块 +2，闭标签对齐"
else
  echo "✗ 缩进回归失败："
  diff -u "$TMP/indent.expected" "$TMP/i.zpte" || true
  FAIL=1
fi

# ----------------------------------------------------------------------------
# README 机械检查：空钩子已删 / 仅 zpte filetype / 基线 v1.22.0
# ----------------------------------------------------------------------------
if grep -q 'v1\.22\.0' "$ROOT/README.md" \
  && ! grep -q 'v1\.20\.x' "$ROOT/README.md" \
  && ! grep -q 'add_hook_before' "$ROOT/README.md" \
  && ! grep -q 'function() end' "$ROOT/README.md" \
  && ! grep -q '"html"' "$ROOT/README.md" \
  && [ "$(grep -c 'filetypes = { "zpte" }' "$ROOT/README.md")" -eq 2 ]; then
  echo "✓ README 接入检查通过：无空钩子，filetypes 仅 zpte，基线 v1.22.0"
else
  echo "✗ README 接入检查失败："
  grep -n 'v1\.20\.x\|add_hook_before\|function() end\|"html"\|filetypes' "$ROOT/README.md" || true
  FAIL=1
fi

exit "$FAIL"
