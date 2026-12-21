#!/usr/bin/env bash
set -uo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
. "$root/tests/lib.sh"
f="$root/AGY.md"

t_true "AGY.md exists" test -f "$f"
# every ADOPT.md §N it cites is a numbered section of ADOPT.md
for n in $(perl -CSDA -ne 'print "$1\n" while /ADOPT\.md §(\d+)/g' "$f" 2>/dev/null | sort -u); do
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
t_out "fallback skips to another family or inherit" 'next row down that names another model family, or `inherit`' cat "$f"
t_out "inline tier does not start a subagent" 'do not start a subagent only to change models' cat "$f"
t_out "unlisted subagent is read from its definition" '\.claude/agents/<name>\.md' cat "$f"
t_out "update diffs AGY.md from the lock commit" 'diff <commit>\.\.HEAD -- AGY\.md' cat "$f"
t_out "catalog check needs agy installed" 'command -v agy' cat "$f"
t_out "a followed target goes to the update section" 'with the key `agy` under `modules`.*Go to section 4' cat "$f"
t_out "ADOPT.md links skills the target already has" 'Project skills the target already has are linked the same way' cat "$root/ADOPT.md"
t_out "ADOPT.md adds agents on an update" 'Add `agents`, and say so, when the new list calls for' cat "$root/ADOPT.md"
t_out "ADOPT.md hands the agy key to AGY.md" '`agy`.*AGY\.md §4' cat "$root/ADOPT.md"

for r in README.md README.ja.md README.de.md; do
  t_out "$r links AGY.md" '\[AGY\.md\]\(AGY\.md\)' cat "$root/$r"
done
t_out "README.md links AGY.md in both languages" '(?s)\[AGY\.md\]\(AGY\.md\).*\[AGY\.md\]\(AGY\.md\)' cat "$root/README.md"

t_done agy
