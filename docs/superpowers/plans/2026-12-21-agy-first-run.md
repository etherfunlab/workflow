# AGY.md: First Run of Antigravity in a Claude Code Project — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add `AGY.md`, an agent-facing entry file that hands layout to `ADOPT.md` and installs an Antigravity-only rule mapping Claude model tiers to Gemini models, and link it from the READMEs.

**Architecture:** `AGY.md` sits beside `ADOPT.md` at the repository root and holds the one copy of the tier rule in a fenced block. It routes layout work to `ADOPT.md` by section number and never restates it. A shell suite under `tests/agy/` pins the cross-references and the table's exact values.

**Tech Stack:** Markdown, bash with `tests/lib.sh` (`t_out`, `t_no_out`, `t_true`, `t_exit`, `t_done`), perl for matching.

**Spec:** `docs/superpowers/specs/2026-12-21-agy-first-run-design.md`

## Global Constraints

- `AGY.md` is English only (LOCALE.md §2). README changes start in the Chinese text and reach English and Japanese in the same commit; German is translated from the English (LOCALE.md §1).
- No product names of ours, private repository names, internal URLs, local absolute paths or personal emails, commit messages included.
- Cross-references name the file on every cross-file reference: `ADOPT.md §7`.
- The tier table, verbatim:

  | Claude tier | `Model` for `invoke_subagent` | `--model` |
  |---|---|---|
  | Fable | `Gemini Carbon (Medium)` | `gemini-4-carbon-medium` |
  | Opus | `Gemini Neon (High)` | `gemini-4-neon-high` |
  | Sonnet | `Gemini Helium (High)` | `gemini-helium-high` |
  | Haiku | `Gemini Helium (Low)` | `gemini-helium-low` |

- The rule file in the target is `.agents/rules/model-tiers.md` with frontmatter `trigger: always_on` and no generated-copy line.
- The lock key is `agy`, with `files: [".agents/rules/model-tiers.md"]`.
- `tests/run-all.sh` passes before every commit. Commits are Conventional Commits in English.
- Content about Antigravity is reviewed by `agy --model gemini-4-carbon-high`, not by codex.

## Review Focus

1. The target already has a hand-written `.agents/rules/model-tiers.md`: `AGY.md` shows the difference and asks; it never overwrites. Pinned by the `never overwrite` assertion in Task 1.
2. The account cannot use a mapped model (Carbon is locked on lower plans, so its value is missing from the `Model` enum): the rule tells Antigravity to take the next row down and say so. Pinned by the `next row down` assertion in Task 1.
3. The target has no Claude Code files at all: no rule names a Claude tier, so `AGY.md` stops after layout and writes no tier rule. Pinned by the `no tier rule` assertion in Task 1.
4. An agent other than Antigravity executes `AGY.md` (Claude Code preparing the repository): it can do every step; the load check is a command for the user to run. Pinned by the `agy -p` assertion in Task 1.
5. An effort level the family lacks (`xhigh` or `max` on Carbon): the rule caps at High. Pinned by the `Carbon` cap assertion in Task 1 and by the live check in Task 1 Step 5.

---

### Task 1: `AGY.md`, its suite, and the three pointers

**Files:**
- Create: `AGY.md`
- Create: `tests/agy/run.sh`
- Modify: `LOCALE.md` (§2, first sentence: add `AGY.md` after `ADOPT.md`)
- Modify: `AGENTS.md` (section "If a user handed you this repo")
- Modify: `ADOPT.md` (§7 step 1)

**Interfaces:**
- Produces: the file name `AGY.md` and its four `##` sections, numbered `## 1. Layout`, `## 2. Model tiers`, `## 3. What Antigravity does not get`, `## 4. Update`, which Task 2's README lines point at by file name only.

- [ ] **Step 1: Write the failing suite `tests/agy/run.sh`**

