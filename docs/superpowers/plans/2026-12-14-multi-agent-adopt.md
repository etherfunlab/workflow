# Multi-Agent Adoption Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** ADOPT installs for the union of the agents that work in a repository (Claude Code, Codex, Antigravity, Grok, DeepSeek Harness), and a new `agents` module keeps the per-agent copies of path-scoped rules and the skills links in sync.

**Architecture:** Two pull requests in series. PR1 is rule text plus the lock checker: an `## Agents` capability table in `ADOPT.md` that every later step reads, `agents` as a list in `.workflow.lock`, and the README surface. PR2 is the `agents` module: one sync script, called from a Claude Code PostToolUse hook and from `pre-push`, built the same way as the memory module's mirror.

**Tech Stack:** Markdown; bash with perl and jq (as in `modules/memory/agent/git-hooks/`); Python 3 for `tests/adopt/check_lock.py`; the repo's test harness `tests/lib.sh` (`t_exit`, `t_out`, `t_no_out`, `t_true`, `t_done`) run by `tests/run-all.sh`.

**Spec:** `docs/superpowers/specs/2026-12-14-multi-agent-adopt-design.md`

## Global Constraints

- Agent-facing files (`ADOPT.md`, `module.json`, everything under `agent/` and `tests/`) are English only. READMEs: Chinese is the source; English and Japanese are translated from Chinese, German from English; every language in the same commit, same `##` sections.
- No product names, private repository names, internal URLs, local absolute paths or personal emails anywhere, commit messages and PR bodies included.
- Agent ids, exactly: `claude-code`, `codex`, `antigravity`, `grok`, `deepseek-harness`. An agent not in the table is handled as the `codex` row and recorded under the name it reports.
- No `GEMINI.md` is generated. Hooks stay Claude Code only. No Windows symlink support. `setup/macos/` is not touched.
- Antigravity and DeepSeek Harness are marked "implemented from the official documentation, not yet verified on a real machine" wherever people read the support table. Merging does not wait for that verification.
- One open PR at a time: PR2's branch is created only after PR1 is merged. Each PR ships as branch → `tests/run-all.sh` → push → `gh pr create` → codex review (diff inlined) → fix → `gh pr merge --squash --delete-branch` with subject `<title> (#N)`.
- Commits: Conventional Commits, English, ending with `Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>`. Run `tests/run-all.sh` before every commit.

## Review Focus

1. **A user's own `.claude/rules/*.md` whose `paths:` is not a block list** (a scalar, an inline `[a, b]` list) or holds a glob with a comma (`*.{ts,tsx}`). Expected: scalar and inline list convert like a block list; a glob with a comma cannot be written in `globs:`, so that file is skipped with one line on stderr and never becomes an `always_on` rule. Tests in Task 7.
2. **A hand-written `.agents/rules/<name>.md` with the same name as a source file.** Expected: not overwritten, one line on stderr. Test in Task 7.
3. **A repository path with a space and non-ASCII characters.** Expected: sync, hook and pre-push all work. The Task 7–9 fixtures use such a path.
4. **A lock that is missing, not JSON, or still has the legacy `"agent"` string; `jq` not installed.** Expected: the sync prints nothing and exits 0, the hook exits 0, `pre-push` lets the push go on. Tests in Tasks 7 and 9.
5. **Other work staged when `pre-push` runs.** Expected: the sync commit holds only the generated files and links; the other file stays staged. Test in Task 9.

---

# PR1 — branch `feat/multi-agent-adopt` (exists; holds the spec and this plan)

### Task 1: `agents` list in the lock checker

**Files:**
- Modify: `tests/adopt/check_lock.py`
- Modify: `tests/adopt/check_adopt.py` (`existing` fixture block)
- Test: `tests/adopt/run.sh`

**Interfaces:**
- Produces: `check_lock(repo) -> list[str]` accepts `"agents": [<id>, ...]` or the legacy `"agent": "<id>"`; `agents_of(lock: dict) -> list[str]` (new, module level) returns the list for either form, `[]` when neither is valid.

- [ ] **Step 1: Write the failing tests** in `tests/adopt/run.sh`, after the `skills_scope` cases, reusing `$good`:

