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
{ printf -- '---\ntrigger: model_decision\ndescription: "Writing rules. Apply when working with files that match: **/*.md, docs/**"\n---\n\n'
  printf "$gen\n" writing.md; printf '\n# Writing rules\n\nBody line 正文。\n'; } > "$tmp/want.md"
out=$(run)
t_true "block-list paths become a model_decision rule, byte for byte" cmp -s "$tmp/want.md" "$repo/.agents/rules/writing.md"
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
t_no_out "always_on names no paths" 'globs:|that match' cat "$repo/.agents/rules/always.md"
t_out "description comes from the # title" '^description: "Always here"$' cat "$repo/.agents/rules/always.md"
t_out "no title: description is the file stem" '^description: "untitled"$' cat "$repo/.agents/rules/untitled.md"
t_out "scalar paths convert" 'that match: src/\*\*"$' cat "$repo/.agents/rules/scalar.md"
t_out "inline-list paths convert" 'that match: a/\*\*, b/\*\*"$' cat "$repo/.agents/rules/inline.md"
t_out "a brace glob is kept as written" 'that match: \*\.\{ts,tsx\}"$' cat "$repo/.agents/rules/braces.md"
t_out "a scoped rule is a model_decision rule" '^trigger: model_decision$' cat "$repo/.agents/rules/braces.md"
t_no_out "no copy uses the glob trigger" 'trigger: glob|^globs:' cat "$repo"/.agents/rules/*.md
t_out "the generated line follows one blank line after the frontmatter" '\n---\n\n<!-- Generated from' cat "$repo/.agents/rules/braces.md"

rm "$repo/.claude/rules/writing.md"; out=$(run)
t_true "copy of a deleted source is removed" test ! -e "$repo/.agents/rules/writing.md"
t_out "the removal is reported" 'removed \.agents/rules/writing\.md' printf '%s\n' "$out"

printf -- '---\ntrigger: always_on\n---\n# Mine\n' > "$repo/.agents/rules/own.md"
cp "$repo/.agents/rules/own.md" "$tmp/own.md"; run >/dev/null
t_true "a hand-written rule with no source survives unchanged" cmp -s "$tmp/own.md" "$repo/.agents/rules/own.md"
printf -- '---\npaths:\n  - "x/**"\n---\n# From Claude\n' > "$repo/.claude/rules/own.md"
out=$(run)
t_true "a hand-written rule is not overwritten" cmp -s "$tmp/own.md" "$repo/.agents/rules/own.md"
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
absent() { [ ! -e "$1" ] && [ ! -L "$1" ]; }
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
t_true "two real directories: both stay real, with their contents" bash -c '[ ! -L "$1/.claude/skills" ] && [ ! -L "$1/.agents/skills" ] && [ -d "$1/.claude/skills/x" ] && [ -d "$1/.agents/skills/y" ]' _ "$repo"

fresh; lockfile "$both"; mkdir -p "$repo/.claude/skills/x" "$repo/.agents" "$repo/elsewhere"; ln -s ../elsewhere "$repo/.agents/skills"; out=$(run)
t_out "a link to somewhere else is reported" '\.agents/skills points at \.\./elsewhere' printf '%s\n' "$out"
t_out "a link to somewhere else is left" '^\.\./elsewhere$' readlink "$repo/.agents/skills"

fresh; lockfile "$both"
t_out "no skills directory: no output" '^$' run
t_true "no skills directory: nothing created" bash -c '[ ! -e "$1/.claude/skills" ] && [ ! -e "$1/.agents" ]' _ "$repo"

fresh; lockfile "$both" user; mkdir -p "$repo/.claude/skills/x"; run >/dev/null
t_true "user scope: no link" absent "$repo/.agents/skills"
printf '{"agents":%s}\n' "$both" > "$repo/.workflow.lock"; run >/dev/null
t_true "no skills_scope: no link" absent "$repo/.agents/skills"

fresh; lockfile '["codex","antigravity"]'; mkdir -p "$repo/.agents/skills/y"
t_out "agents that share a directory: no output" '^$' run
t_true "agents that share a directory: no .claude/skills" absent "$repo/.claude/skills"

fresh; lockfile '["claude-code","grok"]'; mkdir -p "$repo/.claude/skills/x"
t_out "grok reads both directories: no output" '^$' run
t_true "grok reads both directories: no link" absent "$repo/.agents/skills"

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
rule two-b
t_out "hook prints nothing when it syncs" '^$' hook "$repo/.claude/rules/w.md"
t_out "hook did sync on that run" '^two-b$' cat "$repo/.agents/rules/w.md"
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
t_out "that run made the sync commit" '^chore: sync agent rule files$' git -C "$repo" log -1 --format=%s
t_out "that sync commit holds the new copy" '^four$' git -C "$repo" show HEAD:.agents/rules/w.md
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
head=$(git -C "$repo" rev-parse HEAD); out=$(prepush); rc=$?
t_true "a link whose target has uncommitted changes waits" test "$rc" = 0 -a "$(git -C "$repo" rev-parse HEAD)" = "$head"
t_out "the waiting link is explained" '\.claude/skills has uncommitted changes; the link \.agents/skills is not committed yet' printf '%s\n' "$out"
git -C "$repo" add .claude/skills && git -C "$repo" commit -qm "skills notes" -- .claude/skills
t_exit "pre-push commits a restored link" 1 bash -c "cd '$repo' && .githooks/agents-pre-push.sh"
t_out "the link is in HEAD as a symlink" '^120000 ' git -C "$repo" ls-tree HEAD .agents/skills
t_out "the committed link points at the real directory" '^\.\./\.claude/skills$' git -C "$repo" cat-file -p HEAD:.agents/skills

rm "$repo/.workflow.lock"
t_out "pre-push without a lock prints nothing" '^$' prepush
t_exit "pre-push without a lock passes" 0 bash -c "cd '$repo' && .githooks/agents-pre-push.sh"

t_true "module manifest lints" python3 "$root/tests/lint_modules.py"

# --- frontmatter shapes ------------------------------------------------------
fresh; lockfile "$both"
src() { printf -- "$2" > "$repo/.claude/rules/$1.md"; }
globs() { grep '^description:' "$repo/.agents/rules/$1.md" 2>/dev/null; }
src unindented '---\npaths:\n- "a/**"\n- "b/**"\n---\n# T\n'
src gaps '---\npaths:\n  # first\n  - "a/**"\n\n  - "b/**"\n---\n# T\n'
src crlf '---\r\npaths:\r\n  - "a/**"\r\n---\r\n# CRLF title\r\n\r\nbody\r\n'
src bom '\xef\xbb\xbf---\npaths:\n  - "a/**"\n---\n# T\n'
src keycomment '---\npaths: # only docs\n  - "docs/**"\n---\n# T\n'
src scalarcomment '---\npaths: "src/**" # note\n---\n# T\n'
src itemcomment '---\npaths:\n  - "a/**" # why\n  - b/**\n---\n# T\n'
src flowcomment '---\npaths: ["a/**", "b/**"] # note\n---\n# T\n'
src flowlines '---\npaths: [\n  "a/**",\n  "b/**"\n]\n---\n# T\n'
src flowbrace '---\npaths: [src/*.{ts,tsx}]\n---\n# T\n'
src commascalar '---\npaths: src/**/*.ts, lib/**/*.ts\n---\n# T\n'
src commadup '---\npaths: a/**, a/**\n---\n# T\n'
src fullwidth '---\npaths:\n  - "a/**"\n---\n# 完成！\n'
src quotedkey '---\n"paths": "src/**"\n---\n# T\n'
src escapes '---\npaths:\n  - '"'"'src/\\[id\\]/**'"'"'\n---\n# T\n'
src fence '---\npaths:\n  - "a/**"\n---\n```sh\n# not a title\n```\n\n# Real title\n'
src empty '---\npaths: []\n---\n# T\n'
out=$(run)
t_out "unindented block list" 'that match: a/\*\*, b/\*\*"$' globs unindented
t_out "comment and blank lines inside a block list" 'that match: a/\*\*, b/\*\*"$' globs gaps
t_out "CRLF source keeps its scope" 'that match: a/\*\*"$' globs crlf
t_no_out "CRLF source: no carriage return in the copy" '\r' cat "$repo/.agents/rules/crlf.md"
t_no_out "CRLF source: its frontmatter is not left in the body" '^paths:' cat "$repo/.agents/rules/crlf.md"
t_out "BOM source keeps its scope" 'that match: a/\*\*"$' globs bom
t_out "comment after the paths key" 'that match: docs/\*\*"$' globs keycomment
t_out "comment after a scalar" 'that match: src/\*\*"$' globs scalarcomment
t_out "comment after a list item" 'that match: a/\*\*, b/\*\*"$' globs itemcomment
t_out "comment after an inline list" 'that match: a/\*\*, b/\*\*"$' globs flowcomment
t_out "inline list over several lines" 'that match: a/\*\*, b/\*\*"$' globs flowlines
t_out "braces inside an inline list" 'that match: src/\*\.\{ts,tsx\}"$' globs flowbrace
t_out "comma-separated scalar" 'that match: src/\*\*/\*\.ts, lib/\*\*/\*\.ts"$' globs commascalar
t_out "a comma-separated scalar is split, so a repeated path appears once" 'that match: a/\*\*"$' globs commadup
t_out "a title ending in full-width punctuation gets no extra period" '^description: "完成！ Apply' globs fullwidth
t_out "quoted paths key" 'that match: src/\*\*"$' globs quotedkey
t_out "backslashes are escaped for YAML" 'that match: src/\\\\\[id\\\\\]/\*\*"$' globs escapes
t_out "a heading inside a code fence is not the description" '^description: "Real title\. Apply' cat "$repo/.agents/rules/fence.md"
t_true "an empty paths list writes no copy" test ! -e "$repo/.agents/rules/empty.md"
t_out "an empty paths list is reported" 'empty\.md: could not read its paths' printf '%s\n' "$out"
t_no_out "no scoped source became always_on" 'always_on' cat "$repo"/.agents/rules/*.md

# a source that stops being convertible takes its copy with it
src empty '---\npaths:\n  - "a/**"\n---\n# T\n'; run >/dev/null
t_true "copy exists while the source converts" test -f "$repo/.agents/rules/empty.md"
src empty '---\npaths: []\n---\n# T\n'; out=$(run)
t_true "copy of a source that no longer converts is removed" test ! -e "$repo/.agents/rules/empty.md"
t_out "that removal is reported" 'removed \.agents/rules/empty\.md' printf '%s\n' "$out"

# --- file names, subdirectories, ownership -----------------------------------
fresh; lockfile "$both"
printf -- '---\npaths:\n  - "a/**"\n---\n# Spaced\n\none\n' > "$repo/.claude/rules/my rule.md"
printf '# 规则\n' > "$repo/.claude/rules/规则.md"
mkdir -p "$repo/.claude/rules/frontend"; printf '# React\n' > "$repo/.claude/rules/frontend/react.md"
run >/dev/null
t_out "second run with a spaced name prints nothing" '^$' run
printf -- '---\npaths:\n  - "a/**"\n---\n# Spaced\n\ntwo\n' > "$repo/.claude/rules/my rule.md"; run >/dev/null
t_out "a spaced name keeps following its source" '^two$' cat "$repo/.agents/rules/my rule.md"
t_out "a non-ASCII name is written as it is" 'Generated from \.claude/rules/规则\.md by' cat "$repo/.agents/rules/规则.md"
t_out "a rule in a subdirectory gets a flat copy" 'Generated from \.claude/rules/frontend/react\.md by' cat "$repo/.agents/rules/frontend-react.md"
rm "$repo/.claude/rules/frontend/react.md"; run >/dev/null
t_true "the flat copy goes when its source goes" test ! -e "$repo/.agents/rules/frontend-react.md"

cp "$repo/.agents/rules/my rule.md" "$repo/.agents/rules/mine.md"; printf 'my own text\n' >> "$repo/.agents/rules/mine.md"
cp "$repo/.agents/rules/mine.md" "$tmp/mine.md"; run >/dev/null
t_true "a file carrying another file's generated line is not removed" cmp -s "$tmp/mine.md" "$repo/.agents/rules/mine.md"
printf '# Linked\n' > "$repo/.claude/rules/linked.md"; ln -s missing.md "$repo/.agents/rules/linked.md"; out=$(run)
t_true "a dangling link at the copy's path is left" test -L "$repo/.agents/rules/linked.md"
t_out "the dangling link is reported" 'linked\.md is not a generated copy' printf '%s\n' "$out"
rm "$repo/.agents/rules/linked.md" "$repo/.claude/rules/linked.md"
perl -0pi -e 's/\n---\n<!--/\n---\n\n<!--/' "$repo/.agents/rules/my rule.md"   # what a Markdown formatter does
printf -- '---\npaths:\n  - "a/**"\n---\n# Spaced\n\nthree\n' > "$repo/.claude/rules/my rule.md"; run >/dev/null
t_out "a blank line before the generated line does not orphan the copy" '^three$' cat "$repo/.agents/rules/my rule.md"

# --- hook feedback -----------------------------------------------------------
mkdir -p "$repo/.githooks"; cp "$hooks"/* "$repo/.githooks/"; chmod +x "$repo/.githooks/"*
printf -- '---\ntrigger: always_on\n---\n# Mine\n' > "$repo/.agents/rules/clash.md"; printf '# Clash\n' > "$repo/.claude/rules/clash.md"
out=$(hook "$repo/.claude/rules/clash.md" 2>&1); rc=$?
t_true "hook exits 2 when the sync left something alone" test "$rc" = 2
t_out "hook passes the reason on" 'clash\.md is not a generated copy' printf '%s\n' "$out"
rm "$repo/.agents/rules/clash.md" "$repo/.claude/rules/clash.md"
t_exit "hook exits 0 when the sync is clean" 0 bash -c "printf '{\"tool_input\":{\"file_path\":\"%s\"}}' '$repo/.claude/rules/my rule.md' | CLAUDE_PROJECT_DIR='$repo' '$repo/.githooks/agents-sync-hook.sh'"

# --- pre-push: what it must not commit ---------------------------------------
git -C "$repo" add -A && git -C "$repo" commit -qm init
commits() { git -C "$repo" rev-list --count HEAD; }

printf 'x\n' >> "$repo/.claude/rules/规则.md"; git -C "$repo" commit -qm src -- .claude/rules
printf '{' > "$repo/.workflow.lock"; n=$(commits); out=$(prepush); rc=$?
t_true "a lock that is not JSON: pre-push passes and commits nothing" test "$rc" = 0 -a "$(commits)" = "$n" -a -z "$out"
lockfile "$both"; prepush >/dev/null

printf '# Star\n' > "$repo/.claude/rules/a*.md"; printf -- '---\ntrigger: always_on\n---\n# Hand\n' > "$repo/.agents/rules/abc.md"
git -C "$repo" add -A && git -C "$repo" commit -qm "star and hand-written" && prepush >/dev/null
printf 'more\n' >> "$repo/.claude/rules/a*.md"; git -C "$repo" --literal-pathspecs commit -qm "edit star" -- '.claude/rules/a*.md'
printf 'wip\n' >> "$repo/.agents/rules/abc.md"
t_exit "a copy with a glob character in its name is committed" 1 bash -c "cd '$repo' && .githooks/agents-pre-push.sh"
t_no_out "its name does not pull in a file it matches as a pattern" 'abc\.md' git -C "$repo" show --name-only --format= HEAD
git -C "$repo" checkout -q -- .agents/rules/abc.md

{ printf -- '---\ntrigger: always_on\n---\n# Quoting\n\n'; printf "$gen\n" quoting.md; } > "$repo/.agents/rules/quoting.md"
n=$(commits); prepush >/dev/null
t_true "a hand-written rule that quotes the generated line is not committed" test "$(commits)" = "$n"
rm "$repo/.agents/rules/quoting.md"

mkdir -p "$repo/.claude/skills/x" "$repo/shared"; printf 's\n' > "$repo/.claude/skills/x/SKILL.md"; printf 's\n' > "$repo/shared/keep"
git -C "$repo" add -A && git -C "$repo" commit -qm skills && prepush >/dev/null
rm "$repo/.agents/skills"; ln -s ../shared "$repo/.agents/skills"; n=$(commits); prepush >/dev/null 2>&1
t_true "a link the user pointed elsewhere is not committed" test "$(commits)" = "$n"
rm "$repo/.agents/skills"; git -C "$repo" checkout -q -- .agents/skills

printf 'x\n' >> "$repo/.claude/rules/规则.md"; git -C "$repo" commit -qm src2 -- .claude/rules
printf '#!/bin/sh\nexit 1\n' > "$repo/.git/hooks/pre-commit"; chmod +x "$repo/.git/hooks/pre-commit"
n=$(commits); out=$(prepush); rc=$?
t_true "a refused commit lets the push go on" test "$rc" = 0 -a "$(commits)" = "$n"
t_out "a refused commit is reported" 'could not commit the synced agent files' printf '%s\n' "$out"
t_no_out "a refused commit leaves nothing staged" '^[AMD]' git -C "$repo" status --porcelain
rm "$repo/.git/hooks/pre-commit"; prepush >/dev/null

{ printf '# Big\n\n'; perl -e 'print "line of text\n" x 12000'; } > "$repo/.claude/rules/big.md"
git -C "$repo" add .claude/rules/big.md && git -C "$repo" commit -qm big -- .claude/rules && prepush >/dev/null
git -C "$repo" rm -q .claude/rules/big.md && git -C "$repo" commit -qm "drop big" -- .claude/rules
t_exit "removal of a large copy is committed" 1 bash -c "cd '$repo' && .githooks/agents-pre-push.sh"
t_true "the large copy is gone from HEAD" bash -c "! git -C '$repo' cat-file -e HEAD:.agents/rules/big.md 2>/dev/null"

unborn="$tmp/unborn"; mkdir -p "$unborn/.claude/rules" "$unborn/.githooks"; git -C "$unborn" init -q; cp "$hooks"/* "$unborn/.githooks/"
printf '# R\n' > "$unborn/.claude/rules/r.md"; printf '{"agents":%s}\n' "$both" > "$unborn/.workflow.lock"
t_exit "a repository with no commits: pre-push passes" 0 bash -c "cd '$unborn' && .githooks/agents-pre-push.sh"
t_true "a repository with no commits: no commit is made" bash -c "! git -C '$unborn' rev-parse -q --verify HEAD >/dev/null"

t_done agents
