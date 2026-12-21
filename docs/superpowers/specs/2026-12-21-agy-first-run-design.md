# Claude Code 项目首次接入 agy：设计

## 意图

一个一直由 Claude Code 干活的仓，第一次用 Antigravity CLI（`agy`）打开时，有两类事没人替它做：

1. 文件布局。agy 只读 AGENTS.md 与 `.agents/`，仓里的规则、skills 多半还在 Claude Code 自己的位置。这部分 ADOPT 已经会做。
2. 模型档位。仓里的规则和 skills 按 Claude 的档位说话（「起一个 opus subagent」「用 haiku 跑」）。agy 起 subagent 的工具只给 `inherit`、`pro`、`flash`、`flash_lite` 四个值写了说明，具体型号要「用户明确要求」才用，于是它把 Claude 的档位一律换成 `pro` / `flash`，落不到指定的型号上。这部分仓里没有任何东西管。

本设计加一份交给 agy 执行的指令文件，把第一类事转交 ADOPT，自己解决第二类。

## 实测与出处

取数日 2026-12-21，agy CLI 1.6.1。

- `agy models` 列出四个 Gemini 家族与两个 Orchestrator：Neon（low / medium / high / xhigh）、Carbon（low / medium / high）、Helium（同 Neon）、Hydrogen（同 Neon）、Orchestrator (Neon)、Orchestrator (Carbon)。`--model` 的值形如 `gemini-4-carbon-high`、`gemini-4-neon-xhigh`、`gemini-helium-low`。
- `invoke_subagent` 的 `Model` 参数是枚举：`inherit`、`flash_lite`、`flash`、`pro`，以及上面每个型号的显示名（`Gemini Carbon (High)` 这种写法）。工具说明写明后者仅在用户明确要求时使用，默认 `inherit`。没有单独的 effort 参数，effort 编在型号名里。
- 手写的 `.agents/rules/*.md`，frontmatter `trigger: always_on`，在 `agy -p` 里不读文件即可见；AGENTS.md 同样可见，CLAUDE.md 不可见。
- 规则装进草稿仓后新开会话提问：opus subagent 答 `Gemini Neon (High)`，fable 加 max 答 `Gemini Carbon (High)`，haiku 与 sonnet 加 low 都答 `Gemini Helium (Low)`，不指名答 `inherit`；点名 `.claude/agents/` 里的 subagent 时先读定义再用 `self`，与内置类型 `research` 重名时读的仍是项目的定义，定义里没写 `model:` 时答 `inherit`；Helium 被拒时答 `inherit`，Neon 被拒时答 `Gemini Helium (High)`，opus 加 low 而 Neon 被拒时答 `Gemini Helium (Low)`，fable 加 max 而 Carbon 被拒时答 `Gemini Neon (XHigh)`；内联 skill 不另起 subagent。
- `.claude/agents/*.md` 的 subagent 定义 agy 看不到；它的 subagent 类型只有内置的 `self`、`research`、`image-generator`。
- Google 的选型文档：Carbon「long-horizon asynchronous work and deep verification」，默认 effort medium，是 Neon 在 high / xhigh 卡住时的升级去处；Neon「complex, interactive software engineering」，默认 high；Helium「intelligence with speed and efficiency for high-volume workloads」，默认 high；迁移表写明 `gemini-4-hydrogen` → `gemini-helium`，两者同价。

## 目标、非目标、反目标

- **目标**：把 `AGY.md` 交给 agy 之后，仓里出现一条只有 agy 载入的规则，让它把 Claude 的档位名换成指定的 Gemini 型号；布局按 ADOPT 装好；用户拿到一份「agy 在这个仓拿不到什么」的清单。
- **非目标**：不改 Claude Code 一侧的任何文件写法，`model: opus` 之类原样保留。不把 `.claude/agents/` 转成 agy 的格式。不映射到 agy 目录里的 Claude 型号（那是另一份配额，也不在 subagent 的枚举里）。不给人写一篇阅读用的正文。
- **反目标**：在 `AGY.md` 里重写 ADOPT 的布局步骤。两份布局逻辑迟早有一份改漏。

## 做法

考虑过三种：

