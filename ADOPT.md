# ADOPT — wiring this workflow into a project

You are an AI agent. The user handed you this repository and asked you to wire it into their project, the *target*. Follow the steps in order. Do not skip step 3.

## Ground rules

- The user decides. Ask before writing anything. Never overwrite or delete the user's existing rules, hooks or settings.
- Ask one question at a time.
- Write rule text in the language the user picks, in the voice of their existing rule files. Keep each rule's meaning; add no rules of your own.
- `README*.md` files here are for people. Never copy them, the principles, or the "Active noise reduction" lead into the target's rule files.
- Items marked **[CC]** need `claude-code` among the chosen agents (section 2, question 1). When it is not chosen, skip them and say so in the report.

## Principles

Modules cite principles by number in `module.json`: 2 Constraints first, 3 Code is king, 4 Repo management, 5 Weak? Practice., 6 One source of truth, 7 CLIs call CLIs, 8 Watch the interfaces, 10 Issues between repos. (1 Active noise reduction and 9 Talk first, then run are for people and never become rules.) Supplementary skills under `skills/` come from no principle.

## Agents

Every step below reads this table. An agent that is not listed is handled as the `codex` row and recorded under the name it reports, written in lowercase with hyphens (`my-agent`).

| id | Loads | Reads above the repository root | User-level rule files | Path-scoped rules | Project skills | User skills | Hooks |
|---|---|---|---|---|---|---|---|
| `claude-code` | CLAUDE.md, which imports AGENTS.md | yes | `~/.claude/CLAUDE.md` | `.claude/rules/*.md`, frontmatter `paths:` (a list) | `.claude/skills/` | `~/.claude/skills/` | `.claude/settings.json` |
| `codex` | AGENTS.md | no | `~/.codex/AGENTS.md` | none | `.agents/skills/` | `~/.agents/skills/` | none |
| `antigravity` | AGENTS.md, GEMINI.md | no | `~/.gemini/AGENTS.md`, `~/.gemini/GEMINI.md` | `.agents/rules/*.md`, frontmatter `trigger: model_decision` with a `description` that names the paths, or `trigger: always_on`; its CLI does not load `trigger: glob` rules | `.agents/skills/` | `~/.gemini/config/skills/` | none installed |
| `grok` | AGENTS.md and CLAUDE.md, once the user trusts the project | no | the rule files in `~/.grok/`, and `~/.claude/CLAUDE.md` | none; it loads `.claude/rules/*.md` in every session and ignores their frontmatter | `.agents/skills/`; it also reads `.claude/skills/` | `~/.agents/skills/`; it also reads `~/.claude/skills/` | none installed; it runs the hooks in `.claude/settings.json` once the user trusts the project |
| `deepseek-harness` | AGENTS.md and CLAUDE.md | no | `~/.dsh/AGENTS.md`, `~/.agents/AGENTS.md` | none | `.agents/skills/` | `~/.agents/skills/` | none |

- Every agent loads AGENTS.md, so shared rules need one copy, in the main rule file (section 4). No GEMINI.md is written.
- Only Claude Code reads above the repository root.
- Only `claude-code` and `antigravity` can load a rule for certain paths alone: Claude Code by matching `paths:`, Antigravity by showing the model the rule's description and letting it open the rule.

## 1. Read before you ask

1. Identify yourself by the `id` column of the Agents table.
2. Upstream is the copy of this repository you were given (a local path or GitHub). Work from its committed content at HEAD; if its working tree has uncommitted changes, say so in the report and ignore them. Record `git -C <upstream> rev-parse HEAD` as the commit. Record `upstream` as `git -C <upstream> remote get-url origin` when that is an https URL, else the path.
3. Classify the target:
   - it has `.workflow.lock` → **update**, go to section 7;
   - it has no CLAUDE.md, AGENTS.md, GEMINI.md, `.claude/` or `.agents/` → **new project**;
   - otherwise → **existing project**. Read in full: CLAUDE.md, AGENTS.md, GEMINI.md, every file they import with `@`, every `.claude/rules/*.md` and `.agents/rules/*.md`, `.claude/settings.json`, `.claude/settings.local.json`, and the git hook setup (`git config core.hooksPath`, `.git/hooks/pre-push`, `.githooks/`).