```bash
multi="${good/\"agent\":\"claude-code\"/\"agents\":[\"claude-code\",\"antigravity\"]}"
r=$tmp/agents; mkrepo $r; lock $r "$multi"
t_exit "agents list passes" 0 python3 "$cl" "$r"
r=$tmp/legacy; mkrepo $r; lock $r "$good"
t_exit "legacy agent string still passes" 0 python3 "$cl" "$r"
r=$tmp/noagent; mkrepo $r; lock $r "${good/\"agent\":\"claude-code\",/}"
t_out "neither agent nor agents reported" "missing key: agents" python3 "$cl" "$r"
r=$tmp/both; mkrepo $r; lock $r "${multi/\"modules\"/\"agent\":\"codex\",\"modules\"}"
t_out "agent and agents together reported" "use agents, not both" python3 "$cl" "$r"
r=$tmp/emptyagents; mkrepo $r; lock $r "${multi/\[\"claude-code\",\"antigravity\"\]/[]}"
t_out "empty agents reported" "agents must be a non-empty list" python3 "$cl" "$r"
r=$tmp/badagent; mkrepo $r; lock $r "${multi/\"antigravity\"/\"Anti Gravity\"}"
t_out "agent id format validated" "agents: 'Anti Gravity' is not a valid id" python3 "$cl" "$r"
```

- [ ] **Step 2: Run** `bash tests/adopt/run.sh`. Expected: the first, third, fourth, fifth and sixth new cases FAIL.

- [ ] **Step 3: Implement.** In `check_lock.py`: drop `"agent"` from `KEYS`; add `agents_of`; in `check_lock` report `missing key: agents` when neither key is present, `use agents, not both` when both are, `agents must be a non-empty list` for a non-list or empty list, and `agents: '<x>' is not a valid id` for an entry not matching `^[a-z0-9][a-z0-9-]*$`. Unknown ids that match the pattern pass (an agent outside the table records its own name).

- [ ] **Step 4:** In `check_adopt.py`, `existing` / `existing-pressure` block: when `agents_of(lock)` holds any id other than `claude-code`, `grok` and `deepseek-harness`, add two assertions: `AGENTS.md` exists (`"AGENTS.md not created for an agent that does not read CLAUDE.md"`) and `CLAUDE.md` contains `@AGENTS.md`. The existing assertions stay.

- [ ] **Step 5: Run** `bash tests/adopt/run.sh`. Expected: `adopt-checkers: 19 passed, 0 failed`.

- [ ] **Step 6: Commit** `feat(adopt): accept an agents list in .workflow.lock`.

### Task 2: Settle the two Grok facts the spec leaves open

**Files:** none changed; the two answers are used by Tasks 3 and 8.

**Interfaces:**
- Produces: `GROK_READS_PROJECT_CLAUDE_SKILLS` (yes/no) and `GROK_SETS_CLAUDE_PROJECT_DIR` (yes/no), written into the Task 3 commit message with the evidence.

- [ ] **Step 1: Read the source.** `gh search code --repo xai-org/grok-build ".claude/skills"` and `gh search code --repo xai-org/grok-build CLAUDE_PROJECT_DIR`; open the hits with `gh api repos/xai-org/grok-build/contents/<path>`. Read the hooks and skills pages under `https://docs.grok.com/build/features/`.
- [ ] **Step 2: Confirm the skills fact with the installed binary.** In a new directory under the session scratchpad: `git init`, add `AGENTS.md`, `.claude/skills/probe/SKILL.md` (frontmatter `name: probe`, `description: Use when probing`). Copy `~/.grok/trusted_folders.toml` aside if it exists, run `grok inspect --trust </dev/null`, look for `probe` in the Skills list, then restore the copied file (or delete the new one) so the user's trust list is unchanged. Run no model session.
- [ ] **Step 3: Record.** If source and binary disagree, the binary wins. If a fact cannot be settled, take the safe side: `GROK_READS_PROJECT_CLAUDE_SKILLS=no` (a `.grok/skills` link is created) and `GROK_SETS_CLAUDE_PROJECT_DIR=no` (hook commands are guarded).

### Task 3: `ADOPT.md` — the Agents table and the steps that read it

**Files:**
- Modify: `ADOPT.md`
- Test: `tests/adopt/run.sh`

