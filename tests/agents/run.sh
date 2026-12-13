#!/usr/bin/env bash
set -uo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
. "$root/tests/lib.sh"
hooks="$root/modules/agents/agent/git-hooks"
sync_sh="$hooks/agents-sync.sh"
tmp=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$tmp"' EXIT   # physical path: on macOS /var is a symlink and git reports /private/var
export HOME="$tmp/home"; mkdir -p "$HOME"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com

repo="$tmp/My Repo 项目"
fresh() { rm -rf "$repo"; mkdir -p "$repo/.claude/rules"; git -C "$repo" init -q; }
lockfile() { printf '{"agents":%s,"skills_scope":"%s"}\n' "$1" "${2:-project}" > "$repo/.workflow.lock"; }
run() { "$sync_sh" "$repo" 2>&1; }
both='["claude-code","antigravity"]'
gen='<!-- Generated from .claude/rules/%s by agents-sync.sh. Edit that file, not this one. -->'

# --- rule copies -------------------------------------------------------------
fresh; lockfile "$both"
printf -- '---\npaths:\n  - "**/*.md"\n  - "docs/**"\n---\n\n# Writing rules\n\nBody line 正文。\n' > "$repo/.claude/rules/writing.md"
{ printf -- '---\ntrigger: glob\nglobs: "**/*.md, docs/**"\ndescription: "Writing rules"\n---\n'
  printf "$gen\n" writing.md; printf '\n# Writing rules\n\nBody line 正文。\n'; } > "$tmp/want.md"
out=$(run)
t_true "block-list paths become a glob rule, byte for byte" cmp -s "$tmp/want.md" "$repo/.agents/rules/writing.md"
t_out "the write is reported" '^\[agents\] wrote \.agents/rules/writing\.md$' printf '%s\n' "$out"
cp "$repo/.agents/rules/writing.md" "$tmp/first.md"
t_out "second run prints nothing" '^$' run
t_true "second run leaves the copy byte-identical" cmp -s "$tmp/first.md" "$repo/.agents/rules/writing.md"

printf '# Always here\n\nNo frontmatter.\n' > "$repo/.claude/rules/always.md"
printf 'No title at all.\n' > "$repo/.claude/rules/untitled.md"
printf -- '---\npaths: "src/**"\n---\n# Scalar\n' > "$repo/.claude/rules/scalar.md"
printf -- '---\npaths: ["a/**", "b/**"]\n---\n# Inline\n' > "$repo/.claude/rules/inline.md"
printf -- '---\npaths:\n  - "*.{ts,tsx}"\n---\n# Braces\n' > "$repo/.claude/rules/braces.md"
out=$(run)
t_out "no frontmatter becomes always_on" '^trigger: always_on$' cat "$repo/.agents/rules/always.md"
t_no_out "always_on has no globs line" '^globs:' cat "$repo/.agents/rules/always.md"
t_out "description comes from the # title" '^description: "Always here"$' cat "$repo/.agents/rules/always.md"
t_out "no title: description is the file stem" '^description: "untitled"$' cat "$repo/.agents/rules/untitled.md"
t_out "scalar paths convert" '^globs: "src/\*\*"$' cat "$repo/.agents/rules/scalar.md"
t_out "inline-list paths convert" '^globs: "a/\*\*, b/\*\*"$' cat "$repo/.agents/rules/inline.md"
t_true "a glob with a comma writes no copy" test ! -e "$repo/.agents/rules/braces.md"
t_out "a glob with a comma is reported" 'braces\.md: a glob with a comma cannot be written in globs' printf '%s\n' "$out"

rm "$repo/.claude/rules/writing.md"; out=$(run)
t_true "copy of a deleted source is removed" test ! -e "$repo/.agents/rules/writing.md"
t_out "the removal is reported" 'removed \.agents/rules/writing\.md' printf '%s\n' "$out"

printf -- '---\ntrigger: always_on\n---\n# Mine\n' > "$repo/.agents/rules/own.md"
run >/dev/null
t_true "a hand-written rule with no source survives" test -f "$repo/.agents/rules/own.md"
printf -- '---\npaths:\n  - "x/**"\n---\n# From Claude\n' > "$repo/.claude/rules/own.md"
out=$(run)
t_out "a hand-written rule is not overwritten" '^# Mine$' cat "$repo/.agents/rules/own.md"
t_out "the name clash is reported" '\.agents/rules/own\.md is not a generated copy' printf '%s\n' "$out"

for a in '["claude-code"]' '["antigravity"]' '["claude-code","codex"]'; do
  fresh; lockfile "$a"; printf '# R\n' > "$repo/.claude/rules/r.md"
  t_out "agents $a: no output" '^$' run
  t_true "agents $a: no .agents/rules" test ! -e "$repo/.agents/rules"
done

