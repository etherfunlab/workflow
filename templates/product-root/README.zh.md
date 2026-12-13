# product-root

出自心法：权威唯一。一个产品的几个仓共用的工程姿态只存一份，写在它们的上一层；一个仓自己的规则留在那个仓。

## 这是什么

一份装在「同一个产品的几个仓的上一层目录」的 CLAUDE.md 模板：KISS、一个事实一个权威源、调参降错不清零、删就删干净、先放再收，再加几处留给你填的空位：仓的边界、技术栈、禁用清单、上线方式。Claude Code 会把上层目录的 CLAUDE.md 自动载入到下面每个仓的会话里。

## 为什么

这几条姿态对产品里每个仓都一样，一仓抄一份，迟早有一份改漏。仓的边界也只有站在上一层才说得清：哪份数据归哪个仓、缺接口去哪个仓补。

## 装进你仓里的是什么

- `CLAUDE.md`，装到目标仓的上一层目录（不进仓里），空位写 `TODO:`，由你填。
- 公开仓另把 Engineering 一节并进仓里的 AGENTS.md：clone 下来的人没有你的上层目录。
- **仅 Claude Code** 会读上层目录。用别的 agent 的话，Engineering 一节并进各仓的 AGENTS.md。
- 跨产品的纪律（prod 数据、公开仓、PR 节奏）在 [dev-root](../dev-root/README.zh.md)，装在更上一层。

## 依赖

无。镜像历史可以拿 rules-files 模块的 `mirror-rules-backup.example.sh` 改一份。
