# 一仓多 agent：ADOPT 支持 Antigravity、Grok、DeepSeek Harness：设计

## 意图

两个目的：

1. 团队在同一批仓上同时用 Claude Code 和 Antigravity CLI（`agy`）。现在的 ADOPT 只按「跑 ADOPT 的那一个 agent」安装，Claude Code 接入过的仓，agy 只读得到 AGENTS.md，按路径生效的规则和 skills 都拿不到。
2. 这个公开仓要让不用 Claude 的读者直接上手：拿 agy、Grok CLI（`grok`）或 DeepSeek Harness（`dsh`）跑 ADOPT，装出来的东西在各自的 harness 里就能用。

## 各 harness 读什么

官方文档与本机实测的结果，取数日 2026-12-14。实现时逐项对照官方文档再核一遍，表以核到的为准。

| id | 载入的规则文件 | 读仓根以上的目录 | 用户级规则文件 | 按路径生效的规则 | 项目 skills | 用户 skills | hooks |
|---|---|---|---|---|---|---|---|
| `claude-code` | `CLAUDE.md`（一行 `@AGENTS.md`） | 是 | `~/.claude/CLAUDE.md` | `.claude/rules/*.md`，frontmatter `paths:` 列表 | `.claude/skills/` | `~/.claude/skills/` | `.claude/settings.json` |
| `codex` | `AGENTS.md` | 否 | `~/.codex/AGENTS.md` | 无 | `.agents/skills/` | `~/.agents/skills/` | 无 |
| `antigravity` | `AGENTS.md`、`GEMINI.md`、`.agents/` | 否，到仓根为止 | `~/.gemini/AGENTS.md`、`~/.gemini/GEMINI.md` | `.agents/rules/*.md`，frontmatter `trigger: glob` 加 `globs: "a, b"`；`trigger: always_on` 为常驻 | `.agents/skills/` | `~/.gemini/config/skills/` | `.agents/hooks.json`，格式未核 |
| `grok` | `AGENTS.md` 与 `CLAUDE.md` 都读，另读 `.grok/rules/*.md` | 否，仓根往下 | `~/.grok/` 下的全局规则；本机实测还读 `~/.claude/CLAUDE.md` | 无。`.claude/rules/*.md` 会读，但 frontmatter 被去掉，每次会话全部载入 | `.grok/skills/`；也读 Claude Code 的 skills，项目级目录未核 | `~/.grok/skills/`、`~/.agents/skills/`、`~/.claude/skills/` | `.grok/hooks/*.json`；`.claude/settings.json` 里的 hook 也会跑，项目 hook 要先 trust |
| `deepseek-harness` | `AGENTS.md`、`CLAUDE.md`（内容相同只渲染一次） | 否，`.git` 所在目录往下 | `~/.dsh/AGENTS.md`、`~/.agents/AGENTS.md` | 无 | `.dsh/skills/`、`.agents/skills/` | `~/.dsh/skills/`、`~/.agents/skills/` | 只有实验性的 Claude hook 桥接，需手动挂载，按「无」处理 |

表里没有的 agent 一律按 `codex` 那一行处理（只认 AGENTS.md 与 `.agents/skills/`），lock 里记它自报的名字。

三个推论：

- 五家都读 `AGENTS.md`（Claude Code 经 `@AGENTS.md`）。通用规则只写一份，不生成 `GEMINI.md`。
- 只有 Claude Code 读仓根以上的目录。`product-root`、`dev-root` 对其余四家无效。
- 只有 Claude Code 与 agy 能让一条规则只在碰到某些路径时载入，两家格式不同。

## 目标

两支 PR，串行：前一支 merge 之后再开后一支。

**PR1：ADOPT 按所选 agent 的并集安装**

1. `ADOPT.md` 新开一节 `## Agents`，放上面那张表（英文），后文各步骤按表行事。
2. 第 2 节第一个问题改成「哪些 agent 会在这个仓干活」，多选，默认勾上跑 ADOPT 的自己。问完再去读所选 agent 在本机存在的用户级规则文件（第 1 节第 4 步挪到这里）。
3. 规则的去处：
   - 不带 `paths:` 的规则：并进主规则文件。所选 agent 里有不读 `CLAUDE.md` 的（`codex`、`antigravity`，以及表外的 agent），主规则文件一定是 AGENTS.md：目标仓只有 CLAUDE.md 时新建 AGENTS.md，并在 CLAUDE.md 里加一行 `@AGENTS.md`。用户自己写在 CLAUDE.md 里的规则不动，变更清单里说明这些 agent 读不到它们，并问要不要挪进 AGENTS.md。其余情况照旧。
   - 带 `paths:` 的规则：所选 agent 全都有「按路径生效」的去处时，每个去处各写一份（`claude-code` 写 `.claude/rules/<module>.md`，`antigravity` 写 `.agents/rules/<module>.md`）；`grok` 在同时选了 `claude-code` 时算有去处（它读 `.claude/rules/`，常驻）。只要有一个所选 agent 没有去处，就只在 AGENTS.md 写一节 `## When editing <paths>`，不写规则文件：所有 agent 都读 AGENTS.md，再写一份规则文件会让同一条规则载入两次。
   - 分 `## Claude Code` / `## Other agents` 两节的规则文件（现在只有 memory）：所选 agent 落在哪一侧就留哪一节；两侧都有时两节都留，标题降为 `###`。memory 的 `Other agents` 一节增补一句：仓里同时有 Claude Code 时，`.memory/` 是它的只读镜像，其他 agent 只读不写，要留下的事实按 carriers 的规矩写进规则文件或文档。
