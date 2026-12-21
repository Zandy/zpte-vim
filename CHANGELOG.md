# Changelog

## 0.2.4（2026-12-21）

- 修复真实 Vim 启动报 `E475`/`E402` 并中断后续语法规则的问题：`syntax/zpte.vim` 中双引号
  `zpteLogicString` 区域的 `end=/"` 少写结束斜杠，修正为 `end=/"/`；真实 Vim 9.2 启动加载
  `syntax/zpte.vim` 不再报错，双引号字符串内的 `as` 等关键字被正确隔离
- `scripts/check-highlight.sh` 增加加载源码后的 `v:errmsg` 断言与双引号字符串夹具
  （验证 `<!--{set $x="with as"}-->` 字符串区隔离），防止同类语法错误漏检

## 0.2.3（2026-12-17）

- README 中英双语补充模板后缀推荐：新增模板推荐 `.zpte.htm`（浏览器可直接预览 + 专属文件类型），
  `.zpte` 适合纯 IDE 项目，普通 `.htm` 保留向后兼容且 `ftdetect` 不主动接管

## 0.2.2（2026-12-16）

- 缩进补齐：`indent/zpte.vim` 开块指令新增 `for` / `component` / `embed` / `slot`，
  块内缩进 +2，对应闭合标签回到块首列
- `props` 与组件属性高亮：`props` 加入指令名集合；指令名匹配锚定标签首词，
  区分片段 `cache` 指令与组件 `cache` / `cache-key` / `cache-tags` / `defer` 属性，避免误染
- ICU 与字符串隔离高亮：新增 `zpteIcuBranch` 分支区及 `zpteIcuKeyword` / `zpteIcuCount`
  配色链接；`zpteOutputVar` 仅在逗号后接 `plural` / `select` / `offset` 时止步，
  且通过 `skip` 整体隔离引号字符串，函数实参、方法调用与数组下标（含 `'a, plural'` 等）完整着色
- 代码栅栏配对：反引号与波浪线栅栏按同字符配对，闭合长度不短于开启长度且行尾仅允许空白，
  栅栏内模板指令不再触发高亮
- Neovim 接入修正：README 中英双语移除空钩子与无用的 `require("lspconfig")`，
  改为纯 `vim.lsp.start` 手动注册并将 `filetypes` 收敛为 `{ "zpte" }`；引擎基线更新至 v1.22.0
- 回归脚本 `scripts/check-highlight.sh` 扩充高亮、缩进与 README 接入三类机械断言
