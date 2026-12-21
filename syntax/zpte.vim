" ============================================================================
" ZPTE 模板语言语法高亮（Vim / Neovim）
"
" 语法形态对齐 php-template-engine/docs/syntax.md 与 zpte-vscode/server/data/zpte.json
" （指令 / 过滤器 / is 类型清单保持一致），对应引擎 v1.22.0 编辑器支持项（E9）。
"
" 语法元素：
"   - 逻辑标签区：<!--{ 指令名 参数 }-->（含 - 空白修剪修饰符）
"   - 输出：{$var|filter:arg} / {time} / {now} / {date "fmt"} / {echo expr}
"           / {LANG key} / {CONST}，可嵌套在逻辑标签参数体内
"   - is 测试：is [not] <11 种类型>
"   - 模板注释：<!--{* ... *}-->
"   - literal / php 保护区：内容全部透传
"
" 定义顺序说明（:h syn-priority）：
"   同位置起 Match/Region 以「定义靠后者」优先。`<!--{` 系列起始串互相重叠，
"   因此逻辑标签先定义（让位），注释 / literal / php 后定义（抢占）。
"   输出与逻辑标签起始位置不同（{ 在 <!--{ 内侧），按「更早起始者优先」自然正确。
" ============================================================================

if exists('b:current_syntax')
  finish
endif

let s:keep_cpoptions = &cpoptions
set cpoptions&vim

syn sync minlines=200

" ----------------------------------------------------------------------------
" 逻辑标签（先定义 = 同位置让位给更长的注释 / literal / php 起始串）
" 输出 zpteOutput 声明为 contained 项，可嵌套在标签参数内（如 seo_meta title="{$t}"）
" ----------------------------------------------------------------------------
syn region zpteLogicTagOpen matchgroup=zpteDelimiter
  \ start=/<!--{-\?/ end=/-\?}-->/ keepend oneline
  \ contains=zpteDirectiveName,zpteDirectiveNameShort,zpteIsTest,zpteOutput,
    \zpteLogicString,zpteKeyword
syn region zpteLogicTagClose matchgroup=zpteDelimiter
  \ start=/<!--{\/-\?/ end=/-\?}-->/ keepend oneline
  \ contains=zpteDirectiveName,zpteDirectiveNameShort

" ----------------------------------------------------------------------------
" 输出：{...}
" - zpteOutputVar：{$...} 变量 / PHP 表达式直通（仅当逗号后接 ICU 操作关键字时止步，
"   引号字符串由 region skip 整体隔离，普通括号实参 / 数组下标 / 方法调用照常着色）
" - zpteOutputBuiltin：{time} / {now}（syn keyword 同位优先于 match，不会撞常量）
" - zpteOutputFunc：{date} / {echo} / {LANG}
" - zpteConstName：{CONST_NAME} 全大写常量
" - zpteFilterName / zpteFilterArgs：|filter:args 过滤器链（引号参数含 | 不切断）
" - zpteIcuKeyword / zpteIcuCount / zpteIcuBranch：ICU 复数/选择块的操作关键字、
"   # 占位符与分支体（分支花括号内收，避免首个 } 截断外层输出区）
" ----------------------------------------------------------------------------
syn region zpteOutput matchgroup=zpteDelimiter
  \ start=/{/ end=/}/ keepend oneline
  \ contains=zpteOutputVar,zpteOutputBuiltin,zpteOutputFunc,zpteLangKey,zpteIcuKeyword,zpteIcuCount,
    \zpteIcuBranch,zpteConstName,zptePipe,zpteFilterName,zpteFilterArgs,zpteOutputString

syn region zpteOutputVar contained oneline
  \ start=/\$/
  \ end=/[|}]/me=s-1
  \ end=/,\%(\s*\%(plural\|select\|offset\)\>\)\@=/me=s-1
  \ skip=/\%("\%([^"\\]\|\\.\)*"\|'\%([^'\\]\|\\.\)*'\)/
syn region zpteIcuBranch contained start=/{/ end=/}/ contains=zpteIcuCount
syn keyword zpteIcuKeyword contained plural select offset
syn match zpteIcuCount contained /#/
syn keyword zpteOutputBuiltin contained time now
syn keyword zpteOutputFunc contained date echo LANG
syn match zpteConstName contained /[A-Z][A-Z0-9_]*/
syn match zptePipe contained /|/
syn match zpteFilterName contained /\%(|\s*\)\@<=[a-zA-Z_][a-zA-Z0-9_]*/
syn match zpteFilterArgs contained /:\%(\%("[^"]*"\)\|\%('[^']*'\)\|[^|}]\)*/
syn match zpteOutputString contained /\%(\%(date\|echo\)\s\+\)\@<="[^"]*"\|\%(\%(date\|echo\)\s\+\)\@<='[^']*'/
syn match zpteLangKey contained /\%(LANG\s\+\)\@<=[a-zA-Z0-9_.\/-]\+/

" ----------------------------------------------------------------------------
" is 测试：is [not] <类型>（11 种类型，对齐 data/zpte.json isTypes）
" island / issue / is_open 等普通词因 \s\+ 类型要求不会误判
" ----------------------------------------------------------------------------
syn match zpteIsTest contained
  \ /\<is\%(\s\+not\)\=\s\+\%(empty\|null\|array\|object\|int\|string\|bool\|float\|numeric\|callable\|scalar\)\>/