4. skills 的去处（项目级）：只选了一个 agent 时装进它自己的目录，与现在一样，不建链接。选了多个且目录不同时，只存一份真目录，其余目录是指向它的相对符号链接：新装时真目录是 `.agents/skills/`；仓里已有 `.claude/skills/` 真目录的，它继续当真目录，`.agents/skills` 链过去。两处都已是真目录时，ADOPT 问用户要不要把一处的内容挪进另一处再建链接；用户不要、或两处有同名 skill 时，这次的 skill 只装进跑 ADOPT 的那个 agent 的目录，报告里点名哪些 agent 没拿到。`grok` 是否需要 `.grok/skills` 链接，取决于它读不读项目级 `.claude/skills/`，实现时在一个已 trust 的临时仓里用 `grok inspect` 核实后定。
5. skills 的去处（用户级）：真目录放 `~/.agents/skills/<name>/`，其余所选 agent 的用户目录里按 skill 逐个建链接（用户目录里有别的 skill，不整目录链接）。只选了 `claude-code` 时照旧装进 `~/.claude/skills/`。
6. 上层模板：把现有「another agent」的分支改成「所选 agent 里有不读仓根以上目录的」。此时 `product-root` 的 Engineering 一节、以及用户要的 `dev-root` 条目，并进仓内主规则文件；选了 `claude-code` 时上层文件照写。这样 Claude Code 会把这几条载入两次，属于接受的重复，与公开仓现有的做法相同；仓内那份由 ADOPT 更新时与上游同步，不另加同步机制。
7. hooks 仍然只给 Claude Code，`[CC]` 标记收窄为「所选 agent 里有 `claude-code` 才做」。注册进 `.claude/settings.json` 的命令在 Grok 下也会被执行：实现时核实 Grok 是否设置 `CLAUDE_PROJECT_DIR`；没设就把注册的命令改成该变量为空时直接退出 0 的写法。
8. rules-files 模块的规则跟着改：第 3 条「按路径生效的规则」的去处写成按 agent 分（Claude Code：`.claude/rules/` 加 `paths:`；Antigravity：`.agents/rules/` 加 `trigger: glob`；两者都没有的写进 AGENTS.md 的一节），并加一句「有生成副本时只改源文件」；它自己的 `paths:` 加上 `.agents/rules/**`。模块两份 README 同步。
9. `.workflow.lock`：`"agent": "claude-code"` 改成 `"agents": ["claude-code", "antigravity"]`。`check_lock.py` 两种写法都认；更新时把旧写法改写成列表。生成出来的副本与链接照常记进各模块的 `files`。
10. 第 7 节（更新）加一步：问 agent 名单有没有变。加了 agent，就按第 3、4 条给已装模块补它的去处，变更清单里写明（例如加 `codex` 会把规则文件收回 AGENTS.md 的一节；lock 里记在 `CLAUDE.md#...` 的各节在加入不读 CLAUDE.md 的 agent 时挪到 AGENTS.md）；减了 agent，它专属的文件经用户同意后删除。
11. 四语 README：「works with」徽章加 Antigravity、Grok、DeepSeek Harness；「只有 Claude Code 才有的部分」那句改写；加一张给人看的对照表（哪个 agent 拿到什么），其中 Antigravity 与 DeepSeek Harness 标注「按官方文档实现，未在真机验证」，验证过的 harness 去掉标注。中文先改，英、日从中文译，德从英文译。
12. 测试：`tests/adopt/` 补 `agents` 列表、旧 `agent` 写法、非法值三类用例。

**PR2：`agents` 模块，同步各 agent 的规则副本**

13. 新模块 `modules/agents/`，出自心法「权威唯一」。它只在「同一条规则存在两种格式的副本」或「skills 有链接」时有事可做；ADOPT 在所选 agent 满足这个条件时自动带上它，并说明。
14. 同步脚本 `agents-sync.sh`，读 `.workflow.lock` 的 `agents`：
    - 名单里同时有 `claude-code` 与 `antigravity`：以 `.claude/rules/*.md` 为源，生成同名的 `.agents/rules/*.md`。frontmatter 换算：`paths:` 列表变成 `trigger: glob` 加 `globs: "a, b"`；没有 `paths:` 的变成 `trigger: always_on`；`description` 取正文第一个 `#` 标题。正文原样。frontmatter 之后插一行注释，写明源文件与「改源文件，不改本文件」。
    - 源文件删了，带这行注释的生成文件跟着删；不带注释的文件是用户自己写的，不动。
    - 按第 4 条补齐缺失的 skills 链接；链接指错地方、或两处都是真目录时报告，不改。
    - 没有可同步的东西时零输出、退出 0。重复执行结果不变。