| | 做法 | 取舍 |
|---|---|---|
| A | 新增根文件 `AGY.md`，布局转交 ADOPT，自己只写 ADOPT 没有的 | 布局逻辑只有一份；没装过 workflow 的仓要先过一遍 ADOPT 的提问 |
| B | `AGY.md` 自成一体，自己写全部步骤 | 不依赖 ADOPT；布局逻辑两份，要一起维护 |
| C | 不新增文件，对照表并进 ADOPT 的 Agents 一节 | 没有可以单独交给 agy 的入口；ADOPT 再变长 |

选 A：本仓的心法是权威唯一，布局已经有 ADOPT 这一个源。

## `AGY.md` 的内容

英文，agent 读，与 `ADOPT.md` 并列在仓根。四节：

1. **Layout。** 四种情况取第一个符合的：lock 里已有 `agy` 键 → 走 ADOPT.md §7，由它回到 Update 一节处理这个键；没有 CLAUDE.md 也没有 `.claude/`，lock 也没列 `claude-code` → 本文件不适用，直接走 ADOPT；有 lock 而无此键 → 按 ADOPT.md §7 更新，agents 名单里还没有 `antigravity` 就加上，规则文件即使没有别的改动也要先给用户看；没有 lock → 按 ADOPT.md §1–§6 当作已有项目接入，`claude-code` 与 `antigravity` 预先选上，仍要问有没有别的 agent，模块可以一个都不选。本节只写分流，不复述 ADOPT 的规则。
2. **Model tiers。** 一个代码块，内容就是要写进目标仓 `.agents/rules/model-tiers.md` 的全文（见下）。不论用户给规则选了哪种语言，这个文件一律按英文原文写入：只有 agy 读它，实测过的就是这套措辞。这个文件进 ADOPT §3 的改动清单，用户点头后才写。它没有「生成自某源文件」的那行注释，所以 `agents-sync.sh` 把它当手写规则，不碰。目标仓已有同名文件且内容不同时，列出差异，用户点头才替换。记在 lock 的 `modules.agy.files` 下；布局写出而不属于任何模块或模板的文件（例如为接收 CLAUDE.md 里的规则而新建的 AGENTS.md）记在同一个列表里。
3. **What Antigravity does not get。** 报告给用户、逐项点名目标仓里实际存在的东西：`.claude/settings.json` 里的 hooks 不执行；仓根以上的 CLAUDE.md 不读；`.claude/agents/*.md` 的 subagent 定义不在它的类型列表里，档位规则让它在规则或 skill 点名某个 subagent 时去读那份定义，prompt 与 `model:` 因此带得过去，`tools:` 列表不受约束。只报告，不转换。
4. **Update。** 更新只由 ADOPT.md §7 驱动，本节是它处理 `agy` 键时的子流程，不再转回 ADOPT，两个文件之间没有环。diff 与汇总：对 `AGY.md` 做 `<commit>..HEAD` 的 diff，规则块上游没变就不动目标仓的文件（用户自己的改动原样保留）。agents 变更：`antigravity` 离开名单时，提出删除规则文件与这个键，用户点头才删。询问与应用：讲清楚规则块改了什么，用户点头后按意思合并。lock：用户拒绝时给这个键记自己的 `commit`，应用后去掉。报告：装了 `agy` 的机器上执行 `agy models`，把目录里有而规则块没提到的 Gemini 家族、表里有而目录里已经没有的型号报给用户；没装就说明这一步跳过。

规则载入发生在会话开始时，执行 `AGY.md` 的那个会话自己验不了。报告末尾给用户一行可以直接跑的命令：新开一次 `agy -p`，问它「opus subagent 该填哪个 `Model` 值」，答 `Gemini Neon (High)` 即为载入。

## 写进目标仓的规则

`.agents/rules/model-tiers.md`，`trigger: always_on`，正文英文（agy 读）。要点：

- 本仓的规则与 skills 是按 Claude Code 写的。其中指名某个 Claude 档位时，视为用户对下表型号的明确要求：把 `Model` 列的值传给 `invoke_subagent`，不用 `pro`、`flash`、`flash_lite` 代替。