" ----------------------------------------------------------------------------
" 参数内结构关键字：as / with（loop/foreach/template 语义位置）
" - 用空白边界（\s\zs ... \ze）避开 $as、->as、函数名等
" - 引号字符串由 zpteLogicString 整段屏蔽（contains=NONE）
" ----------------------------------------------------------------------------
syn match zpteKeyword contained /\s\zs\%(as\)\ze\s/
syn match zpteKeyword contained /\s\zs\%(with\)\ze\%(\s\|=\)/
syn region zpteLogicString contained start=/"/ end=/"/ skip=/\\"/
syn region zpteLogicString contained start=/'/ end=/'/ skip=/\\'/

" ----------------------------------------------------------------------------
" 指令名（全集对齐 data/zpte.json directives，含插件指令）
" 多段名（loop-else 等）与单词名（loop）同位时「定义靠后者优先」，
" 故长名放后定义，天然抢占短名
" ----------------------------------------------------------------------------
" 指令名只匹配标签首词（<!--{ 或 <!--{/ 之后，允许修剪 - 与首部空白），
" 避免组件 cache / cache-key / cache-tags 属性被当作片段 cache 指令着色
syn match zpteDirectiveNameShort contained /\%(<!--{[-\/]\{0,2\}\s*\)\@<=\%(if\|for\|loop\|case\|break\|set\|php\|call\|when\|else\|macro\|block\|cache\|parent\|trans\)\>/
syn match zpteDirectiveName contained /\%(<!--{[-\/]\{0,2\}\s*\)\@<=\%(elseif\|else-when\|end-when\|loop-else\|foreach-else\|for-else\|break-case\|break-default\|literal\|template\|include\|include_once\|autoescape\|extends\|custom-loop\|date-format\|debug-info\|seo_meta\|seo_og\|seo_jsonld\|foreach\|switch\|default\|continue\|component\|slot\|embed\|props\|debug-bar\)\>/

" ----------------------------------------------------------------------------
" literal 字面块：内容全部透传（contains=NONE，不解析任何模板语法）
" 引擎规定：literal 闭合标签不支持空白修剪修饰符，故闭合形态精确匹配
" （后定义 = 同位置优先于逻辑标签的 <!--{ 起始串）
" ----------------------------------------------------------------------------
syn region zpteLiteral matchgroup=zpteDelimiter
  \ start=/<!--{-\?literal-\?}-->/ end=/<!--{\/literal}-->/ contains=NONE

" ----------------------------------------------------------------------------
" php 代码块：内容透传（不做 PHP 嵌套高亮）
" ----------------------------------------------------------------------------
syn region zptePhpBlock matchgroup=zpteDelimiter
  \ start=/<!--{-\?php-\?}-->/ end=/<!--{\/php}-->/ contains=NONE

" ----------------------------------------------------------------------------
" 模板注释：<!--{* ... *}-->（编译期剥离）
" 最后定义 = 同位置最高优先级（起始串 <!--{* 比逻辑标签的 <!--{ 更靠后被选中）
" ----------------------------------------------------------------------------
syn region zpteComment start=/<!--{\*/ end=/\*}-->/ keepend

" ----------------------------------------------------------------------------
" markdown 代码栅栏展示上下文（v1.17.0；同字符、闭合长度 ≥ 开启）
" 栅栏内指令/输出逐字不解析（与引擎 literal 化语义一致）。
" 定义顺序最后 = 同位置最高优先（压过逻辑标签/输出的起始匹配）；
" contains=NONE → 内容零高亮。闭合 = 行首同字符栅栏标记且长度 ≥ 开启（行内仅空白）
" ----------------------------------------------------------------------------
syn region zpteFence matchgroup=zpteDelimiter
  \ start=/^[ \t]*\z(`\{3,}\).*/ end=/^[ \t]*\z1`*[ \t]*$/ contains=NONE
syn region zpteFence matchgroup=zpteDelimiter
  \ start=/^[ \t]*\z(\~\{3,}\).*/ end=/^[ \t]*\z1\~*[ \t]*$/ contains=NONE
hi def link zpteFence Text

" ----------------------------------------------------------------------------
" 高亮组映射（Vim 标准组）
" ----------------------------------------------------------------------------
hi def link zpteComment        Comment
hi def link zpteDelimiter      Delimiter
hi def link zpteDirectiveName      Keyword
hi def link zpteDirectiveNameShort Keyword
hi def link zpteIsTest         Keyword
hi def link zpteKeyword        Keyword
hi def link zpteLogicString    String
hi def link zpteOutputVar      Identifier
hi def link zpteIcuKeyword     Keyword
hi def link zpteIcuCount       Number
hi def link zpteOutputBuiltin  Number
hi def link zpteOutputFunc     Function
hi def link zpteLangKey        String
hi def link zpteConstName      Constant
hi def link zptePipe           Operator
hi def link zpteFilterName     Function
hi def link zpteFilterArgs     String
hi def link zpteOutputString   String

let b:current_syntax = 'zpte'

let &cpoptions = s:keep_cpoptions
unlet s:keep_cpoptions