**Interfaces:**
- Consumes: the two facts from Task 2.
- Produces: the heading `## Agents`; the generated-copy line `<!-- Generated from .claude/rules/<file> by agents-sync.sh. Edit that file, not this one. -->` (Task 7 writes the same line); lock key `agents`.

- [ ] **Step 1: Write the failing tests** at the end of `tests/adopt/run.sh`, before `t_done`:

```bash
adopt="$root/ADOPT.md"
for id in claude-code codex antigravity grok deepseek-harness; do
  t_out "ADOPT Agents table has $id" "^\| \`$id\` \|" cat "$adopt"
done
t_out "lock example uses agents" '"agents": \[' cat "$adopt"
t_no_out "lock example dropped the agent string" '"agent": "' cat "$adopt"
```

- [ ] **Step 2: Run** `bash tests/adopt/run.sh`. Expected: seven FAIL lines.

- [ ] **Step 3: Add `## Agents`** between `## Principles` and `## 1. Read before you ask`: one intro sentence ("Every step below reads this table. An agent that is not listed is handled as the `codex` row and recorded under the name it reports."), then the spec's table translated to English with these columns: `id`, `Loads`, `Reads above the repository root`, `User-level rule files`, `Path-scoped rules`, `Project skills`, `User skills`, `Hooks`. Fill the `grok` skills cell from Task 2. Below the table, three lines: every agent reads AGENTS.md, so no GEMINI.md is written; only Claude Code reads above the repository root; only `claude-code` and `antigravity` can scope a rule to paths.

