# AGY — bringing Antigravity into a project Claude Code already works in

You are an AI agent. The user handed you this repository and asked you to make their project, the *target*, ready for Antigravity (`agy`). Claude Code already works in the target. Read this whole file before you start: section 2 adds a file to the change list that ADOPT.md §3 (ADOPT.md §7 on an update) has you show.

The ground rules of ADOPT.md apply here too: the user decides, nothing is written before they say yes, and nothing of theirs is overwritten or deleted.

Any agent can follow this file. The rule that section 2 installs is loaded by Antigravity alone.

## 1. Layout

Where rule files, path-scoped rules and skills go so that both agents load them is ADOPT.md's job. Do not work it out here. Take the first case that fits:

1. The target has no CLAUDE.md and no `.claude/` directory: Claude Code never worked there, and this file does not apply. Follow ADOPT.md from ADOPT.md §1, write no tier rule, and skip the rest of this file.
2. The target has `.workflow.lock` with the key `agy` under `modules`: this file was followed there before. Go to section 4.
3. The target has `.workflow.lock` without that key: follow ADOPT.md §7. When it asks whether the agents changed, the answer adds `antigravity`.
4. The target has no `.workflow.lock`: follow ADOPT.md §1 to ADOPT.md §6 as an existing project. At question 1 of ADOPT.md §2, `claude-code` and `antigravity` are already chosen; still ask whether other agents work in the target. The user may choose no module at all; the layout is installed either way.

## 2. Model tiers

Rules and skills written for Claude Code name Claude model tiers: "start an opus subagent", `model: haiku`. Antigravity starts a subagent with `invoke_subagent`, whose `Model` parameter describes only `inherit`, `pro`, `flash` and `flash_lite`. The named models are in the same list, but the tool keeps them for explicit requests from the user. Left alone, Antigravity turns every Claude tier into `pro` or `flash`. The rule below makes each tier an explicit request for one named model.

Add `.agents/rules/model-tiers.md` to that change list, with this content, word for word:

```markdown
---
trigger: always_on
---
# Model tiers

The rules and skills in this repository were written for Claude Code and name Claude model tiers. Whenever one of them names a tier for a subagent, read it as the user's explicit request for the model in this table. Pass the `Model` value to `invoke_subagent`; never pass `pro`, `flash` or `flash_lite` in its place.

| Claude tier | `Model` for `invoke_subagent` | `--model` |
|---|---|---|
| Fable | `Gemini Carbon (Medium)` | `gemini-4-carbon-medium` |
| Opus | `Gemini Neon (High)` | `gemini-4-neon-high` |
| Sonnet | `Gemini Helium (High)` | `gemini-helium-high` |
| Haiku | `Gemini Helium (Low)` | `gemini-helium-low` |

- An effort level named with the tier replaces the one in the table: Opus at low effort is `Gemini Neon (Low)`. `max` becomes XHigh. Carbon has no XHigh: `xhigh` and `max` on Fable become `Gemini Carbon (High)`.
- No tier named, or `inherit`: pass `inherit`.
- A tier named for work in the main conversation, such as `model:` in a skill that runs inline, cannot change the model of a running session. Carry on in the current model; do not start a subagent only to change models.
- A model that is missing from the `Model` list, or that `invoke_subagent` refuses because the account's plan or the organization's policy does not include it: use the next row down that names another model family, or `inherit` when there is none, and tell the user which model ran.
- A subagent that a rule or skill names, and that is not among your subagent types, is defined in `.claude/agents/<name>.md` when that file exists. Read it: its `model:` names the tier, and its body is what that subagent works under. Start a `self` subagent with that body at the head of the prompt and the model from the table.
- Do not pick Hydrogen: it is Helium's predecessor at the same price.
- Orchestrator pairs a planner with an executor and stands for no tier. Use it only when the user names it.
- The `--model` column is for starting the CLI on a tier: `agy --model gemini-4-neon-high`.
```

- The file has no line that names a source, so `agents-sync.sh` treats it as a rule the user wrote and leaves it alone.
- When the target already has `.agents/rules/model-tiers.md` and it differs from the block, show the difference and ask whether to replace it or keep theirs; never overwrite it without a yes.
- Record the file in `.workflow.lock`, under `modules`: `"agy": { "files": [".agents/rules/model-tiers.md"] }`. Files the layout wrote that no module or template owns, such as an AGENTS.md created to take the rules out of CLAUDE.md, go in the same list.
- Change nothing on Claude Code's side: `model: opus` in a skill or a subagent definition stays as it is written.

## 3. What Antigravity does not get

Add these to the report (ADOPT.md §6), each with the files the target actually has:

- Hooks in `.claude/settings.json` do not run in Antigravity.
- Antigravity loads no CLAUDE.md: not the one in the target, and none above the repository root. Rules the user chose to leave there are not in its context.
- Antigravity does not list the subagent definitions in `.claude/agents/`. The tier rule has it read a definition when a rule or skill names that subagent, so the prompt and the `model:` carry over; a `tools:` list in the definition is not enforced.

Report them; convert nothing.

Rules load when a session starts, so the session that wrote the tier rule cannot check it. End the report with a command for the user to run in the target:

```
agy -p='Which Model value do you pass to invoke_subagent for an opus subagent?'
```

The answer `Gemini Neon (High)` means the rule is loaded.

## 4. Update

When the target's `.workflow.lock` has the key `agy`, whichever of the two files the user handed you:

1. Run `git -C <upstream> diff <commit>..HEAD -- AGY.md`, with `<upstream>` and `<commit>` as ADOPT.md §1 and ADOPT.md §7 define them; the key's own `commit` comes before the top-level one. When the block in section 2 did not change, leave `.agents/rules/model-tiers.md` as it is, the user's edits included. When it changed, say in plain words what changed and apply it only with a yes, merging by meaning and keeping the user's own edits. On a no, set the key's own `commit`, as ADOPT.md §7 does for a module whose changes were declined.
2. When `agy` is installed (`command -v agy`), run `agy models` and compare its Gemini model families with the block in section 2, bullets included. Report a family the block does not mention, and a model in the table that is no longer listed. Models of other vendors are no part of the table. Do not choose a tier for a new family yourself: the table changes upstream, in this file. When `agy` is not installed, say that this check was skipped.
3. Follow ADOPT.md §7 for everything else.