4. Read every `modules/*/module.json` and `skills/*/module.json` here, and the "What it is" and "Dependencies" sections of each `templates/*/README.en.md`.

## 2. Ask

1. **Agents.** Which agents work in this repository; several may be chosen, and you are chosen by default. After the answer, read the rule files the chosen agents load from outside the target, for a new project too: each one's user-level rule files that exist on this machine and, when `claude-code` is chosen, every CLAUDE.md in the target's parent directories, with the files they import. These files do not travel with the repository; section 3 decides what happens to rules found there.
2. **Modules.** Show a table: name, one line on what it does, the principles it comes from, **[CC]** when it needs Claude Code. When a chosen module has `depends_on`, add those modules and say so. Add `agents`, and say so, when the install writes a generated rule copy or a skills link at project scope (section 4). List `skills/` separately as supplementary skills.
3. **Templates.** List each `templates/*/` other than `base`, one line each, and ask which to add. A new project always gets `base`; an existing project gets only the templates chosen here. When a chosen template's "Dependencies" section names a module, add that module and say so, as for `depends_on`.
4. **Language** of rule text and template files: Chinese or English.
5. **Placement [CC]**, only when `dev-root` or `product-root` is chosen: whether the target is public (people outside the team clone it), and, for `dev-root`, which directory above the target it goes in. Offer `<target>/../..` when `product-root` is also chosen, else `<target>/..`.
6. **Skill location**, only when a chosen module installs skills: project (the chosen agents' `Project skills` directories, committed and shared) or user (their `User skills` directories).
7. **Optional hooks [CC]:** each entry in the chosen modules' `hooks` with `"optional": true`.

Then ask for each `placeholders` key of the chosen modules, offering its `default`; `<skills-dir>` in a default means the skill location chosen in question 6 (the real directory, when the others are links to it). When an answer names a path that does not exist in the target, say so in the change list. Check each `requires` command with `command -v`; report missing ones with an install hint and do not install them yourself.

## 3. Show the change list, then wait

List every file you will create or change, one line each saying what goes in, merges into existing files included. For each module rule that conflicts with an existing rule, quote both and ask which to keep; the rules of `dev-root` and `product-root` count as module rules here and in what follows, checked against the file they are written to: a rule the target already has is still written to the parent file, and the target keeps its own copy. For each module rule the target already has in substance (anywhere in the target, including `@`-imported files), say you will skip it. A rule counts as already there only when every chosen agent loads the file it is in (the Agents table): when some chosen agent does not, quote the rule, name those agents, and ask whether to move it into the main rule file or leave them without it. For each module rule found only in a file outside the target (section 2, question 1), quote that file's rule and ask whether to skip the module rule or install it anyway: a teammate, another machine or another agent does not load that file. Write nothing until the user says yes.

## 4. Apply

**Templates** go first, `base` (new project only) before the others. Install each file of `templates/<name>/` except `README.*.md` at the same path in the target, written in the chosen language:

- The AGENTS.md of a template other than `base` is never copied as a file. It merges into the target's main rule file (defined under Rules below): its rows join the table under the same `##` heading, numbered after the rows already there; when that file has no such table, add the table under that heading, creating the heading only when it is missing. Its other `##` sections are appended; when that file already has a section with the same heading, merge into it as for module rules: skip what it already says in substance, and ask on a conflict.
- Every other file is copied when the target lacks it. A file the target already has is skipped and named in the report.
- `product-root` and `dev-root` are the exceptions to "same path": **[CC]** their CLAUDE.md goes above the target, never into it — Claude Code loads parent-directory rule files for every repository underneath. `product-root` goes to `<target>/../CLAUDE.md`; `dev-root` goes to the directory chosen in section 2. When the file already exists, merge into it as for module rules. Those directories are usually not git repositories; offer the rules-files mirror hook for history.
- Some readers of the target never load those files: every agent but Claude Code stops at the repository root, and people who clone a public target do not have them. When the target is public, also merge `product-root`'s `## Engineering` section, when chosen, into the target's main rule file under the same heading. When a chosen agent does not read above the repository root, merge that section, and the `dev-root` rules the user wants, when chosen, into the target's main rule file. Claude Code, when it is also chosen, then loads those rules twice; say so in the change list. That repetition is accepted.
- `TODO:` marks a blank the team fills later. Keep each one as it is.

**Rules** (`rules` in `module.json`):

- Settle the main rule file first, whatever is being installed. It is AGENTS.md if it exists; else CLAUDE.md if it exists and every chosen agent loads CLAUDE.md; else AGENTS.md, created once there is something to write into it. When AGENTS.md is created beside an existing CLAUDE.md, the user's own rules stay in CLAUDE.md: name in the change list the chosen agents that do not load them, and ask whether to move them into AGENTS.md. When they stay, a module rule that wants CLAUDE.md to hold only the import conflicts with the target: handle it as section 3 says.
- A rule file without `paths:` frontmatter is merged into the target's main rule file under a `##` heading named after the module (`## Engineering`): the rule file's own `#` title is replaced by that heading and its `##` sections become `###`.
- When the main rule file is an index (a "Read in this order" or directory table, as in `templates/base/AGENTS.md`), add a row for each rule file or directory you create.
- **[CC]** Claude Code loads CLAUDE.md, not AGENTS.md. Whenever rules go into AGENTS.md and CLAUDE.md does not already import it, add the line `@AGENTS.md` to CLAUDE.md (creating CLAUDE.md if needed) and include that in the change list.
- A rule file with `paths:` frontmatter goes where the chosen agents can scope it. When every chosen agent has a path-scoped location (`grok` has one only when `claude-code` is also chosen: it loads `.claude/rules/`), write one file per location. For `claude-code`: `.claude/rules/<module>.md`, keeping the frontmatter. For `antigravity` without `claude-code`: `.agents/rules/<module>.md`, with the frontmatter `trigger: model_decision` and `description: "<the file's # title>. Apply when working with files that match: <the paths, joined with a comma and a space>"`, any `"` or `\` in it escaped for YAML. For `antigravity` beside `claude-code`, `.agents/rules/<module>.md` is a generated copy of the Claude Code file and is never written or edited by hand: once the lock is written (section 5), run `.githooks/agents-sync.sh`, which writes every copy, each starting with a line that names its source, and then add the files it reports to the lock. When any chosen agent has no path-scoped location, write no rule file: merge the rule into the main rule file under `## When editing <paths>`, once, because every chosen agent loads that file and a rule file beside it would load the rule twice. Path-scoped rule files the user wrote in `.claude/rules/` get copies from the same script when `claude-code` and `antigravity` are both chosen. In any other combination they are not converted: name in the report the chosen agents that do not load them.
- A rule file with `## Claude Code` and `## Other agents` sections: keep the content of each section that matches a chosen agent. With one section kept, drop its heading; with both kept, they become `###` headings under the module's heading.
- Skip rules the target already has in substance, rules the user chose to leave to a file outside the target, and conflicting rules the user chose not to take. The unit is one bullet or one numbered item; when you skip one, name in the report any part of it that did not conflict.
- Replace every `{{PLACEHOLDER}}` with the user's answer. When an answer is empty and the placeholder is all its line or list item holds, delete that line; when it sits inside a longer line, replace it with nothing.

**Skills** (`skills`): copy each `agent/skills/<name>/` directory to the chosen location, replace placeholders, and keep scripts executable (`chmod +x`). When a skill with the same name already exists there and differs, show the difference and ask whether to replace it, keep the existing one, or skip; never overwrite it silently. The location comes from the Agents table:

- One chosen agent, or several that share a directory: that directory.
- Several chosen agents with different directories, project scope: one real directory, and each other directory a relative symlink to it (`.agents/skills` → `../.claude/skills`). On a fresh install the real directory is `.agents/skills/`; a real `.claude/skills/` the target already has stays the real one. `grok` reads both and adds no directory of its own, so it needs no link, and `claude-code` with `grok` alone uses `.claude/skills/`. When both directories already exist as real directories, ask whether to move one into the other and link it; on a no, or when a skill name exists in both, install into your own directory only and name in the report the agents left without the skills.
- Several chosen agents, user scope: the real directory is `~/.agents/skills/<name>/`, and each other chosen agent's user directory gets one symlink per skill, never a link for the whole directory.
- Project skills the target already has are linked the same way, also when no chosen module installs skills: a chosen agent that reads another project directory gets the relative symlink, and `skills_scope` is written as `project` for it. When the user chose user scope for the modules' skills, write the link once and name it in the report: the sync script keeps a skills link only at project scope.
- Symlinks are not created on Windows; there, say so and install into your own directory only.

**Third-party skills** (`upstream_skills`, and those listed under "Dependencies" in each chosen template's `README.en.md`): when one is not installed, show the user its URL and the install command from its README; install it only with a yes.

**Copies** (`copies`): copy `from` to `to` when `to` does not exist.

**Git hooks** (`git_hooks`): copy the module's scripts except `pre-push` to `.githooks/` and `chmod +x` (the cases below decide whether `pre-push` is copied); when a file with the same name already exists there and differs, ask before replacing it. The active hooks directory is the value of `git config core.hooksPath`, else `.git/hooks`.

- No pre-push hook there and `core.hooksPath` unset: run `git config core.hooksPath .githooks` and keep the copied `pre-push`.
- No pre-push hook there and `core.hooksPath` set to another directory: create a pre-push hook in that directory that runs the call line below; leave `core.hooksPath` as it is.
- A pre-push hook exists there: keep it and insert the call line right after its shebang, before any `exit` or `exec`, so it always runs; do not copy `pre-push`.

The call line is `"$(git rev-parse --show-toplevel)/.githooks/<module>-pre-push.sh" || exit 1`.

**Hooks [CC]** (`hooks`, only those the user accepted): copy `file` to `install_to`, then add an entry to `.claude/settings.json` (or `~/.claude/settings.json` when `install_to` starts with `~`), appending to the existing arrays and never replacing entries. Skip an entry whose command is already registered for that event. When `grok` is also chosen, say in the report that Grok runs these hooks too once the user trusts the project:

```json
{"hooks": {"<event>": [{"matcher": "<matcher>", "hooks": [{"type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/<install_to>"}]}]}}
```

For a user-level hook, the command is the absolute path of `install_to`.

## 5. Write `.workflow.lock`

JSON at the target's root, committed with the target:

```json
{
  "upstream": "https://github.com/etherfunlab/workflow",
  "commit": "<40-char sha>",
  "adopted_at": "YYYY-MM-DD",
  "language": "zh",
  "agents": ["claude-code", "antigravity"],
  "skills_scope": "project",
  "modules": {
    "templates/base": { "files": ["AGENTS.md", "CLAUDE.md", "docs/superpowers/specs/"] },
    "templates/frontend": { "files": ["DESIGN.md", "LOCALE.md", "AGENTS.md#Frontend"] },
    "engineering": { "files": ["AGENTS.md#Engineering"], "skipped": ["Contract before handler: kept the user's rule on generated schemas"] },
    "templates/product-root": { "files": ["../CLAUDE.md"], "skipped": ["KISS: kept the user's rule on early abstraction"] },
    "publish": { "files": [".claude/skills/doc-publish/", ".claude/skills/doc-fact-check/"] }
  }
}
```

`agents` lists the chosen agents by `id`. `files` lists everything you created or changed for each module, generated copies and symlinks included; files from `templates/<name>/` go under `"templates/<name>"`. A section merged into a file is written `path#Heading`. A template written above the target is listed by its path relative to the target (`../CLAUDE.md`, `../../CLAUDE.md`); when its section is also merged into the target, list that too (`AGENTS.md#Engineering`). `skipped` (optional) names each rule you left out and why, so an update does not offer it again; a rule left to a file outside the target names that file. Write `skills_scope` only when a chosen module installs skills or a link was written for skills the target already has (section 4). A module's own `commit` (optional) overrides the top-level one; section 7 sets it when the user declines that module's upstream changes. Insert no markers into rule files; the lock is the only record of where things came from. The line that starts a generated copy (section 4) is not such a marker: it tells a reader which file to edit.

## 6. Report

- Created and changed files, per module.
- Skipped items and why: already present, left to a file outside the target (name it), user declined, conflict kept, needs Claude Code.
- For each chosen agent, what it does not get: hooks, path scoping, the parent-directory files.
- The `TODO:` blanks in template files, counted per file.
- Missing commands and how to install them.
- When you set `core.hooksPath`: it lives in the local git config, so everyone who clones the target runs `git config core.hooksPath .githooks` once.
- How to update later: hand this repository to the agent again.

## 7. Update

1. Read `.workflow.lock`. A lock that still names one agent under the key `agent` is rewritten with that id as a one-element `agents` list. For each installed module run `git -C <upstream> diff <commit>..HEAD -- modules/<name> skills/<name>`, and for each `templates/<name>` key the same command on that path, where `<commit>` is the module's own `commit` when it has one, else the top-level `commit`. Paths renamed upstream are diffed under both names, so removals show up too: `template` and `templates/base` for the lock key `template` (rename that key to `templates/base`), and `extras/<name>` and `skills/<name>` for a supplementary skill. The lock key `agy` is not a module: its path is `AGY.md`, and AGY.md §4 says what this step and the ones below do for it.
   When a module's diff removes a rule, look for it in upstream `templates/*/` at HEAD; a rule found there moved into that template.
2. Summarize the changes per module in plain words: rule added, rule removed, wording changed, placeholder added, file renamed.
3. Ask whether the agents that work in the target changed. When they did, read the outside rule files of each added agent (section 2, question 1), then work out where section 4 puts every installed module for the new list, and move what no longer matches. Show each move in the change list, and delete nothing that belonged to a removed agent without a yes:
   - Path-scoped rules move in both directions: into `## When editing <paths>` sections when the new list has an agent with no path-scoped location, back into rule files when it no longer has one.
   - Sections recorded as `CLAUDE.md#...` move into AGENTS.md when an added agent does not load CLAUDE.md.
   - A rule file with `## Claude Code` and `## Other agents` sections is merged again from upstream, with the sections the new list keeps.
   - A generated copy whose source goes away becomes the source: remove the line that names its source.
   - When the real skills directory belongs only to a removed agent, move it to a remaining agent's directory before removing anything; remove a link no remaining agent reads.
   - What an added agent needs is written from the version the lock records for that module, the user's edits included, not from upstream HEAD.
   - A rule in `skipped` because it was left to a file outside the target is offered again when an added agent does not load that file.
   - Project skills the target already has are linked for the new list as section 4 says; set `skills_scope` to `project` when that link is written and the lock has none.
   - Add `agents`, and say so, when the new list calls for a generated rule copy or a skills link at project scope and the lock does not have that module.
4. Ask whether to apply each module's changes. A rule removed upstream is removed from the target only with a yes. A rule that moved from a module into a template is reported as moved, not removed, and offered with that template; when the template needs placement, ask the placement question of section 2 first. When the user takes the template, install it as in section 4, which says where the rule stays in the target as well. When the user declines it, the rule stays in the target as it is and is added to the module's `skipped` as "moved to templates/<name>, declined", so the template is offered again only when it changes. A rule listed in `skipped` is not offered again unless it changed upstream.
5. Apply as in section 4, merging by meaning into the sections the lock lists and keeping the user's own edits to those sections, filled `TODO:` blanks included.
6. Set the top-level `commit` to upstream HEAD, set `agents` to the current list, and update `adopted_at`, and `files` when they changed. For each module whose changes the user declined, set its own `commit` to the commit it was last updated from, so the next update offers those changes again; remove a module's own `commit` once its changes are applied.
7. Report as in section 6.