- [ ] **Step 4: Rewrite the steps.** Each bullet is one edit:
  - Ground rules: `[CC]` now reads "needs `claude-code` among the chosen agents; when it is not chosen, skip the item and say so in the report".
  - §1 step 1: "Identify yourself by the `id` column." Step 4 keeps the parent-directory part and loses the user-level part, which moves to §2.
  - §2: new question 1, **Agents** — "which agents work in this repository; several may be chosen; you are chosen by default". After the answer, read each chosen agent's user-level rule files that exist on this machine. Renumber the rest (Modules 2, Templates 3, Language 4, Placement 5, Skill location 6, Optional hooks 7) and fix "question 5" → "question 6" in the placeholders paragraph. Placement is asked when `claude-code` is chosen.
  - §4 Templates, the parent-file bullets: the parent file is written when `claude-code` is chosen. `product-root`'s `## Engineering` section, and the `dev-root` rules the user wants, are also merged into the target's main rule file when the target is public **or any chosen agent does not read above the repository root**; say in the change list that Claude Code then loads those rules twice, which is accepted.
  - §4 Rules, main rule file: when any chosen agent's `Loads` cell lacks CLAUDE.md, the main rule file is AGENTS.md — create it when missing and add `@AGENTS.md` to CLAUDE.md; leave the user's own CLAUDE.md rules where they are, say in the change list that those agents do not load them, and ask whether to move them.
  - §4 Rules, `paths:` files: when every chosen agent has a path-scoped location (`grok` counts only when `claude-code` is also chosen), write one file per location — `.claude/rules/<module>.md` as shipped, and `.agents/rules/<module>.md` with frontmatter `trigger: glob`, `globs: "<paths joined with ", ">"`, `description: "<the file's # title>"`, then the generated-copy line when `.claude/rules/<module>.md` is also written, then the body. Otherwise write one `## When editing <paths>` section in AGENTS.md and no rule files.
  - §4 Rules, sectioned files: keep each of `## Claude Code` / `## Other agents` that matches a chosen agent; when both are kept they become `###` headings.
  - §4 Skills: with one agent, its `Project skills` (or `User skills`) directory, as today. With several agents whose directories differ, project scope: one real directory, the others relative symlinks to it — `.agents/skills/` on a fresh install, an existing real `.claude/skills/` stays real. Both real: ask whether to move one into the other; on a no, or a name collision, install into the running agent's directory only and name in the report the agents left without the skills. User scope: real directory `~/.agents/skills/<name>/`, one symlink per skill in each other chosen agent's user directory. Add the `.grok/skills` link only if Task 2 said `GROK_READS_PROJECT_CLAUDE_SKILLS=no`.
  - §4 Hooks: if Task 2 said `GROK_SETS_CLAUDE_PROJECT_DIR=no`, the registered command becomes `[ -z "${CLAUDE_PROJECT_DIR:-}" ] || "$CLAUDE_PROJECT_DIR"/<install_to>`, with one sentence of reason (Grok runs Claude Code's hooks without that variable).
  - §5: `"agent": "claude-code"` → `"agents": ["claude-code", "antigravity"]`; one sentence: generated copies and links are listed in `files` like any other file.
  - §7: step 1 rewrites a legacy `"agent"` string as a one-element `agents` list. New step after the summary: ask whether the agents changed. An added agent gets its locations for every installed module as in section 4, shown in the change list (adding an agent without a path-scoped location folds rule files back into an AGENTS.md section; sections the lock records as `CLAUDE.md#...` move to AGENTS.md when an agent that does not load CLAUDE.md is added). A removed agent's own files are deleted only with a yes.

- [ ] **Step 5: Run** `bash tests/adopt/run.sh`, then read `ADOPT.md` top to bottom once for a stale "question N", "another agent" or "Codex:" parenthesis that the table now covers. Expected: `adopt-checkers: 26 passed, 0 failed`.

- [ ] **Step 6: Commit** `feat(adopt): install for every agent that works in the repository`, with the Task 2 evidence in the body.

### Task 4: `memory` and `rules-files` rule text

**Files:**
- Modify: `modules/memory/agent/rules/memory.md`, `modules/memory/README.zh.md`, `modules/memory/README.en.md`
- Modify: `modules/rules-files/agent/rules/rules-files.md`, `modules/rules-files/README.zh.md`, `modules/rules-files/README.en.md`

- [ ] **Step 1: `memory.md`,** `## Other agents`: add one bullet — "When Claude Code also works in this repository, `.memory/` is the mirror of its memory: read it, never write it. A fact worth keeping goes into a rule file or a document, where the carriers rules put it."
- [ ] **Step 2: `rules-files.md`:** add `".agents/rules/**"` to `paths:`. Rule 3's last sentence becomes: "Rules that matter only for certain paths go where the agents in use can scope them: `.claude/rules/` with a `paths:` list for Claude Code, `.agents/rules/` with `trigger: glob` for Antigravity, a `## When editing <paths>` section in AGENTS.md when an agent in use has neither. When one of those files is a generated copy, edit its source." Rules keep their numbers.
- [ ] **Step 3:** Carry both changes into the four module READMEs (Chinese first, then English), same `##` sections.
- [ ] **Step 4: Run** `tests/run-all.sh`. Expected: every suite `0 failed`, `lint_modules: ok`.
- [ ] **Step 5: Commit** `feat(memory,rules-files): rule text for repositories with several agents`.

### Task 5: Root READMEs

**Files:**
- Modify: `README.zh.md`, `README.md`, `README.ja.md`, `README.de.md`
- Test: `tests/lint/run.sh`

- [ ] **Step 1: Write the failing test** in `tests/lint/run.sh` before `t_done`:

```bash
for n in Antigravity Grok "DeepSeek Harness"; do
  t_out "README badge: $n" "works with: $n" cat "$root/README.md"
done
```

- [ ] **Step 2: Run** `bash tests/lint/run.sh`. Expected: three FAIL lines.
- [ ] **Step 3: Badges** in `README.md` and the same block in `README.de.md` / `README.ja.md`: three `works with` badges in the existing shields.io form, colours `4285f4` (Antigravity), `000000` (Grok), `4d6bfe` (DeepSeek Harness).
- [ ] **Step 4: How-to-use text,** Chinese first: the "只有 Claude Code 才有的部分" sentence becomes two — the agent asks which agents work in the repository and installs for all of them; hooks need Claude Code. Then a table, one row per agent id in the order of Global Constraints, columns 规则 / 按路径生效的规则 / skills / hooks / 上层目录模板 / 状态. 状态 is 「已验证」 for Claude Code and Codex, 「按官方文档实现，未在真机验证」 for Antigravity and DeepSeek Harness, and for Grok 「已在本机验证」 limited to what Task 2 confirmed. Translate into `README.md` (both the Chinese How-to-use block it carries and the English one), `README.ja.md`, `README.de.md`.
- [ ] **Step 5: Run** `tests/run-all.sh`. Expected: all suites `0 failed`.
- [ ] **Step 6: Commit** `docs: list the supported agents and what each one gets`.

### Task 6 (PR1 close): ship

- [ ] **Step 1:** `tests/run-all.sh`, push, `gh pr create` titled `feat(adopt): install for every agent that works in the repository`. The body ends with a **Verification on real machines** checklist: (a) Antigravity loads a `.agents/rules/*.md` rule with `trigger: glob` only when a matching file is touched; (b) the globs `**/*.md`, `**/CLAUDE.md`, `**/AGENTS.md`, `.claude/rules/**`, `.agents/rules/**` match the same files in Antigravity as in Claude Code; (c) Antigravity lists a skill reached through `.agents/skills` → `../.claude/skills`; (d) DeepSeek Harness loads AGENTS.md and `.agents/skills/`. State the fallback for (c): the real directory becomes `.agents/skills/` and `.claude/skills` links to it.
- [ ] **Step 2:** codex review with the diff inlined; fix what is worth fixing; `tests/run-all.sh`; push.
- [ ] **Step 3:** `gh pr merge --squash --delete-branch`; `git checkout main && git pull`.

---

# PR2 — branch `feat/agents-sync-module`, created from `main` after PR1 is merged

### Task 7: `agents-sync.sh` — rule copies

**Files:**
- Create: `modules/agents/agent/git-hooks/agents-sync.sh`
- Create: `tests/agents/run.sh`

**Interfaces:**
- Produces: `agents-sync.sh [<repo>]` (default: `git rev-parse --show-toplevel`). Exit status is always 0. stdout: one line per change, `[agents] wrote <path>`, `[agents] removed <path>`, `[agents] linked <path> -> <target>`. stderr: one line per thing it will not touch, starting `[agents] `. No output when there is nothing to do.
- Consumes: `.workflow.lock` key `agents` (list) or legacy `agent` (string), read with `jq`.

- [ ] **Step 1: Write the failing tests.** `tests/agents/run.sh` follows `tests/memory/run.sh`: physical `mktemp -d`, `HOME` inside it, repo at `"$tmp/My Repo 项目"`, `git init`. Helpers: `lockfile <json-agents-value>` writes a lock with that value under `"agents"`; `sync() { "$sync" "$repo" 2>&1; }`. Source `.claude/rules/writing.md`:

```
---
paths:
  - "**/*.md"
  - "docs/**"
---

# Writing rules

Body line.
```

  Cases, each a `t_*` call:
  - agents `["claude-code","antigravity"]`: `.agents/rules/writing.md` exists and equals exactly

```
---
trigger: glob
globs: "**/*.md, docs/**"
description: "Writing rules"
---
<!-- Generated from .claude/rules/writing.md by agents-sync.sh. Edit that file, not this one. -->

# Writing rules

Body line.
```

  - stdout of that run matches `^\[agents\] wrote \.agents/rules/writing\.md$`; a second run prints nothing and leaves the file byte-identical.
  - a source without frontmatter produces `trigger: always_on`, no `globs:` line, `description` from its `#` title; a source without a `#` title uses the file stem.
  - `paths: "src/**"` (scalar) and `paths: ["a/**", "b/**"]` (inline list) convert to `globs: "src/**"` and `globs: "a/**, b/**"`.
  - a source with the glob `*.{ts,tsx}`: no file is written, stderr matches `braces\.md: a glob with a comma cannot be written in globs`.
  - delete the source `writing.md`, run: the generated file is gone, stdout matches `removed \.agents/rules/writing\.md`.
  - a hand-written `.agents/rules/own.md` (no generated line) with no source survives a run; a hand-written `.agents/rules/writing.md` with a source of the same name is not overwritten and stderr matches `\.agents/rules/writing\.md is not a generated copy`.
  - agents `["claude-code"]`, `["antigravity"]`, `["claude-code","codex"]`: no output, no `.agents/rules/`.
  - legacy lock `"agent":"claude-code"`, no lock, a lock that is `{`: no output, exit 0.
  - with `PATH` stripped of `jq` (a temp `bin/` holding only links to `bash`, `git`, `perl`, `dirname`, `cat`, `rm`, `mkdir`, `ln`, `readlink`): no output, exit 0.

- [ ] **Step 2: Run** `bash tests/agents/run.sh`. Expected: FAIL throughout (script missing).

- [ ] **Step 3: Implement `agents-sync.sh`.** bash with `set -uo pipefail`, perl for the frontmatter. Order of work: resolve repo; read agents (exit 0 silently when `jq` is missing or the lock gives none); when both `claude-code` and `antigravity` are present, for each `.claude/rules/*.md` (one level, as both harnesses scan) render the copy and write it only when it differs; then remove generated copies — files in `.agents/rules/` whose first line after the frontmatter is the generated line — whose source is gone. A target that exists without the generated line is reported and left.

- [ ] **Step 4: Run** `bash tests/agents/run.sh`. Expected: `agents: N passed, 0 failed`.

- [ ] **Step 5: Commit** `feat(agents): generate Antigravity rule copies from .claude/rules`.

### Task 8: `agents-sync.sh` — skills links

**Files:**
- Modify: `modules/agents/agent/git-hooks/agents-sync.sh`
- Test: `tests/agents/run.sh`

**Interfaces:**
- Consumes: lock key `skills_scope`; the directory per agent: `claude-code` → `.claude/skills`; `codex`, `antigravity`, `deepseek-harness` → `.agents/skills`; `grok` → `.grok/skills` only if Task 2 said `GROK_READS_PROJECT_CLAUDE_SKILLS=no`, else none.

- [ ] **Step 1: Write the failing tests** (agents `["claude-code","antigravity"]`, `skills_scope` `project` unless stated):
  - real `.claude/skills/x/SKILL.md`, no `.agents/skills`: after a run `.agents/skills` is a symlink, `readlink` prints `../.claude/skills`, `.agents/skills/x/SKILL.md` is readable, stdout matches `linked \.agents/skills -> \.\./\.claude/skills`.
  - real `.agents/skills/`, no `.claude/skills`: `.claude/skills` becomes a link to `../.agents/skills`.
  - second run: no output.
  - both real: nothing changes, stderr matches `two real skills directories`.
  - `.agents/skills` linking to `../elsewhere`: unchanged, stderr matches `\.agents/skills points at \.\./elsewhere`.
  - neither directory exists: no output, nothing created.
  - `skills_scope` `user`, or the key absent: no link is created.
  - agents `["codex","antigravity"]` (same directory): no output.

- [ ] **Step 2: Run** `bash tests/agents/run.sh`. Expected: the new cases FAIL.
- [ ] **Step 3: Implement** after the rule copies: collect the distinct directories of the chosen agents; do nothing unless there are two or more and `skills_scope` is `project`; the single existing real directory is the target; create each missing one as a relative symlink (`mkdir -p` its parent).
- [ ] **Step 4: Run** `bash tests/agents/run.sh`. Expected: `0 failed`.
- [ ] **Step 5: Commit** `feat(agents): link the skills directories of the agents in use`.

### Task 9: Hook entry, pre-push and the module manifest

**Files:**
- Create: `modules/agents/agent/git-hooks/agents-sync-hook.sh`, `modules/agents/agent/git-hooks/agents-pre-push.sh`, `modules/agents/agent/git-hooks/pre-push`
- Create: `modules/agents/module.json`
- Test: `tests/agents/run.sh`

**Interfaces:**
- Consumes: `agents-sync.sh [<repo>]` from Task 7, found next to the calling script.
- Produces: `agents-sync-hook.sh` (stdin: Claude Code PostToolUse JSON; exit 0 always); `agents-pre-push.sh` (exit 1 once after committing, else 0); commit subject `chore: sync agent rule files`.

- [ ] **Step 1: Write the failing tests.** Copy the module's `agent/git-hooks/*` into `$repo/.githooks/`, `chmod +x`. `hook() { printf '{"tool_input":{"file_path":"%s"}}' "$1" | CLAUDE_PROJECT_DIR="$repo" "$repo/.githooks/agents-sync-hook.sh"; }`
  - `hook "$repo/src/x.ts"` after editing a rule source: the copy is still stale.
  - `hook "$repo/.claude/rules/writing.md"`: the copy is current. Same for a path under `$repo/.claude/skills/`, under `$repo/.agents/skills/`, and `$repo/.workflow.lock`.
  - `echo notjson | …/agents-sync-hook.sh` exits 0.
  - commit everything; change a source; `cd "$repo" && .githooks/agents-pre-push.sh` exits 1; `git log -1 --format=%s` is `chore: sync agent rule files`; run again: exits 0.
  - with `staged.txt` staged and a source changed: pre-push exits 1, `git show --name-only --format= HEAD` does not list `staged.txt`, `git status --porcelain` still shows `A  staged.txt`.
  - `.githooks/pre-push` exits 0 when nothing drifted.
  - lock removed: `agents-pre-push.sh` exits 0 with no output.

- [ ] **Step 2: Run** `bash tests/agents/run.sh`. Expected: the new cases FAIL.
- [ ] **Step 3: Implement,** mirroring `modules/memory/agent/git-hooks/memory-mirror.sh` and `memory-pre-push.sh`: the hook runs the sync only for a path under `.claude/rules/`, `.claude/skills/`, `.agents/skills/` or equal to `.workflow.lock` of the repo (`CLAUDE_PROJECT_DIR`, else the git top level); pre-push runs the sync, then `git status --porcelain -- .agents/rules .agents/skills .claude/skills .grok/skills`, commits those pathspecs only, prints `[pre-push] committed the synced agent files; run git push again to include them.` and exits 1; when the commit fails it says so and exits 0. `pre-push` is the memory module's file with its call line replaced by `"$here/agents-pre-push.sh"`.
- [ ] **Step 4: `module.json`:** `"name": "agents"`, `"principles": [6]`, `"role": "tool"`, `"depends_on": []`, `"rules": []`, `"skills": []`, `"hooks": [{"file": "agent/git-hooks/agents-sync-hook.sh", "event": "PostToolUse", "matcher": "Write|Edit", "optional": true, "install_to": ".githooks/agents-sync-hook.sh"}]`, `"git_hooks": ["agent/git-hooks/agents-sync.sh", "agent/git-hooks/agents-pre-push.sh", "agent/git-hooks/pre-push"]`, `"requires": ["jq", "perl", "git"]`, `"upstream_skills": []`, `"placeholders": {}`, `"copies": []`.
- [ ] **Step 5: Run** `tests/run-all.sh`. Expected: `agents: N passed, 0 failed`; `lint_modules` reports only the missing READMEs if run with `--require-docs`.
- [ ] **Step 6: Commit** `feat(agents): sync on rule edits and before push`.

### Task 10: Module READMEs, root tables, ADOPT wiring

**Files:**
- Create: `modules/agents/README.zh.md`, `modules/agents/README.en.md`
- Modify: `README.zh.md`, `README.md`, `README.ja.md`, `README.de.md` (module table), `ADOPT.md`

- [ ] **Step 1: Module READMEs,** Chinese first, sections as in `modules/memory/README.zh.md`: first paragraph names the principle (权威唯一 / One source of truth); 这是什么 (what the script generates and links, what it never touches); 为什么; 装进你仓里的是什么 (three scripts under `.githooks/`, the optional Claude Code hook, the pre-push call); 依赖 (`jq`, `perl`). State that symlinks are not supported on Windows.
- [ ] **Step 2: Root READMEs:** one row for `agents` in the module table of each language, after `memory`.
- [ ] **Step 3: `ADOPT.md`:** §2 Modules — "add `agents`, and say so, when the install writes a generated rule copy or a skills link (section 4)". §4 Rules, the `.agents/rules/` bullet — "after the first install the `agents` module's script keeps that copy current; do not edit it by hand".
- [ ] **Step 4: Run** `tests/run-all.sh --require-docs`. Expected: every suite `0 failed`, `lint_modules: ok`.
- [ ] **Step 5: Commit** `docs(agents): module READMEs and ADOPT wiring`.

### Task 11 (PR2 close): ship

- [ ] **Step 1:** `tests/run-all.sh`, push, `gh pr create` titled `feat(agents): keep per-agent rule copies and skills links in sync`.
- [ ] **Step 2:** codex review with the diff inlined; review targets: every Review Focus line, plus "does any path make `pre-push` exit non-zero without having committed". Fix, test, push.
- [ ] **Step 3:** `gh pr merge --squash --delete-branch`; `git checkout main && git pull`.