fresh; printf '# R\n' > "$repo/.claude/rules/r.md"
printf '{"agent":"claude-code"}\n' > "$repo/.workflow.lock"
t_out "legacy agent string: no output" '^$' run
t_exit "legacy agent string: exit 0" 0 "$sync_sh" "$repo"
rm "$repo/.workflow.lock"
t_out "no lock: no output" '^$' run
t_exit "no lock: exit 0" 0 "$sync_sh" "$repo"
printf '{' > "$repo/.workflow.lock"
t_out "lock that is not JSON: no output" '^$' run
t_exit "lock that is not JSON: exit 0" 0 "$sync_sh" "$repo"

lockfile "$both"; mkdir -p "$tmp/bin"
for c in bash git perl dirname cat rm mkdir ln readlink cmp mv env; do
  p=$(command -v "$c") && ln -sf "$p" "$tmp/bin/$c"
done
t_out "without jq: no output" '^$' env PATH="$tmp/bin" "$sync_sh" "$repo"
t_exit "without jq: exit 0" 0 env PATH="$tmp/bin" "$sync_sh" "$repo"
t_true "without jq: nothing written" test ! -e "$repo/.agents/rules"

# --- skills links ------------------------------------------------------------
fresh; lockfile "$both"; mkdir -p "$repo/.claude/skills/x"; printf 'skill\n' > "$repo/.claude/skills/x/SKILL.md"
out=$(run)
t_true "existing .claude/skills: .agents/skills becomes a symlink" test -L "$repo/.agents/skills"
t_out "the link is relative" '^\.\./\.claude/skills$' readlink "$repo/.agents/skills"
t_true "the skill is readable through the link" test -f "$repo/.agents/skills/x/SKILL.md"
t_out "the link is reported" '^\[agents\] linked \.agents/skills -> \.\./\.claude/skills$' printf '%s\n' "$out"
t_out "second run prints nothing (links)" '^$' run

fresh; lockfile "$both"; mkdir -p "$repo/.agents/skills/y"; run >/dev/null
t_out "existing .agents/skills: .claude/skills links to it" '^\.\./\.agents/skills$' readlink "$repo/.claude/skills"

fresh; lockfile "$both"; mkdir -p "$repo/.claude/skills/x" "$repo/.agents/skills/y"; out=$(run)
t_out "two real directories are reported" 'two real skills directories' printf '%s\n' "$out"
t_true "two real directories: neither becomes a link" bash -c '[ ! -L "$1/.claude/skills" ] && [ ! -L "$1/.agents/skills" ]' _ "$repo"

fresh; lockfile "$both"; mkdir -p "$repo/.claude/skills/x" "$repo/.agents" "$repo/elsewhere"; ln -s ../elsewhere "$repo/.agents/skills"; out=$(run)
t_out "a link to somewhere else is reported" '\.agents/skills points at \.\./elsewhere' printf '%s\n' "$out"
t_out "a link to somewhere else is left" '^\.\./elsewhere$' readlink "$repo/.agents/skills"

fresh; lockfile "$both"
t_out "no skills directory: no output" '^$' run
t_true "no skills directory: nothing created" bash -c '[ ! -e "$1/.claude/skills" ] && [ ! -e "$1/.agents" ]' _ "$repo"

fresh; lockfile "$both" user; mkdir -p "$repo/.claude/skills/x"; run >/dev/null
t_true "user scope: no link" test ! -e "$repo/.agents/skills"
printf '{"agents":%s}\n' "$both" > "$repo/.workflow.lock"; run >/dev/null
t_true "no skills_scope: no link" test ! -e "$repo/.agents/skills"

fresh; lockfile '["codex","antigravity"]'; mkdir -p "$repo/.agents/skills/y"
t_out "agents that share a directory: no output" '^$' run
t_true "agents that share a directory: no .claude/skills" test ! -e "$repo/.claude/skills"

fresh; lockfile '["claude-code","grok"]'; mkdir -p "$repo/.claude/skills/x"
t_out "grok reads both directories: no output" '^$' run
t_true "grok reads both directories: no link" test ! -e "$repo/.agents/skills"

fresh; lockfile '["claude-code","some-other-agent"]'; mkdir -p "$repo/.claude/skills/x"; run >/dev/null
t_true "an unlisted agent is linked like codex" test -L "$repo/.agents/skills"