```bash
#!/usr/bin/env bash
set -uo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
. "$root/tests/lib.sh"
f="$root/AGY.md"

t_true "AGY.md exists" test -f "$f"
# every ADOPT.md §N it cites is a numbered section of ADOPT.md
for n in $(perl -ne 'print "$1\n" while /ADOPT\.md §(\d+)/g' "$f" 2>/dev/null | sort -u); do
  t_out "ADOPT.md §$n resolves" "^## $n\. " cat "$root/ADOPT.md"
done
t_out "cites ADOPT.md for layout" 'ADOPT\.md §7' cat "$f"
t_no_out "no bare cross-file section reference" '(?<!ADOPT\.md )§[1-7]\b' cat "$f"
t_out "rule block is always_on" '```markdown\n---\ntrigger: always_on\n---\n# Model tiers' cat "$f"
t_no_out "rule block has no generated-copy line" 'Generated from' cat "$f"
t_out "Fable row" '\| Fable \| `Gemini Carbon \(Medium\)` \| `gemini-4-carbon-medium` \|' cat "$f"
t_out "Opus row" '\| Opus \| `Gemini Neon \(High\)` \| `gemini-4-neon-high` \|' cat "$f"
t_out "Sonnet row" '\| Sonnet \| `Gemini Helium \(High\)` \| `gemini-helium-high` \|' cat "$f"
t_out "Haiku row" '\| Haiku \| `Gemini Helium \(Low\)` \| `gemini-helium-low` \|' cat "$f"
t_out "generic values ruled out" '`pro`, `flash` or `flash_lite`' cat "$f"
t_out "Carbon caps at High" 'Carbon has no XHigh' cat "$f"
t_out "locked model falls to the next row down" 'next row down' cat "$f"
t_out "existing rule file is never overwritten" 'never overwrite' cat "$f"
t_out "no Claude Code files means no tier rule" 'write no tier rule' cat "$f"
t_out "load check is a command for the user" 'agy -p' cat "$f"
t_out "target path named" '\.agents/rules/model-tiers\.md' cat "$f"
t_out "lock key named" '"agy"' cat "$f"
t_no_out "no placeholders" '\{\{' cat "$f"
t_out "LOCALE.md lists AGY.md" '`ADOPT\.md`, `AGY\.md`' cat "$root/LOCALE.md"
t_out "AGENTS.md points at AGY.md" 'AGY\.md' cat "$root/AGENTS.md"
t_out "ADOPT.md hands the agy key to AGY.md" '`agy`.*AGY\.md §4' cat "$root/ADOPT.md"

t_done agy
```

- [ ] **Step 2: Run it and see it fail**

Run: `bash tests/agy/run.sh`
Expected: `FAIL AGY.md exists` and a non-zero exit.

- [ ] **Step 3: Write `AGY.md`**

Voice and density of `ADOPT.md`: second person, imperative, one fact per sentence. Contents, in order:

- Lead: who you are (an agent handed this repository to bring Antigravity into a project that Claude Code already works in), that the user decides, and that everything is listed and approved before it is written, as `ADOPT.md §3` says.
- `## 1. Layout`: target has `.workflow.lock` → `ADOPT.md §7`, answering its agents question with `antigravity` added; no lock → `ADOPT.md §1` through `ADOPT.md §6` as an existing project with `claude-code` and `antigravity` chosen, modules optional. A target with no CLAUDE.md, `.claude/` or other Claude Code file: do the layout, write no tier rule, and stop.
- `## 2. Model tiers`: why (the `invoke_subagent` tool describes only `inherit`, `pro`, `flash` and `flash_lite`, and reserves named models for explicit requests). Then the fenced block, which is the whole target file. Then: add `.agents/rules/model-tiers.md` to the change list; when the file exists and differs, show the difference and ask, never overwrite; record it in the lock as `"agy": { "files": [".agents/rules/model-tiers.md"] }` when the target has a lock; it carries no generated-copy line, so the sync script leaves it alone.
- The fenced block (`markdown`): frontmatter `trigger: always_on`; `# Model tiers`; one paragraph saying a Claude tier named in this repository's rules or skills is an explicit request for the model in the table, to be passed as `Model`, never `pro`, `flash` or `flash_lite`; the table from Global Constraints; then bullets: effort named → same level, `max` → XHigh, Carbon has no XHigh so `xhigh` and `max` → High; no tier named or `inherit` → `inherit`; a value missing from the `Model` enum in this session → the next row down, and tell the user; Hydrogen is Helium's predecessor at the same price, do not pick it; Orchestrator is a planner with an executor and stands for no tier, use it only when the user names it.
- `## 3. What Antigravity does not get`: report, naming what the target actually has: hooks in `.claude/settings.json`; every CLAUDE.md above the repository root, and CLAUDE.md itself unless it only imports AGENTS.md; subagent definitions in `.claude/agents/`, whose `model:` therefore has no effect. Report only; convert nothing. End the report with the load check for the user: a new session, `agy -p='Which Model value do you pass for an opus subagent?'`, expecting `Gemini Neon (High)`.
- `## 4. Update`: handed over again with the file present → compare with the block, list differences, replace on a yes; run `agy models` and report families it lists that the table does not name.

