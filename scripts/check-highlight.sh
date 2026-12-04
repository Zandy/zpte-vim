#!/bin/bash
# Vim 语法高亮回归：as/with 关键字 + 引号保护区 + 变量/标识符不误判
# 用法：bash scripts/check-highlight.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/zpte-vim-hl.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

cat > "$TMP/t.zpte" <<'EOF'
<!--{loop $rows as $row}-->x<!--{/loop}-->
<!--{template child.htm with=["k"=>"v"] only}-->
<!--{set $x='with as'}-->
<!--{set $as=1}-->
<!--{if $class}-->
EOF

cat > "$TMP/check.vim" <<VIM
execute 'edit ' . fnameescape('$TMP/t.zpte')
set nomore
execute 'source ' . fnameescape('$ROOT/syntax/zpte.vim')
let out = []
call add(out, synIDattr(synID(1, 17, 1), 'name'))
call add(out, synIDattr(synID(2, 25, 1), 'name'))
call add(out, synIDattr(synID(3, 14, 1), 'name'))
call add(out, synIDattr(synID(4, 12, 1), 'name'))
call add(out, synIDattr(synID(5, 13, 1), 'name'))
call writefile(out, '$TMP/actual')
VIM

# Vim 在 -es 模式下的退出码不可靠（成功也可能返回 1）——以输出文件为准
vim -Nu NONE -n -es -c "source $TMP/check.vim" -c "qa!" </dev/null || true

cat > "$TMP/expected" <<'EOF'
zpteKeyword
zpteKeyword
zpteLogicString
zpteLogicTagOpen
zpteLogicTagOpen
EOF

if diff -u "$TMP/expected" "$TMP/actual" >/dev/null; then
  echo "✓ Vim 高亮回归通过：as/with=Keyword，字符串=LogicString，\$as/\$class 不误判"
else
  echo "✗ Vim 高亮回归失败："
  diff -u "$TMP/expected" "$TMP/actual" || true
  exit 1
fi