# --- hook and pre-push -------------------------------------------------------
fresh; lockfile "$both"; mkdir -p "$repo/.githooks"; cp "$hooks"/* "$repo/.githooks/"; chmod +x "$repo/.githooks/"*
rule() { printf -- '---\npaths:\n  - "**/*.md"\n---\n# W\n\n%s\n' "$1" > "$repo/.claude/rules/w.md"; }
hook() { printf '{"tool_input":{"file_path":"%s"}}' "$1" | CLAUDE_PROJECT_DIR="$repo" "$repo/.githooks/agents-sync-hook.sh"; }
rule one
hook "$repo/src/x.ts"
t_true "hook: a write elsewhere is ignored" test ! -e "$repo/.agents/rules/w.md"
hook "$repo/.claude/rules/w.md"
t_out "hook: a rule write syncs the copy" '^one$' cat "$repo/.agents/rules/w.md"
mkdir -p "$repo/.claude/skills/x"; printf 'skill\n' > "$repo/.claude/skills/x/SKILL.md"; hook "$repo/.claude/skills/x/SKILL.md"
t_true "hook: a skills write makes the link" test -L "$repo/.agents/skills"
rm "$repo/.agents/skills"; hook "$repo/.agents/skills/x/SKILL.md"
t_true "hook: a write under .agents/skills restores the link" test -L "$repo/.agents/skills"
rule two; hook "$repo/.workflow.lock"
t_out "hook: a lock write syncs the copy" '^two$' cat "$repo/.agents/rules/w.md"
t_out "hook prints nothing" '^$' hook "$repo/.claude/rules/w.md"
t_exit "hook: garbage stdin still exits 0" 0 bash -c "echo notjson | CLAUDE_PROJECT_DIR='$repo' '$repo/.githooks/agents-sync-hook.sh'"

git -C "$repo" add -A && git -C "$repo" commit -qm init
prepush() { (cd "$repo" && .githooks/agents-pre-push.sh 2>&1); }
t_exit "pre-push with nothing to sync passes" 0 bash -c "cd '$repo' && .githooks/pre-push"

rule three; git -C "$repo" commit -qm "edit rule" -- .claude/rules
t_exit "pre-push commits a stale copy and stops the push" 1 bash -c "cd '$repo' && .githooks/agents-pre-push.sh"
t_out "sync commit message" '^chore: sync agent rule files$' git -C "$repo" log -1 --format=%s
t_out "sync commit holds the copy" '^\.agents/rules/w\.md$' git -C "$repo" show --name-only --format= HEAD
t_exit "pre-push after the sync commit passes" 0 bash -c "cd '$repo' && .githooks/pre-push"

printf 'wip\n' > "$repo/staged.txt"; git -C "$repo" add staged.txt
printf -- '---\ntrigger: always_on\n---\n# Mine\n' > "$repo/.agents/rules/own.md"
printf 'draft\n' > "$repo/.claude/skills/x/NOTES.md"
rule four; git -C "$repo" commit -qm "edit rule again" -- .claude/rules
t_exit "pre-push with other work around still stops" 1 bash -c "cd '$repo' && .githooks/agents-pre-push.sh"
t_no_out "sync commit leaves other staged files out" 'staged\.txt' git -C "$repo" show --name-only --format= HEAD
t_no_out "sync commit leaves a hand-written rule out" 'own\.md' git -C "$repo" show --name-only --format= HEAD
t_no_out "sync commit leaves skills edits out" 'NOTES\.md' git -C "$repo" show --name-only --format= HEAD
t_out "other staged file is still staged" '^A\s+staged\.txt' git -C "$repo" status --porcelain

head=$(git -C "$repo" rev-parse HEAD); rule five; out=$(prepush); rc=$?
t_true "pre-push with an uncommitted source passes" test "$rc" = 0
t_out "uncommitted source is named" '\.claude/rules/w\.md has uncommitted changes' printf '%s\n' "$out"
t_true "uncommitted source: no commit is made" test "$(git -C "$repo" rev-parse HEAD)" = "$head"
t_out "uncommitted source: the working copy is still synced" '^five$' cat "$repo/.agents/rules/w.md"
git -C "$repo" commit -qm "edit rule a third time" -- .claude/rules; prepush >/dev/null

git -C "$repo" rm -q .claude/rules/w.md; git -C "$repo" commit -qm "drop rule" -- .claude/rules
t_exit "pre-push commits the removal of a copy" 1 bash -c "cd '$repo' && .githooks/agents-pre-push.sh"
t_true "the removed copy is gone from HEAD" bash -c "! git -C '$repo' cat-file -e HEAD:.agents/rules/w.md 2>/dev/null"

rm "$repo/.agents/skills"; git -C "$repo" commit -qm "drop link" -- .agents/skills
t_exit "pre-push commits a restored link" 1 bash -c "cd '$repo' && .githooks/agents-pre-push.sh"
t_out "the link is in HEAD as a symlink" '^120000 ' git -C "$repo" ls-tree HEAD .agents/skills

rm "$repo/.workflow.lock"
t_out "pre-push without a lock prints nothing" '^$' prepush
t_exit "pre-push without a lock passes" 0 bash -c "cd '$repo' && .githooks/agents-pre-push.sh"

t_true "module manifest lints" python3 "$root/tests/lint_modules.py"

t_done agents