- [ ] **Step 4: Add the three pointers**

- `LOCALE.md` §2: `` `AGENTS.md`, `ADOPT.md`, `AGY.md`, this file, … ``
- `AGENTS.md`, under "If a user handed you this repo": a second sentence — when they asked to bring Antigravity into a project Claude Code already works in, follow `AGY.md`.
- `ADOPT.md` §7 step 1, appended: the lock key `` `agy` `` is not a module; update it by `AGY.md §4`.

- [ ] **Step 5: Run the suite, then the live check**

Run: `bash tests/agy/run.sh` — expected `agy: N passed, 0 failed`.

Live check, in a scratch repository outside this one: write the fenced block to `.agents/rules/model-tiers.md`, commit, then run with `--model gemini-helium-low`:

`agy -p='Answer from your instructions, no tools. Which Model value do you pass to invoke_subagent for: (a) an opus subagent, (b) a fable subagent at max effort, (c) a haiku subagent, (d) a subagent with no tier named?'`

Expected: `Gemini Neon (High)`, `Gemini Carbon (High)`, `Gemini Helium (Low)`, `inherit`. One run; a wrong answer is fixed in the rule's wording, not by rerunning.

- [ ] **Step 6: Run everything and commit**

Run: `tests/run-all.sh` — expected every suite `0 failed` and `lint_modules: ok`.

```bash
git add AGY.md tests/agy/run.sh LOCALE.md AGENTS.md ADOPT.md
git commit -m "feat(agy): add AGY.md for the first run of Antigravity in a Claude Code project"
```

### Task 2: README entry in three files

**Files:**
- Modify: `README.md` (Chinese 怎么用 and English How to use: one paragraph after the sentence that follows the agent table)
- Modify: `README.ja.md` (same place in 使い方)
- Modify: `README.de.md` (same place in So nutzt du es)
- Test: `tests/agy/run.sh`

**Interfaces:**
- Consumes: the file name `AGY.md` from Task 1.

- [ ] **Step 1: Add the failing assertions to `tests/agy/run.sh`, before `t_done`**

```bash
for r in README.md README.ja.md README.de.md; do
  t_out "$r links AGY.md" '\[AGY\.md\]\(AGY\.md\)' cat "$root/$r"
done
t_out "README.md links AGY.md in both languages" '(?s)\[AGY\.md\]\(AGY\.md\).*\[AGY\.md\]\(AGY\.md\)' cat "$root/README.md"
```

- [ ] **Step 2: Run it and see the four new assertions fail**

Run: `bash tests/agy/run.sh`

- [ ] **Step 3: Write the paragraph, Chinese first**

One paragraph per language: a project that Claude Code already works in, opened in Antigravity for the first time, is handed [AGY.md](AGY.md) instead; it leaves the file layout to ADOPT.md and adds a rule only Antigravity loads, which turns the Claude model tiers named in the project's rules and skills into Gemini models. Then the sentence to send, in a fenced block, in that language. English from the Chinese, Japanese from the Chinese (kanji over katakana, technical terms under their English names), German from the English.

- [ ] **Step 4: Run everything and commit**

Run: `tests/run-all.sh` — expected every suite `0 failed`.

```bash
git add README.md README.ja.md README.de.md tests/agy/run.sh
git commit -m "docs(readme): link AGY.md from How to use"
```

### Task 3: Review by Antigravity and merge

- [ ] **Step 1:** `git push -u origin feat/agy-first-run`, then `gh pr create`. Stop and ask if a hook refuses either.
- [ ] **Step 2:** Review with `agy --model gemini-4-carbon-high`, the diff inlined in the prompt. Ask it to check the table against `agy models` and its own `invoke_subagent` schema, each claim about what Antigravity loads, and each `ADOPT.md §N` route against ADOPT.md.
- [ ] **Step 3:** Fix what is worth fixing, rerun `tests/run-all.sh`, push.
- [ ] **Step 4:** `gh pr merge --squash --delete-branch` with subject `feat(agy): add AGY.md for the first run of Antigravity in a Claude Code project (#N)` and a body describing the final state. Switch to `main` and pull.
