#!/usr/bin/env bash
# Claude Code PostToolUse(Write|Edit): run the sync when a rule source, a skills
# directory or the lock was written. Anything else returns at once.
# When the sync leaves something alone (a name clash, a source it cannot
# convert), its reason goes to stderr with exit 2, which hands it to the agent
# that made the edit. Otherwise silent, exit 0.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
f=$(jq -r '.tool_input.file_path // empty' 2>/dev/null) || exit 0
[ -z "$f" ] && exit 0
repo="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null)}"
[ -z "$repo" ] && exit 0
case "$f" in
  "$repo"/.claude/rules/*|"$repo"/.claude/skills/*|"$repo"/.agents/skills/*|"$repo"/.workflow.lock) ;;
  *) exit 0 ;;
esac
left=$("$here/agents-sync.sh" "$repo" 2>&1 >/dev/null)
[ -z "$left" ] && exit 0
printf '%s\n' "$left" >&2
exit 2
