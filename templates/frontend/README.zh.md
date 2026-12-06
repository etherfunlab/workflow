# frontend

出自心法：约束优先、权威唯一。

## 这是什么

Vue 3.5+ 与 Tailwind 4 前端项目的仓库模板，叠在 base 之上：多出六份规范文件，外加并进 AGENTS.md 的一节。

| 文件 | 管什么 |
|---|---|
| `DESIGN.md` | 视觉宪法：表面层级、token 契约、断点、对齐、动效、验证矩阵、间距、文档结构、定稿到开工 |
| `FONTS.md` | 字族与字体供给、按角色分的字重档、字号、断行 |
| `GRID.md` | 门面页（landing、法务、更新日志）的容器与栏 |
| `LOCALE.md` | 一切用户可见文案与 i18n 工作流：源与 fallback、key 命名、腔调、词汇表、错误句式、给译者的硬约束、机器闸门、各语言细则 |
| `RELEASE.md` | 更新说明与版本号：哪些改动要写、版本规则、格式、分类、语气 |
| `WRITER.md` | 每一类用户可见文字由谁起草、谁定稿、怎么调用：界面文案、更新说明、法务正文、各语译文；写手共守的通则；法务正文的流程 |
| `AGENTS.md` | 并进 base 的 AGENTS.md：六份规范进阅读索引，另加「Frontend」一节，管构建、Web 平台、无障碍与验证 |

## 为什么

前端最容易被 agent 带偏的是观感和文案。每次改样式都凭感觉，改十次就是十种风格；判据写成文件，review 逐条打勾，agent 才有东西可对。拆成六份，是因为这六件事的时机不同：改样式读 DESIGN，动字重读 FONTS，改门面版式读 GRID，改文案读 LOCALE，发版读 RELEASE，动笔写字之前读 WRITER。六份互不重复，数值只在 token 文件里存一份。

文案的规矩写在 LOCALE 和 RELEASE，WRITER 只管谁来写。每一类文案交给固定的写手，agent 写 brief、按规范挑候选、跑闸门，不替写手动字。写手直接读 LOCALE 和 RELEASE 的原文，prompt 里不另写一套规则。

## 怎么用

规范里只放能跨产品搬过去的规矩和章节骨架。产品自己的值（颜色、字重数值、断点、语种、版本方案）留成 `TODO:` 空位。接进项目以后先填 DESIGN.md 的 token 表和断点，再填 FONTS.md。填空位是设计决定，走 brainstorming，不要让 agent 自己编值。

章号是锚点：代码注释写 `DESIGN.md §4`，章号永不重编，新章接着往后编号。

## 装进你仓里的是什么

上表七个文件，放在仓根目录。已有项目里同名的规范文件会跳过，并写进报告；AGENTS.md 是合并：行并进同名表格，「Frontend」一节追加在后面。

## 依赖

依赖 [publish 模块](../../modules/publish/README.zh.md)：WRITER.md 里新功能的界面文案归 Gemini 写，入口是该模块的 `ui-copy-gemini` skill。选了本模板，ADOPT 会自动带上 publish，连同它依赖的 writing 模块。

另配套两个第三方 skill，本仓不收它们的本体：ADOPT 会给出上游链接和安装命令，你点头才装。

- [modern-web-guidance](https://github.com/GoogleChrome/modern-web-guidance)：CSS、HTML 和浏览器 API 的现代写法，按 Baseline 浏览器支持数据给出轻量回退，让 agent 优先用平台原生能力。它默认向 Google 发送匿名使用数据，其中包括 agent 生成的搜索词；在 shell 配置里设 `DISABLE_TELEMETRY=1` 即可关闭。
- [frontend-design](https://github.com/anthropics/claude-plugins-public/tree/main/plugins/frontend-design)：Anthropic 出的 Claude Code 插件，让界面避开千篇一律的 AI 模板感；`DESIGN.md` §11 在定稿之后、写代码之前用它把 spec 过一遍。装法是 `/plugin install frontend-design@claude-plugins-official`；别的 agent 复制它的 `skills/frontend-design/` 目录。
