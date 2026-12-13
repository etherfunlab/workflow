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

t_done agents
