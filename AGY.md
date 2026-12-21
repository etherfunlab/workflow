# AGY — bringing Antigravity into a project Claude Code already works in

You are an AI agent. The user handed you this repository and asked you to make their project, the *target*, ready for Antigravity (`agy`). Claude Code already works in the target. Read this whole file before you start: section 2 adds a file to a change list that ADOPT.md shows in section 1.

The ground rules of ADOPT.md apply here too: the user decides, nothing is written before they say yes, and nothing of theirs is overwritten or deleted.

Any agent can follow this file. The rule that section 2 installs is loaded by Antigravity alone.

## 1. Layout

Where rule files, path-scoped rules and skills go so that both agents load them is ADOPT.md's job. Do not work it out here.

- The target has `.workflow.lock`: follow ADOPT.md §7. When it asks whether the agents changed, the answer adds `antigravity`.
- The target has no `.workflow.lock`: follow ADOPT.md §1 to ADOPT.md §6 as an existing project, with `claude-code` and `antigravity` as the chosen agents. The user may choose no module at all; the layout is installed either way.
- The target has no CLAUDE.md and no `.claude/` directory: Claude Code never worked there. Follow ADOPT.md as above, write no tier rule, and skip sections 2 and 3.

## 2. Model tiers

Rules and skills written for Claude Code name Claude model tiers: "start an opus subagent", `model: haiku`. Antigravity starts a subagent with `invoke_subagent`, whose `Model` parameter describes only `inherit`, `pro`, `flash` and `flash_lite`. The named models are in the same list, but the tool keeps them for explicit requests from the user. Left alone, Antigravity turns every Claude tier into `pro` or `flash`. The rule below makes each tier an explicit request for one named model.

Add `.agents/rules/model-tiers.md` to the change list that ADOPT.md has you show (ADOPT.md §3, or ADOPT.md §7 on an update), with this content, word for word:

```markdown
---
trigger: always_on
---
# Model tiers

The rules and skills in this repository were written for Claude Code and name Claude model tiers. Whenever one of them names a tier for a subagent or a task, read it as the user's explicit request for the model in this table. Pass the `Model` value to `invoke_subagent`; never pass `pro`, `flash` or `flash_lite` in its place.

| Claude tier | `Model` for `invoke_subagent` | `--model` |
|---|---|---|
| Fable | `Gemini Carbon (Medium)` | `gemini-4-carbon-medium` |
| Opus | `Gemini Neon (High)` | `gemini-4-neon-high` |
| Sonnet | `Gemini Helium (High)` | `gemini-helium-high` |
| Haiku | `Gemini Helium (Low)` | `gemini-helium-low` |

- An effort level named with the tier replaces the one in the table: Opus at low effort is `Gemini Neon (Low)`. `max` becomes XHigh. Carbon has no XHigh: `xhigh` and `max` on Fable become `Gemini Carbon (High)`.
- No tier named, or `inherit`: pass `inherit`.
- A value that is missing from the `Model` list in this session, because the account's plan does not include that model: use the next row down, and tell the user which model ran.
- Do not pick Hydrogen: it is Helium's predecessor at the same price.
- Orchestrator pairs a planner with an executor and stands for no tier. Use it only when the user names it.
- The `--model` column is for starting the CLI on a tier: `agy --model gemini-4-neon-high`.
```

- The file has no line that names a source, so `agents-sync.sh` treats it as a rule the user wrote and leaves it alone.
- When the target already has `.agents/rules/model-tiers.md` and it differs from the block, show the difference and ask; never overwrite it.
- Record the file in `.workflow.lock`, under `modules`: `"agy": { "files": [".agents/rules/model-tiers.md"] }`.
- Change nothing on Claude Code's side: `model: opus` in a skill or a subagent definition stays as it is written.

## 3. What Antigravity does not get

Add these to the report (ADOPT.md §6), each with the files the target actually has:

- Hooks in `.claude/settings.json` do not run in Antigravity.
- Antigravity loads no CLAUDE.md: not the one in the target, and none above the repository root. Rules the user chose to leave there are not in its context.
- Antigravity does not list the subagent definitions in `.claude/agents/`, so a `model:` set there has no effect in it. A rule or skill that names one of those subagents is carried out with Antigravity's own subagent types.

Report them; convert nothing.

Rules load when a session starts, so the session that wrote the tier rule cannot check it. End the report with a command for the user to run in the target:

```
agy -p='Which Model value do you pass to invoke_subagent for an opus subagent?'
```

The answer `Gemini Neon (High)` means the rule is loaded.

## 4. Update

When you are handed this file again and the target has `.agents/rules/model-tiers.md`:

1. Compare the file with the block in section 2. Say in plain words what differs, and replace it only with a yes; an edit the user made on purpose stays.
2. Run `agy models`. Report each model family it lists that the table does not name, and each model the table names that it no longer lists. Do not choose a tier for a new family yourself: the table changes upstream, in this file.
3. Follow ADOPT.md §7 for everything else.
