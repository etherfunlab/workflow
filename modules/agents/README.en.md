# agents

From the principle: One source of truth. When several agents each keep a copy of the same rule in their own directory, one copy is the source and a script generates the rest.

## What it is

When several agents work in one repository, two things get a second copy: path-scoped rules (Claude Code reads `.claude/rules/`, Antigravity reads `.agents/rules/`, and their frontmatter differs) and the skills directory (`.claude/skills/` and `.agents/skills/`). This module has one script that makes the second copy follow the first. It runs when Claude Code edits a rule and before every push.

A repository with one agent does not need it. ADOPT adds this module only when the install writes a generated copy or a skills link.

## Why

When both copies are edited by hand, one of them eventually falls behind: one agent follows the new rule, the other still follows the old one, and nobody notices. With one source and a script for the copies, the person changing a rule has one file to remember.

## What it does, and what it leaves alone

- **Rule copies.** When `agents` in `.workflow.lock` lists both `claude-code` and `antigravity`, every `.md` under `.claude/rules/` gets a file of the same name in `.agents/rules/`: `paths:` becomes `trigger: glob` with `globs:`, a file without `paths:` becomes `trigger: always_on`, `description` is the first heading of the body, and the body is unchanged. The copy starts with a comment line naming its source.
- **A deleted source takes its copy with it.** Only files with that comment line are removed.
- **Skills links.** When skills are installed at project level and the agents in use read different directories, there is one real directory and the other is a relative symlink to it. A missing link is created.
- **Your own files are left alone.** A file in `.agents/rules/` without the comment line is your own rule; it is not overwritten even when a source has the same name, and you get one line saying so. The same goes for two real skills directories, and for a link that points somewhere else. A rule whose glob holds a comma (`*.{ts,tsx}`) cannot be written in `globs:`; that one file is skipped with a line saying so.
- **The commit before a push holds only generated copies and links.** Other files you staged, hand-written rules and uncommitted edits inside the skills directory stay out. A copy whose source has uncommitted changes is committed after its source. After the commit this push stops; push again.
- **Symlinks on Windows are not supported.**

## What gets installed

- `agents-sync.sh`, `agents-pre-push.sh` and `pre-push` under `.githooks/`. When you have no pre-push hook and `core.hooksPath` is unset, ADOPT sets it to `.githooks`; when you already have a pre-push hook, ADOPT adds one call line to it.
- Optional (Claude Code only): `.githooks/agents-sync-hook.sh`, registered as a PostToolUse hook in `.claude/settings.json` after any hooks you already have. It runs the sync only when a file under `.claude/rules/`, a skills directory or `.workflow.lock` is written, and returns at once for any other write.

## Dependencies

`jq`, `perl`, `git`. Without `jq` the script does nothing and does not block a push.
