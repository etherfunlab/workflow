# agents

出自心法：权威唯一。同一条规则在几种 agent 的目录里各有一份时，源只有一处，其余由脚本生成。

## 这是什么

一个仓同时给几种 agent 用的时候，有两样东西会出现第二份：按路径生效的规则（Claude Code 读 `.claude/rules/`，Antigravity 读 `.agents/rules/`，frontmatter 写法不同），和 skills 目录（`.claude/skills/` 与 `.agents/skills/`）。这个模块用一个脚本让第二份跟着第一份走，在 Claude Code 改规则时和每次 push 前各执行一次。

只用一种 agent 的仓不需要它。ADOPT 在安装时写出了生成副本或 skills 链接，才会带上这个模块。

## 为什么

两份都靠手改，迟早有一份改漏：一个 agent 守着新规则，另一个还在按旧的做，而且没有人会发现。源只留一处、副本交给脚本，改规则的人只需要记得改一个文件。

## 它做什么，不做什么

- **规则副本。** `.workflow.lock` 的 `agents` 里同时有 `claude-code` 和 `antigravity` 时，`.claude/rules/` 下每个 `.md` 在 `.agents/rules/` 生成一份同名文件：有 `paths:` 的变成 `trigger: model_decision`，`description` 是正文的第一个标题加上「适用于哪些路径」；没有 `paths:` 的变成 `trigger: always_on`；正文原样。Antigravity 平时只看到这一行描述，处理到对应的文件时自己打开规则。不用 `trigger: glob`，是因为 Antigravity CLI 实测不会载入这种规则。Antigravity 只读一层目录，所以子目录里的规则拍平：`frontend/react.md` 的副本是 `frontend-react.md`。副本开头有一行注释，写明源文件。
- **源文件删了，副本跟着删。** 只删注释里写的源文件就是它自己那一份的文件。源文件的 `paths:` 改成读不出来的写法时，旧副本同样删掉，免得旧规则继续生效。
- **skills 链接。** skills 装在项目级、所用的 agent 读的目录又不一样时，真目录只有一个，另一个目录是指向它的相对符号链接。缺了就补上。
- **不动你自己写的东西。** `.agents/rules/` 里没有那行注释的文件是你自己的规则，同名也不覆盖，只提示一行。两个 skills 目录都是真目录、或链接指向别处时，同样只提示。`paths:` 读不出来的规则不生成副本并提示：丢了范围照样生成，它会在每次会话里都载入。
- **push 前的那次提交只带生成的副本和链接。** 你暂存的其他文件、手写规则、skills 目录里没提交的改动都不会被带上。源文件有未提交改动时，它的副本等源文件提交之后再提交；skills 链接同样等真目录提交之后再提交。提交后这次 push 会停下，再推一次即可。
- **不支持 Windows 上的符号链接。**

## 装进你仓里的是什么

- `.githooks/` 下的 `agents-lib.sh`、`agents-sync.sh`、`agents-pre-push.sh` 和 `pre-push`。你没有 pre-push hook 且 `core.hooksPath` 未设置时，ADOPT 把它设为 `.githooks`；已有 pre-push hook 的，ADOPT 在里面加一行调用。
- 可选（仅 Claude Code）：`.githooks/agents-sync-hook.sh`，注册为 `.claude/settings.json` 里的 PostToolUse hook，排在你已有的 hook 之后。写入 `.claude/rules/`、skills 目录或 `.workflow.lock` 时才执行同步，其余写入立即返回。同步有没处理的东西（同名的手写文件、读不出来的 `paths:`）时，原因会交回给刚改完文件的 Claude Code。

## 依赖

`jq`、`perl`、`git`。没有 `jq` 时脚本什么都不做，也不拦 push。