| Claude 档位 | `invoke_subagent` 的 `Model` | `--model` |
|---|---|---|
| Fable | `Gemini Carbon (Medium)` | `gemini-4-carbon-medium` |
| Opus | `Gemini Neon (High)` | `gemini-4-neon-high` |
| Sonnet | `Gemini Helium (High)` | `gemini-helium-high` |
| Haiku | `Gemini Helium (Low)` | `gemini-helium-low` |

- 同时指名了 effort 的，换成同名的那一级；`max` 换成 XHigh；Carbon 没有 XHigh，`xhigh` 与 `max` 都换成 High。
- 没指名档位或写 `inherit` 的，传 `inherit`。
- 档位是给主会话里的工作指名的（例如内联执行的 skill 写了 `model:`），换不了正在跑的会话的模型：照当前模型做下去，不为换模型另起 subagent。
- 型号不在 `Model` 列表里，或者 `invoke_subagent` 以套餐或组织策略为由拒绝：换成往下第一个属于别的家族的那一行，指名过 effort 的沿用那一级，没有这样的行就传 `inherit`，并告诉用户实际用的型号。
- 规则或 skill 点名某个 subagent 而 `.claude/agents/<name>.md` 存在时：读它，名字与 agy 自带的类型相同也一样。`model:` 给出档位，没写或写 `inherit` 就传 `inherit`；正文是那个 subagent 的工作依据，起一个 `self` subagent，把正文放在 prompt 开头。
- Hydrogen 是 Helium 的前代，同价，不选。Orchestrator 是 planner 加 executor 的组合，不对应任何单一档位，只在用户点名时用。

三处是我定的，可以改：

- **不带 effort 时取各家族的官方默认值**，所以 Fable 对 Carbon (Medium) 而不是 Carbon (High)。Carbon 在 High 上耗时约为 Neon 的两倍；要最强的那一档由指名 effort 的写法给出。
- **Haiku 对 Helium (Low)。** 枚举里的 `flash_lite` 可能更接近 Haiku 的定位，但它解析到哪个型号没有文档，不进表。
- **`--model` 一列留着**，给在命令行里起 agy 的人和脚本用（例如让 agy 审稿时指定型号）。

## 本仓其余改动

- `LOCALE.md` §2：英文专用文件的清单加上 `AGY.md`，并写明 `AGY.md` 的规则块是「安装时翻译」的例外。
- `AGENTS.md`「If a user handed you this repo」：加一句，用户要把 Antigravity 接进 Claude Code 项目时按 `AGY.md`。
- `ADOPT.md` §7：lock 里的 `agy` 键不是模块，diff 的路径是 `AGY.md`，各步对它做什么见 `AGY.md` 的 Update 一节；agents 名单变了之后，目标仓已有的项目级 skills 按新名单建链接并补写 `skills_scope`，需要规则副本或项目级 skills 链接而 lock 里没有 `agents` 模块的，补上。
- `ADOPT.md` §4：主规则文件定为 AGENTS.md 而它还不存在时，有内容要写才创建，不留空文件。
- `ADOPT.md` §4、§5：目标仓已有的项目级 skills 同样建链接，没有模块装 skill 时也建，并为此写 `skills_scope: project`。同步脚本只在这个键是 `project` 时维护链接；少了这一条，自带 `.claude/skills/` 而不选 skill 模块的仓，agy 一个 skill 都读不到。
- README 的 agent 表之后加一行入口和那句交给 agy 的话。先改中文，同一个 commit 里到英文、日文，德文由英文译。
- 测试：`tests/agy/run.sh`。`AGY.md` 里对 `ADOPT.md §N` 的引用要能解析到真实的节；代码块里的规则文件 frontmatter 是 `trigger: always_on`；表的四行与各条规则的关键措辞逐项钉住。

## 审稿

本仓关于 agy 的内容不走 codex。agy 以 `gemini-4-carbon-high` 审 diff，对照 `agy models` 与它自己的 `invoke_subagent` 枚举核表；print 模式下它一旦去跑 shell 命令整轮就没有产出，提示里要写明只读文件，并给足超时。两份文件之间的流程衔接另由 OpenRouter 上的 `google/gemini-4-neon` 审一次。
