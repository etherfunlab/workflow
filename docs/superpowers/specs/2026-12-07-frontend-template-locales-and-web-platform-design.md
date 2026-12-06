# frontend 模板：语言规则与 Web 平台口径：设计

## 意图

frontend 模板的规则来自两个在产的前端：一个公司站点，一个产品 web app。两边最近都长出了能跨产品复用的规则。公司站点新加了俄语与朝鲜语；产品 web app 的视觉规范与前端约定从模板建立以来多了一批。这次把其中跨产品成立的部分收进模板，让下一个按模板起步的前端仓开局就有。

模板只收规则与章节骨架，产品自己的取值写成 `TODO:`，具体例子跟在 TODO 后面。

## 目标

两支 PR，串行：前一支 merge 之后再开后一支。

**PR1：语言规则**（`LOCALE.md`、`FONTS.md`）

1. `LOCALE.md` 新开 §9「Per-language rules」，放在文件末尾：ui-copy-gemini 的出稿脚本按位置截取 §3 到 §6 之前的内容，作为送给 Gemini 的家规，§9 不能落在这一段里。§3「Translated languages」原有的称呼 TODO 改成一句指向 §9：
   - 开头一段骨架，说明一种语言一节要写哪几项：变体与 `lang` 标签、称呼、哪些术语保留原文、固定译法表、标点与字形、复数、文字（script）政策。
   - **ru**：变体是 TODO，例如 ru-RU、ru-BY，地名、国名按所选变体的官方写法；称呼是 TODO，例如小写 вы；哪些术语保留拉丁字原文是 TODO，例如写 AI 不写 ИИ；ё 照写；引号用 «ёлочки»；复数分 one / few / many 三种，走 §7 第 3 条。
   - **ko**：先选正写法规范，是 TODO：韩国的 한글 맞춤법，或中国朝鲜语的 《조선말규범집》。两者在头音法则、사이시옷、分写上都不同，分写也照同一套。汉字政策是 TODO，二选一：全用谚文；或国汉文混用，汉字只取一张字表里的，整个词的字都在表内才写汉字，有一个字在表外就整词写谚文，字表放在测试 fixture 里由测试逐字检查。写汉字时用韩国的正字字形。称呼与句尾语体是 TODO，例如 합니다체。没有复数，数量由量词承担，只写一个分支。
   - **ja**：多用汉字：和制汉语词、汉字固有词优先，常用汉字表以外的字写假名。术语写英文原名，不音译成片假名。片假名只留给已经通行、又没有合适汉字词的外来语。敬体（です・ます）。必须写出主语时用什么称呼是 TODO。
   - 每种语言的固定译法表是 TODO。
2. `LOCALE.md` §7 第 3 条改写：复数分支的数量按目标语言在 i18n 设置里注册的复数规则，不按源语言。两条路：给这种语言注册 plural rule，写出它的全部分支（俄语三个）；或者把句子改成不随数量变化的说法（`Photos: {n}`）。没有复数的语言写一个分支。§0 第 4 条与 §8 写回校验那一行里「复数分支与源一致」的说法跟着改。
3. `LOCALE.md` §3：
   - CJK 那条旁边加一条：插入名字一类词语的 `{token}` 与汉字、假名之间加半角空格（`答应 {name}`、`{name} にキス`），因为名字常常不是中日文；量词 token 紧贴数字，不加空格。
   - 「One form of address per language」那条的具名例外给个例子：服务条款正文用正式称呼（vous、usted、Sie），隐私政策跟产品的称呼走。
4. `FONTS.md`：
   - §3 加三条：展示字体缺某种文字时（例如没有西里尔字母），为这种文字点名一款补字字体，只在该语言下载入；朝鲜语只用 KR 字形的字体，日文只用 JP 字形的字体，不借别的地区的汉字字形。
   - 新开 §6「Line breaking」：朝鲜语全文 `word-break: keep-all`，因为它按空格断行；日文用 `word-break: auto-phrase`，不用 `keep-all`，日文没有空格，整句会不换行。
5. 模板 `README.zh.md` / `README.en.md` 文件表里 LOCALE、FONTS 两行的说明跟着改。

**PR2：视觉规范与 Web 平台口径**（`DESIGN.md`、`AGENTS.md`）

6. `DESIGN.md`：
   - §4：缓动曲线是 `--ease-*` token，组件里不写 `cubic-bezier()` 字面量；两个组件都用的 CSS 配方进 tokens 文件，SFC 的 `<style>` 只放本组件独有的；`prefers-contrast`、`forced-colors`、`prefers-reduced-transparency` 各在 tokens 文件占一个块，在块里改 token，组件里不写 `contrast-more:` / `forced-colors:` 类；滚动条颜色只声明一次。
   - §2（L3）：遮罩弹层只有一个共享壳组件，例外要点名；进出场只有一份配方，组件不自带 `@keyframes`；画了拖拽把手就要能拖。
   - §7：会动的位移、缩放、旋转只在 `prefers-reduced-motion: no-preference` 里启用，默认状态是静止或交叉淡化；入场动效只在首屏、只播一次。
   - §6.3：同一行里有带 `truncate` 的 inline-block 时不改用 `items-baseline`，它会以底边当基线，把整行拽偏。
   - 新开 §10「Document structure」：每个路由视图恰好一个 `<main>`、一个 `<h1>`（可以 sr-only），壳挂在 layout 里时不另出 `<main>`；标题的折行均衡来自 base 层的一条规则；截断只用 CSS，全文留在 DOM 里，要有键盘和触屏都够得着的展开办法，只有 `title` 不算。
   - 新开 §11「From approved design to code」：新设计的 UI 定稿之后、写代码之前，用 frontend-design skill 把 spec 过一遍，按它的意见改完 spec 再开工；只改已有界面的一两处不算新设计。