15. 两个触发点，做法与 memory 模块一致：
    - **改规则时**：可选的 Claude Code hook，`PostToolUse`，matcher `Write|Edit`。被写入的文件不在 `.claude/rules/`、skills 目录、`.workflow.lock` 之内就立即退出。
    - **push 前**：`agents-pre-push.sh`，由 `.githooks/pre-push` 调用。同步后有文件变化就提交（`chore: sync agent rule files`）并中止这一次 push，提示重推。不依赖 Claude Code，agy 或人改了规则也会在这里被同步。
16. `module.json`：`requires` 为 `jq`、`perl`；`hooks` 一项（可选）；`git_hooks` 三个脚本，其中 `pre-push` 的并入方式照 ADOPT 现有规则。
17. 模块 `README.zh.md` / `README.en.md`；四语根 README 的模块表加一行。
18. 测试 `tests/agents/run.sh`：frontmatter 换算（有 `paths:`、无 `paths:`、多个 glob）、源删除后的清理、不动用户自写文件、链接补齐与指错报告、幂等、名单里只有一个 agent 时无动作、pre-push 提交并中止一次。

## 非目标

- 不生成 `GEMINI.md`。目标仓已有的 `GEMINI.md` 当作既有规则文件读，不改。
- 不给 agy、Grok、dsh 写它们各自格式的 hook。
- `setup/macos/install.sh` 不加装 agy 与 dsh。
- 不同步用户级规则文件（`~/.claude/CLAUDE.md` 与 `~/.gemini/AGENTS.md` 等）。
- 不支持 Windows 上的符号链接。
- 不把 Claude Code 专属的模块（checkup、memory 的自动镜像）移植给其他 harness。

## 反目标

- 同一条规则出现两份都要手改的副本。
- hook 改写人会直接编辑的文件（AGENTS.md、`.claude/rules/` 下的源文件）。
- 每条 prompt 都多跑一次脚本。
- 同一个 agent 把同一条规则载入两次。唯一的例外是上层模板并进仓内的那一节：公开仓，以及所选 agent 里有不读仓根以上目录的仓。

## 约束

- 仓规：agent 读的文件只有英文版；README 中文为源；不出现产品名、私仓名、本机路径；提交前跑 `tests/run-all.sh`；一次只开一支 PR。
- 本机没有 `agy` 与 `dsh`，只有 `grok`。合并不等真机验证：PR1 的正文附一份验证清单交给团队，README 里的标注在验证后去掉。agy 侧读代码判不了的三件事：`trigger: glob` 的规则是否按预期载入、`paths:` 与 `globs` 的 glob 语法是否等价（现有模块只用到 `**/*.md`、`**/CLAUDE.md`、`**/AGENTS.md`、`.claude/rules/**`）、指向 `.claude/skills` 的 `.agents/skills` 链接能否被发现。第三件不成立时，已有 `.claude/skills/` 的仓改成 `.agents/skills/` 当真目录、`.claude/skills` 链过去。dsh 的全部行为同样未验。
- Grok 的项目级行为要在已 trust 的仓里才看得到，核实用临时仓，不改用户已有仓的 trust 状态。

## 做法

**安装方式**（已选第一种）

1. 一仓多 agent：能力表加「哪些 agent 在这个仓干活」，按并集安装。解决团队混用。代价是 ADOPT 变长，按路径的规则有两种格式的副本。
2. 只加三行，一仓一个 agent：改动最小，团队混用没解决。
3. 只装公分母：非 Claude 的 agent 只用 AGENTS.md 加 `.agents/skills/`，agy 的按路径规则用不上。

**副本怎么保持一致**（已选第一种）

1. 脚本从 `.claude/rules/` 生成 `.agents/rules/`，由 hook 触发。源只有一处，副本不手改。
2. agy 的规则文件用 `@[label](path)` 把 Claude 的规则文件内联进来。不用脚本，但会把 Claude 的 frontmatter 一并内联，路径解析规则也没在真机上验过。
3. 两份都手写，ADOPT 更新时一起改。迟早有一份改漏。

**同步何时触发**（已选第一种）

1. 改规则时（PostToolUse）加 push 前兜底。与 memory 模块同构。
2. 只在 push 前：本机上的 agy 在 push 之前读到旧副本。
3. 每条 prompt 前：只有 Claude Code 触发，每条消息多一次执行。
4. 每次开会话时：会话中途改的规则到下次才同步。

## 留给实现者

- 能力表各格对照官方文档复核，尤其标了「未核」的两格。
- 第 4 条里 Grok 是否要 `.grok/skills` 链接；第 7 条里 `CLAUDE_PROJECT_DIR` 的处理。
- `tests/adopt/check_adopt.py` 里 `existing` fixture 的断言随第 3 条调整。
- `agents-sync.sh` 的实现语言（bash 加 perl，与仓里其他脚本一致）与注释行的确切措辞。
- 给人看的对照表列哪几列。