7. `AGENTS.md`「Frontend」：
   - 「The spec files」加一条：改 UI 风格自上而下，先改 `DESIGN.md`（字体、字重、字号先改 `FONTS.md`）再落到代码；mockup、设计稿、artifact 里的界面稿同样守 `DESIGN.md`，配方从 tokens 文件的现值抄，不凭眼睛凑近似值。
   - 新子节「Web platform」：
     - 浏览器最低版本就是 Tailwind 4 的（Safari 16.4 / Chrome 111 / Firefox 128）；高于它的特性只当渐进增强，不支持时退回一个不坏的行为，不带 polyfill；标 Limited 的默认不用。
     - 先减后加：平台做得到的不手写第二份；一项加法先说清用户得到什么，并落在一个共享出口（token、共享组件、composable）；一类部件一份实现。
     - 浮层只有一个关闭函数，Esc 与系统返回都调它，不自己碰 history；radio / tab / switch / menu 用现成组件或原生控件，不在 div 上挂 `role` 冒充；可交互元素不互相嵌套。
     - 文本框响应 Enter / Escape 时，先用 `e.isComposing || e.keyCode === 229` 排除输入法组字；藏起来的可交互面要卸载、`display: none` 或 `inert`。
     - 用户写的文字和 LLM 输出按纯文本进 DOM；要渲染富文本，就过一个关掉原始 HTML 的渲染器，并在 `v-html` 处注明喂给它的是什么。
     - 只在用户操作之后才用到的重依赖，在操作处 `import()`。
     - 视口高度用 `dvh`；脚本和手写 CSS 里的断点用 rem；手写的 hover / active / keyframes 用独立的 `translate` / `scale` / `rotate`；跟阅读方向走的间距用逻辑类，贴物理边的保持物理类。
     - 冷启动路径上的跨源主机给一条 `preconnect`；不整批预取路由代码；静态文件都有显式 `Cache-Control`，`immutable` 只配内容不会再变的文件名，规则的路径前缀不和页面路由重名。
     - 控件的 `touch-action: manipulation` 来自 base 层的规则，自己处理手势的元素显式声明。
   - 新子节「Accessibility」：
     - 文本控件都有可访问名，placeholder 不算；按用途声明 `autocomplete` 与 `enterkeyhint`；提交失败时把焦点移到第一个出错字段；校验文字在失焦或提交时出现，不在第一次击键时出现。
     - 换步骤时聚焦新步骤的标题，换路由时经共享的 announcer 念出页面标题，每个可路由的页面都设标题；不是页面语言的文字带 `lang`。
     - 选中、按下、当前、开关这些状态都带 ARIA 状态属性；只写在 `title` 里的话不算告诉了用户。
     - 需要权限的功能，权限被拒时有自己的提示，告诉用户去哪里放行。
8. 模板 README 的「依赖」加上 frontend-design skill（附上游链接与安装命令，ADOPT 照这一节询问安装）；文件表里 DESIGN、AGENTS 两行的说明跟着改。

## 非目标

- 产品专属的章节与取值：聊天选单、简洁模式、读档页、方案页、具体色值。
- Nuxt 专属的规则（`routeRules` 关 SSR、auth 播种竞态）：模板定的技术栈是 Vue 3.5，不绑 Nuxt。
- 后端与数据库规则（RLS、cookie 前缀、迁移）。
- 本轮没被选中的：「一个差异一个 token」、焦点环只有一条规则、选单按最长的文案出稿、与 modern-web-guidance 冲突时以本仓为准。
- 改 ADOPT：模板文件的装法不变。

## 约束

- 仓规：不出现产品名、私有仓名、内部 URL、本机绝对路径，commit message 也一样；push 前过 denylist。
- 模板文件只写英文（`LOCALE.md` §2）；README 以中文为源，英文、日文从中文译，德文从英文译，同一个 commit 里一起改（`LOCALE.md` §1）。只动模板自己的 README 时，根 README 只在模板一行的说明变了才跟着改。
- 模板里的空位写 `TODO:`；跨文件引用写 `FILE.md §N`；新章节取下一个空号，已有的号不改。`tests/templates/` 会检查。
- 一次只开一个 PR。每支 PR 都是：分支 → `tests/run-all.sh` → PR → codex review → 修 → squash merge。

## 做法

考虑过三种：

| 做法 | 取舍 |
|---|---|
| **两支 PR 串行，AGENTS 的规则全进「Frontend」节**（选定） | 每支的依据只来自一个来源，commit message 和 review 都更聚焦；AGENTS 每次会话多载入约 30 行 |
| 一支 PR，放法同上 | 流程快一轮；两个来源的依据混在一个 commit 里 |
| 两支 PR，AGENTS 的规则拆进按路径加载的 `.claude/rules/frontend.md` | 前端仓里几乎每次会话都会碰前端文件，省不了多少载入；ADOPT 要新增模板里 `paths:` 文件的装法，还要补测试 |

## 留给实现者

- 每条规则的英文措辞，以及放在各节里的哪个位置；与已有条目意思重叠的合并，不并列两条。
- §0 checklist 与各 review criteria 要不要为新规则加一行：机器或 review 能判的才加。
- 根 README 模板表里 frontend 那一行要不要改。
